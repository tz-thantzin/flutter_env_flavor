/// A failure the app expects and can explain to the user.
sealed class AppException implements Exception {
  const AppException(this.message);

  /// Text that is safe to show in the UI.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// The server could not be reached, or took too long to answer.
final class NetworkException extends AppException {
  const NetworkException()
    : super('Could not reach the server. Check your connection and try again.');
}

/// The server answered with a status code outside the 2xx range.
final class ServerException extends AppException {
  const ServerException(this.statusCode)
    : super('The server returned an error ($statusCode). Try again later.');

  final int statusCode;
}

/// The server answered with a body that is not valid JSON.
final class InvalidResponseException extends AppException {
  const InvalidResponseException()
    : super('The server sent an unexpected response. Try again later.');
}
