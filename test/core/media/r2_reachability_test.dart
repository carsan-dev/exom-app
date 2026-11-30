import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:exom_app/core/media/r2_reachability.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  probeTests();
  // MF-APP-3: DOWN for 10 minutes, then one half-open probe.
  group('R2Reachability', () {
    late DateTime now;
    late R2Reachability reachability;

    setUp(() {
      now = DateTime.utc(2026, 11, 29, 18);
      reachability = R2Reachability(clock: () => now);
    });

    test('starts up: media try R2', () {
      expect(reachability.isDown, isFalse);
      expect(reachability.route(), R2Route.primary);
    });

    test('DOWN sends every medium to the fallback for 10 minutes', () {
      reachability.markDown();
      expect(reachability.isDown, isTrue);
      for (var i = 0; i < 5; i++) {
        expect(reachability.route(), R2Route.fallback);
      }
      now = now.add(const Duration(minutes: 9, seconds: 59));
      expect(reachability.route(), R2Route.fallback);
    });

    test('after 10 minutes one probe tries R2, the rest wait on it', () {
      reachability.markDown();
      now = now.add(const Duration(minutes: 10));
      expect(reachability.isDown, isFalse);
      expect(reachability.route(), R2Route.primary);
      // The probe is in flight: the others keep using the fallback.
      expect(reachability.route(), R2Route.fallback);
      expect(reachability.route(), R2Route.fallback);
    });

    test('a reachable probe closes the breaker', () {
      reachability.markDown();
      now = now.add(const Duration(minutes: 10));
      expect(reachability.route(), R2Route.primary);
      reachability.reportReachable();
      expect(reachability.route(), R2Route.primary);
      expect(reachability.route(), R2Route.primary);
    });

    test('a failed probe opens it again for 10 minutes', () {
      reachability.markDown();
      now = now.add(const Duration(minutes: 10));
      expect(reachability.route(), R2Route.primary);
      reachability.markDown();
      expect(reachability.route(), R2Route.fallback);
      now = now.add(const Duration(minutes: 9));
      expect(reachability.route(), R2Route.fallback);
    });

    test('reset clears DOWN and the half-open probe', () {
      reachability.markDown();
      reachability.reset();
      expect(reachability.isDown, isFalse);
      expect(reachability.route(), R2Route.primary);
      expect(reachability.route(), R2Route.primary);

      reachability.markDown();
      now = now.add(const Duration(minutes: 10));
      expect(reachability.route(), R2Route.primary); // probe in flight
      expect(reachability.route(), R2Route.fallback);
      reachability.reset();
      expect(reachability.route(), R2Route.primary);
      expect(reachability.route(), R2Route.primary);
    });

    test('a probe that never reports frees the slot after its lease', () {
      reachability.markDown();
      now = now.add(const Duration(minutes: 10));
      expect(reachability.route(), R2Route.primary);
      now = now.add(const Duration(seconds: 15));
      expect(reachability.route(), R2Route.primary);
    });
  });

  // MF-D8: only network failures justify the fallback.
  group('isNetworkFailure', () {
    final network = <String, Object>{
      'SocketException': const SocketException('Connection refused'),
      'HandshakeException': const HandshakeException('reset'),
      'TlsException': const TlsException('bad'),
      'TimeoutException': TimeoutException('connect'),
      'HttpException without status': const HttpException(
        'Connection closed before full header was received',
      ),
      'Dio connectionTimeout': DioException.connectionTimeout(
        timeout: const Duration(seconds: 5),
        requestOptions: RequestOptions(),
      ),
      'Dio connectionError': DioException.connectionError(
        requestOptions: RequestOptions(),
        reason: 'reset',
      ),
      'Dio unknown wrapping SocketException': DioException(
        requestOptions: RequestOptions(),
        error: const SocketException('reset'),
      ),
      'Dio badCertificate': DioException.badCertificate(
        requestOptions: RequestOptions(),
      ),
    };
    final notNetwork = <String, Object>{
      'HttpExceptionWithStatus 403': const HttpExceptionWithStatus(
        403,
        'Invalid statusCode: 403',
      ),
      'HttpExceptionWithStatus 404': const HttpExceptionWithStatus(
        404,
        'Invalid statusCode: 404',
      ),
      'HttpExceptionWithStatus 503': const HttpExceptionWithStatus(
        503,
        'Invalid statusCode: 503',
      ),
      'Dio badResponse 403': DioException.badResponse(
        statusCode: 403,
        requestOptions: RequestOptions(),
        response: Response<void>(
          requestOptions: RequestOptions(),
          statusCode: 403,
        ),
      ),
      'Dio cancel': DioException.requestCancelled(
        requestOptions: RequestOptions(),
        reason: null,
      ),
      'Dio unknown wrapping a FormatException': DioException(
        requestOptions: RequestOptions(),
        error: const FormatException('x'),
      ),
      'decode error': Exception('Invalid image data'),
      'FormatException': const FormatException('x'),
      'StateError': StateError('x'),
    };
    network.forEach((name, error) {
      test('$name is a network failure', () {
        expect(isNetworkFailure(error), isTrue);
      });
    });
    notNetwork.forEach((name, error) {
      test('$name is not a network failure', () {
        expect(isNetworkFailure(error), isFalse);
      });
    });
  });
}

/// Dio transport double for [probeR2].
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.answer);

  final Future<ResponseBody> Function(RequestOptions options) answer;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => answer(options);

  @override
  void close({bool force = false}) {}
}

void probeTests() {
  group('probeR2', () {
    final uri = Uri.parse('https://b.abc.r2.cloudflarestorage.com/v.mp4');

    test(
      'R2 ignoring Range: reachable, body cancelled not downloaded',
      () async {
        var cancelled = false;
        var chunks = 0;
        // An endless "video": downloading it to memory would never finish.
        late StreamController<Uint8List> body;
        body = StreamController<Uint8List>(
          onListen: () {
            void push() {
              if (body.isClosed || body.isPaused) return;
              chunks++;
              body.add(Uint8List(1024));
              Timer(const Duration(milliseconds: 1), push);
            }

            push();
          },
          onCancel: () => cancelled = true,
        );
        final adapter = _FakeAdapter(
          (_) async => ResponseBody(body.stream, 200),
        );

        final result = await probeR2(
          uri,
          adapter: adapter,
        ).timeout(const Duration(seconds: 2));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(result, R2ProbeResult.reachable);
        expect(cancelled, isTrue);
        expect(chunks, lessThan(50));
      },
    );

    test('network failure is unreachable, HTTP status is reachable', () async {
      final down = _FakeAdapter(
        (options) async => throw DioException.connectionError(
          requestOptions: options,
          reason: 'reset',
        ),
      );
      expect(await probeR2(uri, adapter: down), R2ProbeResult.unreachable);

      final forbidden = _FakeAdapter(
        (_) async => ResponseBody.fromBytes(const <int>[], 403),
      );
      expect(await probeR2(uri, adapter: forbidden), R2ProbeResult.reachable);
    });
  });
}
