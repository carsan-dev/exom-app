import 'dart:io';

import 'package:dio/dio.dart';
import 'package:exom_app/features/feedback/services/feedback_upload_queue_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'feedback_upload_queue_service_test.dart' as fixtures;

/// MF-UP-5: a 503/429 from the upload proxy (API cap or kill switch) keeps
/// the entry retryable with its evidence, and honours `Retry-After`.
void main() {
  DioException throttled(int status, String retryAfter) {
    final options = RequestOptions(path: '/uploads/sessions/same/file');
    return DioException.badResponse(
      statusCode: status,
      requestOptions: options,
      response: Response(
        requestOptions: options,
        statusCode: status,
        data: {'code': 'UPLOAD_PROXY_BUSY'},
        headers: Headers.fromMap({
          'retry-after': [retryAfter],
        }),
      ),
    );
  }

  Future<
    ({
      fixtures.FakeFeedbackQueueStorage storage,
      fixtures.FakeFeedbackRepository repository,
      File file,
    })
  >
  run(Object error, {int attempts = 0}) async {
    final directory = await Directory.systemTemp.createTemp(
      'exom-proxy-retry-after-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = await File('${directory.path}/evidence.mp4').writeAsBytes([1]);
    final storage = fixtures.FakeFeedbackQueueStorage([
      {
        'id': 'same-operation',
        'file_path': file.path,
        'content_type': 'video/mp4',
        'media_type': 'VIDEO',
        'status': 'queued',
        'attempts': attempts,
        'upload_checkpoint': {
          'generation': 1,
          'upload_id': 'same-session',
          'phase': 'transfer_proxy',
        },
      },
    ]);
    final repository = fixtures.FakeFeedbackRepository(uploadError: error);
    final service = FeedbackUploadQueueService(
      repository,
      storage,
      fixtures.FakeOfflineSyncService(storage),
      isAuthenticated: () => true,
    );
    addTearDown(service.dispose);
    await service.processQueue();
    return (storage: storage, repository: repository, file: file);
  }

  Duration delayOf(Map<String, dynamic> item) => DateTime.parse(
    item['next_attempt_at'] as String,
  ).difference(DateTime.now());

  for (final status in [503, 429]) {
    test('$status keeps the evidence queued and waits Retry-After', () async {
      final result = await run(throttled(status, '900'));
      final item = result.storage.queue.single;
      expect(result.repository.uploadCalls, 1);
      expect(result.repository.createCalls, 0);
      expect(item['status'], 'queued');
      expect(item['last_http_status'], status);
      expect(item['upload_checkpoint'], {
        'generation': 1,
        'upload_id': 'same-session',
        'phase': 'transfer_proxy',
      });
      expect(await result.file.exists(), isTrue);
      // First attempt backs off 30 s; the server asked for 15 min.
      expect(delayOf(item).inSeconds, inInclusiveRange(880, 900));
    });
  }

  test('a multipart body that could not be resent stays queued', () async {
    // A finalized FormData reused by a retry: nothing reached the server.
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes([1]),
    });
    form.finalize();
    final result = await run(
      DioException(
        requestOptions: RequestOptions(
          path: '/uploads/sessions/same-session/file',
          data: form,
        ),
        error: StateError('The FormData has already been finalized.'),
      ),
    );
    final item = result.storage.queue.single;
    expect(item['status'], 'queued');
    expect(item['next_attempt_at'], isNotNull);
    // A local failure, not shown as a connectivity problem.
    expect(item['last_error'], 'upload_local_failure');
    expect(await result.file.exists(), isTrue);
  });

  test('a shorter Retry-After never shortens the queue backoff', () async {
    final result = await run(throttled(503, '5'), attempts: 3);
    final item = result.storage.queue.single;
    expect(item['status'], 'queued');
    expect(delayOf(item).inSeconds, inInclusiveRange(3590, 3600));
  });
}
