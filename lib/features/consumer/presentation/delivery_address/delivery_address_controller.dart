import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ConsumerDeliveryAddressController extends GetxController {
  final TextEditingController houseController = TextEditingController();
  final TextEditingController streetController = TextEditingController();
  final TextEditingController landmarkController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController pinCodeController = TextEditingController();

  final RxBool isEditing = true.obs;
  final RxBool isSaved = false.obs;

  final RxString houseError = ''.obs;
  final RxString streetError = ''.obs;
  final RxString cityError = ''.obs;
  final RxString pinError = ''.obs;

  @override
  void onClose() {
    houseController.dispose();
    streetController.dispose();
    landmarkController.dispose();
    cityController.dispose();
    pinCodeController.dispose();
    super.onClose();
  }

  void enableEdit() {
    isEditing.value = true;
  }

  void cancelEdit() => Get.back();

  void clearHouseError(String _) {
    if (houseError.isNotEmpty) houseError.value = '';
  }

  void clearStreetError(String _) {
    if (streetError.isNotEmpty) streetError.value = '';
  }

  void clearCityError(String _) {
    if (cityError.isNotEmpty) cityError.value = '';
  }

  void clearPinError(String _) {
    if (pinError.isNotEmpty) pinError.value = '';
  }

  void saveAddress() {
    var hasError = false;

    if (houseController.text.trim().isEmpty) {
      houseError.value = 'Please enter house or flat number.';
      hasError = true;
    } else {
      houseError.value = '';
    }

    if (streetController.text.trim().isEmpty) {
      streetError.value = 'Please enter street or locality.';
      hasError = true;
    } else {
      streetError.value = '';
    }

    if (cityController.text.trim().isEmpty) {
      cityError.value = 'Please enter city.';
      hasError = true;
    } else {
      cityError.value = '';
    }

    final pin = pinCodeController.text.trim();
    if (pin.length != 6) {
      pinError.value = 'Enter a valid 6-digit PIN code.';
      hasError = true;
    } else {
      pinError.value = '';
    }

    if (hasError) return;
    isSaved.value = true;
  }

  void done() {
    isSaved.value = false;
    Get.back();
  }
}
