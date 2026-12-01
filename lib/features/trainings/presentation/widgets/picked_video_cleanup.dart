import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// The directories where the image picker leaves its copies of a recorded or
/// chosen video: Android's cache directory (`getCacheDir`, which is what
/// `getTemporaryDirectory` returns there) and the app's `tmp` directory on
/// iOS (`NSTemporaryDirectory`, which is `Directory.systemTemp`; on iOS
/// `getTemporaryDirectory` is the caches directory instead). Both belong to
/// this app only: a gallery original never lives there.
typedef PickedVideoCopyRoots = Future<List<Directory>> Function();

/// Test seam: when set, replaces the directories above.
@visibleForTesting
PickedVideoCopyRoots? debugPickedVideoCopyRootsOverride;

/// Longest wait for the path provider; without an answer only the system
/// temporary directory counts.
const Duration _rootsTimeout = Duration(seconds: 2);

Future<List<Directory>> _providerRoots() async {
  try {
    return [await getTemporaryDirectory().timeout(_rootsTimeout)];
  } on Object {
    // No path provider (tests, other hosts) or no answer in time.
    return const [];
  }
}

/// Canonical absolute path of an existing [entity], or null when it cannot
/// be resolved (missing, no permission).
String? _canonical(FileSystemEntity entity) {
  try {
    return entity.resolveSymbolicLinksSync();
  } on Object {
    return null;
  }
}

bool _isInside(String path, Directory root) {
  final canonicalRoot = _canonical(root);
  if (canonicalRoot == null) return false;
  final separator = Platform.pathSeparator;
  final prefix = canonicalRoot.endsWith(separator)
      ? canonicalRoot
      : '$canonicalRoot$separator';
  return path.startsWith(prefix);
}

/// Deletes [path] only when it is the picker's own copy of a video that was
/// never queued: a file inside one of the app's temporary directories (see
/// [PickedVideoCopyRoots]). Anything else (a gallery original, a file the
/// upload queue keeps in the app support directory, a path that cannot be
/// resolved) is left untouched. Never throws: a failed delete leaves a stray
/// file in a directory the system can clear, never a lost video. True when
/// the file was deleted.
Future<bool> discardPickedVideoCopy(String path) async {
  try {
    final file = File(path);
    if (!file.existsSync()) return false;
    final canonical = _canonical(file);
    if (canonical == null) return false;
    final override = debugPickedVideoCopyRootsOverride;
    final bool owned;
    if (override != null) {
      owned = (await override()).any((root) => _isInside(canonical, root));
    } else {
      owned =
          _isInside(canonical, Directory.systemTemp) ||
          (await _providerRoots()).any((root) => _isInside(canonical, root));
    }
    if (!owned || !file.existsSync()) return false;
    file.deleteSync();
    return true;
  } on Object {
    return false;
  }
}
