import 'package:exom_app/core/storage/local_storage.dart';
import 'package:exom_app/core/models/training_execution_discard.dart';
import 'package:exom_app/features/trainings/presentation/widgets/pending_training_executions.dart';
import 'package:exom_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class PendingStorage extends LocalStorage {
  String owner = 'owner-A';
  String stamp = 'owner-A:1';
  final entries = <Map<String, dynamic>>[
    {'id': 'full-session-123456789', 'training_id': 'strength',
      'training_name': 'Fuerza', 'assignment_date': '2026-09-05', 'status': 'conflict'},
    {'id': 'other-session', 'training_id': 'strength',
      'training_name': 'Fuerza', 'assignment_date': '2026-09-05', 'status': 'pending-sync'},
  ];
  @override
  String? get ownerId => owner;
  @override
  String? get sessionStamp => stamp;
  @override
  List<Map<String, dynamic>> getPendingTrainingExecutions() => entries;

  /// Tombstones written in this owner's namespace (the discard commit).
  final discardedIds = <String>{};
  @override
  bool isTrainingExecutionDiscarded(String? id) => discardedIds.contains(id);
}

class DiscardHarness {
  final storage = PendingStorage();
  final inspected = <TrainingExecutionDiscardRequest>[];
  final discarded = <TrainingExecutionDiscardRequest>[];
  TrainingExecutionDiscardReason inspection = TrainingExecutionDiscardReason.eligible;
  TrainingExecutionDiscardImpact? impact;
  double textScale = 1.0;

  /// Applied by the fake discard before it answers: lets a test simulate a
  /// commit that was written although the command reports a failure.
  void Function()? onDiscard;
  TrainingExecutionDiscardReason outcome = TrainingExecutionDiscardReason.discarded;

  Widget app({Brightness brightness = Brightness.light}) => MaterialApp(
    theme: ThemeData(brightness: brightness),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    locale: const Locale('es'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: PendingTrainingExecutions(
      storage: storage,
      onSelect: (_, _) {},
      inspectDiscard: (request) {
        inspected.add(request);
        return TrainingExecutionDiscardResult(inspection, impact: impact);
      },
      discard: (request) async {
        discarded.add(request);
        onDiscard?.call();
        if (outcome == TrainingExecutionDiscardReason.discarded) {
          storage.entries.removeWhere((entry) => entry['id'] == request.executionId);
        }
        return TrainingExecutionDiscardResult(outcome);
      },
    ))),
  );
}

/// «⋯» of the session, then «Descartar sesión» in the sheet: opens the dialog.
Future<void> openDialog(WidgetTester tester, {String id = 'full-session-123456789'}) async {
  await tester.tap(find.byKey(Key('pending-more-$id')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('pending-discard-$id')));
  await tester.pumpAndSettle();
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('confirmation identifies exact session; cancel does nothing ($brightness)', (tester) async {
      final h = DiscardHarness();
      await tester.pumpWidget(h.app(brightness: brightness));
      await tester.pumpAndSettle();
      expect(h.inspected, isEmpty, reason: 'render does not inspect, sync or discard');
      await openDialog(tester);
      expect(find.text('Entrenamiento: Fuerza\nFecha: 2026-09-05\nID de sesión: full-session-123456789'), findsOneWidget);
      expect(find.text('¿Descartar la sesión del 5 sept?'), findsOneWidget);
      expect(find.textContaining('nada pendiente de enviar'), findsOneWidget);
      expect(find.text('No se puede deshacer.'), findsOneWidget);
      expect(h.discarded, isEmpty);
      await tester.tap(find.byKey(const Key('pending-discard-cancel')));
      await tester.pumpAndSettle();
      expect(h.discarded, isEmpty);
      expect(h.storage.entries, hasLength(2));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('confirmation submits captured identity and only target disappears', (tester) async {
    final h = DiscardHarness();
    await tester.pumpWidget(h.app());
    await tester.pumpAndSettle();
    await openDialog(tester);
    h.storage.entries.first['training_id'] = 'mutated-after-inspection';
    await tester.tap(find.byKey(const Key('pending-discard-confirm')));
    await tester.pumpAndSettle();
    final request = h.discarded.single;
    expect(request.confirmedFingerprint, isNull, reason: 'no impact, no fingerprint');
    expect((request.ownerId, request.sessionStamp, request.executionId, request.trainingId, request.date),
      ('owner-A', 'owner-A:1', 'full-session-123456789', 'strength', '2026-09-05'));
    expect(find.byKey(const Key('pending-more-full-session-123456789')), findsNothing);
    expect(find.byKey(const Key('pending-more-other-session')), findsOneWidget);
    expect(find.text('Sesión descartada.'), findsOneWidget);
  });

  for (final reason in [TrainingExecutionDiscardReason.inFlight,
      TrainingExecutionDiscardReason.unsentDependencies,
      TrainingExecutionDiscardReason.unknownOwnership,
      TrainingExecutionDiscardReason.confirmed]) {
    testWidgets('typed inspection refuses $reason without confirmation or mutation', (tester) async {
      final h = DiscardHarness()..inspection = reason;
      await tester.pumpWidget(h.app());
      await tester.pumpAndSettle();
      await openDialog(tester);
      expect(find.byType(AlertDialog), findsNothing);
      // Each refusal has its own text (see `reasonTexts`); the in-flight one
      // no longer starts with «No se puede descartar».
      expect(find.byKey(const Key('pending-discard-result')), findsOneWidget);
      expect(find.text('Sesión descartada.'), findsNothing);
      expect(h.discarded, isEmpty);
      expect(h.storage.entries, hasLength(2));
    });
  }

  for (final switchOwner in [true, false]) {
    testWidgets('account/session change during confirmation fails safely ($switchOwner)', (tester) async {
      final h = DiscardHarness();
      await tester.pumpWidget(h.app());
      await tester.pumpAndSettle();
      await openDialog(tester);
      if (switchOwner) h.storage.owner = 'owner-B';
      h.storage.stamp = 'new-generation';
      await tester.tap(find.byKey(const Key('pending-discard-confirm')));
      await tester.pumpAndSettle();
      expect(h.discarded, isEmpty);
      expect(find.textContaining('ha cambiado la cuenta o la sesión'), findsOneWidget);
      expect(h.storage.entries, hasLength(2));
    });
  }

  for (final reason in [TrainingExecutionDiscardReason.identityMismatch,
      TrainingExecutionDiscardReason.inFlight,
      TrainingExecutionDiscardReason.unsentDependencies,
      TrainingExecutionDiscardReason.staleSession,
      TrainingExecutionDiscardReason.storageFailure]) {
    testWidgets('command recheck race $reason shows message and retains both cards', (tester) async {
      final h = DiscardHarness()..outcome = reason;
      await tester.pumpWidget(h.app());
      await tester.pumpAndSettle();
      await openDialog(tester);
      await tester.tap(find.byKey(const Key('pending-discard-confirm')));
      await tester.pumpAndSettle();
      expect(h.discarded, hasLength(1));
      expect(h.discarded.single.executionId, h.inspected.single.executionId);
      expect(find.byKey(const Key('pending-discard-result')), findsOneWidget);
      expect(find.byKey(const Key('pending-more-full-session-123456789')), findsOneWidget);
      expect(find.byKey(const Key('pending-more-other-session')), findsOneWidget);
      expect(find.textContaining('Exception'), findsNothing);
    });
  }

  const impact = TrainingExecutionDiscardImpact(
    fingerprint: 'fp-1',
    exerciseCount: 2,
    setCount: 5,
    evidenceCount: 1,
    evidenceByMediaType: {'VIDEO': 1},
    includesCompletion: true,
  );

  testWidgets('dialog lists the impact with plurals and confirms with its fingerprint', (tester) async {
    final h = DiscardHarness()..impact = impact;
    await tester.pumpWidget(h.app());
    await tester.pumpAndSettle();
    await openDialog(tester);
    expect(find.text('Se borrarán de este móvil sin enviarse:'), findsOneWidget);
    expect(find.text('2 ejercicios (5 series)'), findsOneWidget);
    expect(find.text('1 evidencia en vídeo'), findsOneWidget);
    expect(find.textContaining('cierre pendiente'), findsOneWidget);
    expect(find.text('Lo que ya se haya enviado se queda en tu historial.'), findsOneWidget);
    expect(find.text('No se puede deshacer.'), findsOneWidget);
    expect(find.text('Descartar y borrar'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pending-discard-confirm')));
    await tester.pumpAndSettle();
    expect(h.discarded.single.confirmedFingerprint, 'fp-1');
    expect(find.text('Sesión descartada.'), findsOneWidget);
  });

  // Sends that ended without a definitive answer are deleted too and told
  // apart: if they arrived they stay in the history.
  for (final (count, text) in [
    (1, '1 envío puede haber llegado ya al servidor; si llegó, se queda en tu historial.'),
    (3, '3 envíos pueden haber llegado ya al servidor; si llegaron, se quedan en tu historial.'),
  ]) {
    testWidgets('possibly sent line with $count, fingerprint confirmed', (tester) async {
      final h = DiscardHarness()
        ..impact = TrainingExecutionDiscardImpact(
          fingerprint: 'fp-possibly',
          exerciseCount: 1,
          setCount: 2,
          progressActionCount: 2,
          possiblySentCount: count,
        );
      await tester.pumpWidget(h.app());
      await tester.pumpAndSettle();
      await openDialog(tester);
      expect(find.text(text), findsOneWidget);
      expect(find.text('Se borrarán de este móvil:'), findsOneWidget);
      expect(find.text('Se borrarán de este móvil sin enviarse:'), findsNothing);
      expect(find.text('1 ejercicio (2 series)'), findsOneWidget);
      expect(find.text('Descartar y borrar'), findsOneWidget);
      await tester.tap(find.byKey(const Key('pending-discard-confirm')));
      await tester.pumpAndSettle();
      expect(h.discarded.single.confirmedFingerprint, 'fp-possibly');
    });
  }

  testWidgets('no possibly sent line when nothing is ambiguous', (tester) async {
    final h = DiscardHarness()..impact = impact;
    await tester.pumpWidget(h.app());
    await tester.pumpAndSettle();
    await openDialog(tester);
    expect(find.textContaining('pueden haber llegado'), findsNothing);
    expect(find.textContaining('puede haber llegado'), findsNothing);
  });

  testWidgets('English plural of the possibly sent line', (tester) async {
    final h = DiscardHarness()
      ..impact = const TrainingExecutionDiscardImpact(
        fingerprint: 'fp-en', progressActionCount: 2, possiblySentCount: 2);
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(builder: (context) => Text(
        AppLocalizations.of(context).trainingDiscardPossiblySent(2))),
    ));
    expect(find.text('2 sends may have already reached the server; if they did, they stay in your history.'),
      findsOneWidget);
    expect(h.impact!.isEmpty, isFalse);
  });

  testWidgets('singular counts and photos', (tester) async {
    final h = DiscardHarness()
      ..impact = const TrainingExecutionDiscardImpact(
        fingerprint: 'fp-2',
        exerciseCount: 1,
        setCount: 1,
        evidenceCount: 2,
        evidenceByMediaType: {'PHOTO': 2},
      );
    await tester.pumpWidget(h.app());
    await tester.pumpAndSettle();
    await openDialog(tester);
    expect(find.text('1 ejercicio (1 serie)'), findsOneWidget);
    expect(find.text('2 fotos'), findsOneWidget);
    expect(find.textContaining('cierre pendiente'), findsNothing);
  });

  testWidgets('mixed or unknown media falls back to generic evidence', (tester) async {
    final h = DiscardHarness()
      ..impact = const TrainingExecutionDiscardImpact(
        fingerprint: 'fp-3',
        evidenceCount: 3,
        evidenceByMediaType: {'VIDEO': 1, 'PHOTO': 2},
      );
    await tester.pumpWidget(h.app());
    await tester.pumpAndSettle();
    await openDialog(tester);
    expect(find.text('3 evidencias'), findsOneWidget);
  });

  testWidgets('empty impact: no bullets, plain confirm, fingerprint still passed', (tester) async {
    final h = DiscardHarness()
      ..impact = const TrainingExecutionDiscardImpact(fingerprint: 'fp-empty');
    await tester.pumpWidget(h.app());
    await tester.pumpAndSettle();
    await openDialog(tester);
    expect(find.text('Se borrarán de este móvil sin enviarse:'), findsNothing);
    expect(find.text('Lo que ya se haya enviado se queda en tu historial.'), findsNothing);
    expect(find.text('No se puede deshacer.'), findsOneWidget);
    expect(find.text('Descartar'), findsOneWidget);
    expect(find.text('Descartar y borrar'), findsNothing);
    await tester.tap(find.byKey(const Key('pending-discard-confirm')));
    await tester.pumpAndSettle();
    expect(h.discarded.single.confirmedFingerprint, 'fp-empty');
  });

  testWidgets('Cancel has initial focus and both buttons are at least 48 dp', (tester) async {
    final h = DiscardHarness()..impact = impact;
    await tester.pumpWidget(h.app());
    await tester.pumpAndSettle();
    await openDialog(tester);
    final cancel = tester.widget<TextButton>(find.byKey(const Key('pending-discard-cancel')));
    expect(cancel.autofocus, isTrue);
    for (final key in const ['pending-discard-cancel', 'pending-discard-confirm']) {
      final size = tester.getSize(find.byKey(Key(key)));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(size.width, greaterThanOrEqualTo(48));
    }
  });

  for (final scheme in Brightness.values) {
    testWidgets('dialog at 1.6x text scale does not overflow ($scheme)', (tester) async {
      tester.view.physicalSize = const Size(360 * 3, 640 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final h = DiscardHarness()
        ..impact = impact
        ..textScale = 1.6;
      await tester.pumpWidget(h.app(brightness: scheme));
      await tester.pumpAndSettle();
      await openDialog(tester);
      expect(find.byKey(const Key('pending-discard-confirm')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  const reasonTexts = {
    TrainingExecutionDiscardReason.changedSinceConfirmation:
        'La sesión cambió mientras confirmabas. Revísala y vuelve a intentarlo.',
    TrainingExecutionDiscardReason.unsentDependencies:
        'No se puede descartar: hay marcas de ese día sin sesión asociada o evidencias de otra sesión. Se conservan para no perder datos.',
    TrainingExecutionDiscardReason.inFlight:
        'Se está enviando algo de esta sesión. Espera a que termine e inténtalo de nuevo.',
    TrainingExecutionDiscardReason.confirmed:
        'No se puede descartar: esta sesión ya está confirmada en el servidor.',
    TrainingExecutionDiscardReason.unknownOwnership:
        'No se puede descartar: no se puede verificar a quién pertenecen los datos locales.',
  };
  for (final entry in reasonTexts.entries) {
    testWidgets('inspection refusal ${entry.key} shows its own text', (tester) async {
      final h = DiscardHarness()..inspection = entry.key;
      await tester.pumpWidget(h.app());
      await tester.pumpAndSettle();
      await openDialog(tester);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text(entry.value), findsOneWidget);
    });
    testWidgets('command refusal ${entry.key} shows its own text', (tester) async {
      final h = DiscardHarness()..outcome = entry.key;
      await tester.pumpWidget(h.app());
      await tester.pumpAndSettle();
      await openDialog(tester);
      await tester.tap(find.byKey(const Key('pending-discard-confirm')));
      await tester.pumpAndSettle();
      expect(find.text(entry.value), findsOneWidget);
      expect(h.storage.entries, hasLength(2));
    });
  }

  for (final reason in [TrainingExecutionDiscardReason.staleSession,
      TrainingExecutionDiscardReason.storageFailure]) {
    testWidgets('$reason after the commit was written still reads as discarded', (tester) async {
      final h = DiscardHarness()..outcome = reason;
      h.onDiscard = () {
        h.storage.discardedIds.add('full-session-123456789');
        h.storage.entries.removeWhere((e) => e['id'] == 'full-session-123456789');
      };
      await tester.pumpWidget(h.app());
      await tester.pumpAndSettle();
      await openDialog(tester);
      await tester.tap(find.byKey(const Key('pending-discard-confirm')));
      await tester.pumpAndSettle();
      expect(find.text('Sesión descartada.'), findsOneWidget);
      expect(find.textContaining('No se pudo'), findsNothing);
    });
  }

  // Only the tombstone proves the commit. A session that left the pending
  // list for another reason was not discarded: the sync confirmed it while
  // the dialog was open (command answers `confirmed`), or it vanished without
  // a commit (`storageFailure` before writing).
  for (final reason in [TrainingExecutionDiscardReason.confirmed,
      TrainingExecutionDiscardReason.storageFailure]) {
    testWidgets('$reason with the session gone but no tombstone shows its error', (tester) async {
      final h = DiscardHarness()..outcome = reason;
      h.onDiscard = () => h.storage.entries.removeWhere((e) => e['id'] == 'full-session-123456789');
      await tester.pumpWidget(h.app());
      await tester.pumpAndSettle();
      await openDialog(tester);
      await tester.tap(find.byKey(const Key('pending-discard-confirm')));
      await tester.pumpAndSettle();
      expect(find.text('Sesión descartada.'), findsNothing);
      expect(find.text(reason == TrainingExecutionDiscardReason.confirmed
          ? 'No se puede descartar: esta sesión ya está confirmada en el servidor.'
          : 'No se pudo guardar el descarte local. Los datos se conservan. Revisa el estado antes de intentarlo de nuevo.'),
        findsOneWidget);
    });
  }

  testWidgets('confirmed with a tombstone present is still its error, not discarded', (tester) async {
    final h = DiscardHarness()..outcome = TrainingExecutionDiscardReason.confirmed;
    h.onDiscard = () => h.storage.discardedIds.add('full-session-123456789');
    await tester.pumpWidget(h.app());
    await tester.pumpAndSettle();
    await openDialog(tester);
    await tester.tap(find.byKey(const Key('pending-discard-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Sesión descartada.'), findsNothing);
    expect(find.textContaining('ya está confirmada'), findsOneWidget);
  });

  testWidgets('staleSession from another generation is not read as discarded', (tester) async {
    final h = DiscardHarness()..outcome = TrainingExecutionDiscardReason.staleSession;
    h.onDiscard = () {
      h.storage.stamp = 'owner-A:2';
      h.storage.entries.clear();
    };
    await tester.pumpWidget(h.app());
    await tester.pumpAndSettle();
    await openDialog(tester);
    await tester.tap(find.byKey(const Key('pending-discard-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Sesión descartada.'), findsNothing);
    expect(find.textContaining('ha cambiado la cuenta o la sesión'), findsOneWidget);
  });

  // D14-6 (L5-A3): the technical session ID left the row. It is shown only in
  // the discard confirmation, where it identifies the exact local session. The
  // previous version of this test asserted the ID on the card itself.
  testWidgets('row hides the technical ID; only the discard dialog shows it', (tester) async {
    final h = DiscardHarness();
    await tester.pumpWidget(h.app());
    await tester.pumpAndSettle();
    expect(find.textContaining('full-session-123456789'), findsNothing);
    expect(find.textContaining('other-session'), findsNothing);
    // The date box shows the date; the title is only the training name.
    expect(find.text('Fuerza'), findsNWidgets(2));
    expect(find.textContaining('5 de septiembre'), findsNothing);
    expect(find.byKey(const Key('pending-more-full-session-123456789')), findsOneWidget);
    expect(find.byKey(const Key('pending-discard-full-session-123456789')), findsNothing);
    await openDialog(tester);
    expect(find.textContaining('full-session-123456789'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.textContaining('ID de sesión: full-session-123456789'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('overline counts only sessions that can be finalized, not conflict',
      (tester) async {
    final h = DiscardHarness();
    // Harness rows: one `conflict` (own status, discard only) and one
    // `pending-sync`; add one session still to finalize.
    h.storage.entries.add({'id': 'to-finalize', 'training_id': 'strength',
      'training_name': 'Fuerza', 'assignment_date': '2026-09-06', 'status': 'pending'});
    await tester.pumpWidget(h.app());
    await tester.pumpAndSettle();
    expect(find.text('PENDIENTE DE FINALIZAR'), findsOneWidget);
    expect(find.textContaining('2 PENDIENTES'), findsNothing);
    // The status line stays for conflict and pending-sync, not for the
    // finalizable one (the overline says it).
    expect(find.text('Pendiente de finalizar'), findsNothing);
    expect(find.text('Pendiente de sincronización'), findsOneWidget);
    // Only «⋯» on the sessions that cannot be finalized.
    expect(find.byKey(const Key('pending-finalize-full-session-123456789')), findsNothing);
    expect(find.byKey(const Key('pending-more-full-session-123456789')), findsOneWidget);
    expect(find.byKey(const Key('pending-finalize-to-finalize')), findsOneWidget);
    expect(find.byKey(const Key('pending-continue-to-finalize')), findsOneWidget);
    // A lone conflict (or pending-sync) session raises no overline.
    h.storage.entries.removeWhere((entry) => entry['id'] == 'to-finalize');
    await tester.pumpWidget(h.app(brightness: Brightness.dark));
    await tester.pumpAndSettle();
    expect(find.textContaining('PENDIENTE'), findsNothing);
    expect(find.byKey(const Key('pending-more-full-session-123456789')), findsOneWidget);
  });
}
