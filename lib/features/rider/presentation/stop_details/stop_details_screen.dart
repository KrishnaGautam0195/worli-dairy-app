import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/rider_stop_details_presentation_data.dart';
import '../widgets/rider_stop_details_widgets.dart';
import 'stop_details_controller.dart';

class RiderStopDetailsScreen extends BaseView<RiderStopDetailsController> {
  RiderStopDetailsScreen({super.key});

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  PreferredSizeWidget? appBar() => AppBar(
    backgroundColor: AppColors.background,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    leading: IconButton(
      key: const Key('stop_details_appbar_back'),
      tooltip: "Back to Today's Route",
      onPressed: controller.backToTodaysRoute,
      icon: const Icon(
        Icons.arrow_back_rounded,
        color: AppColors.textPrimary,
      ),
    ),
    title: BaseText(
      value: 'Stop Details',
      showTranslation: false,
      style: boldTextStyle(
        fontSize: fontSize22,
        color: AppColors.textPrimary,
      ),
    ),
  );

  @override
  Widget body(BuildContext context) {
    return SafeArea(
      top: false,
      child: Obx(() {
        final mode = controller.viewMode.value;
        final details = controller.activeDetails;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: RiderStopDetailsViewMode.values.map((itemMode) {
                      final isSelected = itemMode == mode;
                      return InkWell(
                        key: Key('stop_details_mode_${itemMode.name}'),
                        onTap: () => controller.setViewMode(itemMode),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                          ),
                          child: BaseText(
                            value: itemMode.label,
                            showTranslation: false,
                            style: semiBoldTextStyle(
                              fontSize: fontSize12,
                              color: isSelected
                                  ? AppColors.surface
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  RiderStopCustomerCard(details: details),
                  const SizedBox(height: 12),
                  RiderStopInstructionsCard(
                    instruction: details.deliveryInstruction,
                  ),
                  const SizedBox(height: 12),
                  RiderStopProductsCard(products: details.products),
                  const SizedBox(height: 12),
                  RiderStopDeliveryInfoCard(details: details),
                  const SizedBox(height: 18),
                  AppButton(
                    key: const Key('stop_details_delivery_actions_button'),
                    text: 'Delivery Actions',
                    width: double.infinity,
                    height: 48,
                    borderRadius: 12,
                    trailingIcon: const Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                      color: AppColors.surface,
                    ),
                    onPressed: controller.openDeliveryActions,
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 46,
                    child: OutlinedButton.icon(
                      key: const Key('stop_details_open_maps_button'),
                      onPressed: controller.openInMaps,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.map_outlined, size: 18),
                      label: Text(
                        'Open in Maps',
                        style: semiBoldTextStyle(
                          fontSize: fontSize14,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 46,
                    child: OutlinedButton.icon(
                      key: const Key('stop_details_back_button'),
                      onPressed: controller.backToTodaysRoute,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        backgroundColor: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: Text(
                        "Back to Today's Route",
                        style: semiBoldTextStyle(
                          fontSize: fontSize14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
