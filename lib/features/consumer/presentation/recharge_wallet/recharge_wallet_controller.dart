import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../models/wallet_presentation_item.dart';

class ConsumerRechargeWalletController extends GetxController {
  static const List<int> sampleAmounts = [100, 250, 500, 1000];

  final TextEditingController customAmountController = TextEditingController();

  final RxInt selectedAmount = 500.obs;
  final Rx<WalletPaymentMethod> selectedPaymentMethod =
      WalletPaymentMethod.upi.obs;
  final RxString amountError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    customAmountController.text = '500';
  }

  @override
  void onClose() {
    customAmountController.dispose();
    super.onClose();
  }

  void selectPresetAmount(int amount) {
    selectedAmount.value = amount;
    customAmountController.text = '$amount';
    amountError.value = '';
  }

  void onCustomAmountChanged(String value) {
    final parsed = int.tryParse(value.trim());
    if (parsed == null || parsed <= 0) {
      selectedAmount.value = 0;
    } else {
      selectedAmount.value = parsed;
      amountError.value = '';
    }
  }

  void selectPaymentMethod(WalletPaymentMethod method) {
    selectedPaymentMethod.value = method;
  }

  String get formattedSelectedAmount {
    if (selectedAmount.value <= 0) return '₹—';
    return '₹${selectedAmount.value}';
  }

  void continueToPayment() {
    final parsed = int.tryParse(customAmountController.text.trim()) ?? 0;
    if (parsed <= 0) {
      amountError.value = 'Please enter a valid positive recharge amount.';
      return;
    }

    selectedAmount.value = parsed;
    amountError.value = '';

    Get.toNamed(
      AppRoutes.consumerPaymentReview,
      arguments: {
        'amount': parsed,
        'method': selectedPaymentMethod.value,
      },
    );
  }
}
