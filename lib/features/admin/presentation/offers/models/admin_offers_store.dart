import 'package:flutter/material.dart';

import '../data/dummy_admin_offers.dart';
import 'admin_offer_model.dart';

/// Local UI state store managing Admin Offers, filters, sorting, and status updates.
class AdminOffersStore extends ChangeNotifier {
  AdminOffersStore({List<AdminOfferModel>? initialOffers})
    : _offers = List<AdminOfferModel>.from(
        initialOffers ?? DummyAdminOffers.initialOffers,
      );

  final List<AdminOfferModel> _offers;

  String _searchQuery = '';
  AdminOfferType? _typeFilter;
  AdminOfferStatusFilter _statusFilter = AdminOfferStatusFilter.all;
  AdminOfferSortOption _sortOption = AdminOfferSortOption.nameAsc;

  List<AdminOfferModel> get allOffers => List.unmodifiable(_offers);
  String get searchQuery => _searchQuery;
  AdminOfferType? get typeFilter => _typeFilter;
  AdminOfferStatusFilter get statusFilter => _statusFilter;
  AdminOfferSortOption get sortOption => _sortOption;

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _typeFilter != null ||
      _statusFilter != AdminOfferStatusFilter.all ||
      _sortOption != AdminOfferSortOption.nameAsc;

  AdminOfferModel? findById(String offerId) {
    for (final offer in _offers) {
      if (offer.id == offerId) return offer;
    }
    return null;
  }

  List<AdminOfferModel> get filteredOffers {
    final query = _searchQuery.trim().toLowerCase();

    final list = _offers.where((offer) {
      if (query.isNotEmpty) {
        final matchesName = offer.name.toLowerCase().contains(query);
        final matchesId = offer.id.toLowerCase().contains(query);
        final matchesCode =
            offer.offerCode?.toLowerCase().contains(query) ?? false;
        if (!matchesName && !matchesId && !matchesCode) return false;
      }
      if (_typeFilter != null && offer.offerType != _typeFilter) {
        return false;
      }
      switch (_statusFilter) {
        case AdminOfferStatusFilter.all:
          return true;
        case AdminOfferStatusFilter.active:
          return offer.status == AdminOfferStatus.active;
        case AdminOfferStatusFilter.scheduled:
          return offer.status == AdminOfferStatus.scheduled;
        case AdminOfferStatusFilter.disabled:
          return offer.status == AdminOfferStatus.disabled;
        case AdminOfferStatusFilter.expired:
          return offer.status == AdminOfferStatus.expired;
      }
    }).toList();

    list.sort((a, b) {
      switch (_sortOption) {
        case AdminOfferSortOption.nameAsc:
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        case AdminOfferSortOption.startDateNewest:
          return b.startDate.compareTo(a.startDate);
        case AdminOfferSortOption.usageHighLow:
          return b.totalUsageCount.compareTo(a.totalUsageCount);
        case AdminOfferSortOption.discountHighLow:
          return b.totalDiscountGivenInr.compareTo(a.totalDiscountGivenInr);
      }
    });

    return list;
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setTypeFilter(AdminOfferType? type) {
    _typeFilter = type;
    notifyListeners();
  }

  void setStatusFilter(AdminOfferStatusFilter filter) {
    _statusFilter = filter;
    notifyListeners();
  }

  void setSortOption(AdminOfferSortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _typeFilter = null;
    _statusFilter = AdminOfferStatusFilter.all;
    _sortOption = AdminOfferSortOption.nameAsc;
    notifyListeners();
  }

  AdminOfferModel addOffer(AdminOfferModel draft) {
    final nextNum = 201 + _offers.length;
    final created = draft.copyWith(id: 'WD-OFR-$nextNum');
    _offers.insert(0, created);
    notifyListeners();
    return created;
  }

  AdminOfferModel? updateOffer(AdminOfferModel updated) {
    final index = _offers.indexWhere((o) => o.id == updated.id);
    if (index == -1) return null;
    _offers[index] = updated;
    notifyListeners();
    return updated;
  }

  AdminOfferModel? toggleEnableDisable(String offerId) {
    final index = _offers.indexWhere((o) => o.id == offerId);
    if (index == -1) return null;

    final current = _offers[index];
    final nextStatus = current.status == AdminOfferStatus.active
        ? AdminOfferStatus.disabled
        : AdminOfferStatus.active;
    final updated = current.copyWith(status: nextStatus);
    _offers[index] = updated;
    notifyListeners();
    return updated;
  }
}
