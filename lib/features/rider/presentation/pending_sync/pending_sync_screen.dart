import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/rider_sync_status_models.dart';
import '../widgets/rider_sync_status_widgets.dart';
import 'pending_sync_controller.dart';

class RiderPendingSyncScreen extends BaseView<RiderPendingSyncController> {
  RiderPendingSyncScreen({super.key});

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  PreferredSizeWidget? appBar() {
    return AppBar(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        key: const Key('pending_sync_back_button'),
        tooltip: 'Back to Dashboard',
        onPressed: controller.backToDashboard,
        icon: const Icon(
          Icons.arrow_back_rounded,
          color: AppColors.textPrimary,
        ),
      ),
      title: BaseText(
        value: 'Pending Sync',
        showTranslation: false,
        style: boldTextStyle(
          fontSize: fontSize22,
          color: AppColors.textPrimary,
        ),
      ),
      actions: [
        TextButton(
          key: const Key('pending_sync_reset_button'),
          onPressed: controller.resetSampleQueue,
          child: Text(
            'Reset',
            style: semiBoldTextStyle(
              fontSize: fontSize13,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget body(BuildContext context) {
    return SafeArea(
      top: false,
      child: Obx(() {
        final items = controller.queueItems.toList();
        final outcome = controller.simulatedOutcome.value;
        final feedback = controller.syncFeedbackMessage.value;
        final feedbackIsError = controller.syncFeedbackIsError.value;
        // Read observable set length to subscribe Obx to item expand toggles.
        final _ = controller.expandedRefs.length;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RiderPendingSyncSummaryCard(
                    pendingCount: controller.pendingCount,
                    syncedCount: controller.syncedCount,
                    failedCount: controller.failedCount,
                    lastSyncTime: controller.lastSyncTime.value,
                    connectionStatus: controller.connectionStatus,
                  ),
                  const SizedBox(height: 12),
                  const RiderDuplicatePreventionNoticeCard(),
                  const SizedBox(height: 14),
                  BaseText(
                    value: 'Retry Demonstration Mode',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: RiderSimulatedRetryOutcome.values.map((mode) {
                      final isSelected = mode == outcome;
                      return InkWell(
                        key: Key('sync_outcome_${mode.name}'),
                        onTap: () => controller.setSimulatedOutcome(mode),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                          ),
                          child: BaseText(
                            value: mode.label,
                            showTranslation: false,
                            style: semiBoldTextStyle(
                              fontSize: fontSize12,
                              color: isSelected
                                  ? AppColors.surface
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    key: const Key('pending_sync_retry_button'),
                    text: 'Retry Sync',
                    width: double.infinity,
                    height: 48,
                    borderRadius: 12,
                    leadingIcon: const Icon(
                      Icons.sync_rounded,
                      size: 19,
                      color: AppColors.surface,
                    ),
                    onPressed: controller.retrySync,
                  ),
                  if (feedback != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      key: const Key('pending_sync_feedback_banner'),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (feedbackIsError
                                ? AppColors.notDelivered
                                : AppColors.delivered)
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: (feedbackIsError
                                  ? AppColors.notDelivered
                                  : AppColors.delivered)
                              .withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            feedbackIsError
                                ? Icons.error_outline_rounded
                                : Icons.check_circle_outline_rounded,
                            size: 19,
                            color: feedbackIsError
                                ? AppColors.notDelivered
                                : AppColors.delivered,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: BaseText(
                              value: feedback,
                              showTranslation: false,
                              style: semiBoldTextStyle(
                                fontSize: fontSize13,
                                color: feedbackIsError
                                    ? AppColors.notDelivered
                                    : AppColors.delivered,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: BaseText(
                          value: 'Queued Delivery Actions',
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize16,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      BaseText(
                        value: '${items.length} unique entries',
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: RiderQueuedActionCard(
                        item: item,
                        isExpanded: controller.isExpanded(item.localReference),
                        onToggleExpand: () =>
                            controller.toggleExpanded(item.localReference),
                        onViewDetails: () =>
                            controller.openActionDetails(item),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
