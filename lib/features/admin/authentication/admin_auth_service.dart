import 'package:get/get.dart';

import '../../../core/services/shared_pref_service.dart';

/// Integration boundary contract for Admin authentication.
///
/// Later modules will provide a Supabase-backed implementation authenticating
/// provisioned admin accounts via `supabase.auth.signInWithPassword(...)` and
/// verifying `public.profiles.role == 'admin'` and `is_active == true`.
abstract class AdminAuthBoundary {
  bool get isLoggedIn;
  String get adminEmail;
  Future<bool> login({required String email, required String password});
  Future<void> logout();
}

/// Presentation-only mock authentication service for the Admin Web UI phase.
///
/// SECURITY NOTE: This client-side mock check is strictly temporary until the
/// dedicated trusted Admin authentication module connects provisioned Admin
/// Supabase accounts and verifies `public.profiles` role/active status.
class AdminMockAuthService extends GetxService implements AdminAuthBoundary {
  static const String _prefLoggedInKey = 'admin_mock_logged_in';
  static const String _prefEmailKey = 'admin_mock_email';

  static const String demoEmail = 'admin@worlidairy.com';
  static const String demoPassword = 'Admin@123';

  final RxBool _isLoggedIn = false.obs;
  final RxString _adminEmail = demoEmail.obs;
  final RxBool _hasCompletedSplash = false.obs;

  @override
  bool get isLoggedIn => _isLoggedIn.value;
  @override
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
  @override
  Future<bool> login({required String email, required String password}) async {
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

  @override
  Future<void> logout() async {
    _hasCompletedSplash.value = true;
    _isLoggedIn.value = false;
    await SharedPrefService.setBool(_prefLoggedInKey, false);
  }
}
