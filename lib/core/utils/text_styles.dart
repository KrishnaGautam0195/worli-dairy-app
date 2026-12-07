// lib/core/constants/text_styles.dart
import 'package:flutter/material.dart';
import 'font_sizes.dart';

TextStyle extraLightTextStyle({required double fontSize, Color? color, double? height}) {
  return TextStyle(fontSize: fontSize, color: color ?? Colors.black, fontWeight: FontWeight.w200, height: height);
}

TextStyle lightTextStyle({required double fontSize, Color? color, double? height}) {
  return TextStyle(fontSize: fontSize, color: color ?? Colors.black, fontWeight: FontWeight.w300, height: height);
}

TextStyle regularTextStyle({required double fontSize, Color? color, double? height}) {
  return TextStyle(fontSize: fontSize, color: color ?? Colors.black, fontWeight: FontWeight.w400, height: height);
}

TextStyle mediumTextStyle({required double fontSize, Color? color, double? height}) {
  return TextStyle(fontSize: fontSize, color: color ?? Colors.black, fontWeight: FontWeight.w500, height: height);
}

TextStyle semiBoldTextStyle({required double fontSize, Color? color, double? height}) {
  return TextStyle(fontSize: fontSize, color: color ?? Colors.black, fontWeight: FontWeight.w600, height: height);
}

TextStyle boldTextStyle({required double fontSize, Color? color, double? height}) {
  return TextStyle(fontSize: fontSize, color: color ?? Colors.black, fontWeight: FontWeight.w700, height: height);
}

TextStyle extraBoldTextStyle({required double fontSize, Color? color, double? height}) {
  return TextStyle(fontSize: fontSize, color: color ?? Colors.black, fontWeight: FontWeight.w800, height: height);
}
