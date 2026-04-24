import 'package:dinedrop/app/app_router.dart';
import 'package:dinedrop/ui/widgets/app_widgets.dart';
import 'package:dinedrop/viewmodels/auth_viewmodels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:stacked/stacked.dart';

class OtpView extends StatelessWidget {
  const OtpView({super.key, required this.phoneNumber});

  final String phoneNumber;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ViewModelBuilder<OtpViewModel>.reactive(
      viewModelBuilder: OtpViewModel.new,
      builder: (context, model, child) => Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        ),
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.colorScheme.primary.withValues(alpha: 0.12),
                theme.scaffoldBackgroundColor,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: Column(
                    children: [
                      const BrandShowcase(
                        markSize: 104,
                        badgeText: 'OTP ready',
                      ),
                      const SizedBox(height: 8),
                      BrandBadge(label: phoneNumber, icon: Icons.sms_outlined),
                    ],
                  ),
                ).animate().fadeIn().slideY(begin: -0.05),
                const SizedBox(height: 18),
                GlassPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Verify your number',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'We sent a 6-digit code to $phoneNumber',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: model.codeController,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        decoration: const InputDecoration(
                          hintText: 'Enter OTP',
                          prefixIcon: Icon(Icons.password_rounded),
                          counterText: '',
                        ),
                      ),
                      if (model.errorMessage != null) ...[
                        const SizedBox(height: 14),
                        _OtpError(message: model.errorMessage!),
                      ],
                      const SizedBox(height: 18),
                      PremiumButton(
                        label: 'Verify OTP',
                        isLoading: model.isBusy,
                        onPressed: model.verifyOtp,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: model.busy('resend')
                                ? null
                                : model.resendOtp,
                            child: model.busy('resend')
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Resend code'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pushReplacementNamed(
                              context,
                              AppRoutes.login,
                            ),
                            child: const Text('Change number'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 120.ms).slideY(begin: 0.06),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OtpError extends StatelessWidget {
  const _OtpError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onErrorContainer,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
