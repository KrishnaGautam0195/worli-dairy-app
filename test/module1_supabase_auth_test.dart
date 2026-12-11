import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;
import 'package:worli_dairy_app/app/app_router.dart';
import 'package:worli_dairy_app/core/config/supabase_config.dart';
import 'package:worli_dairy_app/core/routes/app_routes.dart';
import 'package:worli_dairy_app/core/services/shared_pref_service.dart';
import 'package:worli_dairy_app/core/theme/theme.dart';
import 'package:worli_dairy_app/features/admin/authentication/admin_auth_service.dart';
import 'package:worli_dairy_app/features/authentication/auth_binding.dart';
import 'package:worli_dairy_app/features/authentication/auth_controller.dart';
import 'package:worli_dairy_app/features/authentication/auth_models.dart';
import 'package:worli_dairy_app/features/authentication/auth_repository.dart';
import 'package:worli_dairy_app/features/authentication/auth_session_service.dart';
import 'package:worli_dairy_app/features/authentication/login_screen.dart';
import 'package:worli_dairy_app/features/authentication/otp_verification_screen.dart';
import 'package:worli_dairy_app/features/authentication/supabase_auth_repository.dart';
import 'package:worli_dairy_app/features/consumer/presentation/dashboard/dashboard_screen.dart';
import 'package:worli_dairy_app/features/rider/presentation/dashboard/dashboard_screen.dart';
import 'package:worli_dairy_app/features/role_selection/role_selection_screen.dart';

class FakeSupabaseAuthGateway implements SupabaseAuthGateway {
  FakeSupabaseAuthGateway({
    this.isConfiguredValue = true,
    this.configurationErrorValue,
    Session? initialSession,
    Map<String, dynamic>? initialProfile,
    this.signInOtpHandler,
    this.verifyPhoneOtpHandler,
    this.invokeHandler,
    this.profileHandler,
    this.refreshHandler,
    this.setSessionError,
  }) : _session = initialSession,
       _profile = initialProfile;

  bool isConfiguredValue;
  String? configurationErrorValue;
  Session? _session;
  final Map<String, dynamic>? _profile;

  final Future<void> Function(String phoneE164)? signInOtpHandler;
  final Future<AuthResponse> Function({
    required String phoneE164,
    required String otp,
  })?
  verifyPhoneOtpHandler;
  final Future<EdgeFunctionResult> Function({
    required String phoneE164,
    required String otp,
    required String role,
  })?
  invokeHandler;
  final Future<Map<String, dynamic>?> Function(String userId)? profileHandler;
  final Future<Session?> Function()? refreshHandler;
  Object? setSessionError;

  final StreamController<AuthState> authStateController =
      StreamController<AuthState>.broadcast();

  int signInOtpCount = 0;
  int verifyPhoneOtpCount = 0;
  int invokeCount = 0;
  String? lastPhoneSent;
  String? lastOtpSent;
  String? lastRoleSent;
  int setSessionCount = 0;
  int signOutCount = 0;

  @override
  bool get isConfigured => isConfiguredValue;

  @override
  String? get configurationError => configurationErrorValue;

  @override
  Session? get currentSession => _session;

  @override
  User? get currentAuthUser => _session?.user;

  @override
  Stream<AuthState> get onAuthStateChange => authStateController.stream;

  @override
  Future<void> signInWithPhoneOtp({required String phoneE164}) async {
    signInOtpCount++;
    lastPhoneSent = phoneE164;
    if (signInOtpHandler != null) {
      await signInOtpHandler!(phoneE164);
    }
  }

  @override
  Future<AuthResponse> verifyPhoneOtp({
    required String phoneE164,
    required String otp,
  }) async {
    verifyPhoneOtpCount++;
    lastPhoneSent = phoneE164;
    lastOtpSent = otp;
    if (verifyPhoneOtpHandler != null) {
      final res = await verifyPhoneOtpHandler!(phoneE164: phoneE164, otp: otp);
      _session = res.session;
      return res;
    }

    final userId = _profile?['id']?.toString() ?? 'uid-phone-1';
    final phone = _profile?['phone']?.toString() ?? phoneE164;
    final session = _buildSession(userId: userId, phone: phone);
    _session = session;
    authStateController.add(AuthState(AuthChangeEvent.signedIn, _session));
    return AuthResponse(session: session, user: session.user);
  }

  @override
  Future<EdgeFunctionResult> invokeVerifyMockOtp({
    required String phoneE164,
    required String otp,
    required String role,
  }) async {
    invokeCount++;
    lastPhoneSent = phoneE164;
    lastOtpSent = otp;
    lastRoleSent = role;
    if (invokeHandler != null) {
      return invokeHandler!(phoneE164: phoneE164, otp: otp, role: role);
    }
    throw const FunctionException(
      status: 500,
      details: {'message': 'No handler configured'},
    );
  }

  @override
  Future<void> setSession({
    required String refreshToken,
    required String accessToken,
  }) async {
    setSessionCount++;
    if (setSessionError != null) {
      throw setSessionError!;
    }
    final userId = _profile?['id']?.toString() ?? 'uid-consumer-1';
    final phone =
        _profile?['phone']?.toString() ?? lastPhoneSent ?? '+919876543210';
    _session = _buildSession(
      userId: userId,
      phone: phone,
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
    authStateController.add(AuthState(AuthChangeEvent.signedIn, _session));
  }

  @override
  Future<Session?> refreshSession() async {
    if (refreshHandler != null) {
      _session = await refreshHandler!();
      return _session;
    }
    return _session;
  }

  @override
  Future<Map<String, dynamic>?> fetchOwnProfile(String userId) async {
    if (profileHandler != null) {
      return profileHandler!(userId);
    }
    return _profile;
  }

  @override
  Future<void> signOut() async {
    signOutCount++;
    _session = null;
    authStateController.add(const AuthState(AuthChangeEvent.signedOut, null));
  }

  void dispose() {
    authStateController.close();
  }
}

Session _buildSession({
  required String userId,
  required String phone,
  String accessToken = 'fake-access-token',
  String refreshToken = 'fake-refresh-token',
  int? expiresIn,
}) {
  return Session(
    accessToken: accessToken,
    refreshToken: refreshToken,
    expiresIn: expiresIn ?? 3600,
    tokenType: 'bearer',
    user: User(
      id: userId,
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-12-10T00:00:00Z',
      phone: phone,
    ),
  );
}

Widget _buildGuardedTestApp({
  String initialRoute = AppRoutes.roleSelection,
  bool isWeb = false,
}) {
  return Sizer(
    builder: (context, orientation, deviceType) {
      return GetMaterialApp(
        initialRoute: initialRoute,
        getPages: AppRouter.buildPages(isWebOverride: isWeb),
        theme: AppTheme.lightTheme,
      );
    },
  );
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPrefService.init();
    SupabaseBootstrap.resetForTesting();
    Get.testMode = true;
    Get.reset();
    Get.put<AdminMockAuthService>(AdminMockAuthService(), permanent: true);
  });

  tearDown(() {
    SupabaseBootstrap.resetForTesting();
    Get.reset();
  });

  group('Configuration & startup validation', () {
    test(
      'Missing or invalid Supabase configuration is rejected cleanly',
      () async {
        const missingConfig = SupabaseConfig(url: '', anonKey: '');
        expect(missingConfig.isValid, isFalse);
        expect(missingConfig.validate(), contains('SUPABASE_URL'));

        const invalidUrlConfig = SupabaseConfig(
          url: 'not-a-valid-url',
          anonKey: 'anon-public-key',
        );
        expect(invalidUrlConfig.isValid, isFalse);
        expect(invalidUrlConfig.validate(), contains('Invalid SUPABASE_URL'));

        final header = base64Url.encode(
          utf8.encode('{"alg":"HS256","typ":"JWT"}'),
        );
        final payload = base64Url.encode(
          utf8.encode('{"role":"service_role","iss":"supabase"}'),
        );
        final serviceJwt = '$header.$payload.sig';

        final secretConfig = SupabaseConfig(
          url: 'https://dkzblqzuwvfqmdleldff.supabase.co',
          anonKey: serviceJwt,
        );
        expect(secretConfig.isValid, isFalse);
        expect(secretConfig.validate(), contains('service_role'));

        final initialized = await SupabaseBootstrap.ensureInitialized(
          configOverride: missingConfig,
        );
        expect(initialized, isFalse);
        expect(SupabaseBootstrap.isInitialized, isFalse);
        expect(SupabaseBootstrap.configurationError, isNotNull);

        final repo = SupabaseAuthRepository(gateway: LiveSupabaseAuthGateway());
        final result = await repo.verifyOtp(
          role: UserRole.consumer,
          phoneNumber: '9876543210',
          otp: '123456',
        );
        expect(result.isSuccess, isFalse);
        expect(result.errorMessage, contains('SUPABASE_URL'));
      },
    );

    test(
      'SupabaseBootstrap initializes at most once across repeated calls',
      () async {
        var initCallCount = 0;
        const validConfig = SupabaseConfig(
          url: 'https://dkzblqzuwvfqmdleldff.supabase.co',
          anonKey: 'sb_publishable_test_key',
        );

        final first = await SupabaseBootstrap.ensureInitialized(
          configOverride: validConfig,
          initializeFn: (url, key) async {
            initCallCount++;
          },
        );
        final second = await SupabaseBootstrap.ensureInitialized(
          configOverride: validConfig,
          initializeFn: (url, key) async {
            initCallCount++;
          },
        );

        expect(first, isTrue);
        expect(second, isTrue);
        expect(initCallCount, 1);
      },
    );
  });

  group('Shared Consumer & Rider Supabase Phone OTP repository tests', () {
    test(
      '1. Consumer successful login via shared Phone OTP & profile check',
      () async {
        final gateway = FakeSupabaseAuthGateway(
          initialProfile: const {
            'id': 'consumer-uuid-1',
            'full_name': 'Aarav Consumer',
            'phone': '+919876543210',
            'role': 'consumer',
            'is_active': true,
          },
        );
        final repo = SupabaseAuthRepository(gateway: gateway);

        final req = await repo.requestOtp(
          role: UserRole.consumer,
          phoneNumber: '9876543210',
        );
        final res = await repo.verifyOtp(
          role: UserRole.consumer,
          phoneNumber: '9876543210',
          otp: '123456',
        );

        expect(req.isSuccess, isTrue);
        expect(gateway.signInOtpCount, 1);
        expect(gateway.verifyPhoneOtpCount, 1);
        expect(gateway.lastPhoneSent, '+919876543210');
        expect(res.isSuccess, isTrue);
        expect(res.user?.id, 'consumer-uuid-1');
        expect(res.user?.role, UserRole.consumer);
        expect(res.user?.isActive, isTrue);
        gateway.dispose();
      },
    );

    test(
      '2. Rider successful login via same shared Phone OTP & profile check',
      () async {
        final gateway = FakeSupabaseAuthGateway(
          initialProfile: const {
            'id': 'rider-uuid-1',
            'full_name': 'Rohan Rider',
            'phone': '+919820011223',
            'role': 'rider',
            'is_active': true,
          },
        );
        final repo = SupabaseAuthRepository(gateway: gateway);

        final req = await repo.requestOtp(
          role: UserRole.rider,
          phoneNumber: '9820011223',
        );
        final res = await repo.verifyOtp(
          role: UserRole.rider,
          phoneNumber: '9820011223',
          otp: '654321',
        );

        expect(req.isSuccess, isTrue);
        expect(gateway.signInOtpCount, 1);
        expect(gateway.verifyPhoneOtpCount, 1);
        expect(gateway.invokeCount, 0);
        expect(gateway.lastPhoneSent, '+919820011223');
        expect(res.isSuccess, isTrue);
        expect(res.user?.id, 'rider-uuid-1');
        expect(res.user?.role, UserRole.rider);
        expect(res.user?.isActive, isTrue);
        gateway.dispose();
      },
    );

    test(
      'Disabled Phone Auth on backend surfaces clear error without fallback',
      () async {
        final gateway = FakeSupabaseAuthGateway(
          signInOtpHandler: (_) async {
            throw const AuthApiException(
              'Phone logins are disabled',
              statusCode: '422',
              code: 'phone_provider_disabled',
            );
          },
        );
        final repo = SupabaseAuthRepository(gateway: gateway);

        final res = await repo.requestOtp(
          role: UserRole.rider,
          phoneNumber: '9820011223',
        );

        expect(res.isSuccess, isFalse);
        expect(res.errorMessage, contains('Phone OTP login is not enabled'));
        gateway.dispose();
      },
    );

    test('3. Invalid OTP is rejected cleanly for Consumer and Rider', () async {
      final gateway = FakeSupabaseAuthGateway(
        verifyPhoneOtpHandler: ({required phoneE164, required otp}) async {
          throw const AuthApiException(
            'Token has expired or is invalid',
            statusCode: '403',
            code: 'otp_expired',
          );
        },
      );
      final repo = SupabaseAuthRepository(gateway: gateway);

      final consumerRes = await repo.verifyOtp(
        role: UserRole.consumer,
        phoneNumber: '9876543210',
        otp: '000000',
      );
      final riderRes = await repo.verifyOtp(
        role: UserRole.rider,
        phoneNumber: '9820011223',
        otp: '000000',
      );

      expect(consumerRes.isSuccess, isFalse);
      expect(consumerRes.errorMessage, contains('Invalid or expired OTP'));
      expect(riderRes.isSuccess, isFalse);
      expect(riderRes.errorMessage, contains('Invalid or expired OTP'));
      expect(gateway.currentSession, isNull);
      gateway.dispose();
    });

    test(
      '4. Inactive profile rejection signs out for both Consumer and Rider',
      () async {
        final gateway = FakeSupabaseAuthGateway(
          profileHandler: (uid) async => {
            'id': uid,
            'full_name': 'Disabled Account',
            'phone': '+919876543210',
            'role': uid == 'rider-1' ? 'rider' : 'consumer',
            'is_active': false,
          },
          verifyPhoneOtpHandler: ({required phoneE164, required otp}) async {
            final uid = phoneE164.endsWith('223') ? 'rider-1' : 'consumer-1';
            final session = _buildSession(userId: uid, phone: phoneE164);
            return AuthResponse(session: session, user: session.user);
          },
        );
        final repo = SupabaseAuthRepository(gateway: gateway);

        final consumerRes = await repo.verifyOtp(
          role: UserRole.consumer,
          phoneNumber: '9876543210',
          otp: '123456',
        );
        final riderRes = await repo.verifyOtp(
          role: UserRole.rider,
          phoneNumber: '9820011223',
          otp: '123456',
        );

        expect(consumerRes.isSuccess, isFalse);
        expect(consumerRes.errorMessage, contains('inactive'));
        expect(riderRes.isSuccess, isFalse);
        expect(riderRes.errorMessage, contains('inactive'));
        expect(gateway.signOutCount, 2);
        expect(gateway.currentSession, isNull);
        gateway.dispose();
      },
    );

    test(
      '5. Wrong-role rejection blocks cross-role login and signs out',
      () async {
        final gateway = FakeSupabaseAuthGateway(
          profileHandler: (uid) async => {
            'id': uid,
            // Stored DB role is consumer even when Rider portal is selected (and vice versa)
            'role': uid == 'uid-is-consumer' ? 'consumer' : 'rider',
            'is_active': true,
          },
          verifyPhoneOtpHandler: ({required phoneE164, required otp}) async {
            final uid = phoneE164.endsWith('111')
                ? 'uid-is-consumer'
                : 'uid-is-rider';
            final session = _buildSession(userId: uid, phone: phoneE164);
            return AuthResponse(session: session, user: session.user);
          },
        );
        final repo = SupabaseAuthRepository(gateway: gateway);

        // Consumer profile attempting Rider login -> rejected
        final consumerAsRider = await repo.verifyOtp(
          role: UserRole.rider,
          phoneNumber: '9800000111',
          otp: '123456',
        );
        // Rider profile attempting Consumer login -> rejected
        final riderAsConsumer = await repo.verifyOtp(
          role: UserRole.consumer,
          phoneNumber: '9800000222',
          otp: '123456',
        );

        expect(consumerAsRider.isSuccess, isFalse);
        expect(consumerAsRider.errorMessage, contains('permission'));
        expect(riderAsConsumer.isSuccess, isFalse);
        expect(riderAsConsumer.errorMessage, contains('permission'));
        expect(gateway.signOutCount, 2);
        expect(gateway.currentSession, isNull);
        gateway.dispose();
      },
    );

    test(
      '6. Missing profile rejection signs out for Consumer and Rider',
      () async {
        final gateway = FakeSupabaseAuthGateway(
          profileHandler: (_) async => null,
        );
        final repo = SupabaseAuthRepository(gateway: gateway);

        final consumerRes = await repo.verifyOtp(
          role: UserRole.consumer,
          phoneNumber: '9876543210',
          otp: '123456',
        );
        final riderRes = await repo.verifyOtp(
          role: UserRole.rider,
          phoneNumber: '9820011223',
          otp: '123456',
        );

        expect(consumerRes.isSuccess, isFalse);
        expect(
          consumerRes.errorMessage,
          contains('profile could not be verified'),
        );
        expect(riderRes.isSuccess, isFalse);
        expect(
          riderRes.errorMessage,
          contains('profile could not be verified'),
        );
        expect(gateway.signOutCount, 2);
        expect(gateway.currentSession, isNull);
        gateway.dispose();
      },
    );

    test(
      'Consumer sandbox Edge Function opt-in never applies to Rider',
      () async {
        final gateway = FakeSupabaseAuthGateway(
          initialProfile: const {
            'id': 'rider-uuid-sandbox',
            'full_name': 'Sandbox Rider',
            'phone': '+919820011223',
            'role': 'rider',
            'is_active': true,
          },
        );
        final repo = SupabaseAuthRepository(
          gateway: gateway,
          useConsumerSandboxEdgeFunction: true,
        );

        final res = await repo.verifyOtp(
          role: UserRole.rider,
          phoneNumber: '9820011223',
          otp: '123456',
        );

        expect(res.isSuccess, isTrue);
        expect(res.user?.role, UserRole.rider);
        expect(gateway.invokeCount, 0);
        expect(gateway.verifyPhoneOtpCount, 1);
        gateway.dispose();
      },
    );
  });

  group('Session restoration, logout, and cross-role route guards', () {
    test(
      '7. Session restoration verifies profile for both Consumer and Rider',
      () async {
        // Consumer restore
        final consumerGateway = FakeSupabaseAuthGateway(
          initialSession: _buildSession(
            userId: 'restore-consumer-1',
            phone: '+919876543210',
          ),
          initialProfile: const {
            'id': 'restore-consumer-1',
            'full_name': 'Restored Consumer',
            'phone': '+919876543210',
            'role': 'consumer',
            'is_active': true,
          },
        );
        final consumerSessionService = AuthSessionService(
          gateway: consumerGateway,
        );
        await consumerSessionService.initialize();

        expect(consumerSessionService.isAuthenticated, isTrue);
        expect(consumerSessionService.currentRole, UserRole.consumer);
        expect(consumerSessionService.userId, 'restore-consumer-1');
        consumerSessionService.onClose();
        consumerGateway.dispose();

        // Rider restore
        final riderGateway = FakeSupabaseAuthGateway(
          initialSession: _buildSession(
            userId: 'restore-rider-1',
            phone: '+919820011223',
          ),
          initialProfile: const {
            'id': 'restore-rider-1',
            'full_name': 'Restored Rider',
            'phone': '+919820011223',
            'role': 'rider',
            'is_active': true,
          },
        );
        final riderSessionService = AuthSessionService(gateway: riderGateway);
        await riderSessionService.initialize();

        expect(riderSessionService.isAuthenticated, isTrue);
        expect(riderSessionService.currentRole, UserRole.rider);
        expect(riderSessionService.userId, 'restore-rider-1');
        riderSessionService.onClose();
        riderGateway.dispose();
      },
    );

    testWidgets(
      '8, 9, 10, 11, 12. Shared AuthBinding/AuthController UI login, cross-role & Admin blocks, and logout for both Consumer and Rider',
      (WidgetTester tester) async {
        final gateway = FakeSupabaseAuthGateway(
          profileHandler: (uid) async {
            if (uid == 'ui-consumer-1') {
              return const {
                'id': 'ui-consumer-1',
                'full_name': 'UI Consumer',
                'phone': '+919876543210',
                'role': 'consumer',
                'is_active': true,
              };
            }
            return const {
              'id': 'ui-rider-1',
              'full_name': 'UI Rider',
              'phone': '+919820011223',
              'role': 'rider',
              'is_active': true,
            };
          },
          verifyPhoneOtpHandler: ({required phoneE164, required otp}) async {
            final uid = phoneE164 == '+919876543210'
                ? 'ui-consumer-1'
                : 'ui-rider-1';
            final session = _buildSession(userId: uid, phone: phoneE164);
            return AuthResponse(session: session, user: session.user);
          },
        );

        final sharedRepo = SupabaseAuthRepository(gateway: gateway);
        final sessionService = AuthSessionService(gateway: gateway);
        Get.put<AuthRepository>(sharedRepo, permanent: true);
        Get.put<AuthSessionService>(sessionService, permanent: true);
        await sessionService.initialize();

        // 12. AuthBinding resolves the single shared AuthRepository instance
        AuthBinding().dependencies();
        expect(identical(Get.find<AuthRepository>(), sharedRepo), isTrue);
        Get.delete<AuthController>(force: true);

        await tester.pumpWidget(_buildGuardedTestApp());
        await tester.pumpAndSettle();
        expect(find.byType(RoleSelectionScreen), findsOneWidget);

        // --- CONSUMER FLOW ---
        await tester.ensureVisible(find.text('Continue as Consumer'));
        await tester.tap(find.text('Continue as Consumer'));
        await tester.pumpAndSettle();
        expect(find.byType(LoginScreen), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('phone_text_field')),
          '9876543210',
        );
        await tester.tap(find.byKey(const Key('login_continue_button')));
        await tester.pumpAndSettle();
        expect(find.byType(OtpVerificationScreen), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('otp_text_field')),
          '123456',
        );
        await tester.tap(find.byKey(const Key('verify_otp_button')));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();

        expect(sessionService.currentRole, UserRole.consumer);
        expect(find.byType(ConsumerDashboardScreen), findsOneWidget);

        // 9 & 11. Consumer cannot access Rider or Admin routes
        Get.toNamed(AppRoutes.riderNavigation);
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerDashboardScreen), findsOneWidget);

        Get.toNamed(AppRoutes.adminDashboard);
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerDashboardScreen), findsOneWidget);

        // 8a. Consumer logout clears session and returns to RoleSelection
        await sessionService.logout();
        await tester.pumpAndSettle();
        expect(sessionService.isAuthenticated, isFalse);
        expect(find.byType(RoleSelectionScreen), findsOneWidget);

        // --- RIDER FLOW (reusing exact same AuthRepository, AuthController, screens) ---
        await tester.ensureVisible(find.text('Continue as Rider'));
        await tester.tap(find.text('Continue as Rider'));
        await tester.pumpAndSettle();
        expect(find.byType(LoginScreen), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('phone_text_field')),
          '9820011223',
        );
        await tester.tap(find.byKey(const Key('login_continue_button')));
        await tester.pumpAndSettle();
        expect(find.byType(OtpVerificationScreen), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('otp_text_field')),
          '123456',
        );
        await tester.tap(find.byKey(const Key('verify_otp_button')));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();

        expect(sessionService.currentRole, UserRole.rider);
        expect(find.byType(RiderDashboardScreen), findsOneWidget);

        // 10 & 11. Rider cannot access Consumer or Admin routes
        Get.toNamed(AppRoutes.consumerNavigation);
        await tester.pumpAndSettle();
        expect(find.byType(RiderDashboardScreen), findsOneWidget);

        Get.toNamed(AppRoutes.adminDashboard);
        await tester.pumpAndSettle();
        expect(find.byType(RiderDashboardScreen), findsOneWidget);

        // 8b. Rider logout clears session and returns to RoleSelection
        await sessionService.logout();
        await tester.pumpAndSettle();
        expect(sessionService.isAuthenticated, isFalse);
        expect(sessionService.currentRole, isNull);
        expect(find.byType(RoleSelectionScreen), findsOneWidget);
        expect(gateway.signOutCount, 2);
        expect(gateway.signInOtpCount, 2);
        expect(gateway.verifyPhoneOtpCount, 2);
        expect(gateway.invokeCount, 0);

        if (Get.isRegistered<AuthController>()) {
          Get.delete<AuthController>(force: true);
        }
        gateway.dispose();
      },
    );
  });
}
