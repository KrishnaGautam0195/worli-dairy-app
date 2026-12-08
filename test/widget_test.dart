import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:worli_dairy_app/app/app.dart';
import 'package:worli_dairy_app/core/services/shared_pref_service.dart';
import 'package:worli_dairy_app/features/admin/authentication/admin_auth_service.dart';
import 'package:worli_dairy_app/features/admin/authentication/admin_login_screen.dart';
import 'package:worli_dairy_app/features/admin/authentication/admin_splash_screen.dart';
import 'package:worli_dairy_app/features/authentication/auth_session_service.dart';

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

  testWidgets('WorliDairyApp web smoke test shows AdminSplashScreen then AdminLoginScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const WorliDairyApp(isWebOverride: true));
    await tester.pump();

    expect(find.byType(AdminSplashScreen), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    expect(find.byType(AdminLoginScreen), findsOneWidget);
  });
}
