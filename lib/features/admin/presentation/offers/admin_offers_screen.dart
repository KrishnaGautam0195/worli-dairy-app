import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../admin_navigation/admin_layout.dart';
import '../../models/admin_dashboard_models.dart';
import 'admin_offer_details_screen.dart';
import 'admin_offer_form_screen.dart';
import 'models/admin_offer_model.dart';
import 'models/admin_offers_store.dart';
import 'widgets/offer_filter_bar.dart';
import 'widgets/offer_status_badge.dart';
import 'widgets/offer_summary_cards.dart';
import 'widgets/offer_table.dart';
import 'widgets/offer_usage_analytics_section.dart';

/// Admin Offers Management overview with CRUD forms, analytics, and local UI state.
class AdminOffersScreen extends StatefulWidget {
  const AdminOffersScreen({super.key});

  @override
  State<AdminOffersScreen> createState() => _AdminOffersScreenState();
}

class _AdminOffersScreenState extends State<AdminOffersScreen> {
  final TextEditingController _searchController = TextEditingController();
  late final AdminOffersStore _store = AdminOffersStore();

  @override
  void dispose() {
    _searchController.dispose();
    _store.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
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

  Future<void> _openCreateOffer() async {
    final created = await Navigator.of(context).push<AdminOfferModel>(
      MaterialPageRoute<AdminOfferModel>(
        builder: (_) => const AdminOfferFormScreen(),
      ),
    );

    if (!mounted || created == null) return;
    final saved = _store.addOffer(created);
    _showMessage('${saved.name} (${saved.id}) created in demo state.');
  }

  Future<void> _openEditOffer(AdminOfferModel offer) async {
    final updated = await Navigator.of(context).push<AdminOfferModel>(
      MaterialPageRoute<AdminOfferModel>(
        builder: (_) => AdminOfferFormScreen(initialOffer: offer),
      ),
    );

    if (!mounted || updated == null) return;
    _store.updateOffer(updated);
    _showMessage('${updated.name} updated successfully.');
  }

  void _openOfferDetails(AdminOfferModel offer) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AdminOfferDetailsScreen(
          offerId: offer.id,
          store: _store,
        ),
      ),
    );
  }

  Future<void> _handleToggleOffer(AdminOfferModel offer) async {
    final confirmed = await confirmOfferStatusDialog(
      context: context,
      offer: offer,
    );
    if (!mounted || !confirmed) return;

    final updated = _store.toggleEnableDisable(offer.id);
    if (updated == null) return;
    _showMessage('${updated.name} marked as ${updated.status.label}.');
  }

  void _resetFilters() {
    _searchController.clear();
    _store.resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      activeSection: AdminNavSection.offers,
      child: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final visibleOffers = _store.filteredOffers;
          final allOffers = _store.allOffers;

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
                        OfferSummaryCards(
                          offers: allOffers,
                          isMobile: isMobile,
                          isDesktop: isDesktop,
                        ),
                        const SizedBox(height: 18),
                        OfferFilterBar(
                          searchController: _searchController,
                          searchQuery: _store.searchQuery,
                          typeFilter: _store.typeFilter,
                          statusFilter: _store.statusFilter,
                          sortOption: _store.sortOption,
                          visibleCount: visibleOffers.length,
                          totalCount: allOffers.length,
                          hasActiveFilters: _store.hasActiveFilters,
                          onSearchChanged: _store.setSearchQuery,
                          onClearSearch: () {
                            _searchController.clear();
                            _store.setSearchQuery('');
                          },
                          onTypeFilterChanged: _store.setTypeFilter,
                          onStatusFilterChanged: _store.setStatusFilter,
                          onSortChanged: _store.setSortOption,
                          onResetFilters: _resetFilters,
                        ),
                        const SizedBox(height: 18),
                        if (visibleOffers.isEmpty)
                          _buildEmptyState()
                        else
                          OfferTable(
                            offers: visibleOffers,
                            isDesktop: isDesktop,
                            onViewDetails: _openOfferDetails,
                            onEditOffer: _openEditOffer,
                            onToggleOffer: _handleToggleOffer,
                          ),
                        const SizedBox(height: 18),
                        OfferUsageAnalyticsSection(offers: visibleOffers),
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
                  value: 'Offers Management',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: isMobile ? fontSize20 : fontSize24,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                BaseText(
                  value:
                      'Create, schedule, and review promotional discounts, wallet bonuses, and eligibility rules (Static Demo).',
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          AppButton(
            key: const Key('admin_create_offer_button'),
            text: 'Create Offer',
            leadingIcon: const Icon(
              Icons.add_rounded,
              size: 18,
              color: AppColors.surface,
            ),
            onPressed: _openCreateOffer,
            height: 44,
            borderRadius: 12,
            padding: const EdgeInsets.symmetric(horizontal: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.local_offer_outlined,
            size: 36,
            color: AppColors.primary,
          ),
          const SizedBox(height: 10),
          BaseText(
            value: 'No offers match your filters',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            key: const Key('admin_offers_empty_reset_btn'),
            onPressed: _resetFilters,
            child: BaseText(
              value: 'Reset Filters',
              showTranslation: false,
              style: semiBoldTextStyle(
                fontSize: fontSize13,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
