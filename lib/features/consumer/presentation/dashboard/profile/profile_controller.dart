import 'package:get/get.dart';

import '../../../../../core/routes/app_routes.dart';
import '../../../../authentication/auth_models.dart';
import '../../../../authentication/auth_session_service.dart';

class ConsumerProfileController extends GetxController {
  final AuthSessionService _sessionService = Get.find<AuthSessionService>();

  AuthUser? get currentUser => _sessionService.currentUser;

  void openEditProfile() => Get.toNamed(AppRoutes.consumerEditProfile);

  void openDeliveryAddress() => Get.toNamed(AppRoutes.consumerDeliveryAddress);

  void openDeliveryInstructions() =>
      Get.toNamed(AppRoutes.consumerDeliveryInstructions);

  void openBottleReturn() => Get.toNamed(AppRoutes.consumerBottleReturn);

  void openSupport() => Get.toNamed(AppRoutes.consumerSupport);

  void openNotificationPreferences() =>
      Get.toNamed(AppRoutes.consumerNotificationPreferences);

  void openAboutLegal() => Get.toNamed(AppRoutes.consumerAboutLegal);

  void logout() => _sessionService.logout();
}
