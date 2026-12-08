import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:worli_dairy_app/app/app.dart';
import 'package:worli_dairy_app/core/routes/app_routes.dart';
import 'package:worli_dairy_app/core/services/shared_pref_service.dart';
import 'package:worli_dairy_app/features/admin/authentication/admin_auth_service.dart';
import 'package:worli_dairy_app/features/admin/authentication/admin_login_screen.dart';
import 'package:worli_dairy_app/features/admin/authentication/admin_splash_screen.dart';
import 'package:worli_dairy_app/features/admin/models/admin_dashboard_models.dart';
import 'package:worli_dairy_app/features/admin/presentation/dashboard/admin_dashboard_screen.dart';
import 'package:worli_dairy_app/features/admin/presentation/not_found/admin_not_found_screen.dart';
import 'package:worli_dairy_app/features/admin/presentation/widgets/worli_dairy_logo.dart';
import 'package:worli_dairy_app/features/authentication/auth_session_service.dart';
import 'package:worli_dairy_app/features/role_selection/role_selection_screen.dart';
import 'package:worli_dairy_app/features/splash/splash.dart';

Future<void> _signInAsMockAdmin() async {
  final auth = Get.find<AdminMockAuthService>();
  await auth.login(
    email: AdminMockAuthService.demoEmail,
    password: AdminMockAuthService.demoPassword,
  );
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPrefService.init();
    Get.testMode = true;
    Get.reset();
    Get.put<AuthSessionService>(AuthSessionService(), permanent: true);
    Get.put<AdminMockAuthService>(AdminMockAuthService(), permanent: true);
  });

  tearDown(() {
    Get.reset();
  });

  group('Platform Entry & Web Routing Verification', () {
    testWidgets(
      'Web root / shows AdminSplashScreen with existing logo then navigates to AdminLoginScreen',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const WorliDairyApp(
            isWebOverride: true,
            initialRouteOverride: AppRoutes.root,
          ),
        );
        await tester.pump();

        expect(find.byType(AdminSplashScreen), findsOneWidget);
        expect(find.byType(WorliDairyLogo), findsOneWidget);
        expect(find.text('Worli Dairy'), findsOneWidget);
        expect(find.text('ADMIN PORTAL'), findsOneWidget);
        final imageWidget = tester.widget<Image>(find.byType(Image).first);
        expect(
          (imageWidget.image as AssetImage).assetName,
          'assets/images/Worli_Dairy_App_Logo.png',
        );
        expect(find.byType(Splash), findsNothing);
        expect(find.byType(RoleSelectionScreen), findsNothing);

        await tester.pump(const Duration(milliseconds: 1600));
        await tester.pumpAndSettle();

        expect(find.byType(AdminLoginScreen), findsOneWidget);
        expect(find.byKey(const Key('admin_login_logo')), findsOneWidget);
        expect(find.byType(AdminSplashScreen), findsNothing);
      },
    );

    testWidgets(
      'Fresh /admin entry shows AdminSplashScreen first then transitions to AdminLoginScreen',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const WorliDairyApp(
            isWebOverride: true,
            initialRouteOverride: AppRoutes.adminLogin,
          ),
        );
        await tester.pump();

        expect(find.byType(AdminSplashScreen), findsOneWidget);
        expect(find.byType(AdminLoginScreen), findsNothing);

        await tester.pump(const Duration(milliseconds: 1600));
        await tester.pumpAndSettle();

        expect(find.byType(AdminLoginScreen), findsOneWidget);
        expect(find.byKey(const Key('admin_login_logo')), findsOneWidget);
      },
    );

    testWidgets(
      'Unauthenticated /admin/dashboard redirects to /admin and resolves to AdminLoginScreen',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const WorliDairyApp(
            isWebOverride: true,
            initialRouteOverride: AppRoutes.adminDashboard,
          ),
        );
        await tester.pump();
        expect(find.byType(AdminSplashScreen), findsOneWidget);

        await tester.pump(const Duration(milliseconds: 1600));
        await tester.pumpAndSettle();

        expect(find.byType(AdminLoginScreen), findsOneWidget);
        expect(find.byType(AdminDashboardScreen), findsNothing);
      },
    );

    testWidgets(
      'Unauthenticated nested /admin/products redirects to /admin and resolves to AdminLoginScreen',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const WorliDairyApp(
            isWebOverride: true,
            initialRouteOverride: AppRoutes.adminProducts,
          ),
        );
        await tester.pump(const Duration(milliseconds: 1600));
        await tester.pumpAndSettle();

        expect(find.byType(AdminLoginScreen), findsOneWidget);
      },
    );

    testWidgets(
      'Splash -> Mock login -> Dashboard with logos -> Logout directly to AdminLoginScreen without replay',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const WorliDairyApp(
            isWebOverride: true,
            initialRouteOverride: AppRoutes.root,
          ),
        );
        await tester.pump(const Duration(milliseconds: 1600));
        await tester.pumpAndSettle();

        // Invalid login shows validation error and remains on Login.
        await tester.enterText(
          find.byKey(const Key('admin_login_email_field')),
          'wrong@example.com',
        );
        await tester.enterText(
          find.byKey(const Key('admin_login_password_field')),
          'badpass',
        );
        await tester.tap(find.byKey(const Key('admin_login_submit_button')));
        await tester.pumpAndSettle();
        expect(find.textContaining('Invalid mock credentials'), findsOneWidget);
        expect(find.byType(AdminLoginScreen), findsOneWidget);

        // Fill Demo + Sign In -> opens Admin Dashboard with sidebar & header logos.
        await tester.tap(find.byKey(const Key('admin_fill_demo_credentials')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('admin_login_submit_button')));
        await tester.pumpAndSettle();

        expect(find.byType(AdminDashboardScreen), findsOneWidget);
        expect(find.byKey(const Key('admin_sidebar_logo')), findsOneWidget);
        expect(find.byKey(const Key('admin_header_logo')), findsOneWidget);
        expect(find.byType(AdminSplashScreen), findsNothing);
        expect(Get.find<AdminMockAuthService>().isLoggedIn, isTrue);

        // Switching sections does not replay splash.
        await tester.tap(find.byKey(const Key('admin_nav_products')));
        await tester.pumpAndSettle();
        expect(find.text('Products Module'), findsOneWidget);
        expect(find.byType(AdminSplashScreen), findsNothing);

        // Logout returns directly to AdminLoginScreen without replaying splash.
        await tester.tap(find.byKey(const Key('admin_topbar_logout_button')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('admin_logout_dialog')), findsOneWidget);

        await tester.tap(find.byKey(const Key('admin_logout_cancel_button')));
        await tester.pumpAndSettle();
        expect(find.text('Products Module'), findsOneWidget);

        await tester.tap(find.byKey(const Key('admin_topbar_logout_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('admin_logout_confirm_button')));
        await tester.pumpAndSettle();

        expect(find.byType(AdminLoginScreen), findsOneWidget);
        expect(find.byType(AdminSplashScreen), findsNothing);
        expect(Get.find<AdminMockAuthService>().isLoggedIn, isFalse);
      },
    );

    testWidgets('/app opens existing RoleSelectionScreen on Web', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const WorliDairyApp(
          isWebOverride: true,
          initialRouteOverride: AppRoutes.roleSelection,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(RoleSelectionScreen), findsOneWidget);
      expect(find.text('Continue as Consumer'), findsOneWidget);
      expect(find.text('Continue as Rider'), findsOneWidget);
    });

    testWidgets('Direct nested Admin route /admin/demand works after auth', (
      WidgetTester tester,
    ) async {
      await _signInAsMockAdmin();

      await tester.pumpWidget(
        const WorliDairyApp(
          isWebOverride: true,
          initialRouteOverride: AppRoutes.adminDemand,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Demand Module'), findsOneWidget);
      expect(find.text('Admin'), findsOneWidget);
      expect(find.text(' / Demand'), findsOneWidget);
    });

    testWidgets('Unknown route shows AdminNotFoundScreen safely', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const WorliDairyApp(
          isWebOverride: true,
          initialRouteOverride: '/unknown-route-xyz',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AdminNotFoundScreen), findsOneWidget);
      expect(find.text('Page Not Found'), findsOneWidget);

      await tester.tap(find.byKey(const Key('not_found_home_button')));
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();
      expect(find.byType(AdminLoginScreen), findsOneWidget);

      Get.toNamed('/admin/nonexistent');
      await tester.pumpAndSettle();
      expect(find.byType(AdminNotFoundScreen), findsOneWidget);
    });

    testWidgets('Android entry opens Splash and then RoleSelectionScreen', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const WorliDairyApp(isWebOverride: false));
      await tester.pump();

      expect(find.byType(Splash), findsOneWidget);
      expect(find.byType(AdminLoginScreen), findsNothing);

      // Flush Splash's 2500ms timer cleanly.
      await tester.pump(const Duration(milliseconds: 2600));
      await tester.pumpAndSettle();
      expect(find.byType(RoleSelectionScreen), findsOneWidget);
    });
  });

  group('Admin Module 1: Dashboard & Responsive Web Layout', () {
    testWidgets(
      'Desktop (1440x900) displays sidebar, all sections, quick actions, and route-backed nav entries',
      (WidgetTester tester) async {
        await _signInAsMockAdmin();

        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const WorliDairyApp(
            isWebOverride: true,
            initialRouteOverride: AppRoutes.adminDashboard,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AdminDashboardScreen), findsOneWidget);
        expect(
          find.byKey(const Key('admin_desktop_tablet_sidebar')),
          findsOneWidget,
        );
        expect(find.text('Worli Dairy'), findsOneWidget);
        expect(find.text('Admin Web Console'), findsOneWidget);
        expect(find.text('Admin Manager'), findsOneWidget);

        // 7 Dashboard summary cards.
        expect(find.text('Total Customers'), findsOneWidget);
        expect(find.text('1,248'), findsOneWidget);
        expect(find.text('Active Subscriptions'), findsOneWidget);
        expect(find.text('864'), findsOneWidget);
        expect(find.text("Today's Deliveries"), findsOneWidget);
        expect(find.text('920'), findsWidgets);
        expect(find.text('Delivered'), findsWidgets);
        expect(find.text('742'), findsWidgets);
        expect(find.text('Pending'), findsWidgets);
        expect(find.text('154'), findsWidgets);
        expect(find.text('Not Delivered'), findsWidgets);
        expect(find.text('24'), findsWidgets);
        expect(find.text('Active Riders'), findsOneWidget);
        expect(find.text('18'), findsOneWidget);

        // Today's delivery overview & route-wise summary.
        expect(find.text("Today's Delivery Overview"), findsOneWidget);
        expect(find.text('Route-Wise Rider Summary'), findsOneWidget);
        expect(find.text('Arjun Mahajan'), findsOneWidget);
        expect(find.text('Vikram Shinde'), findsOneWidget);

        // Tomorrow's demand preview & Recent Activity.
        expect(find.text("Tomorrow's Demand Preview"), findsOneWidget);
        expect(find.text('A2 Gir Cow Milk'), findsOneWidget);
        expect(find.text('Locked'), findsWidgets);
        expect(find.text('Draft'), findsWidgets);

        final recentTitle = find.text('Recent Activity');
        await tester.ensureVisible(recentTitle);
        expect(recentTitle, findsOneWidget);
        expect(find.text('Subscription created'), findsOneWidget);
        expect(find.text('Wallet manually credited'), findsOneWidget);
        expect(find.text('Rider assigned to route'), findsOneWidget);
        expect(find.text('Delivery marked completed'), findsOneWidget);

        // Quick Action -> Products route -> Back to Dashboard.
        final addProductBtn = find.byKey(const Key('admin_quick_add_product'));
        await tester.ensureVisible(addProductBtn);
        await tester.tap(addProductBtn);
        await tester.pumpAndSettle();
        expect(find.text('Products Module'), findsOneWidget);
        await tester.tap(
          find.byKey(const Key('admin_placeholder_back_dashboard')),
        );
        await tester.pumpAndSettle();
        expect(find.text("Today's Delivery Overview"), findsOneWidget);

        // Verify all sidebar routes open their corresponding screens.
        for (final section in AdminNavSection.values) {
          if (section == AdminNavSection.dashboard) continue;
          final navItem = find.byKey(Key('admin_nav_${section.name}'));
          await tester.ensureVisible(navItem);
          await tester.tap(navItem);
          await tester.pumpAndSettle();
          expect(find.text('${section.label} Module'), findsOneWidget);

          await tester.tap(
            find.byKey(const Key('admin_placeholder_back_dashboard')),
          );
          await tester.pumpAndSettle();
        }
      },
    );

    testWidgets(
      'Tablet (900x800) supports collapsible sidebar and responsive layout',
      (WidgetTester tester) async {
        await _signInAsMockAdmin();

        tester.view.physicalSize = const Size(900, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const WorliDairyApp(
            isWebOverride: true,
            initialRouteOverride: AppRoutes.adminDashboard,
          ),
        );
        await tester.pumpAndSettle();

        final sidebarFinder =
            find.byKey(const Key('admin_desktop_tablet_sidebar'));
        expect(sidebarFinder, findsOneWidget);
        expect(tester.getSize(sidebarFinder).width, 248);

        await tester.tap(find.byKey(const Key('admin_sidebar_collapse_toggle')));
        await tester.pumpAndSettle();
        expect(tester.getSize(sidebarFinder).width, 78);

        await tester.tap(find.byKey(const Key('admin_sidebar_collapse_toggle')));
        await tester.pumpAndSettle();
        expect(tester.getSize(sidebarFinder).width, 248);
      },
    );

    testWidgets(
      'Mobile browser (390x844) uses Drawer navigation and stacked cards without overflow',
      (WidgetTester tester) async {
        await _signInAsMockAdmin();

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const WorliDairyApp(
            isWebOverride: true,
            initialRouteOverride: AppRoutes.adminDashboard,
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('admin_desktop_tablet_sidebar')),
          findsNothing,
        );
        expect(find.byKey(const Key('admin_mobile_menu_button')), findsOneWidget);
        expect(find.text('Total Customers'), findsOneWidget);
        expect(find.text('Arjun Mahajan'), findsOneWidget);

        await tester.tap(find.byKey(const Key('admin_mobile_menu_button')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('admin_mobile_drawer')), findsOneWidget);

        final offersNav = find.byKey(const Key('admin_nav_offers'));
        await tester.ensureVisible(offersNav);
        await tester.tap(offersNav);
        await tester.pumpAndSettle();
        expect(find.text('Offers Module'), findsOneWidget);
      },
    );
  });
}
