import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../admin_navigation/admin_layout.dart';
import '../../models/admin_dashboard_models.dart';
import '../widgets/admin_dashboard_widgets.dart';
import 'admin_rider_details_screen.dart';
import 'admin_route_details_screen.dart';
import 'models/admin_rider_route_model.dart';
import 'models/admin_rider_route_store.dart';
import 'widgets/customer_rider_assignment_section.dart';
import 'widgets/rider_form_dialog.dart';
import 'widgets/rider_status_badge.dart';
import 'widgets/riders_directory_section.dart';
import 'widgets/route_form_dialog.dart';
import 'widgets/route_management_section.dart';

/// Admin Rider & Route Management console covering riders, customer assignments, and routes.
class AdminRidersScreen extends StatefulWidget {
  const AdminRidersScreen({super.key});

  @override
  State<AdminRidersScreen> createState() => _AdminRidersScreenState();
}

class _AdminRidersScreenState extends State<AdminRidersScreen> {
  final TextEditingController _riderSearchController = TextEditingController();
  final TextEditingController _assignmentSearchController =
      TextEditingController();
  late final AdminRiderRouteStore _store = AdminRiderRouteStore();

  AdminRidersWorkspaceTab _activeTab = AdminRidersWorkspaceTab.riders;

  @override
  void dispose() {
    _riderSearchController.dispose();
    _assignmentSearchController.dispose();
    _store.dispose();
    super.dispose();
  }

  List<AdminSummaryMetric> get _summaryMetrics {
    final riders = _store.allRiders;
    final activeCount = riders.where((r) => r.isActive).length;
    final inactiveCount = riders.length - activeCount;

    return [
      AdminSummaryMetric(
        label: 'Total Riders',
        value: '${riders.length}',
        icon: Icons.delivery_dining_rounded,
        accentColor: AppColors.primary,
        subtitle: '${_store.allRoutes.length} planned routes',
      ),
      AdminSummaryMetric(
        label: 'Active Riders',
        value: '$activeCount',
        icon: Icons.verified_rounded,
        accentColor: AppColors.delivered,
        subtitle: 'Available for assignments',
      ),
      AdminSummaryMetric(
        label: 'Inactive Riders',
        value: '$inactiveCount',
        icon: Icons.pause_circle_rounded,
        accentColor: AppColors.error,
        subtitle: 'Blocked from new assignments',
      ),
      AdminSummaryMetric(
        label: 'Customers Assigned',
        value: '${_store.totalAssignedCustomersCount}',
        icon: Icons.people_alt_rounded,
        accentColor: AppColors.reward,
        subtitle: 'Of ${_store.allCustomers.length} dummy customers',
      ),
    ];
  }

  void _showFeedback(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _openAddRider() async {
    final result = await showDialog<RiderFormResult>(
      context: context,
      builder: (_) => const RiderFormDialog(),
    );

    if (!mounted || result == null) return;
    final created = _store.addRider(
      name: result.name,
      phone: result.phone,
      email: result.email,
      assignedArea: result.assignedArea,
      address: result.address,
      status: result.status,
    );
    _showFeedback('${created.name} (${created.id}) added.');
  }

  Future<void> _openEditRider(AdminRiderModel rider) async {
    final result = await showDialog<RiderFormResult>(
      context: context,
      builder: (_) => RiderFormDialog(initialRider: rider),
    );

    if (!mounted || result == null) return;
    _store.updateRider(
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
    _showFeedback('${result.name} updated successfully.');
  }

  Future<void> _toggleRiderStatus(AdminRiderModel rider) async {
    final confirmed = await confirmStatusChangeDialog(
      context: context,
      entityLabel: 'Rider',
      name: rider.name,
      currentlyActive: rider.isActive,
    );
    if (!mounted || !confirmed) return;

    final updated = _store.toggleRiderStatus(rider.id);
    if (updated == null) return;
    _showFeedback('${updated.name} marked as ${updated.status.label}.');
  }

  void _openRiderDetails(AdminRiderModel rider) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AdminRiderDetailsScreen(
          riderId: rider.id,
          store: _store,
        ),
      ),
    );
  }

  Future<void> _openCreateRoute() async {
    final result = await showDialog<RouteFormResult>(
      context: context,
      builder: (_) => RouteFormDialog(
        activeRiders: _store.activeRiders,
        allCustomers: _store.allCustomers,
      ),
    );

    if (!mounted || result == null) return;
    final created = _store.createRoute(
      name: result.name,
      deliveryArea: result.deliveryArea,
      assignedRiderId: result.assignedRiderId,
      orderedCustomerIds: result.orderedCustomerIds,
      status: result.status,
    );
    _showFeedback('${created.name} (${created.id}) created.');
  }

  Future<void> _openEditRoute(AdminRouteModel route) async {
    final result = await showDialog<RouteFormResult>(
      context: context,
      builder: (_) => RouteFormDialog(
        initialRoute: route,
        activeRiders: _store.activeRiders,
        allCustomers: _store.allCustomers,
      ),
    );

    if (!mounted || result == null) return;
    _store.updateRoute(
      route.copyWith(
        name: result.name,
        deliveryArea: result.deliveryArea,
        assignedRiderId: result.assignedRiderId,
        clearAssignedRider: result.assignedRiderId == null,
        orderedCustomerIds: result.orderedCustomerIds,
        status: result.status,
      ),
    );
    _showFeedback('${result.name} updated successfully.');
  }

  Future<void> _toggleRouteStatus(AdminRouteModel route) async {
    final confirmed = await confirmStatusChangeDialog(
      context: context,
      entityLabel: 'Route',
      name: route.name,
      currentlyActive: route.isActive,
    );
    if (!mounted || !confirmed) return;

    final updated = _store.toggleRouteStatus(route.id);
    if (updated == null) return;
    _showFeedback('${updated.name} marked as ${updated.status.label}.');
  }

  void _openRouteDetails(AdminRouteModel route) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AdminRouteDetailsScreen(
          routeId: route.id,
          store: _store,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      activeSection: AdminNavSection.riders,
      child: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final isDesktop = width >= 960;
              final isMobile = width < 640;

              return SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1320),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(isMobile: isMobile),
                        const SizedBox(height: 18),
                        AdminSummaryMetricsGrid(
                          metrics: _summaryMetrics,
                          isMobile: isMobile,
                          isDesktop: isDesktop,
                        ),
                        const SizedBox(height: 18),
                        _buildTabBar(),
                        const SizedBox(height: 16),
                        if (_activeTab == AdminRidersWorkspaceTab.riders)
                          RidersDirectorySection(
                            store: _store,
                            searchController: _riderSearchController,
                            isDesktop: isDesktop,
                            onViewDetails: _openRiderDetails,
                            onEditRider: _openEditRider,
                            onToggleStatus: _toggleRiderStatus,
                          )
                        else if (_activeTab ==
                            AdminRidersWorkspaceTab.assignments)
                          CustomerRiderAssignmentSection(
                            store: _store,
                            searchController: _assignmentSearchController,
                            isDesktop: isDesktop,
                            onShowFeedback: _showFeedback,
                          )
                        else
                          RouteManagementSection(
                            store: _store,
                            isDesktop: isDesktop,
                            onCreateRoute: _openCreateRoute,
                            onEditRoute: _openEditRoute,
                            onViewRouteDetails: _openRouteDetails,
                            onToggleRouteStatus: _toggleRouteStatus,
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

  Widget _buildHeader({required bool isMobile}) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 14,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: 'Rider & Route Management',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: isMobile ? fontSize20 : fontSize24,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                BaseText(
                  value:
                      'Manage delivery riders, assign customers to active riders, and organize ordered delivery routes.',
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton.icon(
                key: const Key('admin_header_create_route_button'),
                onPressed: _openCreateRoute,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.add_road_rounded, size: 18),
                label: BaseText(
                  value: 'Create Route',
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.primary,
                  ),
                ),
              ),
              AppButton(
                key: const Key('admin_add_rider_button'),
                text: 'Add Rider',
                leadingIcon: const Icon(
                  Icons.person_add_alt_1_rounded,
                  size: 18,
                  color: AppColors.surface,
                ),
                onPressed: _openAddRider,
                height: 44,
                borderRadius: 12,
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: AdminRidersWorkspaceTab.values.map((tab) {
          final isSelected = tab == _activeTab;
          return ChoiceChip(
            key: Key('admin_riders_tab_${tab.name}'),
            label: BaseText(
              value: tab.label,
              showTranslation: false,
              style: boldTextStyle(
                fontSize: fontSize13,
                color: isSelected ? AppColors.surface : AppColors.textPrimary,
              ),
            ),
            selected: isSelected,
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.background,
            side: BorderSide(
              color: isSelected ? AppColors.primary : AppColors.border,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            onSelected: (_) => setState(() => _activeTab = tab),
          );
        }).toList(),
      ),
    );
  }
}
