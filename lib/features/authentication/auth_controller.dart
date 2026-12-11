import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/routes/app_routes.dart';
import 'auth_models.dart';
import 'auth_repository.dart';
import 'auth_session_service.dart';
import 'supabase_auth_repository.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepository;
  final AuthSessionService _sessionService;

  AuthController({
    AuthRepository? authRepository,
    AuthSessionService? sessionService,
  }) : _authRepository =
           authRepository ??
           (Get.isRegistered<AuthRepository>()
               ? Get.find<AuthRepository>()
               : SupabaseAuthRepository()),
       _sessionService = sessionService ?? Get.find<AuthSessionService>();

  static const String demoSandboxOtp = '123456';
  static const int _resendCooldownSeconds = 30;
  static final RegExp _indianPhoneRegex = RegExp(r'^[6-9]\d{9}$');

  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  final FocusNode otpFocusNode = FocusNode();

  late final UserRole selectedRole;

  final RxString phoneError = ''.obs;
  final RxString otpError = ''.obs;
  final RxString otpSuccessMessage = ''.obs;
  final RxString resendNotice = ''.obs;

  final RxBool isRequestingOtp = false.obs;
  final RxBool isVerifyingOtp = false.obs;
  final RxInt resendCountdown = 0.obs;

  Timer? _resendTimer;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is UserRole) {
      selectedRole = args;
    } else if (args is Map && args['role'] is UserRole) {
      selectedRole = args['role'] as UserRole;
    } else {
      selectedRole = UserRole.consumer;
    }
  }

  @override
  void onClose() {
    _resendTimer?.cancel();
    phoneController.dispose();
    otpController.dispose();
    otpFocusNode.dispose();
    super.onClose();
  }

  String get formattedPhone => '+91 ${phoneController.text.trim()}';

  void onPhoneChanged(String value) {
    if (phoneError.isNotEmpty) {
      phoneError.value = '';
    }
  }

  void onOtpChanged(String value) {
    if (otpError.isNotEmpty) {
      otpError.value = '';
    }
    if (otpSuccessMessage.isNotEmpty) {
      otpSuccessMessage.value = '';
    }
  }

  String? validatePhoneInput(String raw) {
    final phone = raw.trim();
    if (phone.isEmpty) {
      return 'Please enter your mobile number.';
    }
    if (phone.length != 10) {
      return 'Enter a valid 10-digit Indian mobile number.';
    }
    if (!_indianPhoneRegex.hasMatch(phone)) {
      return 'Indian mobile numbers must start with 6, 7, 8, or 9.';
    }
    return null;
  }

  Future<void> submitPhoneNumber() async {
    if (isRequestingOtp.value) return;

    final validationError = validatePhoneInput(phoneController.text);
    if (validationError != null) {
      phoneError.value = validationError;
      return;
    }

    phoneError.value = '';
    isRequestingOtp.value = true;

    try {
      final result = await _authRepository.requestOtp(
        role: selectedRole,
        phoneNumber: phoneController.text.trim(),
      );

      if (!result.isSuccess) {
        phoneError.value =
            result.errorMessage ?? 'Unable to verify this phone number.';
        return;
      }

      otpController.clear();
      otpError.value = '';
      otpSuccessMessage.value = '';
      resendNotice.value = '';
      _startResendCountdown();

      Get.toNamed(AppRoutes.otpVerification);
    } finally {
      isRequestingOtp.value = false;
    }
  }

  void editPhoneNumber() {
    _resendTimer?.cancel();
    otpController.clear();
    otpError.value = '';
    otpSuccessMessage.value = '';
    resendNotice.value = '';
    Get.back();
  }

  Future<void> resendOtp() async {
    if (resendCountdown.value > 0 || isRequestingOtp.value) return;

    isRequestingOtp.value = true;
    otpError.value = '';
    try {
      final result = await _authRepository.requestOtp(
        role: selectedRole,
        phoneNumber: phoneController.text.trim(),
      );
      if (!result.isSuccess) {
        otpError.value =
            result.errorMessage ?? 'Unable to resend OTP right now.';
        return;
      }
      _startResendCountdown();
      resendNotice.value =
          'A 6-digit verification code has been requested for $formattedPhone.';
    } finally {
      isRequestingOtp.value = false;
    }
  }

  Future<void> verifyOtp() async {
    if (isVerifyingOtp.value) return;

    final otp = otpController.text.trim();
    if (otp.length != 6) {
      otpError.value = 'Please enter the 6-digit OTP.';
      return;
    }

    otpError.value = '';
    otpSuccessMessage.value = '';
    isVerifyingOtp.value = true;

    try {
      final result = await _authRepository.verifyOtp(
        role: selectedRole,
        phoneNumber: phoneController.text.trim(),
        otp: otp,
      );

      if (!result.isSuccess || result.user == null) {
        otpError.value = result.errorMessage ?? 'OTP verification failed.';
        return;
      }

      final user = result.user!;
      if (!user.isActive) {
        otpError.value =
            'Your account is inactive. Please contact Worli Dairy support.';
        return;
      }
      if (user.role != selectedRole) {
        otpError.value = 'Authenticated role does not match selected role.';
        return;
      }

      _sessionService.setSession(user);
      otpSuccessMessage.value = 'Verified! Redirecting...';

      await Future<void>.delayed(const Duration(milliseconds: 350));

      _resendTimer?.cancel();
      switch (user.role) {
        case UserRole.consumer:
          Get.offAllNamed(AppRoutes.consumerNavigation);
          break;
        case UserRole.rider:
          Get.offAllNamed(AppRoutes.riderNavigation);
          break;
        case UserRole.admin:
          Get.offAllNamed(AppRoutes.adminDashboard);
          break;
      }
    } finally {
      isVerifyingOtp.value = false;
    }
  }

  void _startResendCountdown() {
    _resendTimer?.cancel();
    resendCountdown.value = _resendCooldownSeconds;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendCountdown.value <= 1) {
        resendCountdown.value = 0;
        timer.cancel();
      } else {
        resendCountdown.value--;
      }
    });
  }
}
