import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ConsumerSupportController extends GetxController {
  static const List<String> complaintCategories = [
    'Spoilt product',
    'Leaked product',
    'Missed delivery',
  ];

  static const List<Map<String, String>> faqs = [
    {
      'q': 'When are morning dairy orders delivered?',
      'a': 'Scheduled morning deliveries take place between 5:00 AM and 7:00 AM.',
    },
    {
      'q': 'How do I pause deliveries during a vacation?',
      'a': 'Open Subscriptions → Subscription Details → Pause Subscription and choose your From and To dates.',
    },
    {
      'q': 'How do empty glass bottle returns work?',
      'a': 'Rinse empty bottles and place them out for your rider to collect during the next morning delivery.',
    },
  ];

  final TextEditingController referenceController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  final RxString selectedCategory = 'Spoilt product'.obs;
  final RxBool hasPhotoPlaceholder = false.obs;
  final RxString descriptionError = ''.obs;
  final RxBool isSubmitted = false.obs;
  final RxInt expandedFaqIndex = (-1).obs;

  @override
  void onClose() {
    referenceController.dispose();
    descriptionController.dispose();
    super.onClose();
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
  }

  void togglePhotoPlaceholder() {
    hasPhotoPlaceholder.value = !hasPhotoPlaceholder.value;
  }

  void onDescriptionChanged(String value) {
    if (descriptionError.isNotEmpty) {
      descriptionError.value = '';
    }
  }

  void toggleFaq(int index) {
    expandedFaqIndex.value = expandedFaqIndex.value == index ? -1 : index;
  }

  void submitComplaint() {
    if (descriptionController.text.trim().isEmpty) {
      descriptionError.value = 'Please describe the issue before submitting.';
      return;
    }

    descriptionError.value = '';
    isSubmitted.value = true;
  }

  void resetConfirmation() {
    isSubmitted.value = false;
    descriptionController.clear();
    referenceController.clear();
    hasPhotoPlaceholder.value = false;
  }
}
