import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/rider_models.dart';
import '../widgets/rider_delivery_actions_widgets.dart';
import '../widgets/rider_proof_of_delivery_widgets.dart';
import '../widgets/rider_route_widgets.dart';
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
        final currentStop = controller.stop.value;
        if (currentStop == null) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: RiderErrorStateCard(
                title: 'Stop Unavailable',
                message:
                    controller.errorMessage.value ??
                    'No delivery stop was selected.',
                onRetry: controller.backToDeliveryActions,
              ),
            ),
          );
        }

        final selected = controller.selectedMethod.value;
        final photo = controller.photoProof.value;
        final uploadedPath = controller.uploadedPhotoPath.value;
        final gps = controller.gpsProof.value;
        final isReady = controller.isReadyToSubmit;
        final isBusy = controller.isBusy;
        final isConfirmed = controller.isServerConfirmed.value;
        final isQueued = controller.isQueuedOffline.value;
        final isLockout = controller.isLockoutRejected.value;
        final error = controller.errorMessage.value;
        final statusMsg = controller.statusMessage.value;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RiderDeliveryActionSummaryCard(stop: currentStop),
                  const SizedBox(height: 14),
                  if (isLockout) ...[
                    RiderDeliveryLockoutCard(serverMessage: error),
                    const SizedBox(height: 14),
                  ],
                  if (error != null && !isLockout) ...[
                    Container(
                      key: const Key('proof_error_banner'),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.notDelivered.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.notDelivered.withValues(alpha: 0.45),
                        ),
                      ),
                      child: BaseText(
                        value: error,
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize13,
                          color: AppColors.notDelivered,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (statusMsg != null) ...[
                    Container(
                      key: const Key('proof_status_banner'),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color:
                            (isConfirmed
                                    ? AppColors.delivered
                                    : AppColors.pending)
                                .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color:
                              (isConfirmed
                                      ? AppColors.delivered
                                      : AppColors.pending)
                                  .withValues(alpha: 0.45),
                        ),
                      ),
                      child: BaseText(
                        value: statusMsg,
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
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
                    isSelected: selected == RiderProofCaptureMethod.photo,
                    photoProof: photo,
                    uploadedPath: uploadedPath,
                    isBusy: isBusy || isConfirmed || isQueued || isLockout,
                    onSelectMethod: () =>
                        controller.selectMethod(RiderProofCaptureMethod.photo),
                    onTakePhoto: () =>
                        controller.capturePhoto(fromCamera: true),
                    onChooseGallery: () =>
                        controller.capturePhoto(fromCamera: false),
                    onRemovePhoto: controller.removePhoto,
                  ),
                  const SizedBox(height: 12),
                  RiderTimestampGpsProofCard(
                    isSelected:
                        selected == RiderProofCaptureMethod.timestampGps,
                    gpsProof: gps,
                    isBusy: isBusy || isConfirmed || isQueued || isLockout,
                    onSelectMethod: () => controller.selectMethod(
                      RiderProofCaptureMethod.timestampGps,
                    ),
                    onCaptureLocation: controller.captureGpsLocation,
                  ),
                  const SizedBox(height: 14),
                  RiderProofSummaryCard(
                    selectedMethod: selected,
                    isReadyToSubmit: isReady,
                    isServerConfirmed: isConfirmed,
                    isQueuedOffline: isQueued,
                    attachmentSummary: controller.attachmentSummary,
                    confirmedTimeDisplay: controller.confirmedTimeDisplay.value,
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    key: const Key('submit_proof_button'),
                    text: isConfirmed
                        ? 'Delivery Confirmed'
                        : (isQueued
                              ? 'Saved in Offline Queue'
                              : 'Confirm & Submit Delivery'),
                    height: 52,
                    borderRadius: 14,
                    isLoading: controller.isSubmitting.value,
                    onPressed: isReady
                        ? controller.promptSubmitConfirmation
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextButton.icon(
                    key: const Key('proof_back_to_actions_button'),
                    onPressed: controller.backToDeliveryActions,
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    label: BaseText(
                      value: 'Return to Delivery Actions',
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize14,
                        color: AppColors.textSecondary,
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
