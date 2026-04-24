import 'package:dinedrop/app/app_router.dart';
import 'package:dinedrop/core/constants/app_constants.dart';
import 'package:dinedrop/ui/widgets/app_widgets.dart';
import 'package:dinedrop/viewmodels/auth_viewmodels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:stacked/stacked.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ViewModelBuilder<LoginViewModel>.reactive(
      viewModelBuilder: LoginViewModel.new,
      builder: (context, model, child) => Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                theme.colorScheme.primary.withValues(alpha: 0.14),
                theme.scaffoldBackgroundColor,
                theme.scaffoldBackgroundColor,
              ],
            ),
          ),
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Center(
                  child: BrandLockup(
                    iconSize: 88,
                    caption: 'Fast delivery, premium comfort',
                  ),
                ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.08),
                const SizedBox(height: 24),
                GlassPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Log in with email, Google, or phone OTP. Built for fast repeat ordering and zero friction.',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _AuthModeSwitch(model: model),
                      const SizedBox(height: 20),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        child: model.usePhoneLogin
                            ? _PhoneCard(model: model)
                            : _EmailCard(model: model),
                      ),
                      if (!model.usePhoneLogin) ...[
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            const Expanded(child: Divider()),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                'or continue with',
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                            const Expanded(child: Divider()),
                          ],
                        ),
                        const SizedBox(height: 18),
                        FilledButton.tonalIcon(
                          onPressed: model.busy('google') ? null : model.loginWithGoogle,
                          icon: model.busy('google')
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.g_mobiledata_rounded),
                          label: const Text('Continue with Google'),
                        ),
                      ],
                      if (model.errorMessage != null) ...[
                        const SizedBox(height: 16),
                        _ErrorBanner(message: model.errorMessage!),
                      ],
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('New here?'),
                          TextButton(
                            onPressed: () =>
                                Navigator.pushNamed(context, AppRoutes.signup),
                            child: const Text('Create account'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.06),
                const SizedBox(height: 18),
                Center(
                  child: Text(
                    'OTP demo prefix: ${AppConstants.demoPhoneCode}',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthModeSwitch extends StatelessWidget {
  const _AuthModeSwitch({required this.model});

  final LoginViewModel model;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeButton(
              label: 'Email',
              isSelected: !model.usePhoneLogin,
              onTap: () => model.setLoginMode(false),
            ),
          ),
          Expanded(
            child: _ModeButton(
              label: 'Phone OTP',
              isSelected: model.usePhoneLogin,
              onTap: () => model.setLoginMode(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: isSelected ? Theme.of(context).colorScheme.surface : Colors.transparent,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _EmailCard extends StatelessWidget {
  const _EmailCard({required this.model});

  final LoginViewModel model;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: model.formKey,
      child: Column(
        key: const ValueKey('email-login'),
        children: [
          TextFormField(
            controller: model.emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              hintText: 'Email address',
              prefixIcon: Icon(Icons.mail_outline_rounded),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Email is required';
              }
              if (!value.contains('@')) {
                return 'Enter a valid email';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: model.passwordController,
            obscureText: model.obscurePassword,
            decoration: InputDecoration(
              hintText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                onPressed: model.toggleObscure,
                icon: Icon(
                  model.obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.length < 6) {
                return 'Minimum 6 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => _showForgotPasswordSheet(context, model),
              child: const Text('Forgot password?'),
            ),
          ),
          PremiumButton(
            label: 'Sign In',
            isLoading: model.isBusy,
            onPressed: model.loginWithEmail,
          ),
        ],
      ),
    );
  }

  Future<void> _showForgotPasswordSheet(
    BuildContext context,
    LoginViewModel model,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: GlassPanel(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reset password',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: model.forgotPasswordController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  hintText: 'Email address',
                  prefixIcon: Icon(Icons.mark_email_read_outlined),
                ),
              ),
              const SizedBox(height: 16),
              PremiumButton(
                label: 'Send Reset Link',
                isLoading: model.busy('forgot'),
                onPressed: () async {
                  await model.sendResetLink();
                  if (context.mounted && model.errorMessage == null) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Reset email sent.')),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhoneCard extends StatelessWidget {
  const _PhoneCard({required this.model});

  final LoginViewModel model;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('phone-login'),
      children: [
        TextField(
          controller: model.phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            hintText: '+92 300 1234567',
            prefixIcon: Icon(Icons.phone_iphone_rounded),
          ),
        ),
        const SizedBox(height: 14),
        PremiumButton(
          label: 'Send OTP',
          icon: Icons.sms_outlined,
          isLoading: model.busy('otp'),
          onPressed: model.sendOtp,
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).colorScheme.errorContainer,
      ),
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.onErrorContainer,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
