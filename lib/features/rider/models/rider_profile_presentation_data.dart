/// Presentation states for inspecting loaded, loading, and missing-profile UI.
enum RiderProfileViewState {
  loaded('Profile'),
  loading('Loading'),
  missing('Missing Profile');

  const RiderProfileViewState(this.label);

  final String label;
}

/// Static dummy presentation model for the Rider Profile screen.
class RiderProfilePresentationData {
  const RiderProfilePresentationData({
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    required this.riderId,
    required this.assignedArea,
    required this.joiningDate,
    required this.accountStatus,
  });

  final String fullName;
  final String phoneNumber;
  final String email;
  final String riderId;
  final String assignedArea;
  final String joiningDate;
  final String accountStatus;

  RiderProfilePresentationData copyWith({
    String? fullName,
    String? phoneNumber,
    String? email,
    String? riderId,
    String? assignedArea,
    String? joiningDate,
    String? accountStatus,
  }) {
    return RiderProfilePresentationData(
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      riderId: riderId ?? this.riderId,
      assignedArea: assignedArea ?? this.assignedArea,
      joiningDate: joiningDate ?? this.joiningDate,
      accountStatus: accountStatus ?? this.accountStatus,
    );
  }

  /// Realistic dummy profile data (static UI only, no real personal details).
  static const RiderProfilePresentationData sampleProfile =
      RiderProfilePresentationData(
        fullName: 'Arjun Mahajan',
        phoneNumber: '+91 98204 51730',
        email: 'arjun.mahajan@worlidairy.example',
        riderId: 'WRD-RDR-014',
        assignedArea: 'Worli Sea Face & Worli Naka',
        joiningDate: '15 Aug 2024',
        accountStatus: 'Active',
      );
}
