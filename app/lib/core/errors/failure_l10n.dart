import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';

/// Localized user-facing copy for a [Failure]. Repositories carry
/// English diagnostics in `message`; the UI shows these instead so every
/// error a user can see goes through ARB.
extension FailureL10n on Failure {
  String localized(AppLocalizations l10n) => switch (this) {
    // A rate-limit (429) is not a connectivity problem — telling the user to
    // "check your connection" sends them chasing the wrong thing when they just
    // need to wait. The auth throttle (5/min) is the common one.
    NetworkFailure(statusCode: 429) => l10n.errorTooManyRequests,
    // A 5xx is not a connectivity problem either, and calling it one is worse
    // than useless: it points the blame at the user's phone. Jason sent a
    // photo of the sign-in screen reading "Connection problem. Please try
    // again." while his signal was fine — the server was returning 500 from a
    // broken Google sign-up, and the app translated that into "your internet
    // is bad". Everyone, us included, spent time on the wrong thing.
    NetworkFailure(:final int statusCode) when statusCode >= 500 =>
      l10n.errorServer,
    NetworkFailure() => l10n.errorNetwork,
    OfflineFailure() => l10n.errorOffline,
    UnauthorizedFailure() => l10n.errorUnauthorized,
    ForbiddenFailure() => l10n.errorForbidden,
    ConflictFailure() => l10n.errorConflict,
    // Validation copy is contextual; the few app-generated ones are
    // pre-empted in the UI before reaching here.
    ValidationFailure(:final message) => message,
    StorageFailure() => l10n.errorStorage,
    UnexpectedFailure() => l10n.errorGeneric,
  };

  /// Copy for anything that moves a job on the calendar.
  ///
  /// A conflict here means one specific thing — that hour is taken — and the
  /// general wording ("that was changed somewhere else, pull to refresh")
  /// sends whoever reads it looking for a sync problem instead of picking
  /// another time. Both the contractor's sheet and the customer's appointment
  /// screen reschedule, so this lives in one place: the first attempt fixed
  /// only the contractor's side and left the customer reading the wrong
  /// sentence.
  String localizedForScheduling(AppLocalizations l10n) => switch (this) {
    ConflictFailure() => l10n.errorSlotTaken,
    _ => localized(l10n),
  };
}
