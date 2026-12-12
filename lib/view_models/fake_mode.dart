import '../core/constants/ai_constants.dart';
import '../core/errors/app_exception.dart';

/// Fake-data helper for UI work (`--dart-define=FAKE_DATA=true`).
/// Waits like a network call, then returns [build] or throws when
/// `FAKE_ERROR=true`. Only called when [AiConstants.useFakeData] is on.
Future<T> fakeResult<T>(T Function() build) async {
  await Future<void>.delayed(AiConstants.fakeDelay);
  if (AiConstants.fakeError) {
    throw const AppException(
      AppErrorType.noInternet,
      'Fake error for UI testing: no internet connection.',
    );
  }
  return build();
}
