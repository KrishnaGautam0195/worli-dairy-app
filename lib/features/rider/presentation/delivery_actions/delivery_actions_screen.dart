import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/rider_delivery_action_state.dart';
import '../widgets/rider_delivery_actions_widgets.dart';
import 'delivery_actions_controller.dart';

class RiderDeliveryActionsScreen
    extends BaseView<RiderDeliveryActionsController> {
  RiderDeliveryActionsScreen({super.key});

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  PreferredSizeWidget? appBar() {
    return AppBar(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        key: const Key('delivery_actions_back_button'),
        tooltip: 'Back to Stop Details',
        onPressed: controller.backToStopDetails,
        icon: const Icon(
          Icons.arrow_back_rounded,
          color: AppColors.textPrimary,
        ),
      ),
      title: BaseText(
        value: 'Delivery Actions',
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
        final mode = controller.demoMode.value;
        final isLockedOut = controller.isLockedOut;
        final currentStatus = controller.effectiveStatus;
        final deliveredTime = controller.deliveredTimePlaceholder.value;
        final reason = controller.confirmedReason.value;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BaseText(
                    value: 'Demonstration State (UI Preview)',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: RiderDeliveryActionDemoMode.values.map((item) {
                      final isSelected = item == mode;
                      return InkWell(
                        key: Key('delivery_action_mode_${item.name}'),
                        onTap: () => controller.setDemoMode(item),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                          ),
                          child: BaseText(
                            value: item.label,
                            showTranslation: false,
                            style: semiBoldTextStyle(
                              fontSize: fontSize12,
                              color: isSelected
                                  ? AppColors.surface
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  RiderDeliveryActionSummaryCard(
                    details: controller.details,
                    currentStatus: currentStatus,
                  ),
                  if (isLockedOut) ...[
                    const SizedBox(height: 12),
                    const RiderDeliveryLockoutCard(),
                  ] else if (deliveredTime != null) ...[
                    const SizedBox(height: 12),
                    RiderDeliverySuccessCard(
                      deliveryTimePlaceholder: deliveredTime,
                    ),
                  ] else if (reason != null) ...[
                    const SizedBox(height: 12),
                    RiderDeliveryNotDeliveredCard(reason: reason),
                  ],
                  const SizedBox(height: 18),
                  AppButton(
                    key: const Key('delivery_actions_mark_delivered_button'),
                    text: 'Mark as Delivered',
                    width: double.infinity,
                    height: 50,
                    borderRadius: 12,
                    backgroundColor: AppColors.delivered,
                    leadingIcon: Icon(
                      Icons.check_circle_outline_rounded,
                      size: 20,
                      color: isLockedOut
                          ? AppColors.cardBackground
                          : AppColors.surface,
                    ),
                    onPressed:
                        isLockedOut ? null : controller.promptMarkDelivered,
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 50,
                    child: OutlinedButton.icon(
                      key: const Key(
                        'delivery_actions_mark_not_delivered_button',
                      ),
                      onPressed:
                          isLockedOut ? null : controller.openNotDeliveredSheet,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.notDelivered,
                        disabledForegroundColor: AppColors.disabled,
                        side: BorderSide(
                          color: isLockedOut
                              ? AppColors.disabled
                              : AppColors.notDelivered,
                          width: 1.4,
                        ),
                        backgroundColor: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.cancel_outlined, size: 20),
                      label: Text(
                        'Mark as Not Delivered',
                        style: semiBoldTextStyle(
                          fontSize: fontSize14,
                          color: isLockedOut
                              ? AppColors.disabled
                              : AppColors.notDelivered,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      key: const Key('delivery_actions_proof_button'),
                      onPressed:
                          isLockedOut ? null : controller.openProofOfDelivery,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        disabledForegroundColor: AppColors.disabled,
                        side: BorderSide(
                          color: isLockedOut
                              ? AppColors.disabled
                              : AppColors.primary,
                          width: 1.3,
                        ),
                        backgroundColor: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.verified_outlined, size: 19),
                      label: Text(
                        'Proof of Delivery',
                        style: semiBoldTextStyle(
                          fontSize: fontSize14,
                          color: isLockedOut
                              ? AppColors.disabled
                              : AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 46,
                    child: OutlinedButton.icon(
                      key: const Key('delivery_actions_return_stop_button'),
                      onPressed: controller.backToStopDetails,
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
                        'Back to Stop Details',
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
