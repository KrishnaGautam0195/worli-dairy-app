import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:worli_dairy_app/presentation/splash/splash_controller.dart';

import '../../core/base_view/base_view.dart';

class Splash extends BaseView<SplashController> {
  Splash({super.key});

  @override
  Widget body(BuildContext context) {
    return SizedBox(
      width: Get.width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder(
            duration: const Duration(milliseconds: 2000),
            curve: Curves.decelerate,
            tween: Tween(begin: 150.0, end:300.0),
            builder: (context, value, child) => Image.asset(
              controller.appLogo,
              height: value,
              width: value,
            ),
          ),

        ],
      ),
    );
  }
}
