import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/wallet_presentation_item.dart';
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
        value: 'Payment Review',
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
      child: Obx(() {
        switch (controller.currentState.value) {
          case PaymentResultState.review:
            return _buildReviewState();
          case PaymentResultState.success:
            return _buildResultState(
              icon: Icons.check_circle_outline_rounded,
              color: AppColors.paymentSuccess,
              title: 'Payment Successful (Preview)',
              message:
                  'Visual confirmation only for ₹${controller.amount} via ${controller.paymentMethod.label}. No real payment was processed or credited to your wallet.',
              primaryLabel: 'Back to Wallet',
              onPrimaryTap: controller.backToWallet,
            );
          case PaymentResultState.failed:
            return _buildResultState(
              icon: Icons.error_outline_rounded,
              color: AppColors.paymentFailed,
              title: 'Payment Failed (Preview)',
              message:
                  'Visual failure state preview. No charge was made and your wallet remains unchanged.',
              primaryLabel: 'Try Again',
              onPrimaryTap: () =>
                  controller.showState(PaymentResultState.review),
              secondaryLabel: 'Back to Wallet',
              onSecondaryTap: controller.backToWallet,
            );
          case PaymentResultState.pending:
            return _buildResultState(
              icon: Icons.hourglass_top_rounded,
              color: AppColors.paymentPending,
              title: 'Payment Pending (Preview)',
              message:
                  'Visual pending state preview. Real payment status checks will be handled when Razorpay and the backend are connected.',
              primaryLabel: 'Back to Wallet',
              onPrimaryTap: controller.backToWallet,
              secondaryLabel: 'Review Again',
              onSecondaryTap: () =>
                  controller.showState(PaymentResultState.review),
            );
        }
      }),
    );
  }

  Widget _buildReviewState() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConsumerDashboardCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          height: 46,
                          width: 46,
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            controller.paymentMethod.icon,
                            size: 24,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              BaseText(
                                value: 'Review Recharge Details',
                                showTranslation: false,
                                style: boldTextStyle(
                                  fontSize: fontSize17,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              BaseText(
                                value: 'Static payment review preview',
                                showTranslation: false,
                                style: regularTextStyle(
                                  fontSize: fontSize12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1, color: AppColors.border),
                    const SizedBox(height: 14),
                    _row('Recharge Amount', '₹${controller.amount}'),
                    _row('Payment Method', controller.paymentMethod.label),
                    _row('Offer / Savings', '— (Placeholder)'),
                    _row('Total Payable', '₹${controller.amount}'),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.info.withValues(alpha: 0.28),
                  ),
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
                        value:
                            'Presentation-only review: Razorpay is not launched and no wallet credit occurs. Preview the result states below.',
                        showTranslation: false,
                        style: mediumTextStyle(
                          fontSize: fontSize13,
                          color: AppColors.info,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              AppButton(
                key: const Key('payment_preview_success_button'),
                text: 'Preview Success State',
                width: double.infinity,
                height: 46,
                borderRadius: 12,
                backgroundColor: AppColors.paymentSuccess,
                textColor: AppColors.surface,
                onPressed: () =>
                    controller.showState(PaymentResultState.success),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        key: const Key('payment_preview_pending_button'),
                        onPressed: () =>
                            controller.showState(PaymentResultState.pending),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.paymentPending,
                          side: const BorderSide(
                            color: AppColors.paymentPending,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: BaseText(
                          value: 'Preview Pending',
                          showTranslation: false,
                          style: semiBoldTextStyle(
                            fontSize: fontSize13,
                            color: AppColors.paymentPending,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        key: const Key('payment_preview_failed_button'),
                        onPressed: () =>
                            controller.showState(PaymentResultState.failed),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.paymentFailed,
                          side: const BorderSide(
                            color: AppColors.paymentFailed,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: BaseText(
                          value: 'Preview Failed',
                          showTranslation: false,
                          style: semiBoldTextStyle(
                            fontSize: fontSize13,
                            color: AppColors.paymentFailed,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultState({
    required IconData icon,
    required Color color,
    required String title,
    required String message,
    required String primaryLabel,
    required VoidCallback onPrimaryTap,
    String? secondaryLabel,
    VoidCallback? onSecondaryTap,
  }) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: ConsumerDashboardCard(
            padding: const EdgeInsets.all(24),
            borderColor: color.withValues(alpha: 0.4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 64,
                  width: 64,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 36, color: color),
                ),
                const SizedBox(height: 16),
                BaseText(
                  value: title,
                  showTranslation: false,
                  textAlign: TextAlign.center,
                  style: boldTextStyle(
                    fontSize: fontSize19,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                BaseText(
                  value: message,
                  showTranslation: false,
                  textAlign: TextAlign.center,
                  style: regularTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 22),
                AppButton(
                  key: const Key('payment_result_primary_button'),
                  text: primaryLabel,
                  width: double.infinity,
                  height: 46,
                  borderRadius: 12,
                  backgroundColor: AppColors.primary,
                  textColor: AppColors.surface,
                  onPressed: onPrimaryTap,
                ),
                if (secondaryLabel != null && onSecondaryTap != null) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton(
                      key: const Key('payment_result_secondary_button'),
                      onPressed: onSecondaryTap,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: BaseText(
                        value: secondaryLabel,
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: BaseText(
              value: label,
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          BaseText(
            value: value,
            showTranslation: false,
            style: semiBoldTextStyle(
              fontSize: fontSize13,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
