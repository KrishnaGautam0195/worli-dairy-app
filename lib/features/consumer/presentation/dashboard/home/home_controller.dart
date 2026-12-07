import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/routes/app_routes.dart';
import '../../../models/delivery_presentation_item.dart';
import '../../widgets/consumer_placeholder_destination_screen.dart';
import '../dashboard_controller.dart';

class ConsumerHomeController extends GetxController {
  void _selectDashboardTab(int index) {
    if (Get.isRegistered<ConsumerDashboardController>()) {
      Get.find<ConsumerDashboardController>().changeTab(index);
    }
  }

  void _openPlaceholder({
    required String title,
    required IconData icon,
    required String heading,
    required String description,
  }) {
    Get.to(
      () => ConsumerPlaceholderDestinationScreen(
        title: title,
        icon: icon,
        heading: heading,
        description: description,
      ),
    );
  }

  void onNotificationTap() => _openPlaceholder(
        title: 'Notifications',
        icon: Icons.notifications_outlined,
        heading: 'Notifications',
        description:
            'Delivery alerts, subscription updates, and wallet reminders will appear here.',
      );

  void onAddressTap() {
    Get.toNamed(AppRoutes.consumerDeliveryAddress);
  }

  void onViewDeliveryDetailsTap() {
    Get.toNamed(
      AppRoutes.consumerDeliveryDetails,
      arguments: DeliveryPresentationItem.upcomingPlaceholder,
    );
  }

  void onManageSubscriptionTap() {
    Get.toNamed(AppRoutes.consumerSubscriptions);
  }

  void onRechargeWalletTap() {
    Get.toNamed(AppRoutes.consumerRechargeWallet);
  }

  void onViewTransactionsTap() => _selectDashboardTab(3);

  void onViewAllOffersTap() {
    Get.toNamed(AppRoutes.consumerOffersRewards);
  }

  void onBrowseProductsTap() => _selectDashboardTab(1);

  void onDeliveryCalendarTap() => _selectDashboardTab(2);

  void onDeliveryInstructionsTap() {
    Get.toNamed(AppRoutes.consumerDeliveryInstructions);
  }
}
