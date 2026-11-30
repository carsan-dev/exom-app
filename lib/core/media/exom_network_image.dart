import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:exom_app/core/media/media_fallback_url.dart';
import 'package:exom_app/core/media/r2_reachability.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Network image of a managed medium (MF-D11).
///
/// For R2 URLs it wraps [CachedNetworkImage] with [ExomMediaCacheManager] and
/// the stable cache key `r2:<bucket>/<object key>`: a new signature, or the API
/// fallback, reuse the file already cached. A network failure reaching R2
/// (MF-D8) marks R2 DOWN and reloads the same image from the API fallback;
/// an HTTP error (403/404/5xx), or a failing fallback, shows [errorWidget] as
/// before. Any other URL renders the plain [CachedNetworkImage] unchanged.
///
/// The fallback URL lives only in this widget's state (MF-D14).
class ExomNetworkImage extends StatefulWidget {
  const ExomNetworkImage({
    super.key,
    required this.imageUrl,
    this.imageBuilder,
    this.placeholder,
    this.errorWidget,
    this.width,
    this.height,
    this.fit,
    this.alignment = Alignment.center,
    this.memCacheWidth,
    this.useOldImageOnUrlChange = false,
    this.cacheManager,
    this.reachability,
    this.apiBaseUrl,
  });

  final String imageUrl;
  final ImageWidgetBuilder? imageBuilder;
  final PlaceholderWidgetBuilder? placeholder;
  final LoadingErrorWidgetBuilder? errorWidget;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Alignment alignment;
  final int? memCacheWidth;
  final bool useOldImageOnUrlChange;

  /// Cache manager for R2 media; defaults to [ExomMediaCacheManager.instance].
  @visibleForTesting
  final BaseCacheManager? cacheManager;

  /// Breaker; defaults to [R2Reachability.instance].
  @visibleForTesting
  final R2Reachability? reachability;

  /// API base (with `/api/v1`); defaults to the current flavor.
  @visibleForTesting
  final String? apiBaseUrl;

  @override
  State<ExomNetworkImage> createState() => _ExomNetworkImageState();
}

class _ExomNetworkImageState extends State<ExomNetworkImage> {
  String? _fallbackUrl;
  String? _cacheKey;
  bool _useFallback = false;
  bool _switching = false;

  R2Reachability get _reachability =>
      widget.reachability ?? R2Reachability.instance;

  BaseCacheManager get _cacheManager =>
      widget.cacheManager ?? ExomMediaCacheManager.instance;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(ExomNetworkImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl == widget.imageUrl &&
        oldWidget.apiBaseUrl == widget.apiBaseUrl) {
      return;
    }
    final sameObject =
        _cacheKey != null &&
        MediaFallbackUrl.cacheKeyFor(widget.imageUrl) == _cacheKey;
    if (_useFallback && sameObject) {
      // A new signature of the object already served by the fallback.
      _fallbackUrl = MediaFallbackUrl.fallbackFor(
        widget.imageUrl,
        apiBaseUrl: widget.apiBaseUrl,
      );
      return;
    }
    _switching = false;
    _resolve();
  }

  void _resolve() {
    _fallbackUrl = MediaFallbackUrl.fallbackFor(
      widget.imageUrl,
      apiBaseUrl: widget.apiBaseUrl,
    );
    _cacheKey = MediaFallbackUrl.cacheKeyFor(widget.imageUrl);
    _useFallback =
        _fallbackUrl != null && _reachability.route() == R2Route.fallback;
  }

  bool _shouldFallBack(Object error) =>
      !_useFallback && _fallbackUrl != null && isNetworkFailure(error);

  void _onError(Object error) {
    if (_shouldFallBack(error)) {
      _switchToFallback();
    } else if (_useFallback) {
      _resetAfterFallbackFailure();
    }
  }

  /// The fallback failed too: R2 may be fine (the device was offline), so the
  /// next load tries it first again.
  void _resetAfterFallbackFailure() {
    if (_fallbackUrl != null) _reachability.reset();
  }

  /// Marks R2 DOWN and reloads from the fallback. Deferred: it can be reached
  /// from a build (the error builder) and the failed image must leave the
  /// memory cache first, because R2 and fallback share the cache key.
  void _switchToFallback() {
    if (_switching) return;
    _switching = true;
    _reachability.markDown();
    final failedUrl = widget.imageUrl;
    unawaited(
      Future<void>.microtask(() async {
        await _evict(failedUrl);
        if (!mounted || !_switching || widget.imageUrl != failedUrl) return;
        setState(() {
          _useFallback = true;
          _switching = false;
        });
      }),
    );
  }

  Future<void> _evict(String url) async {
    final provider = CachedNetworkImageProvider(
      url,
      cacheKey: _cacheKey,
      cacheManager: _cacheManager,
    );
    await provider.evict();
    if (widget.memCacheWidth != null) {
      await ResizeImage(provider, width: widget.memCacheWidth).evict();
    }
  }

  @override
  Widget build(BuildContext context) {
    final fallbackUrl = _fallbackUrl;
    if (fallbackUrl == null) {
      return CachedNetworkImage(
        imageUrl: widget.imageUrl,
        imageBuilder: widget.imageBuilder,
        placeholder: widget.placeholder,
        errorWidget: widget.errorWidget,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        alignment: widget.alignment,
        memCacheWidth: widget.memCacheWidth,
        useOldImageOnUrlChange: widget.useOldImageOnUrlChange,
      );
    }

    final errorWidget = widget.errorWidget;
    final placeholder = widget.placeholder;
    return CachedNetworkImage(
      // A new element on the switch: R2 and fallback providers are equal
      // (same cache key), so the old element would not load again.
      key: ValueKey<bool>(_useFallback),
      imageUrl: _useFallback ? fallbackUrl : widget.imageUrl,
      cacheKey: _cacheKey,
      cacheManager: _cacheManager,
      errorListener: _onError,
      imageBuilder: widget.imageBuilder,
      placeholder: placeholder,
      errorWidget: errorWidget == null
          ? null
          : (context, url, error) {
              if (_shouldFallBack(error)) {
                _switchToFallback();
                // Still loading, from the fallback now.
                return placeholder?.call(context, url) ??
                    const SizedBox.shrink();
              }
              if (_useFallback) _resetAfterFallbackFailure();
              return errorWidget(context, url, error);
            },
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      alignment: widget.alignment,
      memCacheWidth: widget.memCacheWidth,
      useOldImageOnUrlChange: widget.useOldImageOnUrlChange,
    );
  }
}

/// [ImageProvider] for media painted through a [DecorationImage]: R2 URLs get
/// [ExomMediaImageProvider] (stable key and fallback), others [NetworkImage].
ImageProvider exomMediaImageProvider(String url) =>
    MediaFallbackUrl.isR2Url(url)
    ? ExomMediaImageProvider(url)
    : NetworkImage(url);

/// R2 image provider with the same policy as [ExomNetworkImage].
@immutable
class ExomMediaImageProvider extends ImageProvider<ExomMediaImageProvider> {
  const ExomMediaImageProvider(
    this.url, {
    this.cacheManager,
    this.reachability,
    this.apiBaseUrl,
  });

  final String url;

  @visibleForTesting
  final BaseCacheManager? cacheManager;

  @visibleForTesting
  final R2Reachability? reachability;

  @visibleForTesting
  final String? apiBaseUrl;

  String get _identity => MediaFallbackUrl.cacheKeyFor(url) ?? url;

  @override
  Future<ExomMediaImageProvider> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<ExomMediaImageProvider>(this);

  @override
  ImageStreamCompleter loadImage(
    ExomMediaImageProvider key,
    ImageDecoderCallback decode,
  ) {
    return MultiFrameImageStreamCompleter(
      codec: _loadCodec(key, decode),
      scale: 1.0,
      debugLabel: _identity,
    );
  }

  Future<ui.Codec> _loadCodec(
    ExomMediaImageProvider key,
    ImageDecoderCallback decode,
  ) async {
    try {
      final bytes = await _loadBytes();
      final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      return decode(buffer);
    } catch (_) {
      // Like NetworkImage: a failed load must not stay in the memory cache.
      scheduleMicrotask(() {
        PaintingBinding.instance.imageCache.evict(key);
      });
      rethrow;
    }
  }

  Future<Uint8List> _loadBytes() async {
    final manager = cacheManager ?? ExomMediaCacheManager.instance;
    final breaker = reachability ?? R2Reachability.instance;
    final cacheKey = MediaFallbackUrl.cacheKeyFor(url);
    final fallback = MediaFallbackUrl.fallbackFor(url, apiBaseUrl: apiBaseUrl);
    if (fallback == null) return _download(manager, url, cacheKey);
    if (breaker.route() == R2Route.fallback) {
      return _downloadFallback(manager, fallback, cacheKey, breaker);
    }
    try {
      return await _download(manager, url, cacheKey);
    } catch (error) {
      if (!isNetworkFailure(error)) rethrow;
      breaker.markDown();
      return _downloadFallback(manager, fallback, cacheKey, breaker);
    }
  }

  /// Downloads from the API fallback; a failure resets the breaker so the next
  /// load tries R2 again (the device may just have been offline).
  static Future<Uint8List> _downloadFallback(
    BaseCacheManager manager,
    String url,
    String? key,
    R2Reachability breaker,
  ) async {
    try {
      return await _download(manager, url, key);
    } catch (_) {
      breaker.reset();
      rethrow;
    }
  }

  static Future<Uint8List> _download(
    BaseCacheManager manager,
    String url,
    String? key,
  ) async {
    FileInfo? info;
    await for (final response in manager.getFileStream(url, key: key)) {
      if (response is FileInfo) info = response;
    }
    if (info == null) throw StateError('No file for the image');
    return info.file.readAsBytes();
  }

  @override
  bool operator ==(Object other) =>
      other is ExomMediaImageProvider && other._identity == _identity;

  @override
  int get hashCode => _identity.hashCode;

  @override
  String toString() => 'ExomMediaImageProvider($_identity)';
}

/// Cache of R2 media (MF-D11): its own store and [ExomMediaFileService].
class ExomMediaCacheManager extends CacheManager with ImageCacheManager {
  ExomMediaCacheManager._()
    : super(Config(storeKey, fileService: ExomMediaFileService()));

  static const String storeKey = 'exomR2Media';

  static final ExomMediaCacheManager instance = ExomMediaCacheManager._();
}

/// [FileService] on `dart:io` with an 8 s connect timeout (MF-D11).
///
/// Built on [HttpClient] instead of `HttpFileService`, which needs a
/// `package:http` client (not a direct dependency). Requests to R2 feed the
/// breaker: any HTTP answer means reachable, a network failure means DOWN.
class ExomMediaFileService extends FileService {
  ExomMediaFileService({
    HttpClient? httpClient,
    R2Reachability? reachability,
    bool Function(Uri uri)? isR2,
  }) : httpClient =
           httpClient ?? (HttpClient()..connectionTimeout = connectTimeout),
       _reachability = reachability,
       _isR2 = isR2 ?? MediaFallbackUrl.isR2Uri;

  static const Duration connectTimeout = Duration(seconds: 8);

  final HttpClient httpClient;
  final R2Reachability? _reachability;
  final bool Function(Uri uri) _isR2;

  @override
  Future<FileServiceResponse> get(
    String url, {
    Map<String, String>? headers,
  }) async {
    final uri = Uri.parse(url);
    final isR2 = _isR2(uri);
    final breaker = _reachability ?? R2Reachability.instance;
    try {
      final request = await httpClient.getUrl(uri);
      headers?.forEach(request.headers.set);
      final response = await request.close();
      if (isR2) breaker.reportReachable();
      // flutter_cache_manager never reads the body of a non-2xx answer (it
      // throws, or returns on 304); drain it so the socket is released.
      if (response.statusCode != 200 && response.statusCode != 201) {
        unawaited(response.drain<void>().then((_) {}, onError: (Object _) {}));
      }
      return _IoFileServiceResponse(response);
    } catch (error) {
      if (isR2 && isNetworkFailure(error)) breaker.markDown();
      rethrow;
    }
  }
}

/// Mirrors `HttpGetResponse` of flutter_cache_manager over [HttpClientResponse].
class _IoFileServiceResponse implements FileServiceResponse {
  _IoFileServiceResponse(this._response);

  final HttpClientResponse _response;
  final DateTime _receivedTime = DateTime.now();

  static const Map<String, String> _extensions = <String, String>{
    'image/jpeg': '.jpg',
    'image/jpg': '.jpg',
    'image/png': '.png',
    'image/webp': '.webp',
    'image/gif': '.gif',
    'image/heic': '.heic',
    'image/heif': '.heif',
    'image/bmp': '.bmp',
    'video/mp4': '.mp4',
    'video/quicktime': '.mov',
  };

  @override
  int get statusCode => _response.statusCode;

  @override
  Stream<List<int>> get content => _response;

  @override
  int? get contentLength =>
      _response.contentLength < 0 ? null : _response.contentLength;

  @override
  DateTime get validTill {
    // Without a cache-control header the file is kept for a week.
    var ageDuration = const Duration(days: 7);
    final control = _response.headers.value(HttpHeaders.cacheControlHeader);
    if (control != null) {
      for (final setting in control.split(',')) {
        final sanitized = setting.trim().toLowerCase();
        if (sanitized == 'no-cache') ageDuration = Duration.zero;
        if (sanitized.startsWith('max-age=')) {
          final seconds = int.tryParse(sanitized.split('=')[1]) ?? 0;
          if (seconds > 0) ageDuration = Duration(seconds: seconds);
        }
      }
    }
    return _receivedTime.add(ageDuration);
  }

  @override
  String? get eTag => _response.headers.value(HttpHeaders.etagHeader);

  @override
  String get fileExtension {
    final type = _response.headers.contentType;
    if (type == null) return '';
    return _extensions[type.mimeType.toLowerCase()] ?? '';
  }
}
