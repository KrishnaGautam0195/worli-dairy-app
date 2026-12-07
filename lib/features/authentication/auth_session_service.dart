import 'package:get/get.dart';

import '../../core/routes/app_routes.dart';
import 'auth_models.dart';

class AuthSessionService extends GetxService {
  final Rxn<AuthUser> _currentUser = Rxn<AuthUser>();

  AuthUser? get currentUser => _currentUser.value;
  bool get isAuthenticated => _currentUser.value != null;
  UserRole? get currentRole => _currentUser.value?.role;
  String? get userId => _currentUser.value?.id;

  void setSession(AuthUser user) {
    _currentUser.value = user;
  }

  void clearSession() {
    _currentUser.value = null;
  }

  void logout() {
    clearSession();
    Get.offAllNamed(AppRoutes.roleSelection);
  }
}
