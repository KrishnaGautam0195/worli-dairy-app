import 'package:get/get.dart';

import '../../models/admin_dashboard_models.dart';

class AdminDashboardController extends GetxController {
  final RxBool isSidebarCollapsed = false.obs;

  List<AdminSummaryMetric> get summaryMetrics =>
      AdminSummaryMetric.sampleMetrics;
  List<AdminRiderRouteSummaryItem> get routeSummaries =>
      AdminRiderRouteSummaryItem.sampleRoutes;
  List<AdminTomorrowDemandItem> get tomorrowDemand =>
      AdminTomorrowDemandItem.sampleDemand;
  List<AdminRecentActivityItem> get recentActivities =>
      AdminRecentActivityItem.sampleFeed;

  void navigateToSection(AdminNavSection section) {
    if (section == AdminNavSection.dashboard) return;
    Get.toNamed(section.route);
  }

  void toggleSidebarCollapse() {
    isSidebarCollapsed.value = !isSidebarCollapsed.value;
  }
}
