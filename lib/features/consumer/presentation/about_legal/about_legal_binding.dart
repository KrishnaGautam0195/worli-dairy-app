import 'package:get/get.dart';

import 'about_legal_controller.dart';

class ConsumerAboutLegalBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerAboutLegalController>(
      () => ConsumerAboutLegalController(),
    );
  }
}
