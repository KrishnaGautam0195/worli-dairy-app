import 'package:get/get.dart';

import 'dashboard_controller.dart';
import 'delivery_history/delivery_history_controller.dart';
import 'load_summary/load_summary_controller.dart';
import 'profile/profile_controller.dart';
import 'todays_route/todays_route_controller.dart';

class RiderDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RiderDashboardController>(() => RiderDashboardController());
    Get.lazyPut<RiderTodaysRouteController>(
      () => RiderTodaysRouteController(),
    );
    Get.lazyPut<RiderDeliveryHistoryController>(
      () => RiderDeliveryHistoryController(),
    );
    Get.lazyPut<RiderLoadSummaryController>(
      () => RiderLoadSummaryController(),
    );
    Get.lazyPut<RiderProfileController>(() => RiderProfileController());
  }
}
