import 'package:exom_app/core/media/media_fallback_url.dart';
import 'package:flutter_test/flutter_test.dart';

// MF-APP-1: the fallback URL is derived from the presigned R2 URL only.
void main() {
  const apiBase = 'https://api.exommethod.com/api/v1';
  const signed =
      'https://exom-media.abc123.r2.cloudflarestorage.com/feedback/u1/'
      'a%20b.jpg?X-Amz-Algorithm=AWS4-HMAC-SHA256'
      '&X-Amz-Credential=KEY%2F20261129%2Fauto%2Fs3%2Faws4_request'
      '&X-Amz-Date=20261129T100000Z&X-Amz-Expires=21600'
      '&X-Amz-Signature=deadbeef&X-Amz-SignedHeaders=host'
      '&x-id=GetObject';

  group('MediaFallbackUrl.fallbackFor', () {
    test('encodes the whole presigned URL as src, like encodeURIComponent', () {
      final fallback = MediaFallbackUrl.fallbackFor(
        signed,
        apiBaseUrl: apiBase,
      );

      // encodeURIComponent of the exact original string.
      const expectedSrc =
          'https%3A%2F%2Fexom-media.abc123.r2.cloudflarestorage.com%2Ffeedback'
          '%2Fu1%2Fa%2520b.jpg%3FX-Amz-Algorithm%3DAWS4-HMAC-SHA256'
          '%26X-Amz-Credential%3DKEY%252F20261129%252Fauto%252Fs3%252Faws4_request'
          '%26X-Amz-Date%3D20261129T100000Z%26X-Amz-Expires%3D21600'
          '%26X-Amz-Signature%3Ddeadbeef%26X-Amz-SignedHeaders%3Dhost'
          '%26x-id%3DGetObject';
      expect(
        fallback,
        'https://api.exommethod.com/api/v1/media/r2?src=$expectedSrc',
      );
      // Round trip: the API reads exactly the original URL back.
      expect(Uri.parse(fallback!).queryParameters['src'], signed);
      expect(Uri.parse(fallback).queryParameters.keys, ['src']);
    });

    test('does not duplicate the /api/v1 prefix nor a trailing slash', () {
      expect(
        MediaFallbackUrl.fallbackFor(signed, apiBaseUrl: '$apiBase/'),
        startsWith('https://api.exommethod.com/api/v1/media/r2?src='),
      );
    });

    test('path-style R2 URLs also get a fallback', () {
      const pathStyle =
          'https://abc123.r2.cloudflarestorage.com/exom-media/a/b.png?X-Amz-Signature=1';
      expect(
        MediaFallbackUrl.fallbackFor(pathStyle, apiBaseUrl: apiBase),
        isNotNull,
      );
    });

    for (final url in <String>[
      // http, not https.
      'http://exom-media.abc123.r2.cloudflarestorage.com/a.jpg?X-Amz-Signature=1',
      // Look-alike hosts.
      'https://r2.cloudflarestorage.com/a.jpg',
      'https://exom.r2.cloudflarestorage.com.evil.test/a.jpg',
      'https://evilr2.cloudflarestorage.com/a.jpg',
      'https://user@exom-media.abc123.r2.cloudflarestorage.com/a.jpg',
      // Other storage and the API itself.
      'https://cdn.example.com/a.jpg',
      'https://api.exommethod.com/api/v1/media/r2?src=x',
      'http://10.0.2.2:3000/api/v1/uploads/local/a.jpg',
      '',
      'not a url',
    ]) {
      test('no fallback for "$url"', () {
        expect(MediaFallbackUrl.fallbackFor(url, apiBaseUrl: apiBase), isNull);
        expect(MediaFallbackUrl.isR2Url(url), isFalse);
      });
    }
  });

  group('MediaFallbackUrl.cacheKeyFor', () {
    test('is the object key without query, stable across signatures', () {
      final other = signed.replaceFirst('deadbeef', 'cafebabe');
      expect(
        MediaFallbackUrl.cacheKeyFor(signed),
        'r2:exom-media/feedback/u1/a%20b.jpg',
      );
      expect(
        MediaFallbackUrl.cacheKeyFor(other),
        MediaFallbackUrl.cacheKeyFor(signed),
      );
    });

    test('path-style keeps the bucket and ignores the signature', () {
      expect(
        MediaFallbackUrl.cacheKeyFor(
          'https://abc123.r2.cloudflarestorage.com/exom-media/a/b.png?X=1',
        ),
        'r2:exom-media/a/b.png',
      );
      expect(
        MediaFallbackUrl.cacheKeyFor(
          'https://abc123.r2.cloudflarestorage.com/exom-media/a/b.png?X=2',
        ),
        'r2:exom-media/a/b.png',
      );
    });

    test('virtual-host and path-style of one object share the key', () {
      expect(
        MediaFallbackUrl.cacheKeyFor(
          'https://exom-media.abc123.r2.cloudflarestorage.com/a/b.png?X=1',
        ),
        MediaFallbackUrl.cacheKeyFor(
          'https://abc123.r2.cloudflarestorage.com/exom-media/a/b.png?X=1',
        ),
      );
    });

    test('the same key in two buckets gives different keys', () {
      expect(
        MediaFallbackUrl.cacheKeyFor(
          'https://one.abc123.r2.cloudflarestorage.com/a/b.png?X=1',
        ),
        isNot(
          MediaFallbackUrl.cacheKeyFor(
            'https://two.abc123.r2.cloudflarestorage.com/a/b.png?X=1',
          ),
        ),
      );
      expect(
        MediaFallbackUrl.cacheKeyFor(
          'https://abc123.r2.cloudflarestorage.com/one/a/b.png',
        ),
        isNot(
          MediaFallbackUrl.cacheKeyFor(
            'https://abc123.r2.cloudflarestorage.com/two/a/b.png',
          ),
        ),
      );
    });

    test('is null for URLs without fallback', () {
      expect(
        MediaFallbackUrl.cacheKeyFor('https://cdn.example.com/a.jpg'),
        isNull,
      );
    });
  });
}
