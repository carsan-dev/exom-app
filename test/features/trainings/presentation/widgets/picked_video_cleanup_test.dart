// Cleanup of the last set's video chosen before logging the set: only the
// image picker's own copy in the app's temporary directories is deleted;
// a gallery original (anywhere else) or a queued copy is never touched.
import 'dart:io';

import 'package:exom_app/features/trainings/presentation/widgets/picked_video_cleanup.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory pickerCache;
  late Directory elsewhere;

  setUp(() {
    pickerCache = Directory.systemTemp.createTempSync('picker_cache_');
    elsewhere = Directory.systemTemp.createTempSync('gallery_');
    debugPickedVideoCopyRootsOverride = () async => [pickerCache];
  });

  tearDown(() {
    debugPickedVideoCopyRootsOverride = null;
    for (final dir in [pickerCache, elsewhere]) {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    }
  });

  File video(Directory dir, String name) =>
      File('${dir.path}${Platform.pathSeparator}$name')
        ..writeAsBytesSync(const [0, 0, 0, 24]);

  test('deletes the picker copy inside a temporary directory', () async {
    final copy = video(pickerCache, 'image_picker_1.mp4');
    expect(await discardPickedVideoCopy(copy.path), isTrue);
    expect(copy.existsSync(), isFalse);
  });

  test('deletes a copy in a nested folder of the picker cache', () async {
    final nested = Directory('${pickerCache.path}${Platform.pathSeparator}uuid')
      ..createSync();
    final copy = video(nested, 'VID_1.mp4');
    expect(await discardPickedVideoCopy(copy.path), isTrue);
    expect(copy.existsSync(), isFalse);
  });

  test('never deletes a file outside the temporary directories (a gallery '
      'original, a queued copy)', () async {
    final original = video(elsewhere, 'VID_2.mp4');
    expect(await discardPickedVideoCopy(original.path), isFalse);
    expect(original.existsSync(), isTrue);
  });

  test('a sibling folder whose name starts like the cache is not inside it',
      () async {
    final sibling = Directory('${pickerCache.path}_x')..createSync();
    addTearDown(() => sibling.deleteSync(recursive: true));
    final file = video(sibling, 'VID_3.mp4');
    expect(await discardPickedVideoCopy(file.path), isFalse);
    expect(file.existsSync(), isTrue);
  });

  test('a missing file or a failing root lookup is ignored, never thrown',
      () async {
    expect(
      await discardPickedVideoCopy('${pickerCache.path}/missing.mp4'),
      isFalse,
    );
    final copy = video(pickerCache, 'VID_4.mp4');
    debugPickedVideoCopyRootsOverride = () async => throw StateError('no');
    expect(await discardPickedVideoCopy(copy.path), isFalse);
    expect(copy.existsSync(), isTrue);
  });
}
