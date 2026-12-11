import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import '../../core/routes/app_routes.dart';
import 'auth_models.dart';
import 'supabase_auth_repository.dart';

/// Single GetX observable session manager synchronized with Supabase Auth and
/// verified `public.profiles` records.
class AuthSessionService extends GetxService {
  AuthSessionService({SupabaseAuthGateway? gateway})
    : _gatewayOverride = gateway;

  final SupabaseAuthGateway? _gatewayOverride;
  SupabaseAuthGateway? _lazyGateway;

  SupabaseAuthGateway get _gateway =>
      _gatewayOverride ?? (_lazyGateway ??= LiveSupabaseAuthGateway());

  final Rxn<AuthUser> _currentUser = Rxn<AuthUser>();
  final RxBool _isRestoring = false.obs;

  StreamSubscription<AuthState>? _authSubscription;
  bool _isHandlingExplicitLogout = false;
  bool _initialized = false;

  AuthUser? get currentUser => _currentUser.value;
  bool get isAuthenticated =>
      _currentUser.value != null && _currentUser.value!.isActive;
  UserRole? get currentRole => _currentUser.value?.role;
  String? get userId => _currentUser.value?.id;
  bool get isRestoring => _isRestoring.value;

  @override
  void onInit() {
    super.onInit();
    _subscribeAuthChanges();
  }

  /// Subscribes to Supabase auth events and restores any persisted session.
  /// Safe to call repeatedly during startup.
  Future<void> initialize() async {
    _subscribeAuthChanges();
    if (_initialized) return;
    _initialized = true;
    await restoreSession();
  }

  void _subscribeAuthChanges() {
    if (_authSubscription != null || !_gateway.isConfigured) return;
    _authSubscription = _gateway.onAuthStateChange.listen(_handleAuthState);
  }

  Future<void> _handleAuthState(AuthState authState) async {
    switch (authState.event) {
      case AuthChangeEvent.signedOut:
        final wasAuthenticated = _currentUser.value != null;
        clearSession();
        if (wasAuthenticated && !_isHandlingExplicitLogout) {
          _redirectAfterInvalidation();
        }
        break;
      case AuthChangeEvent.tokenRefreshed:
        if (_currentUser.value != null && authState.session != null) {
          await _verifyAndSyncSession(authState.session!);
        }
        break;
      case AuthChangeEvent.initialSession:
      case AuthChangeEvent.signedIn:
      case AuthChangeEvent.passwordRecovery:
      case AuthChangeEvent.userUpdated:
      case AuthChangeEvent.mfaChallengeVerified:
      // ignore: deprecated_member_use
      case AuthChangeEvent.userDeleted:
        break;
    }
  }

  /// Restores an active Supabase session across app restarts and verifies
  /// ownership, `is_active`, and role from `public.profiles`.
  Future<bool> restoreSession() async {
    if (!_gateway.isConfigured) {
      clearSession();
      return false;
    }

    _isRestoring.value = true;
    try {
      var session = _gateway.currentSession;
      if (session == null) {
        clearSession();
        return false;
      }

      if (session.isExpired) {
        try {
          session = await _gateway.refreshSession();
        } catch (_) {
          session = null;
        }
        if (session == null || session.isExpired) {
          await _safeRemoteSignOut();
          clearSession();
          return false;
        }
      }

      return await _verifyAndSyncSession(session);
    } finally {
      _isRestoring.value = false;
    }
  }

  Future<bool> _verifyAndSyncSession(Session session) async {
    final authUser = _gateway.currentAuthUser ?? session.user;
    final verifier = SupabaseAuthRepository(gateway: _gateway);
    final result = await verifier.verifyCurrentProfile(
      expectedAuthUid: authUser.id,
      fallbackPhone: authUser.phone,
    );

    if (!result.isSuccess || result.user == null) {
      clearSession();
      if (!_isHandlingExplicitLogout) {
        _redirectAfterInvalidation();
      }
      return false;
    }

    _currentUser.value = result.user;
    return true;
  }

  void setSession(AuthUser user) {
    _currentUser.value = user;
  }

  void clearSession() {
    _currentUser.value = null;
  }

  /// Clears observable state, signs out of Supabase Auth, and returns to Role Selection.
  Future<void> logout() async {
    _isHandlingExplicitLogout = true;
    clearSession();
    try {
      await _safeRemoteSignOut();
    } finally {
      _isHandlingExplicitLogout = false;
    }
    if (Get.currentRoute != AppRoutes.roleSelection) {
      Get.offAllNamed(AppRoutes.roleSelection);
    }
  }

  Future<void> _safeRemoteSignOut() async {
    if (!_gateway.isConfigured) return;
    try {
      await _gateway.signOut();
    } catch (e) {
      debugPrint('AuthSessionService.signOut ignored error: $e');
    }
  }

  void _redirectAfterInvalidation() {
    final route = Get.currentRoute;
    const publicRoutes = {
      '',
      AppRoutes.root,
      AppRoutes.splash,
      AppRoutes.roleSelection,
      AppRoutes.roleSelectionLegacy,
      AppRoutes.login,
      AppRoutes.otpVerification,
      AppRoutes.adminLogin,
    };
    if (!publicRoutes.contains(route) && !route.startsWith('/admin')) {
      Get.offAllNamed(AppRoutes.roleSelection);
    }
  }

  @override
  void onClose() {
    _authSubscription?.cancel();
    _authSubscription = null;
    super.onClose();
  }
}
