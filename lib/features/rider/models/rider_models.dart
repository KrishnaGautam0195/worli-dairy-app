import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';

/// Generates RFC 4122 v4 UUID strings for idempotency keys (`client_request_id` / `client_event_id`).
class RiderRequestIdGenerator {
  const RiderRequestIdGenerator._();

  static final Random _random = Random.secure();

  static String newUuidV4() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    String hex(int b) => b.toRadixString(16).padLeft(2, '0');
    return '${hex(bytes[0])}${hex(bytes[1])}${hex(bytes[2])}${hex(bytes[3])}-'
        '${hex(bytes[4])}${hex(bytes[5])}-'
        '${hex(bytes[6])}${hex(bytes[7])}-'
        '${hex(bytes[8])}${hex(bytes[9])}-'
        '${hex(bytes[10])}${hex(bytes[11])}${hex(bytes[12])}'
        '${hex(bytes[13])}${hex(bytes[14])}${hex(bytes[15])}';
  }
}

/// Asia/Kolkata (`IST`, UTC+05:30) formatting and date helpers for Rider operations.
class RiderIstTimeUtils {
  const RiderIstTimeUtils._();

  static const Duration istOffset = Duration(hours: 5, minutes: 30);

  static DateTime nowInIst([DateTime? utcNow]) {
    final utc = (utcNow ?? DateTime.now()).toUtc();
    return utc.add(istOffset);
  }

  static DateTime todayIst([DateTime? utcNow]) {
    final ist = nowInIst(utcNow);
    return DateTime(ist.year, ist.month, ist.day);
  }

  static String formatIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime? parseDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final datePart = raw.trim().split('T').first;
    final parsed = DateTime.tryParse(datePart);
    if (parsed == null) return null;
    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  static DateTime? parseTimestamp(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    return DateTime.tryParse(raw.trim());
  }

  static String formatDisplayDate(DateTime? date, {String fallback = '—'}) {
    if (date == null) return fallback;
    return DateFormat('dd MMM yyyy').format(date);
  }

  static String formatIstDateTime(
    DateTime? utcOrOffset, {
    String fallback = '—',
  }) {
    if (utcOrOffset == null) return fallback;
    final ist = utcOrOffset.toUtc().add(istOffset);
    return '${DateFormat('dd MMM yyyy, hh:mm a').format(ist)} IST';
  }

  static String formatIstTimeOnly(
    DateTime? utcOrOffset, {
    String fallback = '—',
  }) {
    if (utcOrOffset == null) return fallback;
    final ist = utcOrOffset.toUtc().add(istOffset);
    return '${DateFormat('hh:mm a').format(ist)} IST';
  }

  static String formatSettingTime(
    String? rawTime, {
    String fallback = '07:00 AM IST',
  }) {
    if (rawTime == null || rawTime.trim().isEmpty) return fallback;
    final parts = rawTime.trim().split(':');
    if (parts.length < 2) return '$rawTime IST';
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return '$rawTime IST';
    final dt = DateTime(2026, 1, 1, hour, minute);
    return '${DateFormat('hh:mm a').format(dt)} IST';
  }
}

/// Authoritative delivery outcomes persisted in `delivery_records.outcome` and `offline_delivery_events.outcome`.
enum RiderDeliveryOutcome {
  delivered('delivered', 'Delivered'),
  notDelivered('not_delivered', 'Not Delivered');

  const RiderDeliveryOutcome(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static RiderDeliveryOutcome? tryParse(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'delivered':
        return RiderDeliveryOutcome.delivered;
      case 'not_delivered':
      case 'not delivered':
        return RiderDeliveryOutcome.notDelivered;
      default:
        return null;
    }
  }
}

/// Backend-supported `failure_reason` values for Not Delivered stops.
///
/// The deployed schema uses lowercase space-separated strings (matching
/// `delivery_lockout_audit.failure_reason` default `'missed delivery window'`).
enum RiderFailureReason {
  customerUnavailable('customer unavailable', 'Customer unavailable'),
  gateLocked('gate locked', 'Gate locked'),
  addressNotFound('address not found', 'Address not found');

  const RiderFailureReason(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static const String missedDeliveryWindowApi = 'missed delivery window';
  static const String missedDeliveryWindowLabel = 'Missed delivery window';

  static RiderFailureReason? tryParse(String? raw) {
    final normalized = raw?.trim().toLowerCase().replaceAll('_', ' ');
    switch (normalized) {
      case 'customer unavailable':
        return RiderFailureReason.customerUnavailable;
      case 'gate locked':
        return RiderFailureReason.gateLocked;
      case 'address not found':
        return RiderFailureReason.addressNotFound;
      default:
        return null;
    }
  }

  static String formatForDisplay(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 'Not specified';
    final parsed = tryParse(raw);
    if (parsed != null) return parsed.label;
    final normalized = raw.trim().toLowerCase().replaceAll('_', ' ');
    if (normalized == missedDeliveryWindowApi) {
      return missedDeliveryWindowLabel;
    }
    return raw.trim();
  }

  static bool isMissedDeliveryWindow(String? raw) {
    if (raw == null) return false;
    return raw.trim().toLowerCase().replaceAll('_', ' ') ==
        missedDeliveryWindowApi;
  }
}

/// Fulfillment state of a route stop derived from backend records.
enum RiderStopFulfillmentStatus {
  pending(
    label: 'Pending',
    color: AppColors.pending,
    icon: Icons.schedule_rounded,
  ),
  delivered(
    label: 'Delivered',
    color: AppColors.delivered,
    icon: Icons.check_circle_rounded,
  ),
  notDelivered(
    label: 'Not Delivered',
    color: AppColors.notDelivered,
    icon: Icons.cancel_rounded,
  ),
  cancelled(
    label: 'Cancelled',
    color: AppColors.textSecondary,
    icon: Icons.block_rounded,
  ),
  released(
    label: 'Released',
    color: AppColors.textSecondary,
    icon: Icons.swap_horiz_rounded,
  );

  const RiderStopFulfillmentStatus({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;
}

/// Order payment status tracked separately from delivery fulfillment status.
enum RiderOrderPaymentStatus {
  pending('pending', 'Payment Pending'),
  notRequired('not_required', 'No Payment Due'),
  legacy('legacy', 'Legacy Order'),
  paid('paid', 'Paid'),
  other('other', 'Recorded');

  const RiderOrderPaymentStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static RiderOrderPaymentStatus fromApi(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'pending':
        return RiderOrderPaymentStatus.pending;
      case 'not_required':
        return RiderOrderPaymentStatus.notRequired;
      case 'legacy':
        return RiderOrderPaymentStatus.legacy;
      case 'paid':
        return RiderOrderPaymentStatus.paid;
      default:
        return RiderOrderPaymentStatus.other;
    }
  }
}

/// Supported delivery proof capture methods.
enum RiderProofCaptureMethod {
  photo('Delivery photo'),
  timestampGps('Timestamp with GPS location');

  const RiderProofCaptureMethod(this.label);

  final String label;
}

/// Real photo picked via camera or gallery before upload.
class RiderPickedPhotoProof {
  const RiderPickedPhotoProof({
    required this.localFilePath,
    required this.fileName,
    required this.bytes,
    required this.mimeType,
    required this.sourceLabel,
  });

  final String localFilePath;
  final String fileName;
  final Uint8List bytes;
  final String mimeType;
  final String sourceLabel;
}

/// Real device GPS reading paired with capture timestamp.
class RiderCapturedGpsProof {
  const RiderCapturedGpsProof({
    required this.latitude,
    required this.longitude,
    required this.capturedAtUtc,
    this.accuracyMeters,
  });

  final double latitude;
  final double longitude;
  final DateTime capturedAtUtc;
  final double? accuracyMeters;
}

/// Operational settings from `public.application_settings`.
class RiderOperationalSettings {
  const RiderOperationalSettings({
    this.riderDeliveryLockout = '07:00:00',
    this.orderCutoffTime = '20:00:00',
    this.businessTimezone = 'Asia/Kolkata',
    this.businessName = 'Worli Dairy',
  });

  final String riderDeliveryLockout;
  final String orderCutoffTime;
  final String businessTimezone;
  final String businessName;

  String get lockoutDisplay =>
      '${RiderIstTimeUtils.formatSettingTime(riderDeliveryLockout)} ($businessTimezone)';

  factory RiderOperationalSettings.fromMap(Map<String, dynamic> map) {
    return RiderOperationalSettings(
      riderDeliveryLockout:
          map['rider_delivery_lockout']?.toString() ?? '07:00:00',
      orderCutoffTime: map['order_cutoff_time']?.toString() ?? '20:00:00',
      businessTimezone: map['business_timezone']?.toString() ?? 'Asia/Kolkata',
      businessName: map['business_name']?.toString() ?? 'Worli Dairy',
    );
  }
}

/// Rider account + shift details from `profiles` and `rider_profiles`.
class RiderProfileDetails {
  const RiderProfileDetails({
    required this.profileId,
    required this.fullName,
    required this.phone,
    required this.role,
    required this.isActive,
    this.createdAt,
    this.employeeCode,
    this.vehicleInfo,
    this.availabilityStatus,
  });

  final String profileId;
  final String fullName;
  final String phone;
  final String role;
  final bool isActive;
  final DateTime? createdAt;
  final String? employeeCode;
  final String? vehicleInfo;
  final String? availabilityStatus;

  factory RiderProfileDetails.fromMaps({
    required Map<String, dynamic> profile,
    Map<String, dynamic>? riderProfile,
  }) {
    final rawVehicle = riderProfile?['vehicle_info'];
    String? vehicleDisplay;
    if (rawVehicle is Map) {
      final parts = rawVehicle.entries
          .where((e) => e.value != null && e.value.toString().trim().isNotEmpty)
          .map((e) => '${e.key}: ${e.value}')
          .toList();
      if (parts.isNotEmpty) {
        vehicleDisplay = parts.join(' • ');
      }
    } else if (rawVehicle != null && rawVehicle.toString().trim().isNotEmpty) {
      vehicleDisplay = rawVehicle.toString().trim();
    }

    return RiderProfileDetails(
      profileId: profile['id']?.toString() ?? '',
      fullName: (profile['full_name']?.toString().trim().isNotEmpty ?? false)
          ? profile['full_name'].toString().trim()
          : 'Worli Dairy Rider',
      phone: profile['phone']?.toString() ?? '—',
      role: profile['role']?.toString() ?? 'rider',
      isActive: profile['is_active'] == true,
      createdAt: RiderIstTimeUtils.parseTimestamp(
        profile['created_at']?.toString(),
      ),
      employeeCode: riderProfile?['employee_code']?.toString(),
      vehicleInfo: vehicleDisplay,
      availabilityStatus: riderProfile?['availability_status']?.toString(),
    );
  }
}

/// Route metadata from `public.delivery_routes`.
class RiderRouteSummary {
  const RiderRouteSummary({
    required this.id,
    required this.deliveryDate,
    required this.riderId,
    required this.status,
    this.createdAt,
    this.updatedAt,
    this.cancelledAt,
  });

  final String id;
  final DateTime? deliveryDate;
  final String riderId;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? cancelledAt;

  bool get isCancelled =>
      cancelledAt != null || status.trim().toLowerCase() == 'cancelled';

  String get displayDate => RiderIstTimeUtils.formatDisplayDate(deliveryDate);

  factory RiderRouteSummary.fromMap(Map<String, dynamic> map) {
    return RiderRouteSummary(
      id: map['id']?.toString() ?? '',
      deliveryDate: RiderIstTimeUtils.parseDate(
        map['delivery_date']?.toString(),
      ),
      riderId: map['rider_id']?.toString() ?? '',
      status: map['status']?.toString() ?? 'assigned',
      createdAt: RiderIstTimeUtils.parseTimestamp(
        map['created_at']?.toString(),
      ),
      updatedAt: RiderIstTimeUtils.parseTimestamp(
        map['updated_at']?.toString(),
      ),
      cancelledAt: RiderIstTimeUtils.parseTimestamp(
        map['cancelled_at']?.toString(),
      ),
    );
  }
}

/// Finalized server delivery record from `public.delivery_records`.
class RiderDeliveryRecord {
  const RiderDeliveryRecord({
    required this.id,
    required this.stopId,
    required this.riderId,
    required this.outcome,
    this.failureReason,
    this.failureNote,
    this.recordedAt,
    this.latitude,
    this.longitude,
    this.proofPhotoPath,
    this.clientRequestId,
  });

  final String id;
  final String stopId;
  final String riderId;
  final RiderDeliveryOutcome? outcome;
  final String? failureReason;
  final String? failureNote;
  final DateTime? recordedAt;
  final double? latitude;
  final double? longitude;
  final String? proofPhotoPath;
  final String? clientRequestId;

  bool get hasPhotoProof =>
      proofPhotoPath != null && proofPhotoPath!.trim().isNotEmpty;

  bool get hasGpsProof => latitude != null && longitude != null;

  bool get hasAnyProof => hasPhotoProof || hasGpsProof;

  String get recordedTimeDisplay =>
      RiderIstTimeUtils.formatIstDateTime(recordedAt);

  factory RiderDeliveryRecord.fromMap(Map<String, dynamic> map) {
    return RiderDeliveryRecord(
      id: map['id']?.toString() ?? '',
      stopId: map['stop_id']?.toString() ?? '',
      riderId: map['rider_id']?.toString() ?? '',
      outcome: RiderDeliveryOutcome.tryParse(map['outcome']?.toString()),
      failureReason: map['failure_reason']?.toString(),
      failureNote: map['failure_note']?.toString(),
      recordedAt: RiderIstTimeUtils.parseTimestamp(
        map['recorded_at']?.toString(),
      ),
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      proofPhotoPath: map['proof_photo_path']?.toString(),
      clientRequestId: map['client_request_id']?.toString(),
    );
  }
}

/// Server record from `public.offline_delivery_events`.
class RiderOfflineServerEvent {
  const RiderOfflineServerEvent({
    required this.id,
    required this.riderId,
    required this.stopId,
    required this.clientEventId,
    required this.outcome,
    required this.reconciliationStatus,
    this.failureReason,
    this.failureNote,
    this.deviceRecordedAt,
    this.receivedAt,
    this.latitude,
    this.longitude,
    this.proofPhotoPath,
    this.verificationNote,
    this.decisionBy,
    this.decisionAt,
    this.decisionReason,
    this.deliveryRecordId,
  });

  final String id;
  final String riderId;
  final String stopId;
  final String clientEventId;
  final RiderDeliveryOutcome? outcome;
  final String reconciliationStatus;
  final String? failureReason;
  final String? failureNote;
  final DateTime? deviceRecordedAt;
  final DateTime? receivedAt;
  final double? latitude;
  final double? longitude;
  final String? proofPhotoPath;
  final String? verificationNote;
  final String? decisionBy;
  final DateTime? decisionAt;
  final String? decisionReason;
  final String? deliveryRecordId;

  String get normalizedStatus => reconciliationStatus.trim().toLowerCase();

  bool get isPending => normalizedStatus == 'pending';

  bool get isAccepted =>
      normalizedStatus == 'approved' ||
      normalizedStatus == 'accepted' ||
      normalizedStatus == 'reconciled' ||
      normalizedStatus == 'applied' ||
      (deliveryRecordId != null &&
          deliveryRecordId!.trim().isNotEmpty &&
          !isRejectedOrConflict);

  bool get isRejectedOrConflict =>
      normalizedStatus.contains('reject') ||
      normalizedStatus.contains('conflict') ||
      normalizedStatus.contains('lockout') ||
      normalizedStatus.contains('discard') ||
      normalizedStatus.contains('superseded');

  bool get isLockoutConflict {
    final text =
        '${decisionReason ?? ''} ${verificationNote ?? ''} $reconciliationStatus'
            .toLowerCase();
    return text.contains('lockout') ||
        text.contains('missed delivery window') ||
        text.contains('07:00') ||
        text.contains('7:00');
  }

  factory RiderOfflineServerEvent.fromMap(Map<String, dynamic> map) {
    return RiderOfflineServerEvent(
      id: map['id']?.toString() ?? '',
      riderId: map['rider_id']?.toString() ?? '',
      stopId: map['stop_id']?.toString() ?? '',
      clientEventId: map['client_event_id']?.toString() ?? '',
      outcome: RiderDeliveryOutcome.tryParse(map['outcome']?.toString()),
      reconciliationStatus:
          map['reconciliation_status']?.toString() ?? 'pending',
      failureReason: map['failure_reason']?.toString(),
      failureNote: map['failure_note']?.toString(),
      deviceRecordedAt: RiderIstTimeUtils.parseTimestamp(
        map['device_recorded_at']?.toString(),
      ),
      receivedAt: RiderIstTimeUtils.parseTimestamp(
        map['received_at']?.toString(),
      ),
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      proofPhotoPath: map['proof_photo_path']?.toString(),
      verificationNote: map['verification_note']?.toString(),
      decisionBy: map['decision_by']?.toString(),
      decisionAt: RiderIstTimeUtils.parseTimestamp(
        map['decision_at']?.toString(),
      ),
      decisionReason: map['decision_reason']?.toString(),
      deliveryRecordId: map['delivery_record_id']?.toString(),
    );
  }
}

/// Complete stop item joined from `delivery_route_stops` -> `daily_orders` -> `products` & `delivery_records`.
class RiderRouteStop {
  const RiderRouteStop({
    required this.stopId,
    required this.routeId,
    required this.dailyOrderId,
    required this.sequenceNo,
    required this.orderStatus,
    required this.paymentStatus,
    required this.amountDuePaise,
    required this.orderSource,
    required this.productId,
    required this.productName,
    required this.productUnit,
    required this.quantity,
    required this.customerName,
    required this.formattedAddress,
    this.releasedAt,
    this.deliveryDate,
    this.productCategory,
    this.productImageUrl,
    this.customerPhone,
    this.deliveryInstructions,
    this.latitude,
    this.longitude,
    this.deliveryRecord,
    this.latestOfflineEvent,
  });

  final String stopId;
  final String routeId;
  final String dailyOrderId;
  final int sequenceNo;
  final DateTime? releasedAt;
  final String orderStatus;
  final RiderOrderPaymentStatus paymentStatus;
  final int amountDuePaise;
  final String orderSource;
  final DateTime? deliveryDate;
  final String productId;
  final String productName;
  final String? productCategory;
  final String productUnit;
  final int quantity;
  final String? productImageUrl;
  final String customerName;
  final String? customerPhone;
  final String formattedAddress;
  final String? deliveryInstructions;
  final double? latitude;
  final double? longitude;
  final RiderDeliveryRecord? deliveryRecord;
  final RiderOfflineServerEvent? latestOfflineEvent;

  bool get isCancelled => orderStatus.trim().toLowerCase() == 'cancelled';
  bool get isReleased => releasedAt != null;

  bool get isEligibleForLoadSummary => !isCancelled && !isReleased;

  RiderStopFulfillmentStatus get fulfillmentStatus {
    if (isReleased) return RiderStopFulfillmentStatus.released;
    if (isCancelled) return RiderStopFulfillmentStatus.cancelled;
    final rec = deliveryRecord;
    if (rec?.outcome == RiderDeliveryOutcome.delivered) {
      return RiderStopFulfillmentStatus.delivered;
    }
    if (rec?.outcome == RiderDeliveryOutcome.notDelivered) {
      return RiderStopFulfillmentStatus.notDelivered;
    }
    if (orderStatus.trim().toLowerCase() == 'delivered') {
      return RiderStopFulfillmentStatus.delivered;
    }
    return RiderStopFulfillmentStatus.pending;
  }

  bool get isEligibleForDelivery =>
      fulfillmentStatus == RiderStopFulfillmentStatus.pending;

  bool get isMissedDeliveryWindow =>
      fulfillmentStatus == RiderStopFulfillmentStatus.notDelivered &&
      RiderFailureReason.isMissedDeliveryWindow(deliveryRecord?.failureReason);

  String get quantityAndUnitLabel {
    if (quantity <= 0) return productUnit;
    if (productUnit.trim().isEmpty) return '$quantity units';
    return '$quantity × $productUnit';
  }

  factory RiderRouteStop.fromMap(
    Map<String, dynamic> map, {
    RiderOfflineServerEvent? offlineEvent,
  }) {
    final order = _asMap(map['daily_orders']) ?? const <String, dynamic>{};
    final product = _asMap(order['products']) ?? const <String, dynamic>{};
    final snapshot =
        _asMap(order['delivery_address_snapshot']) ?? const <String, dynamic>{};
    final fallbackAddress =
        _asMap(order['customer_addresses']) ?? const <String, dynamic>{};

    final rawRecord = map['delivery_records'];
    RiderDeliveryRecord? parsedRecord;
    if (rawRecord is List && rawRecord.isNotEmpty) {
      final first = _asMap(rawRecord.first);
      if (first != null) parsedRecord = RiderDeliveryRecord.fromMap(first);
    } else if (rawRecord is Map) {
      parsedRecord = RiderDeliveryRecord.fromMap(
        Map<String, dynamic>.from(rawRecord),
      );
    }

    String pickStr(List<String> keys) {
      for (final k in keys) {
        final v = snapshot[k]?.toString().trim();
        if (v != null && v.isNotEmpty) return v;
      }
      for (final k in keys) {
        final v = fallbackAddress[k]?.toString().trim();
        if (v != null && v.isNotEmpty) return v;
      }
      return '';
    }

    double? pickNum(String key) {
      final s = snapshot[key];
      if (s is num) return s.toDouble();
      if (s is String) {
        final parsed = double.tryParse(s.trim());
        if (parsed != null) return parsed;
      }
      final f = fallbackAddress[key];
      if (f is num) return f.toDouble();
      if (f is String) return double.tryParse(f.trim());
      return null;
    }

    final addressLine = pickStr(['address_line', 'addressLine', 'line1']);
    final landmark = pickStr(['landmark']);
    final city = pickStr(['city']);
    final state = pickStr(['state']);
    final postalCode = pickStr(['postal_code', 'postalCode', 'pincode']);

    final addrParts = <String>[
      if (addressLine.isNotEmpty) addressLine,
      if (landmark.isNotEmpty) landmark,
      if (city.isNotEmpty) city,
      if (state.isNotEmpty && postalCode.isNotEmpty)
        '$state $postalCode'
      else ...[
        if (state.isNotEmpty) state,
        if (postalCode.isNotEmpty) postalCode,
      ],
    ];
    final formattedAddress = addrParts.isNotEmpty
        ? addrParts.join(', ')
        : 'Address unavailable';

    final recipientName = pickStr(['recipient_name', 'recipientName', 'name']);
    final phone = pickStr(['phone', 'mobile']);
    final instructions = pickStr([
      'delivery_instructions',
      'deliveryInstructions',
      'instructions',
    ]);

    return RiderRouteStop(
      stopId: map['id']?.toString() ?? '',
      routeId: map['route_id']?.toString() ?? '',
      dailyOrderId:
          map['daily_order_id']?.toString() ?? order['id']?.toString() ?? '',
      sequenceNo: (map['sequence_no'] as num?)?.toInt() ?? 0,
      releasedAt: RiderIstTimeUtils.parseTimestamp(
        map['released_at']?.toString(),
      ),
      orderStatus: order['status']?.toString() ?? 'placed',
      paymentStatus: RiderOrderPaymentStatus.fromApi(
        order['payment_status']?.toString(),
      ),
      amountDuePaise: (order['amount_due_paise'] as num?)?.toInt() ?? 0,
      orderSource: order['source']?.toString() ?? 'subscription',
      deliveryDate: RiderIstTimeUtils.parseDate(
        order['delivery_date']?.toString(),
      ),
      productId:
          product['id']?.toString() ?? order['product_id']?.toString() ?? '',
      productName:
          (product['product_name']?.toString().trim().isNotEmpty ?? false)
          ? product['product_name'].toString().trim()
          : '',
      productCategory: product['category']?.toString(),
      productUnit: product['unit']?.toString().trim() ?? '',
      quantity: (order['quantity'] as num?)?.toInt() ?? 0,
      productImageUrl: product['image_url']?.toString(),
      customerName: recipientName.isNotEmpty
          ? recipientName
          : 'Worli Dairy Customer',
      customerPhone: phone.isNotEmpty ? phone : null,
      formattedAddress: formattedAddress,
      deliveryInstructions: instructions.isNotEmpty ? instructions : null,
      latitude: pickNum('latitude'),
      longitude: pickNum('longitude'),
      deliveryRecord: parsedRecord,
      latestOfflineEvent: offlineEvent,
    );
  }
}

/// Product load line computed strictly by grouping eligible stops by product & unit.
class RiderCalculatedLoadItem {
  const RiderCalculatedLoadItem({
    required this.key,
    required this.productId,
    required this.productName,
    required this.unit,
    required this.totalQuantity,
    required this.stopCount,
    this.category,
  });

  final String key;
  final String productId;
  final String productName;
  final String unit;
  final int totalQuantity;
  final int stopCount;
  final String? category;
}

class RiderLoadCalculationResult {
  const RiderLoadCalculationResult({
    required this.items,
    required this.totalUnits,
    required this.distinctProducts,
    required this.eligibleStopCount,
    required this.excludedStopCount,
    required this.hasIncompleteData,
    this.incompleteDataReason,
  });

  final List<RiderCalculatedLoadItem> items;
  final int totalUnits;
  final int distinctProducts;
  final int eligibleStopCount;
  final int excludedStopCount;
  final bool hasIncompleteData;
  final String? incompleteDataReason;

  static const RiderLoadCalculationResult empty = RiderLoadCalculationResult(
    items: [],
    totalUnits: 0,
    distinctProducts: 0,
    eligibleStopCount: 0,
    excludedStopCount: 0,
    hasIncompleteData: false,
  );

  /// Calculates hub load exclusively from eligible assigned route stops.
  factory RiderLoadCalculationResult.fromStops(List<RiderRouteStop> stops) {
    final grouped = <String, _LoadAccumulator>{};
    var eligibleCount = 0;
    var excludedCount = 0;
    var incomplete = false;
    var totalUnits = 0;

    for (final stop in stops) {
      if (!stop.isEligibleForLoadSummary) {
        excludedCount++;
        continue;
      }
      eligibleCount++;

      if (stop.productName.trim().isEmpty ||
          stop.productUnit.trim().isEmpty ||
          stop.quantity <= 0) {
        incomplete = true;
        continue;
      }

      totalUnits += stop.quantity;
      final groupKey =
          '${stop.productId.isNotEmpty ? stop.productId : stop.productName.toLowerCase()}::${stop.productUnit.toLowerCase()}';
      final existing = grouped[groupKey];
      if (existing == null) {
        grouped[groupKey] = _LoadAccumulator(
          key: groupKey,
          productId: stop.productId,
          productName: stop.productName,
          unit: stop.productUnit,
          category: stop.productCategory,
          quantity: stop.quantity,
          stopIds: {stop.stopId},
        );
      } else {
        existing.quantity += stop.quantity;
        existing.stopIds.add(stop.stopId);
      }
    }

    final items =
        grouped.values
            .map(
              (acc) => RiderCalculatedLoadItem(
                key: acc.key,
                productId: acc.productId,
                productName: acc.productName,
                unit: acc.unit,
                category: acc.category,
                totalQuantity: acc.quantity,
                stopCount: acc.stopIds.length,
              ),
            )
            .toList()
          ..sort((a, b) => a.productName.compareTo(b.productName));

    return RiderLoadCalculationResult(
      items: items,
      totalUnits: totalUnits,
      distinctProducts: items.length,
      eligibleStopCount: eligibleCount,
      excludedStopCount: excludedCount,
      hasIncompleteData: incomplete,
      incompleteDataReason: incomplete
          ? 'Some assigned stops are missing product name, unit, or quantity from the backend.'
          : null,
    );
  }
}

class _LoadAccumulator {
  _LoadAccumulator({
    required this.key,
    required this.productId,
    required this.productName,
    required this.unit,
    this.category,
    required this.quantity,
    required this.stopIds,
  });

  final String key;
  final String productId;
  final String productName;
  final String unit;
  final String? category;
  int quantity;
  final Set<String> stopIds;
}

/// Complete today's route snapshot loaded from Supabase.
class RiderRouteSnapshot {
  const RiderRouteSnapshot({
    required this.profile,
    required this.settings,
    required this.route,
    required this.stops,
    required this.offlineEvents,
  });

  final RiderProfileDetails? profile;
  final RiderOperationalSettings settings;
  final RiderRouteSummary? route;
  final List<RiderRouteStop> stops;
  final List<RiderOfflineServerEvent> offlineEvents;

  bool get hasAssignedRoute => route != null && !route!.isCancelled;

  List<RiderRouteStop> get activeStops =>
      stops.where((s) => s.isEligibleForLoadSummary).toList();

  int get totalStops => activeStops.length;
  int get pendingStops => activeStops
      .where((s) => s.fulfillmentStatus == RiderStopFulfillmentStatus.pending)
      .length;
  int get deliveredStops => activeStops
      .where((s) => s.fulfillmentStatus == RiderStopFulfillmentStatus.delivered)
      .length;
  int get notDeliveredStops => activeStops
      .where(
        (s) => s.fulfillmentStatus == RiderStopFulfillmentStatus.notDelivered,
      )
      .length;
  int get cancelledOrReleasedStops => stops.length - activeStops.length;

  RiderLoadCalculationResult get loadSummary =>
      RiderLoadCalculationResult.fromStops(stops);

  double get completionRatio =>
      totalStops == 0 ? 0 : (deliveredStops / totalStops).clamp(0.0, 1.0);
}

/// Historical delivery record parsed from `delivery_records` + joined stop/order/product.
class RiderHistoryEntry {
  const RiderHistoryEntry({
    required this.id,
    required this.stopId,
    required this.outcome,
    required this.recordedAt,
    required this.customerName,
    required this.addressSummary,
    required this.productName,
    required this.quantityUnitLabel,
    this.customerPhone,
    this.failureReason,
    this.failureNote,
    this.proofPhotoPath,
    this.latitude,
    this.longitude,
    this.reconciliationStatus,
    this.clientRequestId,
  });

  final String id;
  final String stopId;
  final RiderDeliveryOutcome outcome;
  final DateTime? recordedAt;
  final String customerName;
  final String? customerPhone;
  final String addressSummary;
  final String productName;
  final String quantityUnitLabel;
  final String? failureReason;
  final String? failureNote;
  final String? proofPhotoPath;
  final double? latitude;
  final double? longitude;
  final String? reconciliationStatus;
  final String? clientRequestId;

  bool get hasProof =>
      (proofPhotoPath != null && proofPhotoPath!.trim().isNotEmpty) ||
      (latitude != null && longitude != null);

  String get proofSummary {
    final hasPhoto =
        proofPhotoPath != null && proofPhotoPath!.trim().isNotEmpty;
    final hasGps = latitude != null && longitude != null;
    if (hasPhoto && hasGps) return 'Photo & GPS coordinates recorded';
    if (hasPhoto) return 'Delivery photo recorded';
    if (hasGps) return 'GPS & timestamp recorded';
    return 'No proof attached';
  }

  factory RiderHistoryEntry.fromMap(
    Map<String, dynamic> map, {
    String? reconciliationStatus,
  }) {
    final stop =
        _asMap(map['delivery_route_stops']) ?? const <String, dynamic>{};
    final parsedStop = RiderRouteStop.fromMap({
      ...stop,
      'id': stop['id'] ?? map['stop_id'],
      'delivery_records': [map],
    });
    final outcome =
        RiderDeliveryOutcome.tryParse(map['outcome']?.toString()) ??
        RiderDeliveryOutcome.notDelivered;

    return RiderHistoryEntry(
      id: map['id']?.toString() ?? '',
      stopId: map['stop_id']?.toString() ?? '',
      outcome: outcome,
      recordedAt: RiderIstTimeUtils.parseTimestamp(
        map['recorded_at']?.toString(),
      ),
      customerName: parsedStop.customerName,
      customerPhone: parsedStop.customerPhone,
      addressSummary: parsedStop.formattedAddress,
      productName: parsedStop.productName.isNotEmpty
          ? parsedStop.productName
          : 'Dairy Order',
      quantityUnitLabel: parsedStop.quantityAndUnitLabel,
      failureReason: map['failure_reason']?.toString(),
      failureNote: map['failure_note']?.toString(),
      proofPhotoPath: map['proof_photo_path']?.toString(),
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      reconciliationStatus: reconciliationStatus,
      clientRequestId: map['client_request_id']?.toString(),
    );
  }
}

/// Lifecycle states of a locally queued offline delivery event.
enum RiderLocalSyncStatus {
  queued('Queued Offline', AppColors.pending, Icons.schedule_rounded),
  syncing('Syncing', AppColors.info, Icons.sync_rounded),
  awaitingReconciliation(
    'Awaiting Admin Reconciliation',
    AppColors.info,
    Icons.hourglass_top_rounded,
  ),
  synced('Synced & Confirmed', AppColors.delivered, Icons.check_circle_rounded),
  conflict(
    'Lockout / Conflict',
    AppColors.notDelivered,
    Icons.warning_amber_rounded,
  ),
  failed('Sync Failed', AppColors.notDelivered, Icons.error_rounded);

  const RiderLocalSyncStatus(this.label, this.color, this.icon);

  final String label;
  final Color color;
  final IconData icon;

  static RiderLocalSyncStatus fromString(String? raw) {
    for (final v in RiderLocalSyncStatus.values) {
      if (v.name == raw) return v;
    }
    return RiderLocalSyncStatus.queued;
  }
}

/// Persisted offline action payload with a stable client idempotency UUID (`clientEventId`).
class RiderLocalQueuedEvent {
  const RiderLocalQueuedEvent({
    required this.clientEventId,
    required this.riderId,
    required this.stopId,
    required this.routeId,
    required this.stopNumber,
    required this.customerName,
    required this.addressSummary,
    required this.productSummary,
    required this.outcome,
    required this.deviceRecordedAtUtc,
    this.failureReason,
    this.failureNote,
    this.latitude,
    this.longitude,
    this.accuracyMeters,
    this.localPhotoPath,
    this.uploadedProofPhotoPath,
    this.evidenceMetadata = const <String, dynamic>{},
    this.syncStatus = RiderLocalSyncStatus.queued,
    this.serverReconciliationStatus,
    this.serverDecisionReason,
    this.serverDeliveryRecordId,
    this.lastAttemptAtUtc,
    this.lastErrorMessage,
    this.retryCount = 0,
  });

  final String clientEventId;
  final String riderId;
  final String stopId;
  final String routeId;
  final int stopNumber;
  final String customerName;
  final String addressSummary;
  final String productSummary;
  final RiderDeliveryOutcome outcome;
  final String? failureReason;
  final String? failureNote;
  final DateTime deviceRecordedAtUtc;
  final double? latitude;
  final double? longitude;
  final double? accuracyMeters;
  final String? localPhotoPath;
  final String? uploadedProofPhotoPath;
  final Map<String, dynamic> evidenceMetadata;
  final RiderLocalSyncStatus syncStatus;
  final String? serverReconciliationStatus;
  final String? serverDecisionReason;
  final String? serverDeliveryRecordId;
  final DateTime? lastAttemptAtUtc;
  final String? lastErrorMessage;
  final int retryCount;

  bool get needsUploadOrSync =>
      syncStatus == RiderLocalSyncStatus.queued ||
      syncStatus == RiderLocalSyncStatus.failed ||
      syncStatus == RiderLocalSyncStatus.syncing;

  bool get isBlockingNewQueueForStop =>
      syncStatus == RiderLocalSyncStatus.queued ||
      syncStatus == RiderLocalSyncStatus.syncing ||
      syncStatus == RiderLocalSyncStatus.failed ||
      syncStatus == RiderLocalSyncStatus.awaitingReconciliation;

  RiderLocalQueuedEvent copyWith({
    String? uploadedProofPhotoPath,
    RiderLocalSyncStatus? syncStatus,
    String? serverReconciliationStatus,
    String? serverDecisionReason,
    String? serverDeliveryRecordId,
    DateTime? lastAttemptAtUtc,
    String? lastErrorMessage,
    bool clearLastError = false,
    int? retryCount,
  }) {
    return RiderLocalQueuedEvent(
      clientEventId: clientEventId,
      riderId: riderId,
      stopId: stopId,
      routeId: routeId,
      stopNumber: stopNumber,
      customerName: customerName,
      addressSummary: addressSummary,
      productSummary: productSummary,
      outcome: outcome,
      failureReason: failureReason,
      failureNote: failureNote,
      deviceRecordedAtUtc: deviceRecordedAtUtc,
      latitude: latitude,
      longitude: longitude,
      accuracyMeters: accuracyMeters,
      localPhotoPath: localPhotoPath,
      uploadedProofPhotoPath:
          uploadedProofPhotoPath ?? this.uploadedProofPhotoPath,
      evidenceMetadata: evidenceMetadata,
      syncStatus: syncStatus ?? this.syncStatus,
      serverReconciliationStatus:
          serverReconciliationStatus ?? this.serverReconciliationStatus,
      serverDecisionReason: serverDecisionReason ?? this.serverDecisionReason,
      serverDeliveryRecordId:
          serverDeliveryRecordId ?? this.serverDeliveryRecordId,
      lastAttemptAtUtc: lastAttemptAtUtc ?? this.lastAttemptAtUtc,
      lastErrorMessage: clearLastError
          ? null
          : (lastErrorMessage ?? this.lastErrorMessage),
      retryCount: retryCount ?? this.retryCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'client_event_id': clientEventId,
      'rider_id': riderId,
      'stop_id': stopId,
      'route_id': routeId,
      'stop_number': stopNumber,
      'customer_name': customerName,
      'address_summary': addressSummary,
      'product_summary': productSummary,
      'outcome': outcome.apiValue,
      'failure_reason': failureReason,
      'failure_note': failureNote,
      'device_recorded_at': deviceRecordedAtUtc.toUtc().toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'accuracy_meters': accuracyMeters,
      'local_photo_path': localPhotoPath,
      'uploaded_proof_photo_path': uploadedProofPhotoPath,
      'evidence_metadata': evidenceMetadata,
      'sync_status': syncStatus.name,
      'server_reconciliation_status': serverReconciliationStatus,
      'server_decision_reason': serverDecisionReason,
      'server_delivery_record_id': serverDeliveryRecordId,
      'last_attempt_at': lastAttemptAtUtc?.toUtc().toIso8601String(),
      'last_error_message': lastErrorMessage,
      'retry_count': retryCount,
    };
  }

  factory RiderLocalQueuedEvent.fromJson(Map<String, dynamic> json) {
    final rawMeta = json['evidence_metadata'];
    return RiderLocalQueuedEvent(
      clientEventId: json['client_event_id']?.toString() ?? '',
      riderId: json['rider_id']?.toString() ?? '',
      stopId: json['stop_id']?.toString() ?? '',
      routeId: json['route_id']?.toString() ?? '',
      stopNumber: (json['stop_number'] as num?)?.toInt() ?? 0,
      customerName: json['customer_name']?.toString() ?? 'Customer',
      addressSummary: json['address_summary']?.toString() ?? '',
      productSummary: json['product_summary']?.toString() ?? '',
      outcome:
          RiderDeliveryOutcome.tryParse(json['outcome']?.toString()) ??
          RiderDeliveryOutcome.notDelivered,
      failureReason: json['failure_reason']?.toString(),
      failureNote: json['failure_note']?.toString(),
      deviceRecordedAtUtc:
          DateTime.tryParse(json['device_recorded_at']?.toString() ?? '')
              ?.toUtc() ??
          DateTime.now().toUtc(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      accuracyMeters: (json['accuracy_meters'] as num?)?.toDouble(),
      localPhotoPath: json['local_photo_path']?.toString(),
      uploadedProofPhotoPath: json['uploaded_proof_photo_path']?.toString(),
      evidenceMetadata: rawMeta is Map
          ? Map<String, dynamic>.from(rawMeta)
          : const <String, dynamic>{},
      syncStatus: RiderLocalSyncStatus.fromString(
        json['sync_status']?.toString(),
      ),
      serverReconciliationStatus: json['server_reconciliation_status']
          ?.toString(),
      serverDecisionReason: json['server_decision_reason']?.toString(),
      serverDeliveryRecordId: json['server_delivery_record_id']?.toString(),
      lastAttemptAtUtc: DateTime.tryParse(
        json['last_attempt_at']?.toString() ?? '',
      )?.toUtc(),
      lastErrorMessage: json['last_error_message']?.toString(),
      retryCount: (json['retry_count'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Result returned by `/rpc/rider_submit_delivery`.
class RiderSubmitDeliveryResult {
  const RiderSubmitDeliveryResult({
    required this.outcome,
    this.recordId,
    this.recordedAt,
    this.failureReason,
    this.isLockoutRejected = false,
    this.message,
  });

  final RiderDeliveryOutcome outcome;
  final String? recordId;
  final DateTime? recordedAt;
  final String? failureReason;
  final bool isLockoutRejected;
  final String? message;
}

/// Result returned by `/rpc/rider_sync_offline_delivery_event`.
class RiderOfflineSyncResult {
  const RiderOfflineSyncResult({
    required this.reconciliationStatus,
    this.eventId,
    this.deliveryRecordId,
    this.decisionReason,
    this.receivedAt,
    this.isConflictOrLockout = false,
  });

  final String reconciliationStatus;
  final String? eventId;
  final String? deliveryRecordId;
  final String? decisionReason;
  final DateTime? receivedAt;
  final bool isConflictOrLockout;

  bool get isReconciled =>
      deliveryRecordId != null &&
      deliveryRecordId!.trim().isNotEmpty &&
      !isConflictOrLockout;
}

Map<String, dynamic>? _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}
