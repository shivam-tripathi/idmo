import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import '../error/failures.dart';

extension EitherExtensions<L, R> on Either<L, R> {
  R getRight() => (this as Right<L, R>).value;
  L getLeft() => (this as Left<L, R>).value;
  
  Widget when({
    required Widget Function(L failure) failure,
    required Widget Function(R data) success,
  }) {
    return fold(
      (l) => failure(l),
      (r) => success(r),
    );
  }
  
  Either<L, T> flatMap<T>(Either<L, T> Function(R r) f) {
    return fold(
      (l) => Left(l),
      (r) => f(r),
    );
  }
}

String mapFailureToMessage(Failure failure) {
  if (failure is ServerFailure) {
    return failure.message;
  } else if (failure is CacheFailure) {
    return failure.message;
  } else if (failure is NetworkFailure) {
    return failure.message;
  } else if (failure is ValidationFailure) {
    return failure.message;
  }
  return 'Unexpected error occurred';
}
