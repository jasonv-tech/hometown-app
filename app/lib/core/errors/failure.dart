import 'package:freezed_annotation/freezed_annotation.dart';

part 'failure.freezed.dart';

/// A domain-level failure. Repositories surface these instead of throwing,
/// so the UI can pattern-match exhaustively.
@freezed
sealed class Failure with _$Failure {
  const factory Failure.network({required String message, int? statusCode}) =
      NetworkFailure;
  const factory Failure.offline() = OfflineFailure;
  const factory Failure.unauthorized({String? message}) = UnauthorizedFailure;
  const factory Failure.forbidden({String? message}) = ForbiddenFailure;
  const factory Failure.conflict({required String message}) = ConflictFailure;
  const factory Failure.validation({
    required String message,
    Map<String, List<String>>? fields,
  }) = ValidationFailure;
  const factory Failure.storage({required String message}) = StorageFailure;
  const factory Failure.unexpected({required String message}) =
      UnexpectedFailure;

  const Failure._();

  /// A short, user-facing message safe to show in a toast or banner.
  String get displayMessage => switch (this) {
    NetworkFailure(:final message) => message,
    OfflineFailure() => "You're offline. Connect to do this.",
    UnauthorizedFailure(:final message) => message ?? 'Please sign in again.',
    ForbiddenFailure(:final message) =>
      message ?? "You don't have access to that.",
    ConflictFailure(:final message) => message,
    ValidationFailure(:final message) => message,
    StorageFailure(:final message) => message,
    UnexpectedFailure() => 'Something went wrong. Please try again.',
  };
}
