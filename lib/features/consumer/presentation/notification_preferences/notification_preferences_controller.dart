import 'package:get/get.dart';

class ConsumerNotificationPreferencesController extends GetxController {
  final RxBool deliveryUpdates = true.obs;
  final RxBool walletUpdates = true.obs;
  final RxBool offersAndRewards = true.obs;

  void toggleDeliveryUpdates(bool value) => deliveryUpdates.value = value;

  void toggleWalletUpdates(bool value) => walletUpdates.value = value;

  void toggleOffersAndRewards(bool value) => offersAndRewards.value = value;
}
