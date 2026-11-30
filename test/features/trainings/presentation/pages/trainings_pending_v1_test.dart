// Entrenar with pending sessions, variant V1 (sketch m-entrenar-203): the
// overline in the pending colour, a title without the repeated date, the
// «Finalizar» link plus a «⋯» menu with «Descartar sesión», the discard notice
// outside the capped box and the footer as the only «continue» of its session.
import 'dart:async';

import 'package:exom_app/core/models/training_execution_discard.dart';
import 'package:exom_app/core/services/offline_sync_service.dart';
import 'package:exom_app/core/theme/app_theme.dart';
import 'package:exom_app/core/theme/exom_icons.dart';
import 'package:exom_app/core/widgets/exom_inline_message.dart';
import 'package:exom_app/core/widgets/exom_kicker.dart';
import 'package:exom_app/core/widgets/exom_pinned_footer.dart';
import 'package:exom_app/features/trainings/presentation/widgets/pending_training_executions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../core/widgets/android_nonlinear_text_scaler.dart';
import 'trainings_redesign_fixture.dart';

const _first = '8f3c2a71-5d94-4be0-a6c1-0e7b92d4f358';

List<Map<String, dynamic>> _sessions(int count, {String? name}) => [
  for (var i = 0; i < count; i++)
    {
      ...scenePending().single,
      'id': i == 0 ? _first : 'second-session-$i',
      'assignment_date': '2026-10-${13 - i}',
      'training_name': ?name,
    },
];

/// Discard service double: the inspection and the discard outcome are set by
/// each test; a discard that ends `discarded` removes the session from
/// [storage], as the real one does.
class _Sync extends Fake implements OfflineSyncService {
  _Sync(this.storage);

  final SceneStorage storage;
  var inspection = TrainingExecutionDiscardReason.eligible;
  var outcome = TrainingExecutionDiscardReason.discarded;
  final discarded = <TrainingExecutionDiscardRequest>[];

  @override
  Stream<void> get changes => const Stream<void>.empty();

  @override
  TrainingExecutionDiscardResult inspectTrainingExecutionDiscard(
    TrainingExecutionDiscardRequest request,
  ) => TrainingExecutionDiscardResult(inspection);

  @override
  Future<TrainingExecutionDiscardResult> discardTrainingExecution(
    TrainingExecutionDiscardRequest request,
  ) async {
    discarded.add(request);
    if (outcome == TrainingExecutionDiscardReason.discarded) {
      storage.pending.removeWhere((e) => e['id'] == request.executionId);
    }
    return TrainingExecutionDiscardResult(outcome);
  }
}

Finder get _box => find.descendant(
  of: find.byType(Scrollbar).first,
  matching: find.byType(Scrollable),
);

Future<void> _openMenu(WidgetTester tester, String id) async {
  final more = find.byKey(Key('pending-more-$id'));
  await tester.ensureVisible(more);
  await tester.pumpAndSettle();
  await tester.tap(more);
  await tester.pumpAndSettle();
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('overline: pending colour, clock icon, singular and plural '
        '(${brightness.name})', (tester) async {
      await pumpTrainingsScene(
        tester,
        state: sceneLoaded(),
        storage: SceneStorage(_sessions(1)),
        brightness: brightness,
      );
      final warning = tester
          .element(find.byType(PendingTrainingExecutions))
          .exomSemantic
          .warning;
      final kicker = tester.widget<ExomKicker>(find.byType(ExomKicker).first);
      expect(kicker.text, 'Pendiente de finalizar');
      expect(kicker.icon, ExomIcons.time);
      expect(kicker.color, warning);
      expect(find.text('PENDIENTE DE FINALIZAR'), findsOneWidget);
      // No status line repeats it on a finalizable session.
      expect(find.text('Pendiente de finalizar'), findsNothing);

      await pumpTrainingsScene(
        tester,
        state: sceneLoaded(),
        storage: SceneStorage(_sessions(2)),
        brightness: brightness,
      );
      expect(find.text('2 PENDIENTES DE FINALIZAR'), findsOneWidget);
    });
  }

  testWidgets('row title is only the name; the date is not repeated', (
    tester,
  ) async {
    await pumpTrainingsScene(
      tester,
      state: sceneLoaded(),
      storage: SceneStorage(_sessions(1, name: 'Pierna | Semana 1 | Fuerza')),
    );
    final inBox = find.byType(PendingTrainingExecutions);
    expect(
      find.descendant(
        of: inBox,
        matching: find.text('Pierna | Semana 1 | Fuerza'),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('13 de octubre'), findsNothing);
    expect(find.descendant(of: inBox, matching: find.text('13')), findsOneWidget);
    // The long date stays for assistive technology.
    expect(
      find.bySemanticsLabel(
        RegExp('Pierna \\| Semana 1 \\| Fuerza, .*13 de octubre de 2026'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('«Continuar entrenando» is hidden only on the footer session', (
    tester,
  ) async {
    await pumpTrainingsScene(
      tester,
      state: sceneLoaded(),
      storage: SceneStorage(_sessions(3)),
    );
    expect(find.byKey(const Key('pending-footer-continue')), findsOneWidget);
    expect(find.byKey(const Key('pending-continue-$_first')), findsNothing);
    expect(find.byKey(const Key('pending-finalize-$_first')), findsOneWidget);
    expect(
      find.byKey(const Key('pending-continue-second-session-1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('pending-continue-second-session-2')),
      findsOneWidget,
    );
  });

  testWidgets('pending-sync and conflict rows offer only «⋯», no overline', (
    tester,
  ) async {
    await pumpTrainingsScene(
      tester,
      state: sceneLoaded(),
      storage: SceneStorage([
        for (final (i, status) in ['pending-sync', 'conflict'].indexed)
          {..._sessions(2)[i], 'status': status},
      ]),
    );
    expect(
      find.descendant(
        of: find.byType(PendingTrainingExecutions),
        matching: find.byType(ExomKicker),
      ),
      findsNothing,
    );
    expect(find.byKey(const Key('pending-footer-continue')), findsNothing);
    expect(find.textContaining('PENDIENTE'), findsNothing);
    for (final id in [_first, 'second-session-1']) {
      expect(find.byKey(Key('pending-more-$id')), findsOneWidget);
      expect(find.byKey(Key('pending-finalize-$id')), findsNothing);
      expect(find.byKey(Key('pending-continue-$id')), findsNothing);
    }
    expect(find.text('Pendiente de sincronización'), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    testWidgets('«⋯» opens the sheet and «Descartar sesión» asks the usual '
        'confirmation (${brightness.name})', (tester) async {
      final storage = SceneStorage(_sessions(1));
      final sync = _Sync(storage);
      await pumpTrainingsScene(
        tester,
        state: sceneLoaded(),
        storage: storage,
        sync: sync,
        brightness: brightness,
      );
      expect(find.byKey(const Key('pending-discard-$_first')), findsNothing);
      await _openMenu(tester, _first);
      final item = find.byKey(const Key('pending-discard-$_first'));
      expect(item, findsOneWidget);
      expect(find.text('Cancelar'), findsOneWidget);
      final palette = tester
          .element(item)
          .exomPalette;
      expect(tester.widget<Text>(item).style?.color, palette.error);
      // Cancel closes without a dialog or a discard.
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(item, findsNothing);
      expect(find.byType(AlertDialog), findsNothing);

      await _openMenu(tester, _first);
      await tester.tap(find.byKey(const Key('pending-discard-$_first')));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.textContaining('ID de sesión: $_first'), findsOneWidget);
      expect(sync.discarded, isEmpty);
      await tester.tap(find.byKey(const Key('pending-discard-confirm')));
      await tester.pumpAndSettle();
      expect(sync.discarded.single.executionId, _first);
    });
  }

  testWidgets('the result notice is outside the box, closable and does not '
      'count for its height', (tester) async {
    final storage = SceneStorage(_sessions(2));
    final sync = _Sync(storage)
      ..inspection = TrainingExecutionDiscardReason.inFlight;
    await pumpTrainingsScene(
      tester,
      state: sceneLoaded(),
      storage: storage,
      sync: sync,
      textScale: 1.3,
    );
    final before = tester.getRect(_box);
    await _openMenu(tester, _first);
    await tester.tap(find.byKey(const Key('pending-discard-$_first')));
    await tester.pumpAndSettle();
    final notice = find.byKey(const Key('pending-discard-result'));
    expect(notice, findsOneWidget);
    expect(
      find.descendant(of: find.byType(Scrollbar), matching: notice),
      findsNothing,
      reason: 'the notice is not inside the capped box',
    );
    final after = tester.getRect(_box);
    expect(after.height, before.height, reason: 'the cap ignores the notice');
    expect(tester.getRect(notice).bottom, lessThanOrEqualTo(after.top + 0.5));
    // Another discard replaces it.
    sync.inspection = TrainingExecutionDiscardReason.unknownOwnership;
    final firstText = tester.widget<ExomInlineMessage>(notice).title;
    await _openMenu(tester, 'second-session-1');
    await tester.tap(find.byKey(const Key('pending-discard-second-session-1')));
    await tester.pumpAndSettle();
    expect(tester.widget<ExomInlineMessage>(notice).title, isNot(firstText));
    // The cross closes it.
    await tester.tap(find.byKey(const Key('pending-discard-result-close')));
    await tester.pumpAndSettle();
    expect(notice, findsNothing);
    expect(storage.pending, hasLength(2));
  });

  testWidgets('discarding the last session leaves the notice, no box and no '
      'footer', (tester) async {
    final storage = SceneStorage(_sessions(1));
    final sync = _Sync(storage);
    await pumpTrainingsScene(
      tester,
      state: sceneLoaded(),
      storage: storage,
      sync: sync,
    );
    await _openMenu(tester, _first);
    await tester.tap(find.byKey(const Key('pending-discard-$_first')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pending-discard-confirm')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pending-discard-result')), findsOneWidget);
    expect(find.text('Sesión descartada.'), findsOneWidget);
    expect(find.byType(PendingTrainingExecutions), findsNothing);
    expect(find.byKey(const Key('pending-footer-continue')), findsNothing);
    await tester.tap(find.byKey(const Key('pending-discard-result-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pending-discard-result')), findsNothing);
  });

  testWidgets('«⋯» and the links are disabled while a discard runs', (
    tester,
  ) async {
    final storage = SceneStorage(_sessions(2));
    final gate = Completer<TrainingExecutionDiscardResult>();
    final sync = _GatedSync(storage, gate);
    await pumpTrainingsScene(
      tester,
      state: sceneLoaded(),
      storage: storage,
      sync: sync,
    );
    await _openMenu(tester, _first);
    await tester.tap(find.byKey(const Key('pending-discard-$_first')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pending-discard-confirm')));
    await tester.pumpAndSettle();
    for (final id in [_first, 'second-session-1']) {
      expect(
        tester.widget<IconButton>(find.byKey(Key('pending-more-$id'))).onPressed,
        isNull,
        reason: id,
      );
    }
    gate.complete(
      const TrainingExecutionDiscardResult(
        TrainingExecutionDiscardReason.inFlight,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<IconButton>(find.byKey(const Key('pending-more-$_first'))).onPressed,
      isNotNull,
    );
  });

  testWidgets('every tap area is at least 48 x 48 and larger than its visible '
      'glyph', (tester) async {
    final storage = SceneStorage(_sessions(2));
    final sync = _Sync(storage)
      ..inspection = TrainingExecutionDiscardReason.inFlight;
    await pumpTrainingsScene(
      tester,
      state: sceneLoaded(),
      storage: storage,
      sync: sync,
    );
    for (final key in [
      'pending-more-$_first',
      'pending-finalize-$_first',
      'pending-continue-second-session-1',
      'pending-footer-continue',
    ]) {
      final size = tester.getSize(find.byKey(Key(key)));
      expect(size.width, greaterThanOrEqualTo(48), reason: key);
      expect(size.height, greaterThanOrEqualTo(48), reason: key);
    }
    final glyph = tester.getSize(
      find.descendant(
        of: find.byKey(const Key('pending-more-$_first')),
        matching: find.byType(Icon),
      ),
    );
    expect(glyph.width, lessThan(48));
    await _openMenu(tester, _first);
    final item = tester.getSize(find.byKey(const Key('pending-discard-$_first')));
    expect(item.height, greaterThan(0));
    final entry = tester.getSize(find.byKey(const Key('exom-index-entry')));
    expect(entry.height, greaterThanOrEqualTo(48));
    await tester.tap(find.byKey(const Key('pending-discard-$_first')));
    await tester.pumpAndSettle();
    final close = tester.getSize(
      find.byKey(const Key('pending-discard-result-close')),
    );
    expect(close.width, greaterThanOrEqualTo(48));
    expect(close.height, greaterThanOrEqualTo(48));
  });

  for (final size in [const Size(412, 915), const Size(360, 800)]) {
    testWidgets('text at 160 % does not overflow or ellipsize '
        '(${size.width.toInt()}x${size.height.toInt()})', (tester) async {
      const name = 'Carlos | Semana 1 | Full body y readaptación B';
      final storage = SceneStorage(_sessions(2, name: name));
      final sync = _Sync(storage)
        ..inspection = TrainingExecutionDiscardReason.inFlight;
      await pumpTrainingsScene(
        tester,
        state: sceneLoaded(),
        storage: storage,
        sync: sync,
        width: size.width,
        height: size.height,
        textScaler: const AndroidNonlinearTextScaler(1.6),
      );
      await _openMenu(tester, _first);
      await tester.tap(find.byKey(const Key('pending-discard-$_first')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // The first session shows in full, up to its «⋯».
      final box = tester.getRect(_box);
      expect(
        tester.getRect(find.byKey(const Key('pending-more-$_first'))).bottom,
        lessThanOrEqualTo(box.bottom + 0.5),
      );
      final title = tester.widget<Text>(
        find
            .descendant(
              of: find.byType(PendingTrainingExecutions),
              matching: find.text(name),
            )
            .first,
      );
      expect(title.maxLines, isNull);
      expect(title.overflow, isNull);
      expect(box.height, lessThanOrEqualTo(size.height * .75 + 0.5));
    });
  }

  testWidgets('two sessions: the box keeps its cap and scrolls', (tester) async {
    await pumpTrainingsScene(
      tester,
      state: sceneLoaded(),
      storage: SceneStorage(_sessions(2, name: 'Carlos | Semana 1 | Full body y readaptación B')),
      textScaler: const AndroidNonlinearTextScaler(1.3),
    );
    final box = tester.getRect(_box);
    final position = tester.state<ScrollableState>(_box).position;
    expect(position.maxScrollExtent, greaterThan(0));
    expect(box.height, closeTo(844 * .3, 0.5));
    expect(
      tester.widget<Scrollbar>(find.byType(Scrollbar).first).thumbVisibility,
      isTrue,
    );
    // The first session shows whole above the cap.
    expect(
      tester.getRect(find.byKey(const Key('pending-more-$_first'))).bottom,
      lessThanOrEqualTo(box.bottom + 0.5),
    );
  });

  testWidgets('the footer keeps 8 dp of vertical padding', (tester) async {
    await pumpTrainingsScene(
      tester,
      state: sceneLoaded(),
      storage: SceneStorage(_sessions(1)),
    );
    final button = tester.getRect(find.byKey(const Key('pending-footer-continue')));
    final footer = tester.getRect(find.byType(ExomPinnedFooter));
    // 8 above and below (it was 12), with or without the 1 dp top rule.
    expect(footer.height - button.height, closeTo(16.5, 1));
  });
}

class _GatedSync extends _Sync {
  _GatedSync(super.storage, this.gate);

  final Completer<TrainingExecutionDiscardResult> gate;

  @override
  Future<TrainingExecutionDiscardResult> discardTrainingExecution(
    TrainingExecutionDiscardRequest request,
  ) => gate.future;
}
