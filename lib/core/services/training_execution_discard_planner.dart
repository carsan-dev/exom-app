import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:exom_app/core/models/training_execution_discard.dart';
import 'package:exom_app/core/services/offline_sync_service.dart'
    show resolveFeedbackReplacement;
import 'package:exom_app/core/storage/local_storage.dart';
import 'package:exom_app/core/utils/queue_locks.dart';
import 'package:exom_app/features/trainings/data/models/active_workout_hive_model.dart';

// ---------------------------------------------------------------------------
// Explicit discard of a training execution with unsent work (purge).
//
// Owner decision (supersedes RD1's "retain raw" only under informed,
// fingerprinted consent): the discard deletes locally every unconfirmed item
// of the execution and sends nothing. What the server already confirmed
// stays there untouched. A send that already ended without a definitive
// answer (ambiguous) is deleted too and counted apart as possibly sent: if it
// arrived it stays on the server, as confirmed work does, and nothing sends
// it again. What is being sent right now, owned by someone else or not
// attributable to this execution blocks the discard without writes.
// ---------------------------------------------------------------------------

/// Progress action field written by the first claim of this build: from then
/// on [progressDeliveryUnknownKey] alone tells whether a request of the
/// action may have reached the server.
const progressDeliveryTrackingKey = 'delivery_tracking';

/// Sticky progress action field: a request may have reached the server and
/// no definitive answer proved otherwise. Written before every HTTP request;
/// restored to its previous value only when the attempt provably did not
/// deliver (no connection, or a definitive 4xx rejection).
const progressDeliveryUnknownKey = 'delivery_unknown';

const _markExercise = 'mark_exercise_completed';
const _unmarkExercise = 'unmark_exercise_completed';
const _completeTraining = 'complete_training';

List<String> _feedbackReferences(Map<String, dynamic> action) => [
  ...((action['depends_on_feedback_ids'] as List?) ?? const [])
      .whereType<String>(),
  if (action['type'] == _markExercise &&
      action['last_set_feedback_client_upload_id'] is String)
    action['last_set_feedback_client_upload_id'] as String,
];

Map<String, dynamic>? _resolvedRow(
  List<Map<String, dynamic>> feedback,
  String reference,
) {
  final id = resolveFeedbackReplacement(feedback, reference);
  return feedback.where((row) => row['id'] == id).firstOrNull;
}

/// Whether [action] may have reached the server with an unknown outcome.
///
/// - `uploading`: claimed and not settled (being sent now, or a crash left
///   it; [inspectTrainingExecutionDiscardIn] tells both apart).
/// - Tracked actions ([progressDeliveryTrackingKey]): [progressDeliveryUnknownKey].
/// - Earlier builds (untracked): any counted attempt, or a claim
///   (`claimed_at`) unless the action still names a present, unconfirmed
///   upload. The replay refuses such an action before any HTTP and a feedback
///   confirmation is terminal, so it was never sent.
bool progressActionDeliveryUnknown(
  Map<String, dynamic> action,
  List<Map<String, dynamic>> feedback,
) {
  if (action['status'] == 'uploading') return true;
  if (action[progressDeliveryUnknownKey] == true) return true;
  if (action[progressDeliveryTrackingKey] == 1) return false;
  return legacyProgressDeliveryUnknown(action, feedback);
}

/// The untracked part of [progressActionDeliveryUnknown].
bool legacyProgressDeliveryUnknown(
  Map<String, dynamic> action,
  List<Map<String, dynamic>> feedback,
) {
  final attempts = action['attempts'];
  if (attempts != null && attempts != 0) return true;
  if (action['claimed_at'] == null) return false;
  return !_feedbackReferences(action).any((reference) {
    final row = _resolvedRow(feedback, reference);
    return row != null && row['status'] != 'completed';
  });
}

bool _draftHasData(ActiveWorkoutHiveModel draft) =>
    draft.completedSets > 0 ||
    draft.completedSetData.isNotEmpty ||
    draft.completionOperationId != null ||
    draft.lastSetFeedbackClientUploadId != null ||
    draft.timedElapsedMs > 0;

/// Frozen completion operation ids of a circuit snapshot
/// (`completion_actions[*].operation_id`, active_circuit_page.dart).
Iterable<String> _circuitCompletionIds(Map<String, dynamic> state) {
  final actions = state['completion_actions'];
  if (actions is! Map) return const [];
  return actions.values
      .whereType<Map>()
      .map((action) => action['operation_id'])
      .whereType<String>()
      .where((id) => id.isNotEmpty);
}

bool _circuitHasData(Map<String, dynamic> state) {
  bool filled(Object? value) =>
      (value is Map && value.values.any((item) => item is! List || item.isNotEmpty)) ||
      (value is List && value.isNotEmpty);
  return filled(state['performances']) ||
      filled(state['completion_actions']) ||
      filled(state['feedback_ids']);
}

/// Evidence row of the execution still eligible to be uploaded (neither
/// confirmed nor already handed to the discard pipeline).
bool _unsentEvidence(Map<String, dynamic> row) =>
    !const ['completed', 'superseded'].contains(row['status']) &&
    row['discard_requested'] != true &&
    row['discard_cleanup_complete'] != true;

Object? _canonical(Object? value) {
  if (value is Map) {
    final keys = value.keys.map((key) => key.toString()).toList()..sort();
    return {for (final key in keys) key: _canonical(value[key])};
  }
  if (value is Iterable) return value.map(_canonical).toList();
  if (value is DateTime) return value.toUtc().toIso8601String();
  if (value == null || value is num || value is bool || value is String) {
    return value;
  }
  return value.toString();
}

String _digest(Object? payload) =>
    sha256.convert(utf8.encode(jsonEncode(_canonical(payload)))).toString();

/// Read-only inspection of an explicit discard of [request]'s execution in
/// the current owner's namespace. Never writes; the command repeats it under
/// its locks and compares the fingerprint the user confirmed.
TrainingExecutionDiscardResult inspectTrainingExecutionDiscardIn(
  LocalStorage storage,
  TrainingExecutionDiscardRequest request,
) {
  TrainingExecutionDiscardResult result(TrainingExecutionDiscardReason reason) =>
      TrainingExecutionDiscardResult(reason);
  final executionId = request.executionId;
  if (storage.ownerId == null || request.ownerId.isEmpty ||
      storage.ownerId != request.ownerId) {
    return result(TrainingExecutionDiscardReason.wrongOwner);
  }
  if (storage.sessionStamp != request.sessionStamp) {
    return result(TrainingExecutionDiscardReason.staleSession);
  }
  if (executionId.isEmpty || request.trainingId.isEmpty || request.date.isEmpty) {
    return result(TrainingExecutionDiscardReason.identityMismatch);
  }
  final marker = storage.trainingExecutionDiscardRecord(executionId);
  if (marker != null) {
    return result(marker['training_id'] == request.trainingId &&
            marker['assignment_date'] == request.date
        ? TrainingExecutionDiscardReason.alreadyDiscarded
        : TrainingExecutionDiscardReason.identityMismatch);
  }
  // Namespace ownership, not a guessed legacy owner, proves registry origin.
  final entries = (storage.getCachedList('training_executions') ?? const [])
      .whereType<Map>().where((entry) => entry['id'] == executionId).toList();
  if (entries.isEmpty) return result(TrainingExecutionDiscardReason.notFound);
  if (entries.length != 1 || entries.single['training_id'] != request.trainingId ||
      entries.single['assignment_date'] != request.date) {
    return result(TrainingExecutionDiscardReason.identityMismatch);
  }
  if (const ['confirmed', 'completed'].contains(entries.single['status'])) {
    return result(TrainingExecutionDiscardReason.confirmed);
  }
  if (!const ['pending', 'pending-finalize', 'pending-sync', 'failed', 'conflict']
      .contains(entries.single['status'])) {
    return result(TrainingExecutionDiscardReason.identityMismatch);
  }

  // 1. Ownership: any record of this execution not provably ours.
  final rawQueue = (storage.getCachedList('offline_sync_actions') ?? const [])
      .whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  final target = rawQueue
      .where((e) => e['training_session_id'] == executionId)
      .toList(growable: false);
  final rawFeedback = (storage.getCachedList('feedback_upload_queue') ?? const [])
      .whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  if (target.any((e) => !storage.ownsEntry(e)) ||
      rawFeedback.any((e) => e['training_session_id'] == executionId &&
          !storage.ownsEntry(e))) {
    return result(TrainingExecutionDiscardReason.unknownOwnership);
  }
  if (target.any((e) => e['type'] == _completeTraining &&
      (e['training_id'] != request.trainingId || e['date'] != request.date))) {
    return result(TrainingExecutionDiscardReason.identityMismatch);
  }

  final feedback = storage.getFeedbackUploadQueue();
  final evidence = feedback
      .where((row) => row['training_session_id'] == executionId)
      .toList(growable: false);
  final drafts = storage
      .getActiveWorkouts()
      .where((draft) => draft.sessionId == executionId)
      .toList(growable: false);
  final references = <String>{
    for (final action in target) ..._feedbackReferences(action),
    for (final draft in drafts)
      if (draft.lastSetFeedbackClientUploadId != null)
        draft.lastSetFeedbackClientUploadId!,
  };
  final referencedRows = references
      .map((reference) => _resolvedRow(feedback, reference))
      .whereType<Map<String, dynamic>>()
      .toList(growable: false);

  // 2. Being sent now: only a live sender of this process, the single owner
  // of the store (StoreProcessLock), listed in [QueueLocks] from the claim to
  // its settlement. A persisted `uploading`/`processing` without a live
  // sender was left by a crash or a killed process: that attempt is over, so
  // it is ambiguous (step 3), not in flight. The command repeats this check
  // under the sync and feedback queue locks, where no new send can start.
  bool progressSending(Map<String, dynamic> action) =>
      action['status'] == 'uploading' &&
      QueueLocks.sendingProgressActions.contains(action['id']);
  bool uploadSending(Map<String, dynamic> row) =>
      const ['uploading', 'processing'].contains(row['status']) &&
      QueueLocks.sendingFeedbackUploads.contains(row['id']);
  if (target.any(progressSending) ||
      evidence.any(uploadSending) ||
      referencedRows.any(uploadSending)) {
    return result(TrainingExecutionDiscardReason.inFlight);
  }

  // 3. Possibly sent: a finished send without proof either way. Purged like
  // the rest (nothing sends it again) and counted apart, by operation id.
  // Raw entry: the purge deletes it by execution id whatever it names.
  final rawCompletionDraft =
      storage.getCachedMap('training_completion_drafts')?[executionId];
  final completionDraft = rawCompletionDraft is Map
      ? Map<String, dynamic>.from(rawCompletionDraft)
      : null;
  final discardedClosure = completionDraft?['discarded_action'];
  final ownedIds = rawQueue
      .where(storage.ownsEntry)
      .map((e) => e['id'])
      .whereType<String>()
      .toSet();
  bool verifiedWithoutFeedback(Map<String, dynamic> row) {
    final verified = row['verified_upload_id'];
    return _unsentEvidence(row) && verified is String && verified.isNotEmpty;
  }
  final circuitStates = storage.activeCircuitStatesOf(executionId);
  final possiblySent = <String>{
    for (final action in target)
      if (progressActionDeliveryUnknown(action, feedback)) 'op:${action['id']}',
    // Feedback creation runs only after `verified_upload_id` is written.
    for (final row in evidence)
      if (verifiedWithoutFeedback(row)) 'evidence:${row['id']}',
    // A frozen completion identity without its queued action (exercise
    // draft or circuit snapshot, same rule): never enqueued, or enqueued,
    // sent and acknowledged before the draft was removed. Not provable.
    for (final draft in drafts)
      if (draft.completionOperationId != null &&
          !ownedIds.contains(draft.completionOperationId))
        'op:${draft.completionOperationId}',
    for (final state in circuitStates.values)
      for (final id in _circuitCompletionIds(state))
        if (!ownedIds.contains(id)) 'op:$id',
    if (discardedClosure is Map &&
        progressActionDeliveryUnknown(
            Map<String, dynamic>.from(discardedClosure), feedback))
      'op:${discardedClosure['id']}',
  };

  // 4. Unattributable unsent work (RD1 rules): earlier builds wrote it
  // without a session id, so it may be this execution's; it is kept and
  // blocks. So does an unconfirmed upload of another execution referenced
  // by this one.
  if (rawQueue.any((e) => e['training_session_id'] == null &&
          e['date'] == request.date &&
          const [_markExercise, _unmarkExercise].contains(e['type'])) ||
      storage.getActiveWorkouts().any((draft) => draft.sessionId == null &&
          draft.trainingId == request.trainingId &&
          draft.exerciseId.endsWith(':${request.date}') &&
          (draft.completedSets > 0 || draft.completedSetData.isNotEmpty ||
              draft.completionOperationId != null ||
              draft.lastSetFeedbackClientUploadId != null)) ||
      rawFeedback.any((e) => e['status'] != 'completed' &&
          e['training_session_id'] == null &&
          e['assignment_date'] == request.date &&
          (e['training_id'] == request.trainingId || e['training_id'] == null)) ||
      referencedRows.any((row) => row['training_session_id'] != executionId &&
          row['status'] != 'completed')) {
    return result(TrainingExecutionDiscardReason.unsentDependencies);
  }

  // 5. Impact of the purge: unconfirmed work (possibly sent included),
  // fingerprinted.
  final unsentEvidence = evidence.where(_unsentEvidence).toList(growable: false)
    ..sort((a, b) => '${a['id']}'.compareTo('${b['id']}'));
  final dataDrafts = drafts.where(_draftHasData).toList(growable: false)
    ..sort((a, b) => a.exerciseId.compareTo(b.exerciseId));
  final circuits = circuitStates.entries
      .where((entry) => _circuitHasData(entry.value))
      .toList(growable: false)
    ..sort((a, b) => a.key.compareTo(b.key));
  final actions = [...target]
    ..sort((a, b) => '${a['id']}'.compareTo('${b['id']}'));
  final completion = completionDraft == null
      ? null
      : {
          'rpe': completionDraft['rpe'],
          'notes': completionDraft['notes'],
          'discarded_action_id': discardedClosure is Map
              ? discardedClosure['id']
              : null,
        };
  final completionHasData = completion != null &&
      (completion['rpe'] != null || completion['notes'] != null ||
          completion['discarded_action_id'] != null);

  final setsByExercise = <String, int>{};
  void note(Object? exercise, int sets) {
    if (exercise is! String || exercise.isEmpty) return;
    setsByExercise[exercise] = math.max(setsByExercise[exercise] ?? 0, sets);
  }
  for (final action in actions) {
    if (!const [_markExercise, _unmarkExercise].contains(action['type'])) continue;
    note(action['training_exercise_id'] ?? action['exercise_id'],
        action['type'] == _markExercise
            ? ((action['sets'] as List?)?.length ?? 0)
            : 0);
  }
  for (final draft in dataDrafts) {
    note(draft.exerciseId.split(':').first,
        math.max(draft.completedSets, draft.completedSetData.length));
  }
  for (final circuit in circuits) {
    final performances = circuit.value['performances'];
    if (performances is! Map) continue;
    for (final entry in performances.entries) {
      note(entry.key.toString(),
          entry.value is List ? (entry.value as List).length : 0);
    }
  }
  final byMediaType = <String, int>{};
  for (final row in unsentEvidence) {
    note(row['training_exercise_id'], 0);
    final type = row['media_type'] is String
        ? row['media_type'] as String
        : 'UNKNOWN';
    byMediaType[type] = (byMediaType[type] ?? 0) + 1;
  }

  final possiblySentKeys = possiblySent.toList()..sort();
  final fingerprint = _digest({
    'version': 2,
    'execution': executionId,
    'possibly_sent': possiblySentKeys,
    'actions': [
      for (final action in actions)
        {
          for (final key in const ['id', 'type', 'training_exercise_id',
              'exercise_id', 'sets', 'rpe', 'notes', 'weight_used',
              'last_set_feedback_client_upload_id', 'depends_on_feedback_ids'])
            key: action[key],
        },
    ],
    'evidence': [
      for (final row in unsentEvidence)
        {
          for (final key in const ['id', 'media_type', 'feedback_kind',
              'training_exercise_id', 'file_path', 'notes'])
            key: row[key],
        },
    ],
    'drafts': [
      for (final draft in dataDrafts)
        {
          'exercise_id': draft.exerciseId,
          'completed_sets': draft.completedSets,
          'completed_set_data': draft.completedSetData,
          'last_set_feedback': draft.lastSetFeedbackClientUploadId,
          'completion_operation_id': draft.completionOperationId,
          'timed_elapsed_ms': draft.timedElapsedMs,
        },
    ],
    'completion': completionHasData ? completion : null,
    'circuits': [
      for (final circuit in circuits)
        {
          'key': circuit.key,
          'performances': circuit.value['performances'],
          'completion_actions': circuit.value['completion_actions'],
          'feedback_ids': circuit.value['feedback_ids'],
        },
    ],
  });

  return TrainingExecutionDiscardResult(
    TrainingExecutionDiscardReason.eligible,
    impact: TrainingExecutionDiscardImpact(
      fingerprint: fingerprint,
      exerciseCount: setsByExercise.length,
      setCount: setsByExercise.values.fold(0, (sum, sets) => sum + sets),
      evidenceCount: unsentEvidence.length,
      evidenceByMediaType: Map.unmodifiable(byMediaType),
      progressActionCount: actions.length,
      includesCompletion: completionHasData ||
          actions.any((action) => action['type'] == _completeTraining),
      sentEvidenceCount:
          evidence.where((row) => row['status'] == 'completed').length,
      possiblySentCount: possiblySentKeys.length,
    ),
  );
}

/// Fingerprint of an empty impact for [executionId]: the consent implied by a
/// request without [TrainingExecutionDiscardRequest.confirmedFingerprint].
String emptyTrainingExecutionDiscardFingerprint(String executionId) => _digest({
  'version': 2,
  'execution': executionId,
  'possibly_sent': const [],
  'actions': const [],
  'evidence': const [],
  'drafts': const [],
  'completion': null,
  'circuits': const [],
});
