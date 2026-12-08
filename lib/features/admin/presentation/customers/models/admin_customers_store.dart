import 'package:flutter/material.dart';

import '../data/dummy_admin_customers.dart';
import 'admin_customer_model.dart';

/// Local in-memory UI state holder shared across Customer Management views.
class AdminCustomersStore extends ChangeNotifier {
  AdminCustomersStore({List<AdminCustomerModel>? initialCustomers})
    : _customers = List<AdminCustomerModel>.from(
        initialCustomers ?? DummyAdminCustomers.initialCustomers,
      );

  final List<AdminCustomerModel> _customers;

  String _searchQuery = '';
  AdminCustomerFilter _activeFilter = AdminCustomerFilter.all;
  AdminCustomerSortOption _sortOption = AdminCustomerSortOption.nameAsc;

  List<AdminCustomerModel> get allCustomers => List.unmodifiable(_customers);
  String get searchQuery => _searchQuery;
  AdminCustomerFilter get activeFilter => _activeFilter;
  AdminCustomerSortOption get sortOption => _sortOption;

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _activeFilter != AdminCustomerFilter.all ||
      _sortOption != AdminCustomerSortOption.nameAsc;

  bool get hasFilteringCriteria =>
      _searchQuery.trim().isNotEmpty ||
      _activeFilter != AdminCustomerFilter.all;

  AdminCustomerModel? findById(String customerId) {
    for (final customer in _customers) {
      if (customer.id == customerId) return customer;
    }
    return null;
  }

  List<AdminCustomerModel> get filteredCustomers {
    final normalizedQuery = _searchQuery.trim().toLowerCase();

    final filtered = _customers.where((customer) {
      if (normalizedQuery.isNotEmpty) {
        final matchesName = customer.name.toLowerCase().contains(
          normalizedQuery,
        );
        final matchesId = customer.id.toLowerCase().contains(normalizedQuery);
        final matchesPhone = customer.maskedPhone.toLowerCase().contains(
          normalizedQuery,
        );
        if (!matchesName && !matchesId && !matchesPhone) {
          return false;
        }
      }

      switch (_activeFilter) {
        case AdminCustomerFilter.all:
          return true;
        case AdminCustomerFilter.active:
          return customer.status == AdminCustomerStatus.active;
        case AdminCustomerFilter.inactive:
          return customer.status == AdminCustomerStatus.inactive;
        case AdminCustomerFilter.hasActiveSubscription:
          return customer.hasActiveSubscription;
        case AdminCustomerFilter.noActiveSubscription:
          return !customer.hasActiveSubscription;
      }
    }).toList();

    filtered.sort((a, b) {
      switch (_sortOption) {
        case AdminCustomerSortOption.nameAsc:
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        case AdminCustomerSortOption.nameDesc:
          return b.name.toLowerCase().compareTo(a.name.toLowerCase());
        case AdminCustomerSortOption.walletHighLow:
          return b.walletBalanceInr.compareTo(a.walletBalanceInr);
        case AdminCustomerSortOption.walletLowHigh:
          return a.walletBalanceInr.compareTo(b.walletBalanceInr);
        case AdminCustomerSortOption.newest:
          return b.joinedEpoch.compareTo(a.joinedEpoch);
      }
    });

    return filtered;
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setFilter(AdminCustomerFilter filter) {
    if (_activeFilter == filter) return;
    _activeFilter = filter;
    notifyListeners();
  }

  void setSortOption(AdminCustomerSortOption option) {
    if (_sortOption == option) return;
    _sortOption = option;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _activeFilter = AdminCustomerFilter.all;
    _sortOption = AdminCustomerSortOption.nameAsc;
    notifyListeners();
  }

  /// Toggles customer Active/Inactive status in local UI state.
  AdminCustomerModel? toggleCustomerStatus(String customerId) {
    final index = _customers.indexWhere((c) => c.id == customerId);
    if (index == -1) return null;

    final current = _customers[index];
    final nextStatus = current.status == AdminCustomerStatus.active
        ? AdminCustomerStatus.inactive
        : AdminCustomerStatus.active;

    final updated = current.copyWith(
      status: nextStatus,
      activities: [
        AdminCustomerActivityItem(
          title: 'Status updated to ${nextStatus.label}',
          timestamp: 'Just now (Local Demo)',
          description:
              'Admin toggled account status from ${current.status.label} to ${nextStatus.label}.',
          icon: nextStatus == AdminCustomerStatus.active
              ? Icons.verified_user_outlined
              : Icons.pause_circle_outline_rounded,
        ),
        ...current.activities,
      ],
    );
    _customers[index] = updated;
    notifyListeners();
    return updated;
  }

  /// Applies a presentation-only manual credit/debit demo adjustment.
  AdminCustomerModel? applyManualWalletAdjustment({
    required String customerId,
    required AdminWalletAdjustmentType adjustmentType,
    required double amountInr,
    required String reason,
    String? referenceNote,
  }) {
    final index = _customers.indexWhere((c) => c.id == customerId);
    if (index == -1) return null;

    final current = _customers[index];
    final isCredit = adjustmentType == AdminWalletAdjustmentType.credit;
    final nextBalance = isCredit
        ? current.walletBalanceInr + amountInr
        : current.walletBalanceInr - amountInr;
    final txType = isCredit
        ? AdminCustomerWalletTxType.adminCredit
        : AdminCustomerWalletTxType.adminDebit;
    final trimmedReason = reason.trim();
    final trimmedNote = referenceNote?.trim();

    final newTx = AdminCustomerWalletTransaction(
      id: 'tx_demo_${DateTime.now().microsecondsSinceEpoch}',
      dateLabel: 'Just now (Demo)',
      type: txType,
      description: 'Manual ${txType.label} — $trimmedReason',
      amountInr: amountInr,
      resultingBalanceInr: nextBalance,
      reason: trimmedReason,
      referenceNote: (trimmedNote != null && trimmedNote.isNotEmpty)
          ? trimmedNote
          : null,
      isDemoAdjustment: true,
    );

    final updated = current.copyWith(
      walletBalanceInr: nextBalance,
      walletTransactions: [newTx, ...current.walletTransactions],
      activities: [
        AdminCustomerActivityItem(
          title: 'Demo ${txType.label} (${formatAdminInr(amountInr)})',
          timestamp: 'Just now (Local Demo)',
          description: 'Reason: $trimmedReason',
          icon: Icons.account_balance_wallet_outlined,
        ),
        ...current.activities,
      ],
    );

    _customers[index] = updated;
    notifyListeners();
    return updated;
  }
}
