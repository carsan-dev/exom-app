import 'package:exom_app/core/utils/async_mutex.dart';

/// Process-wide queue locks shared across services without a service
/// dependency between them.
///
/// Order of acquisition, whenever more than one is held: progress sync
/// (`OfflineSyncService`) -> progress queue (`OfflineSyncService`) ->
/// [feedbackQueue]. Nothing holding [feedbackQueue] may wait for a progress
/// lock. The feedback runner lock is never taken by a progress operation.
abstract final class QueueLocks {
  /// Read-modify-write of the feedback upload queue.
  static final AsyncMutex feedbackQueue = AsyncMutex();

  /// Ids of the progress actions this process is sending right now: added in
  /// the same critical section that persists the `uploading` claim, removed
  /// when the attempt settles (success, failure or abort). A persisted
  /// `uploading` action that is not listed here was left by a crash or a
  /// killed process: its attempt is over and its outcome unknown.
  static final Set<String> sendingProgressActions = <String>{};

  /// Ids of the feedback uploads this process is sending right now (claimed
  /// `uploading` and, after the verified upload, `processing`), with the same
  /// lifecycle as [sendingProgressActions].
  static final Set<String> sendingFeedbackUploads = <String>{};
}
