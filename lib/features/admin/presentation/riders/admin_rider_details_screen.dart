import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../admin_navigation/admin_layout.dart';
import '../../models/admin_dashboard_models.dart';
import 'admin_route_details_screen.dart';
import 'models/admin_rider_route_model.dart';
import 'models/admin_rider_route_store.dart';
import 'widgets/rider_form_dialog.dart';
import 'widgets/rider_status_badge.dart';

/// Dedicated Admin Rider Details screen displaying profile, route, and assigned customers.
class AdminRiderDetailsScreen extends StatelessWidget {
  const AdminRiderDetailsScreen({
    super.key,
    required this.riderId,
    required this.store,
  });

  final String riderId;
  final AdminRiderRouteStore store;

  Future<void> _editRider(BuildContext context, AdminRiderModel rider) async {
    final result = await showDialog<RiderFormResult>(
      context: context,
      builder: (_) => RiderFormDialog(initialRider: rider),
    );

    if (!context.mounted || result == null) return;
    store.updateRider(
      rider.copyWith(
        name: result.name,
        phone: result.phone,
        email: result.email,
        clearEmail: result.email == null,
        assignedArea: result.assignedArea,
        address: result.address,
        clearAddress: result.address == null,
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

  Future<void> _toggleStatus(
    BuildContext context,
    AdminRiderModel rider,
  ) async {
    final confirmed = await confirmStatusChangeDialog(
      context: context,
      entityLabel: 'Rider',
      name: rider.name,
      currentlyActive: rider.isActive,
    );
    if (!context.mounted || !confirmed) return;

    final updated = store.toggleRiderStatus(rider.id);
    if (updated == null) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${updated.name} marked as ${updated.status.label}.'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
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
          final rider = store.findRiderById(riderId);
          if (rider == null) {
            return Center(
              child: BaseText(
                value: 'Rider record not found.',
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize15,
                  color: AppColors.textSecondary,
                ),
              ),
            );
          }

          final assignedCustomers = store.assignedCustomersForRider(rider.id);
          final assignedRoutes = store.routesForRider(rider.id);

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
                            key: const Key('admin_rider_details_back'),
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
                        _buildProfileCard(
                          context: context,
                          rider: rider,
                          assignedCount: assignedCustomers.length,
                          assignedRoutes: assignedRoutes,
                          isMobile: isMobile,
                        ),
                        const SizedBox(height: 16),
                        _buildAssignedCustomersCard(
                          customers: assignedCustomers,
                          rider: rider,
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

  Widget _buildProfileCard({
    required BuildContext context,
    required AdminRiderModel rider,
    required int assignedCount,
    required List<AdminRouteModel> assignedRoutes,
    required bool isMobile,
  }) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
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
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      BaseText(
                        value: rider.name,
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: isMobile ? fontSize20 : fontSize24,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      RiderRouteStatusPill(
                        label: rider.status.label,
                        isPositive: rider.isActive,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  BaseText(
                    value: '${rider.id} • Area: ${rider.assignedArea}',
                    showTranslation: false,
                    style: mediumTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  OutlinedButton(
                    onPressed: () => _toggleStatus(context, rider),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: rider.isActive
                          ? AppColors.error
                          : AppColors.primary,
                      side: BorderSide(
                        color: rider.isActive
                            ? AppColors.error
                            : AppColors.primary,
                      ),
                      minimumSize: const Size(0, 42),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: BaseText(
                      value: rider.isActive ? 'Deactivate' : 'Activate',
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize13,
                        color: rider.isActive
                            ? AppColors.error
                            : AppColors.primary,
                      ),
                    ),
                  ),
                  AppButton(
                    key: const Key('admin_rider_details_edit_button'),
                    text: 'Edit Rider',
                    leadingIcon: const Icon(
                      Icons.edit_outlined,
                      size: 17,
                      color: AppColors.surface,
                    ),
                    onPressed: () => _editRider(context, rider),
                    height: 42,
                    borderRadius: 12,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _infoBox('Phone Number', rider.phone),
              _infoBox('Email', rider.email ?? 'Not provided'),
              _infoBox('Assigned Area', rider.assignedArea),
              _infoBox('Assigned Customers', '$assignedCount customers'),
              _infoBox(
                'Assigned Route',
                assignedRoutes.isEmpty
                    ? 'No route assigned'
                    : assignedRoutes.map((r) => '${r.name} (${r.id})').join(', '),
              ),
              if (rider.address != null)
                _infoBox('Address', rider.address!),
            ],
          ),
          if (assignedRoutes.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: assignedRoutes.map((route) {
                return ActionChip(
                  avatar: const Icon(
                    Icons.route_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  label: BaseText(
                    value: 'Open ${route.name}',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.primary,
                    ),
                  ),
                  backgroundColor: AppColors.background,
                  side: const BorderSide(color: AppColors.border),
                  onPressed: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => AdminRouteDetailsScreen(
                          routeId: route.id,
                          store: store,
                        ),
                      ),
                    );
                  },
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoBox(String label, String value) {
    return Container(
      constraints: const BoxConstraints(minWidth: 210),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: label,
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 3),
          BaseText(
            value: value,
            showTranslation: false,
            style: semiBoldTextStyle(
              fontSize: fontSize13,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssignedCustomersCard({
    required List<dynamic> customers,
    required AdminRiderModel rider,
  }) {
    return Container(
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
            value: 'Assigned Customers (${customers.length})',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize17,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          BaseText(
            value:
                'Customers currently mapped to ${rider.name} in local Admin state.',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          if (customers.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: BaseText(
                value: 'No customers assigned to this rider yet.',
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
              children: customers.map((customer) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BaseText(
                              value: '${customer.name} (${customer.id})',
                              showTranslation: false,
                              style: boldTextStyle(
                                fontSize: fontSize13,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            BaseText(
                              value: '${customer.area} — ${customer.address}',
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
                        value: customer.maskedPhone,
                        showTranslation: false,
                        style: mediumTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
