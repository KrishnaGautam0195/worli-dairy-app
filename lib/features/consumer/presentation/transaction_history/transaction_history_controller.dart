import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../models/wallet_presentation_item.dart';

class ConsumerTransactionHistoryController extends GetxController {
  final RxBool showEmptyPreview = false.obs;

  final List<WalletTransactionPresentationItem> categoryPlaceholders =
      WalletTransactionPresentationItem.categoryPlaceholders;

  void toggleEmptyPreview() {
    showEmptyPreview.value = !showEmptyPreview.value;
  }

  void openTransactionDetails(WalletTransactionPresentationItem item) {
    Get.toNamed(AppRoutes.consumerTransactionDetails, arguments: item);
  }
}
