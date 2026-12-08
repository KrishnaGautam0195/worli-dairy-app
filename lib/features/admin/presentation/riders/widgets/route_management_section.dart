import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_rider_route_model.dart';
import '../models/admin_rider_route_store.dart';
import 'rider_status_badge.dart';

/// Route Management tab listing routes with actions for stops, editing, and status.
class RouteManagementSection extends StatelessWidget {
  const RouteManagementSection({
    super.key,
    required this.store,
    required this.isDesktop,
    required this.onCreateRoute,
    required this.onEditRoute,
    required this.onViewRouteDetails,
    required this.onToggleRouteStatus,
  });

  final AdminRiderRouteStore store;
  final bool isDesktop;
  final VoidCallback onCreateRoute;
  final ValueChanged<AdminRouteModel> onEditRoute;
  final ValueChanged<AdminRouteModel> onViewRouteDetails;
  final ValueChanged<AdminRouteModel> onToggleRouteStatus;

  @override
  Widget build(BuildContext context) {
    final routes = store.allRoutes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BaseText(
                    value: 'Delivery Route Planning',
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize17,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  BaseText(
                    value:
                        '${routes.length} planned routes • Assign active riders and organize customer stops',
                    showTranslation: false,
                    style: regularTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              AppButton(
                key: const Key('admin_create_route_button'),
                text: 'Create Route',
                leadingIcon: const Icon(
                  Icons.add_road_rounded,
                  size: 18,
                  color: AppColors.surface,
                ),
                onPressed: onCreateRoute,
                height: 44,
                borderRadius: 12,
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (routes.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Center(
              child: BaseText(
                value: 'No routes created yet. Click Create Route to add one.',
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          )
        else if (isDesktop)
          _buildDesktopTable(routes)
        else
          Column(
            children: routes
                .map(
                  (route) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildMobileCard(route),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }

  Widget _buildDesktopTable(List<AdminRouteModel> routes) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tableWidth = constraints.maxWidth < 960
              ? 960.0
              : constraints.maxWidth;

          return ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: tableWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      color: AppColors.background,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          SizedBox(width: 112, child: _header('Route ID')),
                          Expanded(flex: 3, child: _header('Route Name')),
                          Expanded(flex: 2, child: _header('Delivery Area')),
                          Expanded(flex: 2, child: _header('Assigned Rider')),
                          SizedBox(width: 118, child: _header('Stops')),
                          SizedBox(width: 110, child: _header('Status')),
                          SizedBox(
                            width: 164,
                            child: _header('Actions', alignEnd: true),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    ...routes.asMap().entries.map((entry) {
                      final index = entry.key;
                      final route = entry.value;
                      final rider = store.findRiderById(route.assignedRiderId);

                      return InkWell(
                        key: Key('admin_route_row_${route.id}'),
                        onTap: () => onViewRouteDetails(route),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            border: index == routes.length - 1
                                ? null
                                : const Border(
                                    bottom: BorderSide(color: AppColors.border),
                                  ),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 112,
                                child: BaseText(
                                  value: route.id,
                                  showTranslation: false,
                                  style: semiBoldTextStyle(
                                    fontSize: fontSize12,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: BaseText(
                                  value: route.name,
                                  showTranslation: false,
                                  style: boldTextStyle(
                                    fontSize: fontSize14,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: BaseText(
                                  value: route.deliveryArea,
                                  showTranslation: false,
                                  style: mediumTextStyle(
                                    fontSize: fontSize13,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: BaseText(
                                  value: rider == null
                                      ? 'Unassigned'
                                      : rider.isActive
                                      ? rider.name
                                      : '${rider.name} (Inactive)',
                                  showTranslation: false,
                                  style: semiBoldTextStyle(
                                    fontSize: fontSize13,
                                    color: rider == null
                                        ? AppColors.textSecondary
                                        : AppColors.primary,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 118,
                                child: BaseText(
                                  value:
                                      '${route.orderedCustomerIds.length} stops',
                                  showTranslation: false,
                                  style: semiBoldTextStyle(
                                    fontSize: fontSize13,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 110,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: RiderRouteStatusPill(
                                    label: route.status.label,
                                    isPositive: route.isActive,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 164,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    IconButton(
                                      key: Key(
                                        'admin_route_stops_${route.id}',
                                      ),
                                      tooltip: 'View ordered stops',
                                      onPressed: () =>
                                          onViewRouteDetails(route),
                                      icon: const Icon(
                                        Icons.format_list_numbered_rounded,
                                        size: 19,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    IconButton(
                                      key: Key('admin_route_edit_${route.id}'),
                                      tooltip: 'Edit route',
                                      onPressed: () => onEditRoute(route),
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 19,
                                        color: AppColors.info,
                                      ),
                                    ),
                                    Switch.adaptive(
                                      key: Key(
                                        'admin_route_toggle_${route.id}',
                                      ),
                                      value: route.isActive,
                                      activeThumbColor: AppColors.surface,
                                      activeTrackColor: AppColors.primary,
                                      onChanged: (_) =>
                                          onToggleRouteStatus(route),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMobileCard(AdminRouteModel route) {
    final rider = store.findRiderById(route.assignedRiderId);

    return InkWell(
      key: Key('admin_route_card_${route.id}'),
      onTap: () => onViewRouteDetails(route),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BaseText(
                        value: route.name,
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      BaseText(
                        value: '${route.id} • ${route.deliveryArea}',
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                RiderRouteStatusPill(
                  label: route.status.label,
                  isPositive: route.isActive,
                ),
              ],
            ),
            const SizedBox(height: 10),
            BaseText(
              value:
                  'Rider: ${rider?.name ?? 'Unassigned'} • ${route.orderedCustomerIds.length} stops',
              showTranslation: false,
              style: mediumTextStyle(
                fontSize: fontSize12,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: () => onViewRouteDetails(route),
                  child: BaseText(
                    value: 'View Stops',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                OutlinedButton(
                  onPressed: () => onEditRoute(route),
                  child: BaseText(
                    value: 'Edit',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Switch.adaptive(
                  value: route.isActive,
                  activeThumbColor: AppColors.surface,
                  activeTrackColor: AppColors.primary,
                  onChanged: (_) => onToggleRouteStatus(route),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(String text, {bool alignEnd = false}) {
    return BaseText(
      value: text,
      showTranslation: false,
      textAlign: alignEnd ? TextAlign.right : TextAlign.left,
      style: boldTextStyle(
        fontSize: fontSize12,
        color: AppColors.textSecondary,
      ),
    );
  }
}
