import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../customers/models/admin_customer_model.dart';
import '../../riders/models/admin_rider_route_model.dart';

/// Delivery stop status values aligned with Worli Dairy colors.
enum AdminDeliveryStopStatus {
  delivered('Delivered', AppColors.delivered),
  pending('Pending', AppColors.pending),
  notDelivered('Not Delivered', AppColors.notDelivered);

  const AdminDeliveryStopStatus(this.label, this.color);

  final String label;
  final Color color;
}

/// Mandatory reason options when marking a stop Not Delivered in Demo UI.
enum AdminNotDeliveredReason {
  customerUnavailable('Customer unavailable'),
  gateLocked('Gate locked'),
  addressNotFound('Address not found'),
  missedDeliveryWindow('Missed delivery window');

  const AdminNotDeliveredReason(this.label);

  final String label;
}

/// Route-level filter choices on the Delivery Monitoring overview.
enum AdminDeliveryRouteFilter {
  all('All Routes'),
  hasPending('Has Pending Stops'),
  hasNotDelivered('Has Not-Delivered'),
  completed('100% Completed');

  const AdminDeliveryRouteFilter(this.label);

  final String label;
}

/// Route sort choices on the Delivery Monitoring overview.
enum AdminDeliveryRouteSort {
  nameAsc('Route Name: A–Z'),
  nameDesc('Route Name: Z–A'),
  progressHighLow('Completion: High to Low'),
  progressLowHigh('Completion: Low to High');

  const AdminDeliveryRouteSort(this.label);

  final String label;
}

/// Stop status filter inside Route Details.
enum AdminDeliveryStopFilter {
  all('All Stops'),
  delivered('Delivered'),
  pending('Pending'),
  notDelivered('Not Delivered');

  const AdminDeliveryStopFilter(this.label);

  final String label;
}

/// Ordered product quantity summary inside a delivery stop.
class AdminDeliveryOrderedItem {
  const AdminDeliveryOrderedItem({
    required this.productName,
    required this.quantityLabel,
  });

  final String productName;
  final String quantityLabel;

  String get displayText => '$productName ($quantityLabel)';
}

/// Single customer stop inside an Admin delivery monitoring route sheet.
class AdminDeliveryStopRecord {
  const AdminDeliveryStopRecord({
    required this.id,
    required this.routeId,
    required this.stopNumber,
    required this.customer,
    required this.items,
    required this.instructions,
    required this.status,
    this.deliveryTimestamp,
    this.notDeliveredReason,
    this.proofPlaceholderLabel,
    this.hasSamplePhotoProof = false,
    this.hasSampleGpsProof = false,
  });

  final String id;
  final String routeId;
  final int stopNumber;
  final AdminCustomerModel customer;
  final List<AdminDeliveryOrderedItem> items;
  final String instructions;
  final AdminDeliveryStopStatus status;
  final String? deliveryTimestamp;
  final AdminNotDeliveredReason? notDeliveredReason;
  final String? proofPlaceholderLabel;
  final bool hasSamplePhotoProof;
  final bool hasSampleGpsProof;

  String get itemsSummary => items.map((e) => e.displayText).join(', ');

  AdminDeliveryStopRecord copyWith({
    AdminDeliveryStopStatus? status,
    String? deliveryTimestamp,
    bool clearDeliveryTimestamp = false,
    AdminNotDeliveredReason? notDeliveredReason,
    bool clearNotDeliveredReason = false,
    String? proofPlaceholderLabel,
    bool? hasSamplePhotoProof,
    bool? hasSampleGpsProof,
  }) {
    return AdminDeliveryStopRecord(
      id: id,
      routeId: routeId,
      stopNumber: stopNumber,
      customer: customer,
      items: items,
      instructions: instructions,
      status: status ?? this.status,
      deliveryTimestamp: clearDeliveryTimestamp
          ? null
          : (deliveryTimestamp ?? this.deliveryTimestamp),
      notDeliveredReason: clearNotDeliveredReason
          ? null
          : (notDeliveredReason ?? this.notDeliveredReason),
      proofPlaceholderLabel:
          proofPlaceholderLabel ?? this.proofPlaceholderLabel,
      hasSamplePhotoProof: hasSamplePhotoProof ?? this.hasSamplePhotoProof,
      hasSampleGpsProof: hasSampleGpsProof ?? this.hasSampleGpsProof,
    );
  }
}

/// Sample route activity event displayed in monitoring timeline.
class AdminDeliveryRouteActivity {
  const AdminDeliveryRouteActivity({
    required this.id,
    required this.title,
    required this.timestampLabel,
    required this.description,
    this.statusColor = AppColors.primary,
  });

  final String id;
  final String title;
  final String timestampLabel;
  final String description;
  final Color statusColor;
}

/// Route-level delivery progress snapshot reusing Module 5 route & rider data.
class AdminDeliveryRouteSummary {
  const AdminDeliveryRouteSummary({
    required this.route,
    required this.rider,
    required this.stops,
    required this.activities,
  });

  final AdminRouteModel route;
  final AdminRiderModel? rider;
  final List<AdminDeliveryStopRecord> stops;
  final List<AdminDeliveryRouteActivity> activities;

  int get totalStops => stops.length;

  int get deliveredCount =>
      stops.where((s) => s.status == AdminDeliveryStopStatus.delivered).length;

  int get pendingCount =>
      stops.where((s) => s.status == AdminDeliveryStopStatus.pending).length;

  int get notDeliveredCount => stops
      .where((s) => s.status == AdminDeliveryStopStatus.notDelivered)
      .length;

  double get completionPercent =>
      totalStops == 0 ? 0.0 : (deliveredCount / totalStops) * 100.0;

  AdminDeliveryRouteSummary copyWith({
    List<AdminDeliveryStopRecord>? stops,
    List<AdminDeliveryRouteActivity>? activities,
  }) {
    return AdminDeliveryRouteSummary(
      route: route,
      rider: rider,
      stops: stops ?? this.stops,
      activities: activities ?? this.activities,
    );
  }
}

/// Full delivery monitoring snapshot for a selected date (Today + 7 days history).
class AdminDeliveryDateSheet {
  const AdminDeliveryDateSheet({
    required this.id,
    required this.dateLabel,
    required this.shortDate,
    required this.isToday,
    required this.routes,
  });

  final String id;
  final String dateLabel;
  final String shortDate;
  final bool isToday;
  final List<AdminDeliveryRouteSummary> routes;

  int get totalStops => routes.fold(0, (sum, r) => sum + r.totalStops);

  int get deliveredCount =>
      routes.fold(0, (sum, r) => sum + r.deliveredCount);

  int get pendingCount => routes.fold(0, (sum, r) => sum + r.pendingCount);

  int get notDeliveredCount =>
      routes.fold(0, (sum, r) => sum + r.notDeliveredCount);

  double get completionPercent =>
      totalStops == 0 ? 0.0 : (deliveredCount / totalStops) * 100.0;

  AdminDeliveryDateSheet copyWith({
    List<AdminDeliveryRouteSummary>? routes,
  }) {
    return AdminDeliveryDateSheet(
      id: id,
      dateLabel: dateLabel,
      shortDate: shortDate,
      isToday: isToday,
      routes: routes ?? this.routes,
    );
  }
}
