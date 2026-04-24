import 'package:dinedrop/app/app_locator.dart';
import 'package:dinedrop/app/app_router.dart';
import 'package:dinedrop/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

abstract class AuthBaseViewModel extends BaseViewModel {
  final authService = locator<AuthService>();
  final navigationService = locator<NavigationService>();

  String? errorMessage;

  void clearError() {
    errorMessage = null;
    notifyListeners();
  }

  @override
  void setError(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          errorMessage = 'Please enter a valid email address.';
        case 'user-not-found':
        case 'invalid-credential':
          errorMessage = 'Incorrect email or password.';
        case 'wrong-password':
          errorMessage = 'Incorrect email or password.';
        case 'email-already-in-use':
          errorMessage = 'This email is already in use.';
        case 'weak-password':
          errorMessage = 'Password should be at least 6 characters.';
        case 'invalid-verification-code':
          errorMessage = 'That OTP code looks incorrect.';
        case 'missing-verification-id':
          errorMessage = error.message ?? 'Request a fresh OTP and try again.';
        case 'too-many-requests':
          errorMessage = 'Too many attempts. Please wait a bit and try again.';
        case 'network-request-failed':
          errorMessage = 'Network problem. Check internet and try again.';
        case 'google-sign-in-cancelled':
          errorMessage = error.message;
        default:
          errorMessage = error.message ?? 'Authentication failed.';
      }
    } else {
      final message = error.toString().replaceFirst('Exception: ', '');
      if (message.contains('TimeoutException')) {
        errorMessage = 'Request timed out. Check internet or Firebase setup.';
      } else {
        errorMessage = message;
      }
    }
    notifyListeners();
  }
}

class LoginViewModel extends AuthBaseViewModel {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final phoneController = TextEditingController(text: '+92');
  final forgotPasswordController = TextEditingController();

  bool obscurePassword = true;
  bool usePhoneLogin = false;

  void toggleObscure() {
    obscurePassword = !obscurePassword;
    notifyListeners();
  }

  void setLoginMode(bool phoneMode) {
    usePhoneLogin = phoneMode;
    clearError();
    notifyListeners();
  }

  Future<void> loginWithEmail() async {
    clearError();
    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    setBusy(true);
    try {
      await authService.signIn(
        email: emailController.text,
        password: passwordController.text,
      );
      await navigationService.clearStackAndShow(AppRoutes.home);
    } catch (error) {
      setError(error);
    } finally {
      setBusy(false);
    }
  }

  Future<void> loginWithGoogle() async {
    clearError();
    setBusyForObject('google', true);
    try {
      await authService.signInWithGoogle();
      await navigationService.clearStackAndShow(AppRoutes.home);
    } catch (error) {
      setError(error);
    } finally {
      setBusyForObject('google', false);
    }
  }

  Future<void> sendOtp() async {
    clearError();
    final phone = phoneController.text.trim();
    if (phone.length < 10) {
      setError(const FormatException('Please enter a valid phone number.'));
      return;
    }

    setBusyForObject('otp', true);
    try {
      await authService.sendOtp(phone);
      if (authService.isLoggedIn) {
        await navigationService.clearStackAndShow(AppRoutes.home);
        return;
      }
      await navigationService.navigateTo(
        AppRoutes.otp,
        arguments: OtpArguments(phoneNumber: phone),
      );
    } catch (error) {
      setError(error);
    } finally {
      setBusyForObject('otp', false);
    }
  }

  Future<void> sendResetLink() async {
    clearError();
    final email = forgotPasswordController.text.trim();
    if (email.isEmpty) {
      setError(const FormatException('Enter your email to receive a reset link.'));
      return;
    }

    setBusyForObject('forgot', true);
    try {
      await authService.forgotPassword(email);
    } catch (error) {
      setError(error);
    } finally {
      setBusyForObject('forgot', false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    forgotPasswordController.dispose();
    super.dispose();
  }
}


class SignupViewModel extends AuthBaseViewModel {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final phoneController = TextEditingController(text: '+92');
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  void togglePassword() {
    obscurePassword = !obscurePassword;
    notifyListeners();
  }

  void toggleConfirmPassword() {
    obscureConfirmPassword = !obscureConfirmPassword;
    notifyListeners();
  }

  Future<void> signup() async {
    clearError();
    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    setBusy(true);
    try {
      await authService.signUp(
        name: nameController.text,
        email: emailController.text,
        phone: phoneController.text,
        password: passwordController.text,
      );
      await navigationService.clearStackAndShow(AppRoutes.home);
    } catch (error) {
      setError(error);
    } finally {
      setBusy(false);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}

class OtpViewModel extends AuthBaseViewModel {
  final codeController = TextEditingController();

  Future<void> verifyOtp() async {
    clearError();
    if (codeController.text.trim().length < 6) {
      setError(const FormatException('Enter the 6-digit OTP code.'));
      return;
    }

    setBusy(true);
    try {
      await authService.verifyOtp(code: codeController.text);
      await navigationService.clearStackAndShow(AppRoutes.home);
    } catch (error) {
      setError(error);
    } finally {
      setBusy(false);
    }
  }

  Future<void> resendOtp() async {
    final phone = authService.pendingPhone;
    if (phone == null) {
      setError(const FormatException('Phone number missing. Please go back and try again.'));
      return;
    }

    setBusyForObject('resend', true);
    try {
      await authService.sendOtp(phone);
    } catch (error) {
      setError(error);
    } finally {
      setBusyForObject('resend', false);
    }
  }

  @override
  void dispose() {
    codeController.dispose();
    super.dispose();
  }
}
