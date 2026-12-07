import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// Date filter options displayed on the Rider Delivery History screen.
enum RiderHistoryDateFilter {
  today('Today'),
  yesterday('Yesterday'),
  last7Days('Last 7 days'),
  customRange('Custom date range');

  const RiderHistoryDateFilter(this.label);

  final String label;
}

/// Final delivery status for a historical delivery record.
enum RiderHistoryStatus {
  delivered(
    label: 'Delivered',
    color: AppColors.delivered,
    icon: Icons.check_circle_rounded,
  ),
  notDelivered(
    label: 'Not Delivered',
    color: AppColors.notDelivered,
    icon: Icons.cancel_rounded,
  );

  const RiderHistoryStatus({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;
}

/// Product and quantity entry in a past delivery record.
class RiderHistoryProductItem {
  const RiderHistoryProductItem({
    required this.productName,
    required this.quantityUnit,
  });

  final String productName;
  final String quantityUnit;
}

/// Dummy presentation model for a Rider Delivery History entry.
class RiderDeliveryHistoryItem {
  const RiderDeliveryHistoryItem({
    required this.id,
    required this.deliveryDate,
    required this.deliveryTime,
    required this.customerName,
    required this.customerPhone,
    required this.address,
    required this.products,
    required this.status,
    this.notDeliveredReason,
  });

  final String id;
  final String deliveryDate;
  final String deliveryTime;
  final String customerName;
  final String customerPhone;
  final String address;
  final List<RiderHistoryProductItem> products;
  final RiderHistoryStatus status;
  final String? notDeliveredReason;

  /// Realistic static dummy records for presentation-only review.
  static const List<RiderDeliveryHistoryItem> sampleRecords = [
    RiderDeliveryHistoryItem(
      id: 'hist_1',
      deliveryDate: '08 Dec 2026',
      deliveryTime: '06:12 AM',
      customerName: 'Rohan Deshmukh',
      customerPhone: '+91 98201 44120',
      address: 'Flat 402, Sea Breeze Residency, Worli Sea Face',
      products: [
        RiderHistoryProductItem(
          productName: 'A2 Gir Cow Milk',
          quantityUnit: '2 × 500 ml',
        ),
        RiderHistoryProductItem(
          productName: 'Fresh Paneer',
          quantityUnit: '1 × 200 g',
        ),
      ],
      status: RiderHistoryStatus.delivered,
    ),
    RiderDeliveryHistoryItem(
      id: 'hist_2',
      deliveryDate: '08 Dec 2026',
      deliveryTime: '06:24 AM',
      customerName: 'Sneha Kulkarni',
      customerPhone: '+91 98192 33018',
      address: 'Wing B, Flat 105, Venus Apartments, Worli Naka',
      products: [
        RiderHistoryProductItem(
          productName: 'Buffalo Milk',
          quantityUnit: '1 × 1 L',
        ),
      ],
      status: RiderHistoryStatus.notDelivered,
      notDeliveredReason: 'Customer unavailable',
    ),
    RiderDeliveryHistoryItem(
      id: 'hist_3',
      deliveryDate: '07 Dec 2026',
      deliveryTime: '06:35 AM',
      customerName: 'Amitabh Joshi',
      customerPhone: '+91 97694 55109',
      address: 'Row House 3, Worli Koliwada Lane',
      products: [
        RiderHistoryProductItem(
          productName: 'Set Curd',
          quantityUnit: '2 × 400 g',
        ),
        RiderHistoryProductItem(
          productName: 'Bilona Ghee',
          quantityUnit: '1 × 500 ml',
        ),
      ],
      status: RiderHistoryStatus.notDelivered,
      notDeliveredReason: 'Gate locked',
    ),
    RiderDeliveryHistoryItem(
      id: 'hist_4',
      deliveryDate: '07 Dec 2026',
      deliveryTime: '06:48 AM',
      customerName: 'Priya Nair',
      customerPhone: '+91 98330 77812',
      address: 'Flat 901, Lotus Tower, Annie Besant Road, Worli',
      products: [
        RiderHistoryProductItem(
          productName: 'A2 Gir Cow Milk',
          quantityUnit: '1 × 1 L',
        ),
        RiderHistoryProductItem(
          productName: 'Buttermilk',
          quantityUnit: '2 × 250 ml',
        ),
      ],
      status: RiderHistoryStatus.delivered,
    ),
    RiderDeliveryHistoryItem(
      id: 'hist_5',
      deliveryDate: '06 Dec 2026',
      deliveryTime: '06:56 AM',
      customerName: 'Vikram Sawant',
      customerPhone: '+91 98215 61204',
      address: 'Plot 14, Shivaji Nagar Society, Worli',
      products: [
        RiderHistoryProductItem(
          productName: 'Buffalo Milk',
          quantityUnit: '2 × 500 ml',
        ),
      ],
      status: RiderHistoryStatus.notDelivered,
      notDeliveredReason: 'Address not found',
    ),
    RiderDeliveryHistoryItem(
      id: 'hist_6',
      deliveryDate: '05 Dec 2026',
      deliveryTime: '07:08 AM',
      customerName: 'Meera Patwardhan',
      customerPhone: '+91 99204 88192',
      address: 'Flat 204, Sagar Tarang CHS, Worli Dairy Road',
      products: [
        RiderHistoryProductItem(
          productName: 'A2 Gir Cow Milk',
          quantityUnit: '1 × 500 ml',
        ),
      ],
      status: RiderHistoryStatus.notDelivered,
      notDeliveredReason: 'Missed delivery window',
    ),
  ];
}
