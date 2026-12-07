import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/base_view/base_view.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../widgets/rider_delivery_history_widgets.dart';
import '../../widgets/rider_route_widgets.dart';
import 'delivery_history_controller.dart';

class RiderDeliveryHistoryScreen
    extends BaseView<RiderDeliveryHistoryController> {
  RiderDeliveryHistoryScreen({super.key});

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  PreferredSizeWidget? appBar() {
    return AppBar(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        key: const Key('delivery_history_back_to_dashboard'),
        tooltip: "Back to Today's Route",
        onPressed: controller.returnToDashboard,
        icon: const Icon(
          Icons.arrow_back_rounded,
          color: AppColors.textPrimary,
        ),
      ),
      title: BaseText(
        value: 'Delivery History',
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
        final selectedFilter = controller.selectedFilter.value;
        final customRangeLabel = controller.customRangeLabel.value;
        final isEmpty = controller.showEmptyState.value;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const RiderHistorySummaryCard(),
                  const SizedBox(height: 16),
                  BaseText(
                    value: 'Date Filter (UI Preview)',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  RiderHistoryFilterRow(
                    selectedFilter: selectedFilter,
                    customRangeLabel: customRangeLabel,
                    onSelectFilter: (filter) =>
                        controller.onFilterSelected(context, filter),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: BaseText(
                          value: 'Delivery Records',
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize16,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        key: const Key('rider_history_toggle_empty'),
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
                              ? Icons.list_alt_rounded
                              : Icons.inbox_outlined,
                          size: 17,
                        ),
                        label: Text(
                          isEmpty ? 'Show Records' : 'Empty State',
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
                      icon: Icons.history_toggle_off_rounded,
                      title: 'No delivery history available',
                      description:
                          'Past delivery records for the selected period will '
                          'appear here once deliveries are logged.',
                      badgeText: 'Empty History State Preview',
                    ),
                    const SizedBox(height: 14),
                    AppButton(
                      text: 'Show Sample Records',
                      height: 46,
                      borderRadius: 12,
                      onPressed: controller.toggleEmptyState,
                    ),
                  ] else ...[
                    ...controller.records.map(
                      (record) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: RiderDeliveryHistoryCard(
                          record: record,
                          onTap: () => controller.openRecordDetails(record),
                        ),
                      ),
                    ),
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
