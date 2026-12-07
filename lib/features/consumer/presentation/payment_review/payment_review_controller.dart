import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../models/wallet_presentation_item.dart';

class ConsumerPaymentReviewController extends GetxController {
  late final int amount;
  late final WalletPaymentMethod paymentMethod;

  final Rx<PaymentResultState> currentState = PaymentResultState.review.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      amount = (args['amount'] as int?) ?? 500;
      paymentMethod =
          (args['method'] as WalletPaymentMethod?) ?? WalletPaymentMethod.upi;
    } else {
      amount = 500;
      paymentMethod = WalletPaymentMethod.upi;
    }
  }

  void showState(PaymentResultState state) {
    currentState.value = state;
  }

  void backToWallet() {
    var foundDashboard = false;
    Get.until((route) {
      if (route.settings.name == AppRoutes.consumerNavigation) {
        foundDashboard = true;
        return true;
      }
      return route.isFirst;
    });
    if (!foundDashboard) {
      Get.back();
    }
  }
}
