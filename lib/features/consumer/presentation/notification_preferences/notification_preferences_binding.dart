import 'package:get/get.dart';

import 'notification_preferences_controller.dart';

class ConsumerNotificationPreferencesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerNotificationPreferencesController>(
      () => ConsumerNotificationPreferencesController(),
    );
  }
}
