import 'dart:io';

import 'package:dio/dio.dart';
import 'package:exom_app/core/api/api_client.dart';
import 'package:exom_app/core/api/network_utils.dart';
import 'package:exom_app/core/media/r2_reachability.dart';
import 'package:exom_app/core/services/managed_upload.dart';
import 'package:exom_app/core/storage/local_storage.dart';
import 'package:exom_app/core/utils/image_compressor.dart';
import 'package:exom_app/features/profile/data/models/profile_model.dart';

abstract class ProfileRemoteDataSource {
  Future<ProfileModel> getProfile();
  Future<ProfileModel> updateProfile(Map<String, dynamic> data);
  Future<ProfileModel> uploadAvatar(File file);
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final ApiClient _apiClient;
  final LocalStorage _localStorage;
  final Dio? _transferClient;
  final R2Reachability? _reachability;

  /// [transferClient] and [reachability] replace the direct-upload client
  /// and the in-memory R2 breaker in tests.
  const ProfileRemoteDataSourceImpl(
    this._apiClient,
    this._localStorage, {
    Dio? transferClient,
    R2Reachability? reachability,
  }) : _transferClient = transferClient,
       _reachability = reachability;

  @override
  Future<ProfileModel> getProfile() async {
    return _localStorage.sessionTask(() async {
      const cacheKey = 'profile_me';

      try {
        final response = await _apiClient.dio.get<dynamic>('/profile/me');
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final inner = data['data'];
          if (inner is Map<String, dynamic>) {
            await _localStorage.cacheData(cacheKey, inner);
            await _localStorage.cacheData('home_profile', inner);
            return ProfileModel.fromJson(inner);
          }
        }
        throw Exception('Invalid profile response');
      } catch (error) {
        if (isOfflineError(error)) {
          final cached = _localStorage.getCachedMap(cacheKey);
          if (cached != null) {
            return ProfileModel.fromJson(cached);
          }
        }
        rethrow;
      }
    });
  }

  @override
  Future<ProfileModel> updateProfile(Map<String, dynamic> data) async {
    return _localStorage.sessionTask(() async {
      final normalizedData = Map<String, dynamic>.from(data);
      final level = normalizedData['level'];
      if (level is String) {
        normalizedData['level'] = ProfileModel.normalizeLevelValue(level);
      }

      final response = await _apiClient.dio.put<dynamic>(
        '/profile/me',
        data: normalizedData,
      );
      final payload = response.data;
      if (payload is Map<String, dynamic>) {
        final inner = payload['data'];
        if (inner is Map<String, dynamic>) {
          await _localStorage.cacheData('profile_me', inner);
          await _localStorage.cacheData('home_profile', inner);
          return ProfileModel.fromJson(inner);
        }
      }
      throw Exception('Invalid profile response');
    });
  }

  @override
  Future<ProfileModel> uploadAvatar(File file) async {
    return _localStorage.sessionTask(() async {
      final compressed = await ImageCompressor.compressAvatar(file);
      try {
        final extension = compressed.path.split('.').last.toLowerCase();
        final contentType = switch (extension) {
          'jpg' || 'jpeg' => 'image/jpeg',
          'png' => 'image/png',
          'webp' => 'image/webp',
          _ => throw UnsupportedError('Unsupported avatar image format'),
        };
        final bytes = await compressed.length();
        final sessionResponse = await _apiClient.dio.post<dynamic>(
          '/uploads/sessions',
          data: {
            'purpose': 'AVATAR',
            'content_type': contentType,
            'bytes': bytes,
          },
        );
        final payload = sessionResponse.data as Map<String, dynamic>;
        final session = (payload['data'] as Map<String, dynamic>?) ?? payload;
        final uploadId = session['upload_id'] as String;
        final completed = await _transferAvatar(
          uploadId: uploadId,
          uploadUrl: session['upload_url'] as String,
          file: compressed,
          contentType: contentType,
          bytes: bytes,
        );
        if (!completed) {
          await _apiClient.dio.post<dynamic>(
            '/uploads/sessions/$uploadId/complete',
          );
        }
        return updateProfile({'avatar_upload_id': uploadId});
      } finally {
        if (compressed.absolute.path != file.absolute.path) {
          try {
            if (await compressed.exists()) await compressed.delete();
          } on FileSystemException {
            // Upload result must not be reported as a network failure.
          }
        }
      }
    });
  }

  /// Sends the avatar bytes: direct `PUT` to R2 or, when R2 cannot be
  /// reached (MF-D8/D9), `POST /uploads/sessions/<same id>/file` through the
  /// API with this session's [ApiClient] (MF-UP-6). Returns true when the
  /// session is already completed: reconciliation proved R2 had stored the
  /// object, or the bytes went through the API and were completed here.
  Future<bool> _transferAvatar({
    required String uploadId,
    required String uploadUrl,
    required File file,
    required String contentType,
    required int bytes,
  }) async {
    final r2 = isR2Url(uploadUrl);
    final reach = _reachability ?? R2Reachability.instance;
    Future<Response<dynamic>> complete() =>
        _apiClient.dio.post<dynamic>('/uploads/sessions/$uploadId/complete');
    if (!r2 || reach.route() == R2Route.primary) {
      final transfer =
          _transferClient ??
          Dio(BaseOptions(connectTimeout: const Duration(seconds: 15)));
      try {
        await transfer.put<dynamic>(
          uploadUrl,
          data: file.openRead(),
          options: Options(
            headers: {
              Headers.contentTypeHeader: contentType,
              Headers.contentLengthHeader: bytes,
            },
          ),
        );
        if (r2) reach.reportReachable();
        return false;
      } on DioException catch (error) {
        if (!r2 || !isNetworkFailure(error)) {
          if (r2 && error.type == DioExceptionType.badResponse) {
            reach.reportReachable();
          }
          rethrow;
        }
        reach.markDown();
      } finally {
        if (_transferClient == null) transfer.close();
      }
      // R2 may have stored the bytes before the connection broke.
      try {
        await resetR2OnApiNetworkFailure(reach, complete);
        return true;
      } on DioException catch (error) {
        final data = error.response?.data;
        if (data is! Map || data['code'] != 'UPLOAD_OBJECT_MISSING') rethrow;
      }
    }
    // Every API call after the fallback resets DOWN on a network failure:
    // the device is likely offline, not facing an R2 block.
    await resetR2OnApiNetworkFailure(
      reach,
      () => sendManagedUploadThroughApi(
        _apiClient,
        uploadId: uploadId,
        file: file,
        contentType: contentType,
      ),
    );
    await resetR2OnApiNetworkFailure(reach, complete);
    return true;
  }
}
