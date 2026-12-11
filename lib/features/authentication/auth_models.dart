enum UserRole { consumer, rider, admin }

extension UserRoleX on UserRole {
  String get apiValue => name;

  String get label {
    switch (this) {
      case UserRole.consumer:
        return 'Consumer';
      case UserRole.rider:
        return 'Rider';
      case UserRole.admin:
        return 'Admin';
    }
  }

  String get loginSubtitle {
    switch (this) {
      case UserRole.consumer:
        return 'Sign in to manage your subscriptions and deliveries.';
      case UserRole.rider:
        return 'Sign in to manage your daily deliveries.';
      case UserRole.admin:
        return 'Sign in to manage dairy operations.';
    }
  }

  /// Parses database/edge-function role strings strictly (never defaults unknown values).
  static UserRole? tryParse(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'consumer':
        return UserRole.consumer;
      case 'rider':
        return UserRole.rider;
      case 'admin':
        return UserRole.admin;
      default:
        return null;
    }
  }
}

/// Normalizes mobile phone numbers to strict E.164 format (`+<country><number>`).
class PhoneNormalizer {
  const PhoneNormalizer._();

  static final RegExp _e164Regex = RegExp(r'^\+[1-9][0-9]{7,14}$');
  static final RegExp _indianTenDigitRegex = RegExp(r'^[6-9]\d{9}$');
  static final RegExp _indianWithCountryDigitsRegex = RegExp(r'^91[6-9]\d{9}$');

  /// Returns a valid E.164 phone string (e.g. `+919876543210`) or `null` if invalid.
  static String? toE164(String raw) {
    final cleaned = raw.trim().replaceAll(RegExp(r'[\s\-()]'), '');
    if (cleaned.isEmpty) return null;

    if (cleaned.startsWith('+')) {
      return _e164Regex.hasMatch(cleaned) ? cleaned : null;
    }

    if (_indianTenDigitRegex.hasMatch(cleaned)) {
      return '+91$cleaned';
    }

    if (_indianWithCountryDigitsRegex.hasMatch(cleaned)) {
      return '+$cleaned';
    }

    return null;
  }

  static bool isValidE164(String value) => _e164Regex.hasMatch(value);
}

/// Verified row from `public.profiles`.
class UserProfileRecord {
  final String id;
  final String? fullName;
  final String? phone;
  final UserRole? role;
  final bool isActive;
  final DateTime? createdAt;

  const UserProfileRecord({
    required this.id,
    this.fullName,
    this.phone,
    required this.role,
    required this.isActive,
    this.createdAt,
  });

  factory UserProfileRecord.fromMap(Map<String, dynamic> map) {
    final rawCreatedAt = map['created_at']?.toString();
    return UserProfileRecord(
      id: map['id']?.toString() ?? '',
      fullName: map['full_name']?.toString(),
      phone: map['phone']?.toString(),
      role: UserRoleX.tryParse(map['role']?.toString()),
      isActive: map['is_active'] == true,
      createdAt: rawCreatedAt == null ? null : DateTime.tryParse(rawCreatedAt),
    );
  }
}

class AuthUser {
  final String id;
  final String name;
  final String phone;
  final UserRole role;
  final bool isActive;
  final bool hasAssignedRoute;
  final String? assignedRouteName;

  const AuthUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    this.isActive = true,
    this.hasAssignedRoute = false,
    this.assignedRouteName,
  });

  String get formattedPhone {
    final trimmed = phone.trim();
    if (trimmed.isEmpty) return '+91 —';
    if (trimmed.startsWith('+91') && trimmed.length == 13) {
      return '+91 ${trimmed.substring(3)}';
    }
    if (trimmed.startsWith('+')) {
      return trimmed;
    }
    return '+91 $trimmed';
  }
}

class AuthResult {
  final bool isSuccess;
  final String? errorMessage;
  final AuthUser? user;

  const AuthResult._({required this.isSuccess, this.errorMessage, this.user});

  factory AuthResult.success({AuthUser? user}) {
    return AuthResult._(isSuccess: true, user: user);
  }

  factory AuthResult.failure(String message) {
    return AuthResult._(isSuccess: false, errorMessage: message);
  }
}
