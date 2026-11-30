import 'package:exom_app/core/theme/app_theme.dart';
import 'package:exom_app/core/theme/exom_icons.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:exom_app/core/models/training_execution_discard.dart';
import 'package:exom_app/core/storage/local_storage.dart';
import 'package:exom_app/core/widgets/exom_buttons.dart';
import 'package:exom_app/core/widgets/exom_flat_row.dart';
import 'package:exom_app/core/widgets/exom_index_list.dart';
import 'package:exom_app/core/widgets/exom_inline_message.dart';
import 'package:exom_app/core/widgets/exom_kicker.dart';
import 'package:exom_app/core/widgets/exom_rich_row.dart';
import 'package:exom_app/core/widgets/exom_sheet.dart';
import 'package:exom_app/core/widgets/exom_sync_status.dart';
import 'package:exom_app/core/widgets/exom_text_link.dart';
import 'package:exom_app/features/trainings/presentation/utils/session_date_label.dart';
import 'package:exom_app/l10n/app_localizations.dart';

/// Outcome of a discard attempt, shown as a compact notice outside the capped
/// pending box (see [PendingDiscardNoticeBar]).
@immutable
class PendingDiscardNotice {
  const PendingDiscardNotice(this.message, this.kind);

  final String message;
  final ExomMessageKind kind;
}

/// Global, owner-scoped recovery list independent of the visible calendar month.
/// Callbacks expose only the typed, execution-specific RD1 contract.
class PendingTrainingExecutions extends StatefulWidget {
  const PendingTrainingExecutions({
    super.key,
    required this.storage,
    required this.onSelect,
    this.inspectDiscard,
    this.discard,
    this.onBusyChanged,
    this.firstActionsKey,
    this.onNotice,
    this.footerExecutionId,
  });

  final LocalStorage storage;
  final void Function(Map<String, dynamic> entry, String action) onSelect;
  final TrainingExecutionDiscardResult Function(TrainingExecutionDiscardRequest)?
      inspectDiscard;
  final Future<TrainingExecutionDiscardResult> Function(
      TrainingExecutionDiscardRequest)? discard;

  /// Told `true` when a discard starts (its row actions are disabled) and
  /// `false` when it ends, even if this widget is gone by then, so a parent
  /// action on the same sessions (the «Continuar sesión» footer) can follow
  /// the same busy state and re-read the list.
  final ValueChanged<bool>? onBusyChanged;

  /// Key set on the action row of the first session, so the parent can measure
  /// how tall the box must be for those actions to show in full.
  final Key? firstActionsKey;

  /// Receives the outcome of a discard (null when a new discard starts), so
  /// the parent shows it outside this box and keeps it even if the discarded
  /// session was the last one and this widget is gone. When null, the notice
  /// is shown inside this widget.
  final ValueChanged<PendingDiscardNotice?>? onNotice;

  /// Id of the session the parent's pinned footer continues: its row does not
  /// repeat the «Continuar entrenando» link.
  final String? footerExecutionId;

  @override
  State<PendingTrainingExecutions> createState() => _PendingTrainingExecutionsState();
}

class _PendingTrainingExecutionsState extends State<PendingTrainingExecutions> {
  bool _busy = false;
  PendingDiscardNotice? _notice;

  /// Publishes [notice] to the parent; the callback is called even when this
  /// widget was removed meanwhile (the last session was discarded).
  void _publish(PendingDiscardNotice? notice) {
    final onNotice = widget.onNotice;
    if (onNotice != null) {
      onNotice(notice);
    } else if (mounted) {
      setState(() => _notice = notice);
    }
  }

  TrainingExecutionDiscardReason? _sessionFailure(TrainingExecutionDiscardRequest request) {
    if (widget.storage.ownerId != request.ownerId || request.ownerId.isEmpty) {
      return TrainingExecutionDiscardReason.wrongOwner;
    }
    if (widget.storage.sessionStamp != request.sessionStamp || request.sessionStamp.isEmpty) {
      return TrainingExecutionDiscardReason.staleSession;
    }
    return null;
  }

  String _reason(AppLocalizations l10n, TrainingExecutionDiscardReason reason) => switch (reason) {
    TrainingExecutionDiscardReason.wrongOwner ||
    TrainingExecutionDiscardReason.staleSession => l10n.trainingDiscardOwner,
    TrainingExecutionDiscardReason.notFound ||
    TrainingExecutionDiscardReason.identityMismatch => l10n.trainingDiscardIdentityChanged,
    TrainingExecutionDiscardReason.unknownOwnership => l10n.trainingDiscardUnknownOwner,
    TrainingExecutionDiscardReason.confirmed => l10n.trainingDiscardConfirmed,
    TrainingExecutionDiscardReason.inFlight => l10n.trainingDiscardInFlight,
    TrainingExecutionDiscardReason.unsentDependencies => l10n.trainingDiscardDependencies,
    TrainingExecutionDiscardReason.changedSinceConfirmation => l10n.trainingDiscardChanged,
    TrainingExecutionDiscardReason.discarded ||
    TrainingExecutionDiscardReason.alreadyDiscarded => l10n.trainingDiscardSuccess,
    TrainingExecutionDiscardReason.storageFailure ||
    TrainingExecutionDiscardReason.eligible => l10n.trainingDiscardFailure,
  };

  /// True when the command reported `staleSession` or `storageFailure` but
  /// had already written the discard commit: the tombstone of [request]'s
  /// session exists in the same account and session generation, so the user
  /// must see the discard as done. Any other reason is shown as is: a
  /// session that left the pending list for another cause (e.g. the sync
  /// confirmed it while the dialog was open) was not discarded. Another
  /// account or generation proves nothing, so it never counts.
  bool _isGone(
    TrainingExecutionDiscardRequest request,
    TrainingExecutionDiscardReason reason,
  ) {
    if (reason != TrainingExecutionDiscardReason.staleSession &&
        reason != TrainingExecutionDiscardReason.storageFailure) {
      return false;
    }
    try {
      if (widget.storage.ownerId != request.ownerId ||
          widget.storage.sessionStamp != request.sessionStamp) {
        return false;
      }
      return widget.storage.isTrainingExecutionDiscarded(request.executionId);
    } catch (_) {
      return false;
    }
  }

  /// Shows the outcome of [reason]: a done discard is a confirmed system state
  /// (text colour with a check, D19); every refusal or failure is an error.
  /// With a [request] (a command ran), a commit already written counts as
  /// done (see [_isGone]).
  void _showResult(
    AppLocalizations l10n,
    TrainingExecutionDiscardReason reason, [
    TrainingExecutionDiscardRequest? request,
  ]) {
    final done = reason == TrainingExecutionDiscardReason.discarded ||
        reason == TrainingExecutionDiscardReason.alreadyDiscarded ||
        (request != null && _isGone(request, reason));
    _publish(done
        ? PendingDiscardNotice(l10n.trainingDiscardSuccess, ExomMessageKind.ok)
        : PendingDiscardNotice(_reason(l10n, reason), ExomMessageKind.error));
  }

  /// Short day and month of the session in the active locale («23 nov»).
  String _shortDay(BuildContext context, String isoDate) {
    final day = DateTime.tryParse(isoDate);
    if (day == null) return isoDate;
    return DateFormat.MMMd(Localizations.localeOf(context).toString()).format(day);
  }

  /// Bullet lines of what the discard deletes, from the inspected impact.
  List<String> _impactLines(
    AppLocalizations l10n,
    TrainingExecutionDiscardImpact impact,
  ) {
    final lines = <String>[];
    if (impact.exerciseCount > 0) {
      final exercises = l10n.trainingDiscardExercises(impact.exerciseCount);
      lines.add(impact.setCount > 0
          ? '$exercises (${l10n.trainingDiscardSets(impact.setCount)})'
          : exercises);
    }
    if (impact.evidenceCount > 0) {
      final types = {
        for (final e in impact.evidenceByMediaType.entries)
          if (e.value > 0) e.key.toUpperCase(),
      };
      lines.add(switch (types.length == 1 ? types.single : '') {
        'VIDEO' => l10n.trainingDiscardEvidenceVideo(impact.evidenceCount),
        'PHOTO' => l10n.trainingDiscardEvidencePhoto(impact.evidenceCount),
        _ => l10n.trainingDiscardEvidence(impact.evidenceCount),
      });
    }
    if (impact.includesCompletion) lines.add(l10n.trainingDiscardCompletion);
    return lines;
  }

  Widget _dialogContent(
    BuildContext context,
    AppLocalizations l10n,
    TrainingExecutionDiscardRequest request,
    String name,
    TrainingExecutionDiscardImpact? impact,
  ) {
    final theme = Theme.of(context);
    final lines = impact == null || impact.isEmpty
        ? const <String>[]
        : _impactLines(l10n, impact);
    final possiblySent = impact?.possiblySentCount ?? 0;
    final danger = theme.textTheme.bodyMedium?.copyWith(
      color: context.exomPalette.error,
      fontWeight: FontWeight.w700,
    );
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: theme.textTheme.titleSmall),
          const SizedBox(height: 12),
          if (lines.isEmpty && possiblySent == 0)
            Text(l10n.trainingDiscardExplanation)
          else ...[
            if (lines.isNotEmpty) ...[
              Text(
                possiblySent > 0
                    ? l10n.trainingDiscardWillDeleteMixed
                    : l10n.trainingDiscardLead,
              ),
              const SizedBox(height: 8),
              for (final line in lines)
                Padding(
                  padding: const EdgeInsetsDirectional.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('•  '),
                      Expanded(child: Text(line)),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
            ],
            if (possiblySent > 0) ...[
              Text(l10n.trainingDiscardPossiblySent(possiblySent)),
              const SizedBox(height: 8),
            ],
            Text(l10n.trainingDiscardSentKept),
          ],
          const SizedBox(height: 8),
          Text(l10n.trainingDiscardIrreversible, style: danger),
          const SizedBox(height: 16),
          SelectableText(
            l10n.trainingDiscardIdentity(name, request.date, request.executionId),
            style: theme.textTheme.bodySmall?.copyWith(
              color: context.exomPalette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _askDiscard(TrainingExecutionDiscardRequest request, String name) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final onBusyChanged = widget.onBusyChanged;
    setState(() => _busy = true);
    _publish(null);
    onBusyChanged?.call(true);
    try {
      final failure = _sessionFailure(request);
      final inspection = failure != null
          ? TrainingExecutionDiscardResult(failure)
          : widget.inspectDiscard?.call(request) ??
              const TrainingExecutionDiscardResult(TrainingExecutionDiscardReason.storageFailure);
      if (!inspection.canDiscard) {
        _showResult(l10n, inspection.reason);
        return;
      }
      final impact = inspection.impact;
      final empty = impact == null || impact.isEmpty;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.trainingDiscardTitle(_shortDay(dialogContext, request.date))),
          content: _dialogContent(dialogContext, l10n, request, name, impact),
          actions: [
            TextButton(
              key: const Key('pending-discard-cancel'),
              autofocus: true,
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              key: const Key('pending-discard-confirm'),
              style: TextButton.styleFrom(
                foregroundColor: dialogContext.exomPalette.error,
                minimumSize: const Size(48, 48),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(empty ? l10n.trainingDiscardConfirmEmpty : l10n.trainingDiscardConfirm),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      // Confirm with the fingerprint of the impact the user saw; RD1 rechecks
      // identity, ownership and dependencies under its locks and refuses with
      // `changedSinceConfirmation` if the unsent work is no longer that one.
      final confirmedRequest =
          impact == null ? request : request.confirming(impact.fingerprint);
      final sessionFailure = _sessionFailure(request);
      final result = sessionFailure != null
          ? TrainingExecutionDiscardResult(sessionFailure)
          : await widget.discard!(confirmedRequest);
      // Published even if this widget is gone (the last session was removed).
      _showResult(l10n, result.reason, request);
      if (!mounted) return;
      // Re-read owner-scoped storage; never remove by date/training or clear queues.
    } catch (_) {
      _publish(
        PendingDiscardNotice(l10n.trainingDiscardFailure, ExomMessageKind.error),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
      onBusyChanged?.call(false);
    }
  }

  /// Leading date box of a row: day and short month of the assignment date in
  /// the active locale, or a clock when the stored date does not parse.
  ExomRowLeading _leading(BuildContext context, Object? assignmentDate) {
    final date = assignmentDate is String ? DateTime.tryParse(assignmentDate) : null;
    if (date == null) return const ExomRowLeading.icon(ExomIcons.time);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return ExomRowLeading.date(
      day: DateFormat('d', locale).format(date),
      label: DateFormat('MMM', locale).format(date),
    );
  }

  /// Long date of the row, only for assistive technology: the date box shows
  /// it and the title no longer repeats it.
  String _rowDate(BuildContext context, Object? assignmentDate) =>
      assignmentDate is String
          ? sessionDateLabel(context, assignmentDate)
          : '$assignmentDate';

  /// Status line of a local session that cannot be finalized: icon and text,
  /// never colour alone. The finalizable ones have the overline instead.
  Widget? _status(AppLocalizations l10n, Object? status) => switch (status) {
    'pending-sync' => ExomSyncStatus(
      state: ExomSyncState.pendiente,
      label: l10n.trainingPendingSync,
    ),
    'conflict' => ExomSyncStatus(
      state: ExomSyncState.fallida,
      label: l10n.trainingSyncConflict,
    ),
    _ => null,
  };

  /// «⋯» menu of a session: a sheet with «Descartar sesión», which then asks
  /// for the usual confirmation.
  Future<void> _openMenu(
    TrainingExecutionDiscardRequest request,
    String name,
  ) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final discard = await showExomSheet<bool>(
      context: context,
      builder: (sheetContext) => ExomIndexList(
        items: [
          ExomIndexItem(
            title: l10n.trainingDiscardSession,
            titleKey: Key('pending-discard-${request.executionId}'),
            leading: ExomIcons.deleteForever,
            danger: true,
            onTap: () => Navigator.of(sheetContext).pop(true),
          ),
        ],
      ),
      actions: [
        Builder(
          builder: (sheetContext) => ExomQuietButton(
            label: l10n.cancel,
            onPressed: () => Navigator.of(sheetContext).pop(false),
          ),
        ),
      ],
    );
    if (discard != true || !mounted) return;
    await _askDiscard(request, name);
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.storage.getPendingTrainingExecutions();
    final owner = widget.storage.ownerId ?? '';
    final stamp = widget.storage.sessionStamp ?? '';
    final l10n = AppLocalizations.of(context);
    final notice = _notice;
    // Sessions the overline talks about: those still to finalize. A `conflict`
    // one has its own status and offers no continue/finalize, only discard.
    final finalizable = entries
        .where(
          (entry) =>
              entry['status'] != 'pending-sync' && entry['status'] != 'conflict',
        )
        .length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (notice != null)
          PendingDiscardNoticeBar(
            notice: notice,
            onClose: () => setState(() => _notice = null),
          ),
        if (finalizable > 0)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 8),
            child: Semantics(
              header: true,
              child: ExomKicker(
                l10n.trainingPendingOverline(finalizable),
                icon: ExomIcons.time,
                color: context.exomSemantic.warning,
              ),
            ),
          ),
        ExomFlatRowGroup(
          children: [
            for (final (index, entry) in entries.indexed)
              _row(context, l10n, entry, index, owner, stamp),
          ],
        ),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    AppLocalizations l10n,
    Map<String, dynamic> entry,
    int index,
    String owner,
    String stamp,
  ) {
    final id = entry['id'];
    final name = '${entry['training_name'] ?? entry['training_id']}';
    final finalizable =
        entry['status'] != 'pending-sync' && entry['status'] != 'conflict';
    // The footer continues this session, so its row does not repeat it.
    final showContinue = finalizable && id != widget.footerExecutionId;
    final request = TrainingExecutionDiscardRequest(
      ownerId: owner,
      sessionStamp: stamp,
      executionId: id as String? ?? '',
      trainingId: entry['training_id'] as String? ?? '',
      date: entry['assignment_date'] as String? ?? '',
    );
    // D14-6: the technical session ID is not on the row; the discard
    // confirmation shows it (trainingDiscardIdentity).
    return ExomRichRow(
      leading: _leading(context, entry['assignment_date']),
      title: name,
      semanticsLabel: '$name, ${_rowDate(context, entry['assignment_date'])}',
      status: _status(l10n, entry['status']),
      actions: Row(
        key: index == 0 ? widget.firstActionsKey : null,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Wrap(
              spacing: 16,
              children: [
                if (showContinue)
                  ExomTextLink(
                    key: Key('pending-continue-$id'),
                    label: l10n.trainingContinue,
                    onTap: _busy ? null : () => widget.onSelect(entry, 'continue'),
                  ),
                if (finalizable)
                  ExomTextLink(
                    key: Key('pending-finalize-$id'),
                    label: l10n.trainingFinalize,
                    onTap: _busy ? null : () => widget.onSelect(entry, 'finalize'),
                  ),
              ],
            ),
          ),
          IconButton(
            key: Key('pending-more-$id'),
            tooltip: l10n.trainingMoreOptions,
            icon: const Icon(ExomIcons.more),
            color: context.exomPalette.textPrimary,
            disabledColor: context.exomPalette.textDisabled,
            constraints: const BoxConstraints(
              minWidth: ExomTextLink.minTarget,
              minHeight: ExomTextLink.minTarget,
            ),
            onPressed: _busy ? null : () => _openMenu(request, name),
          ),
        ],
      ),
    );
  }
}

/// Compact notice with the outcome of a discard, shown by the page outside
/// the capped pending box (it does not count for its height). The «✕» closes
/// it; its tap area is 48 x 48 around a 20 dp icon.
class PendingDiscardNoticeBar extends StatelessWidget {
  const PendingDiscardNoticeBar({
    super.key,
    required this.notice,
    required this.onClose,
  });

  final PendingDiscardNotice notice;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 6, 4, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: ExomInlineMessage(
              key: const Key('pending-discard-result'),
              kind: notice.kind,
              title: notice.message,
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            key: const Key('pending-discard-result-close'),
            tooltip: l10n.trainingNoticeClose,
            icon: const Icon(ExomIcons.close, size: 20),
            color: context.exomPalette.textSecondary,
            constraints: const BoxConstraints(
              minWidth: ExomTextLink.minTarget,
              minHeight: ExomTextLink.minTarget,
            ),
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

/// Padding under the row actions of a session; the pending box of the
/// Entrenar page adds it to the height it measures.
const double pendingActionsBottomPadding = 4;
