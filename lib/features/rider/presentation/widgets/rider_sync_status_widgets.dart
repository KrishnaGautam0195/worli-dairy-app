import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/rider_models.dart';
import '../../models/rider_sync_status_models.dart';

/// Compact live network & offline-sync bar at the top of Rider Dashboard.
class RiderDashboardSyncBar extends StatelessWidget {
  const RiderDashboardSyncBar({
    super.key,
    required this.syncState,
    required this.pendingCount,
    required this.onOpenPendingSync,
  });

  final RiderNetworkSyncState syncState;
  final int pendingCount;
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
                        value: pendingCount > 0
                            ? 'Sync ($pendingCount)'
                            : 'Pending Sync',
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
                      value: "You're offline. Your delivery updates will sync automatically when you're connected again.",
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
    required this.awaitingReconciliationCount,
    required this.syncedCount,
    required this.failedOrConflictCount,
    required this.lastSyncTime,
    required this.connectionStatus,
  });

  final int pendingCount;
  final int awaitingReconciliationCount;
  final int syncedCount;
  final int failedOrConflictCount;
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
                Icon(connectionStatus.icon, size: 16, color: AppColors.accent),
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
                  label: 'Queued',
                  value: '$pendingCount',
                  valueColor: AppColors.accent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SyncCountBox(
                  label: 'Reconciling',
                  value: '$awaitingReconciliationCount',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SyncCountBox(label: 'Confirmed', value: '$syncedCount'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SyncCountBox(
                  label: 'Errors / Lockout',
                  value: '$failedOrConflictCount',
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
                  value: 'Last sync attempt: $lastSyncTime',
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surface.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: value,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize18,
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
              fontSize: fontSize10,
              color: AppColors.surface.withValues(alpha: 0.88),
            ),
          ),
        ],
      ),
    );
  }
}

/// Explanation card communicating idempotency and server reconciliation policy.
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
                  value: 'Idempotent Sync & Lockout Rules',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                BaseText(
                  value: 'Each offline action keeps one stable client_event_id across retries so duplicates are never created. Server timestamps and the 07:00 IST lockout always take precedence during reconciliation.',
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

/// Status badge for a locally persisted offline event.
class RiderLocalSyncStatusBadge extends StatelessWidget {
  const RiderLocalSyncStatusBadge({super.key, required this.status});

  final RiderLocalSyncStatus status;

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
            style: boldTextStyle(fontSize: fontSize11, color: status.color),
          ),
        ],
      ),
    );
  }
}

/// Queue item card backed by real `RiderLocalQueuedEvent` state.
class RiderQueuedEventCard extends StatelessWidget {
  const RiderQueuedEventCard({
    super.key,
    required this.item,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onViewDetails,
  });

  final RiderLocalQueuedEvent item;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final VoidCallback onViewDetails;

  @override
  Widget build(BuildContext context) {
    final isErrorOrConflict =
        item.syncStatus == RiderLocalSyncStatus.failed ||
        item.syncStatus == RiderLocalSyncStatus.conflict;

    return Container(
      key: Key('queued_event_card_${item.clientEventId}'),
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isErrorOrConflict
              ? AppColors.notDelivered.withValues(alpha: 0.5)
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
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: BaseText(
                  value:
                      'Stop #${item.stopNumber} • ${item.clientEventId.substring(0, 8)}',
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
                  child: RiderLocalSyncStatusBadge(status: item.syncStatus),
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
            value: item.addressSummary,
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
                label: 'Action: ${item.outcome.label}',
                color: item.outcome == RiderDeliveryOutcome.delivered
                    ? AppColors.delivered
                    : AppColors.notDelivered,
              ),
              _ActionMetaChip(
                label: RiderIstTimeUtils.formatIstDateTime(
                  item.deviceRecordedAtUtc,
                ),
                color: AppColors.textSecondary,
              ),
              if (item.failureReason != null &&
                  item.failureReason!.trim().isNotEmpty)
                _ActionMetaChip(
                  label: RiderFailureReason.formatForDisplay(
                    item.failureReason,
                  ),
                  color: AppColors.notDelivered,
                ),
            ],
          ),
          if (item.serverDecisionReason != null &&
              item.serverDecisionReason!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.notDelivered.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.notDelivered.withValues(alpha: 0.35),
                ),
              ),
              child: BaseText(
                value: 'Server Decision: ${item.serverDecisionReason}',
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.notDelivered,
                ),
              ),
            ),
          ] else if (item.lastErrorMessage != null &&
              item.lastErrorMessage!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            BaseText(
              value: item.lastErrorMessage!,
              showTranslation: false,
              style: semiBoldTextStyle(
                fontSize: fontSize12,
                color: AppColors.notDelivered,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  key: Key('sync_item_expand_${item.clientEventId}'),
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
                key: Key('sync_item_view_details_${item.clientEventId}'),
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
                    value: 'Product: ${item.productSummary}',
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  BaseText(
                    value: 'Client Event ID: ${item.clientEventId}',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize11,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  BaseText(
                    value:
                        'Stop ID: ${item.stopId} • Retries: ${item.retryCount}',
                    showTranslation: false,
                    style: regularTextStyle(
                      fontSize: fontSize11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (item.serverReconciliationStatus != null) ...[
                    const SizedBox(height: 3),
                    BaseText(
                      value:
                          'Server Reconciliation Status: ${item.serverReconciliationStatus}',
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize11,
                        color: AppColors.textPrimary,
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

/// Server-recorded `offline_delivery_events` card for historical/reconciled visibility.
class RiderServerOfflineEventCard extends StatelessWidget {
  const RiderServerOfflineEventCard({super.key, required this.event});

  final RiderOfflineServerEvent event;

  @override
  Widget build(BuildContext context) {
    final badgeColor = event.isRejectedOrConflict || event.isLockoutConflict
        ? AppColors.notDelivered
        : (event.isAccepted ? AppColors.delivered : AppColors.info);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: BaseText(
                  value:
                      'Event ${event.clientEventId.isNotEmpty ? event.clientEventId.substring(0, 8) : event.id.substring(0, 8)}',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.primary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: badgeColor.withValues(alpha: 0.35)),
                ),
                child: BaseText(
                  value: event.reconciliationStatus.toUpperCase(),
                  showTranslation: false,
                  style: boldTextStyle(fontSize: fontSize10, color: badgeColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          BaseText(
            value:
                'Outcome: ${event.outcome?.label ?? 'Recorded'} • Received: ${RiderIstTimeUtils.formatIstDateTime(event.receivedAt)}',
            showTranslation: false,
            style: mediumTextStyle(
              fontSize: fontSize12,
              color: AppColors.textPrimary,
            ),
          ),
          if (event.decisionReason != null &&
              event.decisionReason!.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            BaseText(
              value: 'Decision Reason: ${event.decisionReason}',
              showTranslation: false,
              style: semiBoldTextStyle(fontSize: fontSize12, color: badgeColor),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionMetaChip extends StatelessWidget {
  const _ActionMetaChip({required this.label, required this.color});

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
        style: semiBoldTextStyle(fontSize: fontSize11, color: color),
      ),
    );
  }
}

/// Bottom sheet showing full queued event details & reconciliation trace.
class RiderSyncEventDetailsSheet extends StatelessWidget {
  const RiderSyncEventDetailsSheet({
    super.key,
    required this.item,
    required this.onClose,
  });

  final RiderLocalQueuedEvent item;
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
                      value: 'Queued Event Details',
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize18,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  RiderLocalSyncStatusBadge(status: item.syncStatus),
                ],
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DetailBox(
                        label: 'Idempotency Key (client_event_id)',
                        value: item.clientEventId,
                      ),
                      const SizedBox(height: 8),
                      _DetailBox(
                        label: 'Stop & Customer',
                        value:
                            'Stop #${item.stopNumber} — ${item.customerName}',
                      ),
                      const SizedBox(height: 8),
                      _DetailBox(
                        label: 'Delivery Address',
                        value: item.addressSummary,
                      ),
                      const SizedBox(height: 8),
                      _DetailBox(
                        label: 'Action & Device Time (Claimed)',
                        value:
                            '${item.outcome.label} • ${RiderIstTimeUtils.formatIstDateTime(item.deviceRecordedAtUtc)}',
                      ),
                      if (item.failureReason != null &&
                          item.failureReason!.trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        _DetailBox(
                          label: 'Failure Reason',
                          value: RiderFailureReason.formatForDisplay(
                            item.failureReason,
                          ),
                        ),
                      ],
                      if (item.uploadedProofPhotoPath != null ||
                          item.localPhotoPath != null ||
                          (item.latitude != null &&
                              item.longitude != null)) ...[
                        const SizedBox(height: 8),
                        _DetailBox(
                          label: 'Attached Evidence',
                          value: [
                            if (item.uploadedProofPhotoPath != null)
                              'Uploaded photo: ${item.uploadedProofPhotoPath}'
                            else if (item.localPhotoPath != null)
                              'Local photo pending upload',
                            if (item.latitude != null && item.longitude != null)
                              'GPS: ${item.latitude!.toStringAsFixed(5)}, ${item.longitude!.toStringAsFixed(5)}',
                          ].join('\n'),
                        ),
                      ],
                      if (item.serverReconciliationStatus != null) ...[
                        const SizedBox(height: 8),
                        _DetailBox(
                          label: 'Server Reconciliation',
                          value:
                              '${item.serverReconciliationStatus}'
                              '${item.serverDecisionReason != null ? '\n${item.serverDecisionReason}' : ''}',
                          valueColor:
                              item.syncStatus == RiderLocalSyncStatus.conflict
                              ? AppColors.notDelivered
                              : AppColors.primary,
                        ),
                      ],
                      if (item.lastErrorMessage != null) ...[
                        const SizedBox(height: 8),
                        _DetailBox(
                          label: 'Last Error',
                          value: item.lastErrorMessage!,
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
  const _DetailBox({required this.label, required this.value, this.valueColor});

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
