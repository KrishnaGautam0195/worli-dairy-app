import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';

/// Standard dairy product categories supported in Admin Product Management.
const List<String> kAdminProductCategories = [
  'Milk',
  'Curd & Yogurt',
  'Paneer',
  'Ghee',
  'Buttermilk',
  'Other Dairy Products',
];

/// Standard unit options supported in Admin Product Management.
const List<String> kAdminProductUnits = [
  '250 ml',
  '500 ml',
  '1 L',
  '200 g',
  '500 g',
  '1 kg',
  'Piece',
];

/// Local visual preview presets used for static UI product thumbnails.
enum AdminProductImagePreset {
  milkBottle(
    label: 'Milk Bottle',
    icon: Icons.local_drink_rounded,
    tint: AppColors.primary,
  ),
  buffaloMilk(
    label: 'Rich Milk Pouch',
    icon: Icons.water_drop_rounded,
    tint: AppColors.info,
  ),
  curdBowl(
    label: 'Curd & Yogurt Cup',
    icon: Icons.rice_bowl_rounded,
    tint: AppColors.delivered,
  ),
  paneerBlock(
    label: 'Fresh Paneer Pack',
    icon: Icons.grid_view_rounded,
    tint: AppColors.reward,
  ),
  buttermilkGlass(
    label: 'Buttermilk Glass',
    icon: Icons.emoji_food_beverage_rounded,
    tint: AppColors.pending,
  ),
  gheeJar(
    label: 'Pure Ghee Jar',
    icon: Icons.inventory_2_rounded,
    tint: AppColors.warning,
  );

  const AdminProductImagePreset({
    required this.label,
    required this.icon,
    required this.tint,
  });

  final String label;
  final IconData icon;
  final Color tint;
}

/// Sort order choices for the Admin Product list and table.
enum AdminProductSortOption {
  nameAsc('Name: A to Z'),
  nameDesc('Name: Z to A'),
  priceAsc('Price: Low to High'),
  priceDesc('Price: High to Low');

  const AdminProductSortOption(this.label);

  final String label;
}

/// Availability filter options in Product Management.
enum AdminProductStatusFilter {
  all('All Status'),
  active('Active'),
  inactive('Inactive');

  const AdminProductStatusFilter(this.label);

  final String label;
}

/// Domain presentation model for an Admin-managed dairy product.
class AdminProductModel {
  const AdminProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.unit,
    required this.priceInr,
    required this.imagePreset,
    required this.isActive,
    required this.lastUpdated,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final String unit;
  final double priceInr;
  final AdminProductImagePreset imagePreset;
  final bool isActive;
  final String lastUpdated;
  final String? imageUrl;

  /// Formats price in INR cleanly without unnecessary `.00` decimals.
  String get formattedPrice {
    if (priceInr == priceInr.roundToDouble()) {
      return '₹${priceInr.toInt()}';
    }
    return '₹${priceInr.toStringAsFixed(2)}';
  }

  AdminProductModel copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    String? unit,
    double? priceInr,
    AdminProductImagePreset? imagePreset,
    bool? isActive,
    String? lastUpdated,
    String? imageUrl,
  }) {
    return AdminProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      unit: unit ?? this.unit,
      priceInr: priceInr ?? this.priceInr,
      imagePreset: imagePreset ?? this.imagePreset,
      isActive: isActive ?? this.isActive,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
