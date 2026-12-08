import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import '../core/localization/app_translations.dart';
import '../core/theme/theme.dart';
import 'app_router.dart';

/// Shared application root configuring platform-aware entry routing and theme.
class WorliDairyApp extends StatelessWidget {
  const WorliDairyApp({
    super.key,
    this.initialRouteOverride,
    this.isWebOverride,
  });

  final String? initialRouteOverride;
  final bool? isWebOverride;

  @override
  Widget build(BuildContext context) {
    final isWeb = isWebOverride ?? kIsWeb;

    return Sizer(
      builder: (context, orientation, deviceType) {
        return Directionality(
          textDirection: TextDirection.ltr,
          child: GetMaterialApp(
            title: 'Worli Dairy',
            initialRoute:
                initialRouteOverride ?? AppRouter.initialRouteFor(isWeb: isWeb),
            getPages: AppRouter.buildPages(isWebOverride: isWeb),
            unknownRoute: AppRouter.unknownRoute(isWebOverride: isWeb),
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.light,
            builder: (context, Widget? child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(1.0),
                ),
                child: SafeArea(
                  top: false,
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
            supportedLocales: AppTranslations.locales,
            locale: AppTranslations.locale,
            fallbackLocale: AppTranslations.fallbackLocale,
            translations: AppTranslations(),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
            ],
          ),
        );
      },
    );
  }
}
