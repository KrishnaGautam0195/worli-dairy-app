import 'package:flutter/material.dart';

/// Fixed operational timezone identifier enforced on future backend integration.
const String kAdminTimezoneId = 'Asia/Kolkata';

/// Fixed operational timezone abbreviation displayed across Worli Dairy Admin.
const String kAdminTimezoneAbbreviation = 'IST';

/// Converts [TimeOfDay] into `h:mm AM/PM IST` display format.
String formatTimeOfDayIst(TimeOfDay time) {
  final hour12 = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
  final minuteStr = time.minute.toString().padLeft(2, '0');
  final period = time.period == DayPeriod.am ? 'AM' : 'PM';
  return '$hour12:$minuteStr $period $kAdminTimezoneAbbreviation';
}

/// Converts [TimeOfDay] into minutes since midnight for comparison validation.
int _toMinutes(TimeOfDay time) => (time.hour * 60) + time.minute;

/// Presentation-only Admin configuration state for cutoffs, lockout, and delivery window.
///
/// NOTE: Static UI and local state only. Saving settings here updates local Admin UI
/// preview state and does NOT enforce rules across the Consumer or Rider apps.
/// Future backend integration must enforce Next-Day Order Cutoff and Rider Delivery
/// Lockout centrally on the server using `Asia/Kolkata` (`IST`) time.
class AdminSettingsModel {
  const AdminSettingsModel({
    this.nextDayOrderCutoff = defaultOrderCutoff,
    this.riderDeliveryLockout = defaultRiderLockout,
    this.deliveryWindowStart = defaultDeliveryWindowStart,
    this.deliveryWindowEnd = defaultDeliveryWindowEnd,
    this.timezoneId = kAdminTimezoneId,
    this.timezoneAbbreviation = kAdminTimezoneAbbreviation,
  });

  static const TimeOfDay defaultOrderCutoff = TimeOfDay(hour: 20, minute: 0);
  static const TimeOfDay defaultRiderLockout = TimeOfDay(hour: 7, minute: 0);
  static const TimeOfDay defaultDeliveryWindowStart = TimeOfDay(
    hour: 5,
    minute: 0,
  );
  static const TimeOfDay defaultDeliveryWindowEnd = TimeOfDay(
    hour: 7,
    minute: 0,
  );

  final TimeOfDay nextDayOrderCutoff;
  final TimeOfDay riderDeliveryLockout;
  final TimeOfDay deliveryWindowStart;
  final TimeOfDay deliveryWindowEnd;
  final String timezoneId;
  final String timezoneAbbreviation;

  String get formattedOrderCutoff => formatTimeOfDayIst(nextDayOrderCutoff);
  String get formattedRiderLockout => formatTimeOfDayIst(riderDeliveryLockout);
  String get formattedDeliveryWindowStart =>
      formatTimeOfDayIst(deliveryWindowStart);
  String get formattedDeliveryWindowEnd =>
      formatTimeOfDayIst(deliveryWindowEnd);
  String get formattedDeliveryWindowRange =>
      '$formattedDeliveryWindowStart – $formattedDeliveryWindowEnd';

  /// Validates that selected draft times follow sensible daily dairy operations.
  static List<String> validateTimes({
    required TimeOfDay orderCutoff,
    required TimeOfDay riderLockout,
    TimeOfDay deliveryWindowStart = defaultDeliveryWindowStart,
  }) {
    final errors = <String>[];
    final lockoutMinutes = _toMinutes(riderLockout);
    final cutoffMinutes = _toMinutes(orderCutoff);
    final windowStartMinutes = _toMinutes(deliveryWindowStart);

    if (lockoutMinutes < windowStartMinutes) {
      errors.add(
        'Rider Delivery Lockout (${formatTimeOfDayIst(riderLockout)}) cannot be earlier than the ${formatTimeOfDayIst(deliveryWindowStart)} delivery window start.',
      );
    }

    if (cutoffMinutes < 12 * 60) {
      errors.add(
        'Next-Day Order Cutoff (${formatTimeOfDayIst(orderCutoff)}) must be 12:00 PM IST or later for next-day procurement.',
      );
    }

    if (lockoutMinutes >= cutoffMinutes) {
      errors.add(
        'Rider Delivery Lockout (${formatTimeOfDayIst(riderLockout)}) must be earlier than Next-Day Order Cutoff (${formatTimeOfDayIst(orderCutoff)}).',
      );
    }

    return errors;
  }

  AdminSettingsModel copyWith({
    TimeOfDay? nextDayOrderCutoff,
    TimeOfDay? riderDeliveryLockout,
  }) {
    return AdminSettingsModel(
      nextDayOrderCutoff: nextDayOrderCutoff ?? this.nextDayOrderCutoff,
      riderDeliveryLockout: riderDeliveryLockout ?? this.riderDeliveryLockout,
      deliveryWindowStart: deliveryWindowStart,
      deliveryWindowEnd: deliveryWindowEnd,
      timezoneId: timezoneId,
      timezoneAbbreviation: timezoneAbbreviation,
    );
  }
}
