import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

enum WalletPaymentMethod {
  upi,
  card,
}

extension WalletPaymentMethodX on WalletPaymentMethod {
  String get label {
    switch (this) {
      case WalletPaymentMethod.upi:
        return 'UPI';
      case WalletPaymentMethod.card:
        return 'Debit/Credit Card';
    }
  }

  String get subtitle {
    switch (this) {
      case WalletPaymentMethod.upi:
        return 'Pay via any UPI app (Razorpay test mode preview)';
      case WalletPaymentMethod.card:
        return 'Visa, Mastercard, RuPay (Razorpay test mode preview)';
    }
  }

  IconData get icon {
    switch (this) {
      case WalletPaymentMethod.upi:
        return Icons.qr_code_2_rounded;
      case WalletPaymentMethod.card:
        return Icons.credit_card_rounded;
    }
  }
}

enum PaymentResultState {
  review,
  success,
  failed,
  pending,
}

enum WalletTransactionCategory {
  deliveryDeduction,
  walletRecharge,
  offerCredit,
  manualCredit,
  manualDebit,
}

extension WalletTransactionCategoryX on WalletTransactionCategory {
  String get label {
    switch (this) {
      case WalletTransactionCategory.deliveryDeduction:
        return 'Delivery deduction';
      case WalletTransactionCategory.walletRecharge:
        return 'Wallet recharge';
      case WalletTransactionCategory.offerCredit:
        return 'Offer credit';
      case WalletTransactionCategory.manualCredit:
        return 'Manual credit';
      case WalletTransactionCategory.manualDebit:
        return 'Manual debit';
    }
  }

  bool get isCredit {
    switch (this) {
      case WalletTransactionCategory.walletRecharge:
      case WalletTransactionCategory.offerCredit:
      case WalletTransactionCategory.manualCredit:
        return true;
      case WalletTransactionCategory.deliveryDeduction:
      case WalletTransactionCategory.manualDebit:
        return false;
    }
  }

  Color get color => isCredit ? AppColors.walletCredit : AppColors.walletDebit;

  IconData get icon {
    switch (this) {
      case WalletTransactionCategory.deliveryDeduction:
        return Icons.local_shipping_outlined;
      case WalletTransactionCategory.walletRecharge:
        return Icons.add_card_rounded;
      case WalletTransactionCategory.offerCredit:
        return Icons.local_offer_outlined;
      case WalletTransactionCategory.manualCredit:
        return Icons.arrow_downward_rounded;
      case WalletTransactionCategory.manualDebit:
        return Icons.arrow_upward_rounded;
    }
  }
}

class WalletTransactionPresentationItem {
  final String id;
  final String title;
  final String dateTimePlaceholder;
  final String amountPlaceholder;
  final WalletTransactionCategory category;
  final String descriptionPlaceholder;
  final String referencePlaceholder;

  const WalletTransactionPresentationItem({
    required this.id,
    required this.title,
    this.dateTimePlaceholder = 'Date & time placeholder',
    this.amountPlaceholder = '₹—',
    required this.category,
    required this.descriptionPlaceholder,
    this.referencePlaceholder = 'Reference ID placeholder',
  });

  static const List<WalletTransactionPresentationItem> categoryPlaceholders = [
    WalletTransactionPresentationItem(
      id: 'txn_delivery_deduction',
      title: 'Delivery Deduction (Example)',
      category: WalletTransactionCategory.deliveryDeduction,
      descriptionPlaceholder:
          'Presentation placeholder for daily delivery wallet deduction.',
    ),
    WalletTransactionPresentationItem(
      id: 'txn_wallet_recharge',
      title: 'Wallet Recharge (Example)',
      category: WalletTransactionCategory.walletRecharge,
      descriptionPlaceholder:
          'Presentation placeholder for prepaid wallet top-up.',
    ),
    WalletTransactionPresentationItem(
      id: 'txn_offer_credit',
      title: 'Offer Credit (Example)',
      category: WalletTransactionCategory.offerCredit,
      descriptionPlaceholder:
          'Presentation placeholder for promotional offer credit.',
    ),
    WalletTransactionPresentationItem(
      id: 'txn_manual_credit',
      title: 'Manual Credit (Example)',
      category: WalletTransactionCategory.manualCredit,
      descriptionPlaceholder:
          'Presentation placeholder for admin-issued manual credit.',
    ),
    WalletTransactionPresentationItem(
      id: 'txn_manual_debit',
      title: 'Manual Debit (Example)',
      category: WalletTransactionCategory.manualDebit,
      descriptionPlaceholder:
          'Presentation placeholder for admin-issued manual adjustment debit.',
    ),
  ];
}
