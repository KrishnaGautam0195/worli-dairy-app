import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';

/// Safe fallback page rendered when a user navigates to an unknown URL route.
class AdminNotFoundScreen extends StatelessWidget {
  const AdminNotFoundScreen({
    super.key,
    this.isWebOverride,
  });

  final bool? isWebOverride;

  @override
  Widget build(BuildContext context) {
    final isWeb = isWebOverride ?? kIsWeb;
    final homeRoute = isWeb ? AppRoutes.adminLogin : AppRoutes.roleSelection;
    final buttonText =
        isWeb ? 'Go to Admin Login' : 'Go to Role Selection';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.explore_off_outlined,
                      size: 30,
                      color: AppColors.error,
                    ),
                  ),
                  const SizedBox(height: 14),
                  BaseText(
                    value: 'Page Not Found',
                    showTranslation: false,
                    textAlign: TextAlign.center,
                    style: boldTextStyle(
                      fontSize: fontSize20,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  BaseText(
                    value:
                        'The requested URL does not match any active page in '
                        'the Worli Dairy application.',
                    showTranslation: false,
                    textAlign: TextAlign.center,
                    style: regularTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 18),
                  AppButton(
                    key: const Key('not_found_home_button'),
                    text: buttonText,
                    width: double.infinity,
                    height: 46,
                    borderRadius: 10,
                    onPressed: () => Get.offAllNamed(homeRoute),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
