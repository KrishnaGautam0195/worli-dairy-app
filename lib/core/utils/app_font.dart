import 'dart:ui';

enum AppFontFamily {
  dmSans,
  sfPro,
}

extension AppFontFamilyX on AppFontFamily {
  String get value {
    switch (this) {
      case AppFontFamily.dmSans:
        return 'DMSans';
      case AppFontFamily.sfPro:
        return 'SFPro';
    }
  }
}
