import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';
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
    Get.put<AuthSessionService>(AuthSessionService(), permanent: true);
  });

  tearDown(() {
    Get.reset();
  });

  group('MockAuthRepository static flow', () {
    final repo = MockAuthRepository();

    test('Any valid phone number requests OTP and verifies with 123456', () async {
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
    });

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

        await tester.enterText(find.byKey(const Key('otp_text_field')), '123456');
        await tester.tap(find.byKey(const Key('verify_otp_button')));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();

        expect(find.byType(ConsumerDashboardScreen), findsOneWidget);

        // Verify 5 bottom navigation items
        final bottomNav = find.byType(BottomNavigationBar);
        expect(find.descendant(of: bottomNav, matching: find.text('Home')), findsOneWidget);
        expect(find.descendant(of: bottomNav, matching: find.text('Products')), findsOneWidget);
        expect(find.descendant(of: bottomNav, matching: find.text('Deliveries')), findsOneWidget);
        expect(find.descendant(of: bottomNav, matching: find.text('Wallet')), findsOneWidget);
        expect(find.descendant(of: bottomNav, matching: find.text('Profile')), findsOneWidget);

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
        final manageSubBtn = find.byKey(const Key('home_manage_subscription_button'));
        await tester.ensureVisible(manageSubBtn);
        await tester.tap(manageSubBtn);
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerSubscriptionsScreen), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();

        // Navigate to Offers & Rewards from Home -> View All
        final viewAllOffersBtn = find.byKey(const Key('home_offers_view_all_button'));
        await tester.ensureVisible(viewAllOffersBtn);
        await tester.tap(viewAllOffersBtn);
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerOffersRewardsScreen), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();

        // Quick Action: Browse Products switches to Products Catalogue
        final browseProductsTile = find.byKey(const Key('quick_action_browse_products'));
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

        await tester.tap(find.byKey(const Key('product_details_subscribe_button')));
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
        await tester.tap(find.descendant(of: bottomNav, matching: find.text('Profile')));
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

        await tester.enterText(find.byKey(const Key('otp_text_field')), '123456');
        await tester.tap(find.byKey(const Key('verify_otp_button')));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();

        expect(find.byType(RiderDashboardScreen), findsOneWidget);
        final riderNav = find.byType(BottomNavigationBar);
        expect(find.descendant(of: riderNav, matching: find.text("Today's Route")), findsOneWidget);
        expect(find.descendant(of: riderNav, matching: find.text('Delivery History')), findsOneWidget);
        expect(find.descendant(of: riderNav, matching: find.text('Load Summary')), findsOneWidget);
        expect(find.descendant(of: riderNav, matching: find.text('Profile')), findsOneWidget);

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

        await tester.tap(find.byKey(const Key('subscriptions_toggle_empty_button')));
        await tester.pumpAndSettle();
        expect(find.text('No Subscriptions Yet'), findsOneWidget);

        await tester.tap(find.byKey(const Key('subscriptions_toggle_empty_button')));
        await tester.pumpAndSettle();

        // 2. Create Subscription flow
        await tester.tap(find.byKey(const Key('subscriptions_create_button')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerCreateSubscriptionScreen), findsOneWidget);

        expect(find.text('Daily'), findsWidgets);
        expect(find.text('Alternate Days'), findsOneWidget);
        expect(find.text('Selected Weekdays'), findsOneWidget);

        // Select Selected Weekdays -> submit without weekdays or start date -> validation
        final selectedWeekdaysChip = find.byKey(const Key('freq_selectedWeekdays'));
        await tester.ensureVisible(selectedWeekdaysChip);
        await tester.tap(selectedWeekdaysChip);
        await tester.pumpAndSettle();

        final createSubmitBtn = find.byKey(const Key('create_subscription_submit_button'));
        await tester.ensureVisible(createSubmitBtn);
        await tester.tap(createSubmitBtn);
        await tester.pumpAndSettle();
        expect(find.text('Please select at least one weekday.'), findsOneWidget);
        expect(find.text('Please select a start date.'), findsOneWidget);

        // Pick weekdays + increment quantity + valid start date -> confirmation
        await tester.ensureVisible(find.byKey(const Key('weekday_Mon')));
        await tester.tap(find.byKey(const Key('weekday_Mon')));
        await tester.tap(find.byKey(const Key('weekday_Fri')));
        await tester.ensureVisible(find.byKey(const Key('create_sub_qty_plus')));
        await tester.tap(find.byKey(const Key('create_sub_qty_plus')));

        final createCtrl = Get.find<ConsumerCreateSubscriptionController>();
        createCtrl.setStartDate(DateTime.now().add(const Duration(days: 1)));
        await tester.pumpAndSettle();

        await tester.ensureVisible(createSubmitBtn);
        await tester.tap(createSubmitBtn);
        await tester.pumpAndSettle();
        expect(find.text('Subscription Preview Ready'), findsOneWidget);
        await tester.tap(find.byKey(const Key('subscription_confirmation_done_button')));
        await tester.pumpAndSettle();

        // 3. Subscription Details -> Change Quantity -> Skip Tomorrow -> Pause Subscription
        await tester.tap(find.byKey(const Key('subscription_view_details_button')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerSubscriptionDetailsScreen), findsOneWidget);
        expect(find.text('Subscription Details'), findsOneWidget);

        // Change Quantity
        await tester.ensureVisible(find.byKey(const Key('details_change_quantity_button')));
        await tester.tap(find.byKey(const Key('details_change_quantity_button')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerChangeQuantityScreen), findsOneWidget);

        await tester.tap(find.byKey(const Key('change_qty_minus')));
        await tester.pumpAndSettle();
        expect(find.text('Quantity must be at least 1.'), findsOneWidget);

        final changeQtyCtrl = Get.find<ConsumerChangeQuantityController>();
        changeQtyCtrl.increment();
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const Key('confirm_quantity_button')));
        await tester.tap(find.byKey(const Key('confirm_quantity_button')));
        await tester.pumpAndSettle();
        expect(find.text('Quantity Change Preview Confirmed'), findsOneWidget);
        await tester.tap(find.byKey(const Key('subscription_confirmation_done_button')));
        await tester.pumpAndSettle();

        // Skip Tomorrow (separate from Pause)
        await tester.ensureVisible(find.byKey(const Key('details_skip_tomorrow_button')));
        await tester.tap(find.byKey(const Key('details_skip_tomorrow_button')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerSkipTomorrowScreen), findsOneWidget);
        expect(find.text("Skip Tomorrow's Delivery"), findsOneWidget);
        await tester.ensureVisible(find.byKey(const Key('confirm_skip_tomorrow_button')));
        await tester.tap(find.byKey(const Key('confirm_skip_tomorrow_button')));
        await tester.pumpAndSettle();
        expect(find.text('Single-Day Skip Preview Confirmed'), findsOneWidget);
        await tester.tap(find.byKey(const Key('subscription_confirmation_done_button')));
        await tester.pumpAndSettle();

        // Pause Subscription (Date Range + Cutoff Message + Validation)
        await tester.ensureVisible(find.byKey(const Key('details_pause_subscription_button')));
        await tester.tap(find.byKey(const Key('details_pause_subscription_button')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerPauseSubscriptionScreen), findsOneWidget);
        expect(find.text('Pause Subscription'), findsOneWidget);
        expect(
          find.text('Changes made after 8:00 PM IST apply from the day after tomorrow.'),
          findsOneWidget,
        );

        final pauseCtrl = Get.find<ConsumerPauseSubscriptionController>();
        final tomorrow = DateTime.now().add(const Duration(days: 1));
        final fiveDaysLater = DateTime.now().add(const Duration(days: 5));

        // Invalid range: end before start
        pauseCtrl.setFromDate(fiveDaysLater);
        pauseCtrl.setToDate(tomorrow);
        await tester.pumpAndSettle();
        expect(find.text('End date cannot be before start date.'), findsOneWidget);

        // Valid range
        pauseCtrl.setFromDate(tomorrow);
        pauseCtrl.setToDate(fiveDaysLater);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const Key('confirm_pause_subscription_button')));
        await tester.tap(find.byKey(const Key('confirm_pause_subscription_button')));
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
        final homeViewDetails = find.byKey(const Key('home_view_delivery_details_button'));
        await tester.ensureVisible(homeViewDetails);
        await tester.tap(homeViewDetails);
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerDeliveryDetailsScreen), findsOneWidget);
        expect(find.text('Delivery Details'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();

        // Switch to 3rd bottom-navigation tab: Deliveries
        final bottomNav = find.byType(BottomNavigationBar);
        await tester.tap(find.descendant(of: bottomNav, matching: find.text('Deliveries')));
        await tester.pumpAndSettle();
        expect(find.text('Orders & Deliveries'), findsOneWidget);
        expect(find.text('Upcoming'), findsWidgets);
        expect(find.text('History'), findsOneWidget);
        expect(find.text('Calendar'), findsOneWidget);

        // Upcoming tab -> open Delivery Details -> Add One-Time Item
        await tester.tap(find.byKey(const Key('delivery_view_details_del_upcoming_placeholder')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerDeliveryDetailsScreen), findsOneWidget);
        await tester.ensureVisible(find.byKey(const Key('details_add_onetime_item_button')));
        await tester.tap(find.byKey(const Key('details_add_onetime_item_button')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerOneTimeAddonScreen), findsOneWidget);

        // One-Time Add-on flow (separate from subscriptions)
        await tester.ensureVisible(find.byKey(const Key('addon_qty_plus')));
        await tester.tap(find.byKey(const Key('addon_qty_plus')));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const Key('addon_review_button')));
        await tester.tap(find.byKey(const Key('addon_review_button')));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const Key('addon_confirm_button')));
        await tester.tap(find.byKey(const Key('addon_confirm_button')));
        await tester.pumpAndSettle();
        expect(find.text('One-Time Add-on Preview Confirmed'), findsOneWidget);
        await tester.tap(find.byKey(const Key('subscription_confirmation_done_button')));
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
        expect(find.text('Delivered'), findsOneWidget);
        expect(find.text('Skipped'), findsOneWidget);
        expect(find.text('Not Delivered'), findsOneWidget);
        expect(find.text('Upcoming'), findsWidgets);

        await tester.tap(find.byKey(const Key('calendar_day_5')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('calendar_next_month')));
        await tester.pumpAndSettle();

        // Delivery Instructions flow
        await tester.tap(find.byKey(const Key('deliveries_instructions_button')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerDeliveryInstructionsScreen), findsOneWidget);
        expect(find.text('Ring the bell'), findsOneWidget);
        expect(find.text('Leave at the door'), findsOneWidget);
        expect(find.text('Hang the bag on the gate'), findsOneWidget);

        await tester.tap(find.byKey(const Key('instruction_option_Leave at the door')));
        await tester.enterText(
          find.byKey(const Key('instruction_notes_field')),
          'Near shoe rack',
        );
        await tester.ensureVisible(find.byKey(const Key('save_instructions_button')));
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
        final homeRechargeBtn = find.byKey(const Key('home_recharge_wallet_button'));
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
        await tester.ensureVisible(find.byKey(const Key('payment_method_card')));
        await tester.tap(find.byKey(const Key('payment_method_card')));
        await tester.ensureVisible(continueBtn);
        await tester.tap(continueBtn);
        await tester.pumpAndSettle();

        expect(find.byType(ConsumerPaymentReviewScreen), findsOneWidget);
        expect(find.text('₹250'), findsWidgets);
        expect(find.text('Debit/Credit Card'), findsOneWidget);

        // Preview Failed -> Try Again -> Preview Pending -> Review Again -> Preview Success -> Back to Wallet
        await tester.ensureVisible(find.byKey(const Key('payment_preview_failed_button')));
        await tester.tap(find.byKey(const Key('payment_preview_failed_button')));
        await tester.pumpAndSettle();
        expect(find.text('Payment Failed (Preview)'), findsOneWidget);

        await tester.tap(find.byKey(const Key('payment_result_primary_button')));
        await tester.pumpAndSettle();
        expect(find.text('Review Recharge Details'), findsOneWidget);

        await tester.ensureVisible(find.byKey(const Key('payment_preview_pending_button')));
        await tester.tap(find.byKey(const Key('payment_preview_pending_button')));
        await tester.pumpAndSettle();
        expect(find.text('Payment Pending (Preview)'), findsOneWidget);

        await tester.tap(find.byKey(const Key('payment_result_secondary_button')));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const Key('payment_preview_success_button')));
        await tester.tap(find.byKey(const Key('payment_preview_success_button')));
        await tester.pumpAndSettle();
        expect(find.text('Payment Successful (Preview)'), findsOneWidget);

        await tester.tap(find.byKey(const Key('payment_result_primary_button')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerDashboardScreen), findsOneWidget);

        // Open Wallet tab (4th bottom-nav tab) -> verify Low Balance Warning & Actions
        final bottomNav = find.byType(BottomNavigationBar);
        await tester.tap(find.descendant(of: bottomNav, matching: find.text('Wallet')));
        await tester.pumpAndSettle();
        expect(find.text('My Wallet'), findsWidgets);
        expect(
          find.textContaining('Your wallet balance may not cover your upcoming deliveries'),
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

        await tester.tap(find.byKey(const Key('wallet_txn_row_txn_offer_credit')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerTransactionDetailsScreen), findsOneWidget);
        expect(find.text('Transaction Details'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('transactions_toggle_empty_button')));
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
        final offerDetailsBtn = find.byKey(const Key('offer_details_offer_recharge_bonus'));
        await tester.ensureVisible(offerDetailsBtn);
        await tester.tap(offerDetailsBtn);
        await tester.pumpAndSettle();

        expect(find.byType(ConsumerOfferDetailsScreen), findsOneWidget);
        expect(find.text('Savings Preview (Before Payment)'), findsOneWidget);
        expect(find.text('₹2,000 (Example recharge)'), findsOneWidget);
        expect(find.text('+ ₹100 (Example bonus credit)'), findsOneWidget);
        expect(
          find.textContaining('confirmed by the server'),
          findsWidgets,
        );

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
        await tester.tap(find.descendant(of: bottomNav, matching: find.text('Profile')));
        await tester.pumpAndSettle();
        expect(find.text('Worli Consumer'), findsOneWidget);
        expect(find.text('+91 9876543210'), findsOneWidget);

        // 1. Edit Profile + required validation
        await tester.tap(find.byKey(const Key('profile_edit_button')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerEditProfileScreen), findsOneWidget);
        await tester.enterText(find.byKey(const Key('edit_profile_name_field')), '');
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
        await tester.tap(find.byKey(const Key('subscription_confirmation_done_button')));
        await tester.pumpAndSettle();

        // 2. Delivery Address + validation + save
        await tester.tap(find.byKey(const Key('profile_edit_address_button')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerDeliveryAddressScreen), findsOneWidget);
        await tester.ensureVisible(find.byKey(const Key('address_save_button')));
        await tester.tap(find.byKey(const Key('address_save_button')));
        await tester.pumpAndSettle();
        expect(find.text('Please enter house or flat number.'), findsOneWidget);

        await tester.enterText(find.byKey(const Key('address_house_field')), '402 B');
        await tester.enterText(find.byKey(const Key('address_street_field')), 'Worli Sea Face');
        await tester.enterText(find.byKey(const Key('address_city_field')), 'Mumbai');
        await tester.enterText(find.byKey(const Key('address_pin_field')), '400018');
        await tester.ensureVisible(find.byKey(const Key('address_save_button')));
        await tester.tap(find.byKey(const Key('address_save_button')));
        await tester.pumpAndSettle();
        expect(find.text('Address Preview Saved'), findsOneWidget);
        await tester.tap(find.byKey(const Key('subscription_confirmation_done_button')));
        await tester.pumpAndSettle();

        // 3. Delivery Instructions (reused from Module 4)
        await tester.ensureVisible(find.byKey(const Key('profile_delivery_instructions')));
        await tester.tap(find.byKey(const Key('profile_delivery_instructions')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerDeliveryInstructionsScreen), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();

        // 4. Empty Glass Bottle Return
        await tester.ensureVisible(find.byKey(const Key('profile_bottle_return')));
        await tester.tap(find.byKey(const Key('profile_bottle_return')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerBottleReturnScreen), findsOneWidget);
        expect(find.text('Empty Bottles Due'), findsOneWidget);
        expect(find.text('Bottles Returned'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();

        // 5. Notification Preferences
        await tester.ensureVisible(find.byKey(const Key('profile_notification_prefs')));
        await tester.tap(find.byKey(const Key('profile_notification_prefs')));
        await tester.pumpAndSettle();
        expect(find.byType(ConsumerNotificationPreferencesScreen), findsOneWidget);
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

        await tester.ensureVisible(find.byKey(const Key('complaint_submit_button')));
        await tester.tap(find.byKey(const Key('complaint_submit_button')));
        await tester.pumpAndSettle();
        expect(find.text('Please describe the issue before submitting.'), findsOneWidget);

        final missedCat = find.byKey(const Key('complaint_cat_Missed delivery'));
        await tester.ensureVisible(missedCat);
        await tester.tap(missedCat);
        await tester.enterText(
          find.byKey(const Key('complaint_description_field')),
          'No bottle delivered today.',
        );
        await tester.ensureVisible(find.byKey(const Key('complaint_attach_photo_button')));
        await tester.tap(find.byKey(const Key('complaint_attach_photo_button')));
        await tester.pumpAndSettle();
        expect(find.text('Photo attachment placeholder selected'), findsOneWidget);

        await tester.ensureVisible(find.byKey(const Key('complaint_submit_button')));
        await tester.tap(find.byKey(const Key('complaint_submit_button')));
        await tester.pumpAndSettle();
        expect(find.text('Complaint Preview Submitted'), findsOneWidget);
        await tester.tap(find.byKey(const Key('subscription_confirmation_done_button')));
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

        await tester.ensureVisible(find.byKey(const Key('about_logout_button')));
        await tester.tap(find.byKey(const Key('about_logout_button')));
        await tester.pumpAndSettle();
        expect(session.isAuthenticated, isFalse);
        expect(find.byType(RoleSelectionScreen), findsOneWidget);
      },
    );
  });
}
