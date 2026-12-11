import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/routes/app_routes.dart';
import '../../../../authentication/auth_models.dart';
import '../../../../authentication/auth_session_service.dart';
import '../../../data/consumer_repository.dart';
import '../../../models/consumer_models.dart';
import '../../widgets/consumer_placeholder_destination_screen.dart';
import '../dashboard_controller.dart';

class ConsumerHomeController extends GetxController {
  ConsumerHomeController({
    ConsumerRepository? repository,
    AuthSessionService? sessionService,
  }) : _repositoryOverride = repository,
       _sessionOverride = sessionService;

  final ConsumerRepository? _repositoryOverride;
  final AuthSessionService? _sessionOverride;

  ConsumerRepository get _repository =>
      _repositoryOverride ?? ConsumerRepositoryResolver.resolve();
  AuthSessionService? get _session =>
      _sessionOverride ??
      (Get.isRegistered<AuthSessionService>()
          ? Get.find<AuthSessionService>()
          : null);

  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();

  final Rxn<ConsumerAddress> defaultAddress = Rxn<ConsumerAddress>();
  final Rxn<ConsumerOrder> upcomingOrder = Rxn<ConsumerOrder>();
  final RxList<ConsumerSubscription> activeSubscriptions =
      <ConsumerSubscription>[].obs;
  final Rx<WalletOverview> walletOverview = WalletOverview.empty.obs;
  final Rx<DeliveryStreakOverview> streakOverview =
      DeliveryStreakOverview.empty.obs;
  final RxList<ConsumerOffer> availableOffers = <ConsumerOffer>[].obs;

  AuthUser? get currentUser => _session?.currentUser;

  String get greetingLine {
    final name = currentUser?.name.trim() ?? '';
    if (name.isEmpty || name == 'Worli Consumer') {
      return 'Good morning';
    }
    return 'Good morning, $name';
  }

  @override
  void onInit() {
    super.onInit();
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    isLoading.value = true;
    errorMessage.value = null;

    String? firstError;

    Future<T> guarded<T>(Future<T> Function() fn, T fallback) async {
      try {
        return await fn();
      } on ConsumerApiException catch (e) {
        firstError ??= e.message;
        return fallback;
      } catch (_) {
        firstError ??= 'Unable to load dashboard summary right now.';
        return fallback;
      }
    }

    try {
      final results = await Future.wait<dynamic>([
        guarded<List<ConsumerAddress>>(_repository.fetchAddresses, const []),
        guarded<List<ConsumerSubscription>>(
          _repository.fetchSubscriptions,
          const [],
        ),
        guarded<List<ConsumerOrder>>(_repository.fetchOrders, const []),
        guarded<WalletOverview>(
          () => _repository.fetchWalletOverview(limit: 5),
          WalletOverview.empty,
        ),
        guarded<DeliveryStreakOverview>(
          _repository.fetchStreakAndRewards,
          DeliveryStreakOverview.empty,
        ),
        guarded<List<ConsumerOffer>>(
          () => _repository.fetchAvailableOffers(limit: 5),
          const [],
        ),
      ]);

      final addresses = results[0] as List<ConsumerAddress>;
      defaultAddress.value = addresses.isEmpty
          ? null
          : addresses.firstWhere(
              (a) => a.isDefault,
              orElse: () => addresses.first,
            );

      final subs = results[1] as List<ConsumerSubscription>;
      activeSubscriptions.assignAll(
        subs.where((s) => s.status == SubscriptionRecordStatus.active).toList(),
      );

      final orders = results[2] as List<ConsumerOrder>;
      final upcoming = orders.where((o) => o.isUpcoming).toList()
        ..sort((a, b) {
          final da = a.deliveryDate;
          final db = b.deliveryDate;
          if (da == null && db == null) return 0;
          if (da == null) return 1;
          if (db == null) return -1;
          return da.compareTo(db);
        });
      upcomingOrder.value = upcoming.isEmpty ? null : upcoming.first;

      walletOverview.value = results[3] as WalletOverview;
      streakOverview.value = results[4] as DeliveryStreakOverview;
      availableOffers.assignAll(results[5] as List<ConsumerOffer>);

      errorMessage.value = firstError;
    } finally {
      isLoading.value = false;
    }
  }

  void _selectDashboardTab(int index) {
    if (Get.isRegistered<ConsumerDashboardController>()) {
      Get.find<ConsumerDashboardController>().changeTab(index);
    }
  }

  void onNotificationTap() {
    Get.to(
      () => const ConsumerPlaceholderDestinationScreen(
        title: 'Notifications',
        icon: Icons.notifications_outlined,
        heading: 'Notifications',
        description: 'Push alerts are not enabled in this phase. Check your Orders and Subscriptions tabs for live updates.',
      ),
    );
  }

  void onAddressTap() async {
    await Get.toNamed(AppRoutes.consumerDeliveryAddress);
    loadDashboardData();
  }

  void onViewDeliveryDetailsTap() {
    final order = upcomingOrder.value;
    if (order != null) {
      Get.toNamed(AppRoutes.consumerDeliveryDetails, arguments: order);
    } else {
      _selectDashboardTab(2);
    }
  }

  void onManageSubscriptionTap() async {
    await Get.toNamed(AppRoutes.consumerSubscriptions);
    loadDashboardData();
  }

  void onViewTransactionsTap() => _selectDashboardTab(3);

  void onViewAllOffersTap() {
    Get.toNamed(AppRoutes.consumerOffersRewards);
  }

  void onDeliveryStreakTap() {
    Get.toNamed(AppRoutes.consumerDeliveryStreak);
  }

  void onBrowseProductsTap() => _selectDashboardTab(1);

  void onViewOrdersTap() => _selectDashboardTab(2);

  void onOneTimeAddonTap() async {
    await Get.toNamed(AppRoutes.consumerOneTimeAddon);
    loadDashboardData();
  }
}
