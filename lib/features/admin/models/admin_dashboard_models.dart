import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// All Admin Web navigation sections with explicit URL paths.
enum AdminNavSection {
  dashboard(
    label: 'Dashboard',
    route: '/admin/dashboard',
    icon: Icons.dashboard_outlined,
    activeIcon: Icons.dashboard_rounded,
    placeholderDescription: 'Operational overview for Worli Dairy.',
  ),
  products(
    label: 'Products',
    route: '/admin/products',
    icon: Icons.local_drink_outlined,
    activeIcon: Icons.local_drink_rounded,
    placeholderDescription:
        'Dairy catalogue management, variants, and pricing controls will live here.',
  ),
  customers(
    label: 'Customers',
    route: '/admin/customers',
    icon: Icons.people_outline_rounded,
    activeIcon: Icons.people_rounded,
    placeholderDescription:
        'Customer directory, subscriptions, and wallet adjustments will live here.',
  ),
  demand(
    label: 'Demand',
    route: '/admin/demand',
    icon: Icons.assignment_outlined,
    activeIcon: Icons.assignment_rounded,
    placeholderDescription:
        'Full tomorrow demand sheet, lock controls, and hub dispatch totals will live here.',
  ),
  riders(
    label: 'Riders & Routes',
    route: '/admin/riders',
    icon: Icons.delivery_dining_outlined,
    activeIcon: Icons.delivery_dining_rounded,
    placeholderDescription:
        'Rider roster, route assignments, and shift availability will live here.',
  ),
  deliveries(
    label: 'Deliveries',
    route: '/admin/deliveries',
    icon: Icons.local_shipping_outlined,
    activeIcon: Icons.local_shipping_rounded,
    placeholderDescription:
        'Live daily delivery tracking, exceptions, and proof records will live here.',
  ),
  offers(
    label: 'Offers',
    route: '/admin/offers',
    icon: Icons.local_offer_outlined,
    activeIcon: Icons.local_offer_rounded,
    placeholderDescription:
        'Promotional offers, referral campaigns, and reward rules will live here.',
  ),
  settings(
    label: 'Settings',
    route: '/admin/settings',
    icon: Icons.settings_outlined,
    activeIcon: Icons.settings_rounded,
    placeholderDescription:
        'Hub timings, 7:00 AM lockout configuration, and admin account settings will live here.',
  ),
  reports(
    label: 'Reports & Analytics',
    route: '/admin/reports',
    icon: Icons.bar_chart_outlined,
    activeIcon: Icons.bar_chart_rounded,
    isOptional: true,
    placeholderDescription:
        'Sales, billing statements, and delivery performance exports will live here.',
  ),
  complaints(
    label: 'Complaints & Exports',
    route: '/admin/complaints',
    icon: Icons.report_problem_outlined,
    activeIcon: Icons.report_problem_rounded,
    isOptional: true,
    placeholderDescription:
        'Customer tickets, missed delivery escalations, and export logs will live here.',
  );

  const AdminNavSection({
    required this.label,
    required this.route,
    required this.icon,
    required this.activeIcon,
    required this.placeholderDescription,
    this.isOptional = false,
  });

  final String label;
  final String route;
  final IconData icon;
  final IconData activeIcon;
  final String placeholderDescription;
  final bool isOptional;

  static List<AdminNavSection> get primarySections =>
      values.where((s) => !s.isOptional).toList();

  static List<AdminNavSection> get optionalSections =>
      values.where((s) => s.isOptional).toList();
}

/// Demand status badge state for Tomorrow's Demand Preview.
enum AdminDemandStatus {
  draft('Draft', AppColors.pending),
  locked('Locked', AppColors.delivered);

  const AdminDemandStatus(this.label, this.color);

  final String label;
  final Color color;
}

/// KPI metric card data displayed at the top of the Admin Dashboard.
class AdminSummaryMetric {
  const AdminSummaryMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
    required this.subtitle,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;
  final String subtitle;

  static const List<AdminSummaryMetric> sampleMetrics = [
    AdminSummaryMetric(
      label: 'Total Customers',
      value: '1,248',
      icon: Icons.people_alt_rounded,
      accentColor: AppColors.primary,
      subtitle: 'Registered households',
    ),
    AdminSummaryMetric(
      label: 'Active Subscriptions',
      value: '864',
      icon: Icons.autorenew_rounded,
      accentColor: AppColors.info,
      subtitle: 'Daily & alternate plans',
    ),
    AdminSummaryMetric(
      label: "Today's Deliveries",
      value: '920',
      icon: Icons.local_shipping_rounded,
      accentColor: AppColors.primary,
      subtitle: 'Assigned morning shift',
    ),
    AdminSummaryMetric(
      label: 'Delivered',
      value: '742',
      icon: Icons.check_circle_rounded,
      accentColor: AppColors.delivered,
      subtitle: 'Completed stops',
    ),
    AdminSummaryMetric(
      label: 'Pending',
      value: '154',
      icon: Icons.schedule_rounded,
      accentColor: AppColors.pending,
      subtitle: 'In-progress routes',
    ),
    AdminSummaryMetric(
      label: 'Not Delivered',
      value: '24',
      icon: Icons.cancel_rounded,
      accentColor: AppColors.notDelivered,
      subtitle: 'Exceptions & lockouts',
    ),
    AdminSummaryMetric(
      label: 'Active Riders',
      value: '18',
      icon: Icons.delivery_dining_rounded,
      accentColor: AppColors.primary,
      subtitle: 'On morning routes',
    ),
  ];
}

/// Route-wise rider summary row for Today's Delivery Overview.
class AdminRiderRouteSummaryItem {
  const AdminRiderRouteSummaryItem({
    required this.riderName,
    required this.routeName,
    required this.assignedCount,
    required this.deliveredCount,
    required this.pendingCount,
    required this.notDeliveredCount,
  });

  final String riderName;
  final String routeName;
  final int assignedCount;
  final int deliveredCount;
  final int pendingCount;
  final int notDeliveredCount;

  static const List<AdminRiderRouteSummaryItem> sampleRoutes = [
    AdminRiderRouteSummaryItem(
      riderName: 'Arjun Mahajan',
      routeName: 'Worli Sea Face Route A',
      assignedCount: 64,
      deliveredCount: 56,
      pendingCount: 6,
      notDeliveredCount: 2,
    ),
    AdminRiderRouteSummaryItem(
      riderName: 'Vikram Shinde',
      routeName: 'Worli Naka Route B',
      assignedCount: 58,
      deliveredCount: 49,
      pendingCount: 8,
      notDeliveredCount: 1,
    ),
    AdminRiderRouteSummaryItem(
      riderName: 'Suresh Pawar',
      routeName: 'Prabhadevi Route C',
      assignedCount: 52,
      deliveredCount: 44,
      pendingCount: 6,
      notDeliveredCount: 2,
    ),
    AdminRiderRouteSummaryItem(
      riderName: 'Karan Jadhav',
      routeName: 'Lower Parel Route D',
      assignedCount: 48,
      deliveredCount: 41,
      pendingCount: 5,
      notDeliveredCount: 2,
    ),
  ];
}

/// Tomorrow's Demand Preview row item.
class AdminTomorrowDemandItem {
  const AdminTomorrowDemandItem({
    required this.productName,
    required this.unit,
    required this.totalQuantity,
    required this.status,
  });

  final String productName;
  final String unit;
  final String totalQuantity;
  final AdminDemandStatus status;

  static const List<AdminTomorrowDemandItem> sampleDemand = [
    AdminTomorrowDemandItem(
      productName: 'A2 Gir Cow Milk',
      unit: '500 ml bottle',
      totalQuantity: '540 units',
      status: AdminDemandStatus.locked,
    ),
    AdminTomorrowDemandItem(
      productName: 'Buffalo Milk',
      unit: '1 L bottle',
      totalQuantity: '310 units',
      status: AdminDemandStatus.locked,
    ),
    AdminTomorrowDemandItem(
      productName: 'Toned Milk',
      unit: '500 ml pack',
      totalQuantity: '260 units',
      status: AdminDemandStatus.draft,
    ),
    AdminTomorrowDemandItem(
      productName: 'Set Curd',
      unit: '500 g cup',
      totalQuantity: '180 units',
      status: AdminDemandStatus.draft,
    ),
    AdminTomorrowDemandItem(
      productName: 'Fresh Paneer',
      unit: '200 g pack',
      totalQuantity: '145 units',
      status: AdminDemandStatus.locked,
    ),
  ];
}

/// Dummy entry for the Dashboard Recent Activity feed.
class AdminRecentActivityItem {
  const AdminRecentActivityItem({
    required this.title,
    required this.description,
    required this.timestamp,
    required this.icon,
    required this.tintColor,
  });

  final String title;
  final String description;
  final String timestamp;
  final IconData icon;
  final Color tintColor;

  static const List<AdminRecentActivityItem> sampleFeed = [
    AdminRecentActivityItem(
      title: 'Subscription created',
      description:
          'Rohan Deshmukh started a daily A2 Gir Cow Milk plan (2 × 500 ml).',
      timestamp: '10 mins ago',
      icon: Icons.autorenew_rounded,
      tintColor: AppColors.primary,
    ),
    AdminRecentActivityItem(
      title: 'Wallet manually credited',
      description:
          'Added ₹500.00 manual credit adjustment to Sneha Kulkarni\'s account (Demo).',
      timestamp: '28 mins ago',
      icon: Icons.account_balance_wallet_outlined,
      tintColor: AppColors.info,
    ),
    AdminRecentActivityItem(
      title: 'Rider assigned to route',
      description:
          'Arjun Mahajan assigned to Worli Sea Face Route A (64 stops).',
      timestamp: '45 mins ago',
      icon: Icons.delivery_dining_rounded,
      tintColor: AppColors.pending,
    ),
    AdminRecentActivityItem(
      title: 'Delivery marked completed',
      description:
          'Stop #14 delivered by Vikram Shinde at Worli Naka Route B.',
      timestamp: '1 hr ago',
      icon: Icons.check_circle_outline_rounded,
      tintColor: AppColors.delivered,
    ),
  ];
}
