import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import 'dashboard_controller.dart';
import 'deliveries/deliveries_screen.dart';
import 'home/home_screen.dart';
import 'products/products_screen.dart';
import 'profile/profile_screen.dart';
import 'wallet/wallet_screen.dart';

class ConsumerDashboardScreen extends BaseView<ConsumerDashboardController> {
  ConsumerDashboardScreen({super.key});

  final List<Widget> _pages = [
    ConsumerHomeScreen(),
    ConsumerProductsScreen(),
    ConsumerDeliveriesScreen(),
    ConsumerWalletScreen(),
    ConsumerProfileScreen(),
  ];

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  Widget body(BuildContext context) {
    return Obx(
      () => IndexedStack(
        index: controller.currentIndex.value,
        children: _pages,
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
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.storefront_outlined),
              activeIcon: Icon(Icons.storefront_rounded),
              label: 'Products',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.local_shipping_outlined),
              activeIcon: Icon(Icons.local_shipping_rounded),
              label: 'Deliveries',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet_outlined),
              activeIcon: Icon(Icons.account_balance_wallet_rounded),
              label: 'Wallet',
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
