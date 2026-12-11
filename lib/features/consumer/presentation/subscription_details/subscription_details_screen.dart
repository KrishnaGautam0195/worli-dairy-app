import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/consumer_models.dart';
import '../widgets/consumer_dashboard_widgets.dart';
import 'subscription_details_controller.dart';

class ConsumerSubscriptionDetailsScreen
    extends BaseView<ConsumerSubscriptionDetailsController> {
  ConsumerSubscriptionDetailsScreen({super.key});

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
        value: 'Subscription Details',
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
        final sub = controller.subscription.value;
        if (sub == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: BaseText(
                value: 'Subscription details are unavailable.',
                showTranslation: false,
                style: mediumTextStyle(
                  fontSize: fontSize15,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          );
        }

        final isCancelled = sub.status == SubscriptionRecordStatus.cancelled;
        final isPaused = sub.status == SubscriptionRecordStatus.paused;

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
                              height: 54,
                              width: 54,
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: const Icon(
                                Icons.local_drink_rounded,
                                size: 26,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  BaseText(
                                    value: sub.productName,
                                    showTranslation: false,
                                    style: boldTextStyle(
                                      fontSize: fontSize17,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  BaseText(
                                    value: sub.productUnit,
                                    showTranslation: false,
                                    style: regularTextStyle(
                                      fontSize: fontSize13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: sub.status.color.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: BaseText(
                                value: sub.status.label,
                                showTranslation: false,
                                style: semiBoldTextStyle(
                                  fontSize: fontSize11,
                                  color: sub.status.color,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(height: 1, color: AppColors.border),
                        const SizedBox(height: 14),
                        _detailRow(
                          'Quantity',
                          '${sub.quantity} ${sub.productUnit}'.trim(),
                        ),
                        _detailRow('Frequency', sub.frequency.label),
                        if (sub.weekdayNames.isNotEmpty)
                          _detailRow(
                            'Selected Weekdays',
                            sub.weekdayNames.join(', '),
                          ),
                        _detailRow(
                          'Start Date',
                          IstTimeUtils.formatDisplayDate(sub.startDate),
                        ),
                        if (sub.pausedUntil != null)
                          _detailRow(
                            'Paused Until',
                            IstTimeUtils.formatDisplayDate(sub.pausedUntil),
                          ),
                        if (sub.cancelledEffectiveDate != null)
                          _detailRow(
                            'Cancelled Effective',
                            IstTimeUtils.formatDisplayDate(
                              sub.cancelledEffectiveDate,
                            ),
                          ),
                        if (sub.addressSummary != null &&
                            sub.addressSummary!.isNotEmpty)
                          _detailRow('Delivery Address', sub.addressSummary!),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildCutoffBanner(controller.cutoffExplanation),
                  if (controller.actionSuccessMessage.value != null) ...[
                    const SizedBox(height: 12),
                    _buildStatusBanner(
                      controller.actionSuccessMessage.value!,
                      AppColors.delivered,
                    ),
                  ],
                  if (controller.actionError.value != null) ...[
                    const SizedBox(height: 12),
                    _buildStatusBanner(
                      controller.actionError.value!,
                      AppColors.error,
                    ),
                  ],
                  if (!isCancelled) ...[
                    const SizedBox(height: 20),
                    BaseText(
                      value: 'Manage Subscription',
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _ManageActionTile(
                      key: const Key('details_change_quantity_button'),
                      icon: Icons.exposure_plus_1_rounded,
                      title: 'Change Quantity',
                      subtitle: 'Adjust the number of units per delivery.',
                      onTap: controller.openChangeQuantity,
                    ),
                    const SizedBox(height: 10),
                    _ManageActionTile(
                      key: const Key('details_skip_tomorrow_button'),
                      icon: Icons.event_busy_outlined,
                      title: 'Skip a Delivery',
                      subtitle: 'Skip an eligible upcoming delivery date.',
                      onTap: controller.openSkipDelivery,
                    ),
                    const SizedBox(height: 10),
                    _ManageActionTile(
                      key: const Key('details_pause_button'),
                      icon: Icons.pause_circle_outline_rounded,
                      title: 'Pause for Date Range',
                      subtitle: 'Temporarily pause deliveries for vacation.',
                      onTap: controller.openPauseSubscription,
                    ),
                    if (isPaused) ...[
                      const SizedBox(height: 10),
                      _ManageActionTile(
                        key: const Key('details_resume_button'),
                        icon: Icons.play_circle_outline_rounded,
                        title: 'Resume Subscription',
                        subtitle: 'Resume paused morning deliveries.',
                        onTap: () => _confirmResume(context),
                      ),
                    ],
                    const SizedBox(height: 10),
                    _ManageActionTile(
                      key: const Key('details_cancel_button'),
                      icon: Icons.cancel_outlined,
                      title: 'Cancel Subscription',
                      subtitle: 'Stop future recurring deliveries.',
                      onTap: () => _confirmCancel(context),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Future<void> _confirmResume(BuildContext context) async {
    final earliest = controller.earliestEligibleDate;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Resume Subscription?'),
        content: Text(
          '${controller.cutoffExplanation}\n\n'
          'Requested effective date: ${IstTimeUtils.formatDisplayDate(earliest)}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Confirm Resume'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.resumeSubscription(effectiveDate: earliest);
    }
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final earliest = controller.earliestEligibleDate;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Subscription?'),
        content: Text(
          '${controller.cutoffExplanation}\n\n'
          'Requested effective date: ${IstTimeUtils.formatDisplayDate(earliest)}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep Subscription'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Confirm Cancel',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.cancelSubscription(effectiveDate: earliest);
    }
  }

  Widget _buildCutoffBanner(String text) {
    return Container(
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
            size: 18,
            color: AppColors.info,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: BaseText(
              value: text,
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize12,
                color: AppColors.textPrimary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBanner(String msg, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: BaseText(
        value: msg,
        showTranslation: false,
        style: mediumTextStyle(fontSize: fontSize13, color: color),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132,
            child: BaseText(
              value: label,
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: BaseText(
              value: value,
              showTranslation: false,
              style: semiBoldTextStyle(
                fontSize: fontSize13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ManageActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ManageActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 22, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BaseText(
                      value: title,
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    BaseText(
                      value: subtitle,
                      showTranslation: false,
                      style: regularTextStyle(
                        fontSize: fontSize12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
