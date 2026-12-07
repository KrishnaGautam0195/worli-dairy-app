import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/rider_sync_status_models.dart';

/// Compact network & sync status strip placed at the top of Rider Dashboard.
class RiderDashboardSyncBar extends StatelessWidget {
  const RiderDashboardSyncBar({
    super.key,
    required this.syncState,
    required this.onSelectState,
    required this.onOpenPendingSync,
  });

  final RiderNetworkSyncState syncState;
  final ValueChanged<RiderNetworkSyncState> onSelectState;
  final VoidCallback onOpenPendingSync;

  @override
  Widget build(BuildContext context) {
    final isOffline = syncState == RiderNetworkSyncState.offline;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  key: const Key('dashboard_sync_indicator'),
                  onTap: onOpenPendingSync,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: syncState.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: syncState.color.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(syncState.icon, size: 17, color: syncState.color),
                        const SizedBox(width: 7),
                        Expanded(
                          child: BaseText(
                            value: syncState.label,
                            showTranslation: false,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: semiBoldTextStyle(
                              fontSize: fontSize12,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                key: const Key('dashboard_open_pending_sync_button'),
                onTap: onOpenPendingSync,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.sync_alt_rounded,
                        size: 15,
                        color: AppColors.surface,
                      ),
                      const SizedBox(width: 4),
                      BaseText(
                        value: 'Pending Sync',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize11,
                          color: AppColors.surface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              PopupMenuButton<RiderNetworkSyncState>(
                key: const Key('dashboard_sync_state_menu'),
                tooltip: 'Preview Sync State',
                onSelected: onSelectState,
                color: AppColors.surface,
                icon: const Icon(
                  Icons.tune_rounded,
                  size: 19,
                  color: AppColors.primary,
                ),
                itemBuilder: (context) => RiderNetworkSyncState.values
                    .map(
                      (state) => PopupMenuItem<RiderNetworkSyncState>(
                        key: Key('sync_menu_option_${state.name}'),
                        value: state,
                        child: Row(
                          children: [
                            Icon(state.icon, size: 17, color: state.color),
                            const SizedBox(width: 8),
                            Flexible(
                              child: BaseText(
                                value: state.label,
                                showTranslation: false,
                                style: mediumTextStyle(
                                  fontSize: fontSize12,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
          if (isOffline) ...[
            const SizedBox(height: 8),
            Container(
              key: const Key('dashboard_offline_banner'),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.accent),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.wifi_off_rounded,
                      size: 16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: BaseText(
                      value:
                          "You're offline. Your delivery updates will sync automatically when you're connected again.",
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize12,
                        color: AppColors.textPrimary,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Top summary card on the Pending Sync screen.
class RiderPendingSyncSummaryCard extends StatelessWidget {
  const RiderPendingSyncSummaryCard({
    super.key,
    required this.pendingCount,
    required this.syncedCount,
    required this.failedCount,
    required this.lastSyncTime,
    required this.connectionStatus,
  });

  final int pendingCount;
  final int syncedCount;
  final int failedCount;
  final String lastSyncTime;
  final RiderNetworkSyncState connectionStatus;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.14),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  connectionStatus.icon,
                  size: 16,
                  color: AppColors.accent,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: BaseText(
                    value: connectionStatus.label,
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.surface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _SyncCountBox(
                  label: 'Total pending',
                  value: '$pendingCount',
                  valueColor: AppColors.accent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SyncCountBox(
                  label: 'Synced',
                  value: '$syncedCount',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SyncCountBox(
                  label: 'Failed',
                  value: '$failedCount',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                size: 15,
                color: AppColors.accent,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: BaseText(
                  value: 'Last successful sync: $lastSyncTime',
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.surface.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SyncCountBox extends StatelessWidget {
  const _SyncCountBox({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.surface.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: value,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize20,
              color: valueColor ?? AppColors.surface,
            ),
          ),
          const SizedBox(height: 2),
          BaseText(
            value: label,
            showTranslation: false,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: regularTextStyle(
              fontSize: fontSize11,
              color: AppColors.surface.withValues(alpha: 0.88),
            ),
          ),
        ],
      ),
    );
  }
}

/// Explanation card communicating duplicate prevention awareness.
class RiderDuplicatePreventionNoticeCard extends StatelessWidget {
  const RiderDuplicatePreventionNoticeCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.accent),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.verified_user_outlined,
            size: 19,
            color: AppColors.textPrimary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: 'Single-Sync & Duplicate Prevention',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                BaseText(
                  value:
                      'Each offline delivery action carries a unique local '
                      'reference and is synchronized once without creating '
                      'duplicate updates.',
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.textPrimary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Distinct status pill for queued offline actions.
class RiderQueueStatusBadge extends StatelessWidget {
  const RiderQueueStatusBadge({super.key, required this.status});

  final RiderQueueItemSyncStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: status.color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 14, color: status.color),
          const SizedBox(width: 5),
          BaseText(
            value: status.label,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize11,
              color: status.color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Queue item card with unique reference, stop link, expandable details, and View Action Details.
class RiderQueuedActionCard extends StatelessWidget {
  const RiderQueuedActionCard({
    super.key,
    required this.item,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onViewDetails,
  });

  final RiderQueuedActionItem item;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final VoidCallback onViewDetails;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: item.syncStatus == RiderQueueItemSyncStatus.failed
              ? AppColors.notDelivered.withValues(alpha: 0.45)
              : AppColors.border,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: BaseText(
                  value: 'Stop #${item.stopNumber} • ${item.localReference}',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize11,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: RiderQueueStatusBadge(status: item.syncStatus),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          BaseText(
            value: item.customerName,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          BaseText(
            value: item.deliveryAddress,
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize13,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _ActionMetaChip(
                label: 'Action: ${item.actionType}',
                color: item.actionType == 'Delivered'
                    ? AppColors.delivered
                    : AppColors.notDelivered,
              ),
              _ActionMetaChip(
                label: item.actionDateTime,
                color: AppColors.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  key: Key('sync_item_expand_${item.localReference}'),
                  onTap: onToggleExpand,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Icon(
                          isExpanded
                              ? Icons.expand_less_rounded
                              : Icons.expand_more_rounded,
                          size: 19,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        BaseText(
                          value: isExpanded ? 'Hide Details' : 'Expand Details',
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
              TextButton(
                key: Key('sync_item_view_details_${item.localReference}'),
                onPressed: onViewDetails,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                ),
                child: Text(
                  'View Action Details',
                  style: boldTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          if (isExpanded) ...[
            const Divider(height: 14, color: AppColors.border),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BaseText(
                    value: 'Linked Delivery Stop: Stop #${item.stopNumber}',
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  BaseText(
                    value: item.detailNote,
                    showTranslation: false,
                    style: regularTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 4),
                  BaseText(
                    value:
                        'Unique Ref: ${item.localReference} (Syncs once without duplication)',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize11,
                      color: AppColors.primary,
                    ),
                  ),
                  if (item.failureMessage != null) ...[
                    const SizedBox(height: 6),
                    BaseText(
                      value: item.failureMessage!,
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize12,
                        color: AppColors.notDelivered,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionMetaChip extends StatelessWidget {
  const _ActionMetaChip({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: BaseText(
        value: label,
        showTranslation: false,
        style: semiBoldTextStyle(
          fontSize: fontSize11,
          color: color,
        ),
      ),
    );
  }
}

/// Bottom sheet showing full presentation-only queued action details.
class RiderSyncActionDetailsSheet extends StatelessWidget {
  const RiderSyncActionDetailsSheet({
    super.key,
    required this.item,
    required this.onClose,
  });

  final RiderQueuedActionItem item;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Material(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        clipBehavior: Clip.antiAlias,
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: BaseText(
                      value: 'Queued Action Details',
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize18,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  RiderQueueStatusBadge(status: item.syncStatus),
                ],
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DetailBox(
                        label: 'Unique Local Action Reference',
                        value: item.localReference,
                      ),
                      const SizedBox(height: 8),
                      _DetailBox(
                        label: 'Associated Stop & Customer',
                        value: 'Stop #${item.stopNumber} — ${item.customerName}',
                      ),
                      const SizedBox(height: 8),
                      _DetailBox(
                        label: 'Delivery Address',
                        value: item.deliveryAddress,
                      ),
                      const SizedBox(height: 8),
                      _DetailBox(
                        label: 'Action Type & Time',
                        value: '${item.actionType} • ${item.actionDateTime}',
                      ),
                      const SizedBox(height: 8),
                      _DetailBox(
                        label: 'Action Payload Summary',
                        value: item.detailNote,
                      ),
                      if (item.failureMessage != null) ...[
                        const SizedBox(height: 8),
                        _DetailBox(
                          label: 'Last Sync Error (Preview)',
                          value: item.failureMessage!,
                          valueColor: AppColors.notDelivered,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              AppButton(
                text: 'Close',
                height: 46,
                borderRadius: 12,
                onPressed: onClose,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailBox extends StatelessWidget {
  const _DetailBox({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: label,
            showTranslation: false,
            style: mediumTextStyle(
              fontSize: fontSize11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 3),
          BaseText(
            value: value,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize13,
              color: valueColor ?? AppColors.textPrimary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
