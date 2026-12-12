import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../view_models/auth_view_model.dart';
import '../theme/app_visual_tokens.dart';
import '../widgets/spatial_glass.dart';
import '../widgets/state_panels.dart';

/// Login and registration on one screen. All state and validation live in
/// [AuthViewModel]; this widget only displays them.
class AuthView extends GetView<AuthViewModel> {
  const AuthView({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SpatialBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.section),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Obx(() {
                  final isRegister = controller.isRegisterMode.value;
                  final loading = controller.isLoading.value;
                  final hidePassword = controller.obscurePassword.value;
                  final error = controller.error.value;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 82,
                          height: 82,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [tokens.heroStart, tokens.heroEnd],
                            ),
                            border: Border.all(
                              color: tokens.mint.withValues(alpha: 0.45),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: tokens.mint.withValues(alpha: 0.18),
                                blurRadius: 28,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.timer_outlined,
                            size: 38,
                            color: tokens.mint,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.page),
                      Text(
                        'Beat the Scroll',
                        textAlign: TextAlign.center,
                        style: textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: tokens.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs + 2),
                      Text(
                        'Focus more. Scroll less. Find your study spot.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: tokens.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.section),
                      GlassSurface(
                        useBlur: true,
                        padding: const EdgeInsets.all(AppSpacing.page),
                        child: Form(
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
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
                              const SizedBox(height: AppSpacing.page),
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
                                const SizedBox(height: AppSpacing.md + 2),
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
                              const SizedBox(height: AppSpacing.md + 2),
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
                                    onPressed:
                                        controller.togglePasswordVisibility,
                                    icon: Icon(
                                      hidePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                ),
                                validator: controller.validatePassword,
                              ),
                              const SizedBox(height: AppSpacing.page),
                              if (error != null && error.trim().isNotEmpty) ...[
                                InlineMessage(message: error),
                                const SizedBox(height: AppSpacing.lg),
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
                                      : Text(
                                          isRegister
                                              ? 'Create account'
                                              : 'Log in',
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
