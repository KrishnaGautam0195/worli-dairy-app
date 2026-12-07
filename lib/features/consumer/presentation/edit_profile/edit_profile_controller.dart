import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../authentication/auth_session_service.dart';

class ConsumerEditProfileController extends GetxController {
  final AuthSessionService _sessionService = Get.find<AuthSessionService>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  final RxString nameError = ''.obs;
  final RxBool isSaved = false.obs;

  @override
  void onInit() {
    super.onInit();
    final user = _sessionService.currentUser;
    nameController.text = user?.name ?? '';
    phoneController.text = user?.formattedPhone ?? '+91 —';
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    super.onClose();
  }

  void onNameChanged(String value) {
    if (nameError.isNotEmpty) {
      nameError.value = '';
    }
  }

  void saveChanges() {
    if (nameController.text.trim().isEmpty) {
      nameError.value = 'Please enter your name.';
      return;
    }

    nameError.value = '';
    isSaved.value = true;
  }

  void done() {
    isSaved.value = false;
    Get.back();
  }
}
