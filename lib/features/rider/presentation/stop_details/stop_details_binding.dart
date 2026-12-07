import 'package:get/get.dart';

import 'stop_details_controller.dart';

class RiderStopDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RiderStopDetailsController>(
      () => RiderStopDetailsController(),
    );
  }
}
