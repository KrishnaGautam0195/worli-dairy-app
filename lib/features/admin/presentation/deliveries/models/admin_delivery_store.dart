import 'package:flutter/material.dart';

import '../data/dummy_delivery_data.dart';
import 'admin_delivery_model.dart';

/// Shared local UI state store for Admin Delivery Monitoring & Demo Status Updates.
class AdminDeliveryStore extends ChangeNotifier {
  AdminDeliveryStore({List<AdminDeliveryDateSheet>? initialSheets})
    : _sheets = List<AdminDeliveryDateSheet>.from(
        initialSheets ?? DummyDeliveryData.createInitialDateSheets(),
      ) {
    _selectedDateId = _sheets.first.id;
  }

  final List<AdminDeliveryDateSheet> _sheets;
  late String _selectedDateId;

  bool _simulatePost7AmLockout = false;
  String _routeSearchQuery = '';
  AdminDeliveryRouteFilter _routeFilter = AdminDeliveryRouteFilter.all;
  AdminDeliveryRouteSort _routeSort = AdminDeliveryRouteSort.nameAsc;

  List<AdminDeliveryDateSheet> get allSheets => List.unmodifiable(_sheets);
  String get selectedDateId => _selectedDateId;
  bool get simulatePost7AmLockout => _simulatePost7AmLockout;
  String get routeSearchQuery => _routeSearchQuery;
  AdminDeliveryRouteFilter get routeFilter => _routeFilter;
  AdminDeliveryRouteSort get routeSort => _routeSort;

  bool get hasRouteFilters =>
      _routeSearchQuery.trim().isNotEmpty ||
      _routeFilter != AdminDeliveryRouteFilter.all ||
      _routeSort != AdminDeliveryRouteSort.nameAsc;

  AdminDeliveryDateSheet get activeSheet {
    for (final sheet in _sheets) {
      if (sheet.id == _selectedDateId) return sheet;
    }
    return _sheets.first;
  }

  AdminDeliveryRouteSummary? findRouteSummary(String dateId, String routeId) {
    for (final sheet in _sheets) {
      if (sheet.id != dateId) continue;
      for (final routeSummary in sheet.routes) {
        if (routeSummary.route.id == routeId) return routeSummary;
      }
    }
    return null;
  }

  AdminDeliveryStopRecord? findStop(
    String dateId,
    String routeId,
    String stopId,
  ) {
    final routeSummary = findRouteSummary(dateId, routeId);
    if (routeSummary == null) return null;
    for (final stop in routeSummary.stops) {
      if (stop.id == stopId) return stop;
    }
    return null;
  }

  List<AdminDeliveryRouteSummary> get filteredRoutes {
    final query = _routeSearchQuery.trim().toLowerCase();

    final list = activeSheet.routes.where((routeSummary) {
      if (query.isNotEmpty) {
        final matchesRoute =
            routeSummary.route.name.toLowerCase().contains(query) ||
            routeSummary.route.id.toLowerCase().contains(query);
        final riderName = routeSummary.rider?.name.toLowerCase() ?? '';
        if (!matchesRoute && !riderName.contains(query)) {
          return false;
        }
      }

      switch (_routeFilter) {
        case AdminDeliveryRouteFilter.all:
          return true;
        case AdminDeliveryRouteFilter.hasPending:
          return routeSummary.pendingCount > 0;
        case AdminDeliveryRouteFilter.hasNotDelivered:
          return routeSummary.notDeliveredCount > 0;
        case AdminDeliveryRouteFilter.completed:
          return routeSummary.totalStops > 0 &&
              routeSummary.pendingCount == 0 &&
              routeSummary.notDeliveredCount == 0;
      }
    }).toList();

    list.sort((a, b) {
      switch (_routeSort) {
        case AdminDeliveryRouteSort.nameAsc:
          return a.route.name.toLowerCase().compareTo(
            b.route.name.toLowerCase(),
          );
        case AdminDeliveryRouteSort.nameDesc:
          return b.route.name.toLowerCase().compareTo(
            a.route.name.toLowerCase(),
          );
        case AdminDeliveryRouteSort.progressHighLow:
          return b.completionPercent.compareTo(a.completionPercent);
        case AdminDeliveryRouteSort.progressLowHigh:
          return a.completionPercent.compareTo(b.completionPercent);
      }
    });

    return list;
  }

  void selectDate(String dateId) {
    if (_selectedDateId == dateId) return;
    _selectedDateId = dateId;
    notifyListeners();
  }

  void toggleSimulatePost7AmLockout(bool enabled) {
    if (_simulatePost7AmLockout == enabled) return;
    _simulatePost7AmLockout = enabled;
    notifyListeners();
  }

  void setRouteSearchQuery(String query) {
    _routeSearchQuery = query;
    notifyListeners();
  }

  void setRouteFilter(AdminDeliveryRouteFilter filter) {
    _routeFilter = filter;
    notifyListeners();
  }

  void setRouteSort(AdminDeliveryRouteSort sort) {
    _routeSort = sort;
    notifyListeners();
  }

  void resetRouteFilters() {
    _routeSearchQuery = '';
    _routeFilter = AdminDeliveryRouteFilter.all;
    _routeSort = AdminDeliveryRouteSort.nameAsc;
    notifyListeners();
  }

  /// Applies a presentation-only Pending -> Delivered or Pending -> Not Delivered update.
  bool updateStopStatusDemo({
    required String dateId,
    required String routeId,
    required String stopId,
    required AdminDeliveryStopStatus nextStatus,
    AdminNotDeliveredReason? reason,
  }) {
    if (nextStatus == AdminDeliveryStopStatus.delivered &&
        _simulatePost7AmLockout) {
      return false;
    }
    if (nextStatus == AdminDeliveryStopStatus.notDelivered && reason == null) {
      return false;
    }

    final sheetIndex = _sheets.indexWhere((s) => s.id == dateId);
    if (sheetIndex == -1) return false;
    final sheet = _sheets[sheetIndex];

    final routeIndex = sheet.routes.indexWhere((r) => r.route.id == routeId);
    if (routeIndex == -1) return false;
    final routeSummary = sheet.routes[routeIndex];

    final stopIndex = routeSummary.stops.indexWhere((st) => st.id == stopId);
    if (stopIndex == -1) return false;
    final existingStop = routeSummary.stops[stopIndex];

    final updatedStop = existingStop.copyWith(
      status: nextStatus,
      deliveryTimestamp: nextStatus == AdminDeliveryStopStatus.delivered
          ? '${sheet.shortDate}, 06:54 AM (Demo Preview Update)'
          : null,
      clearDeliveryTimestamp: nextStatus != AdminDeliveryStopStatus.delivered,
      notDeliveredReason: nextStatus == AdminDeliveryStopStatus.notDelivered
          ? reason
          : null,
      clearNotDeliveredReason:
          nextStatus != AdminDeliveryStopStatus.notDelivered,
      proofPlaceholderLabel: nextStatus == AdminDeliveryStopStatus.delivered
          ? 'Demo Preview POD: Placeholder Timestamp & Location'
          : existingStop.proofPlaceholderLabel,
      hasSamplePhotoProof: nextStatus == AdminDeliveryStopStatus.delivered,
      hasSampleGpsProof: nextStatus == AdminDeliveryStopStatus.delivered,
    );

    final updatedStops = List<AdminDeliveryStopRecord>.from(routeSummary.stops);
    updatedStops[stopIndex] = updatedStop;

    final newActivity = AdminDeliveryRouteActivity(
      id: 'act_demo_${DateTime.now().microsecondsSinceEpoch}',
      title: 'Stop #${existingStop.stopNumber} marked ${nextStatus.label} (Demo)',
      timestampLabel: 'Just now (Demo/Admin Preview)',
      description: nextStatus == AdminDeliveryStopStatus.notDelivered
          ? '${existingStop.customer.name} • Reason: ${reason!.label}'
          : '${existingStop.customer.name} • ${existingStop.itemsSummary}',
      statusColor: nextStatus.color,
    );

    final updatedRoutes = List<AdminDeliveryRouteSummary>.from(sheet.routes);
    updatedRoutes[routeIndex] = routeSummary.copyWith(
      stops: updatedStops,
      activities: [newActivity, ...routeSummary.activities],
    );

    _sheets[sheetIndex] = sheet.copyWith(routes: updatedRoutes);
    notifyListeners();
    return true;
  }
}
