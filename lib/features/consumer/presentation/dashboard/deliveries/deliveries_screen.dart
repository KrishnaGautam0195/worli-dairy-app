import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/base_view/base_view.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../../models/consumer_models.dart';
import '../../widgets/consumer_dashboard_widgets.dart';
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
            if (controller.isLoading.value && controller.orders.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            if (controller.errorMessage.value != null &&
                controller.orders.isEmpty) {
              return _buildErrorState(controller.errorMessage.value!);
            }

            final visible = controller.selectedTab.value == 0
                ? controller.upcomingOrders
                : controller.pastOrAllOrders;

            if (visible.isEmpty) {
              return _buildEmptyState(
                isUpcomingTab: controller.selectedTab.value == 0,
              );
            }

            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: controller.loadOrders,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: visible.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final order = visible[index];
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: _buildOrderCard(order),
                    ),
                  );
                },
              ),
            );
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
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                          value: 'Fulfillment and payment status are tracked separately.',
                          showTranslation: false,
                          style: regularTextStyle(
                            fontSize: fontSize12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    key: const Key('deliveries_addon_button'),
                    onPressed: controller.openOneTimeAddon,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.add_shopping_cart_rounded, size: 16),
                    label: const Text('Add-on'),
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
          child: Obx(
            () => Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: List.generate(
                  ConsumerDeliveriesController.sectionTabs.length,
                  (index) {
                    final selected = controller.selectedTab.value == index;
                    return Expanded(
                      child: InkWell(
                        key: Key('deliveries_tab_$index'),
                        onTap: () => controller.selectTab(index),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: BaseText(
                            value:
                                ConsumerDeliveriesController.sectionTabs[index],
                            showTranslation: false,
                            textAlign: TextAlign.center,
                            style: semiBoldTextStyle(
                              fontSize: fontSize13,
                              color: selected
                                  ? AppColors.surface
                                  : AppColors.textPrimary,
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

  Widget _buildOrderCard(ConsumerOrder order) {
    final showDue =
        order.amountDuePaise > 0 &&
        order.paymentStatus != OrderPaymentStatus.notRequired;

    return ConsumerDashboardCard(
      child: InkWell(
        key: Key('order_card_${order.id}'),
        onTap: () => controller.openOrderDetails(order),
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BaseText(
                        value: order.productName,
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize16,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      BaseText(
                        value:
                            '${IstTimeUtils.formatDisplayDate(order.deliveryDate)}  •  Qty ${order.quantity} ${order.productUnit}  •  ${order.sourceLabel}',
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                BaseText(
                  value: InrFormatter.formatPaise(order.totalAmountPaise),
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize15,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _statusChip(
                  'Fulfillment: ${order.fulfillmentStatus.label}',
                  order.fulfillmentStatus.color,
                ),
                _statusChip(
                  'Payment: ${order.paymentStatus.label}',
                  order.paymentStatus.color,
                ),
                if (showDue)
                  _statusChip(
                    'Due: ${InrFormatter.formatPaise(order.amountDuePaise)}',
                    AppColors.warning,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: BaseText(
        value: label,
        showTranslation: false,
        style: semiBoldTextStyle(fontSize: fontSize11, color: color),
      ),
    );
  }

  Widget _buildErrorState(String msg) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConsumerDashboardCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 36,
                color: AppColors.error,
              ),
              const SizedBox(height: 10),
              BaseText(
                value: msg,
                showTranslation: false,
                textAlign: TextAlign.center,
                style: regularTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              AppButton(
                text: 'Retry',
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                borderRadius: 12,
                backgroundColor: AppColors.primary,
                textColor: AppColors.surface,
                onPressed: controller.loadOrders,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState({required bool isUpcomingTab}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConsumerDashboardCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.receipt_long_outlined,
                size: 36,
                color: AppColors.primary,
              ),
              const SizedBox(height: 12),
              BaseText(
                value: isUpcomingTab ? 'No Upcoming Orders' : 'No Orders Yet',
                showTranslation: false,
                style: boldTextStyle(
                  fontSize: fontSize16,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              BaseText(
                value: isUpcomingTab
                    ? 'You have no upcoming scheduled deliveries right now.'
                    : 'Your placed, delivered, and cancelled orders will appear here.',
                showTranslation: false,
                textAlign: TextAlign.center,
                style: regularTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
