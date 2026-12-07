import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ConsumerDeliveryInstructionsController extends GetxController {
  static const List<String> presetOptions = [
    'Ring the bell',
    'Leave at the door',
    'Hang the bag on the gate',
  ];

  final TextEditingController notesController = TextEditingController();
  final RxnString selectedPreset = RxnString('Ring the bell');
  final RxString validationError = ''.obs;
  final RxBool isSaved = false.obs;

  @override
  void onClose() {
    notesController.dispose();
    super.onClose();
  }

  void selectPreset(String option) {
    selectedPreset.value = option;
    validationError.value = '';
  }

  void onNotesChanged(String value) {
    if (validationError.isNotEmpty) {
      validationError.value = '';
    }
  }

  void cancel() => Get.back();

  void saveInstructions() {
    final hasPreset = selectedPreset.value != null;
    final hasNotes = notesController.text.trim().isNotEmpty;
    if (!hasPreset && !hasNotes) {
      validationError.value =
          'Please select an instruction or enter additional notes.';
      return;
    }

    validationError.value = '';
    isSaved.value = true;
  }

  void done() {
    isSaved.value = false;
    Get.back();
  }
}
