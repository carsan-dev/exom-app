// MF-APP-5 (docs/plans/media-fallback-api.md, MF-D12): the exercise video
// opens the API fallback when R2 cannot be reached, and only then.

import 'package:dio/dio.dart';
import 'package:exom_app/core/media/media_fallback_url.dart';
import 'package:exom_app/core/media/r2_reachability.dart';
import 'package:exom_app/core/widgets/loading_widget.dart';
import 'package:exom_app/features/trainings/presentation/pages/exercise_video_player_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/widgets/exom_component_harness.dart';
import 'exercise_video_player_harness.dart';

const _apiBase = 'https://api.exommethod.com/api/v1';
final _r2 = Uri.parse(
  'https://exom-media.abc123.r2.cloudflarestorage.com/exercises/e1/v.mp4'
  '?X-Amz-Date=20261129T100000Z&X-Amz-Expires=21600&X-Amz-Signature=aaaa',
);
final _fallback = Uri.parse(
  MediaFallbackUrl.fallbackFor(_r2.toString(), apiBaseUrl: _apiBase)!,
);

/// A controller whose initialize() fails like an unreachable host.
class _FailingVideoController extends FakeVideoController {
  @override
  Future<void> initialize() async {
    throw PlatformException(code: 'VideoError', message: 'Source error');
  }
}

/// Dio transport double for the R2 probe.
class _ProbeAdapter implements HttpClientAdapter {
  _ProbeAdapter(this.answer);

  /// Returns the response, or throws the transport error.
  final ResponseBody Function(RequestOptions options) answer;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return answer(options);
  }

  @override
  void close({bool force = false}) {}
}

Future<List<Uri>> _pumpVideo(
  WidgetTester tester, {
  required Uri uri,
  required R2Reachability reachability,
  required _ProbeAdapter probe,
  required bool Function(Uri uri) fails,
}) async {
  final opened = <Uri>[];
  await pumpComponent(
    tester,
    ExerciseVideoPlayerPage(
      title: 'Sentadilla',
      videoUri: uri,
      controllerFactory: (uri) {
        opened.add(uri);
        return fails(uri) ? _FailingVideoController() : FakeVideoController();
      },
      reachability: reachability,
      probeAdapter: probe,
      apiBaseUrl: _apiBase,
    ),
    wrapInScaffold: false,
  );
  // The probe runs on a real Dio: let its timers and futures settle.
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  return opened;
}

void main() {
  late R2Reachability reachability;

  setUp(() => reachability = R2Reachability());

  testWidgets('initialize fails + probe network error: retries the fallback', (
    tester,
  ) async {
    final probe = _ProbeAdapter(
      (options) => throw DioException.connectionTimeout(
        timeout: r2ProbeTimeout,
        requestOptions: options,
      ),
    );

    final opened = await _pumpVideo(
      tester,
      uri: _r2,
      reachability: reachability,
      probe: probe,
      fails: (uri) => uri == _r2,
    );

    expect(opened, <Uri>[_r2, _fallback]);
    expect(reachability.isDown, isTrue);
    expect(find.byType(ErrorWidget2), findsNothing);
    expect(find.byType(VideoPlayer), findsOneWidget);
    // The probe asks R2 for one byte with a 5 s connect timeout.
    expect(probe.requests.single.uri, _r2);
    expect(probe.requests.single.headers['Range'], 'bytes=0-0');
    expect(probe.requests.single.method, 'GET');
    expect(probe.requests.single.connectTimeout, const Duration(seconds: 5));
  });

  testWidgets('probe answered 403: shows the current error, no fallback', (
    tester,
  ) async {
    final probe = _ProbeAdapter(
      (_) => ResponseBody.fromBytes(const <int>[], 403),
    );

    final opened = await _pumpVideo(
      tester,
      uri: _r2,
      reachability: reachability,
      probe: probe,
      fails: (uri) => uri == _r2,
    );

    expect(opened, <Uri>[_r2]);
    expect(reachability.isDown, isFalse);
    expect(find.byType(ErrorWidget2), findsOneWidget);
  });

  testWidgets('fallback also fails: shows the current error once', (
    tester,
  ) async {
    final probe = _ProbeAdapter(
      (options) => throw DioException.connectionError(
        requestOptions: options,
        reason: 'reset',
      ),
    );

    final opened = await _pumpVideo(
      tester,
      uri: _r2,
      reachability: reachability,
      probe: probe,
      fails: (_) => true,
    );

    expect(opened, <Uri>[_r2, _fallback]);
    expect(find.byType(ErrorWidget2), findsOneWidget);
    // The fallback failing resets the breaker: the next video tries R2 first.
    expect(reachability.isDown, isFalse);
    expect(reachability.route(), R2Route.primary);
  });

  testWidgets('fallback fails while R2 was DOWN: breaker is reset', (
    tester,
  ) async {
    reachability.markDown();
    final probe = _ProbeAdapter(
      (options) => throw DioException.connectionError(
        requestOptions: options,
        reason: 'reset',
      ),
    );

    final opened = await _pumpVideo(
      tester,
      uri: _r2,
      reachability: reachability,
      probe: probe,
      fails: (_) => true,
    );

    expect(opened, <Uri>[_fallback]);
    expect(reachability.isDown, isFalse);
    expect(reachability.route(), R2Route.primary);
  });

  testWidgets('with R2 DOWN the video opens the fallback directly', (
    tester,
  ) async {
    reachability.markDown();
    final probe = _ProbeAdapter(
      (_) => ResponseBody.fromBytes(const <int>[0], 206),
    );

    final opened = await _pumpVideo(
      tester,
      uri: _r2,
      reachability: reachability,
      probe: probe,
      fails: (uri) => uri == _r2,
    );

    expect(opened, <Uri>[_fallback]);
    expect(probe.requests, isEmpty);
    expect(find.byType(VideoPlayer), findsOneWidget);
  });

  testWidgets('a non-R2 video never probes nor falls back', (tester) async {
    final external = Uri.parse('https://video.example.test/clip.mp4');
    final probe = _ProbeAdapter(
      (options) => throw DioException.connectionTimeout(
        timeout: r2ProbeTimeout,
        requestOptions: options,
      ),
    );

    final opened = await _pumpVideo(
      tester,
      uri: external,
      reachability: reachability,
      probe: probe,
      fails: (_) => true,
    );

    expect(opened, <Uri>[external]);
    expect(probe.requests, isEmpty);
    expect(find.byType(ErrorWidget2), findsOneWidget);
  });
}
