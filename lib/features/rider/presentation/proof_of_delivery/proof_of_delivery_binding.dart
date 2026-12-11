import 'package:get/get.dart';

import '../../data/rider_repository.dart';
import '../../services/rider_connectivity_service.dart';
import '../../services/rider_device_capture_service.dart';
import '../../services/rider_offline_queue_service.dart';
import 'proof_of_delivery_controller.dart';

class RiderProofOfDeliveryBinding extends Bindings {
  @override
  void dependencies() {
    RiderRepositoryResolver.resolve();
    RiderConnectivityResolver.resolve();
    RiderDeviceCaptureResolver.resolve();
    RiderOfflineQueueResolver.resolve();
    Get.lazyPut<RiderProofOfDeliveryController>(
      () => RiderProofOfDeliveryController(),
    );
  }
}
