import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:exom_app/core/api/api_client.dart';
import 'package:exom_app/core/auth/auth_token_provider.dart';
import 'package:exom_app/core/media/r2_reachability.dart';
import 'package:exom_app/core/services/managed_upload.dart';
import 'package:flutter_test/flutter_test.dart';

/// MF-UP-3/4/5: when the direct PUT to R2 fails for network reasons (or R2 is
/// already DOWN) the bytes go through `POST /uploads/sessions/<same id>/file`
/// of the same session, after reconciling with `complete`.
void main() {
  const r2Url =
      'https://bucket.account.r2.cloudflarestorage.com/feedback/object.mp4'
      '?X-Amz-Signature=synthetic';

  late Directory directory;
  late File file;
  late ApiClient api;
  late R2Reachability reachability;
  late Map<String, dynamic> saved;
  late List<String> phases;
  late List<String> requests;
  late List<String> operations;
  late List<Object?> proxyBodies;
  late bool current;
  late bool objectExists;
  late String uploadUrl;
  late Object? proxyError;
  late Object? Function(RequestOptions)? putBehavior;
  late int putCount;
  late List<Dio> clients;
  late DioException? Function(int call)? completeFailure;
  late int completeCount;
  late bool proxyThroughAdapter;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('exom-proxy-fallback-');
    file = await File('${directory.path}/evidence.mp4').writeAsBytes([1, 2, 3]);
    api = ApiClient(useAuth: false, baseUrl: 'https://api.invalid');
    reachability = R2Reachability();
    saved = {'generation': 0};
    phases = [];
    requests = [];
    operations = [];
    proxyBodies = [];
    current = true;
    objectExists = false;
    uploadUrl = r2Url;
    proxyError = null;
    putBehavior = null;
    putCount = 0;
    clients = [];
    completeFailure = null;
    completeCount = 0;
    proxyThroughAdapter = false;
    api.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add('${options.method} ${options.path}');
          Response<dynamic> ok(Object data) =>
              Response(requestOptions: options, statusCode: 200, data: data);
          DioException http(int status, Object data, {Headers? headers}) =>
              DioException.badResponse(
                statusCode: status,
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: status,
                  data: data,
                  headers: headers,
                ),
              );
          if (options.path == '/uploads/sessions') {
            operations.add(
              (options.data as Map)['client_operation_id'] as String,
            );
            handler.resolve(
              ok({
                'data': {
                  'upload_id': 'same-session',
                  'transport': 'direct',
                  'upload_url': uploadUrl,
                },
              }),
            );
          } else if (options.path ==
              '/uploads/sessions/same-session/complete') {
            final failure = completeFailure?.call(++completeCount);
            if (failure != null) {
              handler.reject(failure.copyWith(requestOptions: options));
            } else if (objectExists) {
              handler.resolve(ok({'file_url': 'r2://same-session'}));
            } else {
              handler.reject(http(404, {'code': 'UPLOAD_OBJECT_MISSING'}));
            }
          } else if (options.path == '/uploads/sessions/same-session/file') {
            proxyBodies.add(options.data);
            final error = proxyError;
            if (proxyThroughAdapter) {
              handler.next(options);
            } else if (error is DioException) {
              handler.reject(error.copyWith(requestOptions: options));
            } else if (error is int) {
              handler.reject(
                http(
                  error,
                  {'code': 'UPLOAD_PROXY_BUSY'},
                  headers: Headers.fromMap({
                    'retry-after': ['45'],
                  }),
                ),
              );
            } else {
              objectExists = true;
              handler.resolve(ok({'file_url': 'r2://same-session'}));
            }
          } else {
            handler.reject(http(404, {'code': 'UNEXPECTED_ROUTE'}));
          }
        },
      ),
    );
  });

  tearDown(() async {
    for (final client in clients) {
      client.close(force: true);
    }
    // A cancelled multipart send stops reading the body, but dio's FormData
    // finishes draining its file asynchronously; Windows keeps it locked
    // until then.
    for (var attempt = 0; ; attempt++) {
      try {
        await directory.delete(recursive: true);
        break;
      } on FileSystemException {
        if (attempt >= 20) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }
  });

  Dio transfer() {
    final dio = Dio()
      ..httpClientAdapter = _FakeAdapter((options) async {
        putCount++;
        requests.add('PUT r2');
        final behavior = putBehavior;
        final result = behavior?.call(options);
        if (result is Exception) throw result;
        if (result is Error) throw result;
        if (result is ResponseBody) return result;
        objectExists = true;
        return ResponseBody.fromString('', 200);
      });
    clients.add(dio);
    return dio;
  }

  ManagedUploadContext context({String operationId = 'stable-operation'}) =>
      ManagedUploadContext(
        operationId: operationId,
        checkpoint: saved,
        isCurrent: () => current,
        saveCheckpoint: (value) async {
          saved = value;
          phases.add(value['phase'] as String);
        },
      );

  Future<ManagedUploadResult> upload({R2Reachability? reach}) =>
      ManagedUploadTransport(
        api,
        transferClient: transfer(),
        reachability: reach ?? reachability,
      ).upload(
        file: file,
        contentType: 'video/mp4',
        purpose: 'FEEDBACK_VIDEO',
        context: context(),
      );

  Exception networkFailure(RequestOptions options) =>
      const SocketException('Connection reset by peer');

  test(
    'network failure of the PUT goes through the proxy of the same session',
    () async {
      putBehavior = networkFailure;
      final result = await upload();

      expect(result.uploadId, 'same-session');
      expect(result.fileUrl, 'r2://same-session');
      expect(putCount, 1);
      expect(operations, ['stable-operation:0']);
      expect(requests, [
        'POST /uploads/sessions',
        'POST /uploads/sessions/same-session/complete',
        'PUT r2',
        // Reconcile: R2 may have received the bytes before the reset.
        'POST /uploads/sessions/same-session/complete',
        'POST /uploads/sessions/same-session/file',
        'POST /uploads/sessions/same-session/complete',
      ]);
      final body = proxyBodies.single as FormData;
      expect(body.files.single.key, 'file');
      expect(body.files.single.value.length, 3);
      expect(
        phases,
        containsAllInOrder(['transfer_uncertain', 'transfer_proxy']),
      );
      expect(phases.last, 'completion_confirmed');
      expect(saved['upload_id'], 'same-session');
      expect(saved['generation'], 0);
      expect(reachability.isDown, isTrue);
      // The fallback URL is derived, never persisted.
      expect(
        saved.values.whereType<String>().where((v) => v.contains('/file')),
        isEmpty,
      );
    },
  );

  test('connect timeout of the PUT is a network failure too', () async {
    putBehavior = (options) => DioException.connectionTimeout(
      timeout: const Duration(seconds: 15),
      requestOptions: options,
    );
    await upload();
    expect(requests, contains('POST /uploads/sessions/same-session/file'));
  });

  test(
    'reconciliation that finds the object never resends the bytes',
    () async {
      putBehavior = (options) {
        // R2 stored the part but the response was lost.
        objectExists = true;
        return const SocketException('Connection reset by peer');
      };
      final result = await upload();
      expect(result.fileUrl, 'r2://same-session');
      expect(proxyBodies, isEmpty);
      expect(requests.where((r) => r.endsWith('/file')), isEmpty);
      expect(saved['phase'], 'completion_confirmed');
    },
  );

  test('a badResponse of the PUT never uses the proxy', () async {
    putBehavior = (options) => DioException.badResponse(
      statusCode: 403,
      requestOptions: options,
      response: Response(
        requestOptions: options,
        statusCode: 403,
        data: '<Code>AccessDenied</Code>',
      ),
    );
    await expectLater(
      upload(),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          403,
        ),
      ),
    );
    expect(proxyBodies, isEmpty);
    expect(reachability.isDown, isFalse);
    expect(saved['phase'], isNot('transfer_proxy'));
  });

  test(
    'an expired 403 renews the presigned URL instead of using the proxy',
    () async {
      var first = true;
      putBehavior = (options) {
        if (!first) return null;
        first = false;
        return DioException.badResponse(
          statusCode: 403,
          requestOptions: options,
          response: Response(
            requestOptions: options,
            statusCode: 403,
            data: '<Code>ExpiredRequest</Code>',
          ),
        );
      };
      final result = await upload();
      expect(result.uploadId, 'same-session');
      expect(putCount, 2);
      expect(proxyBodies, isEmpty);
      expect(operations, ['stable-operation:0', 'stable-operation:0']);
    },
  );

  test('with R2 already DOWN the bytes go straight to the proxy', () async {
    reachability.markDown();
    final result = await upload();
    expect(result.uploadId, 'same-session');
    expect(putCount, 0);
    expect(requests, [
      'POST /uploads/sessions',
      'POST /uploads/sessions/same-session/complete',
      'POST /uploads/sessions/same-session/file',
      'POST /uploads/sessions/same-session/complete',
    ]);
    expect(phases, contains('transfer_proxy'));
  });

  test(
    'a successful direct PUT keeps the normal path and closes DOWN probes',
    () async {
      final result = await upload();
      expect(result.uploadId, 'same-session');
      expect(putCount, 1);
      expect(proxyBodies, isEmpty);
      expect(phases, isNot(contains('transfer_proxy')));
    },
  );

  test(
    'network failure to a non-R2 host keeps today\'s behaviour (MF-D8)',
    () async {
      uploadUrl = 'https://storage.example.com/object?signature=x';
      putBehavior = networkFailure;
      await expectLater(upload(), throwsA(isA<DioException>()));
      expect(proxyBodies, isEmpty);
      expect(reachability.isDown, isFalse);
    },
  );

  group('resume after a crash in transfer_proxy (MF-UP-4)', () {
    setUp(() {
      saved = {
        'generation': 2,
        'phase': 'transfer_proxy',
        'upload_id': 'same-session',
        'session_attempted': true,
        'prepared_path': file.path,
        'prepared_content_type': 'video/mp4',
        'prepared_bytes': 3,
      };
    });

    test('keeps operation, generation and upload id and sends once', () async {
      // A new process: DOWN was not persisted, R2 is still blocked.
      putBehavior = networkFailure;
      final result = await upload();
      expect(result.uploadId, 'same-session');
      expect(operations, ['stable-operation:2']);
      expect(saved['generation'], 2);
      expect(saved['upload_id'], 'same-session');
      expect(requests.first, 'POST /uploads/sessions/same-session/complete');
      expect(requests.where((r) => r.endsWith('/file')), [
        'POST /uploads/sessions/same-session/file',
      ]);
    });

    test('object already stored: no session, no PUT, no proxy', () async {
      objectExists = true;
      final result = await upload();
      expect(result.fileUrl, 'r2://same-session');
      expect(requests, ['POST /uploads/sessions/same-session/complete']);
      expect(operations, isEmpty);
    });

    test('with R2 back, resuming transfer_proxy reconciles the same session '
        'and finishes with the direct PUT', () async {
      // Runs this build's code, not an older one: it only shows that a
      // persisted `transfer_proxy` keeps operation, generation and upload id
      // (sessionMayExist) and that a new process tries R2 first. Older builds
      // reading the phase rely on the same sessionMayExist rule.
      final result = await upload();
      expect(result.uploadId, 'same-session');
      expect(requests.first, 'POST /uploads/sessions/same-session/complete');
      expect(operations, ['stable-operation:2']);
      expect(putCount, 1);
      expect(proxyBodies, isEmpty);
    });

    test('never sends A evidence once the session is B', () async {
      putBehavior = (options) {
        // The user switches account while R2 is timing out.
        current = false;
        return const SocketException('Connection timed out');
      };
      await expectLater(
        upload(),
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.cancel,
          ),
        ),
      );
      expect(proxyBodies, isEmpty);
      expect(requests.where((r) => r.endsWith('/file')), isEmpty);
      expect(saved['upload_id'], 'same-session');
    });
  });

  test(
    'session change after saving transfer_proxy stops before sending',
    () async {
      reachability.markDown();
      final transport = ManagedUploadTransport(
        api,
        transferClient: transfer(),
        reachability: reachability,
      );
      await expectLater(
        transport.upload(
          file: file,
          contentType: 'video/mp4',
          purpose: 'FEEDBACK_VIDEO',
          context: ManagedUploadContext(
            operationId: 'stable-operation',
            checkpoint: saved,
            isCurrent: () => current,
            saveCheckpoint: (value) async {
              saved = value;
              if (value['phase'] == 'transfer_proxy') current = false;
            },
          ),
        ),
        throwsA(isA<DioException>()),
      );
      expect(proxyBodies, isEmpty);
      expect(saved['phase'], 'transfer_proxy');
      expect(saved['upload_id'], 'same-session');
    },
  );

  test(
    '503 from the proxy is retryable and keeps the checkpoint and file (MF-UP-5)',
    () async {
      putBehavior = networkFailure;
      proxyError = 503;
      late DioException thrown;
      try {
        await upload();
        fail('expected the proxy 503');
      } on DioException catch (error) {
        thrown = error;
      }
      expect(thrown.response?.statusCode, 503);
      expect(managedUploadRetryAfter(thrown), const Duration(seconds: 45));
      expect(saved['upload_id'], 'same-session');
      expect(saved['generation'], 0);
      expect(saved['phase'], 'transfer_proxy');
      expect(await file.exists(), isTrue);
      // A server answer is not proof that R2 came back or that we are offline.
      expect(reachability.isDown, isTrue);

      // Next queue attempt: same session, still through the proxy, no new object.
      proxyError = null;
      final result = await upload();
      expect(result.uploadId, 'same-session');
      expect(operations, ['stable-operation:0', 'stable-operation:0']);
      expect(putCount, 1);
      expect(proxyBodies, hasLength(2));
    },
  );

  test(
    'network failure of the proxy resets DOWN so R2 is tried first next time',
    () async {
      putBehavior = networkFailure;
      proxyError = DioException.connectionError(
        requestOptions: RequestOptions(path: '/'),
        reason: 'offline',
      );
      await expectLater(upload(), throwsA(isA<DioException>()));
      expect(reachability.isDown, isFalse);
      expect(saved['upload_id'], 'same-session');
    },
  );

  DioException offline(int call) => DioException.connectionError(
    requestOptions: RequestOptions(path: '/'),
    reason: 'offline',
  );

  test('network failure of the reconciliation after DOWN resets it', () async {
    putBehavior = networkFailure;
    // Call 1 reconciles the new session; call 2 follows markDown().
    completeFailure = (call) => call == 2 ? offline(call) : null;
    await expectLater(
      upload(),
      throwsA(
        isA<DioException>().having(
          (e) => e.type,
          'type',
          DioExceptionType.connectionError,
        ),
      ),
    );
    expect(completeCount, 2);
    expect(proxyBodies, isEmpty);
    // Offline device, not an R2 block: reads must try R2 first again.
    expect(reachability.isDown, isFalse);
    expect(saved['upload_id'], 'same-session');
    expect(saved['phase'], 'completion_reconciling');
  });

  test('network failure of complete after the proxy resets DOWN', () async {
    reachability.markDown();
    // Call 1 reconciles; call 2 confirms the bytes sent through the proxy.
    completeFailure = (call) => call == 2 ? offline(call) : null;
    await expectLater(upload(), throwsA(isA<DioException>()));
    expect(proxyBodies, hasLength(1));
    expect(reachability.isDown, isFalse);
    expect(saved['upload_id'], 'same-session');
  });

  test('an HTTP failure of the reconciliation after DOWN keeps DOWN', () async {
    putBehavior = networkFailure;
    completeFailure = (call) {
      if (call != 2) return null;
      final options = RequestOptions(path: '/');
      return DioException.badResponse(
        statusCode: 500,
        requestOptions: options,
        response: Response(requestOptions: options, statusCode: 500),
      );
    };
    await expectLater(upload(), throwsA(isA<DioException>()));
    // The API answered: the device is online and R2 is still unreachable.
    expect(reachability.isDown, isTrue);
  });

  test(
    'a session change mid proxy send cancels without applying the answer',
    () async {
      reachability.markDown();
      proxyThroughAdapter = true;
      var chunks = 0;
      final adapter = _FakeAdapter(
        (options) async {
          // The server would store the part and answer 200.
          objectExists = true;
          return ResponseBody.fromString(
            '{"file_url":"r2://same-session"}',
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        },
        onChunk: () {
          // The user switches account while the multipart body is being sent.
          if (++chunks == 1) current = false;
        },
      );
      api.dio.httpClientAdapter = adapter;
      await expectLater(
        upload(),
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.cancel,
          ),
        ),
      );
      // Cancelled by onSendProgress while the body was being sent.
      expect(chunks, greaterThanOrEqualTo(1));
      expect(adapter.cancelled, isTrue);
      // Nothing after the cancelled send: no complete, nothing as account B.
      expect(requests.last, 'POST /uploads/sessions/same-session/file');
      expect(requests.where((r) => r.endsWith('/file')), hasLength(1));
      expect(saved['phase'], 'transfer_proxy');
      expect(saved['file_url'], isNull);
    },
  );

  group('managedUploadRetryAfter', () {
    DioException withHeader(String? value, {int status = 503}) {
      final options = RequestOptions(path: '/x');
      return DioException.badResponse(
        statusCode: status,
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: status,
          headers: Headers.fromMap({
            if (value != null) 'retry-after': [value],
          }),
        ),
      );
    }

    test('reads seconds and HTTP dates, capped at one hour', () {
      expect(
        managedUploadRetryAfter(withHeader('120')),
        const Duration(seconds: 120),
      );
      expect(
        managedUploadRetryAfter(withHeader('999999')),
        const Duration(hours: 1),
      );
      final date = HttpDate.format(
        DateTime.now().toUtc().add(const Duration(minutes: 10)),
      );
      final parsed = managedUploadRetryAfter(withHeader(date))!;
      expect(parsed.inSeconds, inInclusiveRange(590, 600));
    });

    test('ignores missing, invalid or non-throttling answers', () {
      expect(managedUploadRetryAfter(withHeader(null)), isNull);
      expect(managedUploadRetryAfter(withHeader('soon')), isNull);
      expect(managedUploadRetryAfter(withHeader('-5')), isNull);
      expect(managedUploadRetryAfter(withHeader('60', status: 400)), isNull);
      expect(managedUploadRetryAfter(StateError('x')), isNull);
    });
  });

  test(
    'a 401 on the proxy refreshes the token and resends the bytes once',
    () async {
      final provider = _RefreshingTokenProvider();
      final authed = ApiClient(
        baseUrl: 'https://api.invalid',
        authTokenProvider: provider,
      );
      final adapter = _ProxyApiAdapter();
      authed.dio.httpClientAdapter = adapter;
      reachability.markDown();
      final result =
          await ManagedUploadTransport(
            authed,
            transferClient: transfer(),
            reachability: reachability,
          ).upload(
            file: file,
            contentType: 'video/mp4',
            purpose: 'FEEDBACK_VIDEO',
            context: context(),
          );
      expect(result.uploadId, 'same-session');
      expect(result.fileUrl, 'r2://same-session');
      expect(provider.forcedRefreshes, 1);
      // Rejected send, then the retry with a rebuilt multipart body.
      expect(adapter.fileAuthorizations, ['Bearer stale', 'Bearer fresh']);
      expect(adapter.fileBodies, [
        adapter.fileBodies.first,
        adapter.fileBodies.first,
      ]);
      expect(adapter.fileBodies.first, contains('\r\n\x01\x02\x03\r\n'));
      // Same session, same part: one object.
      expect(adapter.storedObjects, 1);
      expect(adapter.createdSessions, 1);
      expect(saved['phase'], 'completion_confirmed');
    },
  );

  test(
    'a multipart body that cannot be resent is a retryable local failure',
    () {
      final form = FormData.fromMap({
        'file': MultipartFile.fromBytes([1]),
      });
      form.finalize();
      final replay = DioException(
        requestOptions: RequestOptions(
          path: '/uploads/sessions/x/file',
          data: form,
        ),
        error: StateError('The FormData has already been finalized.'),
      );
      expect(isManagedUploadBodyReplayFailure(replay), isTrue);
      expect(
        isManagedUploadBodyReplayFailure(
          DioException(
            requestOptions: RequestOptions(path: '/uploads/sessions'),
            error: StateError('other'),
          ),
        ),
        isFalse,
      );
      expect(isManagedUploadBodyReplayFailure(StateError('x')), isFalse);
    },
  );
}

class _RefreshingTokenProvider implements AuthTokenProvider {
  String _token = 'stale';
  int forcedRefreshes = 0;

  @override
  LocalAuthSession get currentSession => const LocalAuthSession(uid: 'A');

  @override
  Future<String?> getIdToken({bool forceRefresh = false}) async {
    if (forceRefresh) {
      forcedRefreshes++;
      _token = 'fresh';
    }
    return _token;
  }
}

/// Real API client path: auth interceptor plus a multipart body read to the
/// end, so a reused (already finalized) [FormData] would fail the retry.
class _ProxyApiAdapter implements HttpClientAdapter {
  final fileAuthorizations = <Object?>[];
  final fileBodies = <String>[];
  int storedObjects = 0;
  int createdSessions = 0;

  ResponseBody _json(int status, String body) => ResponseBody.fromString(
    body,
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = <int>[];
    if (requestStream != null) {
      await for (final chunk in requestStream) {
        bytes.addAll(chunk);
      }
    }
    final path = options.uri.path;
    if (path.endsWith('/uploads/sessions')) {
      createdSessions++;
      return _json(
        200,
        '{"data":{"upload_id":"same-session","transport":"direct",'
        '"upload_url":"https://bucket.account.r2.cloudflarestorage.com/o"}}',
      );
    }
    if (path.endsWith('/uploads/sessions/same-session/complete')) {
      return storedObjects > 0
          ? _json(200, '{"file_url":"r2://same-session"}')
          : _json(404, '{"code":"UPLOAD_OBJECT_MISSING"}');
    }
    if (path.endsWith('/uploads/sessions/same-session/file')) {
      fileAuthorizations.add(options.headers['Authorization']);
      fileBodies.add(String.fromCharCodes(bytes));
      if (options.headers['Authorization'] != 'Bearer fresh') {
        return _json(401, '{"code":"UNAUTHORIZED"}');
      }
      // The API writes the same part of the same multipart upload.
      storedObjects = 1;
      return _json(200, '{"file_url":"r2://same-session"}');
    }
    return _json(404, '{"code":"UNEXPECTED_ROUTE"}');
  }

  @override
  void close({bool force = false}) {}
}

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.respond, {this.onChunk});

  final Future<ResponseBody> Function(RequestOptions options) respond;
  final void Function()? onChunk;

  /// True once a request was cancelled before its body was fully read.
  bool cancelled = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (requestStream != null) {
      // Like the real adapter, a cancelled request stops reading the body
      // (which also closes the file being streamed).
      final done = Completer<void>();
      final subscription = requestStream.listen(
        (_) => onChunk?.call(),
        onError: (Object _) {
          if (!done.isCompleted) done.complete();
        },
        onDone: () {
          if (!done.isCompleted) done.complete();
        },
      );
      unawaited(
        cancelFuture?.whenComplete(() async {
          if (done.isCompleted) return;
          cancelled = true;
          await subscription.cancel();
          if (!done.isCompleted) done.complete();
        }),
      );
      await done.future;
    }
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}
