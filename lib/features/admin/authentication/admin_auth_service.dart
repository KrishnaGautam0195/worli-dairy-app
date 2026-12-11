import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Authentication boundary used by Admin screens.
abstract class AdminAuthBoundary {
  bool get isLoggedIn;
  String get adminEmail;
  Future<bool> login({required String email, required String password});
  Future<void> logout();
}

/// Supabase Auth implementation. A valid Supabase user is not sufficient:
/// the matching profile must also be an active Admin.
class AdminMockAuthService extends GetxService implements AdminAuthBoundary {
  /// Retained only so legacy UI tests compile; these are not valid credentials.
  @Deprecated('Use a provisioned Supabase Admin account.')
  static const String demoEmail = 'admin-preview@example.invalid';
  @Deprecated('Demo password authentication has been removed.')
  static const String demoPassword = '';
  AdminMockAuthService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  final RxBool _isLoggedIn = false.obs;
  final RxString _adminEmail = ''.obs;
  final RxBool _hasCompletedSplash = false.obs;

  @override
  bool get isLoggedIn => _isLoggedIn.value;
  @override
  String get adminEmail => _adminEmail.value;
  bool get hasCompletedSplash => _hasCompletedSplash.value;

  void markSplashCompleted() => _hasCompletedSplash.value = true;

  @override
  void onInit() {
    super.onInit();
    _verifyAndSetUser(_client.auth.currentUser);
    _client.auth.onAuthStateChange.listen((data) {
      _verifyAndSetUser(data.session?.user);
    });
  }

  /// A restored Supabase session is not considered an Admin session until its
  /// profile is verified. This prevents stale/non-admin sessions from entering
  /// Admin routes after a browser refresh.
  Future<void> _verifyAndSetUser(User? user) async {
    if (user == null) {
      _isLoggedIn.value = false;
      _adminEmail.value = '';
      _hasCompletedSplash.value = true;
      return;
    }
    try {
      final profile = await _client
          .from('profiles')
          .select('role,is_active')
          .eq('id', user.id)
          .maybeSingle();
      final allowed = profile != null &&
          profile['role'] == 'admin' &&
          profile['is_active'] == true;
      if (!allowed) {
        await _client.auth.signOut();
        _isLoggedIn.value = false;
        _adminEmail.value = '';
        return;
      }
      _isLoggedIn.value = true;
      _adminEmail.value = user.email ?? '';
    } on PostgrestException {
      await _client.auth.signOut();
      _isLoggedIn.value = false;
      _adminEmail.value = '';
    }
  }

  @override
  Future<bool> login({required String email, required String password}) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      final user = response.user;
      if (user == null) return false;

      final profile = await _client
          .from('profiles')
          .select('role,is_active')
          .eq('id', user.id)
          .maybeSingle();

      final isAdmin = profile != null &&
          profile['role'] == 'admin' &&
          profile['is_active'] == true;
      if (!isAdmin) {
        await _client.auth.signOut();
        _isLoggedIn.value = false;
        _adminEmail.value = '';
        return false;
      }

      _isLoggedIn.value = true;
      _adminEmail.value = user.email ?? email.trim().toLowerCase();
      return true;
    } on AuthException {
      return false;
    } on PostgrestException {
      await _client.auth.signOut();
      return false;
    }
  }

  @override
  Future<void> logout() async {
    _hasCompletedSplash.value = true;
    await _client.auth.signOut();
    _isLoggedIn.value = false;
    _adminEmail.value = '';
  }
}
