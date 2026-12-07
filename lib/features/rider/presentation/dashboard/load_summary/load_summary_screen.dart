import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/base_view/base_view.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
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
    );
  }

  @override
  Widget body(BuildContext context) {
    return SafeArea(
      top: false,
      child: Obx(() {
        final isEmpty = controller.showEmptyState.value;
        final collectedCount = controller.collectedCount;
        final pendingCount = controller.pendingCount;
        // Read observable set length to subscribe Obx to checklist toggles.
        final _ = controller.collectedIds.length;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RiderLoadOverviewCard(
                    datePlaceholder: controller.deliveryDatePlaceholder,
                  ),
                  const SizedBox(height: 14),
                  RiderChecklistSummaryCard(
                    collectedCount: collectedCount,
                    pendingCount: pendingCount,
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: BaseText(
                          value: 'Product-Wise Load List',
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize16,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        key: const Key('rider_load_toggle_empty'),
                        onPressed: controller.toggleEmptyState,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                        ),
                        icon: Icon(
                          isEmpty
                              ? Icons.inventory_2_rounded
                              : Icons.inbox_outlined,
                          size: 17,
                        ),
                        label: Text(
                          isEmpty ? 'Show Load' : 'Empty State',
                          style: semiBoldTextStyle(
                            fontSize: fontSize12,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (isEmpty) ...[
                    const RiderRouteMessageStateCard(
                      icon: Icons.inventory_2_outlined,
                      title: 'No load summary available',
                      description:
                          'Assigned hub stock quantities for today\'s shift will '
                          'appear here once your route load sheet is generated.',
                      badgeText: 'Empty Load State Preview',
                    ),
                    const SizedBox(height: 14),
                    AppButton(
                      text: 'Show Sample Load',
                      height: 46,
                      borderRadius: 12,
                      onPressed: controller.toggleEmptyState,
                    ),
                  ] else ...[
                    ...controller.items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: RiderLoadProductCard(
                          item: item,
                          isCollected: controller.isCollected(item.id),
                          onToggleCollected: () =>
                              controller.toggleItemCollected(item.id),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const RiderHubImportantInfoCard(),
                  ],
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
