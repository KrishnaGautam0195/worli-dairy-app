import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';

/// Deterministic integer-paise INR formatter avoiding floating-point precision loss.
class InrFormatter {
  const InrFormatter._();

  static String formatPaise(int paise, {bool alwaysShowDecimals = false}) {
    final isNegative = paise < 0;
    final absPaise = paise.abs();
    final rupees = absPaise ~/ 100;
    final remainderPaise = absPaise % 100;

    final formattedRupees = NumberFormat('#,##0', 'en_IN').format(rupees);
    final sign = isNegative ? '-' : '';
    if (remainderPaise == 0 && !alwaysShowDecimals) {
      return '$sign₹$formattedRupees';
    }
    final decimals = remainderPaise.toString().padLeft(2, '0');
    return '$sign₹$formattedRupees.$decimals';
  }
}

/// Generates RFC 4122 v4 UUID strings without requiring external packages.
class RequestIdGenerator {
  const RequestIdGenerator._();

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

/// Business date and 20:00 IST (`Asia/Kolkata`, UTC+05:30) cutoff calculations.
class IstTimeUtils {
  const IstTimeUtils._();

  static const Duration istOffset = Duration(hours: 5, minutes: 30);

  /// Converts [utcNow] (or `DateTime.now().toUtc()`) into a wall-clock IST DateTime.
  static DateTime nowInIst([DateTime? utcNow]) {
    final utc = (utcNow ?? DateTime.now()).toUtc();
    return utc.add(istOffset);
  }

  /// Date-only calendar date in IST.
  static DateTime todayIst([DateTime? utcNow]) {
    final ist = nowInIst(utcNow);
    return DateTime(ist.year, ist.month, ist.day);
  }

  static bool isAtOrAfterCutoff({
    DateTime? utcNow,
    int cutoffHour = 20,
    int cutoffMinute = 0,
  }) {
    final ist = nowInIst(utcNow);
    final nowMinutes = ist.hour * 60 + ist.minute;
    final cutoffMinutes = cutoffHour * 60 + cutoffMinute;
    return nowMinutes >= cutoffMinutes;
  }

  /// Before 20:00 IST -> tomorrow (`+1` day).
  /// At or after 20:00 IST -> day after tomorrow (`+2` days).
  static DateTime earliestEligibleDate({
    DateTime? utcNow,
    int cutoffHour = 20,
    int cutoffMinute = 0,
  }) {
    final today = todayIst(utcNow);
    final daysAhead =
        isAtOrAfterCutoff(
          utcNow: utcNow,
          cutoffHour: cutoffHour,
          cutoffMinute: cutoffMinute,
        )
        ? 2
        : 1;
    return DateTime(today.year, today.month, today.day + daysAhead);
  }

  static String formatIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime? parseIsoDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final datePart = raw.trim().split('T').first;
    final parsed = DateTime.tryParse(datePart);
    if (parsed == null) return null;
    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  static String formatDisplayDate(DateTime? date, {String fallback = '—'}) {
    if (date == null) return fallback;
    return DateFormat('dd MMM yyyy').format(date);
  }

  static String formatDisplayDateTime(DateTime? dt, {String fallback = '—'}) {
    if (dt == null) return fallback;
    final ist = dt.toUtc().add(istOffset);
    return '${DateFormat('dd MMM yyyy, hh:mm a').format(ist)} IST';
  }

  static String formatCutoffTime({int cutoffHour = 20, int cutoffMinute = 0}) {
    final dt = DateTime(2026, 1, 1, cutoffHour, cutoffMinute);
    return '${DateFormat('h:mm a').format(dt)} IST';
  }

  static String cutoffExplanation({
    DateTime? utcNow,
    int cutoffHour = 20,
    int cutoffMinute = 0,
  }) {
    final cutoffLabel = formatCutoffTime(
      cutoffHour: cutoffHour,
      cutoffMinute: cutoffMinute,
    );
    final earliest = earliestEligibleDate(
      utcNow: utcNow,
      cutoffHour: cutoffHour,
      cutoffMinute: cutoffMinute,
    );
    final passed = isAtOrAfterCutoff(
      utcNow: utcNow,
      cutoffHour: cutoffHour,
      cutoffMinute: cutoffMinute,
    );
    final earliestLabel = formatDisplayDate(earliest);
    if (passed) {
      return 'Daily $cutoffLabel cutoff has passed. Eligible changes now apply no earlier than $earliestLabel (day after tomorrow). Final effective dates are confirmed by the server.';
    }
    return 'Changes made before $cutoffLabel can apply as early as $earliestLabel (tomorrow). Changes at or after $cutoffLabel apply no earlier than the day after tomorrow.';
  }
}

int _asInt(dynamic v, {int fallback = 0}) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v.trim()) ?? fallback;
  return fallback;
}

int? _asNullableInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v.trim());
  return null;
}

double? _asNullableDouble(dynamic v) {
  if (v == null) return null;
  if (v is double) return v;
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v.trim());
  return null;
}

DateTime? _asDateTime(dynamic v) {
  if (v == null) return null;
  if (v is DateTime) return v;
  return DateTime.tryParse(v.toString());
}

String? _asNullableString(dynamic v) {
  if (v == null) return null;
  final s = v.toString().trim();
  return s.isEmpty ? null : s;
}

/// Active product record from `public.products`.
class ConsumerProduct {
  final String id;
  final String productName;
  final String? description;
  final String category;
  final String unit;
  final int pricePaise;
  final String? imageUrl;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ConsumerProduct({
    required this.id,
    required this.productName,
    this.description,
    required this.category,
    required this.unit,
    required this.pricePaise,
    this.imageUrl,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory ConsumerProduct.fromMap(Map<String, dynamic> map) {
    return ConsumerProduct(
      id: map['id']?.toString() ?? '',
      productName: map['product_name']?.toString() ?? 'Dairy Product',
      description: _asNullableString(map['description']),
      category: _asNullableString(map['category']) ?? 'Dairy',
      unit: _asNullableString(map['unit']) ?? '',
      pricePaise: _asInt(map['price_paise']),
      imageUrl: _asNullableString(map['image_url']),
      isActive: map['is_active'] != false,
      createdAt: _asDateTime(map['created_at']),
      updatedAt: _asDateTime(map['updated_at']),
    );
  }

  String get formattedPrice => InrFormatter.formatPaise(pricePaise);

  IconData get categoryIcon {
    final lower = category.toLowerCase();
    if (lower.contains('milk')) return Icons.local_drink_rounded;
    if (lower.contains('curd') || lower.contains('yogurt')) {
      return Icons.rice_bowl_outlined;
    }
    if (lower.contains('paneer')) return Icons.breakfast_dining_outlined;
    if (lower.contains('ghee')) return Icons.emoji_food_beverage_outlined;
    if (lower.contains('butter')) return Icons.bakery_dining_outlined;
    return Icons.storefront_outlined;
  }
}

/// Delivery address record from `public.customer_addresses`.
class ConsumerAddress {
  final String id;
  final String profileId;
  final String recipientName;
  final String phone;
  final String addressLine;
  final String? landmark;
  final String city;
  final String state;
  final String postalCode;
  final double? latitude;
  final double? longitude;
  final String? deliveryInstructions;
  final bool isDefault;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ConsumerAddress({
    required this.id,
    required this.profileId,
    required this.recipientName,
    required this.phone,
    required this.addressLine,
    this.landmark,
    required this.city,
    required this.state,
    required this.postalCode,
    this.latitude,
    this.longitude,
    this.deliveryInstructions,
    required this.isDefault,
    this.createdAt,
    this.updatedAt,
  });

  factory ConsumerAddress.fromMap(Map<String, dynamic> map) {
    return ConsumerAddress(
      id: map['id']?.toString() ?? '',
      profileId: map['profile_id']?.toString() ?? '',
      recipientName: map['recipient_name']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      addressLine: map['address_line']?.toString() ?? '',
      landmark: _asNullableString(map['landmark']),
      city: map['city']?.toString() ?? '',
      state: map['state']?.toString() ?? '',
      postalCode: map['postal_code']?.toString() ?? '',
      latitude: _asNullableDouble(map['latitude']),
      longitude: _asNullableDouble(map['longitude']),
      deliveryInstructions: _asNullableString(map['delivery_instructions']),
      isDefault: map['is_default'] == true,
      createdAt: _asDateTime(map['created_at']),
      updatedAt: _asDateTime(map['updated_at']),
    );
  }

  String get formattedSingleLine {
    final parts = [
      addressLine,
      if (landmark != null && landmark!.isNotEmpty) landmark!,
      '$city, $state - $postalCode',
    ];
    return parts.where((p) => p.trim().isNotEmpty).join(', ');
  }
}

/// Form input payload + client validation for `customer_addresses` CRUD.
class ConsumerAddressInput {
  final String recipientName;
  final String phone;
  final String addressLine;
  final String? landmark;
  final String city;
  final String state;
  final String postalCode;
  final String? deliveryInstructions;
  final bool isDefault;

  const ConsumerAddressInput({
    required this.recipientName,
    required this.phone,
    required this.addressLine,
    this.landmark,
    required this.city,
    required this.state,
    required this.postalCode,
    this.deliveryInstructions,
    this.isDefault = false,
  });

  static final RegExp _postalCodeRegex = RegExp(r'^\d{6}$');
  static final RegExp _phoneDigitsRegex = RegExp(r'^\+?[0-9]{10,15}$');

  static String? validatePostalCode(String raw) {
    final trimmed = raw.trim();
    if (!_postalCodeRegex.hasMatch(trimmed)) {
      return 'Enter a valid 6-digit postal code.';
    }
    return null;
  }

  static String? validatePhone(String raw) {
    final cleaned = raw.trim().replaceAll(RegExp(r'[\s\-()]'), '');
    if (cleaned.isEmpty) return 'Please enter contact phone number.';
    if (!_phoneDigitsRegex.hasMatch(cleaned)) {
      return 'Enter a valid mobile number (10 digits or E.164).';
    }
    return null;
  }

  Map<String, String> validateFields() {
    final errors = <String, String>{};
    if (recipientName.trim().isEmpty) {
      errors['recipientName'] = 'Please enter recipient name.';
    }
    final phoneErr = validatePhone(phone);
    if (phoneErr != null) {
      errors['phone'] = phoneErr;
    }
    if (addressLine.trim().isEmpty) {
      errors['addressLine'] = 'Please enter address line.';
    }
    if (city.trim().isEmpty) {
      errors['city'] = 'Please enter city.';
    }
    if (state.trim().isEmpty) {
      errors['state'] = 'Please enter state.';
    }
    final postalErr = validatePostalCode(postalCode);
    if (postalErr != null) {
      errors['postalCode'] = postalErr;
    }
    return errors;
  }

  Map<String, dynamic> toInsertMap(String profileId) {
    return {
      'profile_id': profileId,
      'recipient_name': recipientName.trim(),
      'phone': phone.trim(),
      'address_line': addressLine.trim(),
      'landmark': _asNullableString(landmark),
      'city': city.trim(),
      'state': state.trim(),
      'postal_code': postalCode.trim(),
      'delivery_instructions': _asNullableString(deliveryInstructions),
      'is_default': isDefault,
    };
  }

  Map<String, dynamic> toUpdateMap() {
    return {
      'recipient_name': recipientName.trim(),
      'phone': phone.trim(),
      'address_line': addressLine.trim(),
      'landmark': _asNullableString(landmark),
      'city': city.trim(),
      'state': state.trim(),
      'postal_code': postalCode.trim(),
      'delivery_instructions': _asNullableString(deliveryInstructions),
      'is_default': isDefault,
    };
  }
}

enum SubscriptionPlanFrequency { daily, alternateDays, selectedWeekdays }

extension SubscriptionPlanFrequencyX on SubscriptionPlanFrequency {
  String get rpcValue {
    switch (this) {
      case SubscriptionPlanFrequency.daily:
        return 'daily';
      case SubscriptionPlanFrequency.alternateDays:
        return 'alternate_days';
      case SubscriptionPlanFrequency.selectedWeekdays:
        return 'selected_weekdays';
    }
  }

  String get label {
    switch (this) {
      case SubscriptionPlanFrequency.daily:
        return 'Daily';
      case SubscriptionPlanFrequency.alternateDays:
        return 'Alternate Days';
      case SubscriptionPlanFrequency.selectedWeekdays:
        return 'Selected Weekdays';
    }
  }

  static SubscriptionPlanFrequency fromRaw(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'alternate_days':
        return SubscriptionPlanFrequency.alternateDays;
      case 'selected_weekdays':
        return SubscriptionPlanFrequency.selectedWeekdays;
      case 'daily':
      default:
        return SubscriptionPlanFrequency.daily;
    }
  }
}

enum SubscriptionRecordStatus { active, paused, cancelled, completed }

extension SubscriptionRecordStatusX on SubscriptionRecordStatus {
  String get label {
    switch (this) {
      case SubscriptionRecordStatus.active:
        return 'Active';
      case SubscriptionRecordStatus.paused:
        return 'Paused';
      case SubscriptionRecordStatus.cancelled:
        return 'Cancelled';
      case SubscriptionRecordStatus.completed:
        return 'Completed';
    }
  }

  Color get color {
    switch (this) {
      case SubscriptionRecordStatus.active:
        return AppColors.delivered;
      case SubscriptionRecordStatus.paused:
        return AppColors.warning;
      case SubscriptionRecordStatus.cancelled:
        return AppColors.error;
      case SubscriptionRecordStatus.completed:
        return AppColors.info;
    }
  }

  static SubscriptionRecordStatus fromRaw(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'paused':
        return SubscriptionRecordStatus.paused;
      case 'cancelled':
        return SubscriptionRecordStatus.cancelled;
      case 'completed':
        return SubscriptionRecordStatus.completed;
      case 'active':
      default:
        return SubscriptionRecordStatus.active;
    }
  }
}

/// Subscription record from `public.subscriptions` with joined metadata.
class ConsumerSubscription {
  final String id;
  final String consumerId;
  final String productId;
  final String deliveryAddressId;
  final int quantity;
  final DateTime? startDate;
  final SubscriptionPlanFrequency frequency;
  final SubscriptionRecordStatus status;
  final DateTime? pausedUntil;
  final DateTime? cancelledEffectiveDate;
  final List<int> selectedWeekdays;
  final String productName;
  final String productUnit;
  final int productPricePaise;
  final String? addressSummary;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ConsumerSubscription({
    required this.id,
    required this.consumerId,
    required this.productId,
    required this.deliveryAddressId,
    required this.quantity,
    this.startDate,
    required this.frequency,
    required this.status,
    this.pausedUntil,
    this.cancelledEffectiveDate,
    this.selectedWeekdays = const [],
    required this.productName,
    required this.productUnit,
    this.productPricePaise = 0,
    this.addressSummary,
    this.createdAt,
    this.updatedAt,
  });

  static const Map<int, String> weekdayLabels = {
    1: 'Mon',
    2: 'Tue',
    3: 'Wed',
    4: 'Thu',
    5: 'Fri',
    6: 'Sat',
    7: 'Sun',
  };

  List<String> get weekdayNames =>
      selectedWeekdays.map((d) => weekdayLabels[d] ?? 'Day $d').toList();

  factory ConsumerSubscription.fromMap(Map<String, dynamic> map) {
    final prod = map['products'];
    final addr = map['customer_addresses'];
    final rawWeekdays = map['subscription_weekdays'];

    final weekdays = <int>[];
    if (rawWeekdays is List) {
      for (final item in rawWeekdays) {
        if (item is Map && item['weekday'] != null) {
          final w = _asNullableInt(item['weekday']);
          if (w != null) weekdays.add(w);
        } else if (item != null) {
          final w = _asNullableInt(item);
          if (w != null) weekdays.add(w);
        }
      }
      weekdays.sort();
    }

    String? addressText;
    if (addr is Map) {
      final line = addr['address_line']?.toString() ?? '';
      final city = addr['city']?.toString() ?? '';
      final postal = addr['postal_code']?.toString() ?? '';
      addressText = [
        line,
        city,
        postal,
      ].where((s) => s.trim().isNotEmpty).join(', ');
    }

    return ConsumerSubscription(
      id: map['id']?.toString() ?? '',
      consumerId: map['consumer_id']?.toString() ?? '',
      productId: map['product_id']?.toString() ?? '',
      deliveryAddressId: map['delivery_address_id']?.toString() ?? '',
      quantity: _asInt(map['quantity'], fallback: 1),
      startDate: IstTimeUtils.parseIsoDate(map['start_date']?.toString()),
      frequency: SubscriptionPlanFrequencyX.fromRaw(
        map['frequency']?.toString(),
      ),
      status: SubscriptionRecordStatusX.fromRaw(map['status']?.toString()),
      pausedUntil: IstTimeUtils.parseIsoDate(map['paused_until']?.toString()),
      cancelledEffectiveDate: IstTimeUtils.parseIsoDate(
        map['cancelled_effective_date']?.toString(),
      ),
      selectedWeekdays: weekdays,
      productName:
          (prod is Map ? _asNullableString(prod['product_name']) : null) ??
          _asNullableString(map['product_name']) ??
          'Dairy Subscription',
      productUnit:
          (prod is Map ? _asNullableString(prod['unit']) : null) ??
          _asNullableString(map['unit']) ??
          '',
      productPricePaise: prod is Map
          ? _asInt(prod['price_paise'])
          : _asInt(map['price_paise']),
      addressSummary: addressText,
      createdAt: _asDateTime(map['created_at']),
      updatedAt: _asDateTime(map['updated_at']),
    );
  }
}

/// Response from subscription creation/mutation RPCs returning an effective date.
class SubscriptionRpcResult {
  final String? subscriptionId;
  final DateTime? effectiveDate;
  final String? message;
  final Map<String, dynamic> raw;

  const SubscriptionRpcResult({
    this.subscriptionId,
    this.effectiveDate,
    this.message,
    this.raw = const {},
  });

  factory SubscriptionRpcResult.fromDynamic(dynamic data) {
    final map = data is Map<String, dynamic>
        ? data
        : (data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{});
    final nestedSub = map['subscription'];
    final subMap = nestedSub is Map
        ? Map<String, dynamic>.from(nestedSub)
        : map;

    final rawEffective =
        map['effective_date'] ??
        subMap['effective_date'] ??
        subMap['resumed_effective_date'] ??
        subMap['cancelled_effective_date'] ??
        map['delivery_date'] ??
        subMap['start_date'];

    return SubscriptionRpcResult(
      subscriptionId:
          _asNullableString(map['subscription_id']) ??
          _asNullableString(subMap['id']),
      effectiveDate: IstTimeUtils.parseIsoDate(rawEffective?.toString()),
      message: _asNullableString(map['message']),
      raw: map,
    );
  }
}

/// Order fulfillment state from `public.daily_orders.status`.
enum OrderFulfillmentStatus { placed, delivered, cancelled }

extension OrderFulfillmentStatusX on OrderFulfillmentStatus {
  String get label {
    switch (this) {
      case OrderFulfillmentStatus.placed:
        return 'Placed';
      case OrderFulfillmentStatus.delivered:
        return 'Delivered';
      case OrderFulfillmentStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color get color {
    switch (this) {
      case OrderFulfillmentStatus.placed:
        return AppColors.info;
      case OrderFulfillmentStatus.delivered:
        return AppColors.delivered;
      case OrderFulfillmentStatus.cancelled:
        return AppColors.error;
    }
  }

  IconData get icon {
    switch (this) {
      case OrderFulfillmentStatus.placed:
        return Icons.schedule_rounded;
      case OrderFulfillmentStatus.delivered:
        return Icons.check_circle_outline_rounded;
      case OrderFulfillmentStatus.cancelled:
        return Icons.cancel_outlined;
    }
  }

  static OrderFulfillmentStatus fromRaw(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'delivered':
        return OrderFulfillmentStatus.delivered;
      case 'cancelled':
        return OrderFulfillmentStatus.cancelled;
      case 'placed':
      default:
        return OrderFulfillmentStatus.placed;
    }
  }
}

/// Payment status from `public.daily_orders.payment_status` kept strictly
/// separate from fulfillment status.
enum OrderPaymentStatus { pending, paid, cancelled, notRequired, legacy }

extension OrderPaymentStatusX on OrderPaymentStatus {
  String get label {
    switch (this) {
      case OrderPaymentStatus.pending:
        return 'Payment Pending';
      case OrderPaymentStatus.paid:
        return 'Paid';
      case OrderPaymentStatus.cancelled:
        return 'Payment Cancelled';
      case OrderPaymentStatus.notRequired:
        return 'No Payment Required';
      case OrderPaymentStatus.legacy:
        return 'Legacy Order';
    }
  }

  String get explanation {
    switch (this) {
      case OrderPaymentStatus.pending:
        return 'Order recorded as Payment Pending. New orders do not debit your wallet automatically.';
      case OrderPaymentStatus.paid:
        return 'Order payment settled.';
      case OrderPaymentStatus.cancelled:
        return 'Payment obligation cancelled.';
      case OrderPaymentStatus.notRequired:
        return 'Zero payable after offer — no payment is required for this order.';
      case OrderPaymentStatus.legacy:
        return 'Legacy order record — payment status requires separate settlement history and is not marked paid or unpaid here.';
    }
  }

  Color get color {
    switch (this) {
      case OrderPaymentStatus.pending:
        return AppColors.warning;
      case OrderPaymentStatus.paid:
        return AppColors.delivered;
      case OrderPaymentStatus.cancelled:
        return AppColors.error;
      case OrderPaymentStatus.notRequired:
        return AppColors.info;
      case OrderPaymentStatus.legacy:
        return AppColors.textSecondary;
    }
  }

  static OrderPaymentStatus fromRaw(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'pending':
        return OrderPaymentStatus.pending;
      case 'paid':
        return OrderPaymentStatus.paid;
      case 'cancelled':
        return OrderPaymentStatus.cancelled;
      case 'not_required':
        return OrderPaymentStatus.notRequired;
      case 'legacy':
      default:
        return OrderPaymentStatus.legacy;
    }
  }
}

/// Order record from `public.daily_orders`.
class ConsumerOrder {
  final String id;
  final String consumerId;
  final String productId;
  final String productName;
  final String productUnit;
  final String deliveryAddressId;
  final String? sourceSubscriptionId;
  final String source;
  final String? clientRequestId;
  final DateTime? deliveryDate;
  final int quantity;
  final int unitPricePaise;
  final int totalAmountPaise;
  final int amountDuePaise;
  final OrderFulfillmentStatus fulfillmentStatus;
  final OrderPaymentStatus paymentStatus;
  final String? deliveryAddressSummary;
  final DateTime? createdAt;

  const ConsumerOrder({
    required this.id,
    required this.consumerId,
    required this.productId,
    required this.productName,
    required this.productUnit,
    required this.deliveryAddressId,
    this.sourceSubscriptionId,
    required this.source,
    this.clientRequestId,
    this.deliveryDate,
    required this.quantity,
    required this.unitPricePaise,
    required this.totalAmountPaise,
    required this.amountDuePaise,
    required this.fulfillmentStatus,
    required this.paymentStatus,
    this.deliveryAddressSummary,
    this.createdAt,
  });

  bool get isUpcoming {
    if (fulfillmentStatus != OrderFulfillmentStatus.placed) return false;
    final date = deliveryDate;
    if (date == null) return true;
    final today = IstTimeUtils.todayIst();
    return !date.isBefore(today);
  }

  String get sourceLabel =>
      source.toLowerCase() == 'addon' ? 'One-Time Add-on' : 'Subscription';

  factory ConsumerOrder.fromMap(Map<String, dynamic> map) {
    final prod = map['products'];
    final snap = map['delivery_address_snapshot'];
    String? addressText;
    if (snap is Map) {
      final line = snap['address_line']?.toString() ?? '';
      final city = snap['city']?.toString() ?? '';
      final postal = snap['postal_code']?.toString() ?? '';
      addressText = [
        line,
        city,
        postal,
      ].where((s) => s.trim().isNotEmpty).join(', ');
    }

    return ConsumerOrder(
      id: map['id']?.toString() ?? map['order_id']?.toString() ?? '',
      consumerId: map['consumer_id']?.toString() ?? '',
      productId: map['product_id']?.toString() ?? '',
      productName:
          (prod is Map ? _asNullableString(prod['product_name']) : null) ??
          _asNullableString(map['product_name']) ??
          'Dairy Order',
      productUnit:
          (prod is Map ? _asNullableString(prod['unit']) : null) ??
          _asNullableString(map['unit']) ??
          '',
      deliveryAddressId: map['delivery_address_id']?.toString() ?? '',
      sourceSubscriptionId: _asNullableString(map['source_subscription_id']),
      source: _asNullableString(map['source']) ?? 'subscription',
      clientRequestId: _asNullableString(map['client_request_id']),
      deliveryDate: IstTimeUtils.parseIsoDate(map['delivery_date']?.toString()),
      quantity: _asInt(map['quantity'], fallback: 1),
      unitPricePaise: _asInt(map['unit_price_paise']),
      totalAmountPaise: _asInt(map['total_amount_paise']),
      amountDuePaise: _asInt(map['amount_due_paise']),
      fulfillmentStatus: OrderFulfillmentStatusX.fromRaw(
        map['status']?.toString(),
      ),
      paymentStatus: OrderPaymentStatusX.fromRaw(
        map['payment_status']?.toString(),
      ),
      deliveryAddressSummary: addressText,
      createdAt: _asDateTime(map['created_at']),
    );
  }
}

/// Response from `create_addon_order` or `create_addon_order_with_offer`.
///
/// Explicitly handles nullable `wallet_transaction` (`null` for new unpaid/zero-payable orders).
class AddonOrderResult {
  final String orderId;
  final String productName;
  final String unit;
  final int quantity;
  final DateTime? deliveryDate;
  final int totalAmountPaise;
  final int amountDuePaise;
  final OrderPaymentStatus paymentStatus;
  final OrderFulfillmentStatus fulfillmentStatus;
  final Map<String, dynamic>? walletTransaction;
  final Map<String, dynamic>? offerRedemption;
  final String? message;

  const AddonOrderResult({
    required this.orderId,
    required this.productName,
    required this.unit,
    required this.quantity,
    this.deliveryDate,
    required this.totalAmountPaise,
    required this.amountDuePaise,
    required this.paymentStatus,
    required this.fulfillmentStatus,
    this.walletTransaction,
    this.offerRedemption,
    this.message,
  });

  factory AddonOrderResult.fromDynamic(
    dynamic data, {
    required String fallbackProductName,
    required String fallbackUnit,
    required int fallbackQuantity,
    required DateTime fallbackDeliveryDate,
  }) {
    final root = data is Map<String, dynamic>
        ? data
        : (data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{});

    final orderRaw = root['order'] ?? root['daily_order'];
    final orderMap = orderRaw is Map
        ? Map<String, dynamic>.from(orderRaw)
        : root;

    final rawWalletTx = root['wallet_transaction'];
    final walletTx = rawWalletTx is Map
        ? Map<String, dynamic>.from(rawWalletTx)
        : null;

    final rawRedemption = root['offer_redemption'];
    final redemption = rawRedemption is Map
        ? Map<String, dynamic>.from(rawRedemption)
        : null;

    final totalPaise = _asInt(
      orderMap['total_amount_paise'] ?? root['final_payable_paise'],
    );
    final rawDue = _asNullableInt(
      orderMap['amount_due_paise'] ?? root['amount_due_paise'],
    );
    final paymentStatus = OrderPaymentStatusX.fromRaw(
      (orderMap['payment_status'] ?? root['payment_status'])?.toString(),
    );

    final effectiveDue =
        rawDue ??
        (paymentStatus == OrderPaymentStatus.notRequired ? 0 : totalPaise);

    return AddonOrderResult(
      orderId:
          _asNullableString(orderMap['id']) ??
          _asNullableString(orderMap['order_id']) ??
          _asNullableString(root['order_id']) ??
          '',
      productName:
          _asNullableString(orderMap['product_name']) ?? fallbackProductName,
      unit: _asNullableString(orderMap['unit']) ?? fallbackUnit,
      quantity: _asInt(orderMap['quantity'], fallback: fallbackQuantity),
      deliveryDate:
          IstTimeUtils.parseIsoDate(orderMap['delivery_date']?.toString()) ??
          fallbackDeliveryDate,
      totalAmountPaise: totalPaise,
      amountDuePaise: effectiveDue,
      paymentStatus: paymentStatus,
      fulfillmentStatus: OrderFulfillmentStatusX.fromRaw(
        orderMap['status']?.toString(),
      ),
      walletTransaction: walletTx,
      offerRedemption: redemption,
      message: _asNullableString(root['message']),
    );
  }
}

/// Transaction item from `public.wallet_transactions` / `get_consumer_wallet_overview`.
class WalletTransactionRecord {
  final String id;
  final String transactionType;
  final int amountPaise;
  final int balanceAfterPaise;
  final String reason;
  final String? referenceType;
  final String? referenceId;
  final DateTime? createdAt;

  const WalletTransactionRecord({
    required this.id,
    required this.transactionType,
    required this.amountPaise,
    required this.balanceAfterPaise,
    required this.reason,
    this.referenceType,
    this.referenceId,
    this.createdAt,
  });

  bool get isCredit {
    final lower = transactionType.toLowerCase();
    if (lower.contains('debit') || lower.contains('deduction')) return false;
    if (lower.contains('credit') ||
        lower.contains('recharge') ||
        lower.contains('refund') ||
        lower.contains('bonus')) {
      return true;
    }
    return amountPaise >= 0;
  }

  String get displayType {
    final lower = transactionType.toLowerCase();
    if (lower == 'delivery_deduction') return 'Delivery deduction';
    if (lower == 'wallet_recharge' || lower == 'recharge') {
      return 'Wallet recharge';
    }
    if (lower == 'offer_credit') return 'Offer credit';
    if (lower == 'admin_credit' || lower == 'manual_credit') {
      return 'Manual credit';
    }
    if (lower == 'admin_debit' || lower == 'manual_debit') {
      return 'Manual debit';
    }
    return transactionType.replaceAll('_', ' ');
  }

  factory WalletTransactionRecord.fromMap(Map<String, dynamic> map) {
    return WalletTransactionRecord(
      id: map['id']?.toString() ?? '',
      transactionType: map['transaction_type']?.toString() ?? 'transaction',
      amountPaise: _asInt(map['amount_paise']),
      balanceAfterPaise: _asInt(map['balance_after_paise']),
      reason: _asNullableString(map['reason']) ?? 'Wallet transaction',
      referenceType: _asNullableString(map['reference_type']),
      referenceId: _asNullableString(map['reference_id']),
      createdAt: _asDateTime(map['created_at']),
    );
  }
}

/// Overview returned by `get_consumer_wallet_overview` and `get_wallet_balance`.
class WalletOverview {
  final int balancePaise;
  final List<WalletTransactionRecord> transactions;
  final bool hasMore;

  const WalletOverview({
    required this.balancePaise,
    this.transactions = const [],
    this.hasMore = false,
  });

  static const WalletOverview empty = WalletOverview(balancePaise: 0);

  factory WalletOverview.fromDynamic(dynamic data) {
    if (data == null) return empty;
    if (data is List) {
      if (data.isEmpty) return empty;
      return WalletOverview.fromDynamic(data.first);
    }
    if (data is num) {
      return WalletOverview(balancePaise: data.toInt());
    }
    if (data is! Map) return empty;

    final map = Map<String, dynamic>.from(data);
    final walletSub = map['wallet'];
    final balance = _asInt(
      map['balance_paise'] ??
          (walletSub is Map ? walletSub['balance_paise'] : null),
    );
    final rawList = map['transactions'] ?? map['items'] ?? const [];
    final txs = <WalletTransactionRecord>[];
    if (rawList is List) {
      for (final entry in rawList) {
        if (entry is Map) {
          txs.add(
            WalletTransactionRecord.fromMap(Map<String, dynamic>.from(entry)),
          );
        }
      }
    }
    return WalletOverview(
      balancePaise: balance,
      transactions: txs,
      hasMore: map['has_more'] == true,
    );
  }
}

/// Available offer returned by `list_consumer_available_offers`.
class ConsumerOffer {
  final String id;
  final String name;
  final String? description;
  final String offerType;
  final int? fixedDiscountPaise;
  final int? percentageBasisPoints;
  final int? maximumDiscountPaise;
  final int minimumOrderPaise;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final bool isEligible;
  final String? eligibilityMessage;
  final int? remainingUsesForConsumer;

  const ConsumerOffer({
    required this.id,
    required this.name,
    this.description,
    required this.offerType,
    this.fixedDiscountPaise,
    this.percentageBasisPoints,
    this.maximumDiscountPaise,
    this.minimumOrderPaise = 0,
    this.startsAt,
    this.endsAt,
    this.isEligible = true,
    this.eligibilityMessage,
    this.remainingUsesForConsumer,
  });

  String get benefitSummary {
    if (fixedDiscountPaise != null && fixedDiscountPaise! > 0) {
      return 'Save ${InrFormatter.formatPaise(fixedDiscountPaise!)}';
    }
    if (percentageBasisPoints != null && percentageBasisPoints! > 0) {
      final pct = percentageBasisPoints! / 100;
      final pctText = pct == pct.roundToDouble()
          ? '${pct.toInt()}%'
          : '${pct.toStringAsFixed(1)}%';
      if (maximumDiscountPaise != null && maximumDiscountPaise! > 0) {
        return '$pctText off (up to ${InrFormatter.formatPaise(maximumDiscountPaise!)})';
      }
      return '$pctText off';
    }
    return offerType.replaceAll('_', ' ');
  }

  factory ConsumerOffer.fromMap(Map<String, dynamic> map) {
    return ConsumerOffer(
      id:
          _asNullableString(map['offer_id']) ??
          _asNullableString(map['id']) ??
          '',
      name:
          _asNullableString(map['name']) ??
          _asNullableString(map['offer_name']) ??
          'Dairy Offer',
      description: _asNullableString(map['description']),
      offerType: _asNullableString(map['offer_type']) ?? 'offer',
      fixedDiscountPaise: _asNullableInt(map['fixed_discount_paise']),
      percentageBasisPoints: _asNullableInt(map['percentage_basis_points']),
      maximumDiscountPaise: _asNullableInt(map['maximum_discount_paise']),
      minimumOrderPaise: _asInt(map['minimum_order_paise']),
      startsAt: _asDateTime(map['starts_at']),
      endsAt: _asDateTime(map['ends_at']),
      isEligible: map['is_eligible'] != false && map['eligible'] != false,
      eligibilityMessage:
          _asNullableString(map['eligibility_reason']) ??
          _asNullableString(map['ineligibility_reason']) ??
          _asNullableString(map['eligibility_message']),
      remainingUsesForConsumer: _asNullableInt(
        map['remaining_uses_for_consumer'] ??
            map['remaining_per_consumer_uses'],
      ),
    );
  }
}

/// Authoritative server-calculated offer preview from `preview_consumer_offer`.
class OfferPreviewResult {
  final String offerId;
  final String offerName;
  final int grossAmountPaise;
  final int discountAmountPaise;
  final int finalPayablePaise;
  final bool isEligible;
  final String? reason;

  const OfferPreviewResult({
    required this.offerId,
    required this.offerName,
    required this.grossAmountPaise,
    required this.discountAmountPaise,
    required this.finalPayablePaise,
    this.isEligible = true,
    this.reason,
  });

  factory OfferPreviewResult.fromDynamic(
    dynamic data, {
    required String fallbackOfferId,
    required String fallbackOfferName,
  }) {
    final map = data is Map<String, dynamic>
        ? data
        : (data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{});

    final gross = _asInt(
      map['gross_order_amount_paise'] ?? map['gross_amount_paise'],
    );
    final discount = _asInt(map['discount_amount_paise']);
    final finalPayable = _asInt(
      map['final_payable_paise'] ?? map['payable_amount_paise'],
      fallback: (gross - discount).clamp(0, gross),
    );
    final eligible = map['is_eligible'] != false && map['eligible'] != false;

    return OfferPreviewResult(
      offerId: _asNullableString(map['offer_id']) ?? fallbackOfferId,
      offerName:
          _asNullableString(map['offer_name']) ??
          _asNullableString(map['name']) ??
          fallbackOfferName,
      grossAmountPaise: gross,
      discountAmountPaise: discount,
      finalPayablePaise: finalPayable,
      isEligible: eligible,
      reason:
          _asNullableString(map['ineligibility_reason']) ??
          _asNullableString(map['reason']) ??
          _asNullableString(map['message']),
    );
  }
}

/// Redeemed offer history row from `get_consumer_offer_redemption_history`.
class OfferRedemptionRecord {
  final String id;
  final String offerId;
  final String offerNameSnapshot;
  final String dailyOrderId;
  final int grossOrderAmountPaise;
  final int discountAmountPaise;
  final int finalPayablePaise;
  final DateTime? redeemedAt;

  const OfferRedemptionRecord({
    required this.id,
    required this.offerId,
    required this.offerNameSnapshot,
    required this.dailyOrderId,
    required this.grossOrderAmountPaise,
    required this.discountAmountPaise,
    required this.finalPayablePaise,
    this.redeemedAt,
  });

  factory OfferRedemptionRecord.fromMap(Map<String, dynamic> map) {
    return OfferRedemptionRecord(
      id: map['id']?.toString() ?? '',
      offerId: map['offer_id']?.toString() ?? '',
      offerNameSnapshot:
          _asNullableString(map['offer_name_snapshot']) ?? 'Offer Redemption',
      dailyOrderId: map['daily_order_id']?.toString() ?? '',
      grossOrderAmountPaise: _asInt(map['gross_order_amount_paise']),
      discountAmountPaise: _asInt(map['discount_amount_paise']),
      finalPayablePaise: _asInt(map['final_payable_paise']),
      redeemedAt: _asDateTime(map['redeemed_at']),
    );
  }
}

/// Streak milestone returned by `get_consumer_streak_reward_overview`.
class StreakMilestoneRecord {
  final String? id;
  final int milestoneDays;
  final String rewardType;
  final int? rewardAmountPaise;
  final String rewardStatus;
  final DateTime? awardedAt;

  const StreakMilestoneRecord({
    this.id,
    required this.milestoneDays,
    required this.rewardType,
    this.rewardAmountPaise,
    required this.rewardStatus,
    this.awardedAt,
  });

  /// Free add-on milestone rewards are not supported on the backend in this phase.
  bool get isSupportedRewardType => rewardType.toLowerCase() != 'free_addon';

  String get displayReward {
    if (rewardAmountPaise != null && rewardAmountPaise! > 0) {
      return '${InrFormatter.formatPaise(rewardAmountPaise!)} wallet credit';
    }
    return rewardType.replaceAll('_', ' ');
  }

  factory StreakMilestoneRecord.fromMap(Map<String, dynamic> map) {
    return StreakMilestoneRecord(
      id: _asNullableString(map['id']),
      milestoneDays: _asInt(map['milestone_days']),
      rewardType:
          _asNullableString(map['reward_type_snapshot']) ??
          _asNullableString(map['reward_type']) ??
          'wallet_credit',
      rewardAmountPaise: _asNullableInt(
        map['reward_amount_paise_snapshot'] ?? map['wallet_amount_paise'],
      ),
      rewardStatus: _asNullableString(map['reward_status']) ?? 'locked',
      awardedAt: _asDateTime(map['awarded_at']),
    );
  }
}

/// Aggregated streak + reward overview returned by
/// `get_consumer_delivery_streak` and `get_consumer_streak_reward_overview`.
class DeliveryStreakOverview {
  final int? currentStreakDays;
  final int? longestStreakDays;
  final DateTime? lastDeliveredDate;
  final String? pauseBehaviorNote;
  final List<StreakMilestoneRecord> milestones;

  const DeliveryStreakOverview({
    this.currentStreakDays,
    this.longestStreakDays,
    this.lastDeliveredDate,
    this.pauseBehaviorNote,
    this.milestones = const [],
  });

  bool get hasStreakData => currentStreakDays != null;

  static const DeliveryStreakOverview empty = DeliveryStreakOverview();

  factory DeliveryStreakOverview.fromDynamic({
    dynamic streakData,
    dynamic rewardOverviewData,
  }) {
    final sMap = _unwrapMap(streakData);
    final rMap = _unwrapMap(rewardOverviewData);

    final currentDays = _asNullableInt(
      sMap['current_streak_days'] ??
          sMap['current_streak'] ??
          rMap['current_streak_days'] ??
          rMap['current_streak'],
    );
    final longestDays = _asNullableInt(
      sMap['longest_streak_days'] ??
          sMap['longest_streak'] ??
          rMap['longest_streak_days'],
    );
    final lastDate = IstTimeUtils.parseIsoDate(
      (sMap['last_delivered_date'] ??
              sMap['last_delivery_date'] ??
              rMap['last_delivered_date'])
          ?.toString(),
    );
    final pauseNote = _asNullableString(
      sMap['pause_behavior_note'] ??
          sMap['vacation_pause_note'] ??
          rMap['pause_behavior_note'],
    );

    final milestones = <StreakMilestoneRecord>[];
    final rawMilestones =
        rMap['milestones'] ??
        rMap['rewards'] ??
        rMap['awarded_rewards'] ??
        rMap['definitions'] ??
        (rewardOverviewData is List ? rewardOverviewData : null);
    if (rawMilestones is List) {
      for (final item in rawMilestones) {
        if (item is Map) {
          final parsed = StreakMilestoneRecord.fromMap(
            Map<String, dynamic>.from(item),
          );
          if (parsed.isSupportedRewardType) {
            milestones.add(parsed);
          }
        }
      }
      milestones.sort((a, b) => a.milestoneDays.compareTo(b.milestoneDays));
    }

    return DeliveryStreakOverview(
      currentStreakDays: currentDays,
      longestStreakDays: longestDays,
      lastDeliveredDate: lastDate,
      pauseBehaviorNote: pauseNote,
      milestones: milestones,
    );
  }

  static Map<String, dynamic> _unwrapMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data is List && data.isNotEmpty && data.first is Map) {
      return Map<String, dynamic>.from(data.first as Map);
    }
    return const {};
  }
}

/// Cutoff settings row from `public.application_settings`.
class BusinessCutoffSettings {
  final int cutoffHour;
  final int cutoffMinute;
  final String timezone;

  const BusinessCutoffSettings({
    this.cutoffHour = 20,
    this.cutoffMinute = 0,
    this.timezone = 'Asia/Kolkata',
  });

  factory BusinessCutoffSettings.fromMap(Map<String, dynamic> map) {
    final rawTime = map['order_cutoff_time']?.toString().trim() ?? '20:00:00';
    final parts = rawTime.split(':');
    final hour = parts.isNotEmpty ? (int.tryParse(parts[0]) ?? 20) : 20;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return BusinessCutoffSettings(
      cutoffHour: hour,
      cutoffMinute: minute,
      timezone: _asNullableString(map['business_timezone']) ?? 'Asia/Kolkata',
    );
  }
}
