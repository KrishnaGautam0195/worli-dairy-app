import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../models/consumer_models.dart';

/// Backend-connected Consumer data contract implemented by [SupabaseConsumerRepository].
abstract class ConsumerRepository {
  Future<BusinessCutoffSettings> fetchCutoffSettings();

  Future<List<ConsumerProduct>> fetchActiveProducts();

  Future<List<ConsumerAddress>> fetchAddresses();
  Future<ConsumerAddress> createAddress(ConsumerAddressInput input);
  Future<ConsumerAddress> updateAddress(String id, ConsumerAddressInput input);
  Future<void> deleteAddress(String id);
  Future<void> setDefaultAddress(String id);

  Future<List<ConsumerSubscription>> fetchSubscriptions();
  Future<SubscriptionRpcResult> createSubscription({
    required String productId,
    required String deliveryAddressId,
    required int quantity,
    required DateTime startDate,
    required SubscriptionPlanFrequency frequency,
    List<int>? selectedWeekdays,
  });
  Future<SubscriptionRpcResult> changeSubscriptionQuantity({
    required String subscriptionId,
    required int quantity,
    required DateTime effectiveDate,
  });
  Future<SubscriptionRpcResult> skipSubscriptionDelivery({
    required String subscriptionId,
    required DateTime deliveryDate,
  });
  Future<SubscriptionRpcResult> pauseSubscription({
    required String subscriptionId,
    required DateTime startDate,
    required DateTime endDate,
  });
  Future<SubscriptionRpcResult> resumeSubscription({
    required String subscriptionId,
    required DateTime effectiveDate,
  });
  Future<SubscriptionRpcResult> cancelSubscription({
    required String subscriptionId,
    required DateTime effectiveDate,
  });

  Future<List<ConsumerOrder>> fetchOrders();
  Future<AddonOrderResult> createAddonOrder({
    required String productId,
    required int quantity,
    required DateTime deliveryDate,
    required String deliveryAddressId,
    required String clientRequestId,
    required String fallbackProductName,
    required String fallbackUnit,
    String? offerId,
  });

  Future<WalletOverview> fetchWalletOverview({
    int limit = 25,
    DateTime? beforeCreatedAt,
    String? beforeId,
  });

  Future<List<ConsumerOffer>> fetchAvailableOffers({
    String? search,
    int limit = 30,
    int offset = 0,
  });
  Future<OfferPreviewResult> previewOffer({
    required String offerId,
    required String offerName,
    required String productId,
    required int quantity,
  });
  Future<List<OfferRedemptionRecord>> fetchOfferRedemptionHistory({
    int limit = 25,
    DateTime? beforeRedeemedAt,
    String? beforeId,
  });

  Future<DeliveryStreakOverview> fetchStreakAndRewards();
}

/// Resolves the shared [ConsumerRepository] registered in GetX or provides the
/// live Supabase implementation when not overridden in tests.
class ConsumerRepositoryResolver {
  const ConsumerRepositoryResolver._();

  static ConsumerRepository resolve() {
    if (Get.isRegistered<ConsumerRepository>()) {
      return Get.find<ConsumerRepository>();
    }
    return Get.put<ConsumerRepository>(
      SupabaseConsumerRepository(),
      permanent: true,
    );
  }
}

/// User-facing exception translated safely from Supabase PostgREST / RPC errors.
class ConsumerApiException implements Exception {
  final String message;

  const ConsumerApiException(this.message);

  @override
  String toString() => message;
}

/// Production Supabase implementation integrating all Consumer tables and RPCs.
class SupabaseConsumerRepository implements ConsumerRepository {
  SupabaseConsumerRepository({this.clientOverride});

  final SupabaseClient? clientOverride;

  SupabaseClient _requireClient() {
    if (clientOverride != null) return clientOverride!;
    if (!SupabaseBootstrap.isInitialized) {
      throw const ConsumerApiException(
        'Supabase is not configured. Please check SUPABASE_URL and SUPABASE_ANON_KEY.',
      );
    }
    return Supabase.instance.client;
  }

  String _requireAuthenticatedUserId(SupabaseClient client) {
    final userId = client.auth.currentUser?.id;
    if (userId == null || userId.trim().isEmpty) {
      throw const ConsumerApiException(
        'Your session has expired. Please sign in again.',
      );
    }
    return userId;
  }

  Never _rethrowFriendly(Object error, String fallbackMessage) {
    if (error is ConsumerApiException) throw error;
    if (error is PostgrestException) {
      final msg = error.message.trim();
      final lower = msg.toLowerCase();
      if (lower.contains('cutoff') ||
          lower.contains('8:00') ||
          lower.contains('20:00')) {
        throw ConsumerApiException(msg);
      }
      if (lower.contains('not found') ||
          lower.contains('permission') ||
          lower.contains('row-level')) {
        throw const ConsumerApiException(
          'You do not have permission or the requested record was not found.',
        );
      }
      if (msg.isNotEmpty && msg.length <= 220 && !lower.contains('sqlstate')) {
        throw ConsumerApiException(msg);
      }
      throw ConsumerApiException(fallbackMessage);
    }
    if (error is TimeoutException) {
      throw const ConsumerApiException(
        'Request timed out. Please check your internet connection and retry.',
      );
    }
    final lower = error.toString().toLowerCase();
    if (lower.contains('socketexception') ||
        lower.contains('clientexception') ||
        lower.contains('network') ||
        lower.contains('failed host lookup')) {
      throw const ConsumerApiException(
        'Network error while connecting to Worli Dairy. Please check your connection.',
      );
    }
    debugPrint('SupabaseConsumerRepository error: $error');
    throw ConsumerApiException(fallbackMessage);
  }

  @override
  Future<BusinessCutoffSettings> fetchCutoffSettings() async {
    try {
      final client = _requireClient();
      _requireAuthenticatedUserId(client);
      final row = await client
          .from('application_settings')
          .select('order_cutoff_time, business_timezone')
          .limit(1)
          .maybeSingle();
      if (row == null) return const BusinessCutoffSettings();
      return BusinessCutoffSettings.fromMap(row);
    } catch (_) {
      return const BusinessCutoffSettings();
    }
  }

  @override
  Future<List<ConsumerProduct>> fetchActiveProducts() async {
    try {
      final client = _requireClient();
      _requireAuthenticatedUserId(client);
      final rows = await client
          .from('products')
          .select(
            'id, product_name, description, category, unit, price_paise, image_url, is_active, created_at, updated_at',
          )
          .eq('is_active', true)
          .order('category', ascending: true)
          .order('product_name', ascending: true);
      return rows
          .map((row) => ConsumerProduct.fromMap(Map<String, dynamic>.from(row)))
          .toList();
    } catch (e) {
      _rethrowFriendly(e, 'Unable to load products right now.');
    }
  }

  @override
  Future<List<ConsumerAddress>> fetchAddresses() async {
    try {
      final client = _requireClient();
      final uid = _requireAuthenticatedUserId(client);
      final rows = await client
          .from('customer_addresses')
          .select(
            'id, profile_id, recipient_name, phone, address_line, landmark, city, state, postal_code, latitude, longitude, delivery_instructions, is_default, created_at, updated_at',
          )
          .eq('profile_id', uid)
          .order('is_default', ascending: false)
          .order('created_at', ascending: false);
      return rows
          .map((row) => ConsumerAddress.fromMap(Map<String, dynamic>.from(row)))
          .toList();
    } catch (e) {
      _rethrowFriendly(e, 'Unable to load your delivery addresses.');
    }
  }

  @override
  Future<ConsumerAddress> createAddress(ConsumerAddressInput input) async {
    try {
      final client = _requireClient();
      final uid = _requireAuthenticatedUserId(client);
      if (input.isDefault) {
        await client
            .from('customer_addresses')
            .update({'is_default': false})
            .eq('profile_id', uid);
      }
      final row = await client
          .from('customer_addresses')
          .insert(input.toInsertMap(uid))
          .select()
          .single();
      return ConsumerAddress.fromMap(Map<String, dynamic>.from(row));
    } catch (e) {
      _rethrowFriendly(e, 'Unable to save delivery address.');
    }
  }

  @override
  Future<ConsumerAddress> updateAddress(
    String id,
    ConsumerAddressInput input,
  ) async {
    try {
      final client = _requireClient();
      final uid = _requireAuthenticatedUserId(client);
      if (input.isDefault) {
        await client
            .from('customer_addresses')
            .update({'is_default': false})
            .eq('profile_id', uid);
      }
      final row = await client
          .from('customer_addresses')
          .update(input.toUpdateMap())
          .eq('id', id)
          .eq('profile_id', uid)
          .select()
          .single();
      return ConsumerAddress.fromMap(Map<String, dynamic>.from(row));
    } catch (e) {
      _rethrowFriendly(e, 'Unable to update delivery address.');
    }
  }

  @override
  Future<void> deleteAddress(String id) async {
    try {
      final client = _requireClient();
      final uid = _requireAuthenticatedUserId(client);
      await client
          .from('customer_addresses')
          .delete()
          .eq('id', id)
          .eq('profile_id', uid);
    } catch (e) {
      _rethrowFriendly(e, 'Unable to delete delivery address.');
    }
  }

  @override
  Future<void> setDefaultAddress(String id) async {
    try {
      final client = _requireClient();
      final uid = _requireAuthenticatedUserId(client);
      await client
          .from('customer_addresses')
          .update({'is_default': false})
          .eq('profile_id', uid);
      await client
          .from('customer_addresses')
          .update({'is_default': true})
          .eq('id', id)
          .eq('profile_id', uid);
    } catch (e) {
      _rethrowFriendly(e, 'Unable to set default delivery address.');
    }
  }

  @override
  Future<List<ConsumerSubscription>> fetchSubscriptions() async {
    try {
      final client = _requireClient();
      final uid = _requireAuthenticatedUserId(client);
      final rows = await client
          .from('subscriptions')
          .select(
            'id, consumer_id, product_id, delivery_address_id, quantity, start_date, frequency, status, paused_until, cancelled_effective_date, created_at, updated_at, products(product_name, unit, price_paise), customer_addresses(recipient_name, address_line, city, postal_code), subscription_weekdays(weekday)',
          )
          .eq('consumer_id', uid)
          .order('created_at', ascending: false);
      return rows
          .map(
            (row) =>
                ConsumerSubscription.fromMap(Map<String, dynamic>.from(row)),
          )
          .toList();
    } catch (e) {
      _rethrowFriendly(e, 'Unable to load subscriptions.');
    }
  }

  @override
  Future<SubscriptionRpcResult> createSubscription({
    required String productId,
    required String deliveryAddressId,
    required int quantity,
    required DateTime startDate,
    required SubscriptionPlanFrequency frequency,
    List<int>? selectedWeekdays,
  }) async {
    try {
      final client = _requireClient();
      _requireAuthenticatedUserId(client);
      final params = <String, dynamic>{
        'p_product_id': productId,
        'p_delivery_address_id': deliveryAddressId,
        'p_quantity': quantity,
        'p_start_date': IstTimeUtils.formatIsoDate(startDate),
        'p_frequency': frequency.rpcValue,
        if (frequency == SubscriptionPlanFrequency.selectedWeekdays &&
            selectedWeekdays != null)
          'p_selected_weekdays': selectedWeekdays,
      };
      final res = await client.rpc(
        'create_consumer_subscription',
        params: params,
      );
      return SubscriptionRpcResult.fromDynamic(res);
    } catch (e) {
      _rethrowFriendly(e, 'Unable to create subscription.');
    }
  }

  @override
  Future<SubscriptionRpcResult> changeSubscriptionQuantity({
    required String subscriptionId,
    required int quantity,
    required DateTime effectiveDate,
  }) async {
    try {
      final client = _requireClient();
      _requireAuthenticatedUserId(client);
      final res = await client.rpc(
        'change_subscription_quantity',
        params: {
          'p_subscription_id': subscriptionId,
          'p_quantity': quantity,
          'p_effective_date': IstTimeUtils.formatIsoDate(effectiveDate),
        },
      );
      return SubscriptionRpcResult.fromDynamic(res);
    } catch (e) {
      _rethrowFriendly(e, 'Unable to update subscription quantity.');
    }
  }

  @override
  Future<SubscriptionRpcResult> skipSubscriptionDelivery({
    required String subscriptionId,
    required DateTime deliveryDate,
  }) async {
    try {
      final client = _requireClient();
      _requireAuthenticatedUserId(client);
      final res = await client.rpc(
        'skip_subscription_delivery',
        params: {
          'p_subscription_id': subscriptionId,
          'p_delivery_date': IstTimeUtils.formatIsoDate(deliveryDate),
        },
      );
      return SubscriptionRpcResult.fromDynamic(res);
    } catch (e) {
      _rethrowFriendly(e, 'Unable to skip delivery date.');
    }
  }

  @override
  Future<SubscriptionRpcResult> pauseSubscription({
    required String subscriptionId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final client = _requireClient();
      _requireAuthenticatedUserId(client);
      final res = await client.rpc(
        'pause_subscription',
        params: {
          'p_subscription_id': subscriptionId,
          'p_start_date': IstTimeUtils.formatIsoDate(startDate),
          'p_end_date': IstTimeUtils.formatIsoDate(endDate),
        },
      );
      return SubscriptionRpcResult.fromDynamic(res);
    } catch (e) {
      _rethrowFriendly(e, 'Unable to pause subscription.');
    }
  }

  @override
  Future<SubscriptionRpcResult> resumeSubscription({
    required String subscriptionId,
    required DateTime effectiveDate,
  }) async {
    try {
      final client = _requireClient();
      _requireAuthenticatedUserId(client);
      final res = await client.rpc(
        'resume_subscription',
        params: {
          'p_subscription_id': subscriptionId,
          'p_effective_date': IstTimeUtils.formatIsoDate(effectiveDate),
        },
      );
      return SubscriptionRpcResult.fromDynamic(res);
    } catch (e) {
      _rethrowFriendly(e, 'Unable to resume subscription.');
    }
  }

  @override
  Future<SubscriptionRpcResult> cancelSubscription({
    required String subscriptionId,
    required DateTime effectiveDate,
  }) async {
    try {
      final client = _requireClient();
      _requireAuthenticatedUserId(client);
      final res = await client.rpc(
        'cancel_subscription',
        params: {
          'p_subscription_id': subscriptionId,
          'p_effective_date': IstTimeUtils.formatIsoDate(effectiveDate),
        },
      );
      return SubscriptionRpcResult.fromDynamic(res);
    } catch (e) {
      _rethrowFriendly(e, 'Unable to cancel subscription.');
    }
  }

  @override
  Future<List<ConsumerOrder>> fetchOrders() async {
    try {
      final client = _requireClient();
      final uid = _requireAuthenticatedUserId(client);
      final rows = await client
          .from('daily_orders')
          .select(
            'id, consumer_id, product_id, delivery_address_id, source_subscription_id, source, client_request_id, delivery_date, quantity, unit_price_paise, total_amount_paise, delivery_address_snapshot, status, created_at, amount_due_paise, payment_status, products(product_name, unit)',
          )
          .eq('consumer_id', uid)
          .order('delivery_date', ascending: false)
          .order('created_at', ascending: false);
      return rows
          .map((row) => ConsumerOrder.fromMap(Map<String, dynamic>.from(row)))
          .toList();
    } catch (e) {
      _rethrowFriendly(e, 'Unable to load orders.');
    }
  }

  @override
  Future<AddonOrderResult> createAddonOrder({
    required String productId,
    required int quantity,
    required DateTime deliveryDate,
    required String deliveryAddressId,
    required String clientRequestId,
    required String fallbackProductName,
    required String fallbackUnit,
    String? offerId,
  }) async {
    try {
      final client = _requireClient();
      _requireAuthenticatedUserId(client);
      final dateStr = IstTimeUtils.formatIsoDate(deliveryDate);
      final hasOffer = offerId != null && offerId.trim().isNotEmpty;
      final res = await client.rpc(
        hasOffer ? 'create_addon_order_with_offer' : 'create_addon_order',
        params: {
          'p_product_id': productId,
          'p_quantity': quantity,
          'p_delivery_date': dateStr,
          'p_delivery_address_id': deliveryAddressId,
          'p_client_request_id': clientRequestId,
          if (hasOffer) 'p_offer_id': offerId.trim(),
        },
      );
      return AddonOrderResult.fromDynamic(
        res,
        fallbackProductName: fallbackProductName,
        fallbackUnit: fallbackUnit,
        fallbackQuantity: quantity,
        fallbackDeliveryDate: deliveryDate,
      );
    } catch (e) {
      _rethrowFriendly(e, 'Unable to place add-on order.');
    }
  }

  @override
  Future<WalletOverview> fetchWalletOverview({
    int limit = 25,
    DateTime? beforeCreatedAt,
    String? beforeId,
  }) async {
    try {
      final client = _requireClient();
      final uid = _requireAuthenticatedUserId(client);
      final res = await client.rpc(
        'get_consumer_wallet_overview',
        params: {
          'p_limit': limit,
          if (beforeCreatedAt != null)
            'p_before_created_at': beforeCreatedAt.toUtc().toIso8601String(),
          'p_before_id': ?beforeId,
        },
      );
      final overview = WalletOverview.fromDynamic(res);
      if (overview.balancePaise == 0 && overview.transactions.isEmpty) {
        final balanceRes = await client.rpc(
          'get_wallet_balance',
          params: {'p_consumer_id': uid},
        );
        if (balanceRes is num) {
          return WalletOverview(balancePaise: balanceRes.toInt());
        }
      }
      return overview;
    } catch (e) {
      _rethrowFriendly(e, 'Unable to load wallet overview.');
    }
  }

  @override
  Future<List<ConsumerOffer>> fetchAvailableOffers({
    String? search,
    int limit = 30,
    int offset = 0,
  }) async {
    try {
      final client = _requireClient();
      _requireAuthenticatedUserId(client);
      final res = await client.rpc(
        'list_consumer_available_offers',
        params: {
          'p_limit': limit,
          'p_offset': offset,
          if (search != null && search.trim().isNotEmpty)
            'p_search': search.trim(),
        },
      );
      final items = <ConsumerOffer>[];
      if (res is List) {
        for (final row in res) {
          if (row is Map) {
            items.add(ConsumerOffer.fromMap(Map<String, dynamic>.from(row)));
          }
        }
      } else if (res is Map && res['offers'] is List) {
        for (final row in res['offers'] as List) {
          if (row is Map) {
            items.add(ConsumerOffer.fromMap(Map<String, dynamic>.from(row)));
          }
        }
      }
      return items;
    } catch (e) {
      _rethrowFriendly(e, 'Unable to load available offers.');
    }
  }

  @override
  Future<OfferPreviewResult> previewOffer({
    required String offerId,
    required String offerName,
    required String productId,
    required int quantity,
  }) async {
    try {
      final client = _requireClient();
      _requireAuthenticatedUserId(client);
      final res = await client.rpc(
        'preview_consumer_offer',
        params: {
          'p_offer_id': offerId,
          'p_product_id': productId,
          'p_quantity': quantity,
        },
      );
      return OfferPreviewResult.fromDynamic(
        res,
        fallbackOfferId: offerId,
        fallbackOfferName: offerName,
      );
    } catch (e) {
      _rethrowFriendly(e, 'Unable to preview offer right now.');
    }
  }

  @override
  Future<List<OfferRedemptionRecord>> fetchOfferRedemptionHistory({
    int limit = 25,
    DateTime? beforeRedeemedAt,
    String? beforeId,
  }) async {
    try {
      final client = _requireClient();
      _requireAuthenticatedUserId(client);
      final res = await client.rpc(
        'get_consumer_offer_redemption_history',
        params: {
          'p_limit': limit,
          if (beforeRedeemedAt != null)
            'p_before_redeemed_at': beforeRedeemedAt.toUtc().toIso8601String(),
          'p_before_id': ?beforeId,
        },
      );
      final list = res is List
          ? res
          : (res is Map && res['redemptions'] is List
                ? res['redemptions'] as List
                : const []);
      return list
          .whereType<Map>()
          .map(
            (e) => OfferRedemptionRecord.fromMap(Map<String, dynamic>.from(e)),
          )
          .toList();
    } catch (e) {
      _rethrowFriendly(e, 'Unable to load offer redemption history.');
    }
  }

  @override
  Future<DeliveryStreakOverview> fetchStreakAndRewards() async {
    try {
      final client = _requireClient();
      _requireAuthenticatedUserId(client);
      final results = await Future.wait<dynamic>([
        client.rpc('get_consumer_delivery_streak'),
        client.rpc('get_consumer_streak_reward_overview'),
      ]);
      return DeliveryStreakOverview.fromDynamic(
        streakData: results[0],
        rewardOverviewData: results[1],
      );
    } catch (e) {
      _rethrowFriendly(e, 'Unable to load delivery streak and rewards.');
    }
  }
}
