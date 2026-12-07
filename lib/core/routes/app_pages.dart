import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../features/authentication/auth_binding.dart';
import '../../features/authentication/auth_models.dart';
import '../../features/authentication/auth_session_service.dart';
import '../../features/authentication/login_screen.dart';
import '../../features/authentication/otp_verification_screen.dart';
import '../../features/consumer/presentation/about_legal/about_legal_binding.dart';
import '../../features/consumer/presentation/about_legal/about_legal_screen.dart';
import '../../features/consumer/presentation/bottle_return/bottle_return_binding.dart';
import '../../features/consumer/presentation/bottle_return/bottle_return_screen.dart';
import '../../features/consumer/presentation/change_quantity/change_quantity_binding.dart';
import '../../features/consumer/presentation/change_quantity/change_quantity_screen.dart';
import '../../features/consumer/presentation/create_subscription/create_subscription_binding.dart';
import '../../features/consumer/presentation/create_subscription/create_subscription_screen.dart';
import '../../features/consumer/presentation/dashboard/dashboard_binding.dart';
import '../../features/consumer/presentation/dashboard/dashboard_screen.dart';
import '../../features/consumer/presentation/delivery_address/delivery_address_binding.dart';
import '../../features/consumer/presentation/delivery_address/delivery_address_screen.dart';
import '../../features/consumer/presentation/delivery_details/delivery_details_binding.dart';
import '../../features/consumer/presentation/delivery_details/delivery_details_screen.dart';
import '../../features/consumer/presentation/delivery_instructions/delivery_instructions_binding.dart';
import '../../features/consumer/presentation/delivery_instructions/delivery_instructions_screen.dart';
import '../../features/consumer/presentation/delivery_streak/delivery_streak_binding.dart';
import '../../features/consumer/presentation/delivery_streak/delivery_streak_screen.dart';
import '../../features/consumer/presentation/edit_profile/edit_profile_binding.dart';
import '../../features/consumer/presentation/edit_profile/edit_profile_screen.dart';
import '../../features/consumer/presentation/monthly_statement/monthly_statement_binding.dart';
import '../../features/consumer/presentation/monthly_statement/monthly_statement_screen.dart';
import '../../features/consumer/presentation/notification_preferences/notification_preferences_binding.dart';
import '../../features/consumer/presentation/notification_preferences/notification_preferences_screen.dart';
import '../../features/consumer/presentation/offer_details/offer_details_binding.dart';
import '../../features/consumer/presentation/offer_details/offer_details_screen.dart';
import '../../features/consumer/presentation/offers_rewards/offers_rewards_binding.dart';
import '../../features/consumer/presentation/offers_rewards/offers_rewards_screen.dart';
import '../../features/consumer/presentation/one_time_addon/one_time_addon_binding.dart';
import '../../features/consumer/presentation/one_time_addon/one_time_addon_screen.dart';
import '../../features/consumer/presentation/pause_subscription/pause_subscription_binding.dart';
import '../../features/consumer/presentation/pause_subscription/pause_subscription_screen.dart';
import '../../features/consumer/presentation/payment_review/payment_review_binding.dart';
import '../../features/consumer/presentation/payment_review/payment_review_screen.dart';
import '../../features/consumer/presentation/product_details/product_details_binding.dart';
import '../../features/consumer/presentation/product_details/product_details_screen.dart';
import '../../features/consumer/presentation/recharge_wallet/recharge_wallet_binding.dart';
import '../../features/consumer/presentation/recharge_wallet/recharge_wallet_screen.dart';
import '../../features/consumer/presentation/skip_tomorrow/skip_tomorrow_binding.dart';
import '../../features/consumer/presentation/skip_tomorrow/skip_tomorrow_screen.dart';
import '../../features/consumer/presentation/subscription_details/subscription_details_binding.dart';
import '../../features/consumer/presentation/subscription_details/subscription_details_screen.dart';
import '../../features/consumer/presentation/subscriptions/subscriptions_binding.dart';
import '../../features/consumer/presentation/subscriptions/subscriptions_screen.dart';
import '../../features/consumer/presentation/support/support_binding.dart';
import '../../features/consumer/presentation/support/support_screen.dart';
import '../../features/consumer/presentation/transaction_details/transaction_details_binding.dart';
import '../../features/consumer/presentation/transaction_details/transaction_details_screen.dart';
import '../../features/consumer/presentation/transaction_history/transaction_history_binding.dart';
import '../../features/consumer/presentation/transaction_history/transaction_history_screen.dart';
import '../../features/rider/presentation/dashboard/dashboard_binding.dart';
import '../../features/rider/presentation/dashboard/dashboard_screen.dart';
import '../../features/rider/presentation/delivery_actions/delivery_actions_binding.dart';
import '../../features/rider/presentation/delivery_actions/delivery_actions_screen.dart';
import '../../features/rider/presentation/pending_sync/pending_sync_binding.dart';
import '../../features/rider/presentation/pending_sync/pending_sync_screen.dart';
import '../../features/rider/presentation/proof_of_delivery/proof_of_delivery_binding.dart';
import '../../features/rider/presentation/proof_of_delivery/proof_of_delivery_screen.dart';
import '../../features/rider/presentation/stop_details/stop_details_binding.dart';
import '../../features/rider/presentation/stop_details/stop_details_screen.dart';
import '../../features/role_selection/role_selection_binding.dart';
import '../../features/role_selection/role_selection_screen.dart';
import '../../features/splash/splash.dart';
import '../../features/splash/splash_binding.dart';
import 'app_routes.dart';

class RoleGuardMiddleware extends GetMiddleware {
  final UserRole requiredRole;

  RoleGuardMiddleware({required this.requiredRole});

  @override
  RouteSettings? redirect(String? route) {
    if (!Get.isRegistered<AuthSessionService>()) {
      return const RouteSettings(name: AppRoutes.roleSelection);
    }

    final session = Get.find<AuthSessionService>();
    if (!session.isAuthenticated) {
      return const RouteSettings(name: AppRoutes.roleSelection);
    }

    if (session.currentRole != requiredRole) {
      return RouteSettings(
        name: session.currentRole == UserRole.consumer
            ? AppRoutes.consumerNavigation
            : AppRoutes.riderNavigation,
      );
    }

    return null;
  }
}

class AppPages {
  static List<GetPage> pageList = [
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
      name: AppRoutes.login,
      page: () => LoginScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.otpVerification,
      page: () => OtpVerificationScreen(),
    ),
    GetPage(
      name: AppRoutes.consumerNavigation,
      page: () => ConsumerDashboardScreen(),
      binding: ConsumerDashboardBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerProductDetails,
      page: () => ConsumerProductDetailsScreen(),
      binding: ConsumerProductDetailsBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerSubscriptions,
      page: () => ConsumerSubscriptionsScreen(),
      binding: ConsumerSubscriptionsBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerCreateSubscription,
      page: () => ConsumerCreateSubscriptionScreen(),
      binding: ConsumerCreateSubscriptionBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerSubscriptionDetails,
      page: () => ConsumerSubscriptionDetailsScreen(),
      binding: ConsumerSubscriptionDetailsBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerChangeQuantity,
      page: () => ConsumerChangeQuantityScreen(),
      binding: ConsumerChangeQuantityBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerSkipTomorrow,
      page: () => ConsumerSkipTomorrowScreen(),
      binding: ConsumerSkipTomorrowBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerPauseSubscription,
      page: () => ConsumerPauseSubscriptionScreen(),
      binding: ConsumerPauseSubscriptionBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerDeliveryDetails,
      page: () => ConsumerDeliveryDetailsScreen(),
      binding: ConsumerDeliveryDetailsBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerOneTimeAddon,
      page: () => ConsumerOneTimeAddonScreen(),
      binding: ConsumerOneTimeAddonBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerDeliveryInstructions,
      page: () => ConsumerDeliveryInstructionsScreen(),
      binding: ConsumerDeliveryInstructionsBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerRechargeWallet,
      page: () => ConsumerRechargeWalletScreen(),
      binding: ConsumerRechargeWalletBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerPaymentReview,
      page: () => ConsumerPaymentReviewScreen(),
      binding: ConsumerPaymentReviewBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerTransactionHistory,
      page: () => ConsumerTransactionHistoryScreen(),
      binding: ConsumerTransactionHistoryBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerTransactionDetails,
      page: () => ConsumerTransactionDetailsScreen(),
      binding: ConsumerTransactionDetailsBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerMonthlyStatement,
      page: () => ConsumerMonthlyStatementScreen(),
      binding: ConsumerMonthlyStatementBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerOffersRewards,
      page: () => ConsumerOffersRewardsScreen(),
      binding: ConsumerOffersRewardsBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerOfferDetails,
      page: () => ConsumerOfferDetailsScreen(),
      binding: ConsumerOfferDetailsBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerDeliveryStreak,
      page: () => ConsumerDeliveryStreakScreen(),
      binding: ConsumerDeliveryStreakBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerEditProfile,
      page: () => ConsumerEditProfileScreen(),
      binding: ConsumerEditProfileBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerDeliveryAddress,
      page: () => ConsumerDeliveryAddressScreen(),
      binding: ConsumerDeliveryAddressBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerBottleReturn,
      page: () => ConsumerBottleReturnScreen(),
      binding: ConsumerBottleReturnBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerSupport,
      page: () => ConsumerSupportScreen(),
      binding: ConsumerSupportBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerNotificationPreferences,
      page: () => ConsumerNotificationPreferencesScreen(),
      binding: ConsumerNotificationPreferencesBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.consumerAboutLegal,
      page: () => ConsumerAboutLegalScreen(),
      binding: ConsumerAboutLegalBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.consumer),
      ],
    ),
    GetPage(
      name: AppRoutes.riderNavigation,
      page: () => RiderDashboardScreen(),
      binding: RiderDashboardBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.rider),
      ],
    ),
    GetPage(
      name: AppRoutes.riderStopDetails,
      page: () => RiderStopDetailsScreen(),
      binding: RiderStopDetailsBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.rider),
      ],
    ),
    GetPage(
      name: AppRoutes.riderDeliveryActions,
      page: () => RiderDeliveryActionsScreen(),
      binding: RiderDeliveryActionsBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.rider),
      ],
    ),
    GetPage(
      name: AppRoutes.riderProofOfDelivery,
      page: () => RiderProofOfDeliveryScreen(),
      binding: RiderProofOfDeliveryBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.rider),
      ],
    ),
    GetPage(
      name: AppRoutes.riderPendingSync,
      page: () => RiderPendingSyncScreen(),
      binding: RiderPendingSyncBinding(),
      middlewares: [
        RoleGuardMiddleware(requiredRole: UserRole.rider),
      ],
    ),
  ];
}
