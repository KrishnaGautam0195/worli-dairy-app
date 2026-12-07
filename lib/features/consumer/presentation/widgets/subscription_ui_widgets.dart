import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';

class SubscriptionQuantityStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final Key? decrementKey;
  final Key? incrementKey;

  const SubscriptionQuantityStepper({
    super.key,
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
    this.decrementKey,
    this.incrementKey,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepperIconButton(
            key: decrementKey,
            icon: Icons.remove_rounded,
            enabled: quantity > 1,
            onTap: onDecrement,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: BaseText(
              value: '$quantity',
              showTranslation: false,
              style: boldTextStyle(
                fontSize: fontSize20,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          _StepperIconButton(
            key: incrementKey,
            icon: Icons.add_rounded,
            enabled: true,
            onTap: onIncrement,
          ),
        ],
      ),
    );
  }
}

class _StepperIconButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _StepperIconButton({
    super.key,
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 38,
        width: 38,
        decoration: BoxDecoration(
          color: enabled ? AppColors.primary : AppColors.disabled,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 20,
          color: AppColors.surface,
        ),
      ),
    );
  }
}

class SubscriptionCutoffInfoBanner extends StatelessWidget {
  const SubscriptionCutoffInfoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 19,
            color: AppColors.info,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: BaseText(
              value:
                  'Changes made after 8:00 PM IST apply from the day after tomorrow.',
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

class SubscriptionConfirmationCard extends StatelessWidget {
  final String title;
  final String message;
  final String buttonText;
  final VoidCallback onDone;

  const SubscriptionConfirmationCard({
    super.key,
    required this.title,
    required this.message,
    this.buttonText = 'Done',
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.4)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_outline_rounded,
              size: 34,
              color: AppColors.success,
            ),
          ),
          const SizedBox(height: 16),
          BaseText(
            value: title,
            showTranslation: false,
            textAlign: TextAlign.center,
            style: boldTextStyle(
              fontSize: fontSize18,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          BaseText(
            value: message,
            showTranslation: false,
            textAlign: TextAlign.center,
            style: regularTextStyle(
              fontSize: fontSize14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          AppButton(
            key: const Key('subscription_confirmation_done_button'),
            text: buttonText,
            width: double.infinity,
            height: 46,
            borderRadius: 12,
            backgroundColor: AppColors.primary,
            textColor: AppColors.surface,
            onPressed: onDone,
          ),
        ],
      ),
    );
  }
}
