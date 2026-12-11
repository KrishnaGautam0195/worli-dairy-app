import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../widgets/consumer_dashboard_widgets.dart';
import 'payment_review_controller.dart';

class ConsumerPaymentReviewScreen
    extends BaseView<ConsumerPaymentReviewController> {
  ConsumerPaymentReviewScreen({super.key});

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
        value: 'Payment Status',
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
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ConsumerDashboardCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 40,
                    color: AppColors.info,
                  ),
                  const SizedBox(height: 12),
                  BaseText(
                    value: 'Online Payments Disabled',
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize17,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  BaseText(
                    value: 'Online payment processing is not enabled in this phase. No simulated payment or wallet credit can be performed.',
                    showTranslation: false,
                    textAlign: TextAlign.center,
                    style: regularTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 18),
                  AppButton(
                    text: 'Return',
                    width: double.infinity,
                    height: 44,
                    borderRadius: 12,
                    backgroundColor: AppColors.primary,
                    textColor: AppColors.surface,
                    onPressed: Get.back,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
