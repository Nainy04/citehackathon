import 'package:cite_hackathon/views/theme/app_theme.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/constants/ai_constants.dart';
import 'core/constants/app_constants.dart';
import 'core/routes/app_pages.dart';
import 'core/routes/app_routes.dart';
import 'firebase_options.dart';
import 'view_models/app_binding.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await _activateAppCheck();

  // Wait for Firebase to restore a saved login so a returning user skips
  // the login screen (also after an app restart).
  final user = await FirebaseAuth.instance
      .authStateChanges()
      .first
      .timeout(const Duration(seconds: 5), onTimeout: () => null);
  final initialRoute = (user != null && !AiConstants.useFakeData)
      ? AppRoutes.home
      : AppRoutes.auth;

  runApp(MainApp(initialRoute: initialRoute));
}

/// App Check with the team debug token from dart_defines.json, so every
/// phone (including the judges' APK) is accepted once that token is
/// registered in Firebase console -> App Check -> Manage debug tokens.
/// Without a token it falls back to the platform default providers.
/// A failure here must never stop the app from starting.
Future<void> _activateAppCheck() async {
  const debugToken = AiConstants.appCheckDebugToken;
  try {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: debugToken.isNotEmpty
          ? const AndroidDebugProvider(debugToken: debugToken)
          : const AndroidPlayIntegrityProvider(),
      providerApple: debugToken.isNotEmpty
          ? const AppleDebugProvider(debugToken: debugToken)
          : const AppleDeviceCheckProvider(),
    );
  } catch (e) {
    debugPrint('App Check activation failed: $e');
  }
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, required this.initialRoute});

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
     
darkTheme: AppTheme.dark,
      initialBinding: AppBinding(),
      initialRoute: initialRoute,
      getPages: AppPages.pages,
    );
  }
}
