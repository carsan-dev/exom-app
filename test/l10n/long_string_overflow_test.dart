import 'dart:io';

import 'package:exom_app/core/api/api_error_helper.dart';
import 'package:exom_app/core/preferences/app_preferences.dart';
import 'package:exom_app/core/preferences/app_preferences_cubit.dart';
import 'package:exom_app/core/storage/local_storage.dart';
import 'package:exom_app/core/theme/app_theme.dart';
import 'package:exom_app/core/widgets/loading_widget.dart';
import 'package:exom_app/features/trainings/data/models/active_workout_hive_model.dart';
import 'package:exom_app/features/metrics/domain/entities/body_metric_entity.dart';
import 'package:exom_app/features/metrics/domain/repositories/metrics_repository.dart';
import 'package:exom_app/features/metrics/domain/usecases/save_metric_usecase.dart';
import 'package:exom_app/features/metrics/presentation/bloc/metrics_bloc.dart';
import 'package:exom_app/features/metrics/presentation/pages/metrics_page.dart';
import 'package:exom_app/features/profile/domain/entities/profile_entity.dart';
import 'package:exom_app/features/trainings/domain/entities/training_entity.dart'
    show
        ExerciseEntity,
        ExerciseMeasureType,
        SetPerformance,
        TrainingExerciseEntity;
import 'package:exom_app/features/feedback/services/feedback_upload_queue_service.dart';
import 'package:exom_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:exom_app/features/profile/domain/usecases/update_profile_usecase.dart';
import 'package:exom_app/injection_container.dart';
import 'package:exom_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../core/widgets/android_nonlinear_text_scaler.dart';
import '../features/challenges/challenges_test_support.dart';
import '../features/diets/shopping_list_scene.dart'
    show pumpShoppingListScene, pumpShoppingSetupScene;
import '../features/home/presentation/pages/home_e1_harness.dart' as inicio;
import '../features/trainings/presentation/pages/last_set_video_test_support.dart';
import '../features/profile/presentation/profile_scene.dart' as perfil;
import '../features/progress_photos/progress_photos_redesign_scene.dart'
    show pumpPhotosScene;
import '../features/recap/presentation/pages/recap_detail_redesign_test.dart'
    show pumpDetail, recapDetailRich;
import '../features/recap/presentation/pages/recap_form_redesign_test.dart'
    show pumpRecapForm;
import '../features/recap/presentation/pages/recap_list_redesign_test.dart'
    show pumpRecapList, recapListRich;
import '../features/trainings/presentation/pages/active_exercise_redesign_test.dart'
    show activeExerciseDraftKey, activeExerciseTrainingId, pumpActiveExercise;
import '../features/trainings/presentation/pages/circuit_test_harness.dart'
    show circuitExercise, preL3State, pumpCircuit;
import '../features/trainings/presentation/pages/training_completion_sheet_test.dart'
    show pumpCompletionSheet;
import '../features/trainings/presentation/pages/training_detail_redesign_test.dart'
    show pumpTrainingDetail;
import '../features/trainings/presentation/pages/training_milestone_test.dart'
    show pumpMilestone;
import '../features/trainings/presentation/widgets/local_video_preview_fake.dart'
    show FakePreviewFactory, pumpLastSetVideoSheet;
import '../features/trainings/presentation/widgets/exercise_technique_sheet_test.dart'
    show pumpTechniqueSheet;

const _codes = [
  'progress_conflict_review_required',
  'PROGRESS_VERSION_CONFLICT',
  'PROGRESS_HISTORY_AMBIGUOUS',
  'progress_receipt_missing',
  'feedback_discarded',
  'sync_failed',
  'compression_cancelled',
  'compression_invalid_input',
  'compression_timeout',
  'compression_busy',
  'compression_failed',
  'UPLOAD_EXPIRED',
  'UPLOAD_OBJECT_MISSING',
  'upload_session_changed',
  'UPLOAD_OPERATION_CONFLICT',
  'file_missing',
  'LAST_SET_VIDEO_REQUIRED',
  'LAST_SET_FEEDBACK_PENDING',
  'LAST_SET_FEEDBACK_INVALID',
];

Future<void> _pump(WidgetTester tester, Widget Function(BuildContext) child) async {
  tester.view.physicalSize = const Size(320, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.3)),
        child: app!,
      ),
      home: Scaffold(body: SingleChildScrollView(child: Builder(builder: child))),
    ),
  );
  await tester.pump();
}

final _metric = BodyMetricEntity(
  id: 'metric-1',
  date: DateTime(2026, 11, 18),
  weightKg: 68.4,
  heightCm: 180,
  muscleMassKg: 32.5,
  sleepHours: 7.5,
  waistCm: 74,
  chestCm: 100,
  armLeftCm: 35,
  armRightCm: 36,
);

class _MetricsRepository extends Fake implements MetricsRepository {
  @override
  Future<BodyMetricEntity?> getLatestMetric({String? date}) async => _metric;

  @override
  Future<BodyMetricEntity> saveMetric(Map<String, dynamic> data) async => _metric;
}

class _Profile extends Fake implements ProfileEntity {}

class _ProfileRepository extends Fake implements ProfileRepository {
  @override
  Future<ProfileEntity> updateProfile(Map<String, dynamic> data) async => _Profile();
}

class _Storage extends LocalStorage {
  _Storage(this.unitSystem);

  final UnitSystem unitSystem;

  @override
  ThemeMode getThemeModePreference() => ThemeMode.light;
  @override
  Locale? getLocalePreference() => null;
  @override
  UnitSystem getUnitSystemPreference() => unitSystem;
  @override
  Map<String, dynamic>? getCachedMap(String key) => null;
}

/// Mounts the real metrics form (registered in `sl` with fakes) at [width]dp.
Future<void> _pumpMetricsForm(
  WidgetTester tester, {
  required Locale locale,
  required double width,
  required double scale,
  required UnitSystem unitSystem,
  bool nonlinear = false,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final storage = _Storage(unitSystem);
  final repository = _MetricsRepository();
  final profile = _ProfileRepository();
  sl.registerSingleton<LocalStorage>(storage);
  sl.registerFactory<MetricsBloc>(
    () => MetricsBloc(
      saveMetricUseCase: SaveMetricUseCase(repository),
      metricsRepository: repository,
      updateProfileUseCase: UpdateProfileUseCase(profile),
    ),
  );
  await tester.pumpWidget(
    BlocProvider<AppPreferencesCubit>(
      create: (_) => AppPreferencesCubit(storage),
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: nonlinear
                ? AndroidNonlinearTextScaler(scale)
                : TextScaler.linear(scale),
          ),
          child: app!,
        ),
        // «Today» is the day of the loaded record (L6-UX7 b).
        home: MetricsFormPage(clock: () => _metric.date),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  // L5-B2 «Retos»: the main scene and its all-achievements sheet at 320 dp
  // with 1.3x and 1.6x text, in both languages (CC 3).
  for (final locale in const [Locale('es'), Locale('en')]) {
    for (final scale in const [1.3, 1.6]) {
      testWidgets(
        'Retos does not overflow at 320dp, ${scale}x, ${locale.languageCode}',
        (tester) async {
          await pumpChallengesPage(
            tester,
            realisticRepository(locale),
            width: 320,
            height: 6000,
            locale: locale,
            textScaler: TextScaler.linear(scale),
          );
          expect(tester.takeException(), isNull);
          await openAchievementsBoard(
            tester,
            locale.languageCode == 'es' ? 'Ver todos' : 'View all',
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  // L5-B4 «Perfil»: the main scene at 320 dp with 1.3x and 1.6x text, in
  // both languages (CC 3).
  for (final locale in const [Locale('es'), Locale('en')]) {
    for (final scale in const [1.3, 1.6]) {
      testWidgets(
        'Perfil does not overflow at 320dp, ${scale}x, ${locale.languageCode}',
        (tester) async {
          await perfil.pumpProfileScene(
            tester,
            width: 320,
            height: 6000,
            locale: locale,
            textScaler: TextScaler.linear(scale),
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  // L5-C3 «Recap, detalle»: the full scene at 320 and 360 dp with 1.0x, 1.3x
  // and 1.6x text (Android non-linear scaler), in both languages (CC 3).
  group('Recap detalle does not overflow', () {
    tearDown(() async => sl.reset());
    for (final locale in const [Locale('es'), Locale('en')]) {
      for (final width in const [320.0, 360.0]) {
        for (final scale in const [1.0, 1.3, 1.6]) {
          testWidgets(
            'at ${width.toInt()}dp, ${scale}x, ${locale.languageCode}',
            (tester) async {
              await pumpDetail(
                tester,
                extra: recapDetailRich,
                width: width,
                locale: locale,
                textScaler: AndroidNonlinearTextScaler(scale),
              );
              expect(tester.takeException(), isNull);
            },
          );
        }
      }
    }
  });

  // L5-C4 «Recap, lista»: the main scene (rows with three values, featured
  // row, pinned action) at 320 and 360 dp with 1.0x, 1.3x and 1.6x text, in
  // both languages (CC 3); 2.0x scrolling is in recap_list_redesign_test.dart.
  group('Recap lista does not overflow', () {
    setUpAll(() async {
      await initializeDateFormatting('es');
      await initializeDateFormatting('en');
    });
    tearDown(() async => sl.reset());
    for (final locale in const [Locale('es'), Locale('en')]) {
      for (final width in const [320.0, 360.0]) {
        for (final scale in const [1.0, 1.3, 1.6]) {
          testWidgets(
            'at ${width.toInt()}dp, ${scale}x, ${locale.languageCode}',
            (tester) async {
              await pumpRecapList(
                tester,
                recaps: recapListRich(),
                width: width,
                locale: locale,
                textScaler: AndroidNonlinearTextScaler(scale),
              );
              expect(tester.takeException(), isNull);
            },
          );
        }
      }
    }
  });

  // L5-C5a «Recap, formulario por pasos»: the start view and the five steps
  // with their longest content (invalid value and its reasons, many chosen
  // zones, optional switches on) at 320 and 360 dp with 1.0x, 1.3x and 1.6x
  // text, in both languages (CC 3); 2.0x scrolling is in
  // recap_form_redesign_test.dart.
  group('Recap formulario por pasos does not overflow', () {
    setUpAll(() async {
      await initializeDateFormatting('es');
      await initializeDateFormatting('en');
    });
    tearDown(() async => sl.reset());
    for (final locale in const [Locale('es'), Locale('en')]) {
      for (final width in const [320.0, 360.0]) {
        for (final scale in const [1.0, 1.3, 1.6]) {
          for (final step in const [0, 1, 2, 3, 4, 5]) {
            testWidgets(
              'step $step at ${width.toInt()}dp, ${scale}x, ${locale.languageCode}',
              (tester) async {
                await pumpRecapForm(
                  tester,
                  step: step,
                  width: width,
                  locale: locale,
                  rich: true,
                  textScaler: AndroidNonlinearTextScaler(scale),
                );
                expect(tester.takeException(), isNull);
              },
            );
          }
        }
      }
    }
  });

  testWidgets('error and upload states do not overflow at 320dp, 1.3x text', (tester) async {
    await _pump(tester, (context) {
      final l10n = AppLocalizations.of(context);
      return Column(
        children: [
          for (final code in _codes)
            ErrorWidget2(message: localizedErrorCode(l10n, code)!, onRetry: () {}),
          ErrorWidget2(message: l10n.errorBadRequest, onRetry: () {}),
          ErrorWidget2(message: l10n.errorConflict, onRetry: () {}),
          ErrorWidget2(message: l10n.errorRateLimited, onRetry: () {}),
          ErrorWidget2(message: l10n.trainingProgressSaveError, onRetry: () {}),
          ErrorWidget2(message: l10n.activeExerciseContextMissing),
        ],
      );
    });
    expect(tester.takeException(), isNull);
  });

  testWidgets('execution picker dialog and notices do not overflow', (tester) async {
    await _pump(tester, (context) {
      final l10n = AppLocalizations.of(context);
      return Column(
        children: [
          Text(l10n.quarantinedWorkoutNotice),
          Text(l10n.circuitSummary(12, 12)),
          Text(l10n.optionsCount(5)),
          Text(l10n.timerSegmentRemaining('10:00', '120:00')),
          AlertDialog(
            title: Text(l10n.selectTrainingExecution),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: Text(l10n.recoverSavedExerciseDraft),
                  subtitle: Text(l10n.restoreSavedSetsNewExecution),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () {}, child: Text(l10n.cancel)),
              FilledButton(onPressed: () {}, child: Text(l10n.newTrainingExecution)),
            ],
          ),
        ],
      );
    });
    expect(tester.takeException(), isNull);
  });

  // L5-E1 «Inicio»: the session (figures, «Tu semana», rich rows), the rest
  // day (featured week count) and the day without a plan at 320 dp with 1.3x
  // and 1.6x and at 360 dp with 1.6x (Android non-linear scaler), in both
  // languages, scrolled to the end (CC 3); 2.0x scrolling is in
  // home_page_e1_test.dart.
  group('Inicio does not overflow', () {
    const sizes = [(320.0, 1.3), (320.0, 1.6), (360.0, 1.6)];
    for (final locale in const [Locale('es'), Locale('en')]) {
      for (final (width, scale) in sizes) {
        for (final scene in const ['session', 'rest day', 'no plan']) {
          testWidgets(
            'at ${width.toInt()}dp, ${scale}x, ${locale.languageCode}, $scene',
            (tester) async {
              final calendar = inicio.InicioE1Calendar(
                inicio.InicioE1Calendar.week({
                  '2026-11-16': inicio.InicioE1Calendar.day(
                    '2026-11-16',
                    training: true,
                    done: true,
                  ),
                  '2026-11-18': inicio.InicioE1Calendar.day(
                    '2026-11-18',
                    training: scene == 'session',
                    rest: scene == 'rest day',
                  ),
                }),
              );
              await inicio.pumpInicioE1(
                tester,
                repository: inicio.InicioE1Repository(
                  (_) => scene == 'session'
                      ? inicio.inicioE1InProgress
                      : inicio.inicioE1Empty,
                ),
                calendar: calendar,
                width: width,
                height: 640,
                locale: locale,
                textScaler: AndroidNonlinearTextScaler(scale),
              );
              expect(tester.takeException(), isNull);
              final scrollable = find.byType(Scrollable).first;
              for (var i = 0; i < 10; i++) {
                await tester.drag(scrollable, const Offset(0, -300));
                await tester.pump();
                expect(tester.takeException(), isNull);
              }
            },
          );
        }
      }
    }
  });

  // L5-E2a «Detalle del entreno»: before starting (figures) and in progress
  // (session progress block) at 320 dp with 1.3x and 1.6x and at 360 dp with
  // 1.6x (Android non-linear scaler), in both languages, scrolled to the end
  // (CC 3); 2.0x scrolling is in training_detail_redesign_test.dart.
  group('Detalle del entreno does not overflow', () {
    tearDown(() async => sl.reset());
    const sizes = [(320.0, 1.3), (320.0, 1.6), (360.0, 1.6)];
    for (final locale in const [Locale('es'), Locale('en')]) {
      for (final (width, scale) in sizes) {
        for (final started in const [false, true]) {
          testWidgets(
            'at ${width.toInt()}dp, ${scale}x, ${locale.languageCode}, '
            '${started ? 'in progress' : 'before starting'}',
            (tester) async {
              await pumpTrainingDetail(
                tester,
                completed: started ? const {'te-1'} : const {},
                width: width,
                locale: locale,
                textScaler: AndroidNonlinearTextScaler(scale),
              );
              expect(tester.takeException(), isNull);
              final scrollable = find.byType(Scrollable).first;
              for (var i = 0; i < 12; i++) {
                await tester.drag(scrollable, const Offset(0, -300));
                await tester.pump();
                expect(tester.takeException(), isNull);
              }
            },
          );
        }
      }
    }
  });

  // L5-E2b «Hoja de cierre (RPE y nota)»: the closing sheet at 320 dp with
  // 1.3x and 1.6x and at 360 dp with 1.6x (Android non-linear scaler), in both
  // languages, scrolled to the end (CC 3); 2.0x scrolling is in
  // training_completion_sheet_test.dart.
  group('Hoja de cierre does not overflow', () {
    tearDown(() async => sl.reset());
    const sizes = [(320.0, 1.3), (320.0, 1.6), (360.0, 1.6)];
    for (final locale in const [Locale('es'), Locale('en')]) {
      for (final (width, scale) in sizes) {
        testWidgets(
          'at ${width.toInt()}dp, ${scale}x, ${locale.languageCode}',
          (tester) async {
            await pumpCompletionSheet(
              tester,
              size: Size(width, 640),
              locale: locale,
              textScaler: AndroidNonlinearTextScaler(scale),
              // With the pending-exercises warning (the longest sheet).
              pending: true,
            );
            expect(tester.takeException(), isNull);
            expect(
              find.byKey(const Key('completion-pending-notice')),
              findsOneWidget,
            );
            final scrollable = find
                .descendant(
                  of: find.byKey(const Key('exom-sheet-panel')),
                  matching: find.byType(Scrollable),
                )
                .first;
            for (var i = 0; i < 8; i++) {
              await tester.drag(scrollable, const Offset(0, -200));
              await tester.pump();
              expect(tester.takeException(), isNull);
            }
            await tester.tap(find.byKey(const Key('completion-rpe-10')));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });

  // L5-F4 «Hoja de técnica»: with and without video at 320 dp with 1.3x and
  // 1.6x and at 360 dp with 1.6x (Android non-linear scaler), in both
  // languages, scrolled to the end with «Cerrar» still in place (CC 3).
  group('Hoja de técnica does not overflow', () {
    const sizes = [(320.0, 1.3), (320.0, 1.6), (360.0, 1.6)];
    for (final locale in const [Locale('es'), Locale('en')]) {
      for (final (width, scale) in sizes) {
        for (final hasVideo in const [true, false]) {
          testWidgets(
            'at ${width.toInt()}dp, ${scale}x, ${locale.languageCode}, '
            '${hasVideo ? 'with' : 'without'} video',
            (tester) async {
              await pumpTechniqueSheet(
                tester,
                hasVideo: hasVideo,
                exerciseName:
                    'Sentadilla búlgara con mancuernas y pausa isométrica',
                size: Size(width, 640),
                locale: locale,
                textScaler: AndroidNonlinearTextScaler(scale),
              );
              expect(tester.takeException(), isNull);
              final close = find.byKey(const Key('technique-sheet-close'));
              final before = tester.getRect(close);
              final scrollable = find
                  .descendant(
                    of: find.byKey(const Key('exom-sheet-panel')),
                    matching: find.byType(Scrollable),
                  )
                  .first;
              for (var i = 0; i < 8; i++) {
                await tester.drag(scrollable, const Offset(0, -200));
                await tester.pump();
                expect(tester.takeException(), isNull);
              }
              await tester.pumpAndSettle();
              expect(tester.getRect(close), before);
              expect(close.hitTestable(), findsOneWidget);
            },
          );
        }
      }
    }
  });

  // L5-E5 «Circuito»: executing in the middle of a round (step, columns,
  // numbered round list with a done, a current and a later row) and the round
  // rest, with long names, at 320 dp with 1.3x and 1.6x and at 360 dp with 1.6x
  // (Android non-linear scaler), in both languages, scrolled to the end (CC 3);
  // 2.0x scrolling is in active_circuit_redesign_test.dart («L3b P5c»).
  group('Circuito does not overflow', () {
    const sizes = [(320.0, 1.3), (320.0, 1.6), (360.0, 1.6)];
    final exercises = [
      circuitExercise(
        'a',
        'Press militar con mancuernas sentado en banco inclinado',
        targetRir: 2,
        restSeconds: 30,
      ),
      circuitExercise('b', 'Zancada alterna con salto y giro', restSeconds: 20),
      circuitExercise('c', 'Plancha frontal con toque de hombro', targetValue: 45),
    ];
    const logged = {
      'a': [
        {'set_number': 1, 'reps': 12, 'weight_kg': 62.5, 'rir': 2},
        {'set_number': 2, 'reps': 11, 'weight_kg': 62.5, 'rir': 1},
      ],
      'b': [
        {'set_number': 1, 'reps': 12},
      ],
      'c': [
        {'set_number': 1, 'reps': 45},
      ],
    };
    for (final locale in const [Locale('es'), Locale('en')]) {
      for (final (width, scale) in sizes) {
        for (final resting in const [false, true]) {
          testWidgets(
            'at ${width.toInt()}dp, ${scale}x, ${locale.languageCode}, '
            '${resting ? 'round rest' : 'executing'}',
            (tester) async {
              await pumpCircuit(
                tester,
                exercises: exercises,
                rounds: 3,
                restBetweenRounds: 60,
                width: width,
                height: 640,
                textScaler: AndroidNonlinearTextScaler(scale),
                locale: locale,
                blockName: 'Circuito metabólico de tren inferior y core',
                previous: {
                  'a': const [
                    SetPerformance(setNumber: 2, reps: 10, weightKg: 60, rir: 2),
                  ],
                },
                restored: resting
                    ? preL3State(
                        round: 1,
                        exerciseIndex: 2,
                        status: 'roundResting',
                        restEndsAt: DateTime.now().add(
                          const Duration(seconds: 60),
                        ),
                        performances: logged,
                      )
                    : preL3State(
                        round: 2,
                        exerciseIndex: 1,
                        performances: logged,
                      ),
              );
              expect(tester.takeException(), isNull);
              final scrollable = find.byType(Scrollable).first;
              for (var i = 0; i < 10; i++) {
                await tester.drag(scrollable, const Offset(0, -300));
                await tester.pump();
                expect(tester.takeException(), isNull);
              }
            },
          );
        }
      }
    }
  });

  // L5-E6a «Sesión terminada»: the milestone at 320 dp with 1.3x and 1.6x and
  // at 360 dp with 1.6x (Android non-linear scaler), in both languages, with a
  // short and a long session name, scrolled to the end (CC 3); 2.0x scrolling
  // is in training_milestone_test.dart.
  group('Sesión terminada does not overflow', () {
    tearDown(() async => sl.reset());
    const sizes = [(320.0, 1.3), (320.0, 1.6), (360.0, 1.6)];
    const names = ['Pierna fuerza', 'Hipertrofia tren superior · Bloque A'];
    for (final locale in const [Locale('es'), Locale('en')]) {
      for (final (width, scale) in sizes) {
        for (final name in names) {
          testWidgets(
            'at ${width.toInt()}dp, ${scale}x, ${locale.languageCode}, $name',
            (tester) async {
              await pumpMilestone(
                tester,
                size: Size(width, 640),
                locale: locale,
                textScaler: AndroidNonlinearTextScaler(scale),
                trainingName: name,
              );
              expect(tester.takeException(), isNull);
              final scrollable = find
                  .descendant(
                    of: find.byKey(const Key('training-milestone')),
                    matching: find.byType(Scrollable),
                  )
                  .first;
              for (var i = 0; i < 6; i++) {
                await tester.drag(scrollable, const Offset(0, -200));
                await tester.pump();
                expect(tester.takeException(), isNull);
              }
            },
          );
        }
      }
    }
  });

  // L5-E3a «Ejercicio activo y descanso» (v2): executing (headline, target,
  // load columns, chips, «Ver técnica»), the rest between sets (countdown and
  // «Siguiente» band) and the rest after the last set (new «Después, <next
  // exercise>.» headline and band), with long exercise names, at 320 dp with
  // 1.3x and 1.6x and at 360 dp with 1.6x (Android non-linear scaler), in both
  // languages, scrolled to the end (CC 3); 2.0x scrolling is in
  // active_exercise_l5_e3a_test.dart.
  group('Ejercicio activo does not overflow', () {
    const sizes = [(320.0, 1.3), (320.0, 1.6), (360.0, 1.6)];
    const current = TrainingExerciseEntity(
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
        name: 'Sentadilla búlgara con mancuernas y pausa isométrica abajo',
        muscleGroups: [],
        techniqueText: 'Pie trasero apoyado en el banco.',
      ),
    );
    const next = TrainingExerciseEntity(
      id: 'te-0',
      order: 0,
      sets: 4,
      repsOrDuration: '10-12',
      measureType: ExerciseMeasureType.reps,
      targetValueMin: 10,
      targetValueMax: 12,
      restSeconds: 60,
      exercise: ExerciseEntity(
        id: 'ex-0',
        name: 'Peso muerto rumano a una pierna con mancuerna contralateral',
        muscleGroups: [],
      ),
    );
    const done = [
      {'set_number': 1, 'reps': 8, 'weight_kg': 62.5, 'rir': 2},
      {'set_number': 2, 'reps': 8, 'weight_kg': 62.5, 'rir': 2},
      {'set_number': 3, 'reps': 8, 'weight_kg': 62.5, 'rir': 2},
    ];
    ActiveWorkoutHiveModel seed(String scene) => ActiveWorkoutHiveModel(
      trainingId: activeExerciseTrainingId,
      exerciseId: activeExerciseDraftKey,
      currentSet: scene == 'final rest' ? 3 : 2,
      completedSets: scene == 'final rest' ? 3 : 1,
      restEndsAt: scene == 'executing'
          ? null
          : DateTime.now().add(const Duration(seconds: 90)),
      lastWeightKg: 62.5,
      completedSetData: scene == 'final rest' ? done : done.sublist(0, 1),
    );
    for (final locale in const [Locale('es'), Locale('en')]) {
      for (final (width, scale) in sizes) {
        for (final scene in const ['executing', 'rest', 'final rest']) {
          testWidgets(
            'at ${width.toInt()}dp, ${scale}x, ${locale.languageCode}, $scene',
            (tester) async {
              await pumpActiveExercise(
                tester,
                initialWeightKg: 62.5,
                previous: const [
                  SetPerformance(setNumber: 1, reps: 8, weightKg: 60, rir: 2),
                  SetPerformance(setNumber: 2, reps: 8, weightKg: 60, rir: 2),
                ],
                seed: seed(scene),
                exercise: current,
                trainingExercises: const [next, current],
                width: width,
                height: 640,
                locale: locale,
                textScaler: AndroidNonlinearTextScaler(scale),
              );
              for (var i = 0; i < 4; i++) {
                await tester.pump(const Duration(milliseconds: 150));
              }
              expect(tester.takeException(), isNull);
              final scrollable = find.byType(Scrollable).first;
              for (var i = 0; i < 10; i++) {
                await tester.drag(scrollable, const Offset(0, -300));
                await tester.pump();
                expect(tester.takeException(), isNull);
              }
            },
          );
        }
      }
    }
  });

  // L5-F1 «Fotos de progreso»: the list (two sessions, upload states,
  // «Cargar más») at 320 dp with 1.3x and 1.6x and at 360 dp with 1.6x
  // (Android non-linear scaler), in both languages, scrolled to the end with
  // the pinned «Nueva sesión» footer (CC 3); 2.0x scrolling is in
  // progress_photos_redesign_test.dart.
  group('Fotos de progreso does not overflow', () {
    const sizes = [(320.0, 1.3), (320.0, 1.6), (360.0, 1.6)];
    for (final locale in const [Locale('es'), Locale('en')]) {
      for (final (width, scale) in sizes) {
        testWidgets(
          'at ${width.toInt()}dp, ${scale}x, ${locale.languageCode}',
          (tester) async {
            await pumpPhotosScene(
              tester,
              locale: locale,
              width: width,
              height: 640,
              textScaler: AndroidNonlinearTextScaler(scale),
            );
            expect(tester.takeException(), isNull);
            final scrollable = find
                .descendant(
                  of: find.byKey(const Key('progress-photos-scroll')),
                  matching: find.byType(Scrollable),
                )
                .first;
            for (var i = 0; i < 30; i++) {
              await tester.drag(scrollable, const Offset(0, -250));
              await tester.pump();
              expect(tester.takeException(), isNull);
            }
            expect(
              find.byKey(const Key('progress-photos-new-session')),
              findsOneWidget,
            );
          },
        );
      }
    }
  });

  // L5-E3b (CC 3): the last-set reminder band (on) and its minimal line
  // (off) on the set before the last one, and the video sheet in both states
  // (source; video chosen with a comment), with a long exercise name, at
  // 320 dp with 1.3x and 1.6x and at 360 dp with 1.6x (Android non-linear
  // scaler), in both languages, scrolled to the end.
  group('Última serie y vídeo does not overflow', () {
    const sizes = [(320.0, 1.3), (320.0, 1.6), (360.0, 1.6)];
    const current = TrainingExerciseEntity(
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
        name: 'Sentadilla búlgara con mancuernas y pausa isométrica abajo',
        muscleGroups: [],
      ),
    );
    ActiveWorkoutHiveModel seed(int set) => ActiveWorkoutHiveModel(
      trainingId: activeExerciseTrainingId,
      exerciseId: activeExerciseDraftKey,
      currentSet: set,
      completedSets: set - 1,
      lastWeightKg: 62.5,
      completedSetData: [
        for (var n = 1; n < set; n++)
          {'set_number': n, 'reps': 8, 'weight_kg': 62.5, 'rir': 2},
      ],
    );
    Future<void> frames(WidgetTester tester, [int count = 4]) async {
      for (var i = 0; i < count; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
    }

    Future<void> sweep(WidgetTester tester) async {
      expect(tester.takeException(), isNull);
      for (final scrollable in find.byType(Scrollable).evaluate().toList()) {
        if (!scrollable.mounted) continue;
        for (var i = 0; i < 8; i++) {
          await tester.drag(
            find.byWidget(scrollable.widget),
            const Offset(0, -300),
            warnIfMissed: false,
          );
          await tester.pump();
          expect(tester.takeException(), isNull);
        }
      }
    }

    for (final locale in const [Locale('es'), Locale('en')]) {
      for (final (width, scale) in sizes) {
        for (final scene in const [
          'band on',
          'band last',
          'band typed',
          'band off',
          'video sheet',
          'video chosen',
          'video ready',
        ]) {
          testWidgets(
            'at ${width.toInt()}dp, ${scale}x, ${locale.languageCode}, $scene',
            (tester) async {
              mockVideoPicker(tester, (_) async => '/tmp/serie.mp4');
              final sheet = scene == 'video sheet' || scene == 'video chosen';
              await pumpActiveExercise(
                tester,
                initialWeightKg: 62.5,
                previous: const [
                  SetPerformance(setNumber: 1, reps: 8, weightKg: 60, rir: 2),
                  SetPerformance(setNumber: 2, reps: 8, weightKg: 60, rir: 2),
                  SetPerformance(setNumber: 3, reps: 8, weightKg: 60, rir: 2),
                ],
                // «band last»: the band on the last set itself (r3, D1), with
                // the footer «Grabar serie» / «Subir de galería» /
                // «Registrar sin vídeo»; «video ready»: the card «Vídeo
                // listo» of a video recorded before the set.
                seed: seed(
                  sheet ||
                          scene == 'band last' ||
                          scene == 'band typed' ||
                          scene == 'video ready'
                      ? 3
                      : 2,
                ),
                exercise: current,
                trainingExercises: const [current],
                requiresLastSetVideo: true,
                lastSetVideoReminder: scene != 'band off',
                registerExtra: () =>
                    sl.registerSingleton<FeedbackUploadQueueService>(
                      RecordingVideoQueue(),
                    ),
                width: width,
                height: 640,
                locale: locale,
                textScaler: AndroidNonlinearTextScaler(scale),
              );
              await frames(tester);
              if (scene == 'video ready') {
                await tester.tap(find.byKey(const Key('last-set-record')));
                await frames(tester);
                expect(
                  find.byKey(const Key('last-set-ready-video')),
                  findsOneWidget,
                );
              } else if (!sheet) {
                expect(
                  find.byKey(
                    Key(
                      scene != 'band off'
                          ? 'last-set-video-reminder'
                          : 'last-set-video-reminder-off',
                    ),
                  ),
                  findsOneWidget,
                );
              }
              if (scene == 'band last') {
                final band = find.byKey(const Key('last-set-video-reminder'));
                final l10n = AppLocalizations.of(tester.element(band));
                expect(
                  find.descendant(
                    of: band,
                    matching: find.text(l10n.currentLastSetMessage),
                  ),
                  findsOneWidget,
                );
              }
              if (scene == 'band typed') {
                // «Registrar sin vídeo», then the video sheet cancelled: the
                // band says the set is noted and the chip shows its values.
                await tester.tap(
                  find.byKey(const Key('last-set-register-without-video')),
                );
                await frames(tester, 3);
                await tester.tap(find.byKey(const Key('set-sheet-save')));
                await frames(tester, 6);
                await tester.tap(find.byKey(const Key('last-set-video-cancel')));
                await frames(tester, 6);
                final band = find.byKey(const Key('last-set-video-reminder'));
                final l10n = AppLocalizations.of(tester.element(band));
                expect(
                  find.descendant(
                    of: band,
                    matching: find.text(l10n.typedLastSetVideoMessage),
                  ),
                  findsOneWidget,
                );
              }
              if (sheet) {
                // The set-then-video flow is «Registrar sin vídeo» now.
                await tester.tap(
                  find.byKey(const Key('last-set-register-without-video')),
                );
                await frames(tester, 3);
                await tester.tap(find.byKey(const Key('set-sheet-save')));
                await frames(tester, 6);
                expect(
                  find.byKey(const Key('last-set-video-sheet')),
                  findsOneWidget,
                );
              }
              if (scene == 'video chosen') {
                await tester.tap(find.byKey(const Key('last-set-video-gallery')));
                await frames(tester);
                await tester.enterText(
                  find.byKey(const Key('last-set-video-comment')),
                  'Me ha costado la última repetición, la rodilla se va hacia dentro',
                );
                await frames(tester);
              }
              await sweep(tester);
            },
          );
        }
      }
    }
  });

  // L5-E3c (CC 3): the circuit's last-round reminder band (on) and its
  // minimal line (off), and the shared video sheet in both states (source;
  // video chosen with a comment), with long names, at 320 dp with 1.3x and
  // 1.6x and at 360 dp with 1.6x (Android non-linear scaler), in both
  // languages, scrolled to the end. 2.0x: active_circuit_l5_e3c_test.dart.
  group('Última ronda y vídeo del circuito does not overflow', () {
    const sizes = [(320.0, 1.3), (320.0, 1.6), (360.0, 1.6)];
    final exercises = [
      circuitExercise(
        'a',
        'Press militar con mancuernas sentado en banco inclinado',
        targetRir: 2,
      ),
      circuitExercise('b', 'Zancada alterna con salto y giro'),
    ];
    Future<void> frames(WidgetTester tester, [int count = 4]) async {
      for (var i = 0; i < count; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
    }

    Future<void> sweep(WidgetTester tester) async {
      expect(tester.takeException(), isNull);
      for (final scrollable in find.byType(Scrollable).evaluate().toList()) {
        if (!scrollable.mounted) continue;
        for (var i = 0; i < 8; i++) {
          await tester.drag(
            find.byWidget(scrollable.widget),
            const Offset(0, -300),
            warnIfMissed: false,
          );
          await tester.pump();
          expect(tester.takeException(), isNull);
        }
      }
    }

    for (final locale in const [Locale('es'), Locale('en')]) {
      for (final (width, scale) in sizes) {
        for (final scene in const [
          'band on',
          'band off',
          'video sheet',
          'video chosen',
        ]) {
          testWidgets(
            'at ${width.toInt()}dp, ${scale}x, ${locale.languageCode}, $scene',
            (tester) async {
              mockVideoPicker(tester, (_) async => '/tmp/ronda.mp4');
              final sheet = scene.startsWith('video');
              await pumpCircuit(
                tester,
                exercises: exercises,
                rounds: 1,
                requiresLastSetVideo: true,
                lastSetVideoReminder: scene != 'band off',
                width: width,
                height: 640,
                textScaler: AndroidNonlinearTextScaler(scale),
                locale: locale,
                blockName: 'Circuito metabólico de tren inferior y core',
              );
              await frames(tester);
              if (!sheet) {
                expect(
                  find.byKey(
                    Key(
                      scene == 'band on'
                          ? 'last-set-video-reminder'
                          : 'last-set-video-reminder-off',
                    ),
                  ),
                  findsOneWidget,
                );
              }
              if (sheet) {
                await tester.tap(
                  find.byKey(const ValueKey('circuit-executing-footer')),
                );
                await frames(tester, 3);
                await tester.ensureVisible(
                  find.byKey(const Key('set-sheet-save')),
                );
                await tester.tap(find.byKey(const Key('set-sheet-save')));
                await frames(tester, 6);
                expect(
                  find.byKey(const Key('last-set-video-sheet')),
                  findsOneWidget,
                );
              }
              if (scene == 'video chosen') {
                await tester.tap(find.byKey(const Key('last-set-video-gallery')));
                await frames(tester);
                await tester.enterText(
                  find.byKey(const Key('last-set-video-comment')),
                  'Me ha costado la última repetición, la espalda se arquea',
                );
                await frames(tester);
              }
              await sweep(tester);
            },
          );
        }
      }
    }
  });

  // L5-E3d: «Vídeo preparado» with the first frame and the longest duration
  // format (h:mm:ss) after a long set label.
  group('Vídeo preparado con miniatura y duración does not overflow', () {
    for (final locale in const [Locale('es'), Locale('en')]) {
      for (final (width, scale) in const [
        (320.0, 1.3),
        (320.0, 1.6),
        (360.0, 1.6),
      ]) {
        testWidgets(
          'at ${width.toInt()}dp, ${scale}x, ${locale.languageCode}',
          (tester) async {
            final factory = FakePreviewFactory(
              duration: const Duration(hours: 1, minutes: 2, seconds: 3),
            );
            await pumpLastSetVideoSheet(
              tester,
              factory: factory,
              locale: locale,
              size: Size(width, 640),
              textScaler: AndroidNonlinearTextScaler(scale),
              setLabel: locale.languageCode == 'es'
                  ? 'Serie 12 · 12 × 102,5 kg · RIR 2 · 45 s'
                  : 'Set 12 · 12 × 102.5 kg · RIR 2 · 45 s',
            );
            await tester.pumpAndSettle();
            expect(find.byKey(const Key('fake-video-frame')), findsOneWidget);
            expect(
              find.textContaining('1:02:03', findRichText: true),
              findsOneWidget,
            );
            expect(tester.takeException(), isNull);
            final scrollable = find.descendant(
              of: find.byKey(const Key('last-set-video-sheet')),
              matching: find.byType(Scrollable),
            );
            for (var i = 0; i < 4; i++) {
              await tester.drag(
                scrollable.first,
                const Offset(0, -300),
                warnIfMissed: false,
              );
              await tester.pump();
              expect(tester.takeException(), isNull);
            }
          },
        );
      }
    }
  });

  group('MetricsFormPage does not overflow', () {
    // Real DM Sans face: the default test font (Ahem) fakes widths.
    setUpAll(() async {
      final loader = FontLoader(AppTheme.bodyFontFamily);
      var loaded = 0;
      for (final file in Directory('assets/fonts').listSync().whereType<File>()) {
        final name = file.uri.pathSegments.last;
        if (name.startsWith('dm-sans-') && name.endsWith('.ttf')) {
          loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
          loaded++;
        }
      }
      expect(loaded, greaterThan(0), reason: 'no dm-sans-*.ttf font found');
      await loader.load();
    });
    setUp(sl.reset);
    tearDown(sl.reset);

    // Scrolls the whole form in steps (off-screen content is not laid out
    // until reached) and checks for layout exceptions after every step.
    Future<void> sweep(WidgetTester tester, String label) async {
      final scrollable = find.byType(Scrollable).first;
      final position = tester.state<ScrollableState>(scrollable).position;
      await tester.drag(scrollable, const Offset(0, 100000));
      await tester.pump();
      expect(position.pixels, position.minScrollExtent, reason: label);
      var steps = 0;
      while (position.pixels < position.maxScrollExtent) {
        await tester.drag(scrollable, const Offset(0, -250));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$label step $steps');
        expect(++steps, lessThan(200), reason: '$label never reaches the end');
      }
      expect(position.pixels, position.maxScrollExtent, reason: label);
      expect(steps, greaterThan(0), reason: '$label is not scrollable');
    }

    // L5-E9b (CC 3): 320 dp at 1.3x and 1.6x and 360 dp at 1.6x, with the
    // linear scaler and the Android 14+ nonlinear one, and 2.0x reachable by
    // scrolling.
    const cases = [
      (320.0, 1.3, false),
      (320.0, 1.3, true),
      (320.0, 1.6, false),
      (320.0, 1.6, true),
      (360.0, 1.6, false),
      (360.0, 1.6, true),
      (320.0, 2.0, false),
    ];
    for (final locale in const ['es', 'en']) {
      for (final unit in UnitSystem.values) {
        for (final (width, scale, nonlinear) in cases) {
          final scaler = nonlinear ? 'android' : 'linear';
          testWidgets('$locale ${unit.name} ${width.toInt()}dp x$scale $scaler '
              'full form', (tester) async {
            await _pumpMetricsForm(
              tester,
              locale: Locale(locale),
              width: width,
              scale: scale,
              unitSystem: unit,
              nonlinear: nonlinear,
            );
            final l10n = AppLocalizations.of(tester.element(find.byType(MetricsFormPage)));
            expect(find.byType(MetricsFormPage), findsOneWidget);
            expect(tester.takeException(), isNull);
            // List mode of the measurements.
            await sweep(tester, 'list');
            expect(find.text(l10n.saveMetricsButton.toUpperCase()), findsOneWidget);
            // Body-map mode, front and back views. At 2.0x the measure list
            // (L6-D2) is tall enough for the toggle to leave the built
            // range at the end of the sweep: scroll back up to it first.
            await tester.scrollUntilVisible(
              find.text(l10n.bodyViewToggle),
              -250,
              scrollable: find.byType(Scrollable).first,
            );
            await tester.ensureVisible(find.text(l10n.bodyViewToggle));
            await tester.pump();
            await tester.tap(find.text(l10n.bodyViewToggle));
            await tester.pump();
            expect(tester.takeException(), isNull);
            await sweep(tester, 'body map front');
            final back = find.text(l10n.backViewLabel);
            expect(back, findsOneWidget);
            await tester.ensureVisible(back);
            await tester.pump();
            await tester.tap(back);
            await tester.pump();
            expect(tester.takeException(), isNull);
            await sweep(tester, 'body map back');
            expect(find.text(l10n.saveMetricsButton.toUpperCase()), findsOneWidget);
          });
        }
      }
    }
  });

  // L5-E8 «Lista de la compra»: «Elige tus alternativas» and the list with
  // its marks at 320 dp with 1.3x and 1.6x and at 360 dp with 1.6x (Android
  // non-linear scaler), in both languages, scrolled to the end with the
  // pinned action (CC 3); 2.0x scrolling is in shopping_list_redesign_test.
  group('Lista de la compra does not overflow', () {
    const sizes = [(320.0, 1.3), (320.0, 1.6), (360.0, 1.6)];
    for (final locale in const [Locale('es'), Locale('en')]) {
      for (final (width, scale) in sizes) {
        for (final setup in [true, false]) {
          testWidgets(
            '${setup ? 'choice' : 'list'} at ${width.toInt()}dp, ${scale}x, '
            '${locale.languageCode}',
            (tester) async {
              final pump = setup
                  ? pumpShoppingSetupScene
                  : pumpShoppingListScene;
              await pump(
                tester,
                locale: locale,
                width: width,
                height: 640,
                textScaler: AndroidNonlinearTextScaler(scale),
              );
              expect(tester.takeException(), isNull);
              final scrollable = find.byType(Scrollable).first;
              for (var i = 0; i < 20; i++) {
                await tester.drag(scrollable, const Offset(0, -250));
                await tester.pump();
                expect(tester.takeException(), isNull);
              }
              expect(
                find.byKey(
                  Key(setup ? 'shopping-list-generate' : 'shopping-list-share'),
                ),
                findsOneWidget,
              );
            },
          );
        }
      }
    }
  });
}
