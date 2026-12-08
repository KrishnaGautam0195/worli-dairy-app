import 'package:get/get.dart';

import '../../app/app_router.dart' as app_router;

export '../../app/app_router.dart' show AdminAuthMiddleware, RoleGuardMiddleware;

class AppPages {
  static List<GetPage> get pageList => app_router.AppRouter.buildPages();
}
