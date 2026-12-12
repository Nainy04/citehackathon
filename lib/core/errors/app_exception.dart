import 'dart:async';
import 'dart:io';

/// Kinds of failure the UI may want to react to differently
/// (for example, showing an "Open settings" button for location problems).
enum AppErrorType {
  noInternet,
  timeout,
  locationDisabled,
  locationDenied,
  locationDeniedForever,
  apiFailure,
  invalidInput,
  auth,
  permissionDenied,
  sessionConflict,
  notFound,
  unknown,
}

/// An error with a message that is safe and readable to show to the user.
class AppException implements Exception {
  const AppException(this.type, this.message);

  final AppErrorType type;
  final String message;

  @override
  String toString() => message;
}

/// Converts any error into a user-readable message.
String describeError(Object error) {
  if (error is AppException) return error.message;
  if (error is TimeoutException) {
    return 'This is taking too long. Check your internet connection and try again.';
  }
  if (error is SocketException) {
    return 'No internet connection. Please connect and try again.';
  }
  return 'Something went wrong. Please try again.';
}

/// The [AppErrorType] for any error, [AppErrorType.unknown] if not an app error.
AppErrorType errorTypeOf(Object error) {
  if (error is AppException) return error.type;
  if (error is TimeoutException) return AppErrorType.timeout;
  if (error is SocketException) return AppErrorType.noInternet;
  return AppErrorType.unknown;
}
