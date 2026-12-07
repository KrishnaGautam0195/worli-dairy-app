/// Mandatory failure reasons when marking a stop as Not Delivered.
enum RiderNotDeliveredReason {
  customerUnavailable('Customer unavailable'),
  gateLocked('Gate locked'),
  addressNotFound('Address not found');

  const RiderNotDeliveredReason(this.label);

  final String label;
}

/// Manual demonstration toggle between active shift and 7:00 AM lockout state.
enum RiderDeliveryActionDemoMode {
  activeShift('Active Shift'),
  lockout7Am('7:00 AM Lockout');

  const RiderDeliveryActionDemoMode(this.label);

  final String label;
}
