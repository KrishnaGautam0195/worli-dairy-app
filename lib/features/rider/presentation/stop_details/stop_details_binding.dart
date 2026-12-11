import 'package:get/get.dart';

import '../../data/rider_repository.dart';
import '../../services/rider_offline_queue_service.dart';
import 'stop_details_controller.dart';

class RiderStopDetailsBinding extends Bindings {
  @override
  void dependencies() {
    RiderRepositoryResolver.resolve();
    RiderOfflineQueueResolver.resolve();
    Get.lazyPut<RiderStopDetailsController>(() => RiderStopDetailsController());
  }
}
