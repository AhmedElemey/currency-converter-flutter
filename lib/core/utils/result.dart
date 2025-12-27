import '../errors/failures.dart';

abstract class Result<T> {
  const Result();
  
  R fold<R>(R Function(T) onSuccess, R Function(Failure) onError) {
    if (this is Success<T>) {
      return onSuccess((this as Success<T>).data);
    } else {
      return onError((this as Error<T>).failure);
    }
  }
}

class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

class Error<T> extends Result<T> {
  final Failure failure;
  const Error(this.failure);
}

