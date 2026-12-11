import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/base_view/base_view.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../widgets/rider_load_summary_widgets.dart';
import '../../widgets/rider_route_widgets.dart';
import 'load_summary_controller.dart';

class RiderLoadSummaryScreen extends BaseView<RiderLoadSummaryController> {
  RiderLoadSummaryScreen({super.key});

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  PreferredSizeWidget? appBar() {
    return AppBar(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        key: const Key('load_summary_back_to_dashboard'),
        tooltip: "Back to Today's Route",
        onPressed: controller.returnToDashboard,
        icon: const Icon(
          Icons.arrow_back_rounded,
          color: AppColors.textPrimary,
        ),
      ),
      title: BaseText(
        value: 'Load Summary',
        showTranslation: false,
        style: boldTextStyle(
          fontSize: fontSize22,
          color: AppColors.textPrimary,
        ),
      ),
      actions: [
        IconButton(
          key: const Key('load_summary_refresh_button'),
          tooltip: 'Refresh Load',
          onPressed: controller.refreshLoad,
          icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
        ),
      ],
    );
  }

  @override
  Widget body(BuildContext context) {
    return SafeArea(
      top: false,
      child: Obx(() {
        final isLoading = controller.isLoading;
        final error = controller.errorMessage;
        final snapshot = controller.snapshot;
        final loadResult = controller.loadResult;
        final items = controller.items;
        // Read observable set length to subscribe Obx to checklist toggles.
        final _ = controller.collectedKeys.length;

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: controller.refreshLoad,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isLoading && snapshot == null)
                      const RiderLoadLoadingPlaceholder()
                    else if (error != null && snapshot == null)
                      RiderErrorStateCard(
                        title: 'Unable to Calculate Load',
                        message: error,
                        onRetry: controller.refreshLoad,
                      )
                    else ...[
                      RiderLoadOverviewCard(
                        dateLabel: controller.deliveryDateLabel,
                        loadResult: loadResult,
                      ),
                      const SizedBox(height: 14),
                      if (loadResult.hasIncompleteData &&
                          loadResult.incompleteDataReason != null) ...[
                        RiderLoadIncompleteDataBanner(
                          message: loadResult.incompleteDataReason!,
                        ),
                        const SizedBox(height: 14),
                      ],
                      if (items.isNotEmpty) ...[
                        RiderChecklistSummaryCard(
                          collectedCount: controller.collectedCount,
                          pendingCount: controller.pendingCount,
                        ),
                        const SizedBox(height: 18),
                        BaseText(
                          value: 'Product-Wise Load List',
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize16,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...items.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: RiderLoadProductCard(
                              item: item,
                              isCollected: controller.isCollected(item.key),
                              onToggleCollected: () =>
                                  controller.toggleItemCollected(item.key),
                            ),
                          ),
                        ),
                      ] else ...[
                        RiderRouteMessageStateCard(
                          icon: Icons.inventory_2_outlined,
                          title: snapshot?.hasAssignedRoute == true
                              ? 'No eligible products in load'
                              : 'No route assigned',
                          description: snapshot?.hasAssignedRoute == true
                              ? 'All stops on today\'s route were cancelled, released, or have no deliverable quantities.'
                              : 'Hub stock quantities will be calculated automatically once your daily route is assigned.',
                          badgeText: '0 Required Products',
                        ),
                      ],
                    ],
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
