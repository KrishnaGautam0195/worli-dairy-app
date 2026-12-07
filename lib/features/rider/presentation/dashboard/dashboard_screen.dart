import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../widgets/rider_sync_status_widgets.dart';
import 'dashboard_controller.dart';
import 'delivery_history/delivery_history_screen.dart';
import 'load_summary/load_summary_screen.dart';
import 'profile/profile_screen.dart';
import 'todays_route/todays_route_screen.dart';

class RiderDashboardScreen extends BaseView<RiderDashboardController> {
  RiderDashboardScreen({super.key});

  final List<Widget> _pages = [
    RiderTodaysRouteScreen(),
    RiderDeliveryHistoryScreen(),
    RiderLoadSummaryScreen(),
    RiderProfileScreen(),
  ];

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  Widget body(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Obx(
        () => Column(
          children: [
            RiderDashboardSyncBar(
              syncState: controller.syncState.value,
              onSelectState: controller.setSyncState,
              onOpenPendingSync: controller.openPendingSync,
            ),
            Expanded(
              child: IndexedStack(
                index: controller.currentIndex.value,
                children: _pages,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget? bottomNavigationBar(BuildContext context) {
    return Obx(
      () => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          onTap: controller.changeTab,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.surface,
          elevation: 0,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondary,
          selectedLabelStyle: semiBoldTextStyle(
            fontSize: fontSize11,
            color: AppColors.primary,
          ),
          unselectedLabelStyle: regularTextStyle(
            fontSize: fontSize11,
            color: AppColors.textSecondary,
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.route_outlined),
              activeIcon: Icon(Icons.route_rounded),
              label: "Today's Route",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history_outlined),
              activeIcon: Icon(Icons.history_rounded),
              label: 'Delivery History',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.inventory_2_outlined),
              activeIcon: Icon(Icons.inventory_2_rounded),
              label: 'Load Summary',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
