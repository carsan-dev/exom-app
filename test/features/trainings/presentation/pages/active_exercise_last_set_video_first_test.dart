// «Vídeo de la última serie» recorded BEFORE the set is logged (sketch
// `docs/bocetos/ultima-serie-video`, frames A–F), on the active exercise:
//
// * A: the set before the last one keeps the band «Prepárate para grabar»
//   with the new copy.
// * B: the last set without a video: band «Graba esta serie» and the footer
//   «Grabar serie» (camera), «Subir de galería» and «Registrar sin vídeo»
//   (the 2.0.3 flow: set sheet, then the video sheet).
// * C: a video chosen and not queued yet: the card «Vídeo listo» with
//   «Repetir» and «Quitar», and «Registrar serie» as the footer.
// * D: «Registrar serie» opens the set sheet with «El vídeo se enviará al
//   guardar la serie.»; saving queues the video with the same fields as
//   before and then logs the set.
//
// Nothing reaches the upload queue before the set is saved (option A). A
// failed enqueue does not log the set, keeps the video and says so.
import 'dart:async';
import 'dart:io';

import 'package:exom_app/core/storage/local_storage.dart';
import 'package:exom_app/core/theme/exom_icons.dart';
import 'package:exom_app/core/widgets/exom_buttons.dart';
import 'package:exom_app/core/widgets/exom_flat_row.dart';
import 'package:exom_app/core/widgets/exom_text_link.dart';
import 'package:exom_app/features/feedback/services/feedback_upload_queue_service.dart';
import 'package:exom_app/features/trainings/data/models/active_workout_hive_model.dart';
import 'package:exom_app/features/trainings/domain/entities/training_entity.dart';
import 'package:exom_app/features/trainings/presentation/bloc/training_bloc.dart';
import 'package:exom_app/features/trainings/presentation/pages/active_exercise_page.dart';
import 'package:exom_app/features/trainings/presentation/widgets/active_exercise_set_chips.dart';
import 'package:exom_app/features/trainings/presentation/widgets/picked_video_cleanup.dart';
import 'package:exom_app/injection_container.dart';
import 'package:exom_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'active_exercise_redesign_test.dart'
    show
        ActiveExerciseHandle,
        activeExerciseDraftKey,
        activeExerciseTrainingId,
        pumpActiveExercise;
import 'last_set_video_test_support.dart';

const _band = Key('last-set-video-reminder');
const _bandOff = Key('last-set-video-reminder-off');
const _card = Key('last-set-ready-video');
const _retake = Key('last-set-ready-video-retake');
const _remove = Key('last-set-ready-video-remove');
const _recordSet = Key('last-set-record');
const _uploadGallery = Key('last-set-upload-gallery');
const _withoutVideo = Key('last-set-register-without-video');
const _lastSetFooter = ValueKey('footer-last-set-video');
const _footer = ValueKey('footer-executing');
const _setSave = Key('set-sheet-save');
const _setCancel = Key('set-sheet-cancel');
const _saveNote = Key('set-sheet-save-note');
const _videoSheet = Key('last-set-video-sheet');
const _countField = Key('set-sheet-count-field');
const _weightField = Key('set-sheet-weight-field');

String? _fieldText(WidgetTester tester, Key key) =>
    tester.widget<TextField>(find.byKey(key)).controller?.text;

/// Set [current] of [total] executing, the previous ones saved.
ActiveWorkoutHiveModel _seedAt(int current) =>
    ActiveWorkoutHiveModel(
      trainingId: activeExerciseTrainingId,
      exerciseId: activeExerciseDraftKey,
      currentSet: current,
      completedSets: current - 1,
      lastWeightKg: 62.5,
      completedSetData: [
        for (var set = 1; set < current; set++)
          {'set_number': set, 'reps': 8, 'weight_kg': 62.5, 'rir': 2},
      ],
    );

TrainingExerciseEntity _exercise(int sets) => TrainingExerciseEntity(
  id: 'te-1',
  order: 1,
  sets: sets,
  repsOrDuration: '8',
  measureType: ExerciseMeasureType.reps,
  targetValue: 8,
  targetRir: 2,
  restSeconds: 0,
  requestSetTracking: true,
  exercise: const ExerciseEntity(
    id: 'ex-1',
    name: 'Sentadilla búlgara',
    muscleGroups: [],
  ),
);

Future<void> _frames(WidgetTester tester, [int count = 4]) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

AppLocalizations _l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(ActiveExercisePage)));

/// An upload queue whose `enqueue` fails until [failing] is false.
class _FailingQueue extends RecordingVideoQueue {
  bool failing = true;
  int attempts = 0;

  @override
  Future<String> enqueue({
    required File file,
    String? expectedSession,
    required String contentType,
    required String mediaType,
    String? notes,
    String? exerciseId,
    String? feedbackKind,
    String? trainingId,
    String? trainingExerciseId,
    String? assignmentDate,
    String? sessionId,
    String? exerciseName,
  }) async {
    attempts++;
    if (failing) throw const FileSystemException('copy failed');
    return super.enqueue(
      file: file,
      expectedSession: expectedSession,
      contentType: contentType,
      mediaType: mediaType,
      notes: notes,
      exerciseId: exerciseId,
      feedbackKind: feedbackKind,
      trainingId: trainingId,
      trainingExerciseId: trainingExerciseId,
      assignmentDate: assignmentDate,
      sessionId: sessionId,
      exerciseName: exerciseName,
    );
  }
}

/// An upload queue that runs [hook] before recording the call: it can wait,
/// change the session or throw, as the real queue may while it copies.
class _HookQueue extends RecordingVideoQueue {
  _HookQueue(this.hook);

  final Future<void> Function() hook;
  int attempts = 0;

  @override
  Future<String> enqueue({
    required File file,
    String? expectedSession,
    required String contentType,
    required String mediaType,
    String? notes,
    String? exerciseId,
    String? feedbackKind,
    String? trainingId,
    String? trainingExerciseId,
    String? assignmentDate,
    String? sessionId,
    String? exerciseName,
  }) async {
    attempts++;
    await hook();
    return super.enqueue(
      file: file,
      expectedSession: expectedSession,
      contentType: contentType,
      mediaType: mediaType,
      notes: notes,
      exerciseId: exerciseId,
      feedbackKind: feedbackKind,
      trainingId: trainingId,
      trainingExerciseId: trainingExerciseId,
      assignmentDate: assignmentDate,
      sessionId: sessionId,
      exerciseName: exerciseName,
    );
  }
}

Future<ActiveExerciseHandle> _pump(
  WidgetTester tester, {
  int current = 3,
  int total = 3,
  bool reminder = true,
  RecordingVideoQueue? queue,
  bool seeded = true,
  TrainingExerciseEntity? exercise,
  ActiveWorkoutHiveModel? seed,
}) async {
  final h = await pumpActiveExercise(
    tester,
    initialWeightKg: 62.5,
    exercise: exercise ?? (total == 3 ? null : _exercise(total)),
    seed: seed ?? (seeded ? _seedAt(current) : null),
    requiresLastSetVideo: true,
    lastSetVideoReminder: reminder,
    registerExtra: () => sl.registerSingleton<FeedbackUploadQueueService>(
      queue ?? RecordingVideoQueue(),
    ),
  );
  await _frames(tester);
  return h;
}

File _tempVideo(String name) {
  final dir = Directory.systemTemp.createTempSync('video_first_');
  addTearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });
  return File('${dir.path}${Platform.pathSeparator}$name')
    ..writeAsBytesSync(const [0, 0, 0, 24, 102, 116, 121, 112]);
}

Finder _inBand(String text) =>
    find.descendant(of: find.byKey(_band), matching: find.text(text));

Iterable<MarkExerciseCompleted> _completions(ActiveExerciseHandle h) =>
    h.trainingEvents.whereType<MarkExerciseCompleted>();

/// «Grabar serie» with the picker answering [path].
Future<List<int>> _record(WidgetTester tester, String path) async {
  final sources = mockVideoPicker(tester, (_) async => path);
  await tester.tap(find.byKey(_recordSet));
  await _frames(tester);
  return sources;
}

void main() {
  tearDown(() => debugPickedVideoCopyRootsOverride = null);

  group('A and B: the band and the footer', () {
    testWidgets('A: the set before the last one says it will be recorded', (
      tester,
    ) async {
      await _pump(tester, current: 2);
      final l10n = _l10n(tester);
      expect(_inBand('Prepárate para grabar'), findsNothing);
      expect(_inBand('PREPÁRATE PARA GRABAR'), findsOneWidget);
      expect(
        _inBand('La siguiente es la última serie. Tendrás que grabarla.'),
        findsOneWidget,
      );
      expect(l10n.upcomingLastSetTitle, 'Prepárate para grabar');
      // Still the plain «Registrar serie» footer and the switch in the band.
      expect(find.byKey(_footer), findsOneWidget);
      expect(find.byKey(_lastSetFooter), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(_band),
          matching: find.byType(ExomSwitchRow),
        ),
        findsOneWidget,
      );
    });

    testWidgets('B: «Graba esta serie», «Grabar serie», «Subir de galería» '
        'and «Registrar sin vídeo» (48 dp), nothing opens by itself', (
      tester,
    ) async {
      final queue = RecordingVideoQueue();
      await _pump(tester, queue: queue);
      expect(_inBand('GRABA ESTA SERIE'), findsOneWidget);
      expect(
        _inBand(
          'Coloca el móvil y graba la serie completa. Después la '
          'registrarás.',
        ),
        findsOneWidget,
      );
      // Sketch frame B: no «Recordármelo» switch in this band.
      expect(
        find.descendant(
          of: find.byKey(_band),
          matching: find.byType(ExomSwitchRow),
        ),
        findsNothing,
      );
      expect(find.byKey(_footer), findsNothing);
      expect(find.byKey(_lastSetFooter), findsOneWidget);
      final record = tester.widget<ExomPrimaryButton>(find.byKey(_recordSet));
      expect(record.label, 'Grabar serie');
      final gallery = tester.widget<ExomSecondaryButton>(
        find.byKey(_uploadGallery),
      );
      expect(gallery.label, 'Subir de galería');
      expect(
        tester.widget<ExomTextLink>(find.byKey(_withoutVideo)).label,
        'Registrar sin vídeo',
      );
      final skip = tester.getSize(find.byKey(_withoutVideo));
      expect(skip.height, greaterThanOrEqualTo(48));
      expect(skip.width, greaterThanOrEqualTo(48));
      expect(find.byKey(const Key('exom-sheet-panel')), findsNothing);
      expect(queue.calls, isEmpty);
    });

    testWidgets('with «Recordármelo» off: the minimal line, the footer of B '
        'all the same (the video is still mandatory)', (tester) async {
      await _pump(tester, reminder: false);
      expect(find.byKey(_band), findsNothing);
      expect(find.byKey(_bandOff), findsOneWidget);
      expect(find.byKey(_recordSet), findsOneWidget);
      expect(find.byKey(_uploadGallery), findsOneWidget);
      expect(find.byKey(_withoutVideo), findsOneWidget);
      await _record(tester, '/tmp/serie.mp4');
      expect(find.byKey(_card), findsOneWidget);
      expect(find.byKey(_footer), findsOneWidget);
    });
  });

  group('defect 2: fewer than three sets', () {
    testWidgets('2 sets: set 1 already shows the band A; set 2 shows B', (
      tester,
    ) async {
      final h = await _pump(tester, total: 2, seeded: false);
      final l10n = _l10n(tester);
      expect(_inBand(l10n.upcomingLastSetMessage), findsOneWidget);
      expect(_inBand(l10n.currentLastSetMessage), findsNothing);
      expect(find.byKey(_footer), findsOneWidget);

      await tester.tap(find.byKey(_footer));
      await _frames(tester, 3);
      await tester.tap(find.byKey(_setSave));
      await _frames(tester, 6);
      expect(h.draft!.completedSets, 1);
      expect(h.draft!.currentSet, 2);
      expect(_inBand(l10n.currentLastSetMessage), findsOneWidget);
      expect(_inBand(l10n.currentLastSetTitle.toUpperCase()), findsOneWidget);
      expect(find.byKey(_recordSet), findsOneWidget);
    });

    testWidgets('1 set: opens directly in B', (tester) async {
      await _pump(tester, total: 1, seeded: false);
      final l10n = _l10n(tester);
      expect(_inBand(l10n.currentLastSetMessage), findsOneWidget);
      expect(_inBand(l10n.upcomingLastSetMessage), findsNothing);
      expect(find.byKey(_recordSet), findsOneWidget);
      expect(find.byKey(_withoutVideo), findsOneWidget);
    });
  });

  group('C and D: video first, then the set', () {
    testWidgets('«Grabar serie» opens the camera; the card replaces the band '
        'and nothing is queued nor logged', (tester) async {
      final queue = RecordingVideoQueue();
      final h = await _pump(tester, queue: queue);
      final sources = await _record(tester, '/tmp/serie.mp4');
      expect(sources, [0]);
      expect(find.byKey(_band), findsNothing);
      expect(find.byKey(_card), findsOneWidget);
      expect(
        find.descendant(of: find.byKey(_card), matching: find.text('Vídeo listo')),
        findsOneWidget,
      );
      expect(tester.widget<ExomTextLink>(find.byKey(_retake)).label, 'Repetir');
      expect(tester.widget<ExomTextLink>(find.byKey(_remove)).label, 'Quitar');
      expect(find.byKey(_lastSetFooter), findsNothing);
      expect(
        tester.widget<ExomPrimaryButton>(
          find.descendant(
            of: find.byKey(_footer),
            matching: find.byType(ExomPrimaryButton),
          ),
        ).label,
        'Registrar serie',
      );
      expect(queue.calls, isEmpty);
      expect(h.draft!.completedSets, 2);
      expect(h.draft!.lastSetFeedbackClientUploadId, isNull);
      expect(_completions(h), isEmpty);
    });

    testWidgets('«Subir de galería» opens the gallery', (tester) async {
      final sources = mockVideoPicker(tester, (_) async => '/tmp/serie.mov');
      await _pump(tester);
      await tester.tap(find.byKey(_uploadGallery));
      await _frames(tester);
      expect(sources, [1]);
      expect(find.byKey(_card), findsOneWidget);
    });

    testWidgets('a cancelled camera stays in B with nothing kept', (
      tester,
    ) async {
      final queue = RecordingVideoQueue();
      mockVideoPicker(tester, (_) async => null);
      await _pump(tester, queue: queue);
      await tester.tap(find.byKey(_recordSet));
      await _frames(tester);
      expect(find.byKey(_card), findsNothing);
      expect(find.byKey(_recordSet), findsOneWidget);
      expect(queue.calls, isEmpty);
    });

    testWidgets('«Registrar serie» → the set sheet says the video goes with '
        'it → «Guardar serie» queues it with the same fields, then logs the '
        'set with it', (tester) async {
      final queue = RecordingVideoQueue();
      final h = await _pump(tester, queue: queue);
      await _record(tester, '/tmp/serie.mov');
      await tester.tap(find.byKey(_footer));
      await _frames(tester, 3);
      expect(find.byKey(_setSave), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(_saveNote),
          matching: find.text('El vídeo se enviará al guardar la serie.'),
        ),
        findsOneWidget,
      );
      // Saving the sheet is the first moment anything is queued.
      expect(queue.calls, isEmpty);
      await tester.tap(find.byKey(_setSave));
      await _frames(tester, 6);

      expect(queue.calls, hasLength(1));
      final call = queue.calls.single;
      expect(call.path, '/tmp/serie.mov');
      expect(call.expectedSession, 'owner:1:test');
      expect(call.contentType, 'video/quicktime');
      expect(call.mediaType, 'VIDEO');
      expect(call.notes, isNull);
      expect(call.exerciseId, 'ex-1');
      expect(call.feedbackKind, 'LAST_SET');
      expect(call.trainingId, activeExerciseTrainingId);
      expect(call.trainingExerciseId, 'te-1');
      expect(call.assignmentDate, '2026-11-18');
      expect(call.sessionId, isNull);
      expect(call.exerciseName, 'Sentadilla búlgara');
      // No second sheet: the video was already there.
      expect(find.byKey(_videoSheet), findsNothing);
      expect(h.draft!.completedSets, 3);
      expect(h.draft!.lastSetFeedbackClientUploadId, 'fb-1');
      expect(find.byKey(_card), findsNothing);
    });

    testWidgets('an execution inside a session queues the video with its '
        'session id', (tester) async {
      final queue = RecordingVideoQueue();
      await pumpActiveExercise(
        tester,
        initialWeightKg: 62.5,
        sessionId: 's1',
        seed: ActiveWorkoutHiveModel(
          trainingId: activeExerciseTrainingId,
          exerciseId: '$activeExerciseDraftKey:s1',
          sessionId: 's1',
          currentSet: 3,
          completedSets: 2,
          lastWeightKg: 62.5,
          completedSetData: const [
            {'set_number': 1, 'reps': 8, 'weight_kg': 62.5, 'rir': 2},
            {'set_number': 2, 'reps': 8, 'weight_kg': 62.5, 'rir': 2},
          ],
        ),
        requiresLastSetVideo: true,
        lastSetVideoReminder: true,
        registerExtra: () =>
            sl.registerSingleton<FeedbackUploadQueueService>(queue),
      );
      await _frames(tester);
      await _record(tester, '/tmp/serie.mp4');
      await tester.tap(find.byKey(_footer));
      await _frames(tester, 3);
      await tester.tap(find.byKey(_setSave));
      await _frames(tester, 6);
      final call = queue.calls.single;
      expect(call.sessionId, 's1');
      expect(call.exerciseName, 'Sentadilla búlgara');
      expect(call.feedbackKind, 'LAST_SET');
      // The set is logged with it (the draft of a session has its own key).
      expect(find.byKey(_card), findsNothing);
      expect(find.byKey(_lastSetFooter), findsNothing);
    });

    testWidgets('cancelling the set sheet queues nothing and keeps the video', (
      tester,
    ) async {
      final queue = RecordingVideoQueue();
      final video = _tempVideo('VID_C1.mp4');
      final h = await _pump(tester, queue: queue);
      await _record(tester, video.path);
      await tester.tap(find.byKey(_footer));
      await _frames(tester, 3);
      await tester.tap(find.byKey(_setCancel));
      await _frames(tester, 6);
      expect(queue.calls, isEmpty);
      expect(h.draft!.completedSets, 2);
      expect(find.byKey(_card), findsOneWidget);
      expect(video.existsSync(), isTrue);
      // The scrim is the same.
      await tester.tap(find.byKey(_footer));
      await _frames(tester, 3);
      await tester.tapAt(const Offset(10, 10));
      await _frames(tester, 6);
      expect(queue.calls, isEmpty);
      expect(find.byKey(_card), findsOneWidget);
    });

    testWidgets('a double tap on «Guardar serie» queues once', (tester) async {
      final queue = RecordingVideoQueue();
      final h = await _pump(tester, queue: queue);
      await _record(tester, '/tmp/serie.mp4');
      await tester.tap(find.byKey(_footer));
      await _frames(tester, 3);
      await tester.tap(find.byKey(_setSave));
      await tester.tap(find.byKey(_setSave), warnIfMissed: false);
      await _frames(tester, 6);
      expect(queue.calls, hasLength(1));
      expect(h.draft!.completedSets, 3);
    });

    testWidgets('«Quitar» goes back to B, queues nothing and deletes only the '
        "picker's own copy", (tester) async {
      final queue = RecordingVideoQueue();
      final copy = _tempVideo('VID_Q1.mp4');
      final h = await _pump(tester, queue: queue);
      await _record(tester, copy.path);
      await tester.tap(find.byKey(_remove));
      await _frames(tester);
      expect(find.byKey(_card), findsNothing);
      expect(find.byKey(_recordSet), findsOneWidget);
      expect(queue.calls, isEmpty);
      expect(h.draft!.completedSets, 2);
      expect(copy.existsSync(), isFalse);
    });

    testWidgets('«Quitar» never deletes a file outside the temporary '
        'directories (a gallery original)', (tester) async {
      final pickerCache = Directory.systemTemp.createTempSync('cache_');
      addTearDown(() => pickerCache.deleteSync(recursive: true));
      debugPickedVideoCopyRootsOverride = () async => [pickerCache];
      final original = _tempVideo('VID_GALLERY.mp4');
      await _pump(tester);
      await _record(tester, original.path);
      await tester.tap(find.byKey(_remove));
      await _frames(tester);
      expect(find.byKey(_card), findsNothing);
      expect(original.existsSync(), isTrue);
    });

    testWidgets('«Repetir» opens the same source again and replaces the '
        'video (the old copy is deleted); a cancelled retake keeps it', (
      tester,
    ) async {
      final queue = RecordingVideoQueue();
      final first = _tempVideo('VID_R1.mp4');
      final second = _tempVideo('VID_R2.mp4');
      final answers = <String?>[first.path, null, second.path];
      final sources = mockVideoPicker(
        tester,
        (_) async => answers.removeAt(0),
      );
      await _pump(tester, queue: queue);
      await tester.tap(find.byKey(_uploadGallery));
      await _frames(tester);
      expect(find.byKey(_card), findsOneWidget);

      // Cancelled retake: the first video stays.
      await tester.tap(find.byKey(_retake));
      await _frames(tester);
      expect(find.byKey(_card), findsOneWidget);
      expect(first.existsSync(), isTrue);

      await tester.tap(find.byKey(_retake));
      await _frames(tester);
      expect(sources, [1, 1, 1]);
      expect(find.byKey(_card), findsOneWidget);
      expect(first.existsSync(), isFalse);
      expect(second.existsSync(), isTrue);
      expect(queue.calls, isEmpty);

      await tester.tap(find.byKey(_footer));
      await _frames(tester, 3);
      await tester.tap(find.byKey(_setSave));
      await _frames(tester, 6);
      expect(queue.calls.single.path, second.path);
    });

    testWidgets('leaving the exercise without logging the set deletes the '
        "picker's copy and queues nothing", (tester) async {
      final queue = RecordingVideoQueue();
      final copy = _tempVideo('VID_L1.mp4');
      final h = await _pump(tester, queue: queue);
      await _record(tester, copy.path);
      await tester.tap(find.byKey(const Key('active-exercise-close')));
      await _frames(tester, 6);
      // Two sets done: the exit is confirmed.
      await tester.tap(find.text(_l10n(tester).continueButton));
      await _frames(tester, 6);
      expect(find.byType(ActiveExercisePage), findsNothing);
      await tester.pump(const Duration(milliseconds: 50));
      expect(copy.existsSync(), isFalse);
      expect(queue.calls, isEmpty);
      expect(_completions(h), isEmpty);
    });
  });

  testWidgets('leaving while the app is not in the foreground keeps the clip '
      '(the camera or the gallery may be in front)', (tester) async {
    final copy = _tempVideo('VID_L2.mp4');
    await _pump(tester);
    await _record(tester, copy.path);
    // Inactive: a system picker over the app (frames still run here).
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );
    GoRouter.of(tester.element(find.byType(ActiveExercisePage))).go('/');
    await _frames(tester, 6);
    expect(find.byType(ActiveExercisePage), findsNothing);
    expect(copy.existsSync(), isTrue);
  });

  group('enqueue failure (D)', () {
    testWidgets('the set is not logged, the video is kept and the page says '
        'so; the next try sends it', (tester) async {
      final queue = _FailingQueue();
      final video = _tempVideo('VID_F1.mp4');
      final h = await _pump(tester, queue: queue);
      await _record(tester, video.path);
      await tester.tap(find.byKey(_footer));
      await _frames(tester, 3);
      await tester.tap(find.byKey(_setSave));
      await _frames(tester, 6);

      expect(queue.attempts, 1);
      expect(queue.calls, isEmpty);
      expect(h.draft!.completedSets, 2);
      expect(h.draft!.lastSetFeedbackClientUploadId, isNull);
      expect(_completions(h), isEmpty);
      expect(find.text(_l10n(tester).lastSetVideoSaveError), findsOneWidget);
      expect(find.byKey(_card), findsOneWidget);
      expect(video.existsSync(), isTrue);
      expect(tester.takeException(), isNull);

      queue.failing = false;
      await tester.tap(find.byKey(_footer));
      await _frames(tester, 3);
      await tester.tap(find.byKey(_setSave));
      await _frames(tester, 6);
      expect(queue.calls.single.path, video.path);
      expect(h.draft!.completedSets, 3);
      expect(h.draft!.lastSetFeedbackClientUploadId, 'fb-1');
    });

    testWidgets('the retry reopens the set sheet with what was typed; the '
        'video is still ready and nothing was queued', (tester) async {
      final queue = _FailingQueue();
      final video = _tempVideo('VID_F2.mp4');
      final h = await _pump(tester, queue: queue);
      await _record(tester, video.path);
      await tester.tap(find.byKey(_footer));
      await _frames(tester, 3);
      await tester.enterText(find.byKey(_countField), '11');
      await tester.enterText(find.byKey(_weightField), '70');
      await _frames(tester, 2);
      await tester.tap(find.byKey(_setSave));
      await _frames(tester, 6);
      expect(queue.attempts, 1);
      expect(queue.calls, isEmpty);
      expect(h.draft!.completedSets, 2);
      expect(_completions(h), isEmpty);
      expect(find.byKey(_card), findsOneWidget);
      expect(video.existsSync(), isTrue);

      queue.failing = false;
      await tester.tap(find.byKey(_footer));
      await _frames(tester, 3);
      expect(_fieldText(tester, _countField), '11');
      expect(_fieldText(tester, _weightField), '70');
      // Still frame D: the video goes with the set.
      expect(find.byKey(_saveNote), findsOneWidget);
      await tester.tap(find.byKey(_setSave));
      await _frames(tester, 6);
      expect(queue.calls.single.path, video.path);
      expect(h.draft!.completedSets, 3);
      final last = h.draft!.completedSetData.last;
      expect(last['reps'], 11);
      expect(last['weight_kg'], 70);
    });

    testWidgets('another account signed in before saving: nothing is queued, '
        'the set is not logged and nothing is said', (tester) async {
      final queue = RecordingVideoQueue();
      final video = _tempVideo('VID_S1.mp4');
      final h = await _pump(tester, queue: queue);
      await _record(tester, video.path);
      h.sessionStamp = 'other:1:test';
      await tester.tap(find.byKey(_footer));
      await _frames(tester, 3);
      await tester.tap(find.byKey(_setSave));
      await _frames(tester, 6);
      expect(queue.calls, isEmpty);
      expect(h.draft!.completedSets, 2);
      expect(_completions(h), isEmpty);
      expect(find.text(_l10n(tester).lastSetVideoSaveError), findsNothing);
      expect(find.byKey(_card), findsOneWidget);
      expect(video.existsSync(), isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the session changes while the video is being queued '
        '(LocalSessionChanged): silent too, the set is not logged', (
      tester,
    ) async {
      late final ActiveExerciseHandle h;
      final queue = _HookQueue(() async {
        h.sessionStamp = 'other:1:test';
        throw const LocalSessionChanged();
      });
      final video = _tempVideo('VID_S2.mp4');
      h = await _pump(tester, queue: queue);
      await _record(tester, video.path);
      await tester.tap(find.byKey(_footer));
      await _frames(tester, 3);
      await tester.tap(find.byKey(_setSave));
      await _frames(tester, 6);
      expect(queue.attempts, 1);
      expect(queue.calls, isEmpty);
      expect(h.draft!.completedSets, 2);
      expect(_completions(h), isEmpty);
      expect(find.text(_l10n(tester).lastSetVideoSaveError), findsNothing);
      expect(find.byKey(_card), findsOneWidget);
      expect(video.existsSync(), isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('leaving the page while the video is being queued never '
        'deletes the file the queue is copying', (tester) async {
      final gate = Completer<void>();
      final queue = _HookQueue(() => gate.future);
      final video = _tempVideo('VID_D1.mp4');
      final h = await _pump(tester, queue: queue);
      await _record(tester, video.path);
      await tester.tap(find.byKey(_footer));
      await _frames(tester, 3);
      await tester.tap(find.byKey(_setSave));
      await _frames(tester, 3);
      expect(queue.attempts, 1);

      GoRouter.of(tester.element(find.byType(ActiveExercisePage))).go('/');
      await _frames(tester, 6);
      expect(find.byType(ActiveExercisePage), findsNothing);
      await tester.pump(const Duration(milliseconds: 50));
      expect(video.existsSync(), isTrue);

      // The copy fails after the page is gone: the clip stays where it was.
      gate.completeError(const FileSystemException('copy failed'));
      await _frames(tester, 6);
      expect(queue.calls, isEmpty);
      expect(video.existsSync(), isTrue);
      expect(_completions(h), isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('«Registrar sin vídeo» (2.0.3 flow): a failed enqueue from the '
        'video sheet keeps the set pending and says so', (tester) async {
      final queue = _FailingQueue();
      mockVideoPicker(tester, (_) async => '/tmp/serie.mp4');
      final h = await _pump(tester, queue: queue);
      await tester.tap(find.byKey(_withoutVideo));
      await _frames(tester, 3);
      await tester.tap(find.byKey(_setSave));
      await _frames(tester, 6);
      await tester.tap(find.byKey(const Key('last-set-video-gallery')));
      await _frames(tester);
      await tester.tap(find.byKey(const Key('last-set-video-use')));
      await _frames(tester, 6);
      expect(queue.attempts, 1);
      expect(h.draft!.completedSets, 2);
      expect(find.text(_l10n(tester).lastSetVideoSaveError), findsOneWidget);
      expect(tester.takeException(), isNull);
      // The typed set is kept: the next tap goes straight to the video sheet.
      await tester.tap(find.byKey(_footer));
      await _frames(tester, 6);
      expect(find.byKey(_setSave), findsNothing);
      expect(find.byKey(_videoSheet), findsOneWidget);
    });
  });

  group('«Registrar sin vídeo» keeps the 2.0.3 flow', () {
    testWidgets('set sheet without the note, then the video sheet; the set '
        'is logged only after «Usar vídeo»', (tester) async {
      final queue = RecordingVideoQueue();
      mockVideoPicker(tester, (_) async => '/tmp/serie.mp4');
      final h = await _pump(tester, queue: queue);
      await tester.tap(find.byKey(_withoutVideo));
      await _frames(tester, 3);
      expect(find.byKey(_setSave), findsOneWidget);
      expect(find.byKey(_saveNote), findsNothing);
      await tester.tap(find.byKey(_setSave));
      await _frames(tester, 6);
      expect(find.byKey(_videoSheet), findsOneWidget);
      expect(h.draft!.completedSets, 2);
      await tester.tap(find.byKey(const Key('last-set-video-gallery')));
      await _frames(tester);
      await tester.tap(find.byKey(const Key('last-set-video-use')));
      await _frames(tester, 6);
      expect(queue.calls.single.path, '/tmp/serie.mp4');
      expect(h.draft!.completedSets, 3);
      expect(h.draft!.lastSetFeedbackClientUploadId, 'fb-1');
    });

    testWidgets('a cancelled video sheet leaves the typed set pending: the '
        'footer goes back to «Registrar serie» (straight to the video sheet)',
        (tester) async {
      final queue = RecordingVideoQueue();
      await _pump(tester, queue: queue);
      await tester.tap(find.byKey(_withoutVideo));
      await _frames(tester, 3);
      await tester.tap(find.byKey(_setSave));
      await _frames(tester, 6);
      await tester.tap(find.byKey(const Key('last-set-video-cancel')));
      await _frames(tester, 6);
      expect(find.byKey(_lastSetFooter), findsNothing);
      // The set is typed: the band no longer says weight and reps come later.
      expect(_inBand('FALTA EL VÍDEO'), findsOneWidget);
      expect(
        _inBand(
          'Serie anotada. Adjunta su vídeo para guardarla y completar el '
          'ejercicio.',
        ),
        findsOneWidget,
      );
      // The chip of the typed set shows its values with the pending mark,
      // not «Ahora» and not the check of a done set.
      final chip = find.byKey(const ValueKey('set-chip-3'));
      expect(
        find.descendant(of: chip, matching: find.text('Ahora')),
        findsNothing,
      );
      expect(
        find.descendant(
          of: chip,
          matching: find.byKey(ActiveExerciseSetChips.pendingVideoIconKey),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: chip, matching: find.byIcon(ExomIcons.check)),
        findsNothing,
      );
      expect(find.byKey(ActiveExerciseSetChips.doneRuleKey), findsNWidgets(2));
      expect(_inBand(_l10n(tester).currentLastSetMessage), findsNothing);
      expect(_inBand('GRABA ESTA SERIE'), findsNothing);
      await tester.tap(find.byKey(_footer));
      await _frames(tester, 6);
      expect(find.byKey(_setSave), findsNothing);
      expect(find.byKey(_videoSheet), findsOneWidget);
      expect(queue.calls, isEmpty);
    });
  });

  group('chip of the typed last set waiting for its video', () {
    testWidgets('shows the typed values with the clock and no check, and '
        'goes back to a done chip once the video is used', (tester) async {
      final queue = RecordingVideoQueue();
      mockVideoPicker(tester, (_) async => '/tmp/serie.mp4');
      final h = await _pump(tester, queue: queue);
      final chip = find.byKey(const ValueKey('set-chip-3'));
      final check = find.descendant(
        of: chip,
        matching: find.byIcon(ExomIcons.check),
      );
      final clock = find.descendant(
        of: chip,
        matching: find.byKey(ActiveExerciseSetChips.pendingVideoIconKey),
      );
      expect(find.descendant(of: chip, matching: find.text('Ahora')), findsOne);
      expect(clock, findsNothing);

      await tester.tap(find.byKey(_withoutVideo));
      await _frames(tester, 3);
      await tester.tap(find.byKey(_setSave));
      await _frames(tester, 6);
      await tester.tap(find.byKey(const Key('last-set-video-cancel')));
      await _frames(tester, 6);
      expect(h.draft!.completedSets, 2);
      expect(clock, findsOneWidget);
      expect(check, findsNothing);
      expect(find.descendant(of: chip, matching: find.text('Ahora')), findsNothing);
      expect(find.descendant(of: chip, matching: find.text('Hecha')), findsNothing);

      await tester.tap(find.byKey(_footer));
      await _frames(tester, 6);
      await tester.tap(find.byKey(const Key('last-set-video-gallery')));
      await _frames(tester);
      await tester.tap(find.byKey(const Key('last-set-video-use')));
      await _frames(tester, 6);
      expect(h.draft!.completedSets, 3);
      expect(clock, findsNothing);
      expect(check, findsOneWidget);
    });
  });

  group('timed sets: the camera does not touch the execution timer', () {
    testWidgets('a running timer keeps its start and elapsed time; the set '
        'is not completed by itself', (tester) async {
      final started = DateTime.now().subtract(const Duration(seconds: 5));
      final h = await _pump(
        tester,
        exercise: const TrainingExerciseEntity(
          id: 'te-1',
          order: 1,
          sets: 1,
          repsOrDuration: '45s',
          measureType: ExerciseMeasureType.seconds,
          targetValue: 45,
          restSeconds: 0,
          requestSetTracking: true,
          exercise: ExerciseEntity(
            id: 'ex-1',
            name: 'Plancha',
            muscleGroups: [],
          ),
        ),
        seed: ActiveWorkoutHiveModel(
          trainingId: activeExerciseTrainingId,
          exerciseId: activeExerciseDraftKey,
          currentSet: 1,
          completedSets: 0,
          completedSetData: const [],
          timedElapsedMs: 2000,
          timedStartedAt: started,
        ),
      );
      final before = h.draft!;
      expect(before.timedStartedAt, started);
      await _record(tester, '/tmp/plancha.mp4');
      final after = h.draft!;
      expect(find.byKey(_card), findsOneWidget);
      expect(after.timedStartedAt, started);
      expect(after.timedElapsedMs, 2000);
      expect(after.completedSets, 0);
      expect(after.currentSet, 1);
    });
  });
}
