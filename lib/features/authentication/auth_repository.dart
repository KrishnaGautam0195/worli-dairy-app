import 'package:flutter/foundation.dart';

import 'auth_models.dart';

/// Contract for mobile authentication flows implemented by
/// `SupabaseAuthRepository` in production.
abstract class AuthRepository {
  Future<AuthResult> requestOtp({
    required UserRole role,
    required String phoneNumber,
  });

  Future<AuthResult> verifyOtp({
    required UserRole role,
    required String phoneNumber,
    required String otp,
  });
}

/// Integration boundary contract for later modules connecting provisioned
/// Rider and Admin accounts (e.g. password or trusted invite/OTP verification
/// backed by `public.profiles` role & `is_active` checks).
abstract class TrustedRoleAuthContract {
  Future<AuthResult> signInProvisionedUser({
    required String identifier,
    required String secret,
    required UserRole expectedRole,
  });
}

/// Test-only repository retained strictly for legacy static-UI widget tests.
/// Production startup and [AuthController] never use this as a fallback.
@visibleForTesting
class MockAuthRepository implements AuthRepository {
  static const String mockOtp = '123456';

  @override
  Future<AuthResult> requestOtp({
    required UserRole role,
    required String phoneNumber,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return AuthResult.success();
  }

  @override
  Future<AuthResult> verifyOtp({
    required UserRole role,
    required String phoneNumber,
    required String otp,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));

    if (otp.trim() != mockOtp) {
      return AuthResult.failure('Incorrect OTP. Please enter $mockOtp.');
    }

    final normalizedPhone = phoneNumber.trim();
    final user = AuthUser(
      id: role == UserRole.consumer ? 'CONS-001' : 'RIDER-001',
      name: role == UserRole.consumer ? 'Worli Consumer' : 'Worli Rider',
      phone: normalizedPhone,
      role: role,
      isActive: true,
      hasAssignedRoute: role == UserRole.rider,
      assignedRouteName: role == UserRole.rider
          ? 'Worli Sea Face - Morning Route A'
          : null,
    );

    return AuthResult.success(user: user);
  }
}
