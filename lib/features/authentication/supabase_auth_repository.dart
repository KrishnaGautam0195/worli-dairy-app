import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import '../../core/config/supabase_config.dart';
import 'auth_models.dart';
import 'auth_repository.dart';

/// Normalized result of calling a Supabase Edge Function.
class EdgeFunctionResult {
  final int statusCode;
  final Map<String, dynamic> data;

  const EdgeFunctionResult({required this.statusCode, required this.data});
}

/// Narrow abstraction over [SupabaseClient] Auth, Functions, and `public.profiles`
/// queries so production uses the live Supabase SDK while unit tests can inject
/// deterministic fakes without live network calls or mock-auth fallbacks.
abstract class SupabaseAuthGateway {
  bool get isConfigured;
  String? get configurationError;

  Session? get currentSession;
  User? get currentAuthUser;
  Stream<AuthState> get onAuthStateChange;

  Future<void> signInWithPhoneOtp({required String phoneE164});

  Future<AuthResponse> verifyPhoneOtp({
    required String phoneE164,
    required String otp,
  });

  Future<EdgeFunctionResult> invokeVerifyMockOtp({
    required String phoneE164,
    required String otp,
    required String role,
  });

  Future<void> setSession({
    required String refreshToken,
    required String accessToken,
  });

  Future<Session?> refreshSession();

  Future<Map<String, dynamic>?> fetchOwnProfile(String userId);

  Future<void> signOut();
}

/// Live gateway backed by the singleton [Supabase.instance.client].
class LiveSupabaseAuthGateway implements SupabaseAuthGateway {
  LiveSupabaseAuthGateway({this.clientOverride});

  final SupabaseClient? clientOverride;

  SupabaseClient? get _client {
    if (clientOverride != null) return clientOverride;
    if (!SupabaseBootstrap.isInitialized) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  @override
  bool get isConfigured => _client != null;

  @override
  String? get configurationError =>
      SupabaseBootstrap.configurationError ??
      'Supabase authentication is not initialized. Check SUPABASE_URL and SUPABASE_ANON_KEY.';

  @override
  Session? get currentSession => _client?.auth.currentSession;

  @override
  User? get currentAuthUser => _client?.auth.currentUser;

  @override
  Stream<AuthState> get onAuthStateChange {
    final client = _client;
    if (client == null) return const Stream<AuthState>.empty();
    return client.auth.onAuthStateChange;
  }

  @override
  Future<void> signInWithPhoneOtp({required String phoneE164}) async {
    final client = _client;
    if (client == null) {
      throw StateError(configurationError!);
    }
    await client.auth.signInWithOtp(phone: phoneE164, channel: OtpChannel.sms);
  }

  @override
  Future<AuthResponse> verifyPhoneOtp({
    required String phoneE164,
    required String otp,
  }) async {
    final client = _client;
    if (client == null) {
      throw StateError(configurationError!);
    }
    return client.auth.verifyOTP(
      phone: phoneE164,
      token: otp,
      type: OtpType.sms,
    );
  }

  @override
  Future<EdgeFunctionResult> invokeVerifyMockOtp({
    required String phoneE164,
    required String otp,
    required String role,
  }) async {
    final client = _client;
    if (client == null) {
      throw StateError(configurationError!);
    }

    final response = await client.functions.invoke(
      'verify-mock-otp',
      body: <String, dynamic>{'phone': phoneE164, 'otp': otp, 'role': role},
    );

    final data = response.data is Map<String, dynamic>
        ? response.data as Map<String, dynamic>
        : <String, dynamic>{};

    return EdgeFunctionResult(statusCode: response.status, data: data);
  }

  @override
  Future<void> setSession({
    required String refreshToken,
    required String accessToken,
  }) async {
    final client = _client;
    if (client == null) {
      throw StateError(configurationError!);
    }
    await client.auth.setSession(refreshToken, accessToken: accessToken);
  }

  @override
  Future<Session?> refreshSession() async {
    final client = _client;
    if (client == null) return null;
    final res = await client.auth.refreshSession();
    return res.session;
  }

  @override
  Future<Map<String, dynamic>?> fetchOwnProfile(String userId) async {
    final client = _client;
    if (client == null) {
      throw StateError(configurationError!);
    }

    final row = await client
        .from('profiles')
        .select('id, full_name, phone, role, is_active, created_at')
        .eq('id', userId)
        .maybeSingle();

    return row;
  }

  @override
  Future<void> signOut() async {
    final client = _client;
    if (client == null) return;
    await client.auth.signOut();
  }
}

/// Shared production authentication repository for Consumer and Rider mobile
/// login backed by Supabase Phone OTP and verified `public.profiles` records.
///
/// By default both Consumer and Rider share Supabase Auth Phone OTP
/// (`signInWithOtp` / `verifyOTP` with `OtpType.sms`) followed by strict
/// `public.profiles` ownership, `is_active`, and role verification.
///
/// When `SUPABASE_USE_MOCK_OTP_FUNCTION=true` is explicitly enabled via
/// `--dart-define`, Consumer logins may optionally use the sandbox
/// `verify-mock-otp` Edge Function; Rider logins never use that Consumer-only
/// endpoint.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository({
    SupabaseAuthGateway? gateway,
    bool? useConsumerSandboxEdgeFunction,
  }) : _gateway = gateway ?? LiveSupabaseAuthGateway(),
       _useConsumerSandboxEdgeFunction =
           useConsumerSandboxEdgeFunction ??
           defaultUseConsumerSandboxEdgeFunction;

  static const bool defaultUseConsumerSandboxEdgeFunction =
      bool.fromEnvironment('SUPABASE_USE_MOCK_OTP_FUNCTION');

  final SupabaseAuthGateway _gateway;
  final bool _useConsumerSandboxEdgeFunction;

  bool _isAllowedMobileRole(UserRole role) =>
      role == UserRole.consumer || role == UserRole.rider;

  @override
  Future<AuthResult> requestOtp({
    required UserRole role,
    required String phoneNumber,
  }) async {
    if (!_gateway.isConfigured) {
      return AuthResult.failure(
        _gateway.configurationError ?? 'Authentication service is unavailable due to missing Supabase configuration.',
      );
    }

    if (!_isAllowedMobileRole(role)) {
      return AuthResult.failure(
        'Selected role cannot sign in via mobile OTP authentication.',
      );
    }

    final e164Phone = PhoneNormalizer.toE164(phoneNumber);
    if (e164Phone == null) {
      return AuthResult.failure(
        'Please enter a valid 10-digit Indian mobile number.',
      );
    }

    // Optional sandbox-only path strictly scoped to Consumer if explicitly enabled.
    if (_useConsumerSandboxEdgeFunction && role == UserRole.consumer) {
      return AuthResult.success();
    }

    try {
      await _gateway.signInWithPhoneOtp(phoneE164: e164Phone);
      return AuthResult.success();
    } on AuthException catch (e) {
      return AuthResult.failure(_mapAuthException(e));
    } on TimeoutException {
      return AuthResult.failure(
        'Authentication request timed out. Please check your internet connection and retry.',
      );
    } catch (e) {
      return AuthResult.failure(_mapUnexpectedNetworkOrClientError(e));
    }
  }

  @override
  Future<AuthResult> verifyOtp({
    required UserRole role,
    required String phoneNumber,
    required String otp,
  }) async {
    if (!_gateway.isConfigured) {
      return AuthResult.failure(
        _gateway.configurationError ?? 'Authentication service is unavailable due to missing Supabase configuration.',
      );
    }

    if (!_isAllowedMobileRole(role)) {
      return AuthResult.failure(
        'Selected role cannot verify via mobile OTP authentication.',
      );
    }

    final e164Phone = PhoneNormalizer.toE164(phoneNumber);
    if (e164Phone == null) {
      return AuthResult.failure(
        'Please enter a valid 10-digit Indian mobile number.',
      );
    }

    final trimmedOtp = otp.trim();
    if (trimmedOtp.length != 6) {
      return AuthResult.failure('Please enter the 6-digit OTP.');
    }

    if (_useConsumerSandboxEdgeFunction && role == UserRole.consumer) {
      return _verifyViaConsumerSandboxEdgeFunction(
        e164Phone: e164Phone,
        otp: trimmedOtp,
      );
    }

    return _verifyViaSupabasePhoneOtp(
      role: role,
      e164Phone: e164Phone,
      otp: trimmedOtp,
    );
  }

  Future<AuthResult> _verifyViaSupabasePhoneOtp({
    required UserRole role,
    required String e164Phone,
    required String otp,
  }) async {
    AuthResponse authResponse;
    try {
      authResponse = await _gateway.verifyPhoneOtp(
        phoneE164: e164Phone,
        otp: otp,
      );
    } on AuthException catch (e) {
      return AuthResult.failure(_mapAuthException(e));
    } on TimeoutException {
      return AuthResult.failure(
        'Authentication request timed out. Please check your internet connection and retry.',
      );
    } catch (e) {
      return AuthResult.failure(_mapUnexpectedNetworkOrClientError(e));
    }

    final session = authResponse.session;
    final verifiedUser = authResponse.user ?? _gateway.currentAuthUser;
    if (session == null || verifiedUser == null) {
      await _safeSignOut();
      return AuthResult.failure(
        'Unable to verify your mobile session. Please try again.',
      );
    }

    final activeAuthUser = _gateway.currentAuthUser;
    if (activeAuthUser != null && activeAuthUser.id != verifiedUser.id) {
      await _safeSignOut();
      return AuthResult.failure(
        'Session user verification failed. Please try logging in again.',
      );
    }

    return verifyCurrentProfile(
      expectedRole: role,
      expectedAuthUid: verifiedUser.id,
      fallbackPhone: e164Phone,
    );
  }

  Future<AuthResult> _verifyViaConsumerSandboxEdgeFunction({
    required String e164Phone,
    required String otp,
  }) async {
    EdgeFunctionResult fnResult;
    try {
      fnResult = await _gateway.invokeVerifyMockOtp(
        phoneE164: e164Phone,
        otp: otp,
        role: UserRole.consumer.apiValue,
      );
    } on FunctionException catch (e) {
      return AuthResult.failure(_mapFunctionException(e));
    } on TimeoutException {
      return AuthResult.failure(
        'Authentication request timed out. Please check your internet connection and retry.',
      );
    } catch (e) {
      return AuthResult.failure(_mapUnexpectedNetworkOrClientError(e));
    }

    final payload = fnResult.data;
    if (fnResult.statusCode < 200 ||
        fnResult.statusCode >= 300 ||
        payload['success'] != true) {
      final serverMessage = payload['message']?.toString();
      return AuthResult.failure(
        _sanitizeServerMessage(
          serverMessage,
          fallbackStatus: fnResult.statusCode,
        ),
      );
    }

    final responseUser = payload['user'];
    if (responseUser is! Map) {
      return AuthResult.failure('Invalid authentication response from server.');
    }
    final responseUserId = responseUser['id']?.toString().trim() ?? '';
    final responseRole = UserRoleX.tryParse(responseUser['role']?.toString());
    if (responseUserId.isEmpty) {
      return AuthResult.failure('Missing user identifier in auth response.');
    }
    if (responseRole != UserRole.consumer) {
      return AuthResult.failure(
        'Authenticated account role does not match Consumer access.',
      );
    }

    final rawSession = payload['session'];
    if (rawSession is! Map) {
      return AuthResult.failure(
        'Authentication session missing from response.',
      );
    }
    final accessToken = rawSession['access_token']?.toString().trim() ?? '';
    final refreshToken = rawSession['refresh_token']?.toString().trim() ?? '';
    if (accessToken.isEmpty || refreshToken.isEmpty) {
      return AuthResult.failure(
        'Incomplete session tokens returned by authentication server.',
      );
    }

    try {
      await _gateway.setSession(
        refreshToken: refreshToken,
        accessToken: accessToken,
      );
    } catch (_) {
      await _safeSignOut();
      return AuthResult.failure(
        'Unable to verify and store your authentication session.',
      );
    }

    final authUser = _gateway.currentAuthUser;
    if (authUser == null || authUser.id != responseUserId) {
      await _safeSignOut();
      return AuthResult.failure(
        'Session user verification failed. Please try logging in again.',
      );
    }

    return verifyCurrentProfile(
      expectedRole: UserRole.consumer,
      expectedAuthUid: authUser.id,
      fallbackPhone: e164Phone,
    );
  }

  /// Fetches `public.profiles` for the authenticated Supabase UID and enforces:
  /// - Profile row exists
  /// - `profile.id == expectedAuthUid`
  /// - `profile.is_active == true`
  /// - `profile.role` matches [expectedRole] (when supplied) and is a known mobile role
  Future<AuthResult> verifyCurrentProfile({
    required String expectedAuthUid,
    UserRole? expectedRole,
    String? fallbackPhone,
  }) async {
    Map<String, dynamic>? row;
    try {
      row = await _gateway.fetchOwnProfile(expectedAuthUid);
    } catch (_) {
      await _safeSignOut();
      return AuthResult.failure(
        'Unable to load your account profile. Please try again.',
      );
    }

    if (row == null) {
      await _safeSignOut();
      return AuthResult.failure('Account profile could not be verified.');
    }

    final profile = UserProfileRecord.fromMap(row);
    if (profile.id != expectedAuthUid) {
      await _safeSignOut();
      return AuthResult.failure(
        'Account profile ownership verification failed.',
      );
    }

    if (!profile.isActive) {
      await _safeSignOut();
      return AuthResult.failure(
        'Your account is inactive. Please contact Worli Dairy support.',
      );
    }

    final profileRole = profile.role;
    if (profileRole == null ||
        !_isAllowedMobileRole(profileRole) ||
        (expectedRole != null && profileRole != expectedRole)) {
      await _safeSignOut();
      return AuthResult.failure(
        'Account role does not have permission for this portal.',
      );
    }

    final resolvedPhone = (profile.phone?.trim().isNotEmpty ?? false)
        ? profile.phone!.trim()
        : (fallbackPhone ?? '');
    final resolvedName = (profile.fullName?.trim().isNotEmpty ?? false)
        ? profile.fullName!.trim()
        : 'Worli ${profileRole.label}';

    return AuthResult.success(
      user: AuthUser(
        id: profile.id,
        name: resolvedName,
        phone: resolvedPhone,
        role: profileRole,
        isActive: profile.isActive,
        hasAssignedRoute: profileRole == UserRole.rider,
        assignedRouteName: profileRole == UserRole.rider
            ? 'Assigned Route'
            : null,
      ),
    );
  }

  Future<void> _safeSignOut() async {
    try {
      await _gateway.signOut();
    } catch (e) {
      debugPrint('SupabaseAuthRepository._safeSignOut ignored error: $e');
    }
  }

  String _mapAuthException(AuthException e) {
    final msg = e.message.trim();
    final lower = msg.toLowerCase();
    final code = e.code?.toLowerCase() ?? '';

    if (lower.contains('phone logins are disabled') ||
        code.contains('phone_provider_disabled')) {
      return 'Phone OTP login is not enabled on the Supabase Auth server yet. '
          'Please enable the Phone provider or contact an administrator.';
    }
    if (code.contains('otp_expired') ||
        lower.contains('token has expired') ||
        lower.contains('invalid otp') ||
        lower.contains('invalid token') ||
        e.statusCode == '401' ||
        e.statusCode == '403') {
      return 'Invalid or expired OTP. Please check the 6-digit code and try again.';
    }
    if (code.contains('over_sms_send_rate_limit') ||
        code.contains('over_request_rate_limit') ||
        e.statusCode == '429' ||
        lower.contains('rate limit')) {
      return 'Too many OTP attempts. Please wait a moment and try again.';
    }
    if (code.contains('signup_disabled') ||
        lower.contains('signups not allowed')) {
      return 'Account registration is currently disabled for this phone number.';
    }
    if (e is AuthRetryableFetchException || lower.contains('network')) {
      return 'Network error while connecting to Worli Dairy auth service. '
          'Please check your internet connection.';
    }
    if (msg.isNotEmpty && msg.length < 140 && !lower.contains('exception')) {
      return msg;
    }
    return 'Authentication failed. Please check your details and try again.';
  }

  String _mapFunctionException(FunctionException e) {
    String? serverMsg;
    final details = e.details;
    if (details is Map && details['message'] != null) {
      serverMsg = details['message'].toString();
    } else if (details is String && details.trim().isNotEmpty) {
      serverMsg = details.trim();
    }
    return _sanitizeServerMessage(serverMsg, fallbackStatus: e.status);
  }

  String _sanitizeServerMessage(String? raw, {int? fallbackStatus}) {
    final msg = raw?.trim() ?? '';
    final lower = msg.toLowerCase();

    if (lower.contains('invalid otp')) {
      return 'Incorrect OTP. Please enter the valid 6-digit demo OTP.';
    }
    if (lower.contains('not allowed')) {
      return 'This phone number is not in the demo allowlist.';
    }
    if (lower.contains('unavailable') || lower.contains('inactive')) {
      return 'This account is inactive or unavailable for Consumer login.';
    }
    if (fallbackStatus == 401) {
      return 'Verification failed. Please check the OTP and try again.';
    }
    if (fallbackStatus == 403 || fallbackStatus == 409) {
      return 'Access denied for this phone number or account.';
    }
    if (fallbackStatus != null && fallbackStatus >= 500) {
      return 'Authentication server is temporarily unavailable. Please try again shortly.';
    }
    if (msg.isNotEmpty && msg.length < 140 && !lower.contains('exception')) {
      return msg;
    }
    return 'Authentication failed. Please try again.';
  }

  String _mapUnexpectedNetworkOrClientError(Object error) {
    final lower = error.toString().toLowerCase();
    if (lower.contains('socketexception') ||
        lower.contains('clientexception') ||
        lower.contains('failed host lookup') ||
        lower.contains('network') ||
        lower.contains('connection')) {
      return 'Network error while connecting to Worli Dairy auth service. '
          'Please check your internet connection.';
    }
    return 'Unable to complete authentication right now. Please try again.';
  }
}
