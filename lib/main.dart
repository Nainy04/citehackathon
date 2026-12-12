import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
// ignore: unused_import
import 'package:flutter/foundation.dart';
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
   await FirebaseAppCheck.instance.activate(
    providerAndroid: const AndroidReCaptchaProvider("com.example.cite_hackathon"),
    providerApple: const AppleReCaptchaProvider("com.example.cite_hackathon"),
  );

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

class MainApp extends StatelessWidget {
  const MainApp({super.key, required this.initialRoute});

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      initialBinding: AppBinding(),
      initialRoute: initialRoute,
      getPages: AppPages.pages,
    );
  }
}
