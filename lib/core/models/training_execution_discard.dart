/// Identity captured when the UI asks for informed, execution-specific consent.
/// A later confirmation must use this same owner and session generation.
class TrainingExecutionDiscardRequest {
  const TrainingExecutionDiscardRequest({
    required this.ownerId,
    required this.sessionStamp,
    required this.executionId,
    required this.trainingId,
    required this.date,
    this.confirmedFingerprint,
  });
  final String ownerId;
  final String sessionStamp;
  final String executionId;
  final String trainingId;
  final String date;

  /// [TrainingExecutionDiscardImpact.fingerprint] of the inspection the user
  /// confirmed. The command purges only when the unsent work it finds under
  /// its locks still has this fingerprint. Null is consent to an empty impact
  /// only (nothing unsent would be lost).
  final String? confirmedFingerprint;

  /// The same request, carrying the consent given to [fingerprint].
  TrainingExecutionDiscardRequest confirming(String fingerprint) =>
      TrainingExecutionDiscardRequest(
        ownerId: ownerId,
        sessionStamp: sessionStamp,
        executionId: executionId,
        trainingId: trainingId,
        date: date,
        confirmedFingerprint: fingerprint,
      );
}

enum TrainingExecutionDiscardReason {
  eligible,
  discarded,
  alreadyDiscarded,
  wrongOwner,
  staleSession,
  notFound,
  identityMismatch,
  unknownOwnership,
  confirmed,

  /// Something of the execution is being sent right now by this process (a
  /// live progress request or feedback upload). A status left by a crash is
  /// not this: it is a finished attempt with an unknown outcome, purged and
  /// counted in [TrainingExecutionDiscardImpact.possiblySentCount].
  inFlight,

  /// Unsent work that cannot be attributed to this execution (entries of
  /// earlier builds without a session id on the same day, or a reference to
  /// an unconfirmed upload of another execution). Nothing is deleted.
  unsentDependencies,
  storageFailure,

  /// The unsent work found under the command's locks is not the one the user
  /// confirmed ([TrainingExecutionDiscardRequest.confirmedFingerprint]).
  changedSinceConfirmation,
}

/// What an explicit discard would delete locally: work not confirmed by the
/// server. Work already confirmed stays there and is not counted, except
/// [sentEvidenceCount], given for information. Work whose earlier send ended
/// without a definitive answer is deleted too and also counted in
/// [possiblySentCount]: if it arrived, it stays on the server.
class TrainingExecutionDiscardImpact {
  const TrainingExecutionDiscardImpact({
    required this.fingerprint,
    this.exerciseCount = 0,
    this.setCount = 0,
    this.evidenceCount = 0,
    this.evidenceByMediaType = const {},
    this.progressActionCount = 0,
    this.includesCompletion = false,
    this.sentEvidenceCount = 0,
    this.possiblySentCount = 0,
  });

  /// Stable digest of every unsent item listed here; the command compares it.
  final String fingerprint;

  /// Distinct exercises with unsent work (queued marks, drafts, circuit
  /// performances or evidence).
  final int exerciseCount;

  /// Unsent sets (per exercise, the largest of its queued mark, draft and
  /// circuit snapshot, so one set is not counted twice).
  final int setCount;

  /// Unsent evidence uploads (videos/photos), by `media_type` below.
  final int evidenceCount;
  final Map<String, int> evidenceByMediaType;

  /// Queued progress operations that will be deleted (marks and closure).
  final int progressActionCount;

  /// The closure (queued completion, RPE or notes) is among the deleted work.
  final bool includesCompletion;

  /// Evidence of this execution already confirmed by the server; it stays.
  final int sentEvidenceCount;

  /// Distinct sends of the deleted work that ended without a definitive
  /// answer and may already be on the server (a finished attempt with an
  /// unknown outcome, a status left by a crash, a verified upload without
  /// its feedback confirmed, a frozen completion identity without its queued
  /// action). They are deleted locally and never sent again.
  final int possiblySentCount;

  bool get isEmpty =>
      exerciseCount == 0 &&
      setCount == 0 &&
      evidenceCount == 0 &&
      progressActionCount == 0 &&
      possiblySentCount == 0 &&
      !includesCompletion;
}

/// Shared typed inspection/command outcome; inspection is never authorization.
class TrainingExecutionDiscardResult {
  const TrainingExecutionDiscardResult(this.reason, {this.impact});
  final TrainingExecutionDiscardReason reason;

  /// Present on an eligible inspection: what confirming would delete.
  final TrainingExecutionDiscardImpact? impact;
  bool get canDiscard => reason == TrainingExecutionDiscardReason.eligible;
  bool get isDiscarded => reason == TrainingExecutionDiscardReason.discarded ||
      reason == TrainingExecutionDiscardReason.alreadyDiscarded;
}
