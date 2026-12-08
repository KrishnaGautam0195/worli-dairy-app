import 'package:get/get.dart';

import '../../../core/services/shared_pref_service.dart';

/// Presentation-only mock authentication service for the Admin Web UI phase.
///
/// SECURITY NOTE: This client-side mock check is strictly for static UI
/// demonstration and must be replaced with server-verified authentication and
/// role authorization before production deployment.
class AdminMockAuthService extends GetxService {
  static const String _prefLoggedInKey = 'admin_mock_logged_in';
  static const String _prefEmailKey = 'admin_mock_email';

  static const String demoEmail = 'admin@worlidairy.com';
  static const String demoPassword = 'Admin@123';

  final RxBool _isLoggedIn = false.obs;
  final RxString _adminEmail = demoEmail.obs;
  final RxBool _hasCompletedSplash = false.obs;

  bool get isLoggedIn => _isLoggedIn.value;
  String get adminEmail => _adminEmail.value;
  bool get hasCompletedSplash => _hasCompletedSplash.value;

  void markSplashCompleted() {
    _hasCompletedSplash.value = true;
  }

  @override
  void onInit() {
    super.onInit();
    restoreSession();
  }

  /// Restores persisted mock login state across browser refreshes on Web.
  void restoreSession() {
    _isLoggedIn.value = SharedPrefService.getBool(_prefLoggedInKey) ?? false;
    final savedEmail = SharedPrefService.getString(_prefEmailKey);
    if (savedEmail != null && savedEmail.isNotEmpty) {
      _adminEmail.value = savedEmail;
    }
  }

  /// Validates against static demo credentials and persists mock session state.
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail == demoEmail && password == demoPassword) {
      _isLoggedIn.value = true;
      _adminEmail.value = normalizedEmail;
      await SharedPrefService.setBool(_prefLoggedInKey, true);
      await SharedPrefService.setString(_prefEmailKey, normalizedEmail);
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    _hasCompletedSplash.value = true;
    _isLoggedIn.value = false;
    await SharedPrefService.setBool(_prefLoggedInKey, false);
  }
}
