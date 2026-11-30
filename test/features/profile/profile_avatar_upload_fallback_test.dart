import 'dart:io';

import 'package:dio/dio.dart';
import 'package:exom_app/core/api/api_client.dart';
import 'package:exom_app/core/auth/auth_token_provider.dart';
import 'package:exom_app/core/media/r2_reachability.dart';
import 'package:exom_app/core/storage/local_storage.dart';
import 'package:exom_app/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_test/flutter_test.dart';

const _pathProvider = MethodChannel('plugins.flutter.io/path_provider');
const _r2Url =
    'https://bucket.account.r2.cloudflarestorage.com/avatars/a.jpg'
    '?X-Amz-Signature=synthetic';

/// Hive-free storage: the session binding is real, the profile cache is not.
class _Storage extends LocalStorage {
  _Storage()
    : super(
        currentSession: () => const LocalAuthSession(uid: 'A', generation: 1),
      );

  @override
  Future<void> cacheData(String key, dynamic value) async {}
}

/// Compression is a no-op: the datasource uploads the selected file itself.
class _NoCompression extends UnsupportedFlutterImageCompress {
  @override
  Future<XFile?> compressAndGetFile(
    String path,
    String targetPath, {
    int minWidth = 1920,
    int minHeight = 1080,
    int inSampleSize = 1,
    int quality = 95,
    int rotate = 0,
    bool autoCorrectionAngle = true,
    CompressFormat format = CompressFormat.jpeg,
    bool keepExif = false,
    int numberOfRetries = 5,
  }) async => null;
}

/// MF-UP-6: the avatar applies the same R2 fallback as the managed queues,
/// on the same upload session and with the current session's [ApiClient].
void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  late Directory directory;
  late File avatar;
  late ApiClient api;
  late LocalStorage storage;
  late R2Reachability reachability;
  late List<String> requests;
  late List<String?> fileRequestSessions;
  late List<Object?> profileUpdates;
  late bool objectExists;
  late Object? Function(RequestOptions)? putBehavior;
  late int putCount;
  late DioException? Function(int call)? completeFailure;
  late int completeCount;
  late FlutterImageCompressPlatform previousCompress;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('exom-avatar-fallback-');
    avatar = await File('${directory.path}/avatar.jpg').writeAsBytes([9, 8, 7]);
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      _pathProvider,
      (call) async => directory.path,
    );
    previousCompress = FlutterImageCompressPlatform.instance;
    FlutterImageCompressPlatform.instance = _NoCompression();
    storage = _Storage();
    reachability = R2Reachability();
    requests = [];
    fileRequestSessions = [];
    profileUpdates = [];
    objectExists = false;
    putBehavior = null;
    putCount = 0;
    completeFailure = null;
    completeCount = 0;
    api = ApiClient(useAuth: false, baseUrl: 'https://api.invalid');
    api.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add('${options.method} ${options.path}');
          Response<dynamic> ok(Object data) =>
              Response(requestOptions: options, statusCode: 200, data: data);
          if (options.path == '/uploads/sessions') {
            handler.resolve(
              ok({
                'data': {
                  'upload_id': 'avatar-session',
                  'transport': 'direct',
                  'upload_url': _r2Url,
                },
              }),
            );
          } else if (options.path ==
              '/uploads/sessions/avatar-session/complete') {
            final failure = completeFailure?.call(++completeCount);
            if (failure != null) {
              handler.reject(failure.copyWith(requestOptions: options));
            } else if (objectExists) {
              handler.resolve(ok({'file_url': 'r2://avatar'}));
            } else {
              handler.reject(
                DioException.badResponse(
                  statusCode: 404,
                  requestOptions: options,
                  response: Response(
                    requestOptions: options,
                    statusCode: 404,
                    data: {'code': 'UPLOAD_OBJECT_MISSING'},
                  ),
                ),
              );
            }
          } else if (options.path == '/uploads/sessions/avatar-session/file') {
            fileRequestSessions.add(LocalStorage.requestSessionKey);
            expect((options.data as FormData).files.single.key, 'file');
            objectExists = true;
            handler.resolve(ok({'file_url': 'r2://avatar'}));
          } else if (options.method == 'PUT' && options.path == '/profile/me') {
            profileUpdates.add(options.data);
            handler.resolve(
              ok({
                'data': {'id': 'A', 'avatar_url': _r2Url},
              }),
            );
          } else {
            handler.reject(DioException(requestOptions: options));
          }
        },
      ),
    );
  });

  tearDown(() async {
    FlutterImageCompressPlatform.instance = previousCompress;
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      _pathProvider,
      null,
    );
    await directory.delete(recursive: true);
  });

  ProfileRemoteDataSourceImpl datasource() {
    final transfer = Dio()
      ..httpClientAdapter = _FakeAdapter((options) {
        putCount++;
        requests.add('PUT r2');
        final result = putBehavior?.call(options);
        if (result is Exception) throw result;
        objectExists = true;
        return ResponseBody.fromString('', 200);
      });
    addTearDown(() => transfer.close(force: true));
    return ProfileRemoteDataSourceImpl(
      api,
      storage,
      transferClient: transfer,
      reachability: reachability,
    );
  }

  Exception reset(RequestOptions options) =>
      const SocketException('Connection reset by peer');

  test(
    'network failure of the PUT goes through the proxy of the same session',
    () async {
      putBehavior = reset;
      await datasource().uploadAvatar(avatar);
      expect(requests, [
        'POST /uploads/sessions',
        'PUT r2',
        'POST /uploads/sessions/avatar-session/complete',
        'POST /uploads/sessions/avatar-session/file',
        'POST /uploads/sessions/avatar-session/complete',
        'PUT /profile/me',
      ]);
      // The same session's ApiClient zone binding carries owner A.
      expect(fileRequestSessions, ['A:1']);
      expect(profileUpdates, [
        {'avatar_upload_id': 'avatar-session'},
      ]);
      expect(reachability.isDown, isTrue);
      expect(await avatar.exists(), isTrue);
    },
  );

  test('bytes already on R2 are not resent', () async {
    putBehavior = (options) {
      objectExists = true;
      return const SocketException('Connection reset by peer');
    };
    await datasource().uploadAvatar(avatar);
    expect(requests.where((r) => r.endsWith('/file')), isEmpty);
    expect(requests.where((r) => r.endsWith('/complete')), hasLength(1));
    expect(profileUpdates, hasLength(1));
  });

  test('with R2 DOWN the avatar goes straight to the proxy', () async {
    reachability.markDown();
    await datasource().uploadAvatar(avatar);
    expect(putCount, 0);
    expect(requests, [
      'POST /uploads/sessions',
      'POST /uploads/sessions/avatar-session/file',
      'POST /uploads/sessions/avatar-session/complete',
      'PUT /profile/me',
    ]);
  });

  test('a badResponse of the PUT is reported without the proxy', () async {
    putBehavior = (options) => DioException.badResponse(
      statusCode: 403,
      requestOptions: options,
      response: Response(requestOptions: options, statusCode: 403),
    );
    await expectLater(
      datasource().uploadAvatar(avatar),
      throwsA(isA<DioException>()),
    );
    expect(requests.where((r) => r.endsWith('/file')), isEmpty);
    expect(profileUpdates, isEmpty);
    expect(reachability.isDown, isFalse);
  });

  DioException offline(int call) => DioException.connectionError(
    requestOptions: RequestOptions(path: '/'),
    reason: 'offline',
  );

  test('network failure of the reconciliation after DOWN resets it', () async {
    putBehavior = reset;
    completeFailure = offline;
    await expectLater(
      datasource().uploadAvatar(avatar),
      throwsA(
        isA<DioException>().having(
          (e) => e.type,
          'type',
          DioExceptionType.connectionError,
        ),
      ),
    );
    expect(completeCount, 1);
    expect(requests.where((r) => r.endsWith('/file')), isEmpty);
    expect(profileUpdates, isEmpty);
    // Offline device, not an R2 block: reads must try R2 first again.
    expect(reachability.isDown, isFalse);
  });

  test('network failure of complete after the proxy resets DOWN', () async {
    reachability.markDown();
    completeFailure = offline;
    await expectLater(
      datasource().uploadAvatar(avatar),
      throwsA(isA<DioException>()),
    );
    expect(requests.where((r) => r.endsWith('/file')), hasLength(1));
    expect(profileUpdates, isEmpty);
    expect(reachability.isDown, isFalse);
  });

  test('the normal path is unchanged when R2 answers', () async {
    await datasource().uploadAvatar(avatar);
    expect(requests, [
      'POST /uploads/sessions',
      'PUT r2',
      'POST /uploads/sessions/avatar-session/complete',
      'PUT /profile/me',
    ]);
  });
}

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.respond);

  final ResponseBody Function(RequestOptions options) respond;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await requestStream?.drain<void>();
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}
