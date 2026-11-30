import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:exom_app/core/media/exom_network_image.dart';
import 'package:exom_app/core/media/media_fallback_url.dart';
import 'package:exom_app/core/media/r2_reachability.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';

const _apiBase = 'https://api.exommethod.com/api/v1';
const _r2 =
    'https://exom-media.abc123.r2.cloudflarestorage.com/progress/u1/p.png'
    '?X-Amz-Date=20261129T100000Z&X-Amz-Expires=21600&X-Amz-Signature=aaaa';
const _r2OtherSignature =
    'https://exom-media.abc123.r2.cloudflarestorage.com/progress/u1/p.png'
    '?X-Amz-Date=20261129T120000Z&X-Amz-Expires=21600&X-Amz-Signature=bbbb';
const _key = 'r2:exom-media/progress/u1/p.png';
final _fallback = MediaFallbackUrl.fallbackFor(_r2, apiBaseUrl: _apiBase)!;

/// A 1x1 transparent PNG.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

/// Cache manager double: answers per URL and records every (url, key) asked.
class _FakeCacheManager extends Fake implements BaseCacheManager {
  _FakeCacheManager(this.respond);

  final FutureOr<FileResponse> Function(String url) respond;
  final List<(String, String?)> calls = <(String, String?)>[];

  @override
  Stream<FileResponse> getFileStream(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
  }) {
    calls.add((url, key));
    return Stream<FileResponse>.fromFuture(Future.sync(() => respond(url)));
  }
}

Future<FileInfo> _pngFile(String url) async {
  final file = await MemoryCacheSystem().createFile('p.png');
  await file.writeAsBytes(_png);
  return FileInfo(
    file,
    FileSource.Online,
    DateTime.now().add(const Duration(days: 7)),
    url,
  );
}

Future<void> _pumpImage(
  WidgetTester tester, {
  required String url,
  required BaseCacheManager cacheManager,
  required R2Reachability reachability,
  bool withErrorWidget = true,
  Key? key,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: SizedBox(
        width: 100,
        height: 100,
        child: ExomNetworkImage(
          key: key,
          imageUrl: url,
          fit: BoxFit.cover,
          placeholder: (_, _) => const Text('loading'),
          errorWidget: withErrorWidget
              ? (_, _, _) => const Text('error')
              : null,
          cacheManager: cacheManager,
          reachability: reachability,
          apiBaseUrl: _apiBase,
        ),
      ),
    ),
  );
}

/// Lets the fake streams, the image decode and the fallback switch settle.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
}

bool _imagePainted(WidgetTester tester) => tester
    .widgetList<RawImage>(find.byType(RawImage))
    .any((raw) => raw.image != null);

void main() {
  late R2Reachability reachability;

  setUp(() {
    reachability = R2Reachability();
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
  });

  // MF-APP-2: a network failure against R2 loads the API fallback with the
  // same cache key and marks R2 DOWN.
  for (final entry in <String, Object>{
    'SocketException': const SocketException('Connection timed out'),
    'HandshakeException': const HandshakeException('Connection reset'),
    'TimeoutException': TimeoutException('connect'),
  }.entries) {
    testWidgets('${entry.key} on R2 loads the fallback with the same key', (
      tester,
    ) async {
      final manager = _FakeCacheManager((url) {
        if (url == _r2) throw entry.value;
        return _pngFile(url);
      });

      await _pumpImage(
        tester,
        url: _r2,
        cacheManager: manager,
        reachability: reachability,
      );
      await _settle(tester);

      expect(manager.calls, <(String, String?)>[
        (_r2, _key),
        (_fallback, _key),
      ]);
      expect(reachability.isDown, isTrue);
      expect(find.text('error'), findsNothing);
      expect(_imagePainted(tester), isTrue);
    });
  }

  testWidgets('without an errorWidget the network failure still falls back', (
    tester,
  ) async {
    final manager = _FakeCacheManager((url) {
      if (url == _r2) throw const SocketException('reset');
      return _pngFile(url);
    });

    await _pumpImage(
      tester,
      url: _r2,
      cacheManager: manager,
      reachability: reachability,
      withErrorWidget: false,
    );
    await _settle(tester);

    expect(manager.calls, <(String, String?)>[(_r2, _key), (_fallback, _key)]);
    expect(_imagePainted(tester), isTrue);
  });

  for (final status in <int>[403, 404, 500]) {
    testWidgets('HTTP $status from R2 shows the current error, no fallback', (
      tester,
    ) async {
      final manager = _FakeCacheManager(
        (url) => throw HttpExceptionWithStatus(status, 'Invalid statusCode'),
      );

      await _pumpImage(
        tester,
        url: _r2,
        cacheManager: manager,
        reachability: reachability,
      );
      await _settle(tester);

      expect(manager.calls, <(String, String?)>[(_r2, _key)]);
      expect(reachability.isDown, isFalse);
      expect(find.text('error'), findsOneWidget);
    });
  }

  testWidgets('a failing fallback shows the current error once', (
    tester,
  ) async {
    final manager = _FakeCacheManager((url) {
      if (url == _r2) throw const SocketException('reset');
      throw const HttpExceptionWithStatus(503, 'Invalid statusCode: 503');
    });

    await _pumpImage(
      tester,
      url: _r2,
      cacheManager: manager,
      reachability: reachability,
    );
    await _settle(tester);

    expect(manager.calls, <(String, String?)>[(_r2, _key), (_fallback, _key)]);
    expect(find.text('error'), findsOneWidget);
    // The fallback failing resets the breaker: R2 is not stuck DOWN.
    expect(reachability.isDown, isFalse);
  });

  testWidgets('after a failing fallback the next image tries R2 first', (
    tester,
  ) async {
    const other =
        'https://exom-media.abc123.r2.cloudflarestorage.com/progress/u1/q.png'
        '?X-Amz-Signature=cccc';
    var offline = true;
    final manager = _FakeCacheManager((url) {
      if (offline) throw const SocketException('offline');
      return _pngFile(url);
    });

    await _pumpImage(
      tester,
      url: _r2,
      cacheManager: manager,
      reachability: reachability,
    );
    await _settle(tester);
    expect(manager.calls.map((c) => c.$1), <String>[_r2, _fallback]);
    expect(reachability.isDown, isFalse);

    // The network is back: the next image goes to R2, not straight to the API.
    offline = false;
    manager.calls.clear();
    await _pumpImage(
      tester,
      url: other,
      cacheManager: manager,
      reachability: reachability,
      key: const ValueKey<String>('next'),
    );
    await _settle(tester);

    expect(manager.calls.first.$1, other);
    expect(_imagePainted(tester), isTrue);
  });

  // MF-APP-3: with R2 DOWN the next image goes straight to the fallback.
  testWidgets('with R2 DOWN the image skips R2 (0 attempts)', (tester) async {
    reachability.markDown();
    final manager = _FakeCacheManager(_pngFile);

    await _pumpImage(
      tester,
      url: _r2,
      cacheManager: manager,
      reachability: reachability,
    );
    await _settle(tester);

    expect(manager.calls, <(String, String?)>[(_fallback, _key)]);
    expect(_imagePainted(tester), isTrue);
  });

  testWidgets('non-R2 URLs keep the plain CachedNetworkImage', (tester) async {
    const external = 'https://cdn.example.com/a.jpg';
    final manager = _FakeCacheManager(_pngFile);

    await _pumpImage(
      tester,
      url: external,
      cacheManager: manager,
      reachability: reachability,
    );

    final inner = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(inner.imageUrl, external);
    expect(inner.cacheKey, isNull);
    expect(inner.cacheManager, isNull);
    expect(manager.calls, isEmpty);
  });

  testWidgets('R2 URLs use the stable key and the media cache manager', (
    tester,
  ) async {
    final manager = _FakeCacheManager(_pngFile);

    await _pumpImage(
      tester,
      url: _r2,
      cacheManager: manager,
      reachability: reachability,
    );

    final inner = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(inner.imageUrl, _r2);
    expect(inner.cacheKey, _key);
    expect(inner.cacheManager, same(manager));
    await _settle(tester);
  });

  // MF-APP-4: a cached image is shown offline even with a new signature.
  testWidgets('cached image shows offline with a different signature', (
    tester,
  ) async {
    final service = _FakeFileService();
    final manager = CacheManager(
      Config(
        'mf-app-4',
        repo: _MemoryCacheInfoRepository(),
        fileSystem: MemoryCacheSystem(),
        fileService: service,
      ),
    );

    await _pumpImage(
      tester,
      url: _r2,
      cacheManager: manager,
      reachability: reachability,
      key: const Key('first'),
    );
    await _settle(tester);
    expect(_imagePainted(tester), isTrue);
    expect(service.urls, <String>[_r2]);

    // Offline from now on, and the memory cache is gone (app restart).
    service.offline = true;
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();

    await _pumpImage(
      tester,
      url: _r2OtherSignature,
      cacheManager: manager,
      reachability: reachability,
      key: const Key('second'),
    );
    await _settle(tester);

    expect(_imagePainted(tester), isTrue);
    expect(find.text('error'), findsNothing);
    expect(service.urls, <String>[_r2], reason: 'no network request');
    expect(reachability.isDown, isFalse);
    // Lets the cache store run its scheduled cleanup.
    await tester.pump(const Duration(seconds: 11));
  });

  // MF-D11 for DecorationImage users (onboarding avatar).
  group('exomMediaImageProvider', () {
    testWidgets('non-R2 URLs stay a NetworkImage', (tester) async {
      expect(
        exomMediaImageProvider('https://cdn.example.com/a.jpg'),
        isA<NetworkImage>(),
      );
    });

    testWidgets('equal across signatures of the same object', (tester) async {
      expect(
        exomMediaImageProvider(_r2),
        exomMediaImageProvider(_r2OtherSignature),
      );
    });

    testWidgets('network failure on R2 loads the fallback', (tester) async {
      final manager = _FakeCacheManager((url) {
        if (url == _r2) throw const SocketException('reset');
        return _pngFile(url);
      });
      final provider = ExomMediaImageProvider(
        _r2,
        cacheManager: manager,
        reachability: reachability,
        apiBaseUrl: _apiBase,
      );

      final result = await tester.runAsync(() => _resolve(provider));

      expect(result, 'image');
      expect(manager.calls, <(String, String?)>[
        (_r2, _key),
        (_fallback, _key),
      ]);
      expect(reachability.isDown, isTrue);
    });

    testWidgets('a failing fallback resets the breaker; next load tries R2', (
      tester,
    ) async {
      final manager = _FakeCacheManager(
        (url) => throw const SocketException('offline'),
      );
      final provider = ExomMediaImageProvider(
        _r2,
        cacheManager: manager,
        reachability: reachability,
        apiBaseUrl: _apiBase,
      );

      final result = await tester.runAsync(() => _resolve(provider));

      expect(result, startsWith('error'));
      expect(manager.calls.map((c) => c.$1), <String>[_r2, _fallback]);
      expect(reachability.isDown, isFalse);
      expect(reachability.route(), R2Route.primary);

      // Also when R2 was already DOWN: the failing fallback clears it.
      reachability.markDown();
      manager.calls.clear();
      await tester.runAsync(() => _resolve(provider));
      expect(manager.calls.map((c) => c.$1), <String>[_fallback]);
      expect(reachability.isDown, isFalse);
    });

    testWidgets('HTTP 403 on R2 fails without fallback', (tester) async {
      final manager = _FakeCacheManager(
        (url) => throw const HttpExceptionWithStatus(403, 'Invalid'),
      );
      final provider = ExomMediaImageProvider(
        _r2,
        cacheManager: manager,
        reachability: reachability,
        apiBaseUrl: _apiBase,
      );

      final result = await tester.runAsync(() => _resolve(provider));

      expect(result, startsWith('error'));
      expect(manager.calls, <(String, String?)>[(_r2, _key)]);
      expect(reachability.isDown, isFalse);
    });

    testWidgets('with R2 DOWN it skips R2', (tester) async {
      reachability.markDown();
      final manager = _FakeCacheManager(_pngFile);
      final provider = ExomMediaImageProvider(
        _r2,
        cacheManager: manager,
        reachability: reachability,
        apiBaseUrl: _apiBase,
      );

      final result = await tester.runAsync(() => _resolve(provider));

      expect(result, 'image');
      expect(manager.calls, <(String, String?)>[(_fallback, _key)]);
    });
  });

  // MF-D11: the file service has an 8 s connect timeout and feeds the breaker.
  group('ExomMediaFileService', () {
    late HttpServer server;
    HttpOverrides? previousOverrides;

    setUp(() async {
      // The test binding answers every HttpClient request with 400; these
      // tests talk to a real loopback server.
      previousOverrides = HttpOverrides.current;
      HttpOverrides.global = null;
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) {
        final forbidden = request.uri.path.contains('forbidden');
        final notModified = request.uri.path.contains('notmodified');
        request.response
          ..statusCode = notModified ? 304 : (forbidden ? 403 : 200)
          ..headers.contentType = ContentType('image', 'png')
          ..add(notModified ? const <int>[] : _png);
        unawaited(request.response.close());
      });
    });

    tearDown(() async {
      await server.close(force: true);
      HttpOverrides.global = previousOverrides;
    });

    test('connect timeout is 8 s', () {
      expect(ExomMediaFileService.connectTimeout, const Duration(seconds: 8));
      expect(
        ExomMediaFileService().httpClient.connectionTimeout,
        const Duration(seconds: 8),
      );
    });

    test('any HTTP answer from R2 reports it reachable', () async {
      reachability.markDown();
      final service = ExomMediaFileService(
        reachability: reachability,
        isR2: (_) => true,
      );

      final ok = await service.get('http://127.0.0.1:${server.port}/a.png');
      expect(ok.statusCode, 200);
      expect(ok.fileExtension, '.png');
      expect(await ok.content.expand((c) => c).toList(), _png);
      expect(reachability.isDown, isFalse);

      reachability.markDown();
      final forbidden = await service.get(
        'http://127.0.0.1:${server.port}/forbidden.png',
      );
      expect(forbidden.statusCode, 403);
      expect(reachability.isDown, isFalse);
    });

    // flutter_cache_manager never reads the body of a non-2xx answer; the
    // service must consume it itself or the socket leaks. A consumed (already
    // listened) response cannot be listened to again.
    for (final path in <String>['forbidden.png', 'notmodified.png']) {
      test('non-2xx answer ($path) is consumed by the service', () async {
        final service = ExomMediaFileService(
          reachability: reachability,
          isR2: (_) => true,
        );

        final response = await service.get(
          'http://127.0.0.1:${server.port}/$path',
        );

        expect(response.statusCode, isNot(anyOf(200, 201)));
        expect(
          () => response.content.listen((_) {}),
          throwsA(isA<StateError>()),
        );
      });
    }

    test('a 200 answer keeps its body readable', () async {
      final service = ExomMediaFileService(
        reachability: reachability,
        isR2: (_) => true,
      );

      final response = await service.get(
        'http://127.0.0.1:${server.port}/a.png',
      );

      expect(await response.content.expand((c) => c).toList(), _png);
    });

    test('a refused connection to R2 marks it DOWN and rethrows', () async {
      final closed = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final port = closed.port;
      await closed.close();
      final service = ExomMediaFileService(
        reachability: reachability,
        isR2: (_) => true,
      );

      await expectLater(
        service.get('http://127.0.0.1:$port/a.png'),
        throwsA(isA<SocketException>()),
      );
      expect(reachability.isDown, isTrue);
    });

    test(
      'failures of non-R2 hosts (the fallback) do not touch the breaker',
      () async {
        final closed = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
        final port = closed.port;
        await closed.close();
        final service = ExomMediaFileService(
          reachability: reachability,
          isR2: (_) => false,
        );

        await expectLater(
          service.get('http://127.0.0.1:$port/a.png'),
          throwsA(isA<SocketException>()),
        );
        expect(reachability.isDown, isFalse);
      },
    );
  });
}

Future<String> _resolve(ImageProvider provider) {
  final completer = Completer<String>();
  final stream = provider.resolve(ImageConfiguration.empty);
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (image, _) {
      stream.removeListener(listener);
      if (!completer.isCompleted) completer.complete('image');
    },
    onError: (error, _) {
      stream.removeListener(listener);
      if (!completer.isCompleted) completer.complete('error: $error');
    },
  );
  stream.addListener(listener);
  return completer.future;
}

/// File service double: serves the PNG until [offline], then fails like a
/// blocked network. Records every URL requested.
class _FakeFileService extends FileService {
  bool offline = false;
  final List<String> urls = <String>[];

  @override
  Future<FileServiceResponse> get(
    String url, {
    Map<String, String>? headers,
  }) async {
    urls.add(url);
    if (offline) throw const SocketException('offline');
    return _PngResponse();
  }
}

class _PngResponse implements FileServiceResponse {
  @override
  Stream<List<int>> get content => Stream<List<int>>.value(_png);

  @override
  int? get contentLength => _png.length;

  @override
  String? get eTag => null;

  @override
  String get fileExtension => '.png';

  @override
  int get statusCode => 200;

  @override
  DateTime get validTill => DateTime.now().add(const Duration(days: 7));
}

/// In-memory cache info store (sqflite is not available in widget tests).
class _MemoryCacheInfoRepository extends CacheInfoRepository {
  final Map<String, CacheObject> _byKey = <String, CacheObject>{};
  int _nextId = 1;

  @override
  Future<bool> exists() async => true;

  @override
  Future<bool> open() async => true;

  @override
  Future<bool> close() async => true;

  @override
  Future<void> deleteDataFile() async => _byKey.clear();

  @override
  Future<CacheObject?> get(String key) async => _byKey[key];

  @override
  Future<CacheObject> insert(
    CacheObject cacheObject, {
    bool setTouchedToNow = true,
  }) async {
    final stored = cacheObject.copyWith(id: cacheObject.id ?? _nextId++);
    _byKey[stored.key] = stored;
    return stored;
  }

  @override
  Future<int> update(
    CacheObject cacheObject, {
    bool setTouchedToNow = true,
  }) async {
    _byKey[cacheObject.key] = cacheObject;
    return 1;
  }

  @override
  Future<dynamic> updateOrInsert(CacheObject cacheObject) =>
      cacheObject.id == null ? insert(cacheObject) : update(cacheObject);

  @override
  Future<int> delete(int id) async {
    final before = _byKey.length;
    _byKey.removeWhere((_, value) => value.id == id);
    return before - _byKey.length;
  }

  @override
  Future<int> deleteAll(Iterable<int> ids) async {
    var removed = 0;
    for (final id in ids) {
      removed += await delete(id);
    }
    return removed;
  }

  @override
  Future<List<CacheObject>> getAllObjects() async => _byKey.values.toList();

  @override
  Future<List<CacheObject>> getObjectsOverCapacity(int capacity) async =>
      <CacheObject>[];

  @override
  Future<List<CacheObject>> getOldObjects(Duration maxAge) async =>
      <CacheObject>[];
}
