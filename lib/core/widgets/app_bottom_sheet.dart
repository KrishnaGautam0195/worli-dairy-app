import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppBottomSheet {
  static void show({
    required Widget child,
    bool isDismissible = true,
    bool enableDrag = true,
    Color backgroundColor = Colors.transparent,
    double radius = 20,
    EdgeInsets padding = const EdgeInsets.all(20),
    EdgeInsets margin = const EdgeInsets.all(0),
    BorderRadiusGeometry? borderRadius,
  }){
    Get.bottomSheet(
      PopScope(
        canPop: isDismissible,
        child: SafeArea(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
            child: Container(
              width: double.infinity,

              // 👇 Height adjusts only till content
              constraints: BoxConstraints(
                maxHeight: Get.height * 0.9,
              ),

              margin: margin,
              padding: padding,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: borderRadius
              ),

              // 👇 No scroll unless content exceeds maxHeight
              child: child,
            ),
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: isDismissible,
      enableDrag: isDismissible,
    );
  }
}