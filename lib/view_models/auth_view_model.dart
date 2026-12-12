import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../core/constants/ai_constants.dart';
import '../core/errors/app_exception.dart';
import '../core/routes/app_routes.dart';
import '../data/models/app_user.dart';
import '../data/repositories/auth_repository.dart';
import 'fake_mode.dart';

/// Login and registration screen.
class AuthViewModel extends GetxController {
  AuthViewModel(this._authRepository);

  final AuthRepository _authRepository;

  final isLoading = false.obs;
  final error = RxnString();

  /// false = login form, true = registration form (shows the name field).
  final isRegisterMode = false.obs;
  final obscurePassword = true.obs;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  void toggleMode() {
    isRegisterMode.value = !isRegisterMode.value;
    error.value = null;
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  /// For TextFormField(validator: ...). Only checked in register mode.
  String? validateName(String? value) {
    if (!isRegisterMode.value) return null;
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Please enter your name.';
    if (name.length < 2) return 'Name is too short.';
    return null;
  }

  String? validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Please enter your email.';
    if (!_emailPattern.hasMatch(email)) return 'Please enter a valid email.';
    return null;
  }

  String? validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Please enter your password.';
    if (password.length < 6) return 'Password must be at least 6 characters.';
    return null;
  }

  /// Validates the fields, then logs in or registers. On success it
  /// navigates to the home dashboard; on failure [error] is set.
  Future<void> submit() async {
    if (isLoading.value) return;
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;

    final problem =
        validateName(name) ?? validateEmail(email) ?? validatePassword(password);
    if (problem != null) {
      error.value = problem;
      return;
    }

    isLoading.value = true;
    error.value = null;
    try {
      if (AiConstants.useFakeData) {
        await fakeResult(AppUser.fake);
      } else if (isRegisterMode.value) {
        await _authRepository.register(
          name: name,
          email: email,
          password: password,
        );
      } else {
        await _authRepository.login(email: email, password: password);
      }
      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      error.value = describeError(e);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
