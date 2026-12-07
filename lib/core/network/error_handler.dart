import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../constants/app_colors.dart';
import '../network/api_exception.dart';
import '../utils/font_sizes.dart';
import '../utils/text_styles.dart';
import '../widgets/base_text.dart';

class ErrorHandler {
  static void handle(dynamic error) {
    if (error is ApiException) {
      showSnackBar(message: error.message,isSuccess: false);
    } else {
      showSnackBar(message: "Something went wrong. Please try again",isSuccess: false);
    }
  }
}

void showSnackBar({bool isSuccess = false,required String message, bool isWarning = false}) {
  Get.closeAllSnackbars();
  Get.snackbar(
    '',
    '',
    snackPosition: SnackPosition.TOP,
    backgroundColor: Colors.transparent,
    duration: Duration(seconds: 3),
    messageText: Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10,vertical: 5),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: (isSuccess) ? AppColors.success : (isWarning) ? AppColors.warning : AppColors.error
            ),
            child: Row(
              spacing: 5,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if(isSuccess)
                  Icon(Icons.check_circle_sharp, color: AppColors.cardBackground, size: 20).paddingOnly(top: 0)
                else if(isWarning)
                  Icon(Icons.warning, color: AppColors.cardBackground, size: 20).paddingOnly(top: 0)
                else
                  Icon(Icons.error_outline, color: AppColors.cardBackground, size: 20).paddingOnly(top: 2),
                Flexible(
                  child: BaseText(
                    value: message,
                    style: mediumTextStyle(fontSize: fontSize14,color: AppColors.cardBackground),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
    barBlur: 0,
    titleText: SizedBox(),
  );
}
