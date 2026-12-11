import 'package:get/get.dart';

import '../../models/consumer_models.dart';

class ConsumerTransactionDetailsController extends GetxController {
  final Rxn<WalletTransactionRecord> transaction =
      Rxn<WalletTransactionRecord>();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is WalletTransactionRecord) {
      transaction.value = args;
    }
  }
}
