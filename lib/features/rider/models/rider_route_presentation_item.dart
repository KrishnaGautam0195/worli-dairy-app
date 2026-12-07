import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// Delivery status values displayed on Rider route stop cards.
enum RiderStopStatus {
  pending(
    label: 'Pending',
    color: AppColors.pending,
    icon: Icons.schedule_rounded,
  ),
  delivered(
    label: 'Delivered',
    color: AppColors.delivered,
    icon: Icons.check_circle_rounded,
  ),
  notDelivered(
    label: 'Not delivered',
    color: AppColors.notDelivered,
    icon: Icons.cancel_rounded,
  );

  const RiderStopStatus({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;
}

/// Presentation-only states for inspecting the Today's Route UI locally.
enum RiderRouteViewState {
  stops('Stops List'),
  noRoute('No Route'),
  noStops('No Stops'),
  loading('Loading');

  const RiderRouteViewState(this.label);

  final String label;
}

/// Product quantity entry shown on a delivery stop card.
class RiderStopProductItem {
  const RiderStopProductItem({
    required this.productName,
    required this.quantityUnit,
  });

  final String productName;
  final String quantityUnit;
}

/// Static sample presentation data for a single stop on Today's Route.
class RiderStopPresentationItem {
  const RiderStopPresentationItem({
    required this.stopNumber,
    required this.customerNamePlaceholder,
    required this.addressPlaceholder,
    this.latitude,
    this.longitude,
    required this.products,
    required this.deliveryInstruction,
    required this.status,
  });

  final int stopNumber;
  final String customerNamePlaceholder;
  final String addressPlaceholder;
  final double? latitude;
  final double? longitude;
  final List<RiderStopProductItem> products;
  final String deliveryInstruction;
  final RiderStopStatus status;

  /// Ordered sample delivery stops across India West & Jaipur with real coordinates.
  static const List<RiderStopPresentationItem> sampleStops = [
    RiderStopPresentationItem(
      stopNumber: 1,
      customerNamePlaceholder: 'Rohan Deshmukh',
      addressPlaceholder:
          'Sea Breeze Residency, Worli Sea Face, Mumbai, Maharashtra 400018',
      latitude: 19.0169,
      longitude: 72.8156,
      products: [
        RiderStopProductItem(
          productName: 'A2 Gir Cow Milk (Sample)',
          quantityUnit: '2 × 500 ml',
        ),
        RiderStopProductItem(
          productName: 'Fresh Paneer (Sample)',
          quantityUnit: '1 × 200 g',
        ),
      ],
      deliveryInstruction: 'Hang the bag on the gate',
      status: RiderStopStatus.pending,
    ),
    RiderStopPresentationItem(
      stopNumber: 2,
      customerNamePlaceholder: 'Sneha Kulkarni',
      addressPlaceholder:
          'MI Road, Panch Batti, Jayanti Market, Jaipur, Rajasthan 302001',
      latitude: 26.9154,
      longitude: 75.8117,
      products: [
        RiderStopProductItem(
          productName: 'Buffalo Milk (Sample)',
          quantityUnit: '1 × 1 L',
        ),
      ],
      deliveryInstruction: 'Leave at the door',
      status: RiderStopStatus.delivered,
    ),
    RiderStopPresentationItem(
      stopNumber: 3,
      customerNamePlaceholder: 'Amitabh Joshi',
      addressPlaceholder:
          'FC Road, Deccan Gymkhana, Shivajinagar, Pune, Maharashtra 411004',
      latitude: 18.5236,
      longitude: 73.8412,
      products: [
        RiderStopProductItem(
          productName: 'Set Curd (Sample)',
          quantityUnit: '2 × 400 g',
        ),
        RiderStopProductItem(
          productName: 'Bilona Ghee (Sample)',
          quantityUnit: '1 × 500 ml',
        ),
      ],
      deliveryInstruction: 'Ring the bell',
      status: RiderStopStatus.notDelivered,
    ),
    RiderStopPresentationItem(
      stopNumber: 4,
      customerNamePlaceholder: 'Meera Patel',
      addressPlaceholder:
          'CG Road, Navrangpura, Ahmedabad, Gujarat 380009',
      latitude: 23.0285,
      longitude: 72.5594,
      products: [
        RiderStopProductItem(
          productName: 'Cow Milk (Sample)',
          quantityUnit: '2 × 1 L',
        ),
      ],
      deliveryInstruction: 'Call before delivery at the main gate',
      status: RiderStopStatus.pending,
    ),
  ];
}
