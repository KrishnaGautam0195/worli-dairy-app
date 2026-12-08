import '../../customers/data/dummy_admin_customers.dart';
import '../../customers/models/admin_customer_model.dart';
import '../../riders/data/dummy_riders_and_routes.dart';
import '../../riders/models/admin_rider_route_model.dart';
import '../models/admin_delivery_model.dart';

/// Builds dummy Today + 7 days delivery history reusing existing Admin riders, routes, and customers.
class DummyDeliveryData {
  const DummyDeliveryData._();

  static List<AdminDeliveryDateSheet> createInitialDateSheets() {
    final customers = DummyAdminCustomers.initialCustomers;
    final riders = DummyRidersAndRoutes.initialRiders;
    final routes = DummyRidersAndRoutes.buildInitialRoutes(customers);

    final customerById = <String, AdminCustomerModel>{
      for (final c in customers) c.id: c,
    };
    final riderById = <String, AdminRiderModel>{
      for (final r in riders) r.id: r,
    };

    const dateDefinitions = [
      (id: 'del_2026_12_08', label: "Today's Deliveries — 08 Dec 2026", shortDate: '08 Dec 2026', isToday: true, dayOffset: 0),
      (id: 'del_2026_12_07', label: 'Yesterday — 07 Dec 2026 (History)', shortDate: '07 Dec 2026', isToday: false, dayOffset: 1),
      (id: 'del_2026_12_06', label: 'Sun, 06 Dec 2026 (History)', shortDate: '06 Dec 2026', isToday: false, dayOffset: 2),
      (id: 'del_2026_12_05', label: 'Sat, 05 Dec 2026 (History)', shortDate: '05 Dec 2026', isToday: false, dayOffset: 3),
      (id: 'del_2026_12_04', label: 'Fri, 04 Dec 2026 (History)', shortDate: '04 Dec 2026', isToday: false, dayOffset: 4),
      (id: 'del_2026_12_03', label: 'Thu, 03 Dec 2026 (History)', shortDate: '03 Dec 2026', isToday: false, dayOffset: 5),
      (id: 'del_2026_12_02', label: 'Wed, 02 Dec 2026 (History)', shortDate: '02 Dec 2026', isToday: false, dayOffset: 6),
      (id: 'del_2026_12_01', label: 'Tue, 01 Dec 2026 (History)', shortDate: '01 Dec 2026', isToday: false, dayOffset: 7),
    ];

    return dateDefinitions.map((dateDef) {
      final routeSummaries = routes.map((route) {
        final rider = riderById[route.assignedRiderId];
        final stops = _buildStopsForRoute(
          route: route,
          customerById: customerById,
          dayOffset: dateDef.dayOffset,
          dateLabel: dateDef.shortDate,
        );
        final activities = _buildActivitiesForRoute(
          route: route,
          rider: rider,
          stops: stops,
          dateLabel: dateDef.shortDate,
        );

        return AdminDeliveryRouteSummary(
          route: route,
          rider: rider,
          stops: stops,
          activities: activities,
        );
      }).toList();

      return AdminDeliveryDateSheet(
        id: dateDef.id,
        dateLabel: dateDef.label,
        shortDate: dateDef.shortDate,
        isToday: dateDef.isToday,
        routes: routeSummaries,
      );
    }).toList();
  }

  static const List<String> _sampleInstructions = [
    'Place inside insulated doorstep chill bag.',
    'Ring doorbell once and hand over directly.',
    'Leave with tower security desk if no response.',
    'Hang securely on side gate hook; do not ring.',
    'Call masked contact number on arrival at lobby.',
  ];

  static const List<List<AdminDeliveryOrderedItem>> _sampleBaskets = [
    [
      AdminDeliveryOrderedItem(productName: 'Cow Milk', quantityLabel: '2 × 500 ml'),
      AdminDeliveryOrderedItem(productName: 'Fresh Curd', quantityLabel: '1 × 500 g'),
    ],
    [
      AdminDeliveryOrderedItem(productName: 'Buffalo Milk', quantityLabel: '1 × 1 L'),
    ],
    [
      AdminDeliveryOrderedItem(productName: 'Full Cream Milk', quantityLabel: '2 × 1 L'),
      AdminDeliveryOrderedItem(productName: 'Paneer', quantityLabel: '1 × 200 g'),
    ],
    [
      AdminDeliveryOrderedItem(productName: 'Cow Milk', quantityLabel: '1 × 500 ml'),
      AdminDeliveryOrderedItem(productName: 'Buttermilk', quantityLabel: '2 × 500 ml'),
    ],
    [
      AdminDeliveryOrderedItem(productName: 'Cow Milk', quantityLabel: '2 × 1 L'),
      AdminDeliveryOrderedItem(productName: 'Ghee', quantityLabel: '1 × 500 ml'),
    ],
  ];

  static List<AdminDeliveryStopRecord> _buildStopsForRoute({
    required AdminRouteModel route,
    required Map<String, AdminCustomerModel> customerById,
    required int dayOffset,
    required String dateLabel,
  }) {
    final stops = <AdminDeliveryStopRecord>[];
    for (var i = 0; i < route.orderedCustomerIds.length; i++) {
      final customer = customerById[route.orderedCustomerIds[i]];
      if (customer == null) continue;

      final status = _sampleStatusFor(
        dayOffset: dayOffset,
        routeId: route.id,
        stopIndex: i,
      );

      final minute = 12 + (i * 7);
      final formattedMinute = minute.toString().padLeft(2, '0');
      final timestamp = status == AdminDeliveryStopStatus.delivered
          ? '$dateLabel, 06:$formattedMinute AM (Sample data)'
          : null;

      final reason = status == AdminDeliveryStopStatus.notDelivered
          ? AdminNotDeliveredReason.values[
              (i + dayOffset) % AdminNotDeliveredReason.values.length
            ]
          : null;

      stops.add(
        AdminDeliveryStopRecord(
          id: 'STOP_${route.id}_${dateLabel.replaceAll(' ', '_')}_${i + 1}',
          routeId: route.id,
          stopNumber: i + 1,
          customer: customer,
          items: _sampleBaskets[(i + dayOffset) % _sampleBaskets.length],
          instructions:
              _sampleInstructions[(i + dayOffset) % _sampleInstructions.length],
          status: status,
          deliveryTimestamp: timestamp,
          notDeliveredReason: reason,
          proofPlaceholderLabel: status == AdminDeliveryStopStatus.delivered
              ? 'Placeholder POD: Doorstep Photo + Mock GPS Pin'
              : null,
          hasSamplePhotoProof: status == AdminDeliveryStopStatus.delivered,
          hasSampleGpsProof: status == AdminDeliveryStopStatus.delivered,
        ),
      );
    }
    return stops;
  }

  static AdminDeliveryStopStatus _sampleStatusFor({
    required int dayOffset,
    required String routeId,
    required int stopIndex,
  }) {
    if (dayOffset == 0) {
      // Today's deliveries: realistic mix of Delivered, Pending, and Not Delivered
      if (routeId == 'WD-RTE-01') {
        if (stopIndex < 2) return AdminDeliveryStopStatus.delivered;
        if (stopIndex == 2) return AdminDeliveryStopStatus.notDelivered;
        return AdminDeliveryStopStatus.pending;
      }
      if (routeId == 'WD-RTE-02') {
        if (stopIndex < 3) return AdminDeliveryStopStatus.delivered;
        if (stopIndex == 3) return AdminDeliveryStopStatus.notDelivered;
        return AdminDeliveryStopStatus.pending;
      }
      if (stopIndex < 3) return AdminDeliveryStopStatus.delivered;
      if (stopIndex == 4) return AdminDeliveryStopStatus.notDelivered;
      return AdminDeliveryStopStatus.pending;
    }

    // 7-day history: completed records with occasional not-delivered exceptions
    if ((stopIndex + dayOffset) % 6 == 4) {
      return AdminDeliveryStopStatus.notDelivered;
    }
    return AdminDeliveryStopStatus.delivered;
  }

  static List<AdminDeliveryRouteActivity> _buildActivitiesForRoute({
    required AdminRouteModel route,
    required AdminRiderModel? rider,
    required List<AdminDeliveryStopRecord> stops,
    required String dateLabel,
  }) {
    final riderName = rider?.name ?? 'Assigned Rider';
    final activities = <AdminDeliveryRouteActivity>[];

    for (final stop in stops.reversed) {
      if (stop.status == AdminDeliveryStopStatus.delivered) {
        activities.add(
          AdminDeliveryRouteActivity(
            id: 'act_del_${stop.id}',
            title: 'Stop #${stop.stopNumber} marked Delivered (Demo data)',
            timestampLabel: stop.deliveryTimestamp ?? '$dateLabel, 06:25 AM',
            description:
                '${stop.customer.name} • ${stop.itemsSummary}',
            statusColor: AdminDeliveryStopStatus.delivered.color,
          ),
        );
      } else if (stop.status == AdminDeliveryStopStatus.notDelivered) {
        activities.add(
          AdminDeliveryRouteActivity(
            id: 'act_nd_${stop.id}',
            title: 'Stop #${stop.stopNumber} marked Not Delivered (Demo data)',
            timestampLabel: '$dateLabel, 06:42 AM (Sample)',
            description:
                '${stop.customer.name} • Reason: ${stop.notDeliveredReason?.label ?? 'Customer unavailable'}',
            statusColor: AdminDeliveryStopStatus.notDelivered.color,
          ),
        );
      }
    }

    activities.add(
      AdminDeliveryRouteActivity(
        id: 'act_start_${route.id}_$dateLabel',
        title: 'Rider started ${route.name} (Demo data)',
        timestampLabel: '$dateLabel, 05:30 AM (Sample)',
        description:
            '$riderName departed hub with ${stops.length} assigned stops.',
      ),
    );

    return activities;
  }
}
