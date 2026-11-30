import 'package:exom_app/core/config/flavor_config.dart';

/// Derives the API read fallback of a presigned R2 URL (MF-D1).
///
/// The fallback is `{apiBaseUrl}/media/r2?src=<encodeURIComponent(url)>`; the
/// API serves the same object only while the presigned URL is valid. It is
/// derived at load time and must never be persisted (MF-D14): models, Hive
/// caches, checkpoints and payloads keep the original presigned URL.
abstract final class MediaFallbackUrl {
  static const String _r2HostSuffix = '.r2.cloudflarestorage.com';

  /// True for `https` URLs on a `*.r2.cloudflarestorage.com` host.
  static bool isR2Url(String url) {
    final uri = Uri.tryParse(url);
    return uri != null && isR2Uri(uri);
  }

  /// True for `https` URIs on a `*.r2.cloudflarestorage.com` host.
  static bool isR2Uri(Uri uri) {
    if (uri.scheme != 'https' || uri.userInfo.isNotEmpty) return false;
    final host = uri.host.toLowerCase();
    return host.length > _r2HostSuffix.length && host.endsWith(_r2HostSuffix);
  }

  /// The fallback URL of [url], or null when [url] is not an R2 URL.
  ///
  /// [apiBaseUrl] already includes the `/api/v1` prefix
  /// ([FlavorConfig.apiBaseUrl]); it defaults to the current flavor.
  static String? fallbackFor(String url, {String? apiBaseUrl}) {
    if (!isR2Url(url)) return null;
    var base = apiBaseUrl ?? FlavorConfig.instance.apiBaseUrl;
    while (base.endsWith('/')) {
      base = base.substring(0, base.length - 1);
    }
    // Uri.encodeComponent escapes the same set as JS encodeURIComponent, and
    // it encodes the original string, not a re-serialised Uri.
    return '$base/media/r2?src=${Uri.encodeComponent(url)}';
  }

  /// Stable image cache key of an R2 URL: `r2:<bucket>/<object key>`, without
  /// the query, so a new signature (or the fallback URL) reuses the cached
  /// file while the same key in another bucket does not collide. Null when
  /// [url] is not an R2 URL.
  static String? cacheKeyFor(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || !isR2Uri(uri)) return null;
    var path = uri.path;
    while (path.startsWith('/')) {
      path = path.substring(1);
    }
    if (path.isEmpty) return null;
    // `<account>.r2.cloudflarestorage.com/<bucket>/<key>` is path-style (the
    // bucket is already the first path segment); `<bucket>.<account>...` is
    // virtual-host (the bucket is the first host label).
    final pathStyle = uri.host.split('.').length == 4;
    if (pathStyle) {
      final slash = path.indexOf('/');
      return slash == -1 || slash == path.length - 1 ? null : 'r2:$path';
    }
    final bucket = uri.host.split('.').first;
    return 'r2:$bucket/$path';
  }
}
