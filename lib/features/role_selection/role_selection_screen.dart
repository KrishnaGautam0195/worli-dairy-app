import 'package:flutter/material.dart';

import '../../core/base_view/base_view.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/font_sizes.dart';
import '../../core/utils/text_styles.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/base_text.dart';
import '../../gen/assets.gen.dart';
import 'role_selection_controller.dart';

class RoleSelectionScreen extends BaseView<RoleSelectionController> {
  RoleSelectionScreen({super.key});

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  Widget body(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - 40).clamp(0, double.infinity),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 28),
                      _buildMainSection(),
                      const SizedBox(height: 28),
                      _buildFooter(),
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

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          height: 86,
          width: 86,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Image.asset(
            Assets.images.worliDairyAppLogo.path,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.local_drink_rounded,
                size: 44,
                color: AppColors.primary,
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Worli ',
                style: extraBoldTextStyle(
                  fontSize: fontSize28,
                  color: AppColors.textPrimary,
                ).copyWith(letterSpacing: -0.6, height: 1.1),
              ),
              TextSpan(
                text: 'Dairy',
                style: extraBoldTextStyle(
                  fontSize: fontSize28,
                  color: AppColors.primary,
                ).copyWith(letterSpacing: -0.6, height: 1.1),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 5),
            Container(
              width: 14,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 20,
                width: 20,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.35),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.wb_sunny_rounded,
                  size: 12,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: BaseText(
                  value: 'Freshness delivered every day',
                  textAlign: TextAlign.center,
                  style: boldTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.primary,
                  ).copyWith(letterSpacing: 0.3),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMainSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 24,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: BaseText(
                value: 'Welcome!',
                style: extraBoldTextStyle(
                  fontSize: fontSize22,
                  color: AppColors.textPrimary,
                ).copyWith(letterSpacing: -0.3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        BaseText(
          value: 'Choose how you want to continue',
          style: mediumTextStyle(
            fontSize: fontSize14,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 20),
        _RoleOptionCard(
          icon: Icons.shopping_bag_outlined,
          title: "I'm a Consumer",
          description: 'Manage subscriptions, orders and wallet',
          buttonText: 'Continue as Consumer',
          onPressed: controller.onConsumerSelected,
        ),
        const SizedBox(height: 16),
        _RoleOptionCard(
          icon: Icons.delivery_dining_rounded,
          title: "I'm a Rider",
          description: 'Manage routes and daily deliveries',
          buttonText: 'Continue as Rider',
          onPressed: controller.onRiderSelected,
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: BaseText(
        value: 'Fresh milk. Happy mornings.',
        textAlign: TextAlign.center,
        style: mediumTextStyle(
          fontSize: fontSize12,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _RoleOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String buttonText;
  final VoidCallback onPressed;

  const _RoleOptionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.buttonText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: AppColors.primary,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BaseText(
                      value: title,
                      style: semiBoldTextStyle(
                        fontSize: fontSize17,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    BaseText(
                      value: description,
                      style: regularTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppButton(
            text: buttonText,
            width: double.infinity,
            height: 46,
            borderRadius: 12,
            backgroundColor: AppColors.primary,
            textColor: AppColors.surface,
            trailingIcon: const Icon(
              Icons.arrow_forward_rounded,
              size: 18,
              color: AppColors.surface,
            ),
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}
