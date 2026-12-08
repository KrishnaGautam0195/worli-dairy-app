import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import 'admin_auth_service.dart';

class AdminLoginController extends GetxController {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final RxBool obscurePassword = true.obs;
  final RxBool isSubmitting = false.obs;
  final RxnString errorMessage = RxnString();

  AdminMockAuthService get _authService => Get.find<AdminMockAuthService>();

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void fillDemoCredentials() {
    emailController.text = AdminMockAuthService.demoEmail;
    passwordController.text = AdminMockAuthService.demoPassword;
    errorMessage.value = null;
  }

  Future<void> submitLogin() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || !email.contains('@')) {
      errorMessage.value = 'Please enter a valid admin email address.';
      return;
    }
    if (password.isEmpty) {
      errorMessage.value = 'Please enter your password.';
      return;
    }

    isSubmitting.value = true;
    errorMessage.value = null;

    final success = await _authService.login(
      email: email,
      password: password,
    );

    isSubmitting.value = false;

    if (!success) {
      errorMessage.value =
          'Invalid mock credentials. Use ${AdminMockAuthService.demoEmail} '
          'and ${AdminMockAuthService.demoPassword}.';
      return;
    }

    Get.offAllNamed(AppRoutes.adminDashboard);
  }
}
