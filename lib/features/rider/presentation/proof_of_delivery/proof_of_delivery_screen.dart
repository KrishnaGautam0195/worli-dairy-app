import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/rider_proof_of_delivery_state.dart';
import '../widgets/rider_delivery_actions_widgets.dart';
import '../widgets/rider_proof_of_delivery_widgets.dart';
import 'proof_of_delivery_controller.dart';

class RiderProofOfDeliveryScreen
    extends BaseView<RiderProofOfDeliveryController> {
  RiderProofOfDeliveryScreen({super.key});

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  PreferredSizeWidget? appBar() {
    return AppBar(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        key: const Key('proof_appbar_back_button'),
        tooltip: 'Back to Delivery Actions',
        onPressed: controller.backToDeliveryActions,
        icon: const Icon(
          Icons.arrow_back_rounded,
          color: AppColors.textPrimary,
        ),
      ),
      title: BaseText(
        value: 'Proof of Delivery',
        showTranslation: false,
        style: boldTextStyle(
          fontSize: fontSize22,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  @override
  Widget body(BuildContext context) {
    return SafeArea(
      top: false,
      child: Obx(() {
        final selected = controller.selectedMethod.value;
        final photoSource = controller.photoSource.value;
        final isGpsCaptured = controller.isGpsCaptured.value;
        final isReady = controller.isReadyToSubmit;
        final isSubmitted = controller.isSubmitted.value;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RiderDeliveryActionSummaryCard(
                    details: controller.details,
                    currentStatus: controller.details.status,
                  ),
                  const SizedBox(height: 14),
                  BaseText(
                    value: 'Select Proof Method',
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  RiderPhotoProofCard(
                    isSelected: selected == RiderProofMethod.photo,
                    photoSource: photoSource,
                    onSelectMethod: () =>
                        controller.selectMethod(RiderProofMethod.photo),
                    onTakePhoto: () => controller.attachPhoto(
                      RiderPhotoPlaceholderSource.camera,
                    ),
                    onChooseGallery: () => controller.attachPhoto(
                      RiderPhotoPlaceholderSource.gallery,
                    ),
                    onRemovePhoto: controller.removePhoto,
                    onReplacePhoto: controller.replacePhoto,
                  ),
                  const SizedBox(height: 12),
                  RiderTimestampGpsProofCard(
                    isSelected: selected == RiderProofMethod.timestampGps,
                    isCaptured: isGpsCaptured,
                    onSelectMethod: () =>
                        controller.selectMethod(RiderProofMethod.timestampGps),
                    onCaptureLocation: controller.captureLocationPlaceholder,
                  ),
                  const SizedBox(height: 14),
                  RiderProofSummaryCard(
                    selectedMethod: selected,
                    isReadyToSubmit: isReady,
                    isSubmitted: isSubmitted,
                    attachmentSummary: controller.attachmentSummary,
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    key: const Key('proof_submit_button'),
                    text: isSubmitted ? 'Proof Submitted' : 'Submit Proof',
                    width: double.infinity,
                    height: 50,
                    borderRadius: 12,
                    backgroundColor: isSubmitted
                        ? AppColors.delivered
                        : AppColors.primary,
                    onPressed: isReady && !isSubmitted
                        ? controller.submitProof
                        : null,
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 46,
                    child: OutlinedButton.icon(
                      key: const Key('proof_return_actions_button'),
                      onPressed: controller.backToDeliveryActions,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        backgroundColor: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: Text(
                        'Back to Delivery Actions',
                        style: semiBoldTextStyle(
                          fontSize: fontSize14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
