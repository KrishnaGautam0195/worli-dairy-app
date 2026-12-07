import 'package:get/get.dart';
import 'package:worli_dairy_app/presentation/splash/splash_controller.dart';

class SplashBinding extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut(() => SplashController());
  }
}