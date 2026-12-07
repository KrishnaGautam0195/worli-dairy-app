import 'package:get/get.dart';

import '../../core/routes/app_routes.dart';
import '../authentication/auth_models.dart';

class RoleSelectionController extends GetxController {
  void onConsumerSelected() {
    Get.toNamed(AppRoutes.login, arguments: UserRole.consumer);
  }

  void onRiderSelected() {
    Get.toNamed(AppRoutes.login, arguments: UserRole.rider);
  }
}
