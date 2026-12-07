import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/base_view/base_view.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../../models/rider_route_presentation_item.dart';
import '../../widgets/rider_route_widgets.dart';
import 'todays_route_controller.dart';

class RiderTodaysRouteScreen extends BaseView<RiderTodaysRouteController> {
  RiderTodaysRouteScreen({super.key});

  @override
  PreferredSizeWidget? appBar() => AppBar(
    backgroundColor: AppColors.background,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    automaticallyImplyLeading: false,
    title: BaseText(
      value: 'Today\'s Route',
      style: boldTextStyle(
        fontSize: fontSize22,
        color: AppColors.textPrimary,
      ),
    ),
    actions: [
      Padding(
        padding: const EdgeInsets.only(right: 16),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(999),
            ),
            child: BaseText(
              value: controller.currentDatePlaceholder,
              style: boldTextStyle(
                fontSize: fontSize12,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    ],
  );

  @override
  Widget body(BuildContext context) {
    return SafeArea(
      top: false,
      child: Obx(() {
        final activeState = controller.viewState.value;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _StatePreviewSelector(
                    activeState: activeState,
                    onSelected: controller.setViewState,
                  ),
                  const SizedBox(height: 14),
                  _buildStateContent(activeState),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildStateContent(RiderRouteViewState state) {
    switch (state) {
      case RiderRouteViewState.loading:
        return const RiderRouteLoadingPlaceholder();
      case RiderRouteViewState.noRoute:
        return const RiderRouteMessageStateCard(
          icon: Icons.route_outlined,
          title: 'No route assigned',
          description:
              'Assigned morning delivery routes and customer stops will '
              'appear here once published for your shift.',
          badgeText: 'Waiting for route assignment',
        );
      case RiderRouteViewState.noStops:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RiderRouteProgressCard(
              routeName: controller.routeName,
              datePlaceholder: controller.currentDatePlaceholder,
            ),
            const SizedBox(height: 14),
            const RiderRouteMessageStateCard(
              icon: Icons.local_shipping_outlined,
              title: 'No delivery stops available',
              description:
                  'There are no scheduled delivery stops on this route for '
                  'today.',
              badgeText: 'Empty Stops List Placeholder',
            ),
          ],
        );
      case RiderRouteViewState.stops:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RiderRouteProgressCard(
              routeName: controller.routeName,
              datePlaceholder: controller.currentDatePlaceholder,
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: BaseText(
                    value: 'Delivery Stops (Sample UI Data)',
                    style: boldTextStyle(
                      fontSize: fontSize16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                BaseText(
                  value: '${controller.sampleStops.length} samples',
                  style: semiBoldTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            BaseText(
              value:
                  'Ordered static stop sequence for early-morning route preview.',
              style: regularTextStyle(
                fontSize: fontSize13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            ...controller.sampleStops.map(
              (stop) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: RiderStopCard(
                  stop: stop,
                  onViewDetails: () => controller.openStopDetails(stop),
                  onOpenMaps: () => controller.openInMaps(stop),
                ),
              ),
            ),
          ],
        );
    }
  }
}

/// Local UI selector so all empty, loading, and populated route states can be previewed.
class _StatePreviewSelector extends StatelessWidget {
  const _StatePreviewSelector({
    required this.activeState,
    required this.onSelected,
  });

  final RiderRouteViewState activeState;
  final ValueChanged<RiderRouteViewState> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BaseText(
          value: 'UI State Preview',
          style: semiBoldTextStyle(
            fontSize: fontSize11,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: RiderRouteViewState.values.map((state) {
            final isSelected = state == activeState;
            return InkWell(
              onTap: () => onSelected(state),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: BaseText(
                  value: state.label,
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
      ],
    );
  }
}
