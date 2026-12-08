import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/font_sizes.dart';
import '../../../core/utils/text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/base_text.dart';
import '../presentation/widgets/worli_dairy_logo.dart';
import 'admin_auth_service.dart';
import 'admin_login_controller.dart';

class AdminLoginScreen extends GetView<AdminLoginController> {
  const AdminLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 460;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 16 : 24,
                vertical: 28,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 56).clamp(
                    0,
                    double.infinity,
                  ),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Container(
                      padding: EdgeInsets.all(isCompact ? 20 : 28),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildBrandHeader(),
                          const SizedBox(height: 22),
                          BaseText(
                            value: 'Admin Sign In',
                            showTranslation: false,
                            style: boldTextStyle(
                              fontSize: fontSize22,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          BaseText(
                            value:
                                'Sign in to manage Worli Dairy products, '
                                'customers, demand, and daily routes.',
                            showTranslation: false,
                            style: regularTextStyle(
                              fontSize: fontSize13,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 20),
                          TextField(
                            key: const Key('admin_login_email_field'),
                            controller: controller.emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            style: mediumTextStyle(
                              fontSize: fontSize14,
                              color: AppColors.textPrimary,
                            ),
                            decoration: _inputDecoration(
                              label: 'Admin Email',
                              hint: AdminMockAuthService.demoEmail,
                              icon: Icons.email_outlined,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Obx(
                            () => TextField(
                              key: const Key('admin_login_password_field'),
                              controller: controller.passwordController,
                              obscureText: controller.obscurePassword.value,
                              onSubmitted: (_) => controller.submitLogin(),
                              style: mediumTextStyle(
                                fontSize: fontSize14,
                                color: AppColors.textPrimary,
                              ),
                              decoration: _inputDecoration(
                                label: 'Password',
                                hint: 'Enter mock password',
                                icon: Icons.lock_outline_rounded,
                                suffixIcon: IconButton(
                                  key: const Key(
                                    'admin_login_toggle_password',
                                  ),
                                  onPressed:
                                      controller.togglePasswordVisibility,
                                  icon: Icon(
                                    controller.obscurePassword.value
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    color: AppColors.textSecondary,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Obx(() {
                            final error = controller.errorMessage.value;
                            if (error == null) {
                              return const SizedBox.shrink();
                            }
                            return Container(
                              margin: const EdgeInsets.only(top: 12),
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(
                                color: AppColors.error.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppColors.error.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    size: 18,
                                    color: AppColors.error,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: BaseText(
                                      value: error,
                                      showTranslation: false,
                                      style: semiBoldTextStyle(
                                        fontSize: fontSize12,
                                        color: AppColors.error,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          const SizedBox(height: 18),
                          Obx(
                            () => AppButton(
                              key: const Key('admin_login_submit_button'),
                              text: 'Sign In to Admin Console',
                              width: double.infinity,
                              height: 48,
                              borderRadius: 12,
                              isLoading: controller.isSubmitting.value,
                              onPressed: controller.submitLogin,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _MockCredentialsBanner(
                            onFillDemo: controller.fillDemoCredentials,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBrandHeader() {
    return Row(
      children: [
        const WorliDairyLogo(
          key: Key('admin_login_logo'),
          size: 48,
          borderRadius: 12,
          padding: 6,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BaseText(
                value: 'Worli Dairy',
                showTranslation: false,
                style: extraBoldTextStyle(
                  fontSize: fontSize18,
                  color: AppColors.primary,
                ),
              ),
              Container(
                margin: const EdgeInsets.only(top: 3),
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: BaseText(
                  value: 'Admin Web Portal',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize11,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, size: 20, color: AppColors.primary),
      suffixIcon: suffixIcon,
      labelStyle: regularTextStyle(
        fontSize: fontSize13,
        color: AppColors.textSecondary,
      ),
      hintStyle: regularTextStyle(
        fontSize: fontSize13,
        color: AppColors.disabled,
      ),
      filled: true,
      fillColor: AppColors.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }
}

class _MockCredentialsBanner extends StatelessWidget {
  const _MockCredentialsBanner({required this.onFillDemo});

  final VoidCallback onFillDemo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: BaseText(
                  value: 'Mock Credentials (Static UI Phase)',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              TextButton(
                key: const Key('admin_fill_demo_credentials'),
                onPressed: onFillDemo,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Fill Demo',
                  style: boldTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          BaseText(
            value:
                'Email: ${AdminMockAuthService.demoEmail}\n'
                'Password: ${AdminMockAuthService.demoPassword}',
            showTranslation: false,
            style: mediumTextStyle(
              fontSize: fontSize12,
              color: AppColors.textPrimary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 5),
          BaseText(
            value:
                'Client-side UI preview only — not real security. Server-side '
                'authentication and role checks will be enforced in production.',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize11,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
