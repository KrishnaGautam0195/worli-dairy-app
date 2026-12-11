import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../core/routes/app_routes.dart';
import '../features/admin/authentication/admin_auth_service.dart';
import '../features/admin/authentication/admin_entry_screen.dart';
import '../features/admin/authentication/admin_login_binding.dart';
import '../features/admin/authentication/admin_splash_binding.dart';
import '../features/admin/authentication/admin_splash_screen.dart';
import '../features/admin/presentation/complaints/admin_complaints_screen.dart';
import '../features/admin/presentation/customers/admin_customers_screen.dart';
import '../features/admin/presentation/dashboard/admin_dashboard_binding.dart';
import '../features/admin/presentation/dashboard/admin_dashboard_screen.dart';
import '../features/admin/presentation/deliveries/admin_deliveries_screen.dart';
import '../features/admin/presentation/demand/admin_demand_screen.dart';
import '../features/admin/presentation/not_found/admin_not_found_screen.dart';
import '../features/admin/presentation/offers/admin_offers_screen.dart';
import '../features/admin/presentation/products/admin_products_screen.dart';
import '../features/admin/presentation/reports/admin_reports_screen.dart';
import '../features/admin/presentation/riders/admin_riders_screen.dart';
import '../features/admin/presentation/settings/admin_settings_screen.dart';
import '../features/authentication/auth_binding.dart';
import '../features/authentication/auth_models.dart';
import '../features/authentication/auth_session_service.dart';
import '../features/authentication/login_screen.dart';
import '../features/authentication/otp_verification_screen.dart';
import '../features/consumer/presentation/about_legal/about_legal_binding.dart';
import '../features/consumer/presentation/about_legal/about_legal_screen.dart';
import '../features/consumer/presentation/bottle_return/bottle_return_binding.dart';
import '../features/consumer/presentation/bottle_return/bottle_return_screen.dart';
import '../features/consumer/presentation/change_quantity/change_quantity_binding.dart';
import '../features/consumer/presentation/change_quantity/change_quantity_screen.dart';
import '../features/consumer/presentation/create_subscription/create_subscription_binding.dart';
import '../features/consumer/presentation/create_subscription/create_subscription_screen.dart';
import '../features/consumer/presentation/dashboard/dashboard_binding.dart';
import '../features/consumer/presentation/dashboard/dashboard_screen.dart';
import '../features/consumer/presentation/delivery_address/delivery_address_binding.dart';
import '../features/consumer/presentation/delivery_address/delivery_address_screen.dart';
import '../features/consumer/presentation/delivery_details/delivery_details_binding.dart';
import '../features/consumer/presentation/delivery_details/delivery_details_screen.dart';
import '../features/consumer/presentation/delivery_instructions/delivery_instructions_binding.dart';
import '../features/consumer/presentation/delivery_instructions/delivery_instructions_screen.dart';
import '../features/consumer/presentation/delivery_streak/delivery_streak_binding.dart';
import '../features/consumer/presentation/delivery_streak/delivery_streak_screen.dart';
import '../features/consumer/presentation/edit_profile/edit_profile_binding.dart';
import '../features/consumer/presentation/edit_profile/edit_profile_screen.dart';
import '../features/consumer/presentation/monthly_statement/monthly_statement_binding.dart';
import '../features/consumer/presentation/monthly_statement/monthly_statement_screen.dart';
import '../features/consumer/presentation/notification_preferences/notification_preferences_binding.dart';
import '../features/consumer/presentation/notification_preferences/notification_preferences_screen.dart';
import '../features/consumer/presentation/offer_details/offer_details_binding.dart';
import '../features/consumer/presentation/offer_details/offer_details_screen.dart';
import '../features/consumer/presentation/offers_rewards/offers_rewards_binding.dart';
import '../features/consumer/presentation/offers_rewards/offers_rewards_screen.dart';
import '../features/consumer/presentation/one_time_addon/one_time_addon_binding.dart';
import '../features/consumer/presentation/one_time_addon/one_time_addon_screen.dart';
import '../features/consumer/presentation/pause_subscription/pause_subscription_binding.dart';
import '../features/consumer/presentation/pause_subscription/pause_subscription_screen.dart';
import '../features/consumer/presentation/payment_review/payment_review_binding.dart';
import '../features/consumer/presentation/payment_review/payment_review_screen.dart';
import '../features/consumer/presentation/product_details/product_details_binding.dart';
import '../features/consumer/presentation/product_details/product_details_screen.dart';
import '../features/consumer/presentation/recharge_wallet/recharge_wallet_binding.dart';
import '../features/consumer/presentation/recharge_wallet/recharge_wallet_screen.dart';
import '../features/consumer/presentation/skip_tomorrow/skip_tomorrow_binding.dart';
import '../features/consumer/presentation/skip_tomorrow/skip_tomorrow_screen.dart';
import '../features/consumer/presentation/subscription_details/subscription_details_binding.dart';
import '../features/consumer/presentation/subscription_details/subscription_details_screen.dart';
import '../features/consumer/presentation/subscriptions/subscriptions_binding.dart';
import '../features/consumer/presentation/subscriptions/subscriptions_screen.dart';
import '../features/consumer/presentation/support/support_binding.dart';
import '../features/consumer/presentation/support/support_screen.dart';
import '../features/consumer/presentation/transaction_details/transaction_details_binding.dart';
import '../features/consumer/presentation/transaction_details/transaction_details_screen.dart';
import '../features/consumer/presentation/transaction_history/transaction_history_binding.dart';
import '../features/consumer/presentation/transaction_history/transaction_history_screen.dart';
import '../features/rider/presentation/dashboard/dashboard_binding.dart';
import '../features/rider/presentation/dashboard/dashboard_screen.dart';
import '../features/rider/presentation/delivery_actions/delivery_actions_binding.dart';
import '../features/rider/presentation/delivery_actions/delivery_actions_screen.dart';
import '../features/rider/presentation/pending_sync/pending_sync_binding.dart';
import '../features/rider/presentation/pending_sync/pending_sync_screen.dart';
import '../features/rider/presentation/proof_of_delivery/proof_of_delivery_binding.dart';
import '../features/rider/presentation/proof_of_delivery/proof_of_delivery_screen.dart';
import '../features/rider/presentation/stop_details/stop_details_binding.dart';
import '../features/rider/presentation/stop_details/stop_details_screen.dart';
import '../features/role_selection/role_selection_binding.dart';
import '../features/role_selection/role_selection_screen.dart';
import '../features/splash/splash.dart';
import '../features/splash/splash_binding.dart';

/// Protects Consumer & Rider mobile routes using verified session role & active status.
class RoleGuardMiddleware extends GetMiddleware {
  RoleGuardMiddleware({required this.requiredRole});

  final UserRole requiredRole;

  @override
  RouteSettings? redirect(String? route) {
    if (!Get.isRegistered<AuthSessionService>()) {
      return const RouteSettings(name: AppRoutes.roleSelection);
    }

    final session = Get.find<AuthSessionService>();
    final user = session.currentUser;
    if (!session.isAuthenticated || user == null || !user.isActive) {
      if (Get.isRegistered<AdminMockAuthService>() &&
          Get.find<AdminMockAuthService>().isLoggedIn) {
        return const RouteSettings(name: AppRoutes.adminDashboard);
      }
      return const RouteSettings(name: AppRoutes.roleSelection);
    }

    if (user.role != requiredRole) {
      switch (user.role) {
        case UserRole.consumer:
          return const RouteSettings(name: AppRoutes.consumerNavigation);
        case UserRole.rider:
          return const RouteSettings(name: AppRoutes.riderNavigation);
        case UserRole.admin:
          return const RouteSettings(name: AppRoutes.adminDashboard);
      }
    }

    return null;
  }
}

/// Protects Admin Web routes.
///
/// Denies access if a non-admin mobile user (`consumer` / `rider`) is signed in
/// and requires authenticated Admin access via [AdminMockAuthService] until
/// trusted Supabase Admin authentication is implemented.
class AdminAuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    if (Get.isRegistered<AuthSessionService>()) {
      final session = Get.find<AuthSessionService>();
      final user = session.currentUser;
      if (session.isAuthenticated && user != null) {
        if (!user.isActive) {
          return const RouteSettings(name: AppRoutes.adminLogin);
        }
        if (user.role == UserRole.consumer) {
          return const RouteSettings(name: AppRoutes.consumerNavigation);
        }
        if (user.role == UserRole.rider) {
          return const RouteSettings(name: AppRoutes.riderNavigation);
        }
      }
    }

    if (!Get.isRegistered<AdminMockAuthService>() ||
        !Get.find<AdminMockAuthService>().isLoggedIn) {
      return const RouteSettings(name: AppRoutes.adminLogin);
    }
    return null;
  }
}

/// Prevents GetX prefix-tree fallback from silently matching `/` or `/admin`
/// for unknown paths such as `/unknown` or `/admin/nonexistent`.
class ExactPathMiddleware extends GetMiddleware {
  ExactPathMiddleware(this.expectedPath);

  final String expectedPath;

  @override
  RouteSettings? redirect(String? route) {
    final normalized = (route ?? '').split('?').first;
    if (normalized != expectedPath) {
      return const RouteSettings(name: AppRoutes.notFound);
    }
    return null;
  }
}

/// Application-level router mapping Web Admin, Mobile Consumer/Rider, and fallback routes.
class AppRouter {
  const AppRouter._();

  static String? initialRouteFor({bool isWeb = kIsWeb}) {
    // Returning null on Web instructs Flutter to resolve the active browser URL
    // directly (supporting `/`, `/admin`, `/admin/dashboard`, nested paths, and
    // browser refresh via Cloudflare Pages SPA fallback).
    return isWeb ? null : AppRoutes.splash;
  }

  static GetPage unknownRoute({bool? isWebOverride}) {
    return GetPage(
      name: AppRoutes.notFound,
      page: () => AdminNotFoundScreen(isWebOverride: isWebOverride),
    );
  }

  static List<GetPage> buildPages({bool? isWebOverride}) {
    final isWeb = isWebOverride ?? kIsWeb;

    return [
      // Platform-aware root route:
      // - Web: `/` opens the one-time Admin Web Splash before Admin Login.
      // - Mobile/Android: `/` maps to Splash.
      GetPage(
        name: AppRoutes.root,
        page: () => isWeb ? const AdminSplashScreen() : Splash(),
        binding: isWeb ? AdminSplashBinding() : SplashBinding(),
        middlewares: [ExactPathMiddleware(AppRoutes.root)],
      ),
      GetPage(
        name: AppRoutes.notFound,
        page: () => AdminNotFoundScreen(isWebOverride: isWebOverride),
      ),
      GetPage(
        name: AppRoutes.splash,
        page: () => Splash(),
        binding: SplashBinding(),
      ),
      GetPage(
        name: AppRoutes.roleSelection,
        page: () => RoleSelectionScreen(),
        binding: RoleSelectionBinding(),
      ),
      GetPage(
        name: AppRoutes.roleSelectionLegacy,
        page: () => RoleSelectionScreen(),
        binding: RoleSelectionBinding(),
      ),

      // Mobile Auth
      GetPage(
        name: AppRoutes.login,
        page: () => LoginScreen(),
        binding: AuthBinding(),
      ),
      GetPage(
        name: AppRoutes.otpVerification,
        page: () => OtpVerificationScreen(),
      ),

      // Admin Web Routes
      GetPage(
        name: AppRoutes.adminLogin,
        page: () => const AdminEntryScreen(),
        binding: AdminLoginBinding(),
        middlewares: [ExactPathMiddleware(AppRoutes.adminLogin)],
      ),
      GetPage(
        name: AppRoutes.adminDashboard,
        page: () => const AdminDashboardScreen(),
        binding: AdminDashboardBinding(),
        middlewares: [AdminAuthMiddleware()],
      ),
      GetPage(
        name: AppRoutes.adminProducts,
        page: () => const AdminProductsScreen(),
        middlewares: [AdminAuthMiddleware()],
      ),
      GetPage(
        name: AppRoutes.adminCustomers,
        page: () => const AdminCustomersScreen(),
        middlewares: [AdminAuthMiddleware()],
      ),
      GetPage(
        name: AppRoutes.adminDemand,
        page: () => const AdminDemandScreen(),
        middlewares: [AdminAuthMiddleware()],
      ),
      GetPage(
        name: AppRoutes.adminRiders,
        page: () => const AdminRidersScreen(),
        middlewares: [AdminAuthMiddleware()],
      ),
      GetPage(
        name: AppRoutes.adminDeliveries,
        page: () => const AdminDeliveriesScreen(),
        middlewares: [AdminAuthMiddleware()],
      ),
      GetPage(
        name: AppRoutes.adminOffers,
        page: () => const AdminOffersScreen(),
        middlewares: [AdminAuthMiddleware()],
      ),
      GetPage(
        name: AppRoutes.adminReports,
        page: () => const AdminReportsScreen(),
        middlewares: [AdminAuthMiddleware()],
      ),
      GetPage(
        name: AppRoutes.adminComplaints,
        page: () => const AdminComplaintsScreen(),
        middlewares: [AdminAuthMiddleware()],
      ),
      GetPage(
        name: AppRoutes.adminSettings,
        page: () => const AdminSettingsScreen(),
        middlewares: [AdminAuthMiddleware()],
      ),

      // Consumer Mobile Routes
      GetPage(
        name: AppRoutes.consumerNavigation,
        page: () => ConsumerDashboardScreen(),
        binding: ConsumerDashboardBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerProductDetails,
        page: () => ConsumerProductDetailsScreen(),
        binding: ConsumerProductDetailsBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerSubscriptions,
        page: () => ConsumerSubscriptionsScreen(),
        binding: ConsumerSubscriptionsBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerCreateSubscription,
        page: () => ConsumerCreateSubscriptionScreen(),
        binding: ConsumerCreateSubscriptionBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerSubscriptionDetails,
        page: () => ConsumerSubscriptionDetailsScreen(),
        binding: ConsumerSubscriptionDetailsBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerChangeQuantity,
        page: () => ConsumerChangeQuantityScreen(),
        binding: ConsumerChangeQuantityBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerSkipTomorrow,
        page: () => ConsumerSkipTomorrowScreen(),
        binding: ConsumerSkipTomorrowBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerPauseSubscription,
        page: () => ConsumerPauseSubscriptionScreen(),
        binding: ConsumerPauseSubscriptionBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerDeliveryDetails,
        page: () => ConsumerDeliveryDetailsScreen(),
        binding: ConsumerDeliveryDetailsBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerOneTimeAddon,
        page: () => ConsumerOneTimeAddonScreen(),
        binding: ConsumerOneTimeAddonBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerDeliveryInstructions,
        page: () => ConsumerDeliveryInstructionsScreen(),
        binding: ConsumerDeliveryInstructionsBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerRechargeWallet,
        page: () => ConsumerRechargeWalletScreen(),
        binding: ConsumerRechargeWalletBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerPaymentReview,
        page: () => ConsumerPaymentReviewScreen(),
        binding: ConsumerPaymentReviewBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerTransactionHistory,
        page: () => ConsumerTransactionHistoryScreen(),
        binding: ConsumerTransactionHistoryBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerTransactionDetails,
        page: () => ConsumerTransactionDetailsScreen(),
        binding: ConsumerTransactionDetailsBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerMonthlyStatement,
        page: () => ConsumerMonthlyStatementScreen(),
        binding: ConsumerMonthlyStatementBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerOffersRewards,
        page: () => ConsumerOffersRewardsScreen(),
        binding: ConsumerOffersRewardsBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerOfferDetails,
        page: () => ConsumerOfferDetailsScreen(),
        binding: ConsumerOfferDetailsBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerDeliveryStreak,
        page: () => ConsumerDeliveryStreakScreen(),
        binding: ConsumerDeliveryStreakBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerEditProfile,
        page: () => ConsumerEditProfileScreen(),
        binding: ConsumerEditProfileBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerDeliveryAddress,
        page: () => ConsumerDeliveryAddressScreen(),
        binding: ConsumerDeliveryAddressBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerBottleReturn,
        page: () => ConsumerBottleReturnScreen(),
        binding: ConsumerBottleReturnBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerSupport,
        page: () => ConsumerSupportScreen(),
        binding: ConsumerSupportBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerNotificationPreferences,
        page: () => ConsumerNotificationPreferencesScreen(),
        binding: ConsumerNotificationPreferencesBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),
      GetPage(
        name: AppRoutes.consumerAboutLegal,
        page: () => ConsumerAboutLegalScreen(),
        binding: ConsumerAboutLegalBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.consumer)],
      ),

      // Rider Mobile Routes
      GetPage(
        name: AppRoutes.riderNavigation,
        page: () => RiderDashboardScreen(),
        binding: RiderDashboardBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.rider)],
      ),
      GetPage(
        name: AppRoutes.riderStopDetails,
        page: () => RiderStopDetailsScreen(),
        binding: RiderStopDetailsBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.rider)],
      ),
      GetPage(
        name: AppRoutes.riderDeliveryActions,
        page: () => RiderDeliveryActionsScreen(),
        binding: RiderDeliveryActionsBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.rider)],
      ),
      GetPage(
        name: AppRoutes.riderProofOfDelivery,
        page: () => RiderProofOfDeliveryScreen(),
        binding: RiderProofOfDeliveryBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.rider)],
      ),
      GetPage(
        name: AppRoutes.riderPendingSync,
        page: () => RiderPendingSyncScreen(),
        binding: RiderPendingSyncBinding(),
        middlewares: [RoleGuardMiddleware(requiredRole: UserRole.rider)],
      ),
    ];
  }
}
