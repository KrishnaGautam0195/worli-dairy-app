import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_fields.dart';
import '../../../../core/widgets/base_text.dart';
import '../widgets/consumer_dashboard_widgets.dart';
import '../widgets/subscription_ui_widgets.dart';
import 'support_controller.dart';

class ConsumerSupportScreen extends BaseView<ConsumerSupportController> {
  ConsumerSupportScreen({super.key});

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  PreferredSizeWidget? appBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.surface,
      elevation: 0,
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
      title: BaseText(
        value: 'Complaints & Support',
        showTranslation: false,
        style: boldTextStyle(
          fontSize: fontSize18,
          color: AppColors.textPrimary,
        ),
      ),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1, color: AppColors.border),
      ),
    );
  }

  @override
  Widget body(BuildContext context) {
    return SafeArea(
      child: Obx(() {
        if (controller.isSubmitted.value) {
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SubscriptionConfirmationCard(
                  title: 'Complaint Preview Submitted',
                  message:
                      'Category: ${controller.selectedCategory.value}. Support ticket submission and photo upload will connect to the backend in the next phase.',
                  onDone: controller.resetConfirmation,
                ),
              ),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildRaiseComplaintCard(),
                  const SizedBox(height: 16),
                  _buildRecentComplaintsEmptyCard(),
                  const SizedBox(height: 16),
                  _buildFaqCard(),
                  const SizedBox(height: 16),
                  _buildContactPlaceholderCard(),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildRaiseComplaintCard() {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText(
            value: 'Raise a Complaint',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize17,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          BaseText(
            value: 'Select a category and describe the delivery issue.',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          BaseText(
            value: 'Complaint Category',
            showTranslation: false,
            style: semiBoldTextStyle(
              fontSize: fontSize13,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ConsumerSupportController.complaintCategories.map((cat) {
              final isSelected = controller.selectedCategory.value == cat;
              return InkWell(
                key: Key('complaint_cat_$cat'),
                onTap: () => controller.selectCategory(cat),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: BaseText(
                    value: cat,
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
          ViewForTextField(
            fieldLabel: 'Order / Delivery Reference (Placeholder)',
            child: AppTextField(
              key: const Key('complaint_reference_field'),
              controller: controller.referenceController,
              hintText: 'Delivery reference placeholder (optional)',
              textLengthLimit: 40,
              filled: true,
              fillColor: AppColors.inputBackground,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
            ),
          ),
          const SizedBox(height: 14),
          ViewForTextField(
            fieldLabel: 'Description',
            child: AppTextField(
              key: const Key('complaint_description_field'),
              controller: controller.descriptionController,
              hintText: 'Describe the issue with your product or delivery...',
              maxLines: 3,
              textLengthLimit: 300,
              textInputAction: TextInputAction.done,
              filled: true,
              fillColor: AppColors.inputBackground,
              contentPadding: const EdgeInsets.all(14),
              validateText: controller.descriptionError.value,
              isShowError: controller.descriptionError.value.isNotEmpty,
              onChanged: controller.onDescriptionChanged,
            ),
          ),
          const SizedBox(height: 14),
          InkWell(
            key: const Key('complaint_attach_photo_button'),
            onTap: controller.togglePhotoPlaceholder,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: controller.hasPhotoPlaceholder.value
                      ? AppColors.primary
                      : AppColors.border,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    controller.hasPhotoPlaceholder.value
                        ? Icons.check_circle_outline_rounded
                        : Icons.add_a_photo_outlined,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: BaseText(
                      value: controller.hasPhotoPlaceholder.value
                          ? 'Photo attachment placeholder selected'
                          : 'Add Photo (Optional image attachment placeholder)',
                      showTranslation: false,
                      style: mediumTextStyle(
                        fontSize: fontSize13,
                        color: controller.hasPhotoPlaceholder.value
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppButton(
            key: const Key('complaint_submit_button'),
            text: 'Submit Complaint',
            width: double.infinity,
            height: 46,
            borderRadius: 12,
            backgroundColor: AppColors.primary,
            textColor: AppColors.surface,
            onPressed: controller.submitComplaint,
          ),
        ],
      ),
    );
  }

  Widget _buildRecentComplaintsEmptyCard() {
    return ConsumerDashboardCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.inbox_outlined,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: 'Recent Support Tickets',
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                BaseText(
                  value: 'No previous complaints (empty state placeholder).',
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqCard() {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText(
            value: 'Frequently Asked Questions',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          ...List.generate(ConsumerSupportController.faqs.length, (index) {
            final faq = ConsumerSupportController.faqs[index];
            final isExpanded = controller.expandedFaqIndex.value == index;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: InkWell(
                key: Key('support_faq_$index'),
                onTap: () => controller.toggleFaq(index),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: BaseText(
                              value: faq['q']!,
                              showTranslation: false,
                              style: semiBoldTextStyle(
                                fontSize: fontSize13,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Icon(
                            isExpanded
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                      if (isExpanded) ...[
                        const SizedBox(height: 8),
                        BaseText(
                          value: faq['a']!,
                          showTranslation: false,
                          style: regularTextStyle(
                            fontSize: fontSize12,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildContactPlaceholderCard() {
    return ConsumerDashboardCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.headset_mic_outlined,
            size: 20,
            color: AppColors.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: 'Contact Support',
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                BaseText(
                  value:
                      'Support helpline and email contact details placeholder will appear here once configured.',
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
