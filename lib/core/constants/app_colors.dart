import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors
  static const Color primary = Color(0xFF174C38);
  static const Color background = Color(0xFFF7F5EC);
  static const Color accent = Color(0xFFF2C75C);
  static const Color textPrimary = Color(0xFF252B27);
  static const Color textSecondary = Color(0xFF6B746E);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE4E7E2);

  // Preserved aliases for existing project references
  static const Color primaryText = textPrimary;
  static const Color secondaryText = textSecondary;
  static const Color cardBackground = surface;

  // Functional Colors
  static const Color success = Color(0xFF2E7D32);
  static const Color error = Color(0xFFD64545);
  static const Color warning = Color(0xFFED9B24);
  static const Color info = Color(0xFF3478B8);
  static const Color disabled = Color(0xFFA8AEA9);

  // Delivery Status Colors
  static const Color delivered = Color(0xFF2E7D32);
  static const Color pending = Color(0xFFED9B24);
  static const Color skipped = Color(0xFF6B746E);
  static const Color notDelivered = Color(0xFFD64545);

  // Wallet and Payment Colors
  static const Color walletCredit = Color(0xFF2E7D32);
  static const Color walletDebit = Color(0xFFD64545);
  static const Color paymentSuccess = Color(0xFF2E7D32);
  static const Color paymentFailed = Color(0xFFD64545);
  static const Color paymentPending = Color(0xFFED9B24);

  // Network and Synchronization Colors
  static const Color online = Color(0xFF2E7D32);
  static const Color offline = Color(0xFFA8AEA9);
  static const Color syncPending = Color(0xFFED9B24);
  static const Color syncSuccess = Color(0xFF2E7D32);
  static const Color syncFailed = Color(0xFFD64545);

  // Offers and Rewards
  static const Color offer = Color(0xFFF2C75C);
  static const Color reward = Color(0xFFB8860B);
  static const Color streak = Color(0xFFB8860B);

  // Form and Input Colors
  static const Color inputBackground = Color(0xFFFFFFFF);
  static const Color inputBorder = Color(0xFFE4E7E2);
  static const Color inputFocused = Color(0xFF174C38);
  static const Color inputValid = Color(0xFF2E7D32);
  static const Color inputError = Color(0xFFD64545);
  static const Color inputPlaceholder = Color(0xFF6B746E);
  static const Color inputDisabled = Color(0xFFE4E7E2);
}
