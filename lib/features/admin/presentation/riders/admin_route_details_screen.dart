import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../admin_navigation/admin_layout.dart';
import '../../models/admin_dashboard_models.dart';
import 'models/admin_rider_route_model.dart';
import 'models/admin_rider_route_store.dart';
import 'widgets/rider_status_badge.dart';
import 'widgets/route_form_dialog.dart';

/// Dedicated Route Details screen displaying ordered delivery stops and local stop reordering.
class AdminRouteDetailsScreen extends StatelessWidget {
  const AdminRouteDetailsScreen({
    super.key,
    required this.routeId,
    required this.store,
  });

  final String routeId;
  final AdminRiderRouteStore store;

  Future<void> _editRoute(BuildContext context, AdminRouteModel route) async {
    final result = await showDialog<RouteFormResult>(
      context: context,
      builder: (_) => RouteFormDialog(
        initialRoute: route,
        activeRiders: store.activeRiders,
        allCustomers: store.allCustomers,
      ),
    );

    if (!context.mounted || result == null) return;
    store.updateRoute(
      route.copyWith(
        name: result.name,
        deliveryArea: result.deliveryArea,
        assignedRiderId: result.assignedRiderId,
        clearAssignedRider: result.assignedRiderId == null,
        orderedCustomerIds: result.orderedCustomerIds,
        status: result.status,
      ),
    );
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${result.name} updated successfully.'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _confirmRemoveStop(
    BuildContext context,
    AdminRouteModel route,
    String customerId,
    String customerName,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: BaseText(
          value: 'Remove Stop from Route',
          showTranslation: false,
          style: boldTextStyle(
            fontSize: fontSize18,
            color: AppColors.textPrimary,
          ),
        ),
        content: BaseText(
          value: 'Remove $customerName ($customerId) from ${route.name}?',
          showTranslation: false,
          style: regularTextStyle(
            fontSize: fontSize13,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: BaseText(
              value: 'Cancel',
              showTranslation: false,
              style: mediumTextStyle(
                fontSize: fontSize13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          AppButton(
            text: 'Remove',
            width: 112,
            height: 40,
            borderRadius: 12,
            backgroundColor: AppColors.error,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );

    if (!context.mounted || confirmed != true) return;
    store.removeStopFromRoute(routeId: route.id, customerId: customerId);
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      activeSection: AdminNavSection.riders,
      onSelectSection: (section) {
        if (section == AdminNavSection.riders) {
          Navigator.of(context).pop();
          return;
        }
        Get.toNamed(section.route);
      },
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final route = store.findRouteById(routeId);
          if (route == null) {
            return Center(
              child: BaseText(
                value: 'Route record not found.',
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize15,
                  color: AppColors.textSecondary,
                ),
              ),
            );
          }

          final rider = store.findRiderById(route.assignedRiderId);
          final stops = store.customersOnRoute(route);

          return LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 640;

              return SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            key: const Key('admin_route_details_back'),
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            label: BaseText(
                              value: 'Back to Riders & Routes',
                              showTranslation: false,
                              style: semiBoldTextStyle(
                                fontSize: fontSize13,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: EdgeInsets.all(isMobile ? 16 : 22),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Wrap(
                            spacing: 14,
                            runSpacing: 12,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      BaseText(
                                        value: route.name,
                                        showTranslation: false,
                                        style: boldTextStyle(
                                          fontSize: isMobile
                                              ? fontSize19
                                              : fontSize22,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      RiderRouteStatusPill(
                                        label: route.status.label,
                                        isPositive: route.isActive,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  BaseText(
                                    value:
                                        '${route.id} • ${route.deliveryArea} • Rider: ${rider?.name ?? 'Unassigned'} • ${stops.length} stops',
                                    showTranslation: false,
                                    style: mediumTextStyle(
                                      fontSize: fontSize13,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              AppButton(
                                key: const Key('admin_route_details_edit_btn'),
                                text: 'Edit Route & Stops',
                                leadingIcon: const Icon(
                                  Icons.edit_outlined,
                                  size: 17,
                                  color: AppColors.surface,
                                ),
                                onPressed: () => _editRoute(context, route),
                                height: 42,
                                borderRadius: 12,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              BaseText(
                                value:
                                    'Ordered Stop Sequence (${stops.length} Stops)',
                                showTranslation: false,
                                style: boldTextStyle(
                                  fontSize: fontSize17,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              BaseText(
                                value:
                                    'Admin planning order only (reorder stops locally with Up / Down controls).',
                                showTranslation: false,
                                style: regularTextStyle(
                                  fontSize: fontSize12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 14),
                              if (stops.isEmpty)
                                Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: BaseText(
                                    value:
                                        'No stops assigned to this route yet. Click Edit Route & Stops to add customers.',
                                    showTranslation: false,
                                    textAlign: TextAlign.center,
                                    style: regularTextStyle(
                                      fontSize: fontSize13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                )
                              else
                                Column(
                                  children: stops.asMap().entries.map((entry) {
                                    final index = entry.key;
                                    final customer = entry.value;
                                    final stopNumber = index + 1;

                                    return Container(
                                      key: Key(
                                        'admin_route_stop_${customer.id}',
                                      ),
                                      margin: const EdgeInsets.only(bottom: 10),
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: AppColors.background,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: AppColors.border,
                                        ),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            width: 40,
                                            height: 40,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: AppColors.primary,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: BaseText(
                                              value: '#$stopNumber',
                                              showTranslation: false,
                                              style: boldTextStyle(
                                                fontSize: fontSize13,
                                                color: AppColors.surface,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                BaseText(
                                                  value:
                                                      '${customer.name} (${customer.id})',
                                                  showTranslation: false,
                                                  style: boldTextStyle(
                                                    fontSize: fontSize14,
                                                    color:
                                                        AppColors.textPrimary,
                                                  ),
                                                ),
                                                const SizedBox(height: 3),
                                                BaseText(
                                                  value: customer.address,
                                                  showTranslation: false,
                                                  style: regularTextStyle(
                                                    fontSize: fontSize12,
                                                    color:
                                                        AppColors.textSecondary,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                BaseText(
                                                  value:
                                                      'Area: ${customer.area}',
                                                  showTranslation: false,
                                                  style: mediumTextStyle(
                                                    fontSize: fontSize11,
                                                    color: AppColors.primary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                key: Key(
                                                  'admin_route_stop_up_${customer.id}',
                                                ),
                                                tooltip: 'Move stop up',
                                                onPressed: index == 0
                                                    ? null
                                                    : () => store.moveRouteStop(
                                                        routeId: route.id,
                                                        oldIndex: index,
                                                        newIndex: index - 1,
                                                      ),
                                                icon: const Icon(
                                                  Icons.arrow_upward_rounded,
                                                  size: 18,
                                                ),
                                              ),
                                              IconButton(
                                                key: Key(
                                                  'admin_route_stop_down_${customer.id}',
                                                ),
                                                tooltip: 'Move stop down',
                                                onPressed:
                                                    index == stops.length - 1
                                                    ? null
                                                    : () => store.moveRouteStop(
                                                        routeId: route.id,
                                                        oldIndex: index,
                                                        newIndex: index + 1,
                                                      ),
                                                icon: const Icon(
                                                  Icons.arrow_downward_rounded,
                                                  size: 18,
                                                ),
                                              ),
                                              IconButton(
                                                key: Key(
                                                  'admin_route_stop_remove_${customer.id}',
                                                ),
                                                tooltip:
                                                    'Remove stop from route',
                                                onPressed: () =>
                                                    _confirmRemoveStop(
                                                      context,
                                                      route,
                                                      customer.id,
                                                      customer.name,
                                                    ),
                                                icon: const Icon(
                                                  Icons.delete_outline_rounded,
                                                  size: 19,
                                                  color: AppColors.error,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
