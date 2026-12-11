import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../widgets/rider_route_widgets.dart';
import '../widgets/rider_stop_details_widgets.dart';
import 'stop_details_controller.dart';

class RiderStopDetailsScreen extends BaseView<RiderStopDetailsController> {
  RiderStopDetailsScreen({super.key});

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  PreferredSizeWidget? appBar() => AppBar(
    backgroundColor: AppColors.background,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    leading: IconButton(
      key: const Key('stop_details_appbar_back'),
      tooltip: "Back to Today's Route",
      onPressed: controller.backToTodaysRoute,
      icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
    ),
    title: BaseText(
      value: 'Stop Details',
      showTranslation: false,
      style: boldTextStyle(fontSize: fontSize22, color: AppColors.textPrimary),
    ),
    actions: [
      IconButton(
        key: const Key('stop_details_refresh_button'),
        tooltip: 'Refresh Stop',
        onPressed: controller.refreshStop,
        icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
      ),
    ],
  );

  @override
  Widget body(BuildContext context) {
    return SafeArea(
      top: false,
      child: Obx(() {
        final currentStop = controller.stop.value;
        final isLoading = controller.isLoading.value;
        final error = controller.errorMessage.value;
        final queued = controller.queuedEvent;

        if (isLoading && currentStop == null) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: RiderRouteLoadingPlaceholder(),
          );
        }

        if (currentStop == null) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: RiderErrorStateCard(
                title: 'Stop Unavailable',
                message: error ?? 'Could not load stop details.',
                onRetry: controller.refreshStop,
              ),
            ),
          );
        }

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: controller.refreshStop,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (queued != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: queued.syncStatus.color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: queued.syncStatus.color.withValues(
                              alpha: 0.4,
                            ),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              queued.syncStatus.icon,
                              size: 18,
                              color: queued.syncStatus.color,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: BaseText(
                                value:
                                    'Offline Event (${queued.syncStatus.label}): '
                                    '${queued.serverDecisionReason ?? 'Not finalized on server until synced & reconciled.'}',
                                showTranslation: false,
                                style: semiBoldTextStyle(
                                  fontSize: fontSize12,
                                  color: AppColors.textPrimary,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    RiderStopCustomerCard(
                      stop: currentStop,
                      onCallCustomer: currentStop.customerPhone != null
                          ? controller.callCustomer
                          : null,
                    ),
                    const SizedBox(height: 12),
                    RiderStopInstructionsCard(
                      instruction: currentStop.deliveryInstructions,
                    ),
                    const SizedBox(height: 12),
                    RiderStopProductsCard(stop: currentStop),
                    const SizedBox(height: 12),
                    RiderStopDeliveryInfoCard(
                      stop: currentStop,
                      lockoutDisplay: controller.lockoutDisplay.value,
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 50,
                      child: OutlinedButton.icon(
                        key: const Key('stop_details_open_maps_button'),
                        onPressed: controller.openInMaps,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(
                            color: AppColors.primary,
                            width: 1.3,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.directions_outlined, size: 20),
                        label: BaseText(
                          value: 'Open in Maps',
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize15,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    AppButton(
                      key: const Key('stop_details_delivery_actions_button'),
                      text: currentStop.isEligibleForDelivery
                          ? 'Delivery Actions'
                          : 'View Delivery Outcome',
                      height: 50,
                      borderRadius: 14,
                      onPressed: controller.openDeliveryActions,
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 46,
                      child: TextButton.icon(
                        key: const Key('stop_details_back_to_route_button'),
                        onPressed: controller.backToTodaysRoute,
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                        label: BaseText(
                          value: "Back to Today's Route",
                          showTranslation: false,
                          style: semiBoldTextStyle(
                            fontSize: fontSize14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
