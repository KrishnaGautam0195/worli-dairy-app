import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/base_view/base_view.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../../models/delivery_presentation_item.dart';
import '../../widgets/consumer_dashboard_widgets.dart';
import '../../widgets/delivery_ui_widgets.dart';
import 'deliveries_controller.dart';

class ConsumerDeliveriesScreen extends BaseView<ConsumerDeliveriesController> {
  ConsumerDeliveriesScreen({super.key});

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  Widget body(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        const SizedBox(height: 12),
        _buildSectionTabs(),
        const SizedBox(height: 12),
        Expanded(
          child: Obx(() {
            switch (controller.selectedTab.value) {
              case 0:
                return _buildUpcomingTab();
              case 1:
                return _buildHistoryTab();
              default:
                return _buildCalendarTab();
            }
          }),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BaseText(
                    value: 'Orders & Deliveries',
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize20,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  BaseText(
                    value:
                        'View your upcoming deliveries, delivery history, and monthly schedule.',
                    showTranslation: false,
                    style: regularTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 38,
                          child: OutlinedButton.icon(
                            key: const Key('deliveries_addon_button'),
                            onPressed: controller.openOneTimeAddon,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                            ),
                            icon: const Icon(Icons.add_shopping_cart_rounded, size: 16),
                            label: BaseText(
                              value: 'One-Time Add-on',
                              showTranslation: false,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: semiBoldTextStyle(
                                fontSize: fontSize12,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 38,
                          child: OutlinedButton.icon(
                            key: const Key('deliveries_instructions_button'),
                            onPressed: controller.openDeliveryInstructions,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textPrimary,
                              side: const BorderSide(color: AppColors.border),
                              backgroundColor: AppColors.background,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                            ),
                            icon: const Icon(Icons.edit_note_rounded, size: 17),
                            label: BaseText(
                              value: 'Instructions',
                              showTranslation: false,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: semiBoldTextStyle(
                                fontSize: fontSize12,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Obx(
              () => Row(
                children: List.generate(
                  ConsumerDeliveriesController.sectionTabs.length,
                  (index) {
                    final label =
                        ConsumerDeliveriesController.sectionTabs[index];
                    final isSelected = controller.selectedTab.value == index;

                    return Expanded(
                      child: InkWell(
                        key: Key('deliveries_tab_${label.toLowerCase()}'),
                        onTap: () => controller.selectTab(index),
                        borderRadius: BorderRadius.circular(10),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: BaseText(
                            value: label,
                            showTranslation: false,
                            style: semiBoldTextStyle(
                              fontSize: fontSize13,
                              color: isSelected
                                  ? AppColors.surface
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUpcomingTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DeliveryPresentationCard(
                item: DeliveryPresentationItem.upcomingPlaceholder,
                onViewDetails: () => controller.openDeliveryDetails(
                  DeliveryPresentationItem.upcomingPlaceholder,
                ),
              ),
              const SizedBox(height: 16),
              ConsumerDashboardCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          height: 42,
                          width: 42,
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.add_shopping_cart_rounded,
                            size: 20,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              BaseText(
                                value: 'Need an extra item tomorrow?',
                                showTranslation: false,
                                style: boldTextStyle(
                                  fontSize: fontSize15,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              BaseText(
                                value:
                                    'Add a one-time product to tomorrow’s delivery without changing subscriptions.',
                                showTranslation: false,
                                style: regularTextStyle(
                                  fontSize: fontSize12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    AppButton(
                      key: const Key('upcoming_add_onetime_button'),
                      text: 'Add One-Time Item',
                      width: double.infinity,
                      height: 44,
                      borderRadius: 12,
                      backgroundColor: AppColors.primary,
                      textColor: AppColors.surface,
                      onPressed: controller.openOneTimeAddon,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryTab() {
    return Obx(() {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: BaseText(
                        value: 'Status Presentation Placeholders',
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    TextButton(
                      key: const Key('history_toggle_empty_button'),
                      onPressed: controller.toggleEmptyHistoryPreview,
                      child: BaseText(
                        value: controller.showEmptyHistoryPreview.value
                            ? 'Show Placeholders'
                            : 'Empty View',
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (controller.showEmptyHistoryPreview.value)
                  _buildHistoryEmptyState()
                else
                  ...DeliveryPresentationItem.historyStatusPlaceholders.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: DeliveryPresentationCard(
                        item: item,
                        onViewDetails: () =>
                            controller.openDeliveryDetails(item),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildHistoryEmptyState() {
    return ConsumerDashboardCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            height: 56,
            width: 56,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.history_rounded,
              size: 28,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 14),
          BaseText(
            value: 'No Delivery History Yet',
            showTranslation: false,
            textAlign: TextAlign.center,
            style: boldTextStyle(
              fontSize: fontSize17,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          BaseText(
            value:
                'Past delivered, skipped, and unsuccessful delivery records will appear here.',
            showTranslation: false,
            textAlign: TextAlign.center,
            style: regularTextStyle(
              fontSize: fontSize13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarTab() {
    return Obx(
      () => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DeliveryMonthlyCalendar(
                  visibleMonth: controller.visibleMonth.value,
                  selectedDate: controller.selectedCalendarDate.value,
                  sampleDayStatuses:
                      ConsumerDeliveriesController.legendPreviewMarkers,
                  onPreviousMonth: controller.previousMonth,
                  onNextMonth: controller.nextMonth,
                  onSelectDate: controller.selectCalendarDate,
                ),
                const SizedBox(height: 14),
                _buildSelectedDateDetailsCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedDateDetailsCard() {
    final status = controller.selectedDateSampleStatus;

    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              BaseText(
                value: controller.formattedSelectedDate,
                showTranslation: false,
                style: boldTextStyle(
                  fontSize: fontSize16,
                  color: AppColors.textPrimary,
                ),
              ),
              if (status != null) DeliveryStatusBadge(status: status),
            ],
          ),
          const SizedBox(height: 10),
          BaseText(
            value: status?.defaultStatusMessage ??
                'Delivery details placeholder for selected calendar date.',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: OutlinedButton(
                    key: const Key('calendar_view_details_button'),
                    onPressed: controller.openSelectedDateDetails,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: BaseText(
                      value: 'View Details',
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: OutlinedButton(
                    onPressed: controller.openDeliveryInstructions,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.border),
                      backgroundColor: AppColors.background,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: BaseText(
                      value: 'Instructions',
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
