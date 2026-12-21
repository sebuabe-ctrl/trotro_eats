sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  const Success(this.value);
  final T value;
}

final class Failure<T> extends Result<T> {
  const Failure(this.error);
  final AppException error;
}

class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}
