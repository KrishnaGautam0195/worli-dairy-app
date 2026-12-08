import '../../customers/models/admin_customer_model.dart';
import '../models/admin_rider_route_model.dart';

/// Sample static riders, initial customer-to-rider links, and ordered routes.
class DummyRidersAndRoutes {
  const DummyRidersAndRoutes._();

  static const List<AdminRiderModel> initialRiders = [
    AdminRiderModel(
      id: 'WD-RDR-101',
      name: 'Arjun Mahajan',
      phone: '+91 98201 44101',
      email: 'arjun.mahajan@demo.worlidairy.test',
      assignedArea: 'Worli Sea Face',
      address: 'Hub Quarter 1, Worli Dairy Depot, Worli',
      status: AdminRiderStatus.active,
    ),
    AdminRiderModel(
      id: 'WD-RDR-102',
      name: 'Vikram Shinde',
      phone: '+91 98201 44102',
      email: 'vikram.shinde@demo.worlidairy.test',
      assignedArea: 'Worli Naka',
      address: 'B-12, Adarsh Nagar, Worli Naka',
      status: AdminRiderStatus.active,
    ),
    AdminRiderModel(
      id: 'WD-RDR-103',
      name: 'Suresh Pawar',
      phone: '+91 98201 44103',
      email: 'suresh.pawar@demo.worlidairy.test',
      assignedArea: 'Prabhadevi',
      address: 'Room 8, Century Quarters, Prabhadevi',
      status: AdminRiderStatus.active,
    ),
    AdminRiderModel(
      id: 'WD-RDR-104',
      name: 'Karan Jadhav',
      phone: '+91 98201 44104',
      email: null,
      assignedArea: 'Lower Parel',
      address: 'Gala 4, Delisle Road Hub, Lower Parel',
      status: AdminRiderStatus.inactive,
    ),
  ];

  /// Distributes existing Module 3 dummy customers cleanly across active riders
  /// while leaving a subset unassigned so assignment filters work immediately.
  static Map<String, String> buildInitialCustomerAssignments(
    List<AdminCustomerModel> customers,
  ) {
    final map = <String, String>{};
    for (final customer in customers) {
      switch (customer.area) {
        case 'Worli Sea Face':
          map[customer.id] = 'WD-RDR-101';
        case 'Worli Naka':
        case 'Dadar West':
          map[customer.id] = 'WD-RDR-102';
        case 'Prabhadevi':
        case 'Parel Village':
          map[customer.id] = 'WD-RDR-103';
        case 'Lower Parel':
          // Leave Lower Parel customers initially unassigned (since WD-RDR-104 is Inactive)
          // so Admin can practice assigning them to an active rider.
          break;
      }
    }
    return map;
  }

  static List<AdminRouteModel> buildInitialRoutes(
    List<AdminCustomerModel> customers,
  ) {
    final routeACustomers = customers
        .where((c) => c.area == 'Worli Sea Face')
        .map((c) => c.id)
        .toList();
    final routeBCustomers = customers
        .where((c) => c.area == 'Worli Naka' || c.area == 'Dadar West')
        .map((c) => c.id)
        .toList();
    final routeCCustomers = customers
        .where((c) => c.area == 'Prabhadevi' || c.area == 'Parel Village')
        .map((c) => c.id)
        .toList();

    return [
      AdminRouteModel(
        id: 'WD-RTE-01',
        name: 'Worli Sea Face Morning Route A',
        deliveryArea: 'Worli Sea Face',
        assignedRiderId: 'WD-RDR-101',
        orderedCustomerIds: routeACustomers,
        status: AdminRouteStatus.active,
      ),
      AdminRouteModel(
        id: 'WD-RTE-02',
        name: 'Worli Naka & Dadar Route B',
        deliveryArea: 'Worli Naka',
        assignedRiderId: 'WD-RDR-102',
        orderedCustomerIds: routeBCustomers,
        status: AdminRouteStatus.active,
      ),
      AdminRouteModel(
        id: 'WD-RTE-03',
        name: 'Prabhadevi & Parel Route C',
        deliveryArea: 'Prabhadevi',
        assignedRiderId: 'WD-RDR-103',
        orderedCustomerIds: routeCCustomers,
        status: AdminRouteStatus.active,
      ),
    ];
  }
}
