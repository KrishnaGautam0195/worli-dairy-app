import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';

/// Formats a DateTime cleanly as `DD MMM YYYY` without external packages.
String formatOfferDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final day = date.day.toString().padLeft(2, '0');
  final month = months[date.month - 1];
  return '$day $month ${date.year}';
}

/// Formats INR currency cleanly without unnecessary `.00`.
String formatOfferInr(double amount) {
  if (amount == amount.roundToDouble()) {
    return '₹${amount.toInt()}';
  }
  return '₹${amount.toStringAsFixed(2)}';
}

/// Supported Offer categories in Admin Offers Management.
enum AdminOfferType {
  percentageDiscount(
    'Percentage Discount',
    valueLabel: 'Discount Percentage (%) *',
    valueHint: 'e.g., 10',
  ),
  fixedAmountDiscount(
    'Fixed Amount Discount',
    valueLabel: 'Discount Amount (INR) *',
    valueHint: 'e.g., 50',
  ),
  bonusWalletCredit(
    'Bonus Wallet Credit on Recharge',
    valueLabel: 'Bonus Credit (INR) *',
    valueHint: 'e.g., 100',
  ),
  freeProductAddon(
    'Free Product / Free Add-on',
    valueLabel: 'Estimated Add-on Value (INR) *',
    valueHint: 'e.g., 40',
  );

  const AdminOfferType(
    this.label, {
    required this.valueLabel,
    required this.valueHint,
  });

  final String label;
  final String valueLabel;
  final String valueHint;
}

/// Customer eligibility criteria configured by Admin.
enum AdminOfferEligibility {
  newCustomers('New customers'),
  existingCustomers('Existing customers'),
  activeSubscribers('Customers with active subscriptions'),
  minRechargeAmount('Customers meeting a minimum recharge amount'),
  allEligible('All eligible customers');

  const AdminOfferEligibility(this.label);

  final String label;
}

/// Offer lifecycle states demonstrated in Admin Offers Management.
enum AdminOfferStatus {
  active('Active', AppColors.delivered),
  scheduled('Scheduled', AppColors.info),
  disabled('Disabled', AppColors.error),
  expired('Expired', AppColors.textSecondary);

  const AdminOfferStatus(this.label, this.color);

  final String label;
  final Color color;

  bool get isDisabledOrExpired => this == disabled || this == expired;
}

/// Status filter choices on the Offers overview toolbar.
enum AdminOfferStatusFilter {
  all('All Status'),
  active('Active'),
  scheduled('Scheduled'),
  disabled('Disabled'),
  expired('Expired');

  const AdminOfferStatusFilter(this.label);

  final String label;
}

/// Sort choices on the Offers overview toolbar.
enum AdminOfferSortOption {
  nameAsc('Name: A–Z'),
  startDateNewest('Start Date: Newest'),
  usageHighLow('Usage Count: High to Low'),
  discountHighLow('Discount Given: High to Low');

  const AdminOfferSortOption(this.label);

  final String label;
}

/// Presentation-only Admin model for promotional & wallet offers.
class AdminOfferModel {
  const AdminOfferModel({
    required this.id,
    required this.name,
    required this.description,
    this.offerCode,
    required this.offerType,
    required this.offerValue,
    this.freeProductLabel,
    required this.eligibility,
    required this.startDate,
    required this.endDate,
    required this.maxUsagePerCustomer,
    this.overallUsageLimit,
    this.minPurchaseOrRechargeInr,
    required this.totalCustomersUsed,
    required this.totalUsageCount,
    required this.totalDiscountGivenInr,
    required this.status,
    required this.sampleTrendCounts,
  });

  final String id;
  final String name;
  final String description;
  final String? offerCode;
  final AdminOfferType offerType;
  final double offerValue;
  final String? freeProductLabel;
  final AdminOfferEligibility eligibility;
  final DateTime startDate;
  final DateTime endDate;
  final int maxUsagePerCustomer;
  final int? overallUsageLimit;
  final double? minPurchaseOrRechargeInr;
  final int totalCustomersUsed;
  final int totalUsageCount;
  final double totalDiscountGivenInr;
  final AdminOfferStatus status;
  final List<int> sampleTrendCounts;

  String get formattedOfferValue {
    switch (offerType) {
      case AdminOfferType.percentageDiscount:
        final val = offerValue == offerValue.roundToDouble()
            ? offerValue.toInt().toString()
            : offerValue.toStringAsFixed(1);
        return '$val% OFF';
      case AdminOfferType.fixedAmountDiscount:
        return '${formatOfferInr(offerValue)} OFF';
      case AdminOfferType.bonusWalletCredit:
        return '+${formatOfferInr(offerValue)} Bonus';
      case AdminOfferType.freeProductAddon:
        if (freeProductLabel != null && freeProductLabel!.trim().isNotEmpty) {
          return 'Free $freeProductLabel (${formatOfferInr(offerValue)})';
        }
        return 'Free Add-on (${formatOfferInr(offerValue)})';
    }
  }

  String get formattedStartDate => formatOfferDate(startDate);
  String get formattedEndDate => formatOfferDate(endDate);
  String get formattedDiscountGiven => formatOfferInr(totalDiscountGivenInr);

  double? get limitUsageRatio {
    if (overallUsageLimit == null || overallUsageLimit! <= 0) return null;
    return (totalUsageCount / overallUsageLimit!).clamp(0.0, 1.0);
  }

  AdminOfferModel copyWith({
    String? id,
    String? name,
    String? description,
    String? offerCode,
    bool clearOfferCode = false,
    AdminOfferType? offerType,
    double? offerValue,
    String? freeProductLabel,
    bool clearFreeProductLabel = false,
    AdminOfferEligibility? eligibility,
    DateTime? startDate,
    DateTime? endDate,
    int? maxUsagePerCustomer,
    int? overallUsageLimit,
    bool clearOverallLimit = false,
    double? minPurchaseOrRechargeInr,
    bool clearMinAmount = false,
    int? totalCustomersUsed,
    int? totalUsageCount,
    double? totalDiscountGivenInr,
    AdminOfferStatus? status,
    List<int>? sampleTrendCounts,
  }) {
    return AdminOfferModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      offerCode: clearOfferCode ? null : (offerCode ?? this.offerCode),
      offerType: offerType ?? this.offerType,
      offerValue: offerValue ?? this.offerValue,
      freeProductLabel: clearFreeProductLabel
          ? null
          : (freeProductLabel ?? this.freeProductLabel),
      eligibility: eligibility ?? this.eligibility,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      maxUsagePerCustomer: maxUsagePerCustomer ?? this.maxUsagePerCustomer,
      overallUsageLimit: clearOverallLimit
          ? null
          : (overallUsageLimit ?? this.overallUsageLimit),
      minPurchaseOrRechargeInr: clearMinAmount
          ? null
          : (minPurchaseOrRechargeInr ?? this.minPurchaseOrRechargeInr),
      totalCustomersUsed: totalCustomersUsed ?? this.totalCustomersUsed,
      totalUsageCount: totalUsageCount ?? this.totalUsageCount,
      totalDiscountGivenInr:
          totalDiscountGivenInr ?? this.totalDiscountGivenInr,
      status: status ?? this.status,
      sampleTrendCounts: sampleTrendCounts ?? this.sampleTrendCounts,
    );
  }
}
