import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/rider_models.dart';
import '../widgets/rider_delivery_actions_widgets.dart';
import '../widgets/rider_route_widgets.dart';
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
        final currentStop = controller.stop.value;
        if (currentStop == null) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: RiderErrorStateCard(
                title: 'Stop Unavailable',
                message:
                    controller.feedbackMessage.value ??
                    'No delivery stop was provided.',
                onRetry: controller.backToStopDetails,
              ),
            ),
          );
        }

        final isLockedOut = controller.isServerLockoutActive;
        final canAct = controller.canPerformDeliveryAction;
        final isSubmitting = controller.isSubmitting.value;
        final queued = controller.activeQueuedEvent;
        final rec = currentStop.deliveryRecord;
        final feedback = controller.feedbackMessage.value;
        final feedbackIsError = controller.feedbackIsError.value;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RiderDeliveryActionSummaryCard(stop: currentStop),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 17,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: BaseText(
                            value:
                                'Server lockout enforced at ${controller.lockoutDisplay}. Pending payment orders can still be delivered.',
                            showTranslation: false,
                            style: mediumTextStyle(
                              fontSize: fontSize12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (isLockedOut) ...[
                    RiderDeliveryLockoutCard(
                      serverMessage: controller.lockoutServerMessage.value,
                      lockoutDisplay: controller.lockoutDisplay.value,
                    ),
                    const SizedBox(height: 12),
                  ] else if (currentStop.fulfillmentStatus ==
                          RiderStopFulfillmentStatus.delivered &&
                      rec != null) ...[
                    RiderDeliverySuccessCard(
                      recordedTimeDisplay: rec.recordedTimeDisplay,
                      proofSummary: rec.hasPhotoProof && rec.hasGpsProof
                          ? 'Photo & GPS'
                          : (rec.hasPhotoProof
                                ? 'Delivery Photo'
                                : (rec.hasGpsProof
                                      ? 'GPS & Timestamp'
                                      : 'Recorded on server')),
                    ),
                    const SizedBox(height: 12),
                  ] else if (currentStop.fulfillmentStatus ==
                          RiderStopFulfillmentStatus.notDelivered &&
                      rec != null) ...[
                    RiderDeliveryNotDeliveredCard(
                      reason: rec.failureReason ?? 'Not specified',
                      note: rec.failureNote,
                      recordedTimeDisplay: rec.recordedTimeDisplay,
                    ),
                    const SizedBox(height: 12),
                  ] else if (!currentStop.isEligibleForDelivery) ...[
                    const RiderRouteMessageStateCard(
                      icon: Icons.block_rounded,
                      title: 'Stop Not Deliverable',
                      description: 'This order was cancelled or released from your route by dispatch.',
                      badgeText: 'Ineligible Stop',
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (queued != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: queued.syncStatus.color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: queued.syncStatus.color.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BaseText(
                            value:
                                'Offline Queue Status: ${queued.syncStatus.label}',
                            showTranslation: false,
                            style: boldTextStyle(
                              fontSize: fontSize13,
                              color: queued.syncStatus.color,
                            ),
                          ),
                          const SizedBox(height: 3),
                          BaseText(
                            value:
                                'Ref: ${queued.clientEventId}\n'
                                '${queued.serverDecisionReason ?? queued.lastErrorMessage ?? 'Awaiting network upload & server reconciliation.'}',
                            showTranslation: false,
                            style: regularTextStyle(
                              fontSize: fontSize12,
                              color: AppColors.textPrimary,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (feedback != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color:
                            (feedbackIsError
                                    ? AppColors.notDelivered
                                    : AppColors.primary)
                                .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              (feedbackIsError
                                      ? AppColors.notDelivered
                                      : AppColors.primary)
                                  .withValues(alpha: 0.4),
                        ),
                      ),
                      child: BaseText(
                        value: feedback,
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize13,
                          color: feedbackIsError
                              ? AppColors.notDelivered
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  SizedBox(
                    height: 54,
                    child: ElevatedButton.icon(
                      key: const Key('mark_as_delivered_button'),
                      onPressed: canAct
                          ? controller.openMarkDeliveredWithProof
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.delivered,
                        disabledBackgroundColor: AppColors.border,
                        foregroundColor: AppColors.surface,
                        disabledForegroundColor: AppColors.textSecondary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.verified_outlined, size: 22),
                      label: BaseText(
                        value: 'Capture Proof & Mark Delivered',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize15,
                          color: canAct
                              ? AppColors.surface
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 54,
                    child: OutlinedButton.icon(
                      key: const Key('mark_as_not_delivered_button'),
                      onPressed: canAct
                          ? controller.openNotDeliveredSheet
                          : null,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.notDelivered,
                        disabledForegroundColor: AppColors.textSecondary,
                        side: BorderSide(
                          color: canAct
                              ? AppColors.notDelivered
                              : AppColors.border,
                          width: 1.4,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.cancel_outlined, size: 22),
                      label: BaseText(
                        value: isSubmitting
                            ? 'Submitting...'
                            : 'Mark as Not Delivered',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize15,
                          color: canAct
                              ? AppColors.notDelivered
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton.icon(
                    key: const Key('delivery_actions_return_stop_details'),
                    onPressed: controller.backToStopDetails,
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    label: BaseText(
                      value: 'Return to Stop Details',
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
