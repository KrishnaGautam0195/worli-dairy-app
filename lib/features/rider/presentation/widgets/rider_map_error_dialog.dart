import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';

/// Shared fallback dialog shown when external map navigation cannot open.
class RiderMapErrorDialog {
  const RiderMapErrorDialog._();

  static void show({
    required String address,
    required String errorMessage,
  }) {
    final RxBool addressCopied = false.obs;

    Get.dialog<void>(
      AlertDialog(
        key: const Key('map_launch_error_dialog'),
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            const Icon(
              Icons.map_outlined,
              color: AppColors.error,
              size: 22,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: BaseText(
                value: 'Unable to Open Maps',
                showTranslation: false,
                style: boldTextStyle(
                  fontSize: fontSize18,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        content: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BaseText(
                value: errorMessage,
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: BaseText(
                  value: address,
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (addressCopied.value) ...[
                const SizedBox(height: 8),
                BaseText(
                  value: 'Address copied to clipboard',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.delivered,
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            key: const Key('map_error_close_button'),
            onPressed: () => Get.back<void>(),
            child: Text(
              'Close',
              style: semiBoldTextStyle(
                fontSize: fontSize14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          AppButton(
            key: const Key('map_error_copy_address_button'),
            text: 'Copy Address',
            height: 42,
            borderRadius: 10,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: address));
              addressCopied.value = true;
            },
          ),
        ],
      ),
    );
  }
}
