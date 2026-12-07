import 'package:flutter/material.dart';

import 'package:get/get.dart';

/// A minimal reusable text widget

/// Uses GetX translation and centralized TextStyle

class BaseText extends StatelessWidget {
  final String value;
  final TextStyle? style;
  final bool showTranslation;
  final int? maxLines;
  final TextAlign? textAlign;
  final TextOverflow? overflow;
  const BaseText({
    super.key,
    required this.value,
    this.style,
    this.showTranslation = true,
    this.maxLines,
    this.textAlign,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      showTranslation ? value.tr : value,
      style: style,
      maxLines: maxLines,
      textAlign: textAlign,
      overflow: overflow,
    );
  }
}
