import 'package:get/get.dart';

import '../../data/rider_repository.dart';
import '../../services/rider_connectivity_service.dart';
import '../../services/rider_offline_queue_service.dart';
import 'delivery_actions_controller.dart';

class RiderDeliveryActionsBinding extends Bindings {
  @override
  void dependencies() {
    RiderRepositoryResolver.resolve();
    RiderConnectivityResolver.resolve();
    RiderOfflineQueueResolver.resolve();
    Get.lazyPut<RiderDeliveryActionsController>(
      () => RiderDeliveryActionsController(),
    );
  }
}
