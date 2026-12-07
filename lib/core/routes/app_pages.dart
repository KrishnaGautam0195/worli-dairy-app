import 'package:get/get.dart';
import '../../presentation/splash/splash.dart';
import '../../presentation/splash/splash_binding.dart';
import 'app_routes.dart';

class AppPages {
  static List<GetPage> pageList = [
    GetPage(
      name: AppRoutes.splash,
      page: () => Splash(),
      binding: SplashBinding(),
    ),
  ];
}
