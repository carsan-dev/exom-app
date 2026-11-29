import 'package:exom_app/core/storage/local_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:exom_app/core/auth/auth_token_provider.dart';
import 'package:exom_app/core/api/network_utils.dart';

class ApiClient {
  late final Dio _dio;

  ApiClient({
    String? baseUrl,
    bool useAuth = true,
    AuthTokenProvider? authTokenProvider,
  }) {
    if (useAuth && authTokenProvider == null) {
      throw ArgumentError.notNull('authTokenProvider');
    }

    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl ?? 'http://10.0.2.2:3000/api/v1',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    if (useAuth) {
      _dio.interceptors.add(_AuthInterceptor(_dio, authTokenProvider!));
    }
    _dio.interceptors.add(_LoggingInterceptor());
  }

  Dio get dio => _dio;

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: queryParameters,
    );
    final data = response.data?['data'];
    if (fromJson != null && data is Map<String, dynamic>) {
      return fromJson(data);
    }
    return data as T;
  }

  Future<T> post<T>(
    String path, {
    dynamic data,
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(path, data: data);
    final responseData = response.data?['data'];
    if (fromJson != null && responseData is Map<String, dynamic>) {
      return fromJson(responseData);
    }
    return responseData as T;
  }

  Future<T> put<T>(
    String path, {
    dynamic data,
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    final response = await _dio.put<Map<String, dynamic>>(path, data: data);
    final responseData = response.data?['data'];
    if (fromJson != null && responseData is Map<String, dynamic>) {
      return fromJson(responseData);
    }
    return responseData as T;
  }

  Future<T> patch<T>(
    String path, {
    dynamic data,
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    final response = await _dio.patch<Map<String, dynamic>>(path, data: data);
    final responseData = response.data?['data'];
    if (fromJson != null && responseData is Map<String, dynamic>) {
      return fromJson(responseData);
    }
    return responseData as T;
  }

  Future<void> delete(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    await _dio.delete(path, queryParameters: queryParameters);
  }
}

class _AuthInterceptor extends Interceptor {
  static const _retryKey = 'exom.auth.retry';
  static const _sessionKey = 'exom.auth.session';
  static const _refreshExcludedPaths = {
    '/auth/login',
    '/auth/social',
    '/auth/forgot-password',
  };

  final Dio _dio;
  final AuthTokenProvider _authTokenProvider;
  Future<String?>? _refreshInFlight;
  String? _tokenBeforeLastRefresh;
  String? _lastRefreshedToken;
  bool _hasCompletedRefresh = false;
  String? _refreshSession;

  String? get _currentSessionKey {
    final session = _authTokenProvider.currentSession;
    return session == null ? null : '${session.uid}:${session.generation}';
  }

  bool _isPublic(RequestOptions options) =>
      _refreshExcludedPaths.any(options.uri.path.endsWith);

  bool _isStale(RequestOptions options) =>
      !_isPublic(options) &&
      options.extra.containsKey(_sessionKey) &&
      options.extra[_sessionKey] != _currentSessionKey;

  DioException _sessionChanged(RequestOptions options) => DioException(
    requestOptions: options,
    type: DioExceptionType.cancel,
    message: 'Authentication session changed',
  );

  _AuthInterceptor(this._dio, this._authTokenProvider);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_isPublic(options)) {
      handler.next(options);
      return;
    }
    final requestedSession = LocalStorage.requestSessionKey;
    if (requestedSession != null) {
      options.extra.putIfAbsent(_sessionKey, () => requestedSession);
    }
    final expectedOwner = options.extra['exom.auth.expectedOwner'];
    if (expectedOwner != null &&
        expectedOwner != _authTokenProvider.currentSession?.uid) {
      handler.reject(_sessionChanged(options));
      return;
    }
    if (_isStale(options)) {
      handler.reject(_sessionChanged(options));
      return;
    }
    options.extra[_sessionKey] = _currentSessionKey;
    if (options.extra[_retryKey] == true &&
        options.headers.containsKey('Authorization')) {
      handler.next(options);
      return;
    }

    if (_authTokenProvider.currentSession != null) {
      try {
        final token = await _authTokenProvider.getIdToken();
        if (_isStale(options)) {
          handler.reject(_sessionChanged(options));
          return;
        }
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
      } on AuthTokenNetworkException catch (error) {
        handler.reject(
          DioException.connectionError(
            requestOptions: options,
            reason: 'Firebase token refresh failed due to connectivity',
            error: error,
          ),
        );
        return;
      } catch (error) {
        handler.reject(DioException(requestOptions: options, error: error));
        return;
      }
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (_isStale(response.requestOptions)) {
      handler.reject(_sessionChanged(response.requestOptions));
      return;
    }
    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    if (_isStale(options)) {
      handler.next(_sessionChanged(options));
      return;
    }
    if (err.response?.statusCode != 401 ||
        options.extra[_retryKey] == true ||
        _refreshExcludedPaths.any(options.uri.path.endsWith) ||
        _authTokenProvider.currentSession == null) {
      handler.next(err);
      return;
    }

    try {
      options.extra['exom.auth.backendRejected'] = true;
      final failedAuthorization = options.headers['Authorization']?.toString();
      final token = await _refreshToken(failedAuthorization);
      if (_isStale(options)) {
        handler.next(_sessionChanged(options));
        return;
      }
      if (token == null || token.isEmpty) {
        handler.next(err);
        return;
      }

      // dio finalizes a FormData once, so the first send consumed it. A
      // clone rebuilds every MultipartFile from its own source (for
      // MultipartFile.fromFile, the file path) with the same boundary.
      final data = options.data;
      final retryOptions = options.copyWith(
        headers: {...options.headers, 'Authorization': 'Bearer $token'},
        extra: {...options.extra, _retryKey: true},
        data: data is FormData ? data.clone() : data,
      );
      final response = await _dio.fetch<dynamic>(retryOptions);
      handler.resolve(response);
    } on AuthTokenNetworkException catch (refreshError) {
      handler.next(
        DioException.connectionError(
          requestOptions: options,
          reason: 'Firebase token refresh failed due to connectivity',
          error: refreshError,
        ),
      );
    } on DioException catch (retryError) {
      handler.next(retryError);
    } catch (_) {
      handler.next(err);
    }
  }

  Future<String?> _refreshToken(String? failedAuthorization) {
    final session = _currentSessionKey;
    if (_refreshSession != session) {
      _refreshSession = session;
      _refreshInFlight = null;
      _hasCompletedRefresh = false;
      _lastRefreshedToken = null;
    }
    final inFlight = _refreshInFlight;
    if (inFlight != null) return inFlight;

    if (_hasCompletedRefresh &&
        failedAuthorization == _tokenBeforeLastRefresh) {
      return Future<String?>.value(_lastRefreshedToken);
    }

    _tokenBeforeLastRefresh = failedAuthorization;
    _hasCompletedRefresh = false;
    final refresh = _authTokenProvider.getIdToken(forceRefresh: true);
    _refreshInFlight = refresh;
    return refresh
        .then((token) {
          if (_refreshSession == session &&
              _currentSessionKey == session &&
              token != null &&
              token.isNotEmpty) {
            _lastRefreshedToken = token;
            _hasCompletedRefresh = true;
          }
          return token;
        })
        .whenComplete(() {
          if (identical(_refreshInFlight, refresh)) {
            _refreshInFlight = null;
          }
        });
  }
}

class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('[API] ${options.method} ${options.path}');
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint(
        '[API] Error: status=${err.response?.statusCode} '
        'type=${err.type} cause=${err.error?.runtimeType} '
        'message=${err.message ?? err.error}',
      );
      // Diagnose the additive upload contract without logging response bodies,
      // credentials, signed URLs or user input from other validation errors.
      final data = err.response?.data;
      if (err.response?.statusCode == 400 &&
          err.requestOptions.uri.path.endsWith('/uploads/sessions') &&
          data is Map) {
        final message = data['message'];
        const unsupported = 'property client_operation_id should not exist';
        if (message == unsupported ||
            (message is List && message.contains(unsupported))) {
          debugPrint(
            '[UPLOAD] session_rejected reason=operation_identity_unsupported',
          );
        }
      }
    }
    handler.next(err);
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;
  final bool backendRejectedSession;

  const ApiException({
    required this.statusCode,
    required this.message,
    this.backendRejectedSession = false,
  });

  static ApiException? maybeFrom(Object error) {
    if (error is ApiException) {
      return error;
    }
    if (error is DioException) {
      return ApiException.fromDioError(error);
    }
    return null;
  }

  factory ApiException.fromDioError(DioException e) {
    final isNetwork = isOfflineError(e);
    final statusCode = isNetwork ? 0 : (e.response?.statusCode ?? 500);
    final data = e.response?.data;
    String? message;

    if (data is Map<String, dynamic>) {
      final msg = data['message'];
      if (msg is String && msg.trim().isNotEmpty) {
        message = msg.trim();
      }
      if (msg is List) {
        final joined = msg
            .whereType<Object>()
            .map((item) => item.toString().trim())
            .where((item) => item.isNotEmpty)
            .join(', ');
        if (joined.isNotEmpty) {
          message = joined;
        }
      }
    }

    message ??= e.message?.trim();
    message ??= e.response?.statusMessage?.trim();
    message ??= e.error?.toString().trim();
    message ??= 'Request failed';

    return ApiException(
      statusCode: statusCode,
      message: message,
      backendRejectedSession:
          e.requestOptions.extra['exom.auth.backendRejected'] == true,
    );
  }

  bool get isUnauthorized => statusCode == 401;
  bool get isLocked => statusCode == 423;
  bool get isNotFound => statusCode == 404;
  bool get isNetworkError => statusCode == 0;
  bool get isServerError => statusCode >= 500;

  @override
  String toString() => 'ApiException($statusCode): $message';
}
