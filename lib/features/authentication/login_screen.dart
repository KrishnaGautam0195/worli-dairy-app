import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/base_view/base_view.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/font_sizes.dart';
import '../../core/utils/text_styles.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_fields.dart';
import '../../core/widgets/base_text.dart';
import '../../gen/assets.gen.dart';
import 'auth_controller.dart';
import 'auth_models.dart';

class LoginScreen extends BaseView<AuthController> {
  LoginScreen({super.key});

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  PreferredSizeWidget? appBar() {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      surfaceTintColor: AppColors.background,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_rounded,
          color: AppColors.textPrimary,
        ),
        onPressed: () => Get.back(),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    controller.selectedRole == UserRole.consumer
                        ? Icons.shopping_bag_outlined
                        : Icons.delivery_dining_rounded,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  BaseText(
                    value: controller.selectedRole.label,
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget body(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - 32).clamp(0, double.infinity),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildBrandHeader(),
                          const SizedBox(height: 24),
                          _buildLoginCard(),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _buildTermsFooter(),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBrandHeader() {
    return Column(
      children: [
        Container(
          height: 76,
          width: 76,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Image.asset(
            Assets.images.worliDairyAppLogo.path,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.local_drink_rounded,
                size: 40,
                color: AppColors.primary,
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        BaseText(
          value: 'Worli Dairy',
          showTranslation: false,
          textAlign: TextAlign.center,
          style: extraBoldTextStyle(
            fontSize: fontSize22,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText(
            value: 'Welcome Back!',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize22,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          BaseText(
            value: controller.selectedRole.loginSubtitle,
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 22),
          Obx(() {
            final errorText = controller.phoneError.value;
            return ViewForTextField(
              fieldLabel: 'Mobile Number',
              child: AppTextField(
                key: const Key('phone_text_field'),
                controller: controller.phoneController,
                hintText: 'Enter 10-digit mobile number',
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                textLengthLimit: 10,
                filled: true,
                fillColor: AppColors.inputBackground,
                validateText: errorText,
                isShowError: errorText.isNotEmpty,
                onChanged: controller.onPhoneChanged,
                onFieldSubmitted: (_) => controller.submitPhoneNumber(),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 0,
                  minHeight: 48,
                ),
                prefixIcon: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  margin: const EdgeInsets.only(right: 10),
                  decoration: const BoxDecoration(
                    border: Border(
                      right: BorderSide(color: AppColors.inputBorder),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BaseText(
                        value: '+91',
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 22),
          Obx(
            () => AppButton(
              key: const Key('login_continue_button'),
              text: 'Continue',
              width: double.infinity,
              height: 48,
              borderRadius: 12,
              backgroundColor: AppColors.primary,
              textColor: AppColors.surface,
              isLoading: controller.isRequestingOtp.value,
              onPressed: controller.submitPhoneNumber,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTermsFooter() {
    return BaseText(
      value:
          'By continuing, you agree to Worli Dairy Terms of Service and Privacy Policy.',
      showTranslation: false,
      textAlign: TextAlign.center,
      style: regularTextStyle(
        fontSize: fontSize12,
        color: AppColors.textSecondary,
      ),
    );
  }
}
