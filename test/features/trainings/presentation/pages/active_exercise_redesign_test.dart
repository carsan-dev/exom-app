// Active exercise redesign (L3 unit 3): the page flow on top of the unchanged
// persistence (Hive draft on every transition), the sheet contract, the rest
// timer truth (persisted restEndsAt) with «+30 s» (D7), units (D5), prefill
// (D4), restore of drafts written by the pre-L3 app, exit confirmation and the
// mandatory last-set video at the same point of the flow.
import 'dart:convert';

import 'package:exom_app/core/preferences/app_preferences.dart';
import 'package:exom_app/core/preferences/app_preferences_cubit.dart';
import 'package:exom_app/core/services/execution_timer_coordinator.dart';
import 'package:exom_app/core/services/rest_timer_coordinator.dart';
import 'package:exom_app/core/storage/local_storage.dart';
import 'package:exom_app/core/widgets/exom_two_line_headline.dart';
import 'package:exom_app/features/auth/presentation/validated_session_gate.dart';
import 'package:exom_app/features/trainings/data/models/active_workout_hive_model.dart';
import 'package:exom_app/features/trainings/domain/entities/training_entity.dart';
import 'package:exom_app/features/trainings/presentation/bloc/active_exercise_bloc.dart';
import 'package:exom_app/features/trainings/presentation/bloc/training_bloc.dart';
import 'package:exom_app/features/trainings/presentation/pages/active_exercise_page.dart';
import 'package:exom_app/features/trainings/presentation/widgets/execution_timer.dart';
import 'package:exom_app/features/trainings/presentation/widgets/set_performance_sheet.dart';
import 'package:exom_app/injection_container.dart';
import 'package:exom_app/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/exom_component_harness.dart';
import '../../../../golden/redesign_scenes.dart' show loadRedesignFonts;

const _trainingId = 'training-1';
const _date = '2026-11-18';
const _draftKey = 'te-1:$_date';

class _Store implements ActiveWorkoutLocalStore {
  final Map<String, ActiveWorkoutHiveModel> data = {};
  final writes = <ActiveWorkoutHiveModel>[];

  @override
  ActiveWorkoutHiveModel? getActiveWorkout(String exerciseId) =>
      data[exerciseId];

  @override
  Future<void> saveActiveWorkout(ActiveWorkoutHiveModel workout) async {
    data[workout.exerciseId] = workout;
    writes.add(workout);
  }

  @override
  Future<void> removeActiveWorkout(String exerciseId) async {
    data.remove(exerciseId);
  }
}

class _Storage extends LocalStorage {
  _Storage(this.store, {this.unitSystem = UnitSystem.metric});
  final _Store store;
  final UnitSystem unitSystem;
  final settings = <String, Object?>{'last_set_video_reminder_enabled': false};
  bool failSettingSaves = false;
  String? stamp = 'owner:1:test';

  /// Active exercises saved by another training (L5-D64).
  List<ActiveWorkoutHiveModel> foreign = [];
  int foreignClears = 0;

  @override
  String? get sessionStamp => stamp;
  // The account of [stamp] (`uid:generation:env`), as the real store derives
  // both from the same Firebase session.
  @override
  String? get ownerId => stamp?.split(':').first;
  @override
  List<ActiveWorkoutHiveModel> getForeignActiveWorkouts(String trainingId) => [
    ...foreign.where((entry) => entry.trainingId != trainingId),
  ];
  @override
  Future<void> clearForeignActiveWorkouts(String trainingId) async {
    foreignClears++;
    foreign = [...foreign.where((entry) => entry.trainingId == trainingId)];
  }
  @override
  ActiveWorkoutLocalStore bindActiveWorkoutStore() => store;
  @override
  List<ActiveWorkoutHiveModel> getActiveWorkouts() =>
      store.data.values.toList();
  @override
  Future<void> removeActiveWorkout(String exerciseId) =>
      store.removeActiveWorkout(exerciseId);
  @override
  T? getSetting<T>(String key, {T? defaultValue}) {
    final value = settings[key];
    return value is T ? value : defaultValue;
  }

  @override
  Future<void> saveSetting(String key, dynamic value) async {
    if (failSettingSaves) throw StateError('disk full');
    settings[key] = value;
  }
  @override
  bool getRestTimerSoundEnabled() => false;
  @override
  ThemeMode getThemeModePreference() => ThemeMode.dark;
  @override
  Locale? getLocalePreference() => const Locale('es');
  @override
  UnitSystem getUnitSystemPreference() => unitSystem;
}

class _Native implements RestTimerCoordinator {
  @override
  RestTimerSession? activeSession;
  final starts = <RestTimerSession>[];
  int cancels = 0;
  int finishes = 0;

  @override
  Future<void> start(RestTimerSession session) async {
    activeSession = session;
    starts.add(session);
  }

  @override
  Future<void> finish() async {
    activeSession = null;
    finishes++;
  }

  @override
  Future<void> cancel() async {
    activeSession = null;
    cancels++;
  }
}

class _TrainingBloc extends Fake implements TrainingBloc {
  _TrainingBloc({
    this.completedExerciseIds = const {},
    this.sessionProgress = const {},
    this.exercises = const [_squat, _bulgarian],
    this.completionDelay,
  });

  final events = <TrainingEvent>[];

  /// When set, the API answers (201) this long after the dispatch, as on a
  /// device; otherwise the completion resolves synchronously.
  final Duration? completionDelay;
  final Set<String> completedExerciseIds;
  final Map<String, TrainingDayProgress> sessionProgress;
  final List<TrainingExerciseEntity> exercises;

  @override
  TrainingState get state => TrainingDetailLoaded(
    TrainingEntity(
      id: _trainingId,
      name: 'Pierna fuerza',
      types: const ['FUERZA'],
      level: 'INTERMEDIATE',
      tags: const [],
      exercises: exercises,
    ),
    completedExerciseIds: completedExerciseIds,
    sessionProgress: sessionProgress,
    selectedDate: _date,
  );

  @override
  Stream<TrainingState> get stream => const Stream<TrainingState>.empty();

  @override
  void add(TrainingEvent event) {
    events.add(event);
    if (event is! MarkExerciseCompleted) return;
    final delay = completionDelay;
    if (delay == null) {
      event.completion?.complete();
    } else {
      Future<void>.delayed(delay, () => event.completion?.complete());
    }
  }
}

const _squat = TrainingExerciseEntity(
  id: 'te-0',
  order: 0,
  sets: 3,
  repsOrDuration: '5',
  restSeconds: 120,
  exercise: ExerciseEntity(id: 'ex-0', name: 'Sentadilla', muscleGroups: []),
);

const _bulgarian = TrainingExerciseEntity(
  id: 'te-1',
  order: 1,
  sets: 3,
  repsOrDuration: '8',
  measureType: ExerciseMeasureType.reps,
  targetValue: 8,
  targetRir: 2,
  restSeconds: 90,
  requestSetTracking: true,
  exercise: ExerciseEntity(
    id: 'ex-1',
    name: 'Sentadilla búlgara',
    muscleGroups: [],
    techniqueText: 'Pie trasero apoyado en el banco.',
  ),
);

class _Harness {
  _Harness(this.store, this.native, this.trainingBloc, [this.storage]);
  final _Store store;
  final _Native native;
  final _TrainingBloc trainingBloc;
  final _Storage? storage;

  ActiveWorkoutHiveModel? get draft => store.data[_draftKey];
}

Future<_Harness> _pumpPage(
  WidgetTester tester, {
  TrainingExerciseEntity exercise = _bulgarian,
  double? initialWeightKg,
  List<SetPerformance>? previous,
  List<SetPerformance>? current,
  bool requiresLastSetVideo = false,
  ActiveWorkoutHiveModel? seed,
  UnitSystem unitSystem = UnitSystem.metric,
  double width = 390,
  double height = 844,
  double textScale = 1.0,
  TextScaler? textScaler,
  Locale locale = const Locale('es'),
  Brightness brightness = Brightness.dark,
  Set<String> completedExerciseIds = const {},
  Map<String, TrainingDayProgress> sessionProgress = const {},
  String? sessionId,
  List<TrainingExerciseEntity>? trainingExercises,
  ValueListenable<ThemeMode>? themeMode,
  bool? lastSetVideoReminder,
  void Function()? registerExtra,
  Widget Function(Widget app)? wrapApp,
  List<ActiveWorkoutHiveModel> foreign = const [],
  Duration? completionDelay,
}) async {
  await sl.reset();
  final store = _Store();
  if (seed != null) store.data[seed.exerciseId] = seed;
  final storage = _Storage(store, unitSystem: unitSystem)
    ..foreign = [...foreign];
  if (lastSetVideoReminder != null) {
    storage.settings['last_set_video_reminder_enabled'] = lastSetVideoReminder;
  }
  final native = _Native();
  final trainingBloc = _TrainingBloc(
    completedExerciseIds: completedExerciseIds,
    sessionProgress: sessionProgress,
    exercises: trainingExercises ?? const [_squat, _bulgarian],
    completionDelay: completionDelay,
  );
  sl.registerSingleton<LocalStorage>(storage);
  sl.registerSingleton<RestTimerCoordinator>(native);
  sl.registerSingleton<ExecutionTimerCoordinator>(ExecutionTimerCoordinator());
  sl.registerSingleton<ValidatedSessionGate>(ValidatedSessionGate(() => null));
  registerExtra?.call();
  addTearDown(sl.reset);
  final preferences = AppPreferencesCubit(storage);
  addTearDown(preferences.close);

  final router = GoRouter(
    initialLocation: '/ex',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('home')),
        routes: [
          GoRoute(
            path: 'ex',
            builder: (_, _) => ActiveExercisePage(
              trainingId: _trainingId,
              exerciseId: exercise.id,
              args: ActiveExercisePageArgs(
                trainingBloc: trainingBloc,
                trainingExercise: exercise,
                sessionId: sessionId,
                trainingName: 'Pierna fuerza',
                trainingTypes: const ['FUERZA'],
                accentColorHex: null,
                trainingLevel: 'INTERMEDIATE',
                initialWeightKg: initialWeightKg,
                previousPerformances: previous,
                currentPerformances: current,
                requiresLastSetVideo: requiresLastSetVideo,
                assignmentDate: _date,
              ),
            ),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  await loadRedesignFonts();
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  // With [themeMode] the app follows it between both themes (L5-E3b, E4-O4).
  final fixedMode = ValueNotifier(ThemeMode.light);
  addTearDown(fixedMode.dispose);
  final Widget app = BlocProvider<AppPreferencesCubit>.value(
    value: preferences,
    child: ValueListenableBuilder<ThemeMode>(
      valueListenable: themeMode ?? fixedMode,
      builder: (context, mode, _) => MaterialApp.router(
        theme: themeMode == null ? themeFor(brightness) : themeFor(Brightness.light),
        darkTheme: themeMode == null ? null : themeFor(Brightness.dark),
        themeMode: themeMode == null ? ThemeMode.system : mode,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: textScaler ?? TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpWidget(wrapApp == null ? app : wrapApp(app));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 400));
  return _Harness(store, native, trainingBloc, storage);
}

/// What the L5-E3b tests read back from [pumpActiveExercise]: the stored
/// settings, the draft and the events sent to the training bloc.
class ActiveExerciseHandle {
  ActiveExerciseHandle._(this._harness);
  final _Harness _harness;

  Map<String, Object?> get settings => _harness.storage!.settings;
  set failSettingSaves(bool value) =>
      _harness.storage!.failSettingSaves = value;

  /// Simulates a user switch: the session stamp the page compares against.
  set sessionStamp(String? value) => _harness.storage!.stamp = value;
  ActiveWorkoutHiveModel? get draft => _harness.draft;

  /// Overwrites the stored draft (what Hive would hold after a crash).
  set draft(ActiveWorkoutHiveModel? value) {
    if (value == null) {
      _harness.store.data.remove(_draftKey);
    } else {
      _harness.store.data[_draftKey] = value;
    }
  }

  List<TrainingEvent> get trainingEvents => _harness.trainingBloc.events;
}

/// Public entry for the L5-E3a tests (structure, colour, overflow): the same
/// page and fakes as [_pumpPage] with the Bulgarian split squat of this file.
Future<ActiveExerciseHandle> pumpActiveExercise(
  WidgetTester tester, {
  double? initialWeightKg,
  List<SetPerformance>? previous,
  ActiveWorkoutHiveModel? seed,
  double width = 390,
  double height = 844,
  TextScaler? textScaler,
  Locale locale = const Locale('es'),
  Brightness brightness = Brightness.dark,
  TrainingExerciseEntity? exercise,
  Set<String> completedExerciseIds = const {},
  Map<String, TrainingDayProgress> sessionProgress = const {},
  String? sessionId,
  List<TrainingExerciseEntity>? trainingExercises,
  bool requiresLastSetVideo = false,
  ValueListenable<ThemeMode>? themeMode,
  bool? lastSetVideoReminder,
  void Function()? registerExtra,
  Widget Function(Widget app)? wrapApp,
}) async {
  final harness = await _pumpPage(
    tester,
    wrapApp: wrapApp,
    requiresLastSetVideo: requiresLastSetVideo,
    themeMode: themeMode,
    lastSetVideoReminder: lastSetVideoReminder,
    registerExtra: registerExtra,
    exercise: exercise ?? _bulgarian,
    completedExerciseIds: completedExerciseIds,
    sessionProgress: sessionProgress,
    sessionId: sessionId,
    trainingExercises: trainingExercises,
    initialWeightKg: initialWeightKg,
    previous: previous,
    seed: seed,
    width: width,
    height: height,
    textScaler: textScaler,
    locale: locale,
    brightness: brightness,
  );
  return ActiveExerciseHandle._(harness);
}

/// Draft key of the exercise pumped by [pumpActiveExercise].
const activeExerciseDraftKey = _draftKey;

/// Training id of the exercise pumped by [pumpActiveExercise].
const activeExerciseTrainingId = _trainingId;

// L5-E3a: the set headline is two lines («SERIE 1» / «DE 3.») read as one
// header, «Tu peso», «Última vez» and the next set of a rest are figures and
// bands read as one node each, and the target figure carries its unit. The
// assertions below check the same values through those nodes.
Finder _setHeadline(String spoken) => find.byWidgetPredicate(
  (w) => w is ExomTwoLineHeadline && w.semanticsLabel == spoken,
);

Finder _labelled(String label) => find.byWidgetPredicate(
  (w) => w is Semantics && w.properties.label == label,
);

String? _targetText(WidgetTester tester) => tester
    .widget<Text>(find.byKey(const Key('active-exercise-target')))
    .textSpan
    ?.toPlainText();

AppLocalizations _l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(ActiveExercisePage)));

ActiveExerciseState _state(WidgetTester tester) =>
    BlocProvider.of<ActiveExerciseBloc>(
      tester.element(find.byKey(const Key('active-exercise-close'))),
    ).state;

Future<void> _openSheet(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('footer-executing')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _saveSheet(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('set-sheet-save')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 250));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 250));
}

/// Fixed frames instead of pumpAndSettle: the rest rule and the busy
/// primary button animate continuously by design.
Future<void> _settleFrames(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

void main() {
  testWidgets('happy path: prefilled set in two taps, saved on this phone, '
      'rest, +30 s, skip, next set', (tester) async {
    final h = await _pumpPage(
      tester,
      initialWeightKg: 62.5,
      previous: const [
        SetPerformance(setNumber: 1, reps: 8, weightKg: 60, rir: 2),
      ],
    );
    final l10n = _l10n(tester);
    expect(find.text('SENTADILLA BÚLGARA'), findsOneWidget);
    expect(find.text(l10n.activeExercisePosition(2, 2)), findsOneWidget);
    expect(_setHeadline('Serie 1 de 3'), findsOneWidget);
    expect(_targetText(tester), '8reps');
    expect(_labelled('Tu peso: 62,5 kg'), findsOneWidget);
    expect(_labelled('Última vez: 8 × 60 kg · RIR 2'), findsOneWidget);
    expect(find.text(l10n.activeExerciseSetNow), findsOneWidget);

    await _openSheet(tester);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('set-sheet-count-field')))
          .controller!
          .text,
      '8',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('set-sheet-weight-field')))
          .controller!
          .text,
      '62,5',
    );
    await _saveSheet(tester);

    // Persisted at the same point as before L3, kg and int as typed.
    final draft = h.draft!;
    expect(draft.completedSets, 1);
    expect(draft.lastWeightKg, 62.5);
    expect(draft.completedSetData, [
      {'set_number': 1, 'reps': 8, 'weight_kg': 62.5, 'rir': 2},
    ]);
    final state = _state(tester);
    expect(state.status, ActiveExerciseStatus.resting);
    final end = state.restEndsAt!;
    expect(draft.restEndsAt, end);
    expect(
      find.byKey(ValueKey('footer-resting-${end.millisecondsSinceEpoch}')),
      findsOneWidget,
    );
    expect(find.text('8 × 62,5'), findsOneWidget);
    expect(
      find.text(
        l10n.activeExerciseSetSavedStatus(1, l10n.syncStatusSavedOnDevice),
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.syncStatusConfirmed), findsNothing);
    expect(
      _labelled(l10n.activeExerciseRestNextWithWeight(2, '8 reps', '62,5 kg')),
      findsOneWidget,
    );
    expect(h.native.starts, hasLength(1));

    await tester.tap(find.byKey(const Key('active-exercise-rest-extend')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final extended = end.add(const Duration(seconds: 30));
    expect(_state(tester).restEndsAt, extended);
    expect(h.draft!.restEndsAt, extended);
    expect(
      find.byKey(ValueKey('footer-resting-${extended.millisecondsSinceEpoch}')),
      findsOneWidget,
    );
    expect(h.native.starts, hasLength(2));
    expect(h.native.starts.last.id, h.native.starts.first.id);
    expect(h.native.cancels, 0);

    await tester.tap(find.byKey(const Key('active-exercise-rest-skip')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(_state(tester).status, ActiveExerciseStatus.executing);
    expect(find.byKey(const ValueKey('footer-executing')), findsOneWidget);
    expect(_setHeadline('Serie 2 de 3'), findsOneWidget);
    expect(h.draft!.restEndsAt, isNull);
  });

  testWidgets('metric flow persists byte-identical values to the pre-L3 path '
      '(8 reps / 62.5 kg / RIR 2)', (tester) async {
    final h = await _pumpPage(tester);
    await _openSheet(tester);
    await tester.enterText(
      find.byKey(const Key('set-sheet-weight-field')),
      '62,5',
    );
    await _saveSheet(tester);
    final viaSheet = h.draft!;

    // The pre-L3 sheet produced CompleteSet(reps: 8, weightKg: 62.5, rir: 2)
    // («62,5» -> double.tryParse('62.5')). Same event straight into the bloc.
    final oldStore = _Store();
    final bloc = ActiveExerciseBloc(
      localStorage: oldStore,
      trainingExercise: _bulgarian,
      restTimerCoordinator: _Native(),
    );
    addTearDown(bloc.close);
    bloc.add(
      const StartExercise(
        trainingId: _trainingId,
        exerciseId: 'te-1',
        assignmentDate: _date,
      ),
    );
    await tester.pump();
    bloc.add(
      CompleteSet(
        reps: 8,
        weightKg: double.tryParse('62,5'.replaceAll(',', '.')),
        rir: 2,
      ),
    );
    await tester.pump();
    final viaOldPath = oldStore.data[_draftKey]!;
    expect(
      jsonEncode(viaSheet.completedSetData),
      jsonEncode(viaOldPath.completedSetData),
    );
    expect(viaSheet.lastWeightKg, viaOldPath.lastWeightKg);
    expect(
      viaSheet.lastWeightKg.runtimeType,
      viaOldPath.lastWeightKg.runtimeType,
    );
    expect(viaSheet.completedSets, viaOldPath.completedSets);
    expect(viaSheet.currentSet, viaOldPath.currentSet);
  });

  testWidgets('a repeated tap on «Registrar serie» opens one sheet; Cancelar '
      'logs nothing', (tester) async {
    final h = await _pumpPage(tester);
    await tester.tap(find.byKey(const ValueKey('footer-executing')));
    await tester.tap(
      find.byKey(const ValueKey('footer-executing')),
      warnIfMissed: false,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('set-sheet-save')), findsOneWidget);
    await tester.tap(find.byKey(const Key('set-sheet-cancel')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(_state(tester).completedSets, 0);
    expect(h.draft!.completedSets, 0);
    expect(find.byKey(const ValueKey('footer-executing')), findsOneWidget);
    // The button is usable again once the sheet is disposed.
    await tester.pump();
    await _openSheet(tester);
    expect(find.byKey(const Key('set-sheet-save')), findsOneWidget);
  });

  testWidgets('optional tracking: «Completar sin registrar» completes the set '
      'without data, as before', (tester) async {
    final h = await _pumpPage(
      tester,
      exercise: const TrainingExerciseEntity(
        id: 'te-1',
        order: 1,
        sets: 2,
        repsOrDuration: '10',
        targetValue: 10,
        measureType: ExerciseMeasureType.reps,
        restSeconds: 0,
        exercise: ExerciseEntity(id: 'ex-1', name: 'Plancha', muscleGroups: []),
      ),
    );
    await _openSheet(tester);
    await tester.tap(find.byKey(const Key('set-sheet-skip-tracking')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(h.draft!.completedSets, 1);
    expect(h.draft!.completedSetData, isEmpty);
    expect(_state(tester).status, ActiveExerciseStatus.executing);
    final l10n = _l10n(tester);
    expect(find.text(l10n.activeExerciseSetDone), findsOneWidget);
  });

  testWidgets('imperial preference: shown in lb, persisted in kg', (
    tester,
  ) async {
    final h = await _pumpPage(
      tester,
      initialWeightKg: 62.5,
      unitSystem: UnitSystem.imperial,
    );
    expect(_labelled('Tu peso: 137,79 lb'), findsOneWidget);
    await _openSheet(tester);
    final weight = find.byKey(const Key('set-sheet-weight-field'));
    expect(tester.widget<TextField>(weight).controller!.text, '137,79');
    await tester.enterText(weight, '135');
    await _saveSheet(tester);
    expect(h.draft!.completedSetData.single['weight_kg'], 61.235);
    expect(h.draft!.lastWeightKg, 61.235);
    expect(find.text('8 × 135'), findsOneWidget);
  });

  testWidgets('D4: without a session weight the previous session prefills', (
    tester,
  ) async {
    await _pumpPage(
      tester,
      previous: const [
        SetPerformance(setNumber: 1, reps: 8, weightKg: 57.5),
        SetPerformance(setNumber: 2, reps: 8, weightKg: 60),
      ],
    );
    expect(_labelled('Tu peso: 57,5 kg'), findsOneWidget);
  });

  testWidgets('no previous data: neutral copy, no «same as last time»', (
    tester,
  ) async {
    await _pumpPage(tester);
    final l10n = _l10n(tester);
    expect(find.text(l10n.activeExerciseNoPrevious), findsOneWidget);
    expect(find.byKey(const Key('active-exercise-your-weight')), findsNothing);
    await _openSheet(tester);
    expect(find.byKey(const Key('set-sheet-same-as-previous')), findsNothing);
  });

  testWidgets('timed exercise: hero in seconds, timer shown, seconds logged', (
    tester,
  ) async {
    final h = await _pumpPage(
      tester,
      exercise: const TrainingExerciseEntity(
        id: 'te-1',
        order: 1,
        sets: 2,
        repsOrDuration: '45s',
        measureType: ExerciseMeasureType.seconds,
        targetValue: 45,
        restSeconds: 0,
        requestSetTracking: true,
        exercise: ExerciseEntity(id: 'ex-1', name: 'Plancha', muscleGroups: []),
      ),
    );
    expect(_targetText(tester), '45s');
    expect(find.byType(ExecutionTimer), findsOneWidget);
    await _openSheet(tester);
    await _saveSheet(tester);
    expect(h.draft!.completedSetData.single, {'set_number': 1, 'seconds': 45});
  });

  // Contract changed by the owner's P3 decision («reparar al leer, sin
  // migración», 2026-11-19). Before, the RIR-only set 1 was restored as done
  // and the page resumed at set 3, but the API rejects that set with a 400.
  // Now it is restored as not registered: it is the set in progress again
  // with its RIR kept, the Hive draft is not rewritten on restore, the valid
  // set 2 (with its RIR 8) stays done and untouched, and saving set 1 replaces
  // only that entry. Same fixture and the same coverage of the older draft.
  testWidgets(
    'restores a draft written by the pre-L3 app (RIR-only set, RIR 8): the '
    'RIR-only set is pending again and the valid one is kept unchanged',
    (tester) async {
      final legacySets = [
        {'set_number': 1, 'rir': 2},
        {'set_number': 2, 'reps': 8, 'weight_kg': 60.0, 'rir': 8},
      ];
      final h = await _pumpPage(
        tester,
        exercise: const TrainingExerciseEntity(
          id: 'te-1',
          order: 1,
          sets: 4,
          repsOrDuration: '8',
          targetValue: 8,
          targetRir: 2,
          measureType: ExerciseMeasureType.reps,
          restSeconds: 90,
          exercise: ExerciseEntity(id: 'ex-1', name: 'Remo', muscleGroups: []),
        ),
        seed: ActiveWorkoutHiveModel(
          trainingId: _trainingId,
          exerciseId: _draftKey,
          currentSet: 3,
          completedSets: 2,
          lastWeightKg: 60.0,
          completedSetData: legacySets,
        ),
      );
      final l10n = _l10n(tester);
      expect(_setHeadline('Serie 1 de 4'), findsOneWidget);
      expect(find.text(l10n.activeExerciseSetNow), findsOneWidget);
      expect(find.text('RIR 2'), findsWidgets);
      expect(find.text('8 × 60'), findsOneWidget);
      expect(_labelled('Tu peso: 60 kg'), findsOneWidget);

      expect(
        find.text(
          l10n.activeExerciseSetSavedStatus(1, l10n.syncStatusSavedOnDevice),
        ),
        findsOneWidget,
      );
      final restored = h.draft!;
      expect(restored.completedSets, 2);
      expect(restored.currentSet, 3);
      expect(restored.completedSetData, legacySets);

      await _openSheet(tester);
      expect(
        tester
            .widget<SetPerformanceSheet>(find.byType(SetPerformanceSheet))
            .initialRir,
        2,
      );
      await _saveSheet(tester);
      final saved = h.draft!;
      expect(saved.completedSets, 2);
      expect(saved.completedSetData, [
        {'set_number': 1, 'reps': 8, 'weight_kg': 60.0, 'rir': 2},
        legacySets[1],
      ]);
      expect(_state(tester).currentSet, 3);
    },
  );

  testWidgets(
    'the sheet of a restored RIR-only set preselects its stored RIR',
    (tester) async {
      await _pumpPage(
        tester,
        seed: ActiveWorkoutHiveModel(
          trainingId: _trainingId,
          exerciseId: _draftKey,
          currentSet: 2,
          completedSets: 1,
          lastWeightKg: 60.0,
          completedSetData: const [
            {'set_number': 1, 'rir': 4},
          ],
        ),
      );
      expect(_setHeadline('Serie 1 de 3'), findsOneWidget);
      await _openSheet(tester);
      expect(
        tester
            .widget<SetPerformanceSheet>(find.byType(SetPerformanceSheet))
            .initialRir,
        4,
      );
    },
  );

  testWidgets('restores a rest extended beyond the prescription', (
    tester,
  ) async {
    final end = DateTime.now().add(const Duration(seconds: 100));
    await _pumpPage(
      tester,
      seed: ActiveWorkoutHiveModel(
        trainingId: _trainingId,
        exerciseId: _draftKey,
        currentSet: 2,
        completedSets: 1,
        restEndsAt: end,
        completedSetData: const [
          {'set_number': 1, 'reps': 8, 'weight_kg': 60.0, 'rir': 2},
        ],
      ),
    );
    expect(_state(tester).restEndsAt, end);
    expect(find.text('1:40'), findsOneWidget);
    // Announced once when the rest appears; the countdown node itself is not
    // a live region (no announcement every second).
    final l10n = _l10n(tester);
    expect(
      tester.takeAnnouncements().map((a) => a.message),
      contains(l10n.activeExerciseRestRemainingA11y('1:40')),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeAnnouncements(), isEmpty);
    final countdown = tester.getSemantics(
      find.bySemanticsLabel(RegExp(r'^Descanso, quedan')),
    );
    expect(countdown.flagsCollection.isLiveRegion, isFalse);
    expect(
      find.byKey(ValueKey('footer-resting-${end.millisecondsSinceEpoch}')),
      findsOneWidget,
    );
  });

  testWidgets('the rest footer still dispatches FinishRest at zero', (
    tester,
  ) async {
    final h = await _pumpPage(
      tester,
      seed: ActiveWorkoutHiveModel(
        trainingId: _trainingId,
        exerciseId: _draftKey,
        currentSet: 2,
        completedSets: 1,
        restEndsAt: DateTime.now().add(const Duration(milliseconds: 1500)),
      ),
    );
    expect(_state(tester).status, ActiveExerciseStatus.resting);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 1600)),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 300));
    expect(_state(tester).status, ActiveExerciseStatus.executing);
    expect(h.native.finishes, 1);
    expect(h.draft!.restEndsAt, isNull);
  });

  testWidgets('a tick of the outgoing footer after «+30 s» does not end the '
      'extended rest', (tester) async {
    final h = await _pumpPage(
      tester,
      seed: ActiveWorkoutHiveModel(
        trainingId: _trainingId,
        exerciseId: _draftKey,
        currentSet: 2,
        completedSets: 1,
        restEndsAt: DateTime.now().add(const Duration(milliseconds: 1500)),
      ),
    );
    final oldEnd = _state(tester).restEndsAt!;
    await tester.tap(find.byKey(const Key('active-exercise-rest-extend')));
    await tester.pump();
    // The old footer is still cross-fading out (220 ms) with its ticker.
    expect(
      find.byKey(ValueKey('footer-resting-${oldEnd.millisecondsSinceEpoch}')),
      findsOneWidget,
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 1600)),
    );
    // Fires the old ticker (past its end) before the switcher removes it.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 300));
    expect(_state(tester).status, ActiveExerciseStatus.resting);
    expect(_state(tester).restEndsAt, oldEnd.add(const Duration(seconds: 30)));
    expect(h.draft!.restEndsAt, oldEnd.add(const Duration(seconds: 30)));
    expect(h.native.finishes, 0);
  });

  testWidgets('leaving with logged sets asks first and abandons as before', (
    tester,
  ) async {
    final h = await _pumpPage(tester);
    await _openSheet(tester);
    await _saveSheet(tester);
    final l10n = _l10n(tester);

    await tester.tap(find.byKey(const Key('active-exercise-close')));
    await _settleFrames(tester);
    expect(find.text(l10n.activeExerciseCloseTitle), findsOneWidget);
    await tester.tap(find.text(l10n.cancel));
    await _settleFrames(tester);
    expect(find.byType(ActiveExercisePage), findsOneWidget);
    expect(h.native.cancels, 0);

    await tester.tap(find.byKey(const Key('active-exercise-close')));
    await _settleFrames(tester);
    await tester.tap(find.text(l10n.continueButton));
    await _settleFrames(tester);
    expect(find.text('home'), findsOneWidget);
    // AbandonExercise: native rest cancelled, sets kept for later.
    expect(h.native.cancels, 1);
    expect(h.draft!.completedSets, 1);
  });

  testWidgets('the close button is 48x48 and labelled', (tester) async {
    await _pumpPage(tester);
    final l10n = _l10n(tester);
    final close = find.byKey(const Key('active-exercise-close'));
    final size = tester.getSize(close);
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
    expect(find.byTooltip(l10n.activeExerciseCloseA11y), findsOneWidget);
  });

  testWidgets('last set with mandatory video: prepared after the sheet, at '
      'the same point, and the set is kept while the video is pending', (
    tester,
  ) async {
    final h = await _pumpPage(
      tester,
      requiresLastSetVideo: true,
      exercise: const TrainingExerciseEntity(
        id: 'te-1',
        order: 1,
        sets: 1,
        repsOrDuration: '8',
        targetValue: 8,
        measureType: ExerciseMeasureType.reps,
        restSeconds: 0,
        exercise: ExerciseEntity(id: 'ex-1', name: 'Remo', muscleGroups: []),
      ),
    );
    // L5-E3b (L5-D23 ii): the video is asked when the last set is saved, in
    // its own sheet; nothing opens by itself when the last set starts (before
    // E3b the source sheet opened here and was dismissed).
    await _settleFrames(tester);
    expect(find.byKey(const Key('last-set-video-record')), findsNothing);
    expect(find.byKey(const Key('exom-sheet-panel')), findsNothing);

    // Since the video is recorded before the last set (sketch
    // `ultima-serie-video`), the last set offers «Grabar serie» first; the
    // set-then-video flow checked here is «Registrar sin vídeo».
    await tester.tap(
      find.byKey(const Key('last-set-register-without-video')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await _saveSheet(tester);
    await _settleFrames(tester);
    // The video sheet opens after the set sheet is gone; no set yet.
    expect(find.byKey(const Key('set-sheet-save')), findsNothing);
    expect(find.byKey(const Key('last-set-video-record')), findsOneWidget);
    expect(h.draft!.completedSets, 0);
    await tester.tapAt(const Offset(10, 10));
    await _settleFrames(tester);
    expect(h.draft!.completedSets, 0);
    expect(h.trainingBloc.events, isEmpty);

    // Next tap reuses the pending set: the set sheet does not open again.
    await tester.tap(find.byKey(const ValueKey('footer-executing')));
    await _settleFrames(tester);
    expect(find.byKey(const Key('set-sheet-save')), findsNothing);
    expect(find.byKey(const Key('last-set-video-record')), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    testWidgets('320 dp at 1.6x: executing, sheet and rest without overflow '
        '(${brightness.name})', (tester) async {
      await _pumpPage(
        tester,
        width: 320,
        height: 640,
        textScale: 1.6,
        brightness: brightness,
        initialWeightKg: 62.5,
        previous: const [
          SetPerformance(setNumber: 1, reps: 8, weightKg: 60, rir: 2),
        ],
      );
      expect(tester.takeException(), isNull);
      await expectTapTargetGuidelines(tester);
      expect(
        find.byKey(const ValueKey('footer-executing')).hitTestable(),
        findsOneWidget,
      );
      await _openSheet(tester);
      expect(tester.takeException(), isNull);
      expect(
        find.byKey(const Key('set-sheet-save')).hitTestable(),
        findsOneWidget,
      );
      await _saveSheet(tester);
      expect(tester.takeException(), isNull);
      expect(_state(tester).isResting, isTrue);
      expect(
        find.byKey(const Key('active-exercise-rest-skip')).hitTestable(),
        findsOneWidget,
      );
      await expectTapTargetGuidelines(tester);
    });
  }

  testWidgets('«Ver técnica» opens a sheet with the texts', (tester) async {
    await _pumpPage(tester);
    await tester.tap(find.byKey(const Key('active-exercise-technique')));
    await tester.pumpAndSettle();
    expect(find.text('Pie trasero apoyado en el banco.'), findsOneWidget);
  });

  testWidgets('L5-F4 smoke: the technique sheet closes and the page stays', (
    tester,
  ) async {
    await _pumpPage(tester);
    await tester.tap(find.byKey(const Key('active-exercise-technique')));
    await tester.pumpAndSettle();
    final close = find.text(
      MaterialLocalizations.of(
        tester.element(find.byType(ActiveExercisePage)),
      ).closeButtonLabel,
    );
    expect(close, findsOneWidget);
    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(find.text('Pie trasero apoyado en el banco.'), findsNothing);
    expect(find.byType(ActiveExercisePage), findsOneWidget);
  });

  testWidgets('L5-F4: the present texts are numbered 01-02 and «Cerrar» sits '
      'in the pinned footer', (tester) async {
    await _pumpPage(
      tester,
      exercise: const TrainingExerciseEntity(
        id: 'te-1',
        order: 1,
        sets: 3,
        repsOrDuration: '8',
        measureType: ExerciseMeasureType.reps,
        targetValue: 8,
        restSeconds: 90,
        exercise: ExerciseEntity(
          id: 'ex-1',
          name: 'Sentadilla búlgara',
          muscleGroups: [],
          techniqueText: 'Pie trasero apoyado en el banco.',
          commonErrorsText: 'Rodilla hacia dentro.',
        ),
      ),
    );
    final l10n = _l10n(tester);
    await tester.tap(find.byKey(const Key('active-exercise-technique')));
    await tester.pumpAndSettle();
    final panel = find.byKey(const Key('exom-sheet-panel'));
    Finder inPanel(String text) =>
        find.descendant(of: panel, matching: find.text(text));
    expect(inPanel('01'), findsOneWidget);
    expect(inPanel('02'), findsOneWidget);
    expect(inPanel('03'), findsNothing);
    expect(inPanel(l10n.commonMistakes), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('exom-sheet-actions')),
        matching: find.text('Cerrar'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('L3b P5c: at 320x568 and 2.0x the footer is bounded in '
      'executing and rest and the page stays reachable', (tester) async {
    await _pumpPage(
      tester,
      width: 320,
      height: 568,
      textScale: 2.0,
      initialWeightKg: 62.5,
      previous: const [
        SetPerformance(setNumber: 1, reps: 8, weightKg: 60, rir: 2),
      ],
    );
    expect(tester.takeException(), isNull);
    final executing = find.byKey(const ValueKey('footer-executing'));
    expect(tester.getRect(executing).top, greaterThanOrEqualTo(568 * 0.6));
    expect(executing.hitTestable(), findsOneWidget);
    // The content above the footer still scrolls to its end.
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -3000),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);

    await _openSheet(tester);
    await _saveSheet(tester);
    expect(tester.takeException(), isNull);
    expect(_state(tester).isResting, isTrue);
    final skip = find.byKey(const Key('active-exercise-rest-skip'));
    expect(tester.getRect(skip).top, greaterThanOrEqualTo(568 * 0.6));
    expect(skip.hitTestable(), findsOneWidget);
  });

  // L5-D64: the detail asks before opening the exercise; any other way in
  // (deep link, restored route) gets the same question from the page itself.
  group('L5-D64 fallback: the page asks to discard other progress', () {
    final otherTraining = ActiveWorkoutHiveModel(
      trainingId: 'other-training',
      exerciseId: 'te-9:$_date:other-execution',
      currentSet: 2,
      completedSets: 1,
    );
    final dialog = find.byKey(const Key('discard-foreign-progress-dialog'));

    testWidgets('cancelling leaves the page and keeps the other progress', (
      tester,
    ) async {
      final harness = await _pumpPage(tester, foreign: [otherTraining]);
      final l10n = AppLocalizations.of(tester.element(dialog));
      expect(dialog, findsOneWidget);
      expect(find.text(l10n.activeExerciseDiscardTitle), findsOneWidget);

      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();
      expect(dialog, findsNothing);
      expect(find.byType(ActiveExercisePage), findsNothing);
      expect(find.text('home'), findsOneWidget);
      expect(harness.storage!.foreignClears, 0);
      expect(harness.storage!.foreign, [otherTraining]);
      // The exercise never started: no draft was written.
      expect(harness.store.writes, isEmpty);
    });

    testWidgets('discarding clears the other progress, then starts', (
      tester,
    ) async {
      final harness = await _pumpPage(tester, foreign: [otherTraining]);
      final l10n = AppLocalizations.of(tester.element(dialog));
      expect(harness.store.writes, isEmpty);

      await tester.tap(find.text(l10n.activeExerciseDiscardAction));
      await tester.pumpAndSettle();
      expect(dialog, findsNothing);
      expect(harness.storage!.foreignClears, 1);
      expect(harness.storage!.foreign, isEmpty);
      expect(find.byType(ActiveExercisePage), findsOneWidget);
      expect(find.text('home'), findsNothing);
      expect(harness.draft, isNotNull);
      expect(harness.draft!.trainingId, _trainingId);
    });

    testWidgets('without other progress it starts without asking', (
      tester,
    ) async {
      final harness = await _pumpPage(tester);
      expect(dialog, findsNothing);
      expect(harness.storage!.foreignClears, 0);
      expect(harness.draft, isNotNull);
    });

    testWidgets('a session change while it asks discards nothing', (
      tester,
    ) async {
      final harness = await _pumpPage(tester, foreign: [otherTraining]);
      final l10n = AppLocalizations.of(tester.element(dialog));
      harness.storage!.stamp = 'other:1:test';

      await tester.tap(find.text(l10n.activeExerciseDiscardAction));
      // The page never starts, so it keeps its loading state: no settling.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(dialog, findsNothing);
      expect(harness.storage!.foreignClears, 0);
      expect(harness.storage!.foreign, [otherTraining]);
      expect(harness.store.writes, isEmpty);
    });
  });

  group('E-D2: the final rest ends under «Salir del ejercicio»', () {
    const oneSet = TrainingExerciseEntity(
      id: 'te-1',
      order: 1,
      sets: 1,
      repsOrDuration: '10',
      measureType: ExerciseMeasureType.reps,
      targetValue: 10,
      restSeconds: 10,
      exercise: ExerciseEntity(id: 'ex-1', name: 'Hoja', muscleGroups: []),
    );

    int completions(_Harness h) =>
        h.trainingBloc.events.whereType<MarkExerciseCompleted>().length;

    /// Logs the only set and presses system back during the final rest.
    Future<void> toFinalRestWithDialog(WidgetTester tester) async {
      await _openSheet(tester);
      await _saveSheet(tester);
      expect(_state(tester).status, ActiveExerciseStatus.finalResting);
      await tester.binding.handlePopRoute();
      await _settleFrames(tester);
      expect(
        find.text(_l10n(tester).activeExerciseCloseTitle),
        findsOneWidget,
      );
    }

    void finishRest(WidgetTester tester) => BlocProvider.of<ActiveExerciseBloc>(
      tester.element(find.byKey(const Key('active-exercise-close'))),
    ).add(const FinishRest());

    testWidgets('the dialog closes and the page leaves once, with one '
        'completion', (tester) async {
      final h = await _pumpPage(
        tester,
        exercise: oneSet,
        trainingExercises: const [oneSet],
        completionDelay: const Duration(milliseconds: 300),
      );
      await toFinalRestWithDialog(tester);

      finishRest(tester);
      await _settleFrames(tester);
      await _settleFrames(tester);

      expect(completions(h), 1);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(ActiveExercisePage), findsNothing);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('Cancelar before the rest ends keeps the page, then it leaves '
        'once at the end', (tester) async {
      final h = await _pumpPage(
        tester,
        exercise: oneSet,
        trainingExercises: const [oneSet],
        completionDelay: const Duration(milliseconds: 300),
      );
      await toFinalRestWithDialog(tester);
      await tester.tap(find.text(_l10n(tester).cancel));
      await _settleFrames(tester);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(ActiveExercisePage), findsOneWidget);
      expect(completions(h), 0);

      finishRest(tester);
      await _settleFrames(tester);
      await _settleFrames(tester);

      expect(completions(h), 1);
      expect(find.byType(ActiveExercisePage), findsNothing);
      expect(find.text('home'), findsOneWidget);
    });
  });

  // S11-09 (matriz L6): a rapid double tap on «Registrar serie» (opens the
  // set sheet) and on the sheet's «Registrar» logs a single set and never
  // stacks a second sheet, whether both taps land in the same frame or
  // ~50 ms apart. A deliberate tap after the 640 ms window still works.
  group('S11-09 double tap', () {
    const noRest = TrainingExerciseEntity(
      id: 'te-1',
      order: 1,
      sets: 3,
      repsOrDuration: '8',
      measureType: ExerciseMeasureType.reps,
      targetValue: 8,
      targetRir: 2,
      restSeconds: 0,
      requestSetTracking: true,
      exercise: ExerciseEntity(
        id: 'ex-1',
        name: 'Sentadilla búlgara',
        muscleGroups: [],
      ),
    );
    final logSet = find.byKey(const ValueKey('footer-executing'));
    final save = find.byKey(const Key('set-sheet-save'));

    Future<void> doubleTap(
      WidgetTester tester,
      Finder finder,
      Duration? gap,
    ) async {
      await tester.tap(finder);
      if (gap != null) await tester.pump(gap);
      await tester.tap(finder, warnIfMissed: false);
    }

    for (final (label, gap) in [
      ('same frame', null),
      ('50 ms apart', const Duration(milliseconds: 50)),
    ]) {
      testWidgets('«Registrar serie», $label: one sheet', (tester) async {
        final h = await _pumpPage(tester, exercise: noRest);
        await doubleTap(tester, logSet, gap);
        await _settleFrames(tester);
        // ~50 ms later the second tap lands on the entering sheet's scrim,
        // which ignores it until the entry ends: the sheet stays, once.
        expect(find.byType(SetPerformanceSheet), findsOneWidget);
        expect(find.byKey(const Key('exom-sheet-panel')), findsOneWidget);
        expect(_state(tester).completedSets, 0);
        expect(h.draft!.completedSets, 0);
      });

      testWidgets('«Registrar» in the sheet, $label: one set', (tester) async {
        final h = await _pumpPage(tester, exercise: noRest);
        await _openSheet(tester);
        await doubleTap(tester, save, gap);
        await _settleFrames(tester);
        expect(find.byType(SetPerformanceSheet), findsNothing);
        expect(_state(tester).completedSets, 1);
        expect(h.draft!.completedSets, 1);
        expect(h.draft!.completedSetData, hasLength(1));
        expect(h.trainingBloc.events, isEmpty);
      });
    }

    testWidgets('after the 640 ms window a deliberate tap logs the next set', (
      tester,
    ) async {
      final h = await _pumpPage(tester, exercise: noRest);
      await _openSheet(tester);
      await doubleTap(tester, save, const Duration(milliseconds: 50));
      await _settleFrames(tester);
      expect(h.draft!.completedSets, 1);

      await tester.pump(const Duration(milliseconds: 700));
      await tester.tap(logSet);
      await _settleFrames(tester);
      expect(find.byType(SetPerformanceSheet), findsOneWidget);
      await tester.tap(save);
      await _settleFrames(tester);
      expect(find.byType(SetPerformanceSheet), findsNothing);
      expect(_state(tester).completedSets, 2);
      expect(h.draft!.completedSets, 2);
      expect(h.draft!.completedSetData, hasLength(2));
    });
  });
}
