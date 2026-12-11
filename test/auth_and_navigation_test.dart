import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:worli_dairy_app/core/routes/app_pages.dart';
import 'package:worli_dairy_app/core/routes/app_routes.dart';
import 'package:worli_dairy_app/core/theme/theme.dart';
import 'package:worli_dairy_app/features/authentication/auth_models.dart';
import 'package:worli_dairy_app/features/authentication/auth_repository.dart';
import 'package:worli_dairy_app/features/authentication/auth_session_service.dart';
import 'package:worli_dairy_app/features/consumer/presentation/about_legal/about_legal_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/bottle_return/bottle_return_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/change_quantity/change_quantity_controller.dart';
import 'package:worli_dairy_app/features/consumer/presentation/change_quantity/change_quantity_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/create_subscription/create_subscription_controller.dart';
import 'package:worli_dairy_app/features/consumer/presentation/create_subscription/create_subscription_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/dashboard/dashboard_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/delivery_address/delivery_address_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/delivery_details/delivery_details_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/delivery_instructions/delivery_instructions_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/delivery_streak/delivery_streak_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/edit_profile/edit_profile_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/monthly_statement/monthly_statement_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/notification_preferences/notification_preferences_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/offer_details/offer_details_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/offers_rewards/offers_rewards_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/one_time_addon/one_time_addon_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/payment_review/payment_review_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/recharge_wallet/recharge_wallet_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/support/support_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/transaction_details/transaction_details_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/transaction_history/transaction_history_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/pause_subscription/pause_subscription_controller.dart';
import 'package:worli_dairy_app/features/consumer/presentation/pause_subscription/pause_subscription_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/product_details/product_details_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/skip_tomorrow/skip_tomorrow_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/subscription_details/subscription_details_screen.dart';
import 'package:worli_dairy_app/features/consumer/presentation/subscriptions/subscriptions_screen.dart';
import 'package:worli_dairy_app/features/rider/presentation/dashboard/dashboard_screen.dart';
import 'package:worli_dairy_app/features/rider/presentation/dashboard/delivery_history/delivery_history_screen.dart';
import 'package:worli_dairy_app/features/rider/presentation/dashboard/load_summary/load_summary_screen.dart';
import 'package:worli_dairy_app/features/rider/presentation/dashboard/profile/profile_screen.dart';
import 'package:worli_dairy_app/features/rider/presentation/delivery_actions/delivery_actions_screen.dart';
import 'package:worli_dairy_app/features/rider/presentation/pending_sync/pending_sync_screen.dart';
import 'package:worli_dairy_app/features/rider/presentation/proof_of_delivery/proof_of_delivery_screen.dart';
import 'package:worli_dairy_app/features/rider/presentation/stop_details/stop_details_screen.dart';
import 'package:worli_dairy_app/features/rider/services/rider_map_launcher_service.dart';
import 'package:worli_dairy_app/features/role_selection/role_selection_screen.dart';

Widget _buildTestApp({String initialRoute = AppRoutes.roleSelection}) {
  return Sizer(
    builder: (context, orientation, deviceType) {
      return GetMaterialApp(
        initialRoute: initialRoute,
        getPages: AppPages.pageList,
        theme: AppTheme.lightTheme,
      );
    },
  );
}

void main() {
  setUp(() {
    Get.testMode = true;
    Get.reset();
    Get.put<AuthRepository>(MockAuthRepository(), permanent: true);
    Get.put<AuthSessionService>(AuthSessionService(), permanent: true);
  });

  tearDown(() {
    Get.reset();
  });

  group('MockAuthRepository static flow', () {
    final repo = MockAuthRepository();

    test(
      'Any valid phone number requests OTP and verifies with 123456',
      () async {
        final req = await repo.requestOtp(
          role: UserRole.consumer,
          phoneNumber: '9999999999',
        );
        expect(req.isSuccess, isTrue);

        final verify = await repo.verifyOtp(
          role: UserRole.consumer,
          phoneNumber: '9999999999',
          otp: '123456',
        );
        expect(verify.isSuccess, isTrue);
        expect(verify.user?.phone, '9999999999');
        expect(verify.user?.role, UserRole.consumer);
      },
    );

    test('Rider verifies with 123456 and preserves rider role', () async {
      final verify = await repo.verifyOtp(
        role: UserRole.rider,
        phoneNumber: '8888888888',
        otp: '123456',
      );
      expect(verify.isSuccess, isTrue);
      expect(verify.user?.phone, '8888888888');
      expect(verify.user?.role, UserRole.rider);
    });

    test('Incorrect OTP returns error', () async {
      final verify = await repo.verifyOtp(
        role: UserRole.consumer,
        phoneNumber: '9876543210',
        otp: '000000',
      );
      expect(verify.isSuccess, isFalse);
      expect(verify.errorMessage, contains('Incorrect OTP'));
    });
  });

  group('UI flow, Consumer Home Dashboard, role guards, and logout', () {
    testWidgets(
      'Consumer login -> Home Dashboard sections -> 5 tabs -> Subscriptions/Offers navigation -> logout',
      (WidgetTester tester) async {
        await tester.pumpWidget(_buildTestApp());
        await tester.pumpAndSettle();

        expect(find.byType(RoleSelectionScreen), findsOneWidget);

        final continueConsumer = find.text('Continue as Consumer');
        await tester.ensureVisible(continueConsumer);
        await tester.tap(continueConsumer);
        await tester.pumpAndSettle();

        // Invalid phone validation
        await tester.enterText(
          find.byKey(const Key('phone_text_field')),
          '12345',
        );
        await tester.tap(find.byKey(const Key('login_continue_button')));
        await tester.pump();
        expect(
          find.text('Enter a valid 10-digit Indian mobile number.'),
          findsOneWidget,
        );

        // Valid phone number -> OTP -> Home Dashboard
        await tester.enterText(
          find.byKey(const Key('phone_text_field')),
          '9998887776',
        );
        await tester.tap(find.byKey(const Key('login_continue_button')));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('otp_text_field')),
          '123456',
        );
        await tester.tap(find.byKey(const Key('verify_otp_button')));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();

        expect(find.byType(ConsumerDashboardScreen), findsOneWidget);

        // Verify 5 bottom navigation items
        final bottomNav = find.byType(BottomNavigationBar);
        expect(
          find.descendant(of: bottomNav, matching: find.text('Home')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: bottomNav, matching: find.text('Products')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: bottomNav, matching: find.text('Deliveries')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: bottomNav, matching: find.text('Wallet')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: bottomNav, matching: find.text('Profile')),
          findsOneWidget,
        );

        // Verify Home Dashboard sections
        expect(find.text('Good morning'), findsOneWidget);
        expect(find.text("Today's Delivery"), findsOneWidget);
        expect(find.text('5:00 AM – 7:00 AM'), findsOneWidget);
        expect(find.text('My Subscription'), findsOneWidget);
        expect(find.text('My Wallet'), findsOneWidget);
        expect(find.text('₹—'), findsOneWidget);
        expect(find.text('Your Delivery Streak'), findsOneWidget);
        expect(find.text('Offers & Rewards'), findsOneWidget);
        expect(find.text('Quick Actions'), findsOneWidget);

        // Navigate to Subscriptions from Home -> Manage Subscription
        final manageSubBtn = find.byKey(
          const Key('home_manage_subscription_button'),
        );
        await tester.ensureVisible(manageSubBtn);
        await tester.tap(manageSubBtn);
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerSubscriptionsScreen), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();

        // Navigate to Offers & Rewards from Home -> View All
        final viewAllOffersBtn = find.byKey(
          const Key('home_offers_view_all_button'),
        );
        await tester.ensureVisible(viewAllOffersBtn);
        await tester.tap(viewAllOffersBtn);
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerOffersRewardsScreen), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();

        // Quick Action: Browse Products switches to Products Catalogue
        final browseProductsTile = find.byKey(
          const Key('quick_action_browse_products'),
        );
        await tester.ensureVisible(browseProductsTile);
        await tester.tap(browseProductsTile);
        await tester.pumpAndSettle();
        expect(find.text('Our Products'), findsOneWidget);
        expect(find.text('Cow Milk'), findsOneWidget);
        expect(find.text('500 ml'), findsWidgets);
        expect(find.text('₹60'), findsOneWidget);

        // Category filter: Paneer
        await tester.tap(find.byKey(const Key('product_category_Paneer')));
        await tester.pumpAndSettle();
        expect(find.text('Fresh Paneer (Sample)'), findsOneWidget);
        expect(find.text('Cow Milk'), findsNothing);

        // Reset back to All
        await tester.tap(find.byKey(const Key('product_category_All')));
        await tester.pumpAndSettle();
        expect(find.text('Cow Milk'), findsOneWidget);

        // Search interaction & empty state + clear
        await tester.enterText(
          find.byKey(const Key('products_search_field')),
          'NoSuchDairyItem',
        );
        await tester.pumpAndSettle();
        expect(find.text('No products found'), findsOneWidget);
        await tester.tap(find.byKey(const Key('products_clear_search_button')));
        await tester.pumpAndSettle();
        expect(find.text('Cow Milk'), findsOneWidget);

        // Search for Cow -> open Product Details -> Subscribe placeholder
        await tester.enterText(
          find.byKey(const Key('products_search_field')),
          'Cow',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('view_details_cow_milk_500ml')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerProductDetailsScreen), findsOneWidget);
        expect(find.text('Product Details'), findsOneWidget);
        expect(find.text('Cow Milk'), findsOneWidget);
        expect(find.text('₹60'), findsOneWidget);

        await tester.tap(
          find.byKey(const Key('product_details_subscribe_button')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerCreateSubscriptionScreen), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.pageBack();
        await tester.pumpAndSettle();

        // Role guard blocks Rider route
        final session = Get.find<AuthSessionService>();
        Get.toNamed(AppRoutes.riderNavigation);
        await tester.pumpAndSettle();
        expect(find.byType(RiderDashboardScreen), findsNothing);
        expect(find.byType(ConsumerDashboardScreen), findsOneWidget);

        // Logout clears session and returns to Role Selection
        await tester.tap(
          find.descendant(of: bottomNav, matching: find.text('Profile')),
        );
        await tester.pumpAndSettle();
        final logoutBtn = find.byKey(const Key('consumer_logout_button'));
        await tester.ensureVisible(logoutBtn);
        await tester.tap(logoutBtn);
        await tester.pumpAndSettle();

        expect(session.isAuthenticated, isFalse);
        expect(session.currentRole, isNull);
        expect(find.byType(RoleSelectionScreen), findsOneWidget);
      },
    );

    testWidgets(
      'Rider flow: any valid phone -> OTP -> 4 menu items -> role guard',
      (WidgetTester tester) async {
        await tester.pumpWidget(_buildTestApp());
        await tester.pumpAndSettle();

        final continueRider = find.text('Continue as Rider');
        await tester.ensureVisible(continueRider);
        await tester.tap(continueRider);
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('phone_text_field')),
          '9876501234',
        );
        await tester.tap(find.byKey(const Key('login_continue_button')));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('otp_text_field')),
          '123456',
        );
        await tester.tap(find.byKey(const Key('verify_otp_button')));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();

        expect(find.byType(RiderDashboardScreen), findsOneWidget);
        final riderNav = find.byType(BottomNavigationBar);
        expect(
          find.descendant(of: riderNav, matching: find.text("Today's Route")),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: riderNav,
            matching: find.text('Delivery History'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(of: riderNav, matching: find.text('Load Summary')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: riderNav, matching: find.text('Profile')),
          findsOneWidget,
        );

        // Rider cannot access Consumer route or Subscriptions
        Get.toNamed(AppRoutes.consumerNavigation);
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerDashboardScreen), findsNothing);
        expect(find.byType(RiderDashboardScreen), findsOneWidget);
      },
    );
  });

  group('Module 3: Consumer Subscriptions flow and validations', () {
    testWidgets(
      'My Subscriptions -> Create Subscription -> Details -> Change Qty -> Skip Tomorrow -> Pause Date Range',
      (WidgetTester tester) async {
        final session = Get.find<AuthSessionService>();
        session.setSession(
          const AuthUser(
            id: 'CONS-001',
            name: 'Worli Consumer',
            phone: '9876543210',
            role: UserRole.consumer,
          ),
        );

        await tester.pumpWidget(
          _buildTestApp(initialRoute: AppRoutes.consumerSubscriptions),
        );
        await tester.pumpAndSettle();

        // 1. My Subscriptions screen + empty state toggle
        expect(find.byType(ConsumerSubscriptionsScreen), findsOneWidget);
        expect(find.text('My Subscriptions'), findsOneWidget);
        expect(find.text('Subscribed Product Placeholder'), findsOneWidget);

        await tester.tap(
          find.byKey(const Key('subscriptions_toggle_empty_button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('No Subscriptions Yet'), findsOneWidget);

        await tester.tap(
          find.byKey(const Key('subscriptions_toggle_empty_button')),
        );
        await tester.pumpAndSettle();

        // 2. Create Subscription flow
        await tester.tap(find.byKey(const Key('subscriptions_create_button')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerCreateSubscriptionScreen), findsOneWidget);

        expect(find.text('Daily'), findsWidgets);
        expect(find.text('Alternate Days'), findsOneWidget);
        expect(find.text('Selected Weekdays'), findsOneWidget);

        // Select Selected Weekdays -> submit without weekdays or start date -> validation
        final selectedWeekdaysChip = find.byKey(
          const Key('freq_selectedWeekdays'),
        );
        await tester.ensureVisible(selectedWeekdaysChip);
        await tester.tap(selectedWeekdaysChip);
        await tester.pumpAndSettle();

        final createSubmitBtn = find.byKey(
          const Key('create_subscription_submit_button'),
        );
        await tester.ensureVisible(createSubmitBtn);
        await tester.tap(createSubmitBtn);
        await tester.pumpAndSettle();
        expect(
          find.text('Please select at least one weekday.'),
          findsOneWidget,
        );
        expect(find.text('Please select a start date.'), findsOneWidget);

        // Pick weekdays + increment quantity + valid start date -> confirmation
        await tester.ensureVisible(find.byKey(const Key('weekday_Mon')));
        await tester.tap(find.byKey(const Key('weekday_Mon')));
        await tester.tap(find.byKey(const Key('weekday_Fri')));
        await tester.ensureVisible(
          find.byKey(const Key('create_sub_qty_plus')),
        );
        await tester.tap(find.byKey(const Key('create_sub_qty_plus')));

        final createCtrl = Get.find<ConsumerCreateSubscriptionController>();
        createCtrl.setStartDate(DateTime.now().add(const Duration(days: 1)));
        await tester.pumpAndSettle();

        await tester.ensureVisible(createSubmitBtn);
        await tester.tap(createSubmitBtn);
        await tester.pumpAndSettle();
        expect(find.text('Subscription Preview Ready'), findsOneWidget);
        await tester.tap(
          find.byKey(const Key('subscription_confirmation_done_button')),
        );
        await tester.pumpAndSettle();

        // 3. Subscription Details -> Change Quantity -> Skip Tomorrow -> Pause Subscription
        await tester.tap(
          find.byKey(const Key('subscription_view_details_button')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerSubscriptionDetailsScreen), findsOneWidget);
        expect(find.text('Subscription Details'), findsOneWidget);

        // Change Quantity
        await tester.ensureVisible(
          find.byKey(const Key('details_change_quantity_button')),
        );
        await tester.tap(
          find.byKey(const Key('details_change_quantity_button')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerChangeQuantityScreen), findsOneWidget);

        await tester.tap(find.byKey(const Key('change_qty_minus')));
        await tester.pumpAndSettle();
        expect(find.text('Quantity must be at least 1.'), findsOneWidget);

        final changeQtyCtrl = Get.find<ConsumerChangeQuantityController>();
        changeQtyCtrl.increment();
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const Key('confirm_quantity_button')),
        );
        await tester.tap(find.byKey(const Key('confirm_quantity_button')));
        await tester.pumpAndSettle();
        expect(find.text('Quantity Change Preview Confirmed'), findsOneWidget);
        await tester.tap(
          find.byKey(const Key('subscription_confirmation_done_button')),
        );
        await tester.pumpAndSettle();

        // Skip Tomorrow (separate from Pause)
        await tester.ensureVisible(
          find.byKey(const Key('details_skip_tomorrow_button')),
        );
        await tester.tap(find.byKey(const Key('details_skip_tomorrow_button')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerSkipTomorrowScreen), findsOneWidget);
        expect(find.text("Skip Tomorrow's Delivery"), findsOneWidget);
        await tester.ensureVisible(
          find.byKey(const Key('confirm_skip_tomorrow_button')),
        );
        await tester.tap(find.byKey(const Key('confirm_skip_tomorrow_button')));
        await tester.pumpAndSettle();
        expect(find.text('Single-Day Skip Preview Confirmed'), findsOneWidget);
        await tester.tap(
          find.byKey(const Key('subscription_confirmation_done_button')),
        );
        await tester.pumpAndSettle();

        // Pause Subscription (Date Range + Cutoff Message + Validation)
        await tester.ensureVisible(
          find.byKey(const Key('details_pause_subscription_button')),
        );
        await tester.tap(
          find.byKey(const Key('details_pause_subscription_button')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerPauseSubscriptionScreen), findsOneWidget);
        expect(find.text('Pause Subscription'), findsOneWidget);
        expect(
          find.text(
            'Changes made after 8:00 PM IST apply from the day after tomorrow.',
          ),
          findsOneWidget,
        );

        final pauseCtrl = Get.find<ConsumerPauseSubscriptionController>();
        final tomorrow = DateTime.now().add(const Duration(days: 1));
        final fiveDaysLater = DateTime.now().add(const Duration(days: 5));

        // Invalid range: end before start
        pauseCtrl.setFromDate(fiveDaysLater);
        pauseCtrl.setToDate(tomorrow);
        await tester.pumpAndSettle();
        expect(
          find.text('End date cannot be before start date.'),
          findsOneWidget,
        );

        // Valid range
        pauseCtrl.setFromDate(tomorrow);
        pauseCtrl.setToDate(fiveDaysLater);
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const Key('confirm_pause_subscription_button')),
        );
        await tester.tap(
          find.byKey(const Key('confirm_pause_subscription_button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Pause Range Preview Confirmed'), findsOneWidget);
      },
    );
  });

  group('Module 4: Consumer Orders & Deliveries flow', () {
    testWidgets(
      'Deliveries tab -> Upcoming/History/Calendar -> Delivery Details -> One-Time Add-on -> Instructions',
      (WidgetTester tester) async {
        final session = Get.find<AuthSessionService>();
        session.setSession(
          const AuthUser(
            id: 'CONS-001',
            name: 'Worli Consumer',
            phone: '9876543210',
            role: UserRole.consumer,
          ),
        );

        await tester.pumpWidget(
          _buildTestApp(initialRoute: AppRoutes.consumerNavigation),
        );
        await tester.pumpAndSettle();

        // Home -> View Delivery Details opens DeliveryDetailsScreen
        final homeViewDetails = find.byKey(
          const Key('home_view_delivery_details_button'),
        );
        await tester.ensureVisible(homeViewDetails);
        await tester.tap(homeViewDetails);
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerDeliveryDetailsScreen), findsOneWidget);
        expect(find.text('Delivery Details'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();

        // Switch to 3rd bottom-navigation tab: Deliveries
        final bottomNav = find.byType(BottomNavigationBar);
        await tester.tap(
          find.descendant(of: bottomNav, matching: find.text('Deliveries')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Orders & Deliveries'), findsOneWidget);
        expect(find.text('Upcoming'), findsWidgets);
        expect(find.text('History'), findsOneWidget);
        expect(find.text('Calendar'), findsOneWidget);

        // Upcoming tab -> open Delivery Details -> Add One-Time Item
        await tester.tap(
          find.byKey(
            const Key('delivery_view_details_del_upcoming_placeholder'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerDeliveryDetailsScreen), findsOneWidget);
        await tester.ensureVisible(
          find.byKey(const Key('details_add_onetime_item_button')),
        );
        await tester.tap(
          find.byKey(const Key('details_add_onetime_item_button')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerOneTimeAddonScreen), findsOneWidget);

        // One-Time Add-on flow (separate from subscriptions)
        await tester.ensureVisible(find.byKey(const Key('addon_qty_plus')));
        await tester.tap(find.byKey(const Key('addon_qty_plus')));
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const Key('addon_review_button')),
        );
        await tester.tap(find.byKey(const Key('addon_review_button')));
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const Key('addon_confirm_button')),
        );
        await tester.tap(find.byKey(const Key('addon_confirm_button')));
        await tester.pumpAndSettle();
        expect(find.text('One-Time Add-on Preview Confirmed'), findsOneWidget);
        await tester.tap(
          find.byKey(const Key('subscription_confirmation_done_button')),
        );
        await tester.pumpAndSettle();
        await tester.pageBack();
        await tester.pumpAndSettle();

        // History tab: verifies Delivered, Skipped, Not Delivered + Empty toggle
        await tester.tap(find.byKey(const Key('deliveries_tab_history')));
        await tester.pumpAndSettle();
        expect(find.text('Delivered'), findsOneWidget);
        expect(find.text('Skipped'), findsOneWidget);
        expect(find.text('Not Delivered'), findsOneWidget);

        await tester.tap(find.byKey(const Key('history_toggle_empty_button')));
        await tester.pumpAndSettle();
        expect(find.text('No Delivery History Yet'), findsOneWidget);

        // Calendar tab: verifies month nav, date selection, and 4 legend labels
        await tester.tap(find.byKey(const Key('deliveries_tab_calendar')));
        await tester.pumpAndSettle();
        expect(find.text('Delivered'), findsWidgets);
        expect(find.text('Skipped'), findsWidgets);
        expect(find.text('Not Delivered'), findsWidgets);
        expect(find.text('Upcoming'), findsWidgets);

        await tester.tap(find.byKey(const Key('calendar_day_5')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('calendar_next_month')));
        await tester.pumpAndSettle();

        // Delivery Instructions flow
        await tester.tap(
          find.byKey(const Key('deliveries_instructions_button')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerDeliveryInstructionsScreen), findsOneWidget);
        expect(find.text('Ring the bell'), findsOneWidget);
        expect(find.text('Leave at the door'), findsOneWidget);
        expect(find.text('Hang the bag on the gate'), findsOneWidget);

        await tester.tap(
          find.byKey(const Key('instruction_option_Leave at the door')),
        );
        await tester.enterText(
          find.byKey(const Key('instruction_notes_field')),
          'Near shoe rack',
        );
        await tester.ensureVisible(
          find.byKey(const Key('save_instructions_button')),
        );
        await tester.tap(find.byKey(const Key('save_instructions_button')));
        await tester.pumpAndSettle();
        expect(find.text('Instructions Preview Updated'), findsOneWidget);
      },
    );
  });

  group('Module 5: Consumer Wallet flow', () {
    testWidgets(
      'Wallet tab -> Recharge -> UPI/Card + positive amount validation -> Payment states -> History -> Details -> Statement',
      (WidgetTester tester) async {
        final session = Get.find<AuthSessionService>();
        session.setSession(
          const AuthUser(
            id: 'CONS-001',
            name: 'Worli Consumer',
            phone: '9876543210',
            role: UserRole.consumer,
          ),
        );

        await tester.pumpWidget(
          _buildTestApp(initialRoute: AppRoutes.consumerNavigation),
        );
        await tester.pumpAndSettle();

        // Home -> Recharge Wallet opens Recharge screen directly
        final homeRechargeBtn = find.byKey(
          const Key('home_recharge_wallet_button'),
        );
        await tester.ensureVisible(homeRechargeBtn);
        await tester.tap(homeRechargeBtn);
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerRechargeWalletScreen), findsOneWidget);

        // Positive amount validation
        await tester.enterText(
          find.byKey(const Key('recharge_custom_amount_field')),
          '0',
        );
        final continueBtn = find.byKey(const Key('recharge_continue_button'));
        await tester.ensureVisible(continueBtn);
        await tester.tap(continueBtn);
        await tester.pumpAndSettle();
        expect(
          find.text('Please enter a valid positive recharge amount.'),
          findsOneWidget,
        );

        // Select preset amount ₹250 + Debit/Credit Card -> Continue to Payment Review
        final amount250 = find.byKey(const Key('recharge_amount_250'));
        await tester.ensureVisible(amount250);
        await tester.tap(amount250);
        await tester.ensureVisible(
          find.byKey(const Key('payment_method_card')),
        );
        await tester.tap(find.byKey(const Key('payment_method_card')));
        await tester.ensureVisible(continueBtn);
        await tester.tap(continueBtn);
        await tester.pumpAndSettle();

        expect(find.byType(ConsumerPaymentReviewScreen), findsOneWidget);
        expect(find.text('₹250'), findsWidgets);
        expect(find.text('Debit/Credit Card'), findsOneWidget);

        // Preview Failed -> Try Again -> Preview Pending -> Review Again -> Preview Success -> Back to Wallet
        await tester.ensureVisible(
          find.byKey(const Key('payment_preview_failed_button')),
        );
        await tester.tap(
          find.byKey(const Key('payment_preview_failed_button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Payment Failed (Preview)'), findsOneWidget);

        await tester.tap(
          find.byKey(const Key('payment_result_primary_button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Review Recharge Details'), findsOneWidget);

        await tester.ensureVisible(
          find.byKey(const Key('payment_preview_pending_button')),
        );
        await tester.tap(
          find.byKey(const Key('payment_preview_pending_button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Payment Pending (Preview)'), findsOneWidget);

        await tester.tap(
          find.byKey(const Key('payment_result_secondary_button')),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const Key('payment_preview_success_button')),
        );
        await tester.tap(
          find.byKey(const Key('payment_preview_success_button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Payment Successful (Preview)'), findsOneWidget);

        await tester.tap(
          find.byKey(const Key('payment_result_primary_button')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerDashboardScreen), findsOneWidget);

        // Open Wallet tab (4th bottom-nav tab) -> verify Low Balance Warning & Actions
        final bottomNav = find.byType(BottomNavigationBar);
        await tester.tap(
          find.descendant(of: bottomNav, matching: find.text('Wallet')),
        );
        await tester.pumpAndSettle();
        expect(find.text('My Wallet'), findsWidgets);
        expect(
          find.textContaining(
            'Your wallet balance may not cover your upcoming deliveries',
          ),
          findsOneWidget,
        );

        // Transaction History -> 5 categories + Empty View + Transaction Details
        final historyTile = find.byKey(const Key('wallet_action_history'));
        await tester.ensureVisible(historyTile);
        await tester.tap(historyTile);
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerTransactionHistoryScreen), findsOneWidget);
        expect(find.text('Delivery deduction'), findsOneWidget);
        expect(find.text('Wallet recharge'), findsOneWidget);
        expect(find.text('Offer credit'), findsOneWidget);
        expect(find.text('Manual credit'), findsOneWidget);
        expect(find.text('Manual debit'), findsOneWidget);

        await tester.tap(
          find.byKey(const Key('wallet_txn_row_txn_offer_credit')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerTransactionDetailsScreen), findsOneWidget);
        expect(find.text('Transaction Details'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const Key('transactions_toggle_empty_button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('No Transactions Yet'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();

        // Optional Monthly Statement
        final statementTile = find.byKey(const Key('wallet_action_statement'));
        await tester.ensureVisible(statementTile);
        await tester.tap(statementTile);
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerMonthlyStatementScreen), findsOneWidget);
        expect(find.text('Total Credits'), findsOneWidget);
        expect(find.text('Total Debits'), findsOneWidget);
        expect(find.text('Closing Balance'), findsOneWidget);
        await tester.tap(find.byKey(const Key('statement_prev_month')));
        await tester.pumpAndSettle();
      },
    );
  });

  group('Module 6: Consumer Offers & Rewards flow', () {
    testWidgets(
      'Home -> Offers Listing -> Offer Details & Savings Preview -> Empty View -> Delivery Streak & Milestones',
      (WidgetTester tester) async {
        final session = Get.find<AuthSessionService>();
        session.setSession(
          const AuthUser(
            id: 'CONS-001',
            name: 'Worli Consumer',
            phone: '9876543210',
            role: UserRole.consumer,
          ),
        );

        await tester.pumpWidget(
          _buildTestApp(initialRoute: AppRoutes.consumerNavigation),
        );
        await tester.pumpAndSettle();

        // Navigate from Home -> Offers & Rewards
        final viewAllBtn = find.byKey(const Key('home_offers_view_all_button'));
        await tester.ensureVisible(viewAllBtn);
        await tester.tap(viewAllBtn);
        await tester.pumpAndSettle();

        expect(find.byType(ConsumerOffersRewardsScreen), findsOneWidget);
        expect(find.text('First 7 Days at ₹1'), findsOneWidget);
        expect(find.text('Get ₹100 Bonus on ₹2,000 Recharge'), findsOneWidget);
        expect(find.text('2 Free Days on 30-Day Prepaid Plan'), findsOneWidget);
        expect(find.text('Example offer'), findsWidgets);

        // Open Offer Details & verify Savings Preview + Server Eligibility Notice
        final offerDetailsBtn = find.byKey(
          const Key('offer_details_offer_recharge_bonus'),
        );
        await tester.ensureVisible(offerDetailsBtn);
        await tester.tap(offerDetailsBtn);
        await tester.pumpAndSettle();

        expect(find.byType(ConsumerOfferDetailsScreen), findsOneWidget);
        expect(find.text('Savings Preview (Before Payment)'), findsOneWidget);
        expect(find.text('₹2,000 (Example recharge)'), findsOneWidget);
        expect(find.text('+ ₹100 (Example bonus credit)'), findsOneWidget);
        expect(find.textContaining('confirmed by the server'), findsWidgets);

        // Back navigation to Offers Listing
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerOffersRewardsScreen), findsOneWidget);

        // Toggle Empty State
        final emptyToggle = find.byKey(const Key('offers_toggle_empty_button'));
        await tester.ensureVisible(emptyToggle);
        await tester.tap(emptyToggle);
        await tester.pumpAndSettle();
        expect(find.text('No Offers Available'), findsOneWidget);

        // Open Delivery Streak & Milestone Rewards screen
        final streakBtn = find.byKey(const Key('open_delivery_streak_button'));
        await tester.ensureVisible(streakBtn);
        await tester.tap(streakBtn);
        await tester.pumpAndSettle();

        expect(find.byType(ConsumerDeliveryStreakScreen), findsOneWidget);
        expect(find.text('Current Streak'), findsOneWidget);
        expect(find.text('— Days'), findsOneWidget);
        expect(
          find.textContaining('Vacation Pause & Streak Rule'),
          findsOneWidget,
        );
        expect(find.text('7 Days Milestone'), findsOneWidget);
        expect(find.text('30 Days Milestone'), findsOneWidget);
        expect(find.text('90 Days Milestone'), findsOneWidget);
        expect(find.text('Locked (Placeholder)'), findsWidgets);
        expect(find.text('Upcoming (Placeholder)'), findsWidgets);
        expect(find.text('Earned State (Preview)'), findsOneWidget);
      },
    );
  });

  group('Module 7: Consumer Profile & Support flow', () {
    testWidgets(
      'Profile tab -> Edit Profile -> Address -> Instructions -> Bottle Return -> Support -> Notifications -> About & Logout',
      (WidgetTester tester) async {
        final session = Get.find<AuthSessionService>();
        session.setSession(
          const AuthUser(
            id: 'CONS-001',
            name: 'Worli Consumer',
            phone: '9876543210',
            role: UserRole.consumer,
          ),
        );

        await tester.pumpWidget(
          _buildTestApp(initialRoute: AppRoutes.consumerNavigation),
        );
        await tester.pumpAndSettle();

        final bottomNav = find.byType(BottomNavigationBar);
        await tester.tap(
          find.descendant(of: bottomNav, matching: find.text('Profile')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Worli Consumer'), findsOneWidget);
        expect(find.text('+91 9876543210'), findsOneWidget);

        // 1. Edit Profile + required validation
        await tester.tap(find.byKey(const Key('profile_edit_button')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerEditProfileScreen), findsOneWidget);
        await tester.enterText(
          find.byKey(const Key('edit_profile_name_field')),
          '',
        );
        await tester.tap(find.byKey(const Key('edit_profile_save_button')));
        await tester.pumpAndSettle();
        expect(find.text('Please enter your name.'), findsOneWidget);
        await tester.enterText(
          find.byKey(const Key('edit_profile_name_field')),
          'Aarav Sharma',
        );
        await tester.tap(find.byKey(const Key('edit_profile_save_button')));
        await tester.pumpAndSettle();
        expect(find.text('Profile Preview Updated'), findsOneWidget);
        await tester.tap(
          find.byKey(const Key('subscription_confirmation_done_button')),
        );
        await tester.pumpAndSettle();

        // 2. Delivery Address + validation + save
        await tester.tap(find.byKey(const Key('profile_edit_address_button')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerDeliveryAddressScreen), findsOneWidget);
        await tester.ensureVisible(
          find.byKey(const Key('address_save_button')),
        );
        await tester.tap(find.byKey(const Key('address_save_button')));
        await tester.pumpAndSettle();
        expect(find.text('Please enter house or flat number.'), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('address_house_field')),
          '402 B',
        );
        await tester.enterText(
          find.byKey(const Key('address_street_field')),
          'Worli Sea Face',
        );
        await tester.enterText(
          find.byKey(const Key('address_city_field')),
          'Mumbai',
        );
        await tester.enterText(
          find.byKey(const Key('address_pin_field')),
          '400018',
        );
        await tester.ensureVisible(
          find.byKey(const Key('address_save_button')),
        );
        await tester.tap(find.byKey(const Key('address_save_button')));
        await tester.pumpAndSettle();
        expect(find.text('Address Preview Saved'), findsOneWidget);
        await tester.tap(
          find.byKey(const Key('subscription_confirmation_done_button')),
        );
        await tester.pumpAndSettle();

        // 3. Delivery Instructions (reused from Module 4)
        await tester.ensureVisible(
          find.byKey(const Key('profile_delivery_instructions')),
        );
        await tester.tap(
          find.byKey(const Key('profile_delivery_instructions')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerDeliveryInstructionsScreen), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();

        // 4. Empty Glass Bottle Return
        await tester.ensureVisible(
          find.byKey(const Key('profile_bottle_return')),
        );
        await tester.tap(find.byKey(const Key('profile_bottle_return')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerBottleReturnScreen), findsOneWidget);
        expect(find.text('Empty Bottles Due'), findsOneWidget);
        expect(find.text('Bottles Returned'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();

        // 5. Notification Preferences
        await tester.ensureVisible(
          find.byKey(const Key('profile_notification_prefs')),
        );
        await tester.tap(find.byKey(const Key('profile_notification_prefs')));
        await tester.pumpAndSettle();
        expect(
          find.byType(ConsumerNotificationPreferencesScreen),
          findsOneWidget,
        );
        expect(find.text('Delivery updates'), findsOneWidget);
        expect(find.text('Wallet updates'), findsOneWidget);
        expect(find.text('Offers and rewards'), findsOneWidget);
        await tester.tap(find.byKey(const Key('pref_delivery_updates')));
        await tester.pumpAndSettle();
        await tester.pageBack();
        await tester.pumpAndSettle();

        // 6. Complaints & Support + photo placeholder + FAQ + validation
        await tester.ensureVisible(find.byKey(const Key('profile_support')));
        await tester.tap(find.byKey(const Key('profile_support')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerSupportScreen), findsOneWidget);
        expect(find.text('Spoilt product'), findsOneWidget);
        expect(find.text('Leaked product'), findsOneWidget);
        expect(find.text('Missed delivery'), findsOneWidget);

        await tester.ensureVisible(
          find.byKey(const Key('complaint_submit_button')),
        );
        await tester.tap(find.byKey(const Key('complaint_submit_button')));
        await tester.pumpAndSettle();
        expect(
          find.text('Please describe the issue before submitting.'),
          findsOneWidget,
        );

        final missedCat = find.byKey(
          const Key('complaint_cat_Missed delivery'),
        );
        await tester.ensureVisible(missedCat);
        await tester.tap(missedCat);
        await tester.enterText(
          find.byKey(const Key('complaint_description_field')),
          'No bottle delivered today.',
        );
        await tester.ensureVisible(
          find.byKey(const Key('complaint_attach_photo_button')),
        );
        await tester.tap(
          find.byKey(const Key('complaint_attach_photo_button')),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Photo attachment placeholder selected'),
          findsOneWidget,
        );

        await tester.ensureVisible(
          find.byKey(const Key('complaint_submit_button')),
        );
        await tester.tap(find.byKey(const Key('complaint_submit_button')));
        await tester.pumpAndSettle();
        expect(find.text('Complaint Preview Submitted'), findsOneWidget);
        await tester.tap(
          find.byKey(const Key('subscription_confirmation_done_button')),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.byKey(const Key('support_faq_0')));
        await tester.tap(find.byKey(const Key('support_faq_0')));
        await tester.pumpAndSettle();
        expect(find.textContaining('5:00 AM and 7:00 AM'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();

        // 7. About & Legal + Logout
        await tester.ensureVisible(find.byKey(const Key('profile_about')));
        await tester.tap(find.byKey(const Key('profile_about')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerAboutLegalScreen), findsOneWidget);
        expect(find.text('About Worli Dairy'), findsOneWidget);
        expect(find.text('Privacy Policy'), findsOneWidget);
        expect(find.text('Terms and Conditions'), findsOneWidget);

        await tester.ensureVisible(
          find.byKey(const Key('about_logout_button')),
        );
        await tester.tap(find.byKey(const Key('about_logout_button')));
        await tester.pumpAndSettle();
        expect(session.isAuthenticated, isFalse);
        expect(find.byType(RoleSelectionScreen), findsOneWidget);
      },
    );
  });

  group('Rider Module 1: Today\'s Route static UI flow', () {
    testWidgets(
      'displays progress summary, ordered sample stops, state switches, maps sheet, and Stop Details navigation',
      (WidgetTester tester) async {
        Get.find<AuthSessionService>().setSession(
          const AuthUser(
            id: 'rider_test_1',
            name: 'Rider Placeholder',
            phone: '9876543210',
            role: UserRole.rider,
            hasAssignedRoute: true,
            assignedRouteName: 'Worli Morning Route',
          ),
        );

        await tester.pumpWidget(
          _buildTestApp(initialRoute: AppRoutes.riderNavigation),
        );
        await tester.pumpAndSettle();

        expect(find.byType(RiderDashboardScreen), findsOneWidget);
        expect(find.text('Today\'s Route'), findsWidgets);
        expect(find.text('Date Placeholder'), findsWidgets);
        expect(
          find.text('Route Progress Summary (Placeholder)'),
          findsOneWidget,
        );
        expect(find.text('Total Assigned'), findsOneWidget);
        expect(find.text('Delivered'), findsWidgets);
        expect(find.text('Pending'), findsWidgets);
        expect(find.text('Not Delivered'), findsOneWidget);

        // Ordered sample UI stops and key fields.
        expect(find.text('Stop #1'), findsOneWidget);
        expect(find.text('A2 Gir Cow Milk (Sample)'), findsOneWidget);
        expect(find.text('2 × 500 ml'), findsOneWidget);
        expect(find.text('Hang the bag on the gate'), findsOneWidget);
        expect(find.text('Stop #2'), findsOneWidget);
        expect(find.text('Leave at the door'), findsOneWidget);
        expect(find.text('Stop #3'), findsOneWidget);
        expect(find.text('Ring the bell'), findsOneWidget);
        expect(find.text('Not delivered'), findsOneWidget);

        // Open in Maps action on Today's Route uses shared map launcher + fallback.
        Get.put<RiderMapLauncherService>(
          RiderMapLauncherService(
            canLaunch: (_) async => false,
            launch: (_, _) async => false,
          ),
        );
        await tester.ensureVisible(find.text('Open in Maps').first);
        await tester.tap(find.text('Open in Maps').first);
        await tester.pumpAndSettle();
        expect(find.text('Unable to Open Maps'), findsOneWidget);
        await tester.tap(find.byKey(const Key('map_error_close_button')));
        await tester.pumpAndSettle();

        // View Details -> Stop Details placeholder module -> back navigation.
        await tester.ensureVisible(find.text('View Details').first);
        await tester.tap(find.text('View Details').first);
        await tester.pumpAndSettle();
        expect(find.byType(RiderStopDetailsScreen), findsOneWidget);
        expect(find.text('Stop Details'), findsOneWidget);
        expect(find.text('Ordered Products'), findsOneWidget);
        await tester.ensureVisible(find.text('Back to Today\'s Route'));
        await tester.tap(find.text('Back to Today\'s Route'));
        await tester.pumpAndSettle();
        expect(find.byType(RiderDashboardScreen), findsOneWidget);

        // Presentation states: No Route, No Stops, Loading, back to Stops List.
        await tester.ensureVisible(find.text('No Route'));
        await tester.tap(find.text('No Route'));
        await tester.pumpAndSettle();
        expect(find.text('No route assigned'), findsOneWidget);

        await tester.ensureVisible(find.text('No Stops'));
        await tester.tap(find.text('No Stops'));
        await tester.pumpAndSettle();
        expect(find.text('No delivery stops available'), findsOneWidget);

        await tester.ensureVisible(find.text('Loading'));
        await tester.tap(find.text('Loading'));
        await tester.pump();
        expect(find.text('Route loading placeholder'), findsOneWidget);

        await tester.ensureVisible(find.text('Stops List'));
        await tester.tap(find.text('Stops List'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('Stop #1'), findsOneWidget);

        // Existing 4-tab bottom navigation remains intact.
        expect(find.text('Delivery History'), findsWidgets);
        expect(find.text('Load Summary'), findsOneWidget);
        expect(find.text('Profile'), findsOneWidget);
      },
    );
  });

  group('Rider Module 2: Delivery History static UI flow', () {
    testWidgets(
      'displays summary, filters, dummy records, details sheet, empty state, and return to dashboard',
      (WidgetTester tester) async {
        Get.find<AuthSessionService>().setSession(
          const AuthUser(
            id: 'rider_test_2',
            name: 'Rider Placeholder',
            phone: '9876543210',
            role: UserRole.rider,
            hasAssignedRoute: true,
            assignedRouteName: 'Worli Morning Route',
          ),
        );

        await tester.pumpWidget(
          _buildTestApp(initialRoute: AppRoutes.riderNavigation),
        );
        await tester.pumpAndSettle();

        // Navigate to Delivery History tab on Rider Dashboard.
        final bottomNav = find.byType(BottomNavigationBar);
        await tester.tap(
          find.descendant(
            of: bottomNav,
            matching: find.text('Delivery History'),
          ),
        );
        await tester.pumpAndSettle();

        final historyScreen = find.byType(RiderDeliveryHistoryScreen);
        expect(historyScreen, findsOneWidget);

        // Title & summary section placeholders.
        expect(
          find.descendant(
            of: historyScreen,
            matching: find.text('Delivery History'),
          ),
          findsOneWidget,
        );
        expect(find.text('Total deliveries'), findsOneWidget);
        expect(find.text('12'), findsOneWidget);
        expect(find.text('9'), findsOneWidget);
        expect(find.text('3'), findsOneWidget);

        // Date filter options & custom date range picker interaction.
        expect(find.text('Today'), findsOneWidget);
        expect(find.text('Yesterday'), findsOneWidget);
        expect(find.text('Last 7 days'), findsOneWidget);
        expect(find.text('Custom date range'), findsOneWidget);

        await tester.tap(find.byKey(const Key('history_filter_yesterday')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('history_filter_last7Days')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('history_filter_customRange')));
        await tester.pumpAndSettle();
        // Close date range picker cleanly via its close/save action or pageBack.
        if (find.byIcon(Icons.close).evaluate().isNotEmpty) {
          await tester.tap(find.byIcon(Icons.close).first);
        } else {
          await tester.pageBack();
        }
        await tester.pumpAndSettle();

        // Dummy delivery records and status/reasons.
        expect(find.text('Rohan Deshmukh'), findsOneWidget);
        expect(find.text('Sneha Kulkarni'), findsOneWidget);
        expect(find.text('Reason: Customer unavailable'), findsOneWidget);
        expect(find.text('Reason: Gate locked'), findsOneWidget);
        expect(find.text('Reason: Address not found'), findsOneWidget);
        expect(find.text('Reason: Missed delivery window'), findsOneWidget);

        // Tap a Not Delivered record to open details bottom sheet.
        final notDeliveredCard = find.byKey(const Key('history_record_hist_2'));
        await tester.ensureVisible(notDeliveredCard);
        await tester.tap(notDeliveredCard);
        await tester.pumpAndSettle();

        expect(find.text('Delivery Record Details'), findsOneWidget);
        expect(find.text('Customer Details'), findsOneWidget);
        expect(find.text('Delivery Date & Time'), findsOneWidget);
        expect(find.text('Product & Quantity Breakdown'), findsOneWidget);
        expect(find.text('Not-Delivered Reason'), findsOneWidget);
        expect(find.text('Customer unavailable'), findsOneWidget);

        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();
        expect(find.text('Delivery Record Details'), findsNothing);

        // Toggle empty state and restore sample records.
        final emptyToggle = find.byKey(const Key('rider_history_toggle_empty'));
        await tester.ensureVisible(emptyToggle);
        await tester.tap(emptyToggle);
        await tester.pumpAndSettle();
        expect(find.text('No delivery history available'), findsOneWidget);

        await tester.ensureVisible(find.text('Show Sample Records'));
        await tester.tap(find.text('Show Sample Records'));
        await tester.pumpAndSettle();
        expect(find.text('Rohan Deshmukh'), findsOneWidget);

        // Return to Rider Dashboard (Today's Route tab) cleanly.
        await tester.tap(
          find.byKey(const Key('delivery_history_back_to_dashboard')),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Route Progress Summary (Placeholder)'),
          findsOneWidget,
        );
      },
    );
  });

  group('Rider Module 3: Load Summary static UI flow', () {
    testWidgets(
      'displays load overview, product breakdown, checklist toggles, reminders, empty state, and back navigation',
      (WidgetTester tester) async {
        Get.find<AuthSessionService>().setSession(
          const AuthUser(
            id: 'rider_test_3',
            name: 'Rider Placeholder',
            phone: '9876543210',
            role: UserRole.rider,
            hasAssignedRoute: true,
            assignedRouteName: 'Worli Morning Route',
          ),
        );

        await tester.pumpWidget(
          _buildTestApp(initialRoute: AppRoutes.riderNavigation),
        );
        await tester.pumpAndSettle();

        // Open Load Summary tab from Rider Dashboard.
        final bottomNav = find.byType(BottomNavigationBar);
        await tester.tap(
          find.descendant(of: bottomNav, matching: find.text('Load Summary')),
        );
        await tester.pumpAndSettle();

        final loadScreen = find.byType(RiderLoadSummaryScreen);
        expect(loadScreen, findsOneWidget);

        // Title, heading, delivery date, and overall load overview cards.
        expect(
          find.descendant(of: loadScreen, matching: find.text('Load Summary')),
          findsOneWidget,
        );
        expect(find.text("Today's Required Stock"), findsOneWidget);
        expect(find.text('08 Dec 2026'), findsOneWidget);
        expect(find.text('Total product units to collect'), findsOneWidget);
        expect(find.text('52'), findsOneWidget);
        expect(find.text('Different products'), findsOneWidget);
        expect(find.text('Assigned stops'), findsOneWidget);

        // Product-wise breakdown with realistic dairy items.
        expect(find.text('Cow Milk'), findsOneWidget);
        expect(find.text('Buffalo Milk'), findsOneWidget);
        expect(find.text('Toned Milk'), findsOneWidget);
        expect(find.text('Curd'), findsOneWidget);
        expect(find.text('Buttermilk'), findsOneWidget);
        expect(find.text('Paneer'), findsOneWidget);

        // Presentation-only collection checklist state change.
        expect(
          find.descendant(of: loadScreen, matching: find.text('1')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: loadScreen, matching: find.text('5')),
          findsOneWidget,
        );

        final buffaloCheckbox = find.byKey(
          const Key('load_checkbox_load_buffalo_milk'),
        );
        await tester.ensureVisible(buffaloCheckbox);
        await tester.tap(buffaloCheckbox);
        await tester.pumpAndSettle();

        expect(
          find.descendant(of: loadScreen, matching: find.text('2')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: loadScreen, matching: find.text('4')),
          findsWidgets,
        );

        // Important reminder section.
        final remindersTitle = find.text('Important Hub Checklist Reminders');
        await tester.ensureVisible(remindersTitle);
        expect(remindersTitle, findsOneWidget);
        expect(
          find.text('Verify product quantities before leaving the hub.'),
          findsOneWidget,
        );

        // Empty state toggle and restore.
        final emptyToggle = find.byKey(const Key('rider_load_toggle_empty'));
        await tester.ensureVisible(emptyToggle);
        await tester.tap(emptyToggle);
        await tester.pumpAndSettle();
        expect(find.text('No load summary available'), findsOneWidget);

        await tester.ensureVisible(find.text('Show Sample Load'));
        await tester.tap(find.text('Show Sample Load'));
        await tester.pumpAndSettle();
        expect(find.text('Cow Milk'), findsOneWidget);

        // Clear back navigation to Rider Dashboard (Today's Route tab).
        await tester.tap(
          find.byKey(const Key('load_summary_back_to_dashboard')),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Route Progress Summary (Placeholder)'),
          findsOneWidget,
        );
      },
    );
  });

  group('Rider Module 4: Profile static UI flow', () {
    testWidgets(
      'displays profile info, edit profile sheet, settings dialogs, states, back nav, and logout confirmation',
      (WidgetTester tester) async {
        final session = Get.find<AuthSessionService>();
        session.setSession(
          const AuthUser(
            id: 'rider_test_4',
            name: 'Rider Placeholder',
            phone: '9876543210',
            role: UserRole.rider,
            hasAssignedRoute: true,
            assignedRouteName: 'Worli Morning Route',
          ),
        );

        await tester.pumpWidget(
          _buildTestApp(initialRoute: AppRoutes.riderNavigation),
        );
        await tester.pumpAndSettle();

        // Open Profile tab from Rider Dashboard.
        final bottomNav = find.byType(BottomNavigationBar);
        await tester.tap(
          find.descendant(of: bottomNav, matching: find.text('Profile')),
        );
        await tester.pumpAndSettle();

        final profileScreen = find.byType(RiderProfileScreen);
        expect(profileScreen, findsOneWidget);
        expect(find.text('My Profile'), findsOneWidget);
        expect(find.text('Arjun Mahajan'), findsWidgets);
        expect(find.text('WRD-RDR-014'), findsWidgets);
        expect(find.text('+91 98204 51730'), findsWidgets);
        expect(find.text('Active'), findsOneWidget);
        expect(find.text('arjun.mahajan@worlidairy.example'), findsOneWidget);
        expect(find.text('Worli Sea Face & Worli Naka'), findsOneWidget);
        expect(find.text('15 Aug 2024'), findsOneWidget);

        // Edit Profile: Cancel keeps existing state, Save updates local UI state.
        final editButton = find.byKey(const Key('rider_edit_profile_button'));
        await tester.ensureVisible(editButton);
        await tester.tap(editButton);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('edit_profile_cancel_button')));
        await tester.pumpAndSettle();
        expect(find.text('Arjun Mahajan'), findsWidgets);

        await tester.ensureVisible(editButton);
        await tester.tap(editButton);
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('edit_rider_name_field')),
          'Rakesh Shinde',
        );
        await tester.enterText(
          find.byKey(const Key('edit_rider_area_field')),
          'Worli Village & Prabhadevi',
        );
        await tester.tap(find.byKey(const Key('edit_profile_save_button')));
        await tester.pumpAndSettle();
        expect(find.text('Rakesh Shinde'), findsWidgets);
        expect(find.text('Worli Village & Prabhadevi'), findsOneWidget);

        // Settings section interactions.
        final notifTile = find.byKey(const Key('rider_setting_notifications'));
        await tester.ensureVisible(notifTile);
        await tester.tap(notifTile);
        await tester.pumpAndSettle();
        expect(find.text('Route assignment alerts'), findsOneWidget);
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();

        for (final key in const [
          Key('rider_setting_support'),
          Key('rider_setting_about'),
          Key('rider_setting_privacy'),
          Key('rider_setting_terms'),
        ]) {
          final tile = find.byKey(key);
          await tester.ensureVisible(tile);
          await tester.tap(tile);
          await tester.pumpAndSettle();
          expect(find.text('Close'), findsOneWidget);
          await tester.tap(find.text('Close'));
          await tester.pumpAndSettle();
        }

        // Loading and missing-profile placeholder states.
        final loadingChip = find.byKey(
          const Key('rider_profile_state_loading'),
        );
        await tester.ensureVisible(loadingChip);
        await tester.tap(loadingChip);
        await tester.pump();
        expect(find.text('Profile loading placeholder'), findsOneWidget);

        final missingChip = find.byKey(
          const Key('rider_profile_state_missing'),
        );
        await tester.ensureVisible(missingChip);
        await tester.tap(missingChip);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('Profile details unavailable'), findsOneWidget);

        await tester.ensureVisible(find.text('Show Sample Profile'));
        await tester.tap(find.text('Show Sample Profile'));
        await tester.pumpAndSettle();
        expect(find.text('Rakesh Shinde'), findsWidgets);

        // Clear back navigation to Today's Route, then back to Profile for Logout.
        await tester.tap(
          find.byKey(const Key('rider_profile_back_to_dashboard')),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Route Progress Summary (Placeholder)'),
          findsOneWidget,
        );

        await tester.tap(
          find.descendant(of: bottomNav, matching: find.text('Profile')),
        );
        await tester.pumpAndSettle();

        // Logout confirmation: Cancel dismisses, Confirm navigates out.
        final logoutButton = find.byKey(const Key('rider_logout_button'));
        await tester.ensureVisible(logoutButton);
        await tester.tap(logoutButton);
        await tester.pumpAndSettle();
        expect(find.text('Logout Confirmation'), findsOneWidget);

        await tester.tap(find.byKey(const Key('rider_logout_cancel_button')));
        await tester.pumpAndSettle();
        expect(session.isAuthenticated, isTrue);
        expect(find.byType(RiderDashboardScreen), findsOneWidget);

        await tester.ensureVisible(logoutButton);
        await tester.tap(logoutButton);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('rider_logout_confirm_button')));
        await tester.pumpAndSettle();
        expect(session.isAuthenticated, isFalse);
        expect(find.byType(RoleSelectionScreen), findsOneWidget);
      },
    );
  });

  group('Rider Module 5: Stop Details static UI flow', () {
    testWidgets(
      'navigates from Today\'s Route to Stop Details, verifies info/products/instructions/placeholders, Open in Maps, Delivery Actions entry, and back nav',
      (WidgetTester tester) async {
        Get.find<AuthSessionService>().setSession(
          const AuthUser(
            id: 'rider_test_5',
            name: 'Rider Placeholder',
            phone: '9876543210',
            role: UserRole.rider,
            hasAssignedRoute: true,
            assignedRouteName: 'Worli Morning Route',
          ),
        );

        await tester.pumpWidget(
          _buildTestApp(initialRoute: AppRoutes.riderNavigation),
        );
        await tester.pumpAndSettle();

        // Navigate from Today's Route Stop #1 View Details to Stop Details.
        await tester.ensureVisible(find.text('View Details').first);
        await tester.tap(find.text('View Details').first);
        await tester.pumpAndSettle();

        expect(find.byType(RiderStopDetailsScreen), findsOneWidget);
        expect(find.text('Stop Details'), findsOneWidget);
        expect(find.text('Stop #1'), findsOneWidget);
        expect(find.text('Rohan Deshmukh'), findsOneWidget);
        expect(find.text('+91 98201 44120 (Placeholder)'), findsOneWidget);
        expect(
          find.text(
            'Sea Breeze Residency, Worli Sea Face, Mumbai, Maharashtra 400018',
          ),
          findsWidgets,
        );
        expect(find.text('Pending'), findsOneWidget);

        // Delivery instructions, ordered dairy products, and compact summary.
        expect(find.text('Delivery Instructions'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(RiderStopDetailsScreen),
            matching: find.text('Hang the bag on the gate'),
          ),
          findsOneWidget,
        );
        expect(find.text('Ordered Products'), findsOneWidget);
        expect(find.text('Cow Milk'), findsOneWidget);
        expect(find.text('Curd'), findsOneWidget);
        expect(find.text('Buttermilk'), findsOneWidget);
        expect(find.text('Delivery Information'), findsOneWidget);
        expect(find.text('05:30 AM – 07:00 AM'), findsOneWidget);
        expect(find.text('5 units'), findsOneWidget);

        // Missing-info preview renders sensible placeholders.
        final missingMode = find.byKey(
          const Key('stop_details_mode_missingInfo'),
        );
        await tester.ensureVisible(missingMode);
        await tester.tap(missingMode);
        await tester.pumpAndSettle();
        expect(find.text('No special instructions'), findsOneWidget);
        expect(find.text('No additional notes'), findsOneWidget);

        final completeMode = find.byKey(
          const Key('stop_details_mode_complete'),
        );
        await tester.ensureVisible(completeMode);
        await tester.tap(completeMode);
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(RiderStopDetailsScreen),
            matching: find.text('Hang the bag on the gate'),
          ),
          findsOneWidget,
        );

        // Open in Maps error fallback when no external map handler is available.
        Get.put<RiderMapLauncherService>(
          RiderMapLauncherService(
            canLaunch: (_) async => false,
            launch: (_, _) async => false,
          ),
        );
        final mapsBtn = find.byKey(const Key('stop_details_open_maps_button'));
        await tester.ensureVisible(mapsBtn);
        await tester.tap(mapsBtn);
        await tester.pumpAndSettle();
        expect(find.text('Unable to Open Maps'), findsOneWidget);
        expect(
          find.byKey(const Key('map_error_copy_address_button')),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const Key('map_error_close_button')));
        await tester.pumpAndSettle();

        // Delivery Actions entry point -> Module 6 placeholder -> Back to Stop Details.
        final actionsBtn = find.byKey(
          const Key('stop_details_delivery_actions_button'),
        );
        await tester.ensureVisible(actionsBtn);
        await tester.tap(actionsBtn);
        await tester.pumpAndSettle();
        expect(find.byType(RiderDeliveryActionsScreen), findsOneWidget);
        expect(find.text('Mark as Delivered'), findsOneWidget);
        final returnStopBtn = find.byKey(
          const Key('delivery_actions_return_stop_button'),
        );
        await tester.ensureVisible(returnStopBtn);
        await tester.tap(returnStopBtn);
        await tester.pumpAndSettle();
        expect(find.byType(RiderStopDetailsScreen), findsOneWidget);

        // Clear back action returns to Today's Route.
        final backBtn = find.byKey(const Key('stop_details_back_button'));
        await tester.ensureVisible(backBtn);
        await tester.tap(backBtn);
        await tester.pumpAndSettle();
        expect(find.byType(RiderDashboardScreen), findsOneWidget);
        expect(
          find.text('Route Progress Summary (Placeholder)'),
          findsOneWidget,
        );
      },
    );
  });

  group('Rider Module 6: Delivery Actions static UI flow', () {
    testWidgets(
      'supports Delivered confirmation, mandatory Not Delivered reason selection, 7:00 AM lockout demo state, and back navigation',
      (WidgetTester tester) async {
        Get.find<AuthSessionService>().setSession(
          const AuthUser(
            id: 'rider_test_6',
            name: 'Rider Placeholder',
            phone: '9876543210',
            role: UserRole.rider,
            hasAssignedRoute: true,
            assignedRouteName: 'Worli Morning Route',
          ),
        );

        await tester.pumpWidget(
          _buildTestApp(initialRoute: AppRoutes.riderNavigation),
        );
        await tester.pumpAndSettle();

        // Today's Route -> Stop Details -> Delivery Actions.
        await tester.ensureVisible(find.text('View Details').first);
        await tester.tap(find.text('View Details').first);
        await tester.pumpAndSettle();

        final entryBtn = find.byKey(
          const Key('stop_details_delivery_actions_button'),
        );
        await tester.ensureVisible(entryBtn);
        await tester.tap(entryBtn);
        await tester.pumpAndSettle();

        expect(find.byType(RiderDeliveryActionsScreen), findsOneWidget);
        expect(find.text('Delivery Actions'), findsOneWidget);
        expect(find.text('Stop #1'), findsOneWidget);
        expect(find.text('Rohan Deshmukh'), findsOneWidget);
        expect(
          find.text(
            'Sea Breeze Residency, Worli Sea Face, Mumbai, Maharashtra 400018',
          ),
          findsWidgets,
        );
        expect(find.text('Ordered Products & Quantities'), findsOneWidget);
        expect(find.text('Pending'), findsOneWidget);

        // 1. Not Delivered flow: mandatory reason selection before confirming.
        final markNotDeliveredBtn = find.byKey(
          const Key('delivery_actions_mark_not_delivered_button'),
        );
        await tester.ensureVisible(markNotDeliveredBtn);
        await tester.tap(markNotDeliveredBtn);
        await tester.pumpAndSettle();

        expect(find.text('Select Not Delivered Reason'), findsOneWidget);
        expect(find.text('Customer unavailable'), findsOneWidget);
        expect(find.text('Gate locked'), findsOneWidget);
        expect(find.text('Address not found'), findsOneWidget);

        // Attempting confirm without selecting a reason keeps sheet open.
        await tester.tap(find.byKey(const Key('not_delivered_confirm_button')));
        await tester.pumpAndSettle();
        expect(find.text('Select Not Delivered Reason'), findsOneWidget);

        // Select a reason and confirm.
        await tester.tap(
          find.byKey(const Key('not_delivered_reason_gateLocked')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('not_delivered_confirm_button')));
        await tester.pumpAndSettle();

        expect(find.text('Select Not Delivered Reason'), findsNothing);
        expect(find.text('Delivery marked as Not Delivered'), findsOneWidget);
        expect(find.text('Reason: Gate locked'), findsOneWidget);
        expect(find.text('Not delivered'), findsOneWidget);

        // 2. Delivered flow: confirmation dialog -> Cancel keeps state, Confirm marks Delivered.
        final markDeliveredBtn = find.byKey(
          const Key('delivery_actions_mark_delivered_button'),
        );
        await tester.ensureVisible(markDeliveredBtn);
        await tester.tap(markDeliveredBtn);
        await tester.pumpAndSettle();
        expect(find.text('Confirm Delivery'), findsOneWidget);

        await tester.tap(
          find.byKey(const Key('confirm_delivered_cancel_button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Delivery marked as Not Delivered'), findsOneWidget);

        await tester.ensureVisible(markDeliveredBtn);
        await tester.tap(markDeliveredBtn);
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const Key('confirm_delivered_confirm_button')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Delivery marked as Delivered'), findsOneWidget);
        expect(
          find.text('Delivery time: 06:25 AM (Static placeholder)'),
          findsOneWidget,
        );
        expect(find.text('Delivered'), findsOneWidget);

        // 3. 7:00 AM delivery lockout demonstration state.
        final lockoutChip = find.byKey(
          const Key('delivery_action_mode_lockout7Am'),
        );
        await tester.ensureVisible(lockoutChip);
        await tester.tap(lockoutChip);
        await tester.pumpAndSettle();

        expect(find.text('Delivery window closed'), findsOneWidget);
        expect(find.text('Reason: Missed delivery window'), findsOneWidget);
        expect(
          find.text('Customer is not charged for a missed delivery window.'),
          findsOneWidget,
        );
        expect(find.text('Not delivered'), findsOneWidget);

        // Disabled Mark as Delivered should not open confirmation dialog.
        await tester.ensureVisible(markDeliveredBtn);
        await tester.tap(markDeliveredBtn);
        await tester.pumpAndSettle();
        expect(find.text('Confirm Delivery'), findsNothing);

        // Return to Stop Details cleanly.
        final returnStopBtn = find.byKey(
          const Key('delivery_actions_return_stop_button'),
        );
        await tester.ensureVisible(returnStopBtn);
        await tester.tap(returnStopBtn);
        await tester.pumpAndSettle();
        expect(find.byType(RiderStopDetailsScreen), findsOneWidget);
      },
    );
  });

  group('Rider Module 7: Proof of Delivery static UI flow', () {
    testWidgets(
      'navigates from Delivery Actions, verifies photo & GPS proof methods, blocks empty submit, confirms proof submission, and returns cleanly',
      (WidgetTester tester) async {
        Get.find<AuthSessionService>().setSession(
          const AuthUser(
            id: 'rider_test_7',
            name: 'Rider Placeholder',
            phone: '9876543210',
            role: UserRole.rider,
            hasAssignedRoute: true,
            assignedRouteName: 'Worli Morning Route',
          ),
        );

        await tester.pumpWidget(
          _buildTestApp(initialRoute: AppRoutes.riderNavigation),
        );
        await tester.pumpAndSettle();

        // Today's Route -> Stop Details -> Delivery Actions -> Proof of Delivery.
        await tester.ensureVisible(find.text('View Details').first);
        await tester.tap(find.text('View Details').first);
        await tester.pumpAndSettle();

        final stopActionsBtn = find.byKey(
          const Key('stop_details_delivery_actions_button'),
        );
        await tester.ensureVisible(stopActionsBtn);
        await tester.tap(stopActionsBtn);
        await tester.pumpAndSettle();

        final proofEntryBtn = find.byKey(
          const Key('delivery_actions_proof_button'),
        );
        await tester.ensureVisible(proofEntryBtn);
        await tester.tap(proofEntryBtn);
        await tester.pumpAndSettle();

        expect(find.byType(RiderProofOfDeliveryScreen), findsOneWidget);
        expect(find.text('Proof of Delivery'), findsOneWidget);
        expect(find.text('Stop #1'), findsOneWidget);
        expect(find.text('Rohan Deshmukh'), findsOneWidget);
        expect(find.text('No delivery photo attached yet'), findsOneWidget);
        expect(find.text('Not captured yet'), findsOneWidget);

        // Submission is blocked when no proof method is selected or attached.
        final submitBtn = find.byKey(const Key('proof_submit_button'));
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();
        expect(find.text('Proof Submitted (UI Confirmation)'), findsNothing);
        expect(find.text('Proof Summary Before Submission'), findsOneWidget);

        // Photo Proof: Take Photo -> Replace -> Remove -> Choose from Gallery.
        final takePhotoBtn = find.byKey(const Key('proof_take_photo_button'));
        await tester.ensureVisible(takePhotoBtn);
        await tester.tap(takePhotoBtn);
        await tester.pumpAndSettle();
        expect(find.text('Camera Photo Placeholder'), findsWidgets);

        final replaceBtn = find.byKey(const Key('proof_replace_photo_button'));
        await tester.ensureVisible(replaceBtn);
        await tester.tap(replaceBtn);
        await tester.pumpAndSettle();
        expect(find.text('Gallery Image Placeholder'), findsWidgets);

        final removeBtn = find.byKey(const Key('proof_remove_photo_button'));
        await tester.ensureVisible(removeBtn);
        await tester.tap(removeBtn);
        await tester.pumpAndSettle();
        expect(find.text('No delivery photo attached yet'), findsOneWidget);

        final galleryBtn = find.byKey(const Key('proof_gallery_button'));
        await tester.ensureVisible(galleryBtn);
        await tester.tap(galleryBtn);
        await tester.pumpAndSettle();
        expect(find.text('Gallery Image Placeholder'), findsWidgets);

        // Timestamp + GPS Proof: Capture Location shows dummy coordinates & confirmation.
        final captureBtn = find.byKey(
          const Key('proof_capture_location_button'),
        );
        await tester.ensureVisible(captureBtn);
        await tester.tap(captureBtn);
        await tester.pumpAndSettle();
        expect(find.text('19.0176° N (Dummy)'), findsOneWidget);
        expect(find.text('72.8162° E (Dummy)'), findsOneWidget);
        expect(find.text('± 12 m (Placeholder)'), findsOneWidget);
        expect(
          find.text('Timestamp & GPS proof ready (dummy coordinates only).'),
          findsOneWidget,
        );

        // Submit Proof shows presentation-only confirmation.
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();
        expect(find.text('Proof Submitted (UI Confirmation)'), findsOneWidget);

        // Clear back navigation returns to Delivery Actions.
        final backBtn = find.byKey(const Key('proof_return_actions_button'));
        await tester.ensureVisible(backBtn);
        await tester.tap(backBtn);
        await tester.pumpAndSettle();
        expect(find.byType(RiderDeliveryActionsScreen), findsOneWidget);
      },
    );
  });

  group('Rider Module 8: Offline & Sync Status static UI flow', () {
    testWidgets(
      'displays Dashboard sync states & offline banner, opens Pending Sync, verifies queue/expand/details/retry states without duplicates, and returns cleanly',
      (WidgetTester tester) async {
        Get.find<AuthSessionService>().setSession(
          const AuthUser(
            id: 'rider_test_8',
            name: 'Rider Placeholder',
            phone: '9876543210',
            role: UserRole.rider,
            hasAssignedRoute: true,
            assignedRouteName: 'Worli Morning Route',
          ),
        );

        await tester.pumpWidget(
          _buildTestApp(initialRoute: AppRoutes.riderNavigation),
        );
        await tester.pumpAndSettle();

        // Dashboard initial sync indicator.
        expect(find.text('Online — Connected'), findsOneWidget);

        // Select Offline -> displays offline banner.
        await tester.tap(find.byKey(const Key('dashboard_sync_state_menu')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('sync_menu_option_offline')));
        await tester.pumpAndSettle();
        expect(find.text('Offline — No internet connection'), findsOneWidget);
        expect(
          find.text(
            "You're offline. Your delivery updates will sync automatically when you're connected again.",
          ),
          findsOneWidget,
        );

        // Select Syncing state.
        await tester.tap(find.byKey(const Key('dashboard_sync_state_menu')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('sync_menu_option_syncing')));
        await tester.pumpAndSettle();
        expect(
          find.text('Syncing — Uploading pending actions'),
          findsOneWidget,
        );

        // Open Pending Sync from Dashboard indicator.
        await tester.tap(
          find.byKey(const Key('dashboard_open_pending_sync_button')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(RiderPendingSyncScreen), findsOneWidget);
        expect(find.text('Pending Sync'), findsWidgets);
        expect(find.text('Total pending'), findsOneWidget);
        expect(find.text('Synced'), findsWidgets);
        expect(find.text('Failed'), findsWidgets);
        expect(
          find.text('Last successful sync: 08 Dec 2026, 06:18 AM'),
          findsOneWidget,
        );
        expect(find.text('Single-Sync & Duplicate Prevention'), findsOneWidget);
        expect(find.text('4 unique entries'), findsOneWidget);
        expect(find.text('Stop #1 • LOC-ACT-1001'), findsOneWidget);
        expect(find.text('Stop #2 • LOC-ACT-1002'), findsOneWidget);
        expect(find.text('Stop #3 • LOC-ACT-1003'), findsOneWidget);
        expect(find.text('Stop #4 • LOC-ACT-1004'), findsOneWidget);

        // Expand/collapse item details & View Action Details sheet.
        final expandBtn = find.byKey(
          const Key('sync_item_expand_LOC-ACT-1001'),
        );
        await tester.ensureVisible(expandBtn);
        await tester.tap(expandBtn);
        await tester.pumpAndSettle();
        expect(find.text('Linked Delivery Stop: Stop #1'), findsOneWidget);

        final detailsBtn = find.byKey(
          const Key('sync_item_view_details_LOC-ACT-1003'),
        );
        await tester.ensureVisible(detailsBtn);
        await tester.tap(detailsBtn);
        await tester.pumpAndSettle();
        expect(find.text('Queued Action Details'), findsOneWidget);
        expect(find.text('LOC-ACT-1003'), findsOneWidget);
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();

        // Retry Sync failure simulation.
        final failureChip = find.byKey(const Key('sync_outcome_failure'));
        await tester.ensureVisible(failureChip);
        await tester.tap(failureChip);
        await tester.pumpAndSettle();

        final retryBtn = find.byKey(const Key('pending_sync_retry_button'));
        await tester.ensureVisible(retryBtn);
        await tester.tap(retryBtn);
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Sync failed — Some actions could not be synchronized. Local queue preserved safely.',
          ),
          findsOneWidget,
        );
        expect(find.text('4 unique entries'), findsOneWidget);

        // Retry Sync success simulation.
        final successChip = find.byKey(const Key('sync_outcome_success'));
        await tester.ensureVisible(successChip);
        await tester.tap(successChip);
        await tester.pumpAndSettle();
        await tester.ensureVisible(retryBtn);
        await tester.tap(retryBtn);
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Sync completed — All queued actions synchronized cleanly without duplicates.',
          ),
          findsOneWidget,
        );
        expect(find.text('4 unique entries'), findsOneWidget);

        // Return to Rider Dashboard and verify updated sync state + intact tabs.
        await tester.tap(find.byKey(const Key('pending_sync_back_button')));
        await tester.pumpAndSettle();
        expect(find.byType(RiderDashboardScreen), findsOneWidget);
        expect(
          find.text('Sync completed — All actions synchronized'),
          findsOneWidget,
        );
      },
    );
  });

  group('Rider Stop Details: Open in Maps navigation fix', () {
    test(
      'prefers Google Maps directions URI and falls back to device map URI',
      () async {
        final attemptedUris = <Uri>[];
        final androidService = RiderMapLauncherService(
          platformOverride: TargetPlatform.android,
          canLaunch: (uri) async {
            attemptedUris.add(uri);
            // Reject Google Maps native + HTTPS URLs to verify device geo: fallback.
            return uri.scheme == 'geo';
          },
          launch: (uri, mode) async {
            expect(mode, LaunchMode.externalApplication);
            return true;
          },
        );

        final result = await androidService.openDirections(
          address: 'Building A, Flat 102, Worli Sea Face',
          latitude: 19.0169,
          longitude: 72.8156,
        );

        expect(result.launched, isTrue);
        expect(attemptedUris.length, 3);
        expect(attemptedUris[0].scheme, 'google.navigation');
        expect(attemptedUris[0].toString(), contains('19.016900%2C72.815600'));
        expect(attemptedUris[1].host, 'www.google.com');
        expect(attemptedUris[1].path, '/maps/dir/');
        expect(attemptedUris[2].scheme, 'geo');
        expect(attemptedUris[2].toString(), contains('19.016900,72.815600'));
      },
    );

    testWidgets(
      'launches distinct external destinations for two different stops and handles unavailable map error + copy address',
      (WidgetTester tester) async {
        final launchedUris = <Uri>[];
        var shouldSucceed = true;

        Get.put<RiderMapLauncherService>(
          RiderMapLauncherService(
            platformOverride: TargetPlatform.android,
            canLaunch: (_) async => shouldSucceed,
            launch: (uri, mode) async {
              if (!shouldSucceed) return false;
              launchedUris.add(uri);
              return true;
            },
          ),
        );

        Get.find<AuthSessionService>().setSession(
          const AuthUser(
            id: 'rider_maps_test',
            name: 'Rider Placeholder',
            phone: '9876543210',
            role: UserRole.rider,
            hasAssignedRoute: true,
            assignedRouteName: 'Worli Morning Route',
          ),
        );

        await tester.pumpWidget(
          _buildTestApp(initialRoute: AppRoutes.riderNavigation),
        );
        await tester.pumpAndSettle();

        // 1. Today's Route Open in Maps buttons for Stop #1 (Mumbai) & Stop #2 (Jaipur).
        await tester.ensureVisible(find.text('Open in Maps').at(0));
        await tester.tap(find.text('Open in Maps').at(0));
        await tester.pumpAndSettle();

        expect(launchedUris.length, 1);
        expect(
          Uri.decodeComponent(launchedUris[0].toString()),
          contains('19.016900,72.815600'),
        );

        await tester.ensureVisible(find.text('Open in Maps').at(1));
        await tester.tap(find.text('Open in Maps').at(1));
        await tester.pumpAndSettle();

        expect(launchedUris.length, 2);
        expect(
          Uri.decodeComponent(launchedUris[1].toString()),
          contains('26.915400,75.811700'),
        );

        // 2. Stop #1 -> Stop Details -> Open in Maps (Worli, Mumbai).
        await tester.ensureVisible(find.text('View Details').at(0));
        await tester.tap(find.text('View Details').at(0));
        await tester.pumpAndSettle();

        expect(find.text('Rohan Deshmukh'), findsOneWidget);
        final openMapsBtn = find.byKey(
          const Key('stop_details_open_maps_button'),
        );
        await tester.ensureVisible(openMapsBtn);
        await tester.tap(openMapsBtn);
        await tester.pumpAndSettle();

        expect(launchedUris.length, 3);
        expect(
          Uri.decodeComponent(launchedUris[2].toString()),
          contains('19.016900,72.815600'),
        );

        // 3. Return to Today's Route and open Stop #2 (Jaipur) -> Stop Details -> Open in Maps.
        final backBtn = find.byKey(const Key('stop_details_back_button'));
        await tester.ensureVisible(backBtn);
        await tester.tap(backBtn);
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('View Details').at(1));
        await tester.tap(find.text('View Details').at(1));
        await tester.pumpAndSettle();

        expect(find.text('Sneha Kulkarni'), findsOneWidget);
        await tester.ensureVisible(openMapsBtn);
        await tester.tap(openMapsBtn);
        await tester.pumpAndSettle();

        expect(launchedUris.length, 4);
        expect(
          Uri.decodeComponent(launchedUris[3].toString()),
          contains('26.915400,75.811700'),
        );
        expect(launchedUris[2].toString(), isNot(launchedUris[3].toString()));

        // Simulate no map app available -> meaningful error + Copy Address.
        String? copiedClipboardText;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (MethodCall methodCall) async {
            if (methodCall.method == 'Clipboard.setData') {
              copiedClipboardText =
                  (methodCall.arguments as Map<dynamic, dynamic>)['text']
                      as String?;
            }
            return null;
          },
        );
        addTearDown(() {
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          );
        });

        shouldSucceed = false;
        await tester.ensureVisible(openMapsBtn);
        await tester.tap(openMapsBtn);
        await tester.pumpAndSettle();

        expect(find.text('Unable to Open Maps'), findsOneWidget);
        expect(
          find.textContaining(
            'Unable to open a map application on this device.',
          ),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(const Key('map_error_copy_address_button')),
        );
        await tester.pumpAndSettle();
        expect(
          copiedClipboardText,
          'MI Road, Panch Batti, Jayanti Market, Jaipur, Rajasthan 302001',
        );
        expect(find.text('Address copied to clipboard'), findsOneWidget);

        await tester.tap(find.byKey(const Key('map_error_close_button')));
        await tester.pumpAndSettle();
        expect(find.byType(RiderStopDetailsScreen), findsOneWidget);
      },
    );
  });
}
