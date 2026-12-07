import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/rider_delivery_action_state.dart';
import '../../models/rider_route_presentation_item.dart';
import '../../models/rider_stop_details_presentation_data.dart';
import '../widgets/rider_delivery_actions_widgets.dart';

class RiderDeliveryActionsController extends GetxController {
  late final RiderStopDetailsPresentationData details;

  final Rx<RiderStopStatus> status = RiderStopStatus.pending.obs;
  final Rx<RiderDeliveryActionDemoMode> demoMode =
      RiderDeliveryActionDemoMode.activeShift.obs;
  final RxnString confirmedReason = RxnString();
  final RxnString deliveredTimePlaceholder = RxnString();

  bool get isLockedOut =>
      demoMode.value == RiderDeliveryActionDemoMode.lockout7Am;

  RiderStopStatus get effectiveStatus =>
      isLockedOut ? RiderStopStatus.notDelivered : status.value;

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is RiderStopDetailsPresentationData) {
      details = arg;
    } else if (arg is RiderStopPresentationItem) {
      details = RiderStopDetailsPresentationData.fromRouteStop(arg);
    } else {
      details = RiderStopDetailsPresentationData.fromRouteStop(
        RiderStopPresentationItem.sampleStops.first,
      );
    }
    status.value = details.status;
  }

  void setDemoMode(RiderDeliveryActionDemoMode mode) {
    demoMode.value = mode;
  }

  void promptMarkDelivered() {
    if (isLockedOut) return;

    Get.dialog<void>(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: BaseText(
          value: 'Confirm Delivery',
          showTranslation: false,
          style: boldTextStyle(
            fontSize: fontSize18,
            color: AppColors.textPrimary,
          ),
        ),
        content: BaseText(
          value:
              'You are marking Stop #${details.stopNumber} for '
              '${details.customerName} as successfully delivered.',
          showTranslation: false,
          style: regularTextStyle(
            fontSize: fontSize14,
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            key: const Key('confirm_delivered_cancel_button'),
            onPressed: () => Get.back<void>(),
            child: Text(
              'Cancel',
              style: semiBoldTextStyle(
                fontSize: fontSize14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            key: const Key('confirm_delivered_confirm_button'),
            onPressed: _confirmDelivered,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.delivered,
              foregroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Confirm',
              style: semiBoldTextStyle(
                fontSize: fontSize14,
                color: AppColors.surface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelivered() {
    status.value = RiderStopStatus.delivered;
    confirmedReason.value = null;
    deliveredTimePlaceholder.value = '06:25 AM (Static placeholder)';
    Get.back<void>();
  }

  void openNotDeliveredSheet() {
    if (isLockedOut) return;

    Get.bottomSheet<void>(
      RiderNotDeliveredReasonSheet(
        onConfirm: (reason) {
          status.value = RiderStopStatus.notDelivered;
          deliveredTimePlaceholder.value = null;
          confirmedReason.value = reason.label;
          Get.back<void>();
        },
        onCancel: () => Get.back<void>(),
      ),
      isScrollControlled: true,
    );
  }

  void openProofOfDelivery() {
    if (isLockedOut) return;
    Get.toNamed(
      AppRoutes.riderProofOfDelivery,
      arguments: details.copyWithStatus(effectiveStatus),
    );
  }

  void backToStopDetails() => Get.back<void>();
}
