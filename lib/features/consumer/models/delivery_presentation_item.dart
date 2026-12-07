import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

enum DeliveryStatus {
  upcoming,
  delivered,
  skipped,
  notDelivered,
}

extension DeliveryStatusX on DeliveryStatus {
  String get label {
    switch (this) {
      case DeliveryStatus.upcoming:
        return 'Upcoming';
      case DeliveryStatus.delivered:
        return 'Delivered';
      case DeliveryStatus.skipped:
        return 'Skipped';
      case DeliveryStatus.notDelivered:
        return 'Not Delivered';
    }
  }

  Color get color {
    switch (this) {
      case DeliveryStatus.upcoming:
        return AppColors.info;
      case DeliveryStatus.delivered:
        return AppColors.delivered;
      case DeliveryStatus.skipped:
        return AppColors.skipped;
      case DeliveryStatus.notDelivered:
        return AppColors.notDelivered;
    }
  }

  IconData get icon {
    switch (this) {
      case DeliveryStatus.upcoming:
        return Icons.schedule_rounded;
      case DeliveryStatus.delivered:
        return Icons.check_circle_outline_rounded;
      case DeliveryStatus.skipped:
        return Icons.skip_next_rounded;
      case DeliveryStatus.notDelivered:
        return Icons.cancel_outlined;
    }
  }

  String get defaultStatusMessage {
    switch (this) {
      case DeliveryStatus.upcoming:
        return 'Scheduled for the 5:00 AM – 7:00 AM morning delivery window (placeholder).';
      case DeliveryStatus.delivered:
        return 'Delivery completed presentation placeholder.';
      case DeliveryStatus.skipped:
        return 'Marked as skipped — no delivery scheduled for this date (placeholder).';
      case DeliveryStatus.notDelivered:
        return 'Delivery could not be completed on this date (placeholder).';
    }
  }
}

class DeliveryPresentationItem {
  final String id;
  final String dateLabel;
  final String timeWindow;
  final String productName;
  final String quantityLabel;
  final String unit;
  final DeliveryStatus status;
  final String instructionsPlaceholder;

  const DeliveryPresentationItem({
    required this.id,
    required this.dateLabel,
    this.timeWindow = '5:00 AM – 7:00 AM',
    required this.productName,
    required this.quantityLabel,
    required this.unit,
    required this.status,
    this.instructionsPlaceholder = 'Delivery instructions placeholder',
  });

  static const DeliveryPresentationItem upcomingPlaceholder =
      DeliveryPresentationItem(
    id: 'del_upcoming_placeholder',
    dateLabel: 'Tomorrow (Date placeholder)',
    productName: 'Product name placeholder',
    quantityLabel: 'Qty: —',
    unit: 'Unit placeholder',
    status: DeliveryStatus.upcoming,
  );

  static const List<DeliveryPresentationItem> historyStatusPlaceholders = [
    DeliveryPresentationItem(
      id: 'del_history_delivered',
      dateLabel: 'Past delivery date placeholder',
      productName: 'Product name placeholder',
      quantityLabel: 'Qty: —',
      unit: 'Unit placeholder',
      status: DeliveryStatus.delivered,
    ),
    DeliveryPresentationItem(
      id: 'del_history_skipped',
      dateLabel: 'Skipped date placeholder',
      productName: 'Product name placeholder',
      quantityLabel: 'Qty: —',
      unit: 'Unit placeholder',
      status: DeliveryStatus.skipped,
    ),
    DeliveryPresentationItem(
      id: 'del_history_not_delivered',
      dateLabel: 'Unsuccessful delivery placeholder',
      productName: 'Product name placeholder',
      quantityLabel: 'Qty: —',
      unit: 'Unit placeholder',
      status: DeliveryStatus.notDelivered,
    ),
  ];
}
