import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/base_view/base_view.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/font_sizes.dart';
import '../../core/utils/text_styles.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/base_text.dart';
import 'auth_controller.dart';
import 'auth_models.dart';
import 'supabase_auth_repository.dart';

class OtpVerificationScreen extends BaseView<AuthController> {
  OtpVerificationScreen({super.key});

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
        onPressed: controller.editPhoneNumber,
      ),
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
                minHeight: (constraints.maxHeight - 32).clamp(
                  0,
                  double.infinity,
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildOtpCard(context),
                      const SizedBox(height: 16),
                      _buildTestingHint(),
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

  Widget _buildOtpCard(BuildContext context) {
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
            value: 'Verify Your Number',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize22,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 4,
            children: [
              BaseText(
                value: 'Enter the 6-digit code sent to',
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize14,
                  color: AppColors.textSecondary,
                ),
              ),
              BaseText(
                value: controller.formattedPhone,
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize14,
                  color: AppColors.textPrimary,
                ),
              ),
              InkWell(
                key: const Key('edit_phone_button'),
                onTap: controller.editPhoneNumber,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  child: BaseText(
                    value: 'Edit',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.primary,
                    ).copyWith(decoration: TextDecoration.underline),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSixDigitOtpInput(context),
          const SizedBox(height: 12),
          Obx(() {
            if (controller.otpError.value.isNotEmpty) {
              return _buildStatusBanner(
                icon: Icons.error_outline_rounded,
                message: controller.otpError.value,
                color: AppColors.error,
              );
            }
            if (controller.otpSuccessMessage.value.isNotEmpty) {
              return _buildStatusBanner(
                icon: Icons.check_circle_outline_rounded,
                message: controller.otpSuccessMessage.value,
                color: AppColors.success,
              );
            }
            if (controller.resendNotice.value.isNotEmpty) {
              return _buildStatusBanner(
                icon: Icons.info_outline_rounded,
                message: controller.resendNotice.value,
                color: AppColors.info,
              );
            }
            return const SizedBox.shrink();
          }),
          const SizedBox(height: 20),
          Obx(
            () => AppButton(
              key: const Key('verify_otp_button'),
              text: 'Verify',
              width: double.infinity,
              height: 48,
              borderRadius: 12,
              backgroundColor: AppColors.primary,
              textColor: AppColors.surface,
              isLoading: controller.isVerifyingOtp.value,
              onPressed: controller.verifyOtp,
            ),
          ),
          const SizedBox(height: 16),
          Obx(() {
            final seconds = controller.resendCountdown.value;
            return Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                BaseText(
                  value: "Didn't receive the code? ",
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (seconds > 0)
                  BaseText(
                    value: 'Resend in ${seconds}s',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.disabled,
                    ),
                  )
                else
                  InkWell(
                    key: const Key('resend_otp_button'),
                    onTap: controller.resendOtp,
                    child: BaseText(
                      value: 'Resend OTP',
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSixDigitOtpInput(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).requestFocus(controller.otpFocusNode),
      child: Stack(
        alignment: Alignment.center,
        children: [
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller.otpController,
            builder: (context, value, _) {
              final text = value.text;
              return Obx(() {
                final hasError = controller.otpError.value.isNotEmpty;
                final hasSuccess =
                    controller.otpSuccessMessage.value.isNotEmpty;
                return Row(
                  children: List.generate(6, (index) {
                    final char = index < text.length ? text[index] : '';
                    final isCurrent = index == text.length && text.length < 6;
                    final borderColor = hasError
                        ? AppColors.inputError
                        : hasSuccess
                        ? AppColors.inputValid
                        : (isCurrent || char.isNotEmpty)
                        ? AppColors.inputFocused
                        : AppColors.inputBorder;
                    return Expanded(
                      child: Container(
                        height: 52,
                        margin: EdgeInsets.only(right: index < 5 ? 8 : 0),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.inputBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: borderColor,
                            width: (isCurrent || hasError || hasSuccess)
                                ? 1.5
                                : 1,
                          ),
                        ),
                        child: BaseText(
                          value: char,
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize20,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    );
                  }),
                );
              });
            },
          ),
          Opacity(
            opacity: 0.0,
            child: SizedBox(
              height: 52,
              child: TextField(
                key: const Key('otp_text_field'),
                focusNode: controller.otpFocusNode,
                controller: controller.otpController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                enableInteractiveSelection: false,
                onChanged: controller.onOtpChanged,
                onSubmitted: (_) => controller.verifyOtp(),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBanner({
    required IconData icon,
    required String message,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: BaseText(
              value: message,
              showTranslation: false,
              style: mediumTextStyle(fontSize: fontSize13, color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestingHint() {
    final isSandboxConsumer =
        SupabaseAuthRepository.defaultUseConsumerSandboxEdgeFunction &&
        controller.selectedRole == UserRole.consumer;
    final hintText = isSandboxConsumer
        ? 'Sandbox Demo Hint: Allowlisted Consumer demo numbers accept OTP ${AuthController.demoSandboxOtp}.'
        : 'Enter the 6-digit OTP sent to your registered mobile number (or configured Supabase test OTP).';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: AppColors.info,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: BaseText(
              value: hintText,
              showTranslation: false,
              style: mediumTextStyle(
                fontSize: fontSize13,
                color: AppColors.info,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
