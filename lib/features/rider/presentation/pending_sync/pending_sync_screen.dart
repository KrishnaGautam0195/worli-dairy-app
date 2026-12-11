import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../widgets/rider_route_widgets.dart';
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
        value: 'Offline & Pending Sync',
        showTranslation: false,
        style: boldTextStyle(
          fontSize: fontSize22,
          color: AppColors.textPrimary,
        ),
      ),
      actions: [
        IconButton(
          key: const Key('pending_sync_refresh_button'),
          tooltip: 'Refresh Server Status',
          onPressed: controller.refreshServerReconciliation,
          icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
        ),
      ],
    );
  }

  @override
  Widget body(BuildContext context) {
    return SafeArea(
      top: false,
      child: Obx(() {
        final localItems = controller.localItems;
        final serverItems = controller.serverEvents.toList();
        final feedback = controller.syncFeedbackMessage;
        final feedbackIsError = controller.syncFeedbackIsError;
        // Read observable set length to subscribe Obx to item expand toggles.
        final _ = controller.expandedIds.length;

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: controller.refreshServerReconciliation,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RiderPendingSyncSummaryCard(
                      pendingCount: controller.pendingCount,
                      awaitingReconciliationCount:
                          controller.awaitingReconciliationCount,
                      syncedCount: controller.syncedCount,
                      failedOrConflictCount: controller.failedOrConflictCount,
                      lastSyncTime: controller.lastSyncTime,
                      connectionStatus: controller.connectionStatus,
                    ),
                    const SizedBox(height: 12),
                    const RiderDuplicatePreventionNoticeCard(),
                    const SizedBox(height: 14),
                    AppButton(
                      key: const Key('pending_sync_retry_button'),
                      text: controller.isSyncing
                          ? 'Synchronizing...'
                          : 'Retry Sync Now',
                      height: 50,
                      borderRadius: 14,
                      isLoading: controller.isSyncing,
                      onPressed: controller.isSyncing
                          ? null
                          : controller.retrySync,
                    ),
                    if (controller.syncedCount > 0) ...[
                      const SizedBox(height: 8),
                      TextButton(
                        key: const Key('pending_sync_clear_synced_button'),
                        onPressed: controller.clearConfirmedSynced,
                        child: Text(
                          'Clear Confirmed Local Entries',
                          style: semiBoldTextStyle(
                            fontSize: fontSize13,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                    if (feedback != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        key: const Key('pending_sync_feedback_banner'),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color:
                              (feedbackIsError
                                      ? AppColors.notDelivered
                                      : AppColors.delivered)
                                  .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color:
                                (feedbackIsError
                                        ? AppColors.notDelivered
                                        : AppColors.delivered)
                                    .withValues(alpha: 0.4),
                          ),
                        ),
                        child: BaseText(
                          value: feedback,
                          showTranslation: false,
                          style: semiBoldTextStyle(
                            fontSize: fontSize13,
                            color: feedbackIsError
                                ? AppColors.notDelivered
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    BaseText(
                      value: 'Local Offline Queue (${localItems.length})',
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (localItems.isEmpty)
                      const RiderRouteMessageStateCard(
                        icon: Icons.cloud_done_outlined,
                        title: 'No locally queued actions',
                        description: 'Delivery actions captured while offline will be saved here with a unique client_event_id and synced safely when connected.',
                        badgeText: 'Local Queue Empty',
                      )
                    else
                      ...localItems.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: RiderQueuedEventCard(
                            item: item,
                            isExpanded: controller.isExpanded(
                              item.clientEventId,
                            ),
                            onToggleExpand: () =>
                                controller.toggleExpanded(item.clientEventId),
                            onViewDetails: () =>
                                controller.openActionDetails(item),
                          ),
                        ),
                      ),
                    if (serverItems.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      BaseText(
                        value:
                            'Server Offline Events & Reconciliation (${serverItems.length})',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize16,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...serverItems.map(
                        (ev) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: RiderServerOfflineEventCard(event: ev),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
