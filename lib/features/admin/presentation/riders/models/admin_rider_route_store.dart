import 'package:flutter/material.dart';

import '../../customers/data/dummy_admin_customers.dart';
import '../../customers/models/admin_customer_model.dart';
import '../data/dummy_riders_and_routes.dart';
import 'admin_rider_route_model.dart';

/// Shared local UI state store synchronizing Riders, Customer Assignments, and Routes.
class AdminRiderRouteStore extends ChangeNotifier {
  AdminRiderRouteStore({
    List<AdminRiderModel>? initialRiders,
    List<AdminCustomerModel>? initialCustomers,
  }) : _riders = List<AdminRiderModel>.from(
         initialRiders ?? DummyRidersAndRoutes.initialRiders,
       ),
       _customers = List<AdminCustomerModel>.unmodifiable(
         initialCustomers ?? DummyAdminCustomers.initialCustomers,
       ) {
    _customerAssignments = DummyRidersAndRoutes.buildInitialCustomerAssignments(
      _customers,
    );
    _routes = DummyRidersAndRoutes.buildInitialRoutes(_customers);
  }

  final List<AdminRiderModel> _riders;
  final List<AdminCustomerModel> _customers;
  late final Map<String, String> _customerAssignments;
  late final List<AdminRouteModel> _routes;

  // Rider list state
  String _riderSearchQuery = '';
  AdminRiderStatusFilter _riderStatusFilter = AdminRiderStatusFilter.all;
  AdminRiderSortOption _riderSortOption = AdminRiderSortOption.nameAsc;

  // Assignment list state
  String _assignmentSearchQuery = '';
  String? _assignmentAreaFilter;
  AdminCustomerAssignmentFilter _assignmentStatusFilter =
      AdminCustomerAssignmentFilter.all;

  List<AdminRiderModel> get allRiders => List.unmodifiable(_riders);
  List<AdminRiderModel> get activeRiders =>
      _riders.where((r) => r.isActive).toList();
  List<AdminCustomerModel> get allCustomers => _customers;
  List<AdminRouteModel> get allRoutes => List.unmodifiable(_routes);

  String get riderSearchQuery => _riderSearchQuery;
  AdminRiderStatusFilter get riderStatusFilter => _riderStatusFilter;
  AdminRiderSortOption get riderSortOption => _riderSortOption;
  bool get hasActiveRiderFilters =>
      _riderSearchQuery.trim().isNotEmpty ||
      _riderStatusFilter != AdminRiderStatusFilter.all ||
      _riderSortOption != AdminRiderSortOption.nameAsc;

  String get assignmentSearchQuery => _assignmentSearchQuery;
  String? get assignmentAreaFilter => _assignmentAreaFilter;
  AdminCustomerAssignmentFilter get assignmentStatusFilter =>
      _assignmentStatusFilter;
  bool get hasAssignmentFilters =>
      _assignmentSearchQuery.trim().isNotEmpty ||
      _assignmentAreaFilter != null ||
      _assignmentStatusFilter != AdminCustomerAssignmentFilter.all;

  int get totalAssignedCustomersCount => _customerAssignments.length;

  AdminRiderModel? findRiderById(String? riderId) {
    if (riderId == null) return null;
    for (final rider in _riders) {
      if (rider.id == riderId) return rider;
    }
    return null;
  }

  AdminCustomerModel? findCustomerById(String customerId) {
    for (final customer in _customers) {
      if (customer.id == customerId) return customer;
    }
    return null;
  }

  AdminRouteModel? findRouteById(String routeId) {
    for (final route in _routes) {
      if (route.id == routeId) return route;
    }
    return null;
  }

  AdminRiderModel? assignedRiderForCustomer(String customerId) {
    return findRiderById(_customerAssignments[customerId]);
  }

  List<AdminCustomerModel> assignedCustomersForRider(String riderId) {
    return _customers
        .where((customer) => _customerAssignments[customer.id] == riderId)
        .toList();
  }

  int assignedCustomerCountForRider(String riderId) {
    return _customerAssignments.values.where((id) => id == riderId).length;
  }

  List<AdminRouteModel> routesForRider(String riderId) {
    return _routes.where((route) => route.assignedRiderId == riderId).toList();
  }

  List<AdminCustomerModel> customersOnRoute(AdminRouteModel route) {
    final result = <AdminCustomerModel>[];
    for (final id in route.orderedCustomerIds) {
      final customer = findCustomerById(id);
      if (customer != null) result.add(customer);
    }
    return result;
  }

  List<AdminRiderModel> get filteredRiders {
    final query = _riderSearchQuery.trim().toLowerCase();

    final list = _riders.where((rider) {
      if (query.isNotEmpty) {
        final matchesName = rider.name.toLowerCase().contains(query);
        final matchesId = rider.id.toLowerCase().contains(query);
        final matchesPhone = rider.phone.toLowerCase().contains(query);
        if (!matchesName && !matchesId && !matchesPhone) {
          return false;
        }
      }
      if (_riderStatusFilter == AdminRiderStatusFilter.active &&
          !rider.isActive) {
        return false;
      }
      if (_riderStatusFilter == AdminRiderStatusFilter.inactive &&
          rider.isActive) {
        return false;
      }
      return true;
    }).toList();

    list.sort((a, b) {
      switch (_riderSortOption) {
        case AdminRiderSortOption.nameAsc:
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        case AdminRiderSortOption.nameDesc:
          return b.name.toLowerCase().compareTo(a.name.toLowerCase());
        case AdminRiderSortOption.areaAsc:
          return a.assignedArea.toLowerCase().compareTo(
            b.assignedArea.toLowerCase(),
          );
        case AdminRiderSortOption.customersHighLow:
          return assignedCustomerCountForRider(
            b.id,
          ).compareTo(assignedCustomerCountForRider(a.id));
        case AdminRiderSortOption.customersLowHigh:
          return assignedCustomerCountForRider(
            a.id,
          ).compareTo(assignedCustomerCountForRider(b.id));
      }
    });

    return list;
  }

  List<AdminCustomerModel> get filteredAssignmentCustomers {
    final query = _assignmentSearchQuery.trim().toLowerCase();

    return _customers.where((customer) {
      if (query.isNotEmpty) {
        final matchesName = customer.name.toLowerCase().contains(query);
        final matchesId = customer.id.toLowerCase().contains(query);
        if (!matchesName && !matchesId) return false;
      }
      if (_assignmentAreaFilter != null &&
          customer.area != _assignmentAreaFilter) {
        return false;
      }
      final isAssigned = _customerAssignments.containsKey(customer.id);
      if (_assignmentStatusFilter == AdminCustomerAssignmentFilter.assigned &&
          !isAssigned) {
        return false;
      }
      if (_assignmentStatusFilter == AdminCustomerAssignmentFilter.unassigned &&
          isAssigned) {
        return false;
      }
      return true;
    }).toList();
  }

  // Filter / Sort mutators
  void setRiderSearchQuery(String query) {
    _riderSearchQuery = query;
    notifyListeners();
  }

  void setRiderStatusFilter(AdminRiderStatusFilter filter) {
    _riderStatusFilter = filter;
    notifyListeners();
  }

  void setRiderSortOption(AdminRiderSortOption option) {
    _riderSortOption = option;
    notifyListeners();
  }

  void resetRiderFilters() {
    _riderSearchQuery = '';
    _riderStatusFilter = AdminRiderStatusFilter.all;
    _riderSortOption = AdminRiderSortOption.nameAsc;
    notifyListeners();
  }

  void setAssignmentSearchQuery(String query) {
    _assignmentSearchQuery = query;
    notifyListeners();
  }

  void setAssignmentAreaFilter(String? area) {
    _assignmentAreaFilter = area;
    notifyListeners();
  }

  void setAssignmentStatusFilter(AdminCustomerAssignmentFilter filter) {
    _assignmentStatusFilter = filter;
    notifyListeners();
  }

  void resetAssignmentFilters() {
    _assignmentSearchQuery = '';
    _assignmentAreaFilter = null;
    _assignmentStatusFilter = AdminCustomerAssignmentFilter.all;
    notifyListeners();
  }

  // Rider CRUD
  AdminRiderModel addRider({
    required String name,
    required String phone,
    String? email,
    required String assignedArea,
    String? address,
    required AdminRiderStatus status,
  }) {
    final nextNum = 101 + _riders.length;
    final rider = AdminRiderModel(
      id: 'WD-RDR-$nextNum',
      name: name.trim(),
      phone: phone.trim(),
      email: (email != null && email.trim().isNotEmpty) ? email.trim() : null,
      assignedArea: assignedArea,
      address: (address != null && address.trim().isNotEmpty)
          ? address.trim()
          : null,
      status: status,
    );
    _riders.insert(0, rider);
    notifyListeners();
    return rider;
  }

  AdminRiderModel? updateRider(AdminRiderModel updated) {
    final index = _riders.indexWhere((r) => r.id == updated.id);
    if (index == -1) return null;
    _riders[index] = updated;
    notifyListeners();
    return updated;
  }

  AdminRiderModel? toggleRiderStatus(String riderId) {
    final index = _riders.indexWhere((r) => r.id == riderId);
    if (index == -1) return null;
    final current = _riders[index];
    final next = current.isActive
        ? AdminRiderStatus.inactive
        : AdminRiderStatus.active;
    final updated = current.copyWith(status: next);
    _riders[index] = updated;
    notifyListeners();
    return updated;
  }

  // Customer-to-Rider assignments
  bool assignCustomersToRider({
    required Iterable<String> customerIds,
    required String riderId,
  }) {
    final rider = findRiderById(riderId);
    if (rider == null || !rider.isActive) {
      return false;
    }
    for (final customerId in customerIds) {
      _customerAssignments[customerId] = riderId;
    }
    notifyListeners();
    return true;
  }

  void removeCustomerAssignments(Iterable<String> customerIds) {
    for (final customerId in customerIds) {
      _customerAssignments.remove(customerId);
    }
    notifyListeners();
  }

  // Route CRUD + Stop sequencing
  AdminRouteModel createRoute({
    required String name,
    required String deliveryArea,
    required String? assignedRiderId,
    required List<String> orderedCustomerIds,
    required AdminRouteStatus status,
  }) {
    final nextNum = _routes.length + 1;
    final padded = nextNum.toString().padLeft(2, '0');
    final route = AdminRouteModel(
      id: 'WD-RTE-$padded',
      name: name.trim(),
      deliveryArea: deliveryArea,
      assignedRiderId: assignedRiderId,
      orderedCustomerIds: List<String>.from(orderedCustomerIds),
      status: status,
    );
    _routes.insert(0, route);
    notifyListeners();
    return route;
  }

  AdminRouteModel? updateRoute(AdminRouteModel updated) {
    final index = _routes.indexWhere((r) => r.id == updated.id);
    if (index == -1) return null;
    _routes[index] = updated;
    notifyListeners();
    return updated;
  }

  AdminRouteModel? toggleRouteStatus(String routeId) {
    final index = _routes.indexWhere((r) => r.id == routeId);
    if (index == -1) return null;
    final current = _routes[index];
    final next = current.isActive
        ? AdminRouteStatus.inactive
        : AdminRouteStatus.active;
    final updated = current.copyWith(status: next);
    _routes[index] = updated;
    notifyListeners();
    return updated;
  }

  void removeStopFromRoute({
    required String routeId,
    required String customerId,
  }) {
    final index = _routes.indexWhere((r) => r.id == routeId);
    if (index == -1) return;
    final updatedStops = List<String>.from(_routes[index].orderedCustomerIds)
      ..remove(customerId);
    _routes[index] = _routes[index].copyWith(orderedCustomerIds: updatedStops);
    notifyListeners();
  }

  void moveRouteStop({
    required String routeId,
    required int oldIndex,
    required int newIndex,
  }) {
    final routeIndex = _routes.indexWhere((r) => r.id == routeId);
    if (routeIndex == -1) return;

    final stops = List<String>.from(_routes[routeIndex].orderedCustomerIds);
    if (oldIndex < 0 ||
        oldIndex >= stops.length ||
        newIndex < 0 ||
        newIndex >= stops.length ||
        oldIndex == newIndex) {
      return;
    }
    final moved = stops.removeAt(oldIndex);
    stops.insert(newIndex, moved);
    _routes[routeIndex] = _routes[routeIndex].copyWith(
      orderedCustomerIds: stops,
    );
    notifyListeners();
  }
}
