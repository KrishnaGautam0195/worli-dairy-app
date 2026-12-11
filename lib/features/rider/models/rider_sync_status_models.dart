import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// Connection & synchronization UI states shown on Rider Dashboard.
enum RiderNetworkSyncState {
  online(
    label: 'Online — Connected',
    shortLabel: 'Online',
    color: AppColors.delivered,
    icon: Icons.cloud_done_outlined,
  ),
  offline(
    label: 'Offline — No internet connection',
    shortLabel: 'Offline',
    color: AppColors.notDelivered,
    icon: Icons.cloud_off_rounded,
  ),
  syncing(
    label: 'Syncing — Uploading pending actions',
    shortLabel: 'Syncing',
    color: AppColors.info,
    icon: Icons.cloud_sync_outlined,
  ),
  syncCompleted(
    label: 'Sync completed — All actions synchronized',
    shortLabel: 'Synced',
    color: AppColors.delivered,
    icon: Icons.check_circle_outline_rounded,
  ),
  syncFailed(
    label: 'Sync failed — Some actions could not be synchronized',
    shortLabel: 'Sync Failed',
    color: AppColors.notDelivered,
    icon: Icons.error_outline_rounded,
  );

  const RiderNetworkSyncState({
    required this.label,
    required this.shortLabel,
    required this.color,
    required this.icon,
  });

  final String label;
  final String shortLabel;
  final Color color;
  final IconData icon;
}

/// Sync state for an individual offline queued delivery action.
enum RiderQueueItemSyncStatus {
  pending(
    label: 'Pending',
    color: AppColors.pending,
    icon: Icons.schedule_rounded,
  ),
  syncing(label: 'Syncing', color: AppColors.info, icon: Icons.sync_rounded),
  synced(
    label: 'Synced',
    color: AppColors.delivered,
    icon: Icons.check_circle_rounded,
  ),
  failed(
    label: 'Failed',
    color: AppColors.notDelivered,
    icon: Icons.error_rounded,
  );

  const RiderQueueItemSyncStatus({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;
}

/// Simulated outcome selector for Retry Sync UI demonstration.
enum RiderSimulatedRetryOutcome {
  success('Simulate Success'),
  failure('Simulate Failure');

  const RiderSimulatedRetryOutcome(this.label);

  final String label;
}

/// Presentation-only queued delivery action associated with a stop.
class RiderQueuedActionItem {
  const RiderQueuedActionItem({
    required this.localReference,
    required this.stopNumber,
    required this.customerName,
    required this.deliveryAddress,
    required this.actionType,
    required this.actionDateTime,
    required this.syncStatus,
    required this.detailNote,
    this.failureMessage,
  });

  final String localReference;
  final int stopNumber;
  final String customerName;
  final String deliveryAddress;
  final String actionType;
  final String actionDateTime;
  final RiderQueueItemSyncStatus syncStatus;
  final String detailNote;
  final String? failureMessage;

  RiderQueuedActionItem copyWith({
    RiderQueueItemSyncStatus? syncStatus,
    String? failureMessage,
  }) {
    return RiderQueuedActionItem(
      localReference: localReference,
      stopNumber: stopNumber,
      customerName: customerName,
      deliveryAddress: deliveryAddress,
      actionType: actionType,
      actionDateTime: actionDateTime,
      syncStatus: syncStatus ?? this.syncStatus,
      detailNote: detailNote,
      failureMessage: failureMessage,
    );
  }

  /// Realistic static dummy queue covering Pending, Syncing, Synced, and Failed.
  static const List<RiderQueuedActionItem> sampleQueue = [
    RiderQueuedActionItem(
      localReference: 'LOC-ACT-1001',
      stopNumber: 1,
      customerName: 'Rohan Deshmukh',
      deliveryAddress:
          'Building A, Flat 102, Sea Breeze Residency, Worli Sea Face',
      actionType: 'Delivered',
      actionDateTime: '08 Dec 2026 • 06:22 AM',
      syncStatus: RiderQueueItemSyncStatus.pending,
      detailNote: 'Cow Milk (2 × 500 ml), Curd (1 × 500 g) • Photo proof attached (placeholder)',
    ),
    RiderQueuedActionItem(
      localReference: 'LOC-ACT-1002',
      stopNumber: 2,
      customerName: 'Sneha Kulkarni',
      deliveryAddress: 'Wing B, Flat 405, Venus Apartments, Worli Naka',
      actionType: 'Delivered',
      actionDateTime: '08 Dec 2026 • 06:26 AM',
      syncStatus: RiderQueueItemSyncStatus.syncing,
      detailNote:
          'Buffalo Milk (1 × 1 L) • Timestamp + GPS placeholder included',
    ),
    RiderQueuedActionItem(
      localReference: 'LOC-ACT-1003',
      stopNumber: 3,
      customerName: 'Amitabh Joshi',
      deliveryAddress: 'Block C, Flat 201, Worli Koliwada Lane',
      actionType: 'Not Delivered',
      actionDateTime: '08 Dec 2026 • 06:31 AM',
      syncStatus: RiderQueueItemSyncStatus.failed,
      detailNote: 'Reason: Gate locked • Toned Milk (2 × 500 ml)',
      failureMessage:
          'Temporary timeout during offline upload retry (UI preview).',
    ),
    RiderQueuedActionItem(
      localReference: 'LOC-ACT-1004',
      stopNumber: 4,
      customerName: 'Priya Nair',
      deliveryAddress: 'Flat 901, Lotus Tower, Annie Besant Road, Worli',
      actionType: 'Delivered',
      actionDateTime: '08 Dec 2026 • 06:14 AM',
      syncStatus: RiderQueueItemSyncStatus.synced,
      detailNote:
          'A2 Gir Cow Milk (1 × 1 L) • Synchronized once via unique reference',
    ),
  ];
}
