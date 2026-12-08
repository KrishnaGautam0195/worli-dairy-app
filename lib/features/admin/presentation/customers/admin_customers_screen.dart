import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../admin_navigation/admin_layout.dart';
import '../../models/admin_dashboard_models.dart';
import '../widgets/admin_dashboard_widgets.dart';
import 'admin_customer_details_screen.dart';
import 'admin_customer_wallet_screen.dart';
import 'models/admin_customer_model.dart';
import 'models/admin_customers_store.dart';
import 'widgets/customer_card.dart';
import 'widgets/customer_details_sections.dart';
import 'widgets/customer_empty_state.dart';
import 'widgets/customer_filter_bar.dart';
import 'widgets/customer_table.dart';

/// Admin Customer Management screen with search, filtering, sorting, and detail flows.
class AdminCustomersScreen extends StatefulWidget {
  const AdminCustomersScreen({super.key});

  @override
  State<AdminCustomersScreen> createState() => _AdminCustomersScreenState();
}

class _AdminCustomersScreenState extends State<AdminCustomersScreen> {
  final TextEditingController _searchController = TextEditingController();
  late final AdminCustomersStore _store = AdminCustomersStore();

  @override
  void dispose() {
    _searchController.dispose();
    _store.dispose();
    super.dispose();
  }

  List<AdminSummaryMetric> _buildSummaryMetrics(
    List<AdminCustomerModel> visibleCustomers,
  ) {
    final total = visibleCustomers.length;
    final active = visibleCustomers
        .where((c) => c.status == AdminCustomerStatus.active)
        .length;
    final inactive = total - active;
    final withActiveSubs = visibleCustomers
        .where((c) => c.hasActiveSubscription)
        .length;
    final viewLabel = _store.hasFilteringCriteria
        ? 'In current filter'
        : 'Dummy profiles';

    return [
      AdminSummaryMetric(
        label: 'Total Customers',
        value: '$total',
        icon: Icons.people_alt_rounded,
        accentColor: AppColors.primary,
        subtitle: viewLabel,
      ),
      AdminSummaryMetric(
        label: 'Active Customers',
        value: '$active',
        icon: Icons.verified_user_rounded,
        accentColor: AppColors.delivered,
        subtitle: _store.hasFilteringCriteria ? 'Matching active' : 'Enabled profiles',
      ),
      AdminSummaryMetric(
        label: 'Inactive Customers',
        value: '$inactive',
        icon: Icons.pause_circle_rounded,
        accentColor: AppColors.error,
        subtitle: _store.hasFilteringCriteria ? 'Matching inactive' : 'Paused profiles',
      ),
      AdminSummaryMetric(
        label: 'With Active Subscriptions',
        value: '$withActiveSubs',
        icon: Icons.autorenew_rounded,
        accentColor: AppColors.reward,
        subtitle: 'Recurring milk/dairy plans',
      ),
    ];
  }

  void _openDetails(AdminCustomerModel customer) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AdminCustomerDetailsScreen(
          customerId: customer.id,
          store: _store,
        ),
      ),
    );
  }

  void _openWallet(AdminCustomerModel customer) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AdminCustomerWalletScreen(
          customerId: customer.id,
          store: _store,
        ),
      ),
    );
  }

  void _openSubscriptions(AdminCustomerModel customer) {
    showCustomerSubscriptionsDialog(
      context: context,
      customer: customer,
    );
  }

  Future<void> _handleToggleStatus(AdminCustomerModel customer) async {
    final confirmed = await confirmCustomerStatusChangeDialog(
      context: context,
      customer: customer,
    );
    if (!mounted || !confirmed) return;

    final updated = _store.toggleCustomerStatus(customer.id);
    if (updated == null) return;

    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${updated.name} (${updated.id}) marked as ${updated.status.label}.',
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _resetAllFilters() {
    _searchController.clear();
    _store.resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      activeSection: AdminNavSection.customers,
      child: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final visibleCustomers = _store.filteredCustomers;
          final allCustomers = _store.allCustomers;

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
                          metrics: _buildSummaryMetrics(visibleCustomers),
                          isMobile: isMobile,
                          isDesktop: isDesktop,
                        ),
                        const SizedBox(height: 18),
                        CustomerFilterBar(
                          searchController: _searchController,
                          searchQuery: _store.searchQuery,
                          activeFilter: _store.activeFilter,
                          sortOption: _store.sortOption,
                          visibleCount: visibleCustomers.length,
                          totalCount: allCustomers.length,
                          hasAnyActiveControls: _store.hasActiveFilters,
                          onSearchChanged: _store.setSearchQuery,
                          onClearSearch: () {
                            _searchController.clear();
                            _store.setSearchQuery('');
                          },
                          onFilterChanged: _store.setFilter,
                          onSortChanged: _store.setSortOption,
                          onResetAll: _resetAllFilters,
                        ),
                        const SizedBox(height: 18),
                        if (visibleCustomers.isEmpty)
                          CustomerEmptyState(onResetFilters: _resetAllFilters)
                        else if (isDesktop)
                          CustomerTable(
                            customers: visibleCustomers,
                            onViewDetails: _openDetails,
                            onViewSubscriptions: _openSubscriptions,
                            onViewWallet: _openWallet,
                            onToggleStatus: _handleToggleStatus,
                          )
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: visibleCustomers
                                .map(
                                  (customer) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: CustomerCard(
                                      customer: customer,
                                      onViewDetails: () => _openDetails(customer),
                                      onViewSubscriptions: () =>
                                          _openSubscriptions(customer),
                                      onViewWallet: () => _openWallet(customer),
                                      onToggleStatus: () =>
                                          _handleToggleStatus(customer),
                                    ),
                                  ),
                                )
                                .toList(),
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
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 740),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: 'Customer Management',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: isMobile ? fontSize20 : fontSize24,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                BaseText(
                  value:
                      'View and manage customer profiles, subscriptions and wallet information.',
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.border),
            ),
            child: BaseText(
              value: 'Static UI Demo • 22 Sample Profiles',
              showTranslation: false,
              style: semiBoldTextStyle(
                fontSize: fontSize12,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
