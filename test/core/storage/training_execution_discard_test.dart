import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:exom_app/core/api/api_client.dart';
import 'package:exom_app/core/auth/auth_token_provider.dart';
import 'package:exom_app/core/models/training_execution_discard.dart';
import 'package:exom_app/core/services/offline_sync_service.dart';
import 'package:exom_app/core/storage/local_storage.dart';
import 'package:exom_app/features/feedback/domain/entities/feedback_entity.dart';
import 'package:exom_app/features/feedback/domain/repositories/feedback_repository.dart';
import 'package:exom_app/features/feedback/services/feedback_upload_queue_service.dart';
import 'package:exom_app/features/trainings/data/models/active_workout_hive_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

// Contract (owner decision, supersedes RD1's raw retention only under
// informed, fingerprinted consent): an explicit discard deletes locally every
// unconfirmed item of the execution and sends nothing. Confirmed work stays
// on the server. A send that already ended without a definitive answer
// (ambiguous: attempts of earlier builds, delivery_unknown, a status left by a
// crash, a verified upload without feedback, a frozen completion identity
// without its action) is purged too and counted as possibly sent: if it
// arrived it stays on the server, and nothing sends it again. (Earlier
// contract of this round: ambiguity blocked as `deliveryUnknown`.) What is
// being sent right now, foreign/unknown-owner and unattributable (legacy)
// work blocks without writes. v1 tombstones written by earlier builds keep
// retaining raw records.
void main() {
  late Directory directory;
  late LocalAuthSession? current;
  late LocalStorage storage;
  late OfflineSyncService service;
  late TrainingExecutionDiscardRequest request;
  late int httpCalls;
  late List<Map<String, Object?>> sent;
  late ApiClient client;
  late Future<void> Function(RequestOptions, RequestInterceptorHandler) respond;

  Future<void> ok(RequestOptions options, RequestInterceptorHandler handler) async =>
      handler.resolve(Response(requestOptions: options, statusCode: 200,
        data: {'operation_revision': 1, 'sync_revision': 1}));

  bool sentTarget() => sent.any((request) =>
      (request['data'] is Map &&
          (request['data'] as Map)['training_session_id'] == 'target') ||
      (request['query'] as Map)['training_session_id'] == 'target');

  Future<void> reopen() async {
    await Hive.close();
    await Hive.openBox('cache_box');
    await Hive.openBox<ActiveWorkoutHiveModel>('active_workout_box');
  }

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('exom-discard-test-');
    Hive.init(directory.path);
    if (!Hive.isAdapterRegistered(ActiveWorkoutHiveModel.typeId)) {
      Hive.registerAdapter(ActiveWorkoutHiveModelAdapter());
    }
    await Hive.openBox('cache_box');
    await Hive.openBox<ActiveWorkoutHiveModel>('active_workout_box');
    current = const LocalAuthSession(uid: 'A', generation: 1);
    storage = LocalStorage(currentSession: () => current);
    httpCalls = 0;
    sent = [];
    respond = ok;
    client = ApiClient(baseUrl: 'https://api.exom.test', useAuth: false);
    client.dio.interceptors.clear();
    client.dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) async {
      httpCalls++;
      sent.add({'path': options.path, 'data': options.data,
        'query': options.queryParameters});
      await respond(options, handler);
    }));
    service = OfflineSyncService(client, storage, isAuthenticated: () => true,
      authenticationChanges: const Stream<bool>.empty(),
      connectivityChanges: const Stream<bool>.empty());
    request = TrainingExecutionDiscardRequest(ownerId: 'A',
      sessionStamp: storage.sessionStamp!, executionId: 'target',
      trainingId: 'training', date: '2026-09-05');
    await storage.cacheData('training_executions', [
      {'id': 'target', 'training_id': 'training',
        'assignment_date': request.date, 'status': 'failed'},
      {'id': 'confirmed', 'training_id': 'training',
        'assignment_date': request.date, 'status': 'confirmed'},
      {'id': 'other', 'training_id': 'training',
        'assignment_date': request.date, 'status': 'pending'},
    ]);
    await storage.saveTrainingCompletionDraft('training', request.date, 'target', notes: 'local');
    await storage.savePendingSyncActions([
      {'id': 'closure', ...storage.queueIdentity, 'type': 'complete_training',
        'training_id': 'training', 'training_session_id': 'target',
        'date': request.date, 'status': 'failed', 'expected_revision': 4,
        'last_error': 'progress_conflict_review_required'},
      {'id': 'other-action', ...storage.queueIdentity, 'type': 'complete_training',
        'training_id': 'training', 'training_session_id': 'other',
        'date': request.date, 'status': 'failed', 'expected_revision': 4,
        'predecessor_id': 'closure'},
    ]);
  });

  tearDown(() async {
    await service.dispose();
    await Hive.close();
    await directory.delete(recursive: true);
  });

  /// Inspects, then confirms exactly the impact the user was shown.
  Future<TrainingExecutionDiscardResult> confirmAndDiscard(
      [OfflineSyncService? writer]) async {
    final inspection = (writer ?? service).inspectTrainingExecutionDiscard(request);
    expect(inspection.reason, TrainingExecutionDiscardReason.eligible);
    return (writer ?? service).discardTrainingExecution(
        request.confirming(inspection.impact!.fingerprint));
  }

  List<Map<String, dynamic>> rawQueue() =>
      storage.getCachedList('offline_sync_actions')!
          .whereType<Map>().map(Map<String, dynamic>.from).toList();
  List<Map<String, dynamic>> rawFeedback() =>
      (storage.getCachedList('feedback_upload_queue') ?? const [])
          .whereType<Map>().map(Map<String, dynamic>.from).toList();

  FeedbackUploadQueueService feedbackService(_Repository repository,
      {OfflineSyncService? sync, Future<void> Function(String)? deleteFile}) =>
      FeedbackUploadQueueService(repository, storage, sync ?? service,
        isAuthenticated: () => true,
        applicationSupportDirectory: () async => directory,
        deleteFile: deleteFile ?? (path) async {
          final file = File(path);
          if (await file.exists()) await file.delete();
        },
        connectivityChanges: const Stream<bool>.empty());

  // ---------------------------------------------------------------------
  // Unsent work of the target and its neighbours (see the purge tests).
  // ---------------------------------------------------------------------
  late File video;
  late File photo;
  late File otherVideo;
  late String targetCircuit;
  late String otherCircuit;

  Future<void> seedUnsentWork() async {
    video = File('${directory.path}/video-1.mp4')..writeAsStringSync('video');
    photo = File('${directory.path}/photo-1.jpg')..writeAsStringSync('photo');
    otherVideo = File('${directory.path}/other-video.mp4')..writeAsStringSync('other');
    await storage.saveFeedbackUploadQueue([
      {'id': 'video-1', ...storage.queueIdentity, 'training_session_id': 'target',
        'training_id': 'training', 'assignment_date': request.date,
        'training_exercise_id': 'te1', 'feedback_kind': 'LAST_SET',
        'media_type': 'VIDEO', 'content_type': 'video/mp4',
        'file_path': video.path, 'status': 'queued', 'attempts': 0},
      // A managed upload left half-way (session created, bytes sent), not in
      // flight: no feedback was created, so it is unsent and never resumed.
      {'id': 'photo-1', ...storage.queueIdentity, 'training_session_id': 'target',
        'training_id': 'training', 'assignment_date': request.date,
        'training_exercise_id': 'te5', 'media_type': 'PHOTO',
        'content_type': 'image/jpeg', 'file_path': photo.path,
        'status': 'queued', 'attempts': 1,
        'last_error': 'network_connectionError_0',
        'next_attempt_at': DateTime.now().toUtc().add(const Duration(hours: 1)).toIso8601String(),
        'upload_checkpoint': {'upload_id': 'upload-1', 'generation': 0,
          'session_attempted': true}},
      {'id': 'sent-1', ...storage.queueIdentity, 'training_session_id': 'target',
        'training_id': 'training', 'assignment_date': request.date,
        'media_type': 'VIDEO', 'status': 'completed', 'cleanup_pending': false},
      {'id': 'other-video', ...storage.queueIdentity, 'training_session_id': 'other',
        'training_id': 'training', 'assignment_date': request.date,
        'media_type': 'VIDEO', 'content_type': 'video/mp4',
        'file_path': otherVideo.path, 'status': 'queued', 'attempts': 0,
        'next_attempt_at': DateTime.now().toUtc().add(const Duration(hours: 1)).toIso8601String()},
    ]);
    await service.queueExerciseCompletion('te1', request.date, completed: true,
      exerciseId: 'e1', trainingId: 'training', sessionId: 'target',
      lastSetFeedbackClientUploadId: 'video-1');
    final queue = storage.getPendingSyncActions();
    await storage.savePendingSyncActions([
      ...queue,
      {'id': 'm2', ...storage.queueIdentity, 'type': 'mark_exercise_completed',
        'training_session_id': 'target', 'training_id': 'training',
        'training_exercise_id': 'te2', 'exercise_id': 'e2', 'date': request.date,
        'sets': [{'set_number': 1, 'reps': 5}, {'set_number': 2, 'reps': 5},
          {'set_number': 3, 'reps': 5}],
        // Attempted while offline (no connection): provably not delivered.
        'status': 'queued', 'attempts': 1, 'last_error': 'sync_request_failed',
        'delivery_tracking': 1, 'claimed_at': '2026-09-05T10:00:00.000Z',
        'expected_revision': 4, 'predecessor_id': queue.last['id']},
      {'id': 'other-mark', ...storage.queueIdentity, 'type': 'mark_exercise_completed',
        'training_session_id': 'other', 'training_id': 'training',
        'training_exercise_id': 'te9', 'exercise_id': 'e9', 'date': request.date,
        'status': 'queued', 'expected_revision': 4, 'predecessor_id': 'm2'},
      {'id': 'legacy-other-day', ...storage.queueIdentity,
        'type': 'mark_exercise_completed', 'training_exercise_id': 'te8',
        'exercise_id': 'e8', 'date': '2026-09-04', 'status': 'failed'},
      {'id': 'meal-later', ...storage.queueIdentity, 'type': 'mark_meal_completed',
        'meal_id': 'meal', 'date': '2026-09-06', 'status': 'queued'},
    ]);
    await storage.saveActiveWorkout(ActiveWorkoutHiveModel(trainingId: 'training',
      sessionId: 'target', exerciseId: 'te3:${request.date}:target',
      currentSet: 3, completedSets: 2, completedSetData: [
        {'set_number': 1, 'reps': 8}, {'set_number': 2, 'reps': 8}]));
    await storage.saveActiveWorkout(ActiveWorkoutHiveModel(trainingId: 'training',
      sessionId: 'other', exerciseId: 'te9:${request.date}:other',
      currentSet: 2, completedSets: 1, completedSetData: [{'set_number': 1, 'reps': 3}]));
    targetCircuit = 'active_circuit:A:${request.date}:training:block:target';
    otherCircuit = 'active_circuit:A:${request.date}:training:block:other';
    await storage.cacheData(targetCircuit, {'training_session_id': 'target',
      'performances': {'te4': [{'reps': 5}]}});
    await storage.cacheData(otherCircuit, {'training_session_id': 'other',
      'performances': {'te9': [{'reps': 3}]}});
  }

  /// End state of a complete purge of [seedUnsentWork], before the feedback
  /// sweep removes the evidence files.
  void expectPurged() {
    final raw = rawQueue();
    expect(raw.where((e) => e['training_session_id'] == 'target'), isEmpty);
    // `meal-later` (another day) may already have been sent by a sync.
    expect(raw.map((e) => e['id']).where((id) => id != 'meal-later'),
      ['other-action', 'other-mark', 'legacy-other-day']);
    // The day chain of the remaining work is written as _enqueueAction does.
    expect(raw.singleWhere((e) => e['id'] == 'other-action').containsKey('predecessor_id'), isFalse);
    expect(raw.singleWhere((e) => e['id'] == 'other-mark')['predecessor_id'], 'other-action');
    final record = storage.trainingExecutionDiscardRecord('target')!;
    expect(record['mode'], 'purge');
    expect(record['purge_state'], 'done');
    expect(storage.pendingTrainingExecutionPurgeIds(), isEmpty);
    final evidence = {for (final row in rawFeedback()) row['id']: row};
    for (final id in ['video-1', 'photo-1']) {
      // Handed to the discard pipeline, or already removed by its sweep.
      expect(evidence[id] == null || evidence[id]!['discard_requested'] == true,
        isTrue, reason: id);
      expect(evidence[id]?['status'], anyOf(isNull, 'discarding', 'failed'), reason: id);
    }
    expect(evidence['sent-1']!['status'], 'completed');
    expect(evidence['other-video']!['status'], 'queued');
    expect(storage.getActiveWorkouts().map((d) => d.exerciseId),
      ['te9:${request.date}:other']);
    expect(Hive.box<ActiveWorkoutHiveModel>('active_workout_box').values
      .where((d) => d.sessionId == 'target'), isEmpty);
    expect(storage.getCachedMap('training_completion_drafts')!.containsKey('target'), isFalse);
    expect(storage.getCachedMap(targetCircuit), isNull);
    expect(storage.getCachedMap(otherCircuit), isNotNull);
    expect(storage.getCachedList('completed_exercises_${request.date}'), isNot(contains('te1')));
    expect(storage.getPendingTrainingExecutions().map((e) => e['id']), ['other']);
    expect(sentTarget(), isFalse);
  }

  // ---------------------------------------------------------------------
  // v1 tombstones (earlier builds): raw retention, never purged.
  // ---------------------------------------------------------------------

  test('v1 tombstone hides only target, preserves raw queue and evidence, survives reopen', () async {
    final rawQueueBytes = jsonEncode(storage.getCachedList('offline_sync_actions'));
    final other = jsonEncode(storage.getPendingSyncActions().last);
    final file = File('${directory.path}/pending-evidence')..writeAsStringSync('bytes');
    await storage.saveFeedbackUploadQueue([
      {'id': 'independent', ...storage.queueIdentity, 'training_session_id': 'other',
        'status': 'queued', 'local_path': file.path},
    ]);
    final workout = ActiveWorkoutHiveModel(trainingId: 'training', sessionId: 'target',
      exerciseId: 'exercise:${request.date}:target', currentSet: 1, completedSets: 0);
    await storage.saveActiveWorkout(workout);
    // What RD1 wrote: format_version 1, no purge.
    await storage.persistTrainingExecutionDiscard(request);
    expect(storage.trainingExecutionDiscardRecord('target')!['format_version'], 1);
    expect(storage.getPendingTrainingExecutions().map((e) => e['id']), ['other']);
    expect(storage.getConfirmedTrainingExecutions('training', request.date).single['id'], 'confirmed');
    expect(storage.getTrainingCompletionDraft('training', request.date, 'target'), isNull);
    expect(storage.getActiveWorkout(workout.exerciseId), isNull);
    expect(storage.getActiveWorkouts(), isEmpty);
    expect(() => storage.saveActiveWorkout(workout), throwsStateError);
    expect(jsonEncode(storage.getPendingSyncActions().single), other);
    expect(jsonEncode(storage.getCachedList('offline_sync_actions')), rawQueueBytes);
    expect(file.readAsStringSync(), 'bytes');
    expect(storage.getFeedbackUploadQueue(), hasLength(1));
    expect(httpCalls, 0);
    expect(() => storage.saveFeedbackUploadQueue([
      ...storage.getFeedbackUploadQueue(),
      {'id': 'late-target-evidence', ...storage.queueIdentity,
        'training_session_id': 'target', 'status': 'queued'},
    ]), throwsStateError);
    expect(storage.getFeedbackUploadQueue(), hasLength(1));
    await reopen();
    expect(storage.getPendingSyncActions().single['id'], 'other-action');
    expect(service.completionBlocker('training', request.date, 'target'), isNull);
    await service.resumeExecutionPurges();
    await service.syncPendingActions();
    expect(httpCalls, 0);
    // Never purged: a v1 discard was consented as "kept on this phone".
    expect(jsonEncode(storage.getCachedList('offline_sync_actions')), rawQueueBytes);
    expect(Hive.box<ActiveWorkoutHiveModel>('active_workout_box').values
      .where((d) => d.sessionId == 'target'), hasLength(1));
    expect(storage.getPendingTrainingExecutions().map((e) => e['id']), ['other']);
    expect((await service.discardTrainingExecution(request)).reason,
      TrainingExecutionDiscardReason.alreadyDiscarded);
    await expectLater(service.queueTrainingCompletion(request.date,
      trainingId: 'training', sessionId: 'target'), throwsStateError);
    await expectLater(service.queueExerciseCompletion('exercise', request.date,
      completed: true, sessionId: 'target'), throwsStateError);
    expect(httpCalls, 0);
  });

  test('v1 discarded raw closure survives unrelated enqueue and acknowledgement', () async {
    final queue = storage.getPendingSyncActions();
    queue.first.addAll({
      'operation_id': 'retained-operation',
      'operation_revision': 7,
      'attempts': 3,
      'failure_metadata': {'code': 'conflict', 'revisions': [4, 7]},
    });
    await storage.savePendingSyncActions(queue);
    final rawClosure = jsonEncode(queue.first);
    await storage.persistTrainingExecutionDiscard(request);

    final foreign = {'id': 'foreign', ...storage.queueIdentity,
      'owner_id': 'B', 'type': 'complete_training',
      'training_session_id': 'target', 'status': 'failed'};
    final unowned = {'id': 'unowned', 'type': 'mark_meal_completed'};
    await storage.cacheData('offline_sync_actions', [
      ...storage.getCachedList('offline_sync_actions')!, foreign, unowned,
    ]);
    final foreignBytes = jsonEncode(foreign);
    final unownedBytes = jsonEncode(unowned);
    void expectRetained() {
      final raw = storage.getCachedList('offline_sync_actions')!.whereType<Map>();
      expect(jsonEncode(raw.singleWhere((e) => e['id'] == 'closure')), rawClosure);
      expect(jsonEncode(raw.singleWhere((e) => e['id'] == 'foreign')), foreignBytes);
      expect(jsonEncode(raw.singleWhere((e) => e['id'] == 'unowned')), unownedBytes);
      expect(storage.getPendingSyncActions().any((e) => e['id'] == 'closure'), isFalse);
    }

    await storage.savePendingSyncActions([
      ...storage.getPendingSyncActions(),
      {'id': 'unrelated', ...storage.queueIdentity,
        'operation_id': 'unrelated-operation', 'type': 'mark_meal_completed',
        'meal_id': 'meal', 'date': '2026-09-06', 'status': 'queued'},
    ]);
    expectRetained();
    expect(storage.getPendingSyncActions().map((e) => e['id']),
      ['other-action', 'unrelated']);
    await service.syncPendingActions();
    expect(httpCalls, 1);
    expect(storage.getPendingSyncActions().single['id'], 'other-action');
    expectRetained();

    await reopen();
    expectRetained();
    current = const LocalAuthSession(uid: 'B', generation: 2);
    expect(storage.getPendingSyncActions(), isEmpty);
    expect(storage.isTrainingExecutionDiscarded('target'), isFalse);
    await storage.savePendingSyncActions([]);
    current = const LocalAuthSession(uid: 'A', generation: 1);
    expectRetained();
    expect((await service.discardTrainingExecution(request)).reason,
      TrainingExecutionDiscardReason.alreadyDiscarded);
    await service.syncPendingActions();
    expect(httpCalls, 1);
    expectRetained();
    await storage.clearPendingSyncActions();
    await storage.clearPendingSyncActions();
    expect(storage.getPendingSyncActions(), isEmpty);
    expectRetained();
    expect(() => storage.savePendingSyncActions([queue.first]), throwsStateError);
    expectRetained();
  });

  // ---------------------------------------------------------------------
  // Refusals without writes.
  // ---------------------------------------------------------------------

  test('wrong owner and stale generation are rejected without writes', () async {
    current = const LocalAuthSession(uid: 'B', generation: 2);
    expect((await service.discardTrainingExecution(request)).reason,
      TrainingExecutionDiscardReason.wrongOwner);
    current = const LocalAuthSession(uid: 'A', generation: 3);
    expect((await service.discardTrainingExecution(request)).reason,
      TrainingExecutionDiscardReason.staleSession);
    expect(storage.getPendingSyncActions(), hasLength(2));
  });

  test('owner switch between inspection and command is rejected without writes', () async {
    final inspection = service.inspectTrainingExecutionDiscard(request);
    expect(inspection.canDiscard, isTrue);
    current = const LocalAuthSession(uid: 'B', generation: 2);
    expect((await service.discardTrainingExecution(
        request.confirming(inspection.impact!.fingerprint))).reason,
      TrainingExecutionDiscardReason.wrongOwner);
    current = const LocalAuthSession(uid: 'A', generation: 1);
    expect(storage.isTrainingExecutionDiscarded('target'), isFalse);
    expect(rawQueue(), hasLength(2));
  });

  test('confirmed target cannot be discarded', () async {
    final confirmed = TrainingExecutionDiscardRequest(ownerId: 'A',
      sessionStamp: storage.sessionStamp!, executionId: 'confirmed',
      trainingId: 'training', date: request.date);
    expect((await service.discardTrainingExecution(confirmed)).reason,
      TrainingExecutionDiscardReason.confirmed);
  });

  test('unknown legacy closure ownership fails closed', () async {
    await storage.cacheData('offline_sync_actions', [
      {'id': 'legacy', 'type': 'complete_training', 'training_session_id': 'target',
        'training_id': 'training', 'date': request.date, 'status': 'failed'},
    ]);
    expect((await service.discardTrainingExecution(request)).reason,
      TrainingExecutionDiscardReason.unknownOwnership);
  });

  test('evidence of the target in another namespace owner fails closed', () async {
    await storage.cacheData('feedback_upload_queue', [
      {'id': 'foreign-video', ...storage.queueIdentity, 'owner_id': 'B',
        'training_session_id': 'target', 'status': 'queued'},
    ]);
    expect(service.inspectTrainingExecutionDiscard(request).reason,
      TrainingExecutionDiscardReason.unknownOwnership);
  });

  test('a request without confirmed fingerprint only discards an empty impact', () async {
    // The fixture has a queued closure and notes: not an empty impact.
    expect((await service.discardTrainingExecution(request)).reason,
      TrainingExecutionDiscardReason.changedSinceConfirmation);
    expect(storage.isTrainingExecutionDiscarded('target'), isFalse);
    expect(rawQueue(), hasLength(2));
    // Nothing unsent at all: the RD1-style request is enough.
    await storage.savePendingSyncActions([storage.getPendingSyncActions().last]);
    await storage.cacheData('training_completion_drafts', <String, dynamic>{});
    final inspection = service.inspectTrainingExecutionDiscard(request);
    expect(inspection.impact!.isEmpty, isTrue);
    expect((await service.discardTrainingExecution(request)).reason,
      TrainingExecutionDiscardReason.discarded);
  });

  // Earlier contract (RD1): any unsent dependency of the target blocked the
  // discard. Now unsent work bound to the target is deleted with informed
  // consent; only unsent work that cannot be attributed to it (written by
  // earlier builds without a session id on the same day) still blocks.
  for (final kind in ['exercise', 'evidence', 'legacy-exercise']) {
    test('$kind dependency: ${kind == 'legacy-exercise' ? 'blocks without deleting anything' : 'purged with informed consent, nothing sent'}', () async {
      if (kind == 'evidence') {
        await storage.saveFeedbackUploadQueue([
          {'id': 'evidence', ...storage.queueIdentity, 'training_session_id': 'target',
            'media_type': 'VIDEO', 'status': 'queued'},
        ]);
      } else {
        await storage.savePendingSyncActions([
          ...storage.getPendingSyncActions(),
          {'id': 'exercise', ...storage.queueIdentity, 'type': 'mark_exercise_completed',
            if (kind != 'legacy-exercise') 'training_session_id': 'target',
            'training_exercise_id': 'te1',
            'date': request.date, 'status': 'failed'},
        ]);
      }
      if (kind == 'legacy-exercise') {
        expect((await service.discardTrainingExecution(request)).reason,
          TrainingExecutionDiscardReason.unsentDependencies);
        expect(storage.getTrainingCompletionDraft('training', request.date, 'target'), isNotNull);
        expect(rawQueue(), hasLength(3));
        expect(storage.isTrainingExecutionDiscarded('target'), isFalse);
      } else {
        final impact = service.inspectTrainingExecutionDiscard(request).impact!;
        expect(kind == 'evidence' ? impact.evidenceCount : impact.exerciseCount, 1);
        expect((await confirmAndDiscard()).reason, TrainingExecutionDiscardReason.discarded);
        expect(rawQueue().where((e) => e['training_session_id'] == 'target'), isEmpty);
        if (kind == 'evidence') {
          expect(rawFeedback().single['discard_requested'], isTrue);
        }
        expect(storage.getCachedMap('training_completion_drafts')!.containsKey('target'), isFalse);
      }
      expect(httpCalls, 0);
    });
  }

  // ---------------------------------------------------------------------
  // Informed purge.
  // ---------------------------------------------------------------------

  test('informed purge deletes only unsent work of the target and sends nothing', () async {
    await seedUnsentWork();
    final inspection = service.inspectTrainingExecutionDiscard(request);
    expect(inspection.reason, TrainingExecutionDiscardReason.eligible);
    final impact = inspection.impact!;
    // te1 (mark + video), te2 (3 sets), te3 (draft, 2 sets), te4 (circuit,
    // 1 set), te5 (photo).
    expect(impact.exerciseCount, 5);
    expect(impact.setCount, 6);
    expect(impact.evidenceCount, 2);
    expect(impact.evidenceByMediaType, {'VIDEO': 1, 'PHOTO': 1});
    expect(impact.progressActionCount, 3);
    expect(impact.includesCompletion, isTrue);
    expect(impact.sentEvidenceCount, 1);
    expect(service.inspectTrainingExecutionDiscard(request).impact!.fingerprint,
      impact.fingerprint, reason: 'stable for the same data');

    expect((await service.discardTrainingExecution(
        request.confirming(impact.fingerprint))).reason,
      TrainingExecutionDiscardReason.discarded);
    expect(httpCalls, 0);
    expectPurged();

    final repository = _Repository();
    final feedback = feedbackService(repository);
    await feedback.processQueue();
    expect(repository.uploads, isEmpty);
    expect(repository.creates, 0);
    expect(video.existsSync(), isFalse);
    expect(photo.existsSync(), isFalse);
    expect(otherVideo.existsSync(), isTrue);
    expect(rawFeedback().map((row) => row['id']), ['sent-1', 'other-video']);
    await feedback.dispose();

    // Late writers of the execution are refused or dropped; nothing returns.
    await expectLater(service.queueExerciseCompletion('te1', request.date,
      completed: true, sessionId: 'target'), throwsStateError);
    await storage.cacheData(targetCircuit, {'training_session_id': 'target',
      'performances': {'te4': [{'reps': 5}]}});
    expect(storage.getCachedMap(targetCircuit), isNull);

    // The sync keeps working for everything else.
    await service.syncPendingActions();
    expect(sent.map((r) => r['path']), ['/progress/meals/complete']);
    expect(sentTarget(), isFalse);
    expect((await service.discardTrainingExecution(request)).reason,
      TrainingExecutionDiscardReason.alreadyDiscarded);
  });

  test('evidence file deletion failure stays retryable and is never uploaded', () async {
    await seedUnsentWork();
    expect((await confirmAndDiscard()).reason, TrainingExecutionDiscardReason.discarded);
    var failVideo = true;
    final repository = _Repository();
    final feedback = feedbackService(repository, deleteFile: (path) async {
      if (path == video.path && failVideo) {
        throw FileSystemException('locked', path);
      }
      final file = File(path);
      if (await file.exists()) await file.delete();
    });
    await feedback.processQueue();
    final retained = rawFeedback().singleWhere((row) => row['id'] == 'video-1');
    expect(retained['discard_requested'], isTrue);
    expect(retained['last_error'], startsWith('cleanup_failed'));
    expect(video.existsSync(), isTrue);
    expect(storage.getFeedbackUploadQueue().where((row) => row['id'] == 'video-1'
        && row['status'] == 'queued'), isEmpty);
    failVideo = false;
    await feedback.processQueue();
    expect(video.existsSync(), isFalse);
    expect(rawFeedback().any((row) => row['id'] == 'video-1'), isFalse);
    expect(repository.uploads, isEmpty);
    await feedback.dispose();
    expect(httpCalls, 0);
  });

  for (final step in _PurgeStep.values) {
    test('crash at purge step ${step.name} is finished on restart; nothing sent', () async {
      await seedUnsentWork();
      final inspection = service.inspectTrainingExecutionDiscard(request);
      final failing = _StepFailingStorage(currentSession: () => current, step: step);
      final writer = OfflineSyncService(client, failing, isAuthenticated: () => true,
        authenticationChanges: const Stream<bool>.empty(),
        connectivityChanges: const Stream<bool>.empty());
      // Committed before the failure: the discard has happened.
      expect((await writer.discardTrainingExecution(
          request.confirming(inspection.impact!.fingerprint))).reason,
        TrainingExecutionDiscardReason.discarded);
      await writer.dispose();
      expect(storage.trainingExecutionDiscardRecord('target')!['purge_state'], 'pending');
      expect(storage.pendingTrainingExecutionPurgeIds(), ['target']);
      // Meanwhile the projection hides all of it from every sender.
      expect(storage.getPendingSyncActions()
        .where((e) => e['training_session_id'] == 'target'), isEmpty);
      expect(storage.getFeedbackUploadQueue().where((row) =>
          row['training_session_id'] == 'target' &&
          row['status'] == 'queued'), isEmpty);
      expect(storage.getActiveWorkouts().where((d) => d.sessionId == 'target'), isEmpty);
      expect(storage.getTrainingCompletionDraft('training', request.date, 'target'), isNull);

      await reopen();
      final repository = _Repository();
      final restarted = OfflineSyncService(client, storage, isAuthenticated: () => true,
        authenticationChanges: const Stream<bool>.empty(),
        connectivityChanges: const Stream<bool>.empty());
      final feedback = feedbackService(repository, sync: restarted);
      // Either start resumes the purge; the order of both is not fixed.
      if (step.index.isEven) {
        await restarted.init();
        await feedback.init();
      } else {
        await feedback.init();
        await restarted.init();
      }
      expectPurged();
      await feedback.processQueue();
      expect(video.existsSync(), isFalse);
      expect(photo.existsSync(), isFalse);
      expect(otherVideo.existsSync(), isTrue);
      expect(repository.uploads, isEmpty);
      expect(sentTarget(), isFalse);
      await feedback.dispose();
      await restarted.dispose();
    });
  }

  test('crash between purging the actions and rebuilding the day caches: resume rebuilds the day', () async {
    await seedUnsentWork();
    final day = 'completed_exercises_${request.date}';
    expect(storage.getCachedList(day), contains('te1'));
    final inspection = service.inspectTrainingExecutionDiscard(request);
    final failing = _StepFailingStorage(currentSession: () => current,
      step: _PurgeStep.caches);
    final writer = OfflineSyncService(client, failing, isAuthenticated: () => true,
      authenticationChanges: const Stream<bool>.empty(),
      connectivityChanges: const Stream<bool>.empty());
    expect((await writer.discardTrainingExecution(
        request.confirming(inspection.impact!.fingerprint))).reason,
      TrainingExecutionDiscardReason.discarded);
    await writer.dispose();
    // Step 1 written, step 2 not: on resume no action of the target is left.
    expect(rawQueue().where((e) => e['training_session_id'] == 'target'), isEmpty);
    expect(storage.getCachedList(day), contains('te1'));
    await reopen();
    final restarted = OfflineSyncService(client, storage, isAuthenticated: () => true,
      authenticationChanges: const Stream<bool>.empty(),
      connectivityChanges: const Stream<bool>.empty());
    // Only the resume (not init's rebuild of failed days) runs here.
    await restarted.resumeExecutionPurges();
    expect(storage.getCachedList(day), isNot(contains('te1')));
    expect(storage.trainingExecutionDiscardRecord('target')!['purge_state'], 'done');
    expect(sentTarget(), isFalse);
    await restarted.dispose();
  });

  test('pending purge of A is not touched while B is signed in, then finished for A', () async {
    await seedUnsentWork();
    final inspection = service.inspectTrainingExecutionDiscard(request);
    final failing = _StepFailingStorage(currentSession: () => current,
      step: _PurgeStep.actions);
    final writer = OfflineSyncService(client, failing, isAuthenticated: () => true,
      authenticationChanges: const Stream<bool>.empty(),
      connectivityChanges: const Stream<bool>.empty());
    expect((await writer.discardTrainingExecution(
        request.confirming(inspection.impact!.fingerprint))).reason,
      TrainingExecutionDiscardReason.discarded);
    await writer.dispose();
    final rawA = jsonEncode(rawQueue());

    current = const LocalAuthSession(uid: 'B', generation: 2);
    await storage.savePendingSyncActions([
      {'id': 'b-meal', ...storage.queueIdentity, 'type': 'mark_meal_completed',
        'meal_id': 'meal-b', 'date': '2026-09-06', 'status': 'queued'},
    ]);
    final restarted = OfflineSyncService(client, storage, isAuthenticated: () => true,
      authenticationChanges: const Stream<bool>.empty(),
      connectivityChanges: const Stream<bool>.empty());
    await restarted.init();
    expect(sent.single['data'], {'meal_id': 'meal-b', 'date': '2026-09-06'});
    expect(storage.getPendingSyncActions(), isEmpty);

    current = const LocalAuthSession(uid: 'A', generation: 3);
    expect(jsonEncode(rawQueue()), rawA, reason: "B's session never wrote A's namespace");
    expect(storage.trainingExecutionDiscardRecord('target')!['purge_state'], 'pending');
    await restarted.syncPendingActions();
    expectPurged();
    await restarted.dispose();
  });

  test('interrupted commit (index written, tombstone not) changes nothing', () async {
    final failing = _FailingStorage(currentSession: () => current, afterCommit: false);
    final writer = OfflineSyncService(client, failing, isAuthenticated: () => true,
      authenticationChanges: const Stream<bool>.empty(),
      connectivityChanges: const Stream<bool>.empty());
    expect((await confirmAndDiscard(writer)).reason,
      TrainingExecutionDiscardReason.storageFailure);
    await writer.dispose();
    expect(storage.pendingTrainingExecutionPurgeIds(), ['target']);
    await reopen();
    await service.resumeExecutionPurges();
    expect(storage.pendingTrainingExecutionPurgeIds(), isEmpty);
    expect(storage.isTrainingExecutionDiscarded('target'), isFalse);
    expect(rawQueue(), hasLength(2));
    expect(storage.getTrainingCompletionDraft('training', request.date, 'target'), isNotNull);
  });

  // ---------------------------------------------------------------------
  // In flight and races.
  // ---------------------------------------------------------------------

  test('in-flight HTTP barrier refuses discard rather than waiting and deleting', () async {
    final started = Completer<void>();
    final release = Completer<void>();
    respond = (options, handler) async {
      started.complete();
      await release.future;
      handler.resolve(Response(requestOptions: options, statusCode: 200,
        data: {'operation_revision': 5, 'sync_revision': 5}));
    };
    final queue = storage.getPendingSyncActions();
    queue.first['status'] = 'queued';
    queue.first.remove('last_error');
    await storage.savePendingSyncActions(queue);
    final inspection = service.inspectTrainingExecutionDiscard(request);
    expect(inspection.canDiscard, isTrue);
    final syncing = service.syncPendingActions();
    await started.future;
    final result = await service.discardTrainingExecution(
        request.confirming(inspection.impact!.fingerprint));
    expect(result.reason, TrainingExecutionDiscardReason.inFlight);
    release.complete();
    await syncing;
    expect(storage.getConfirmedTrainingExecutions('training', request.date)
      .any((e) => e['id'] == 'target'), isTrue);
    expect((await service.discardTrainingExecution(request)).reason,
      TrainingExecutionDiscardReason.confirmed);
  });

  // 409 PROGRESS_OPERATION_CONFLICT: the API raises it only when a receipt
  // of this operation id exists, so the operation was delivered. A version
  // conflict is raised after finding no receipt: provably not delivered.
  for (final outcome in ['5xx', 'receiveTimeout', '409-operation',
      'connectionError', '400', '409-version']) {
    final ambiguous = const ['5xx', 'receiveTimeout', '409-operation']
        .contains(outcome);
    test('send started after inspection ($outcome): ${ambiguous ? 'possibly sent, purged after a fresh confirmation' : 'provably undelivered stays purgeable as confirmed'}', () async {
      final started = Completer<void>();
      final release = Completer<void>();
      respond = (options, handler) async {
        started.complete();
        await release.future;
        handler.reject(switch (outcome) {
          '5xx' => DioException(requestOptions: options,
              type: DioExceptionType.badResponse,
              response: Response(requestOptions: options, statusCode: 503)),
          '400' => DioException(requestOptions: options,
              type: DioExceptionType.badResponse,
              response: Response(requestOptions: options, statusCode: 400,
                data: {'code': 'VALIDATION'})),
          '409-operation' => DioException(requestOptions: options,
              type: DioExceptionType.badResponse,
              response: Response(requestOptions: options, statusCode: 409,
                data: {'code': 'PROGRESS_OPERATION_CONFLICT'})),
          '409-version' => DioException(requestOptions: options,
              type: DioExceptionType.badResponse,
              response: Response(requestOptions: options, statusCode: 409,
                data: {'code': 'PROGRESS_VERSION_CONFLICT',
                  'current_revision': 7})),
          'receiveTimeout' => DioException(requestOptions: options,
              type: DioExceptionType.receiveTimeout),
          _ => DioException(requestOptions: options,
              type: DioExceptionType.connectionError),
        });
      };
      await storage.savePendingSyncActions([
        {'id': 'mark', ...storage.queueIdentity, 'type': 'mark_exercise_completed',
          'training_session_id': 'target', 'training_id': 'training',
          'training_exercise_id': 'te1', 'exercise_id': 'e1',
          'date': request.date, 'status': 'queued', 'expected_revision': 4},
      ]);
      final inspection = service.inspectTrainingExecutionDiscard(request);
      expect(inspection.canDiscard, isTrue);
      final syncing = service.syncPendingActions();
      await started.future;
      expect((await service.discardTrainingExecution(
          request.confirming(inspection.impact!.fingerprint))).reason,
        TrainingExecutionDiscardReason.inFlight);
      release.complete();
      await syncing;
      expect(rawQueue().single.containsKey('delivery_unknown'), ambiguous);
      if (ambiguous) expect(rawQueue().single['delivery_unknown'], isTrue);
      final result = await service.discardTrainingExecution(
          request.confirming(inspection.impact!.fingerprint));
      if (ambiguous) {
        // The user was told nothing was possibly sent: consent is asked again.
        expect(result.reason, TrainingExecutionDiscardReason.changedSinceConfirmation);
        expect(storage.isTrainingExecutionDiscarded('target'), isFalse);
        final again = service.inspectTrainingExecutionDiscard(request);
        expect(again.reason, TrainingExecutionDiscardReason.eligible);
        expect(again.impact!.possiblySentCount, 1);
        expect((await service.discardTrainingExecution(
            request.confirming(again.impact!.fingerprint))).reason,
          TrainingExecutionDiscardReason.discarded);
      } else {
        expect(result.reason, TrainingExecutionDiscardReason.discarded);
      }
      expect(rawQueue().where((e) => e['training_session_id'] == 'target'), isEmpty);
      expect(httpCalls, 1, reason: 'nothing is sent by the discard');
    });
  }

  test('dependency added while waiting for sync is rechecked at mutation time', () async {
    final started = Completer<void>();
    final release = Completer<void>();
    respond = (options, handler) async {
      started.complete();
      await release.future;
      await ok(options, handler);
    };
    await storage.savePendingSyncActions([
      storage.getPendingSyncActions().first,
      {'id': 'independent-meal', ...storage.queueIdentity, 'type': 'mark_meal_completed',
        'meal_id': 'meal', 'date': '2026-09-06', 'status': 'queued'},
    ]);
    final inspection = service.inspectTrainingExecutionDiscard(request);
    final syncing = service.syncPendingActions();
    await started.future;
    final discarding = service.discardTrainingExecution(
        request.confirming(inspection.impact!.fingerprint));
    await storage.saveFeedbackUploadQueue([
      {'id': 'new-dependency', ...storage.queueIdentity,
        'training_session_id': 'target', 'status': 'queued'},
    ]);
    release.complete();
    await syncing;
    // Consent covered what was shown, not the evidence added afterwards.
    expect((await discarding).reason, TrainingExecutionDiscardReason.changedSinceConfirmation);
    expect(storage.isTrainingExecutionDiscarded('target'), isFalse);
    expect(rawFeedback().single['status'], 'queued');
  });

  // Earlier contract: any persisted `uploading`/`processing` row blocked as
  // in flight. Only a live upload of this process blocks now; the same status
  // without a live sender is what a crash left: that attempt is over. Feedback
  // creation runs only after `verified_upload_id`, so only `processing`
  // (verified) may have reached the server.
  for (final kind in ['uploading', 'processing', 'checkpoint-uploading']) {
    test('evidence $kind left by a crash is purged, possibly sent only once verified', () async {
      await storage.saveFeedbackUploadQueue([
        {'id': 'video', ...storage.queueIdentity, 'training_session_id': 'target',
          'media_type': 'VIDEO',
          'status': kind == 'processing' ? 'processing' : 'uploading',
          if (kind == 'processing') ...{'verified_upload_id': 'upload-1',
            'verified_file_url': 'https://r2/video'},
          if (kind == 'checkpoint-uploading')
            'upload_checkpoint': {'upload_id': 'upload-1', 'generation': 0}},
      ]);
      final inspection = service.inspectTrainingExecutionDiscard(request);
      expect(inspection.reason, TrainingExecutionDiscardReason.eligible);
      expect(inspection.impact!.evidenceCount, 1);
      expect(inspection.impact!.possiblySentCount, kind == 'processing' ? 1 : 0);
      expect((await confirmAndDiscard()).reason, TrainingExecutionDiscardReason.discarded);
      final row = rawFeedback().single;
      expect(row['discard_requested'], isTrue);
      expect(row['status'], 'discarding');
      expect(httpCalls, 0);
    });
  }

  test('a live evidence upload blocks without writes; purgeable once it settles', () async {
    final file = File('${directory.path}/live.mp4')..writeAsStringSync('video');
    await storage.saveFeedbackUploadQueue([
      {'id': 'live', ...storage.queueIdentity, 'training_session_id': 'target',
        'training_id': 'training', 'assignment_date': request.date,
        'media_type': 'VIDEO', 'content_type': 'video/mp4',
        'file_path': file.path, 'status': 'queued', 'attempts': 0},
    ]);
    final repository = _BarrierRepository();
    final feedback = feedbackService(repository);
    final processing = feedback.processQueue();
    await repository.started.future;
    expect(rawFeedback().single['status'], 'uploading');
    final before = jsonEncode(rawFeedback());
    final beforeQueue = jsonEncode(rawQueue());
    expect(service.inspectTrainingExecutionDiscard(request).reason,
      TrainingExecutionDiscardReason.inFlight);
    expect((await service.discardTrainingExecution(request)).reason,
      TrainingExecutionDiscardReason.inFlight);
    expect(jsonEncode(rawFeedback()), before);
    expect(jsonEncode(rawQueue()), beforeQueue);
    expect(storage.isTrainingExecutionDiscarded('target'), isFalse);
    // No connection: the upload settles back to the queue, not delivered.
    repository.release.completeError(DioException(
      requestOptions: RequestOptions(path: '/uploads'),
      type: DioExceptionType.connectionError));
    await processing;
    expect(rawFeedback().single['status'], 'queued');
    final settled = service.inspectTrainingExecutionDiscard(request);
    expect(settled.impact!.possiblySentCount, 0);
    expect((await confirmAndDiscard()).reason, TrainingExecutionDiscardReason.discarded);
    await feedback.processQueue();
    expect(file.existsSync(), isFalse);
    expect(repository.uploads, ['live']);
    await feedback.dispose();
  });

  test('progress action left uploading by a crash is purged as possibly sent', () async {
    await storage.savePendingSyncActions([
      ...storage.getPendingSyncActions(),
      {'id': 'mark', ...storage.queueIdentity, 'type': 'mark_exercise_completed',
        'training_session_id': 'target', 'training_exercise_id': 'te1',
        'date': request.date, 'status': 'uploading', 'delivery_tracking': 1,
        'delivery_unknown': true, 'claimed_at': '2026-09-05T10:00:00.000Z'},
    ]);
    final inspection = service.inspectTrainingExecutionDiscard(request);
    expect(inspection.reason, TrainingExecutionDiscardReason.eligible);
    expect(inspection.impact!.possiblySentCount, 1);
    expect((await confirmAndDiscard()).reason, TrainingExecutionDiscardReason.discarded);
    expect(rawQueue().map((e) => e['id']), ['other-action']);
    expect(httpCalls, 0);
  });

  test('atomic write interruption has no partial projection; concurrent calls recheck', () async {
    final inspection = service.inspectTrainingExecutionDiscard(request);
    expect(inspection.canDiscard, isTrue);
    final confirmed = request.confirming(inspection.impact!.fingerprint);
    final barrier = _BarrierStorage(currentSession: () => current);
    final writer = OfflineSyncService(client, barrier, isAuthenticated: () => true,
      authenticationChanges: const Stream<bool>.empty(),
      connectivityChanges: const Stream<bool>.empty());
    final first = writer.discardTrainingExecution(confirmed);
    await barrier.started.future;
    final second = writer.discardTrainingExecution(confirmed);
    expect(storage.getPendingSyncActions(), hasLength(2));
    barrier.release.complete();
    expect((await first).reason, TrainingExecutionDiscardReason.discarded);
    expect((await second).reason, TrainingExecutionDiscardReason.alreadyDiscarded);
    await writer.dispose();
  });

  test('generation change during write barrier cannot discard the new session', () async {
    final inspection = service.inspectTrainingExecutionDiscard(request);
    expect(inspection.canDiscard, isTrue);
    final barrier = _BarrierStorage(currentSession: () => current);
    final writer = OfflineSyncService(client, barrier, isAuthenticated: () => true,
      authenticationChanges: const Stream<bool>.empty(),
      connectivityChanges: const Stream<bool>.empty());
    final pending = writer.discardTrainingExecution(
        request.confirming(inspection.impact!.fingerprint));
    await barrier.started.future;
    current = const LocalAuthSession(uid: 'A', generation: 2);
    barrier.release.complete();
    expect((await pending).reason, TrainingExecutionDiscardReason.staleSession);
    expect(storage.isTrainingExecutionDiscarded('target'), isFalse);
    expect(storage.getPendingSyncActions(), hasLength(2));
    await writer.dispose();
  });

  for (final afterCommit in [false, true]) {
    test('write failure ${afterCommit ? 'after' : 'before'} atomic commit recovers on restart', () async {
      final failing = _FailingStorage(currentSession: () => current, afterCommit: afterCommit);
      final writer = OfflineSyncService(client, failing, isAuthenticated: () => true,
        authenticationChanges: const Stream<bool>.empty(),
        connectivityChanges: const Stream<bool>.empty());
      final inspection = service.inspectTrainingExecutionDiscard(request);
      final confirmed = request.confirming(inspection.impact!.fingerprint);
      expect((await writer.discardTrainingExecution(confirmed)).reason,
        TrainingExecutionDiscardReason.storageFailure);
      await writer.dispose();
      await reopen();
      expect(storage.getPendingSyncActions().length, afterCommit ? 1 : 2);
      if (afterCommit) await service.resumeExecutionPurges();
      expect((await service.discardTrainingExecution(confirmed)).reason,
        afterCommit ? TrainingExecutionDiscardReason.alreadyDiscarded :
          TrainingExecutionDiscardReason.discarded);
      expect(rawQueue().map((e) => e['id']), ['other-action']);
      expect(storage.pendingTrainingExecutionPurgeIds(), isEmpty);
      await storage.clearCache();
      expect(storage.getPendingSyncActions().single['id'], 'other-action');
    });
  }

  // ---------------------------------------------------------------------
  // Ambiguous delivery (finished sends without a definitive answer). Earlier
  // contract: blocked as `deliveryUnknown`. Now purged locally like unsent
  // work, counted in `possiblySentCount` (part of the fingerprint), and never
  // sent again.
  // ---------------------------------------------------------------------

  test('unproven exercise draft completion is purged as possibly sent', () async {
    await storage.saveActiveWorkout(ActiveWorkoutHiveModel(trainingId: 'training',
      sessionId: 'target', exerciseId: 'exercise:${request.date}:target',
      currentSet: 2, completedSets: 1, completionOperationId: 'unproven-operation'));
    final inspection = service.inspectTrainingExecutionDiscard(request);
    expect(inspection.impact!.possiblySentCount, 1);
    expect((await confirmAndDiscard()).reason, TrainingExecutionDiscardReason.discarded);
    expect(storage.getActiveWorkouts(), isEmpty);
    expect(httpCalls, 0);
  });

  // Same rule as the exercise draft: a frozen circuit completion identity
  // without its queued action may have been sent and acknowledged before the
  // snapshot was removed.
  for (final queued in [false, true]) {
    test('circuit snapshot completion ${queued ? 'with' : 'without'} its queued action: possibly sent ${queued ? 0 : 1}', () async {
      final key = 'active_circuit:A:${request.date}:training:block:target';
      await storage.cacheData(key, {'training_session_id': 'target',
        'performances': {'te4': [{'reps': 5}]},
        'completion_actions': {'te4': {'operation_id': 'circuit-op',
          'sets': [{'reps': 5}]}}});
      if (queued) {
        await storage.savePendingSyncActions([
          ...storage.getPendingSyncActions(),
          {'id': 'circuit-op', ...storage.queueIdentity,
            'type': 'mark_exercise_completed', 'training_session_id': 'target',
            'training_exercise_id': 'te4', 'date': request.date, 'status': 'queued'},
        ]);
      }
      final inspection = service.inspectTrainingExecutionDiscard(request);
      expect(inspection.reason, TrainingExecutionDiscardReason.eligible);
      expect(inspection.impact!.possiblySentCount, queued ? 0 : 1);
      expect((await confirmAndDiscard()).reason, TrainingExecutionDiscardReason.discarded);
      expect(storage.getCachedMap(key), isNull);
      expect(rawQueue().map((e) => e['id']), ['other-action']);
      expect(httpCalls, 0);
    });
  }

  test('draft completion identity with its queued action is not ambiguous', () async {
    await storage.saveActiveWorkout(ActiveWorkoutHiveModel(trainingId: 'training',
      sessionId: 'target', exerciseId: 'te1:${request.date}:target',
      currentSet: 2, completedSets: 1, completionOperationId: 'frozen-op'));
    await storage.savePendingSyncActions([
      ...storage.getPendingSyncActions(),
      {'id': 'frozen-op', ...storage.queueIdentity, 'type': 'mark_exercise_completed',
        'training_session_id': 'target', 'training_exercise_id': 'te1',
        'date': request.date, 'status': 'queued'},
    ]);
    expect((await confirmAndDiscard()).reason, TrainingExecutionDiscardReason.discarded);
    expect(storage.getActiveWorkouts(), isEmpty);
  });

  final ambiguousCases = <String, Map<String, dynamic>>{
    'tracked delivery_unknown': {'delivery_tracking': 1, 'delivery_unknown': true,
      'claimed_at': '2026-09-05T10:00:00.000Z'},
    'earlier build attempt (5xx)': {'attempts': 2, 'last_error': 'sync_request_failed'},
    'earlier build claim not held by a video': {'claimed_at': '2026-09-05T10:00:00.000Z'},
    'receipt missing after send': {'delivery_tracking': 1, 'delivery_unknown': true,
      'status': 'failed', 'last_error': 'progress_receipt_missing', 'attempts': 1},
  };
  for (final entry in ambiguousCases.entries) {
    test('ambiguous progress action (${entry.key}) is purged as possibly sent', () async {
      await storage.savePendingSyncActions([
        ...storage.getPendingSyncActions(),
        {'id': 'mark', ...storage.queueIdentity, 'type': 'mark_exercise_completed',
          'training_session_id': 'target', 'training_exercise_id': 'te1',
          'date': request.date, 'status': 'queued', ...entry.value},
      ]);
      final inspection = service.inspectTrainingExecutionDiscard(request);
      expect(inspection.reason, TrainingExecutionDiscardReason.eligible);
      expect(inspection.impact!.possiblySentCount, 1);
      expect(inspection.impact!.progressActionCount, 2);
      // The count is part of the consent: a fingerprint without it differs.
      expect((await service.discardTrainingExecution(request)).reason,
        TrainingExecutionDiscardReason.changedSinceConfirmation);
      expect((await confirmAndDiscard()).reason, TrainingExecutionDiscardReason.discarded);
      expect(rawQueue().map((e) => e['id']), ['other-action']);
      await service.syncPendingActions();
      expect(httpCalls, 0);
    });
  }

  test('earlier build claim returned while its own video was pending is purgeable', () async {
    await storage.saveFeedbackUploadQueue([
      {'id': 'video', ...storage.queueIdentity, 'training_session_id': 'target',
        'media_type': 'VIDEO', 'status': 'failed'},
    ]);
    await storage.savePendingSyncActions([
      ...storage.getPendingSyncActions(),
      {'id': 'mark', ...storage.queueIdentity, 'type': 'mark_exercise_completed',
        'training_session_id': 'target', 'training_exercise_id': 'te1',
        'last_set_feedback_client_upload_id': 'video',
        'claimed_at': '2026-09-05T10:00:00.000Z',
        'date': request.date, 'status': 'queued', 'attempts': 0},
    ]);
    expect((await confirmAndDiscard()).reason, TrainingExecutionDiscardReason.discarded);
  });

  test('verified upload without confirmed feedback is purged as possibly sent', () async {
    await storage.saveFeedbackUploadQueue([
      {'id': 'video', ...storage.queueIdentity, 'training_session_id': 'target',
        'status': 'queued', 'verified_upload_id': 'upload-1',
        'verified_file_url': 'https://r2/video'},
    ]);
    final inspection = service.inspectTrainingExecutionDiscard(request);
    expect(inspection.impact!.possiblySentCount, 1);
    expect((await confirmAndDiscard()).reason, TrainingExecutionDiscardReason.discarded);
    expect(rawFeedback().single['discard_requested'], isTrue);
    final repository = _Repository();
    final feedback = feedbackService(repository);
    await feedback.processQueue();
    expect(repository.creates, 0, reason: 'feedback is never created after the purge');
    await feedback.dispose();
    expect(httpCalls, 0);
  });

  test('discarded closure kept in the completion draft with unknown delivery is purged as possibly sent', () async {
    await storage.preserveDiscardedTrainingCompletion({
      'id': 'old-closure', 'type': 'complete_training', 'training_id': 'training',
      'training_session_id': 'target', 'date': request.date,
      'status': 'failed', 'attempts': 5, 'last_error': 'sync_request_failed',
    });
    expect(service.inspectTrainingExecutionDiscard(request).impact!.possiblySentCount, 1);
    expect((await confirmAndDiscard()).reason, TrainingExecutionDiscardReason.discarded);
    expect(storage.getCachedMap('training_completion_drafts')!.containsKey('target'), isFalse);
    expect(httpCalls, 0);
  });

  // Owner's real case (2.0.2): without network, timeouts and 5xx all left
  // the same trace (attempts > 0, sync_request_failed, no delivery marks), so
  // the session cannot be told apart from a delivered one. It is discardable:
  // purged as possibly sent, with its pending video, sending nothing.
  test('2.0.2 session with failed attempts and pending video is discardable, nothing sent', () async {
    final video = File('${directory.path}/legacy.mp4')..writeAsStringSync('video');
    await storage.saveFeedbackUploadQueue([
      {'id': 'legacy-video', ...storage.queueIdentity, 'training_session_id': 'target',
        'training_id': 'training', 'assignment_date': request.date,
        'training_exercise_id': 'te1', 'feedback_kind': 'LAST_SET',
        'media_type': 'VIDEO', 'content_type': 'video/mp4',
        'file_path': video.path, 'status': 'queued', 'attempts': 0},
      {'id': 'other-video', ...storage.queueIdentity, 'training_session_id': 'other',
        'training_id': 'training', 'assignment_date': request.date,
        'media_type': 'VIDEO', 'status': 'queued', 'attempts': 0,
        'next_attempt_at': DateTime.now().toUtc().add(const Duration(hours: 1)).toIso8601String()},
    ]);
    await storage.savePendingSyncActions([
      ...storage.getPendingSyncActions(),
      // Written by 2.0.2: no delivery_tracking / delivery_unknown fields.
      {'id': 'legacy-1', ...storage.queueIdentity, 'type': 'mark_exercise_completed',
        'training_session_id': 'target', 'training_id': 'training',
        'training_exercise_id': 'te1', 'exercise_id': 'e1', 'date': request.date,
        'last_set_feedback_client_upload_id': 'legacy-video',
        'sets': [{'set_number': 1, 'reps': 5}],
        'status': 'queued', 'attempts': 3, 'last_error': 'sync_request_failed',
        'claimed_at': '2026-11-23T10:00:00.000Z', 'expected_revision': 4,
        'next_attempt_at': DateTime.now().toUtc().add(const Duration(hours: 1)).toIso8601String()},
      {'id': 'legacy-2', ...storage.queueIdentity, 'type': 'mark_exercise_completed',
        'training_session_id': 'target', 'training_id': 'training',
        'training_exercise_id': 'te2', 'exercise_id': 'e2', 'date': request.date,
        'sets': [{'set_number': 1, 'reps': 8}, {'set_number': 2, 'reps': 8}],
        'status': 'queued', 'attempts': 1, 'last_error': 'sync_request_failed',
        'claimed_at': '2026-11-23T10:05:00.000Z', 'expected_revision': 4,
        'predecessor_id': 'legacy-1'},
    ]);
    // The purge releases links naming purged actions (other-action named the
    // target's closure); everything else of the other session is unchanged.
    String others() => jsonEncode(rawQueue()
        .where((e) => e['training_session_id'] == 'other')
        .map((e) => Map<String, dynamic>.from(e)..remove('predecessor_id'))
        .toList());
    final otherBefore = others();
    final inspection = service.inspectTrainingExecutionDiscard(request);
    expect(inspection.reason, TrainingExecutionDiscardReason.eligible);
    expect(inspection.impact!.possiblySentCount, 2);
    expect(inspection.impact!.evidenceCount, 1);
    expect(inspection.impact!.exerciseCount, 2);
    expect(inspection.impact!.setCount, 3);
    expect((await service.discardTrainingExecution(
        request.confirming(inspection.impact!.fingerprint))).reason,
      TrainingExecutionDiscardReason.discarded);
    expect(rawQueue().where((e) => e['training_session_id'] == 'target'), isEmpty);
    expect(others(), otherBefore);
    // Later syncs and the evidence queue send nothing of it.
    await service.syncPendingActions();
    final repository = _Repository();
    final feedback = feedbackService(repository);
    await feedback.processQueue();
    expect(repository.uploads, isEmpty);
    expect(repository.creates, 0);
    expect(video.existsSync(), isFalse);
    expect(rawFeedback().map((row) => row['id']), ['other-video']);
    expect(rawFeedback().single['status'], 'queued');
    await feedback.dispose();
    expect(httpCalls, 0);
    expect(sentTarget(), isFalse);
    expect(storage.getPendingTrainingExecutions().map((e) => e['id']), ['other']);
  });
}

enum _PurgeStep { actions, caches, evidence, drafts, done }

class _StepFailingStorage extends LocalStorage {
  _StepFailingStorage({super.currentSession, required this.step});
  final _PurgeStep step;

  Never _fail() => throw StateError('simulated crash at ${step.name}');

  @override
  Future<void> savePendingSyncActionsPurgingExecution(
      List<Map<String, dynamic>> entries, String executionId) async {
    if (step == _PurgeStep.actions) _fail();
    await super.savePendingSyncActionsPurgingExecution(entries, executionId);
  }

  // First write of the day cache rebuild, after the actions were purged.
  @override
  Future<void> cacheData(String key, dynamic value) async {
    if (step == _PurgeStep.caches && key.startsWith('day_progress_')) _fail();
    await super.cacheData(key, value);
  }

  @override
  Future<List<String>> requestTrainingExecutionEvidenceDiscard(
      String executionId) async {
    if (step == _PurgeStep.evidence) _fail();
    return super.requestTrainingExecutionEvidenceDiscard(executionId);
  }

  @override
  Future<void> removeTrainingExecutionDrafts(String executionId) async {
    if (step == _PurgeStep.drafts) _fail();
    await super.removeTrainingExecutionDrafts(executionId);
  }

  @override
  Future<void> completeTrainingExecutionPurge(String id) async {
    if (step == _PurgeStep.done) _fail();
    await super.completeTrainingExecutionPurge(id);
  }
}

/// Upload that waits for [release]; createFeedback must not happen.
class _BarrierRepository extends _Repository {
  final started = Completer<void>();
  final release = Completer<ManagedFeedbackUpload>();

  @override
  Future<ManagedFeedbackUpload> uploadMedia(File file, String contentType,
      {FeedbackUploadContext? context}) async {
    uploads.add(context?.operationId ?? file.path);
    if (!started.isCompleted) started.complete();
    return release.future;
  }
}

class _Repository extends Fake implements FeedbackRepository {
  final uploads = <String>[];
  var creates = 0;

  @override
  Future<ManagedFeedbackUpload> uploadMedia(File file, String contentType,
      {FeedbackUploadContext? context}) async {
    uploads.add(context?.operationId ?? file.path);
    throw StateError('upload must not happen');
  }

  @override
  Future<FeedbackEntity> createFeedback({
    required String mediaType,
    required String mediaUrl,
    String? uploadId,
    String? notes,
    String? exerciseId,
    String? clientUploadId,
    String? feedbackKind,
    String? trainingId,
    String? trainingExerciseId,
    String? assignmentDate,
    String? sessionId,
  }) async {
    creates++;
    throw StateError('feedback must not be created');
  }
}

class _FailingStorage extends LocalStorage {
  _FailingStorage({super.currentSession, required this.afterCommit});
  final bool afterCommit;
  @override
  Future<void> cacheData(String key, dynamic value) async {
    if (key.startsWith('training_execution_discard:')) {
      if (afterCommit) await super.cacheData(key, value);
      throw StateError('simulated interrupted write');
    }
    await super.cacheData(key, value);
  }
}

class _BarrierStorage extends LocalStorage {
  _BarrierStorage({super.currentSession});
  final started = Completer<void>();
  final release = Completer<void>();
  @override
  Future<void> cacheData(String key, dynamic value) async {
    // Only the commit write waits; the purge's later `done` write does not.
    if (key.startsWith('training_execution_discard:') && !started.isCompleted) {
      started.complete();
      await release.future;
      guardSession();
    }
    await super.cacheData(key, value);
  }
}
