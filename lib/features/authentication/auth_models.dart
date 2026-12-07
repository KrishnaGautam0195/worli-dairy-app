enum UserRole {
  consumer,
  rider,
}

extension UserRoleX on UserRole {
  String get label {
    switch (this) {
      case UserRole.consumer:
        return 'Consumer';
      case UserRole.rider:
        return 'Rider';
    }
  }

  String get loginSubtitle {
    switch (this) {
      case UserRole.consumer:
        return 'Sign in to manage your subscriptions and deliveries.';
      case UserRole.rider:
        return 'Sign in to manage your daily deliveries.';
    }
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

  String get formattedPhone => '+91 $phone';
}

class AuthResult {
  final bool isSuccess;
  final String? errorMessage;
  final AuthUser? user;

  const AuthResult._({
    required this.isSuccess,
    this.errorMessage,
    this.user,
  });

  factory AuthResult.success({AuthUser? user}) {
    return AuthResult._(isSuccess: true, user: user);
  }

  factory AuthResult.failure(String message) {
    return AuthResult._(isSuccess: false, errorMessage: message);
  }
}
