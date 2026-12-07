import 'package:flutter/material.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../widgets/consumer_dashboard_widgets.dart';
import 'about_legal_controller.dart';

class ConsumerAboutLegalScreen extends BaseView<ConsumerAboutLegalController> {
  ConsumerAboutLegalScreen({super.key});

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  PreferredSizeWidget? appBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.surface,
      elevation: 0,
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
      title: BaseText(
        value: 'About & Legal',
        showTranslation: false,
        style: boldTextStyle(
          fontSize: fontSize18,
          color: AppColors.textPrimary,
        ),
      ),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1, color: AppColors.border),
      ),
    );
  }

  @override
  Widget body(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConsumerDashboardCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BaseText(
                        value: 'About Worli Dairy',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize17,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      BaseText(
                        value:
                            'Worli Dairy delivers fresh morning milk and dairy essentials through scheduled subscriptions, prepaid wallet management, and doorstep delivery.',
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize13,
                          color: AppColors.textSecondary,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: BaseText(
                          value: 'App Version: — (Placeholder)',
                          showTranslation: false,
                          style: mediumTextStyle(
                            fontSize: fontSize12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ConsumerDashboardCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BaseText(
                        value: 'Privacy Policy',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      BaseText(
                        value:
                            'Privacy Policy placeholder — official policy text will be linked here.',
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ConsumerDashboardCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BaseText(
                        value: 'Terms and Conditions',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      BaseText(
                        value:
                            'Terms and Conditions placeholder — official service terms will be linked here.',
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                AppButton(
                  key: const Key('about_logout_button'),
                  text: 'Logout',
                  width: double.infinity,
                  height: 48,
                  borderRadius: 12,
                  backgroundColor: AppColors.error,
                  textColor: AppColors.surface,
                  leadingIcon: const Icon(
                    Icons.logout_rounded,
                    size: 18,
                    color: AppColors.surface,
                  ),
                  onPressed: controller.logout,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
