import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/routes/app_routes.dart';
import '../../../data/consumer_repository.dart';
import '../../../models/consumer_models.dart';

class ConsumerProductsController extends GetxController {
  ConsumerProductsController({ConsumerRepository? repository})
    : _repositoryOverride = repository;

  final ConsumerRepository? _repositoryOverride;
  ConsumerRepository get _repository =>
      _repositoryOverride ?? ConsumerRepositoryResolver.resolve();

  final TextEditingController searchController = TextEditingController();
  final RxList<ConsumerProduct> products = <ConsumerProduct>[].obs;
  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();

  final RxString selectedCategory = 'All'.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadProducts();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  List<String> get categories {
    final distinct = products.map((p) => p.category).toSet().toList()..sort();
    return ['All', ...distinct];
  }

  List<ConsumerProduct> get filteredProducts {
    final category = selectedCategory.value;
    final query = searchQuery.value.trim().toLowerCase();

    return products.where((product) {
      final matchesCategory = category == 'All' || product.category == category;
      final matchesQuery =
          query.isEmpty ||
          product.productName.toLowerCase().contains(query) ||
          (product.description?.toLowerCase().contains(query) ?? false);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  Future<void> loadProducts() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final list = await _repository.fetchActiveProducts();
      products.assignAll(list);
      if (selectedCategory.value != 'All' &&
          !categories.contains(selectedCategory.value)) {
        selectedCategory.value = 'All';
      }
    } on ConsumerApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unable to load dairy products right now.';
    } finally {
      isLoading.value = false;
    }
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

  void openProductDetails(ConsumerProduct product) {
    Get.toNamed(AppRoutes.consumerProductDetails, arguments: product);
  }
}
