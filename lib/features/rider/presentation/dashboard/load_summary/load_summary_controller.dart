import 'package:get/get.dart';

import '../../../models/rider_load_summary_item.dart';
import '../dashboard_controller.dart';

class RiderLoadSummaryController extends GetxController {
  final RxSet<String> collectedIds = <String>{'load_cow_milk'}.obs;
  final RxBool showEmptyState = false.obs;

  String get deliveryDatePlaceholder => '08 Dec 2026';

  List<RiderLoadSummaryItem> get items => RiderLoadSummaryItem.sampleItems;

  int get collectedCount => collectedIds.length;
  int get pendingCount => items.length - collectedIds.length;

  bool isCollected(String itemId) => collectedIds.contains(itemId);

  void toggleItemCollected(String itemId) {
    if (collectedIds.contains(itemId)) {
      collectedIds.remove(itemId);
    } else {
      collectedIds.add(itemId);
    }
  }

  void toggleEmptyState() {
    showEmptyState.value = !showEmptyState.value;
  }

  void returnToDashboard() {
    if (Get.isRegistered<RiderDashboardController>()) {
      Get.find<RiderDashboardController>().changeTab(0);
    } else {
      Get.back<void>();
    }
  }
}
