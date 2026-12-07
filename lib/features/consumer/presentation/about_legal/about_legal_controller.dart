import 'package:get/get.dart';

import '../../../authentication/auth_session_service.dart';

class ConsumerAboutLegalController extends GetxController {
  final AuthSessionService _sessionService = Get.find<AuthSessionService>();

  void logout() => _sessionService.logout();
}
