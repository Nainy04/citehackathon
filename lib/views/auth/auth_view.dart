import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../view_models/auth_view_model.dart';

class AuthView extends GetView<AuthViewModel> {
  const AuthView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Login')));
  }
}
