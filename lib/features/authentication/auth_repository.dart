import 'auth_models.dart';

/// Contract for authentication operations so Supabase Auth can replace
/// [MockAuthRepository] in the backend phase without changing UI screens.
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
      return AuthResult.failure(
        'Incorrect OTP. Please enter $mockOtp.',
      );
    }

    final normalizedPhone = phoneNumber.trim();
    final user = AuthUser(
      id: role == UserRole.consumer ? 'CONS-001' : 'RIDER-001',
      name: role == UserRole.consumer ? 'Worli Consumer' : 'Worli Rider',
      phone: normalizedPhone,
      role: role,
      isActive: true,
      hasAssignedRoute: role == UserRole.rider,
      assignedRouteName:
          role == UserRole.rider ? 'Worli Sea Face - Morning Route A' : null,
    );

    return AuthResult.success(user: user);
  }
}
