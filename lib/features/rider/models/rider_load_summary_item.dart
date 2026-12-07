import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// Collection status for a product in the Rider Load Summary checklist.
enum RiderLoadCollectionStatus {
  pending(
    label: 'Pending',
    color: AppColors.pending,
    icon: Icons.radio_button_unchecked_rounded,
  ),
  collected(
    label: 'Collected',
    color: AppColors.delivered,
    icon: Icons.check_circle_rounded,
  );

  const RiderLoadCollectionStatus({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;
}

/// Dummy presentation model for a product required in the Rider's hub load.
class RiderLoadSummaryItem {
  const RiderLoadSummaryItem({
    required this.id,
    required this.productName,
    required this.variant,
    required this.requiredQuantity,
    required this.measurementUnit,
    required this.icon,
  });

  final String id;
  final String productName;
  final String variant;
  final int requiredQuantity;
  final String measurementUnit;
  final IconData icon;

  /// Realistic static dummy dairy stock items for Load Summary presentation.
  static const List<RiderLoadSummaryItem> sampleItems = [
    RiderLoadSummaryItem(
      id: 'load_cow_milk',
      productName: 'Cow Milk',
      variant: '500 ml',
      requiredQuantity: 18,
      measurementUnit: 'bottles',
      icon: Icons.local_drink_rounded,
    ),
    RiderLoadSummaryItem(
      id: 'load_buffalo_milk',
      productName: 'Buffalo Milk',
      variant: '1 litre',
      requiredQuantity: 10,
      measurementUnit: 'bottles',
      icon: Icons.water_drop_rounded,
    ),
    RiderLoadSummaryItem(
      id: 'load_toned_milk',
      productName: 'Toned Milk',
      variant: '500 ml',
      requiredQuantity: 8,
      measurementUnit: 'packets',
      icon: Icons.inventory_2_rounded,
    ),
    RiderLoadSummaryItem(
      id: 'load_curd',
      productName: 'Curd',
      variant: '500 g',
      requiredQuantity: 6,
      measurementUnit: 'units',
      icon: Icons.rice_bowl_rounded,
    ),
    RiderLoadSummaryItem(
      id: 'load_buttermilk',
      productName: 'Buttermilk',
      variant: '250 ml',
      requiredQuantity: 6,
      measurementUnit: 'packets',
      icon: Icons.coffee_rounded,
    ),
    RiderLoadSummaryItem(
      id: 'load_paneer',
      productName: 'Paneer',
      variant: '200 g',
      requiredQuantity: 4,
      measurementUnit: 'packets',
      icon: Icons.breakfast_dining_rounded,
    ),
  ];
}
