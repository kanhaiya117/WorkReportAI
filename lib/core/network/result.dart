import 'package:equatable/equatable.dart';

import '../errors/failures.dart';

/// Functional result type for repository operations.
sealed class Result<T> {
  const Result();
}

class Success<T> extends Result<T> with EquatableMixin {
  const Success(this.data);
  final T data;

  @override
  List<Object?> get props => [data];
}

class Error<T> extends Result<T> with EquatableMixin {
  const Error(this.failure);
  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

extension ResultX<T> on Result<T> {
  R when<R>({
    required R Function(T data) success,
    required R Function(Failure failure) error,
  }) {
    return switch (this) {
      Success(:final data) => success(data),
      Error(:final failure) => error(failure),
    };
  }

  T? get dataOrNull => switch (this) {
    Success(:final data) => data,
    Error() => null,
  };
}
