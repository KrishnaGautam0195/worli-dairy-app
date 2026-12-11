import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../authentication/auth_session_service.dart';

class ConsumerEditProfileController extends GetxController {
  final AuthSessionService _sessionService = Get.find<AuthSessionService>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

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
}
