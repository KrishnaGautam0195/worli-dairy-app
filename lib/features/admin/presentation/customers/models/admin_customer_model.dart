import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';

/// Shared INR currency formatter used across Customer Management UI.
String formatAdminInr(double amount) {
  final absAmount = amount.abs();
  final formattedNumber = absAmount == absAmount.roundToDouble()
      ? absAmount.toInt().toString()
      : absAmount.toStringAsFixed(2);
  return amount < 0 ? '-₹$formattedNumber' : '₹$formattedNumber';
}

/// Customer account status within the Admin Console static UI phase.
enum AdminCustomerStatus {
  active('Active'),
  inactive('Inactive');

  const AdminCustomerStatus(this.label);

  final String label;
}

/// Dummy subscription lifecycle state displayed in Customer Details.
enum AdminCustomerSubscriptionStatus {
  active('Active'),
  paused('Paused');

  const AdminCustomerSubscriptionStatus(this.label);

  final String label;
}

/// Transaction categories supported in Admin Customer Wallet History.
enum AdminCustomerWalletTxType {
  recharge('Recharge', isCredit: true),
  deliveryDeduction('Delivery Deduction', isCredit: false),
  offerCredit('Offer Credit', isCredit: true),
  adminCredit('Admin Credit', isCredit: true),
  adminDebit('Admin Debit', isCredit: false),
  refund('Refund', isCredit: true);

  const AdminCustomerWalletTxType(this.label, {required this.isCredit});

  final String label;
  final bool isCredit;
}

/// Manual wallet adjustment polarity options.
enum AdminWalletAdjustmentType {
  credit('Credit'),
  debit('Debit');

  const AdminWalletAdjustmentType(this.label);

  final String label;
}

/// Quick filter options in Customer Management.
enum AdminCustomerFilter {
  all('All Customers'),
  active('Active'),
  inactive('Inactive'),
  hasActiveSubscription('Has Active Subscription'),
  noActiveSubscription('No Active Subscription');

  const AdminCustomerFilter(this.label);

  final String label;
}

/// Sort options for Customer Management list & table.
enum AdminCustomerSortOption {
  nameAsc('Name: A–Z'),
  nameDesc('Name: Z–A'),
  walletHighLow('Wallet Balance: High to Low'),
  walletLowHigh('Wallet Balance: Low to High'),
  newest('Newest Customers');

  const AdminCustomerSortOption(this.label);

  final String label;
}

/// Illustrative subscription item shown in Admin Customer Details.
class AdminCustomerSubscriptionItem {
  const AdminCustomerSubscriptionItem({
    required this.id,
    required this.productName,
    required this.quantity,
    required this.unit,
    required this.frequency,
    required this.startDate,
    required this.status,
  });

  final String id;
  final String productName;
  final int quantity;
  final String unit;
  final String frequency;
  final String startDate;
  final AdminCustomerSubscriptionStatus status;
}

/// Illustrative wallet transaction ledger entry shown in Admin Wallet History.
class AdminCustomerWalletTransaction {
  const AdminCustomerWalletTransaction({
    required this.id,
    required this.dateLabel,
    required this.type,
    required this.description,
    required this.amountInr,
    required this.resultingBalanceInr,
    this.reason,
    this.referenceNote,
    this.isDemoAdjustment = false,
  });

  final String id;
  final String dateLabel;
  final AdminCustomerWalletTxType type;
  final String description;
  final double amountInr;
  final double resultingBalanceInr;
  final String? reason;
  final String? referenceNote;
  final bool isDemoAdjustment;
}

/// Sample static customer timeline entry shown in Customer Details.
class AdminCustomerActivityItem {
  const AdminCustomerActivityItem({
    required this.title,
    required this.timestamp,
    required this.description,
    required this.icon,
    this.accentColor = AppColors.primary,
  });

  final String title;
  final String timestamp;
  final String description;
  final IconData icon;
  final Color accentColor;
}

/// Presentation-only Admin model for a Worli Dairy customer record.
class AdminCustomerModel {
  const AdminCustomerModel({
    required this.id,
    required this.name,
    required this.maskedPhone,
    this.email,
    required this.address,
    required this.area,
    required this.status,
    required this.joinedDate,
    required this.joinedEpoch,
    required this.walletBalanceInr,
    required this.subscriptions,
    required this.walletTransactions,
    required this.activities,
  });

  final String id;
  final String name;
  final String maskedPhone;
  final String? email;
  final String address;
  final String area;
  final AdminCustomerStatus status;
  final String joinedDate;
  final int joinedEpoch;
  final double walletBalanceInr;
  final List<AdminCustomerSubscriptionItem> subscriptions;
  final List<AdminCustomerWalletTransaction> walletTransactions;
  final List<AdminCustomerActivityItem> activities;

  int get activeSubscriptionCount => subscriptions
      .where((sub) => sub.status == AdminCustomerSubscriptionStatus.active)
      .length;

  int get pausedSubscriptionCount => subscriptions
      .where((sub) => sub.status == AdminCustomerSubscriptionStatus.paused)
      .length;

  bool get hasActiveSubscription => activeSubscriptionCount > 0;

  double get totalDummyCredits => walletTransactions
      .where((tx) => tx.type.isCredit)
      .fold(0.0, (sum, tx) => sum + tx.amountInr);

  double get totalDummyDebits => walletTransactions
      .where((tx) => !tx.type.isCredit)
      .fold(0.0, (sum, tx) => sum + tx.amountInr);

  String get formattedBalance => formatAdminInr(walletBalanceInr);

  AdminCustomerModel copyWith({
    String? id,
    String? name,
    String? maskedPhone,
    String? email,
    String? address,
    String? area,
    AdminCustomerStatus? status,
    String? joinedDate,
    int? joinedEpoch,
    double? walletBalanceInr,
    List<AdminCustomerSubscriptionItem>? subscriptions,
    List<AdminCustomerWalletTransaction>? walletTransactions,
    List<AdminCustomerActivityItem>? activities,
  }) {
    return AdminCustomerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      maskedPhone: maskedPhone ?? this.maskedPhone,
      email: email ?? this.email,
      address: address ?? this.address,
      area: area ?? this.area,
      status: status ?? this.status,
      joinedDate: joinedDate ?? this.joinedDate,
      joinedEpoch: joinedEpoch ?? this.joinedEpoch,
      walletBalanceInr: walletBalanceInr ?? this.walletBalanceInr,
      subscriptions: subscriptions ?? this.subscriptions,
      walletTransactions: walletTransactions ?? this.walletTransactions,
      activities: activities ?? this.activities,
    );
  }
}
