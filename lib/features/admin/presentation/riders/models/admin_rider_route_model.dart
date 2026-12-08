/// Delivery areas shared across Rider & Route planning (static UI demo).
const List<String> kAdminDeliveryAreas = [
  'Worli Sea Face',
  'Worli Naka',
  'Prabhadevi',
  'Lower Parel',
  'Dadar West',
  'Parel Village',
];

/// Operational status for an Admin-managed delivery rider.
enum AdminRiderStatus {
  active('Active'),
  inactive('Inactive');

  const AdminRiderStatus(this.label);

  final String label;
}

/// Filter options for the Rider Management directory.
enum AdminRiderStatusFilter {
  all('All Riders'),
  active('Active'),
  inactive('Inactive');

  const AdminRiderStatusFilter(this.label);

  final String label;
}

/// Sort choices for the Rider Management directory.
enum AdminRiderSortOption {
  nameAsc('Name: A–Z'),
  nameDesc('Name: Z–A'),
  areaAsc('Area: A–Z'),
  customersHighLow('Customers: High to Low'),
  customersLowHigh('Customers: Low to High');

  const AdminRiderSortOption(this.label);

  final String label;
}

/// Assignment filter options inside Customer-to-Rider Assignment.
enum AdminCustomerAssignmentFilter {
  all('All Customers'),
  assigned('Assigned'),
  unassigned('Unassigned');

  const AdminCustomerAssignmentFilter(this.label);

  final String label;
}

/// Operational status for a planned Admin delivery route.
enum AdminRouteStatus {
  active('Active'),
  inactive('Inactive');

  const AdminRouteStatus(this.label);

  final String label;
}

/// Primary workspace tabs within Riders & Route Management.
enum AdminRidersWorkspaceTab {
  riders('Riders'),
  assignments('Customer Assignments'),
  routes('Routes');

  const AdminRidersWorkspaceTab(this.label);

  final String label;
}

/// Admin presentation model for a delivery rider profile.
class AdminRiderModel {
  const AdminRiderModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    required this.assignedArea,
    this.address,
    required this.status,
  });

  final String id;
  final String name;
  final String phone;
  final String? email;
  final String assignedArea;
  final String? address;
  final AdminRiderStatus status;

  bool get isActive => status == AdminRiderStatus.active;

  AdminRiderModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    bool clearEmail = false,
    String? assignedArea,
    String? address,
    bool clearAddress = false,
    AdminRiderStatus? status,
  }) {
    return AdminRiderModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: clearEmail ? null : (email ?? this.email),
      assignedArea: assignedArea ?? this.assignedArea,
      address: clearAddress ? null : (address ?? this.address),
      status: status ?? this.status,
    );
  }
}

/// Admin presentation model for a planned delivery route with ordered stops.
class AdminRouteModel {
  const AdminRouteModel({
    required this.id,
    required this.name,
    required this.deliveryArea,
    this.assignedRiderId,
    required this.orderedCustomerIds,
    required this.status,
  });

  final String id;
  final String name;
  final String deliveryArea;
  final String? assignedRiderId;
  final List<String> orderedCustomerIds;
  final AdminRouteStatus status;

  bool get isActive => status == AdminRouteStatus.active;

  AdminRouteModel copyWith({
    String? id,
    String? name,
    String? deliveryArea,
    String? assignedRiderId,
    bool clearAssignedRider = false,
    List<String>? orderedCustomerIds,
    AdminRouteStatus? status,
  }) {
    return AdminRouteModel(
      id: id ?? this.id,
      name: name ?? this.name,
      deliveryArea: deliveryArea ?? this.deliveryArea,
      assignedRiderId: clearAssignedRider
          ? null
          : (assignedRiderId ?? this.assignedRiderId),
      orderedCustomerIds: orderedCustomerIds ?? this.orderedCustomerIds,
      status: status ?? this.status,
    );
  }
}
