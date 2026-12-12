import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/errors/app_exception.dart';

/// Readable message for Firestore errors, shared by all repositories.
String firestoreMessage(FirebaseException e) {
  switch (e.code) {
    case 'unavailable':
      return 'No internet connection. Please connect and try again.';
    case 'deadline-exceeded':
      return 'The server took too long to respond. Please try again.';
    case 'permission-denied':
      return 'That action was not allowed by the server.';
    case 'not-found':
      return 'That item no longer exists.';
    default:
      return e.message ?? 'Something went wrong with the database. Please try again.';
  }
}

/// Maps Firestore and timeout errors to [AppException].
AppException toAppException(Object error) {
  if (error is AppException) return error;
  if (error is FirebaseException) {
    final type = switch (error.code) {
      'unavailable' => AppErrorType.noInternet,
      'deadline-exceeded' => AppErrorType.timeout,
      'permission-denied' => AppErrorType.permissionDenied,
      'not-found' => AppErrorType.notFound,
      _ => AppErrorType.unknown,
    };
    return AppException(type, firestoreMessage(error));
  }
  if (error is TimeoutException) {
    return const AppException(
      AppErrorType.timeout,
      'This is taking too long. Check your internet connection and try again.',
    );
  }
  return AppException(AppErrorType.unknown, describeError(error));
}
