import 'package:hometown_workforce/core/errors/failure.dart';

/// A value-less success payload. Use `Result<Unit>` instead of `Result<void>`
/// for operations that succeed without returning data (delete, update); `void`
/// as a type argument breaks code generation, `Unit` does not.
final class Unit {
  const Unit._();
  static const Unit unit = Unit._();
}

/// Shorthand for the single [Unit] value.
const Unit unit = Unit.unit;

/// The return type of every async repository method.
///
/// `Result<T>` is either a [Success] carrying a value or a [Fail] carrying a
/// [Failure]. Callers pattern-match instead of try/catch:
///
/// ```dart
/// switch (await repo.upcoming()) {
///   case Success(:final value): render(value);
///   case Fail(:final failure): showError(failure.displayMessage);
/// }
/// ```
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Fail<T>;

  /// The value if successful, otherwise null.
  T? get valueOrNull => switch (this) {
    Success<T>(:final value) => value,
    Fail<T>() => null,
  };

  /// Fold both branches into a single value.
  R fold<R>(R Function(T value) onSuccess, R Function(Failure f) onFailure) =>
      switch (this) {
        Success<T>(:final value) => onSuccess(value),
        Fail<T>(:final failure) => onFailure(failure),
      };
}

final class Success<T> extends Result<T> {
  const Success(this.value);
  final T value;
}

final class Fail<T> extends Result<T> {
  const Fail(this.failure);
  final Failure failure;
}
