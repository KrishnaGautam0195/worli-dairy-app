import 'package:get/get.dart';

import '../../../../authentication/auth_models.dart';
import '../../../../authentication/auth_session_service.dart';

class RiderProfileController extends GetxController {
  final AuthSessionService _sessionService = Get.find<AuthSessionService>();

  AuthUser? get currentUser => _sessionService.currentUser;

  void logout() => _sessionService.logout();
}
