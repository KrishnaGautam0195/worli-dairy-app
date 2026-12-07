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
    scaffoldBackgroundColor: AppColors.background,
    primaryColor: AppColors.primary,
    secondaryHeaderColor: AppColors.primary,
    hintColor: AppColors.secondaryText,
    disabledColor: AppColors.disabled,
    unselectedWidgetColor: AppColors.disabled,
    dividerColor: AppColors.border,

    // AppBar Theme
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      actionsPadding: EdgeInsets.only(right: 20),
      systemOverlayStyle: SystemUiOverlayStyle.dark, // white icons for status bar
    ),

    dividerTheme: const DividerThemeData(color: AppColors.border),

    // ✅ GLOBAL TEXT COLOR
    textTheme: const TextTheme(
      displayLarge: TextStyle(color: AppColors.primaryText),
      displayMedium: TextStyle(color: AppColors.primaryText),
      displaySmall: TextStyle(color: AppColors.primaryText),

      headlineLarge: TextStyle(color: AppColors.primaryText),
      headlineMedium: TextStyle(color: AppColors.primaryText),
      headlineSmall: TextStyle(color: AppColors.primaryText),

      titleLarge: TextStyle(color: AppColors.primaryText),
      titleMedium: TextStyle(color: AppColors.primaryText),
      titleSmall: TextStyle(color: AppColors.primaryText),

      bodyLarge: TextStyle(color: AppColors.primaryText),
      bodyMedium: TextStyle(color: AppColors.secondaryText),
      bodySmall: TextStyle(color: AppColors.secondaryText),

      labelLarge: TextStyle(color: AppColors.primaryText),
      labelMedium: TextStyle(color: AppColors.primaryText),
      labelSmall: TextStyle(color: AppColors.secondaryText),
    ),

    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.primary,
      selectionColor: AppColors.accent,
      selectionHandleColor: AppColors.primary,
    ),

    // 🔥 TextField / TextFormField global theme
    inputDecorationTheme: InputDecorationTheme(
      // Hint text
      hintStyle: lightTextStyle(fontSize: fontSize15, color: AppColors.secondaryText),
      // Label text
      labelStyle: regularTextStyle(fontSize: fontSize18, color: AppColors.primaryText),
      // Error text
      errorStyle: regularTextStyle(fontSize: fontSize13, color: AppColors.error),

      // Default border
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border, width: 1)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border, width: 1)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 1)),
      disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.disabled, width: 1)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.error, width: 1)),

      // content padding
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
      suffixIconColor: AppColors.primaryText,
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
