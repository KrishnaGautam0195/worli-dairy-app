import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/base_view/base_view.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../../models/rider_models.dart';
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
      value: "Today's Route",
      showTranslation: false,
      style: boldTextStyle(fontSize: fontSize22, color: AppColors.textPrimary),
    ),
    actions: [
      IconButton(
        key: const Key('todays_route_refresh_button'),
        tooltip: 'Refresh Route',
        onPressed: controller.refreshRoute,
        icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
      ),
      Padding(
        padding: const EdgeInsets.only(right: 16),
        child: Center(
          child: Obx(
            () => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(999),
              ),
              child: BaseText(
                value: controller.routeDateBadge,
                showTranslation: false,
                style: boldTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.textPrimary,
                ),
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
        final isLoading = controller.isLoading;
        final error = controller.errorMessage;
        final snapshot = controller.snapshot;

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: controller.refreshRoute,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: _buildBody(
                  isLoading: isLoading,
                  error: error,
                  snapshot: snapshot,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildBody({
    required bool isLoading,
    required String? error,
    required RiderRouteSnapshot? snapshot,
  }) {
    if (isLoading && snapshot == null) {
      return const RiderRouteLoadingPlaceholder();
    }

    if (error != null && snapshot == null) {
      return RiderErrorStateCard(
        title: "Couldn't Load Today's Route",
        message: error,
        onRetry: controller.refreshRoute,
      );
    }

    if (snapshot == null || !snapshot.hasAssignedRoute) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (error != null) ...[
            RiderErrorStateCard(
              title: 'Refresh Issue',
              message: error,
              onRetry: controller.refreshRoute,
            ),
            const SizedBox(height: 12),
          ],
          if (snapshot != null) ...[
            RiderRouteProgressCard(snapshot: snapshot),
            const SizedBox(height: 14),
          ],
          const RiderRouteMessageStateCard(
            icon: Icons.route_outlined,
            title: 'No route assigned',
            description: 'No active morning delivery route has been assigned for today. Pull down or tap refresh once dispatch publishes your route.',
            badgeText: 'Waiting for Dispatch Assignment',
          ),
        ],
      );
    }

    final stops = controller.stops;
    if (stops.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RiderRouteProgressCard(snapshot: snapshot),
          const SizedBox(height: 14),
          const RiderRouteMessageStateCard(
            icon: Icons.local_shipping_outlined,
            title: 'No delivery stops available',
            description: 'Your assigned route currently has no delivery stops scheduled.',
            badgeText: '0 Stops Scheduled',
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (error != null) ...[
          RiderErrorStateCard(
            title: 'Showing Last Loaded Route',
            message: error,
            onRetry: controller.refreshRoute,
          ),
          const SizedBox(height: 12),
        ],
        RiderRouteProgressCard(snapshot: snapshot),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: BaseText(
                value: 'Delivery Stops (Dispatch Order)',
                showTranslation: false,
                style: boldTextStyle(
                  fontSize: fontSize16,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            BaseText(
              value: '${stops.length} stops',
              showTranslation: false,
              style: semiBoldTextStyle(
                fontSize: fontSize12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        BaseText(
          value: 'Ordered strictly by backend sequence_no. Pending payment orders remain deliverable.',
          showTranslation: false,
          style: regularTextStyle(
            fontSize: fontSize12,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        ...stops.map(
          (stop) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: RiderStopCard(
              stop: stop,
              localQueuedEvent: controller.queuedEventForStop(stop.stopId),
              onViewDetails: () => controller.openStopDetails(stop),
              onOpenMaps: () => controller.openInMaps(stop),
            ),
          ),
        ),
      ],
    );
  }
}
