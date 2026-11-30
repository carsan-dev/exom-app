import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// MF-APP-6 (MF-D14): the fallback URL is derived only where media are loaded.
// Models, Hive caches, datasources, checkpoints and payloads never see it, so
// no file outside this allowlist may derive or spell it.
const _allowed = <String>{
  'lib/core/media/media_fallback_url.dart',
  'lib/core/media/exom_network_image.dart',
  'lib/core/media/r2_reachability.dart',
  'lib/features/trainings/presentation/pages/exercise_video_player_page.dart',
};

void main() {
  test('only the media loaders derive the fallback URL', () {
    final offenders = <String>[];
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));
    for (final file in files) {
      final path = file.path.replaceAll(r'\', '/');
      if (_allowed.contains(path)) continue;
      // Directives are skipped: `core/media/r2_reachability.dart` spells
      // `media/r2` without deriving anything (F4 upload code imports it).
      final source = file.readAsStringSync().replaceAll(
        RegExp(r'''^(?:import|export)\s+['"][^'"]+['"];''', multiLine: true),
        '',
      );
      if (source.contains('MediaFallbackUrl') ||
          source.contains('media/r2') ||
          source.contains('probeR2') ||
          source.contains('fallbackFor(')) {
        offenders.add(path);
      }
    }
    expect(offenders, isEmpty);
  });

  // F4 (MF-UP-3/6): upload code needs the R2 breaker and the network-failure
  // classification of `r2_reachability.dart`, which never derives a read
  // fallback URL. Any other `core/media/` import stays forbidden.
  test('no data layer imports the media fallback', () {
    final mediaImport = RegExp(r'''(?:import|export)\s+['"][^'"]*core/media/([^'"]+)['"]''');
    final offenders = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) {
          final path = file.path.replaceAll(r'\', '/');
          return path.endsWith('.dart') &&
              (path.contains('/data/') || path.contains('/services/'));
        })
        .where(
          (file) => mediaImport
              .allMatches(file.readAsStringSync())
              .any((match) => match.group(1) != 'r2_reachability.dart'),
        )
        .map((file) => file.path)
        .toList();
    expect(offenders, isEmpty);
  });
}
