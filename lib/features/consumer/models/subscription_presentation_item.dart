import 'package:flutter/material.dart';

enum SubscriptionFrequency {
  daily,
  alternateDays,
  selectedWeekdays,
}

extension SubscriptionFrequencyX on SubscriptionFrequency {
  String get label {
    switch (this) {
      case SubscriptionFrequency.daily:
        return 'Daily';
      case SubscriptionFrequency.alternateDays:
        return 'Alternate Days';
      case SubscriptionFrequency.selectedWeekdays:
        return 'Selected Weekdays';
    }
  }
}

class SubscriptionPresentationItem {
  final String id;
  final String productName;
  final String unit;
  final String quantityDisplay;
  final int initialQuantity;
  final String frequencyDisplay;
  final List<String> selectedWeekdays;
  final String startDateDisplay;
  final String statusDisplay;
  final IconData icon;

  const SubscriptionPresentationItem({
    required this.id,
    required this.productName,
    required this.unit,
    required this.quantityDisplay,
    required this.initialQuantity,
    required this.frequencyDisplay,
    this.selectedWeekdays = const [],
    required this.startDateDisplay,
    required this.statusDisplay,
    this.icon = Icons.local_drink_rounded,
  });

  static const SubscriptionPresentationItem neutralPlaceholder =
      SubscriptionPresentationItem(
    id: 'sub_placeholder',
    productName: 'Subscribed Product Placeholder',
    unit: 'Unit placeholder',
    quantityDisplay: 'Qty: —',
    initialQuantity: 1,
    frequencyDisplay: 'Frequency placeholder',
    selectedWeekdays: ['Mon', 'Wed', 'Fri'],
    startDateDisplay: 'Start date placeholder',
    statusDisplay: 'Status Placeholder',
    icon: Icons.local_drink_rounded,
  );
}
