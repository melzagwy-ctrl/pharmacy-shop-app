class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => 'AppException: $message';
}

class NetworkException extends AppException {
  const NetworkException() : super('مفيش اتصال بالإنترنت، جرب تاني.');
}
