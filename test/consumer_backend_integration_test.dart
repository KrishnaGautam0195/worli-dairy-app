import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import 'package:worli_dairy_app/app/app_router.dart';
import 'package:worli_dairy_app/core/routes/app_routes.dart';
import 'package:worli_dairy_app/core/services/shared_pref_service.dart';
import 'package:worli_dairy_app/core/theme/theme.dart';
import 'package:worli_dairy_app/features/authentication/auth_models.dart';
import 'package:worli_dairy_app/features/authentication/auth_session_service.dart';
import 'package:worli_dairy_app/features/consumer/data/consumer_repository.dart';
import 'package:worli_dairy_app/features/consumer/models/consumer_models.dart';
import 'package:worli_dairy_app/features/consumer/presentation/change_quantity/change_quantity_controller.dart';
import 'package:worli_dairy_app/features/consumer/presentation/create_subscription/create_subscription_controller.dart';
import 'package:worli_dairy_app/features/consumer/presentation/dashboard/deliveries/deliveries_controller.dart';
import 'package:worli_dairy_app/features/consumer/presentation/dashboard/deliveries/deliveries_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/dashboard/products/products_controller.dart';
import 'package:worli_dairy_app/features/consumer/presentation/dashboard/products/products_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/dashboard/wallet/wallet_controller.dart';
import 'package:worli_dairy_app/features/consumer/presentation/dashboard/wallet/wallet_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/delivery_address/delivery_address_controller.dart';
import 'package:worli_dairy_app/features/consumer/presentation/delivery_details/delivery_details_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/delivery_streak/delivery_streak_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/offer_details/offer_details_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/one_time_addon/one_time_addon_controller.dart';
import 'package:worli_dairy_app/features/consumer/presentation/subscription_details/subscription_details_controller.dart';

class FakeConsumerRepository implements ConsumerRepository {
  List<ConsumerProduct> productsToReturn = [];
  Object? productsError;

  List<ConsumerAddress> addressesToReturn = [];
  Object? addressesError;
  Completer<ConsumerAddress>? createAddressCompleter;
  int createAddressCalls = 0;

  List<ConsumerSubscription> subscriptionsToReturn = [];
  Completer<SubscriptionRpcResult>? createSubscriptionCompleter;
  int createSubscriptionCalls = 0;
  DateTime returnedEffectiveDate = DateTime(2026, 12, 12);

  List<ConsumerOrder> ordersToReturn = [];
  final List<String> receivedAddonClientRequestIds = [];
  Completer<AddonOrderResult>? addonCompleter;
  Object? addonError;

  WalletOverview walletToReturn = WalletOverview.empty;
  List<ConsumerOffer> offersToReturn = [];
  OfferPreviewResult? previewToReturn;
  List<OfferRedemptionRecord> redemptionsToReturn = [];
  DeliveryStreakOverview streakToReturn = DeliveryStreakOverview.empty;

  @override
  Future<BusinessCutoffSettings> fetchCutoffSettings() async =>
      const BusinessCutoffSettings();

  @override
  Future<List<ConsumerProduct>> fetchActiveProducts() async {
    if (productsError != null) throw productsError!;
    return productsToReturn;
  }

  @override
  Future<List<ConsumerAddress>> fetchAddresses() async {
    if (addressesError != null) throw addressesError!;
    return addressesToReturn;
  }

  @override
  Future<ConsumerAddress> createAddress(ConsumerAddressInput input) async {
    createAddressCalls++;
    if (createAddressCompleter != null) {
      return createAddressCompleter!.future;
    }
    final created = ConsumerAddress(
      id: 'addr-$createAddressCalls',
      profileId: 'cons-1',
      recipientName: input.recipientName,
      phone: input.phone,
      addressLine: input.addressLine,
      city: input.city,
      state: input.state,
      postalCode: input.postalCode,
      deliveryInstructions: input.deliveryInstructions,
      isDefault: input.isDefault,
    );
    addressesToReturn = [...addressesToReturn, created];
    return created;
  }

  @override
  Future<ConsumerAddress> updateAddress(
    String id,
    ConsumerAddressInput input,
  ) async {
    return ConsumerAddress(
      id: id,
      profileId: 'cons-1',
      recipientName: input.recipientName,
      phone: input.phone,
      addressLine: input.addressLine,
      city: input.city,
      state: input.state,
      postalCode: input.postalCode,
      isDefault: input.isDefault,
    );
  }

  @override
  Future<void> deleteAddress(String id) async {
    addressesToReturn = addressesToReturn.where((a) => a.id != id).toList();
  }

  @override
  Future<void> setDefaultAddress(String id) async {
    addressesToReturn = addressesToReturn
        .map(
          (a) => ConsumerAddress(
            id: a.id,
            profileId: a.profileId,
            recipientName: a.recipientName,
            phone: a.phone,
            addressLine: a.addressLine,
            city: a.city,
            state: a.state,
            postalCode: a.postalCode,
            isDefault: a.id == id,
          ),
        )
        .toList();
  }

  @override
  Future<List<ConsumerSubscription>> fetchSubscriptions() async =>
      subscriptionsToReturn;

  @override
  Future<SubscriptionRpcResult> createSubscription({
    required String productId,
    required String deliveryAddressId,
    required int quantity,
    required DateTime startDate,
    required SubscriptionPlanFrequency frequency,
    List<int>? selectedWeekdays,
  }) async {
    createSubscriptionCalls++;
    if (createSubscriptionCompleter != null) {
      return createSubscriptionCompleter!.future;
    }
    return SubscriptionRpcResult(
      subscriptionId: 'sub-new-1',
      effectiveDate: returnedEffectiveDate,
      message: 'Created',
    );
  }

  @override
  Future<SubscriptionRpcResult> changeSubscriptionQuantity({
    required String subscriptionId,
    required int quantity,
    required DateTime effectiveDate,
  }) async {
    return SubscriptionRpcResult(
      subscriptionId: subscriptionId,
      effectiveDate: returnedEffectiveDate,
      message: 'Quantity updated',
    );
  }

  @override
  Future<SubscriptionRpcResult> skipSubscriptionDelivery({
    required String subscriptionId,
    required DateTime deliveryDate,
  }) async {
    return SubscriptionRpcResult(
      subscriptionId: subscriptionId,
      effectiveDate: returnedEffectiveDate,
      message: 'Delivery skipped',
    );
  }

  @override
  Future<SubscriptionRpcResult> pauseSubscription({
    required String subscriptionId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    return SubscriptionRpcResult(
      subscriptionId: subscriptionId,
      effectiveDate: returnedEffectiveDate,
      message: 'Subscription paused',
    );
  }

  @override
  Future<SubscriptionRpcResult> resumeSubscription({
    required String subscriptionId,
    required DateTime effectiveDate,
  }) async {
    return SubscriptionRpcResult(
      subscriptionId: subscriptionId,
      effectiveDate: returnedEffectiveDate,
      message: 'Subscription resumed',
    );
  }

  @override
  Future<SubscriptionRpcResult> cancelSubscription({
    required String subscriptionId,
    required DateTime effectiveDate,
  }) async {
    return SubscriptionRpcResult(
      subscriptionId: subscriptionId,
      effectiveDate: returnedEffectiveDate,
      message: 'Subscription cancelled',
    );
  }

  @override
  Future<List<ConsumerOrder>> fetchOrders() async => ordersToReturn;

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
    receivedAddonClientRequestIds.add(clientRequestId);
    if (addonCompleter != null) {
      return addonCompleter!.future;
    }
    if (addonError != null) throw addonError!;
    return AddonOrderResult.fromDynamic(
      {
        'order': {
          'id': 'order-1',
          'delivery_date': IstTimeUtils.formatIsoDate(deliveryDate),
          'quantity': quantity,
          'total_amount_paise': offerId == null ? 13000 : 0,
          'amount_due_paise': offerId == null ? 13000 : 0,
          'status': 'placed',
          'payment_status': offerId == null ? 'pending' : 'not_required',
        },
        'wallet_transaction': null,
      },
      fallbackProductName: fallbackProductName,
      fallbackUnit: fallbackUnit,
      fallbackQuantity: quantity,
      fallbackDeliveryDate: deliveryDate,
    );
  }

  @override
  Future<WalletOverview> fetchWalletOverview({
    int limit = 25,
    DateTime? beforeCreatedAt,
    String? beforeId,
  }) async => walletToReturn;

  @override
  Future<List<ConsumerOffer>> fetchAvailableOffers({
    String? search,
    int limit = 30,
    int offset = 0,
  }) async => offersToReturn;

  @override
  Future<OfferPreviewResult> previewOffer({
    required String offerId,
    required String offerName,
    required String productId,
    required int quantity,
  }) async {
    if (previewToReturn != null) return previewToReturn!;
    return OfferPreviewResult(
      offerId: offerId,
      offerName: offerName,
      grossAmountPaise: 10000,
      discountAmountPaise: 2500,
      finalPayablePaise: 7500,
      isEligible: true,
    );
  }

  @override
  Future<List<OfferRedemptionRecord>> fetchOfferRedemptionHistory({
    int limit = 25,
    DateTime? beforeRedeemedAt,
    String? beforeId,
  }) async => redemptionsToReturn;

  @override
  Future<DeliveryStreakOverview> fetchStreakAndRewards() async =>
      streakToReturn;
}

Widget _wrapScreen({required String initialRoute}) {
  return Sizer(
    builder: (context, orientation, deviceType) {
      return GetMaterialApp(
        initialRoute: initialRoute,
        getPages: AppRouter.buildPages(isWebOverride: false),
        theme: AppTheme.lightTheme,
      );
    },
  );
}

void main() {
  late FakeConsumerRepository fakeRepo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPrefService.init();
    Get.testMode = true;
    Get.reset();
    fakeRepo = FakeConsumerRepository();
    Get.put<ConsumerRepository>(fakeRepo, permanent: true);

    final session = Get.put<AuthSessionService>(
      AuthSessionService(),
      permanent: true,
    );
    session.setSession(
      const AuthUser(
        id: 'cons-uuid-1',
        name: 'Meera Nair',
        phone: '+919876543210',
        role: UserRole.consumer,
        isActive: true,
      ),
    );
  });

  tearDown(() {
    Get.reset();
  });

  group(
    'Consumer models, INR formatting, IST cutoff, and null-safe parsing',
    () {
      test('Product parsing & paise-to-INR formatting handle whole and fractional rupees', () {
        final whole = ConsumerProduct.fromMap(const {
          'id': 'p1',
          'product_name': 'A2 Cow Milk',
          'description': 'Fresh bottle',
          'category': 'Milk',
          'unit': '500 ml',
          'price_paise': 6500,
          'is_active': true,
        });
        final fractional = ConsumerProduct.fromMap(const {
          'id': 'p2',
          'product_name': 'Chaas',
          'category': 'Buttermilk',
          'unit': '250 ml',
          'price_paise': 2550,
          'is_active': true,
        });

        expect(whole.formattedPrice, '₹65');
        expect(whole.productName, 'A2 Cow Milk');
        expect(fractional.formattedPrice, '₹25.50');
      });

      test(
        'Address validation enforces required fields and 6-digit postal code',
        () {
          const invalid = ConsumerAddressInput(
            recipientName: '',
            phone: '123',
            addressLine: '',
            city: '',
            state: '',
            postalCode: '4001',
          );
          final errors = invalid.validateFields();
          expect(errors['recipientName'], isNotNull);
          expect(errors['phone'], isNotNull);
          expect(errors['addressLine'], isNotNull);
          expect(errors['city'], isNotNull);
          expect(errors['state'], isNotNull);
          expect(errors['postalCode'], contains('6-digit'));

          const valid = ConsumerAddressInput(
            recipientName: 'Meera Nair',
            phone: '+919876543210',
            addressLine: '402 Sea View, Worli',
            city: 'Mumbai',
            state: 'Maharashtra',
            postalCode: '400018',
          );
          expect(valid.validateFields(), isEmpty);
        },
      );

      test('20:00 IST cutoff enforces tomorrow before cutoff and day-after at/after cutoff', () {
        // 19:59 IST == 14:29 UTC on Dec 10 -> tomorrow Dec 11
        final beforeCutoffUtc = DateTime.utc(2026, 12, 10, 14, 29);
        expect(
          IstTimeUtils.isAtOrAfterCutoff(utcNow: beforeCutoffUtc),
          isFalse,
        );
        expect(
          IstTimeUtils.earliestEligibleDate(utcNow: beforeCutoffUtc),
          DateTime(2026, 12, 11),
        );

        // 20:00 IST == 14:30 UTC on Dec 10 -> day after tomorrow Dec 12
        final atCutoffUtc = DateTime.utc(2026, 12, 10, 14, 30);
        expect(IstTimeUtils.isAtOrAfterCutoff(utcNow: atCutoffUtc), isTrue);
        expect(
          IstTimeUtils.earliestEligibleDate(utcNow: atCutoffUtc),
          DateTime(2026, 12, 12),
        );
        expect(
          IstTimeUtils.cutoffExplanation(utcNow: atCutoffUtc),
          contains('12 Dec 2026'),
        );
      });

      test('Add-on response parses safely when wallet_transaction is null for pending and zero-payable orders', () {
        final pendingRes = AddonOrderResult.fromDynamic(
          {
            'order': {
              'id': 'ord-pending',
              'delivery_date': '2026-12-12',
              'quantity': 2,
              'total_amount_paise': 13000,
              'amount_due_paise': 13000,
              'status': 'placed',
              'payment_status': 'pending',
            },
            'wallet_transaction': null,
          },
          fallbackProductName: 'Cow Milk',
          fallbackUnit: '500 ml',
          fallbackQuantity: 2,
          fallbackDeliveryDate: DateTime(2026, 12, 12),
        );

        expect(pendingRes.walletTransaction, isNull);
        expect(pendingRes.paymentStatus, OrderPaymentStatus.pending);
        expect(pendingRes.fulfillmentStatus, OrderFulfillmentStatus.placed);
        expect(pendingRes.amountDuePaise, 13000);

        final zeroPayableRes = AddonOrderResult.fromDynamic(
          {
            'daily_order': {
              'id': 'ord-free',
              'delivery_date': '2026-12-12',
              'quantity': 1,
              'total_amount_paise': 4000,
              'amount_due_paise': 0,
              'status': 'placed',
              'payment_status': 'not_required',
            },
            'wallet_transaction': null,
            'offer_redemption': {'id': 'red-1', 'discount_amount_paise': 4000},
          },
          fallbackProductName: 'Fresh Curd',
          fallbackUnit: '400 g',
          fallbackQuantity: 1,
          fallbackDeliveryDate: DateTime(2026, 12, 12),
        );

        expect(zeroPayableRes.walletTransaction, isNull);
        expect(zeroPayableRes.paymentStatus, OrderPaymentStatus.notRequired);
        expect(zeroPayableRes.amountDuePaise, 0);
        expect(zeroPayableRes.offerRedemption, isNotNull);
      });

      test('Unsupported free_addon streak milestone type is filtered out', () {
        final streak = DeliveryStreakOverview.fromDynamic(
          streakData: {'current_streak_days': 6, 'longest_streak_days': 9},
          rewardOverviewData: {
            'milestones': [
              {
                'id': 'm1',
                'milestone_days': 7,
                'reward_type': 'wallet_credit',
                'wallet_amount_paise': 5000,
                'reward_status': 'upcoming',
              },
              {
                'id': 'm2',
                'milestone_days': 14,
                'reward_type': 'free_addon',
                'reward_status': 'locked',
              },
            ],
          },
        );

        expect(streak.currentStreakDays, 6);
        expect(streak.milestones.length, 1);
        expect(streak.milestones.first.milestoneDays, 7);
      });
    },
  );

  group('Product Catalogue, Address CRUD, Subscriptions, Add-ons, Orders, Wallet, Offers widgets', () {
    testWidgets(
      'Products screen shows error + retry, empty, and parsed INR prices',
      (WidgetTester tester) async {
        fakeRepo.productsError = const ConsumerApiException(
          'Catalog offline for maintenance.',
        );
        final controller = Get.put(ConsumerProductsController());

        await tester.pumpWidget(
          Sizer(
            builder: (_, _, _) => GetMaterialApp(
              theme: AppTheme.lightTheme,
              home: ConsumerProductsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Unable to Load Products'), findsOneWidget);
        expect(find.text('Catalog offline for maintenance.'), findsOneWidget);

        // Retry with empty list
        fakeRepo.productsError = null;
        fakeRepo.productsToReturn = [];
        await tester.tap(find.byKey(const Key('products_retry_button')));
        await tester.pumpAndSettle();
        expect(find.text('No products found'), findsOneWidget);

        // Load real product items
        fakeRepo.productsToReturn = [
          const ConsumerProduct(
            id: 'prod-milk',
            productName: 'Gir Cow Milk',
            description: 'Farm bottled A2 milk',
            category: 'Milk',
            unit: '1 L',
            pricePaise: 9500,
            isActive: true,
          ),
        ];
        await controller.loadProducts();
        await tester.pumpAndSettle();

        expect(find.text('Gir Cow Milk'), findsOneWidget);
        expect(find.text('₹95'), findsOneWidget);
        expect(find.text('Sample'), findsNothing);
      },
    );

    testWidgets(
      'Address screen validates 6-digit postal code and prevents duplicate create submissions',
      (WidgetTester tester) async {
        final pendingCreate = Completer<ConsumerAddress>();
        fakeRepo.createAddressCompleter = pendingCreate;

        await tester.pumpWidget(
          _wrapScreen(initialRoute: AppRoutes.consumerDeliveryAddress),
        );
        await tester.pumpAndSettle();

        // Empty list opens form automatically
        await tester.enterText(
          find.byKey(const Key('address_recipient_field')),
          'Meera Nair',
        );
        await tester.enterText(
          find.byKey(const Key('address_phone_field')),
          '9876543210',
        );
        await tester.enterText(
          find.byKey(const Key('address_line_field')),
          '12 Worli Sea Face',
        );
        await tester.enterText(
          find.byKey(const Key('address_pin_field')),
          '400',
        );
        await tester.ensureVisible(
          find.byKey(const Key('address_save_button')),
        );
        await tester.tap(find.byKey(const Key('address_save_button')));
        await tester.pump();
        expect(find.text('Enter a valid 6-digit postal code.'), findsOneWidget);
        expect(fakeRepo.createAddressCalls, 0);

        // Fix postal code & tap Save twice rapidly -> only 1 create call fires
        await tester.enterText(
          find.byKey(const Key('address_pin_field')),
          '400018',
        );
        final saveBtn = find.byKey(const Key('address_save_button'));
        await tester.ensureVisible(saveBtn);
        await tester.tap(saveBtn);
        await tester.pump();
        await tester.tap(saveBtn);
        await tester.pump();

        expect(fakeRepo.createAddressCalls, 1);

        final savedAddr = const ConsumerAddress(
          id: 'addr-1',
          profileId: 'cons-uuid-1',
          recipientName: 'Meera Nair',
          phone: '9876543210',
          addressLine: '12 Worli Sea Face',
          city: 'Mumbai',
          state: 'Maharashtra',
          postalCode: '400018',
          isDefault: true,
        );
        fakeRepo.addressesToReturn = [savedAddr];
        pendingCreate.complete(savedAddr);
        await tester.pumpAndSettle();

        expect(find.text('Delivery address added.'), findsOneWidget);
        expect(
          find.text('12 Worli Sea Face, Mumbai, Maharashtra - 400018'),
          findsOneWidget,
        );

        if (Get.isRegistered<ConsumerDeliveryAddressController>()) {
          Get.delete<ConsumerDeliveryAddressController>(force: true);
        }
      },
    );

    test('Subscription controller prevents duplicate submits and reports backend effective_date', () async {
      fakeRepo.productsToReturn = const [
        ConsumerProduct(
          id: 'p1',
          productName: 'Cow Milk',
          category: 'Milk',
          unit: '500 ml',
          pricePaise: 3200,
          isActive: true,
        ),
      ];
      fakeRepo.addressesToReturn = const [
        ConsumerAddress(
          id: 'a1',
          profileId: 'cons-uuid-1',
          recipientName: 'Meera',
          phone: '9876543210',
          addressLine: 'Worli',
          city: 'Mumbai',
          state: 'MH',
          postalCode: '400018',
          isDefault: true,
        ),
      ];
      fakeRepo.returnedEffectiveDate = DateTime(2026, 12, 14);
      final completer = Completer<SubscriptionRpcResult>();
      fakeRepo.createSubscriptionCompleter = completer;

      final createCtrl = Get.put(ConsumerCreateSubscriptionController());
      await createCtrl.loadFormDependencies();

      createCtrl.selectFrequency(SubscriptionPlanFrequency.selectedWeekdays);
      createCtrl.toggleWeekday(1);
      createCtrl.toggleWeekday(5);

      // Fire two overlapping confirms
      final f1 = createCtrl.confirmSubscription();
      final f2 = createCtrl.confirmSubscription();
      expect(createCtrl.isSubmitting.value, isTrue);
      expect(fakeRepo.createSubscriptionCalls, 1);

      completer.complete(
        SubscriptionRpcResult(
          subscriptionId: 'sub-9',
          effectiveDate: DateTime(2026, 12, 14),
        ),
      );
      await Future.wait([f1, f2]);

      expect(
        createCtrl.confirmationResult.value?.effectiveDate,
        DateTime(2026, 12, 14),
      );

      // Verify subscription actions (change quantity, resume, cancel)
      final sub = ConsumerSubscription(
        id: 'sub-9',
        consumerId: 'cons-uuid-1',
        productId: 'p1',
        deliveryAddressId: 'a1',
        quantity: 1,
        frequency: SubscriptionPlanFrequency.daily,
        status: SubscriptionRecordStatus.paused,
        productName: 'Cow Milk',
        productUnit: '500 ml',
      );

      Get.arguments; // clear
      final qtyCtrl = ConsumerChangeQuantityController()
        ..subscription.value = sub;
      await qtyCtrl.confirmChange();
      expect(
        qtyCtrl.confirmationResult.value?.effectiveDate,
        DateTime(2026, 12, 14),
      );

      final detailsCtrl = ConsumerSubscriptionDetailsController()
        ..subscription.value = sub;
      await detailsCtrl.resumeSubscription(
        effectiveDate: DateTime(2026, 12, 14),
      );
      expect(detailsCtrl.actionSuccessMessage.value, contains('14 Dec 2026'));

      await detailsCtrl.cancelSubscription(
        effectiveDate: DateTime(2026, 12, 14),
      );
      expect(detailsCtrl.actionSuccessMessage.value, contains('14 Dec 2026'));
    });

    testWidgets(
      'One-Time Add-on reuses same client_request_id across retries and renders Payment Pending & null wallet_transaction safely',
      (WidgetTester tester) async {
        fakeRepo.productsToReturn = const [
          ConsumerProduct(
            id: 'prod-ghee',
            productName: 'Desi Ghee',
            category: 'Ghee',
            unit: '500 ml',
            pricePaise: 32000,
            isActive: true,
          ),
        ];
        fakeRepo.addressesToReturn = const [
          ConsumerAddress(
            id: 'addr-1',
            profileId: 'cons-uuid-1',
            recipientName: 'Meera Nair',
            phone: '9876543210',
            addressLine: 'Worli Sea Face',
            city: 'Mumbai',
            state: 'MH',
            postalCode: '400018',
            isDefault: true,
          ),
        ];
        fakeRepo.addonError = const ConsumerApiException(
          'Temporary timeout, please retry.',
        );

        await tester.pumpWidget(
          _wrapScreen(initialRoute: AppRoutes.consumerOneTimeAddon),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key('addon_review_button')),
        );
        await tester.tap(find.byKey(const Key('addon_review_button')));
        await tester.pumpAndSettle();

        // First attempt fails -> keeps client_request_id
        await tester.tap(find.byKey(const Key('addon_confirm_button')));
        await tester.pumpAndSettle();
        expect(find.text('Temporary timeout, please retry.'), findsOneWidget);

        // Retry succeeds with same client_request_id
        fakeRepo.addonError = null;
        await tester.tap(find.byKey(const Key('addon_confirm_button')));
        await tester.pumpAndSettle();

        expect(fakeRepo.receivedAddonClientRequestIds.length, 2);
        expect(
          fakeRepo.receivedAddonClientRequestIds[0],
          fakeRepo.receivedAddonClientRequestIds[1],
        );

        expect(find.text('Add-on Order Confirmed'), findsOneWidget);
        expect(find.text('Payment Pending'), findsOneWidget);
        expect(
          find.textContaining('Wallet balance was not debited'),
          findsOneWidget,
        );

        if (Get.isRegistered<ConsumerOneTimeAddonController>()) {
          Get.delete<ConsumerOneTimeAddonController>(force: true);
        }
      },
    );

    testWidgets(
      'Orders & Delivery Details keep fulfillment status, payment status (including legacy), and amount due strictly separate',
      (WidgetTester tester) async {
        final today = IstTimeUtils.todayIst();
        fakeRepo.ordersToReturn = [
          ConsumerOrder(
            id: 'ord-delivered-pending',
            consumerId: 'cons-uuid-1',
            productId: 'p1',
            productName: 'Cow Milk',
            productUnit: '500 ml',
            deliveryAddressId: 'a1',
            source: 'addon',
            deliveryDate: today.subtract(const Duration(days: 1)),
            quantity: 2,
            unitPricePaise: 6000,
            totalAmountPaise: 12000,
            amountDuePaise: 12000,
            fulfillmentStatus: OrderFulfillmentStatus.delivered,
            paymentStatus: OrderPaymentStatus.pending,
          ),
          ConsumerOrder(
            id: 'ord-legacy',
            consumerId: 'cons-uuid-1',
            productId: 'p1',
            productName: 'Buffalo Milk',
            productUnit: '500 ml',
            deliveryAddressId: 'a1',
            source: 'subscription',
            deliveryDate: today.subtract(const Duration(days: 2)),
            quantity: 1,
            unitPricePaise: 7000,
            totalAmountPaise: 7000,
            amountDuePaise: 0,
            fulfillmentStatus: OrderFulfillmentStatus.delivered,
            paymentStatus: OrderPaymentStatus.legacy,
          ),
        ];

        Get.put(ConsumerDeliveriesController());
        await tester.pumpWidget(
          Sizer(
            builder: (_, _, _) => GetMaterialApp(
              getPages: AppRouter.buildPages(isWebOverride: false),
              theme: AppTheme.lightTheme,
              home: Scaffold(body: ConsumerDeliveriesScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Switch to All Orders tab
        await tester.tap(find.byKey(const Key('deliveries_tab_1')));
        await tester.pumpAndSettle();

        expect(find.text('Cow Milk'), findsOneWidget);
        expect(find.text('Fulfillment: Delivered'), findsWidgets);
        expect(find.text('Payment: Payment Pending'), findsOneWidget);
        expect(find.text('Due: ₹120'), findsOneWidget);
        expect(find.text('Payment: Legacy Order'), findsOneWidget);

        // Open Legacy order details -> must not describe it as paid or unpaid
        await tester.tap(find.byKey(const Key('order_card_ord-legacy')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerDeliveryDetailsScreen), findsOneWidget);
        expect(find.text('Legacy Order'), findsOneWidget);
        expect(
          find.textContaining('not marked paid or unpaid'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Wallet, Offer Preview, Redemption History, and Delivery Streak display live backend state honestly',
      (WidgetTester tester) async {
        fakeRepo.walletToReturn = WalletOverview(
          balancePaise: 45050,
          transactions: [
            WalletTransactionRecord(
              id: 'tx-1',
              transactionType: 'admin_credit',
              amountPaise: 50000,
              balanceAfterPaise: 45050,
              reason: 'Opening balance adjustment',
              createdAt: DateTime.utc(2026, 12, 9, 10, 0),
            ),
          ],
        );

        Get.put(ConsumerWalletController());
        await tester.pumpWidget(
          Sizer(
            builder: (_, _, _) => GetMaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(body: ConsumerWalletScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('₹450.50'), findsOneWidget);
        expect(
          find.textContaining(
            'Online wallet recharge and online payment are not enabled',
          ),
          findsOneWidget,
        );
        expect(
          find.textContaining('Opening balance adjustment'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Offer Preview, Redemption History, and Delivery Streak display live backend state honestly',
      (WidgetTester tester) async {
        // Offer Preview & Redemption History
        const offer = ConsumerOffer(
          id: 'off-1',
          name: 'MILK25',
          description: 'Save on milk add-ons',
          offerType: 'fixed_discount',
          fixedDiscountPaise: 2500,
        );
        fakeRepo.offersToReturn = [offer];
        fakeRepo.productsToReturn = const [
          ConsumerProduct(
            id: 'p1',
            productName: 'Cow Milk',
            category: 'Milk',
            unit: '500 ml',
            pricePaise: 10000,
            isActive: true,
          ),
        ];
        fakeRepo.redemptionsToReturn = [
          OfferRedemptionRecord(
            id: 'red-1',
            offerId: 'off-1',
            offerNameSnapshot: 'MILK25',
            dailyOrderId: 'ord-1',
            grossOrderAmountPaise: 10000,
            discountAmountPaise: 2500,
            finalPayablePaise: 7500,
            redeemedAt: DateTime.utc(2026, 12, 9),
          ),
        ];
        fakeRepo.streakToReturn = const DeliveryStreakOverview(
          currentStreakDays: 5,
          longestStreakDays: 12,
          milestones: [
            StreakMilestoneRecord(
              id: 'ms-1',
              milestoneDays: 7,
              rewardType: 'wallet_credit',
              rewardAmountPaise: 5000,
              rewardStatus: 'upcoming',
            ),
          ],
        );

        await tester.pumpWidget(
          _wrapScreen(initialRoute: AppRoutes.consumerOffersRewards),
        );
        await tester.pumpAndSettle();

        expect(find.text('MILK25'), findsWidgets);
        expect(find.text('Offer Redemption History'), findsOneWidget);
        expect(find.textContaining('Saved ₹25 • Final ₹75'), findsOneWidget);

        // Open Offer Details -> verifies server preview
        await tester.tap(find.byKey(const Key('offer_preview_off-1')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerOfferDetailsScreen), findsOneWidget);
        expect(find.text('Server Offer Preview'), findsOneWidget);
        expect(find.text('₹75'), findsOneWidget);

        // Navigate back to Offers & Rewards and open Delivery Streak via card
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('open_delivery_streak_button')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerDeliveryStreakScreen), findsOneWidget);
        expect(find.text('5 Days'), findsOneWidget);
        expect(find.text('Vacation Pause Behavior'), findsOneWidget);
        expect(find.text('7-Day Milestone'), findsOneWidget);
      },
    );
  });
}
