import 'package:get/get.dart';

import '../../models/wallet_presentation_item.dart';

class ConsumerTransactionDetailsController extends GetxController {
  late final WalletTransactionPresentationItem transaction;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is WalletTransactionPresentationItem) {
      transaction = args;
    } else {
      transaction = WalletTransactionPresentationItem.categoryPlaceholders.first;
    }
  }
}
