import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../utils/app_font.dart';
import '../utils/font_sizes.dart';
import '../utils/text_styles.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    fontFamily: AppFontFamily.dmSans.value,
    scaffoldBackgroundColor: AppColors.scaffoldBG,
    primaryColor: AppColors.primary,
    secondaryHeaderColor: AppColors.indicatorActive,
    hintColor: AppColors.hint3,
    disabledColor: AppColors.hint1,
    unselectedWidgetColor: AppColors.indicatorInactive,
    dividerColor: AppColors.divider,

    // AppBar Theme
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      actionsPadding: EdgeInsets.only(right: 20),
      systemOverlayStyle: SystemUiOverlayStyle.dark, // white icons for status bar
    ),

    dividerTheme: const DividerThemeData(color: AppColors.divider),

    // ✅ GLOBAL TEXT COLOR
    textTheme: const TextTheme(
      displayLarge: TextStyle(color: AppColors.textPrimary),
      displayMedium: TextStyle(color: AppColors.textPrimary),
      displaySmall: TextStyle(color: AppColors.textPrimary),

      headlineLarge: TextStyle(color: AppColors.textPrimary),
      headlineMedium: TextStyle(color: AppColors.textPrimary),
      headlineSmall: TextStyle(color: AppColors.textPrimary),

      titleLarge: TextStyle(color: AppColors.textPrimary),
      titleMedium: TextStyle(color: AppColors.textPrimary),
      titleSmall: TextStyle(color: AppColors.textPrimary),

      bodyLarge: TextStyle(color: AppColors.textPrimary),
      bodyMedium: TextStyle(color: AppColors.textSecondary),
      bodySmall: TextStyle(color: AppColors.textSecondary),

      labelLarge: TextStyle(color: AppColors.textPrimary),
      labelMedium: TextStyle(color: AppColors.textPrimary),
      labelSmall: TextStyle(color: AppColors.textSecondary),
    ),

    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.primary,
      selectionColor: AppColors.secondaryLight,
      selectionHandleColor: AppColors.primary,
    ),

    // 🔥 TextField / TextFormField global theme
    inputDecorationTheme: InputDecorationTheme(
      // Hint text
      hintStyle: lightTextStyle(fontSize: fontSize15, color: AppColors.textMuted),
      // Label text
      labelStyle: regularTextStyle(fontSize: fontSize18, color: AppColors.textPrimary),
      // Error text
      errorStyle: regularTextStyle(fontSize: fontSize13, color: AppColors.error),

      // Default border
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border, width: 1)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border, width: 1)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 1)),
      disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.hint1, width: 1)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.error, width: 1)),

      // content padding
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
      suffixIconColor: AppColors.textPrimary,
      suffixIconConstraints: const BoxConstraints(
        minWidth: 60,
      ),
      // prefixIconConstraints: BoxConstraints(
      //   minWidth: 60,
      // ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    fontFamily: AppFontFamily.dmSans.value,
    scaffoldBackgroundColor: Colors.black,

    // AppBar Theme
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light, // white icons for status bar
    ),
  );
}
