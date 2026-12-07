import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/routes/app_routes.dart';
import '../../../models/product_sample_item.dart';

class ConsumerProductsController extends GetxController {
  static const List<String> categories = [
    'All',
    'Milk',
    'Curd',
    'Paneer',
    'Ghee',
    'Butter',
  ];

  static const List<ProductSampleItem> sampleProducts = [
    ProductSampleItem(
      id: 'cow_milk_500ml',
      name: 'Cow Milk',
      category: 'Milk',
      unit: '500 ml',
      priceLabel: '₹60',
      shortDescription: 'Sample product example — fresh morning cow milk.',
      fullDescription:
          'Presentation sample item. Farm-fresh morning cow milk packed hygienically for daily doorstep delivery.',
      icon: Icons.local_drink_rounded,
      isAssignmentSample: true,
    ),
    ProductSampleItem(
      id: 'buffalo_milk_sample',
      name: 'Buffalo Milk (Sample)',
      category: 'Milk',
      unit: '500 ml',
      priceLabel: '₹—',
      shortDescription: 'Rich creamy milk placeholder for catalogue preview.',
      fullDescription:
          'Presentation placeholder item. Final pricing, pack sizes, and availability will load from the backend in a later phase.',
      icon: Icons.local_drink_outlined,
    ),
    ProductSampleItem(
      id: 'fresh_curd_sample',
      name: 'Fresh Curd (Sample)',
      category: 'Curd',
      unit: '400 g',
      priceLabel: '₹—',
      shortDescription: 'Thick, smooth curd placeholder for catalogue preview.',
      fullDescription:
          'Presentation placeholder item. Final pricing, pack sizes, and availability will load from the backend in a later phase.',
      icon: Icons.rice_bowl_outlined,
    ),
    ProductSampleItem(
      id: 'fresh_paneer_sample',
      name: 'Fresh Paneer (Sample)',
      category: 'Paneer',
      unit: '200 g',
      priceLabel: '₹—',
      shortDescription: 'Soft paneer block placeholder for catalogue preview.',
      fullDescription:
          'Presentation placeholder item. Final pricing, pack sizes, and availability will load from the backend in a later phase.',
      icon: Icons.breakfast_dining_outlined,
    ),
    ProductSampleItem(
      id: 'desi_ghee_sample',
      name: 'Desi Ghee (Sample)',
      category: 'Ghee',
      unit: '500 ml',
      priceLabel: '₹—',
      shortDescription: 'Cultured desi ghee placeholder for catalogue preview.',
      fullDescription:
          'Presentation placeholder item. Final pricing, jar sizes, and availability will load from the backend in a later phase.',
      icon: Icons.emoji_food_beverage_outlined,
    ),
    ProductSampleItem(
      id: 'white_butter_sample',
      name: 'White Butter (Sample)',
      category: 'Butter',
      unit: '250 g',
      priceLabel: '₹—',
      shortDescription: 'Freshly churned butter placeholder for catalogue preview.',
      fullDescription:
          'Presentation placeholder item. Final pricing, pack sizes, and availability will load from the backend in a later phase.',
      icon: Icons.bakery_dining_outlined,
    ),
  ];

  final TextEditingController searchController = TextEditingController();
  final RxString selectedCategory = 'All'.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  List<ProductSampleItem> get filteredProducts {
    final category = selectedCategory.value;
    final query = searchQuery.value.trim().toLowerCase();

    return sampleProducts.where((product) {
      final matchesCategory =
          category == 'All' || product.category == category;
      final matchesQuery =
          query.isEmpty || product.name.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }

  void resetFilters() {
    clearSearch();
    selectedCategory.value = 'All';
  }

  void openProductDetails(ProductSampleItem product) {
    Get.toNamed(AppRoutes.consumerProductDetails, arguments: product);
  }
}
