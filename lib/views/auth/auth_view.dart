import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../view_models/auth_view_model.dart';
import '../widgets/state_panels.dart';

/// Login and registration on one screen. All state and validation live in
/// [AuthViewModel]; this widget only displays them.
class AuthView extends GetView<AuthViewModel> {
  const AuthView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Obx(() {
                final isRegister = controller.isRegisterMode.value;
                final loading = controller.isLoading.value;
                final hidePassword = controller.obscurePassword.value;
                final error = controller.error.value;

                return Form(
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Icon(
                            Icons.timer_outlined,
                            size: 44,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Beat the Scroll',
                        textAlign: TextAlign.center,
                        style: textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Focus more. Scroll less. Find your study spot.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 32),
                      SegmentedButton<bool>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment<bool>(
                            value: false,
                            label: Text('Log in'),
                            icon: Icon(Icons.login),
                          ),
                          ButtonSegment<bool>(
                            value: true,
                            label: Text('Register'),
                            icon: Icon(Icons.person_add_alt_1_outlined),
                          ),
                        ],
                        selected: {isRegister},
                        onSelectionChanged: loading
                            ? null
                            : (selection) {
                                if (selection.first != isRegister) {
                                  controller.toggleMode();
                                }
                              },
                      ),
                      const SizedBox(height: 24),
                      if (isRegister) ...[
                        TextFormField(
                          controller: controller.nameController,
                          enabled: !loading,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.name],
                          decoration: const InputDecoration(
                            labelText: 'Full name',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: controller.validateName,
                        ),
                        const SizedBox(height: 14),
                      ],
                      TextFormField(
                        controller: controller.emailController,
                        enabled: !loading,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.mail_outline),
                        ),
                        validator: controller.validateEmail,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: controller.passwordController,
                        enabled: !loading,
                        obscureText: hidePassword,
                        textInputAction: TextInputAction.done,
                        autofillHints: [
                          isRegister
                              ? AutofillHints.newPassword
                              : AutofillHints.password,
                        ],
                        onFieldSubmitted: (_) => controller.submit(),
                        decoration: InputDecoration(
                          labelText: 'Password',
                          helperText: isRegister
                              ? 'At least 6 characters'
                              : null,
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            tooltip: hidePassword
                                ? 'Show password'
                                : 'Hide password',
                            onPressed: controller.togglePasswordVisibility,
                            icon: Icon(
                              hidePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: controller.validatePassword,
                      ),
                      const SizedBox(height: 20),
                      if (error != null && error.trim().isNotEmpty) ...[
                        InlineMessage(message: error),
                        const SizedBox(height: 16),
                      ],
                      SizedBox(
                        height: 52,
                        child: FilledButton(
                          onPressed: loading ? null : controller.submit,
                          child: loading
                              ? const SizedBox.square(
                                  dimension: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Text(isRegister ? 'Create account' : 'Log in'),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
