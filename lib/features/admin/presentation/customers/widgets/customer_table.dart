import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_customer_model.dart';
import 'customer_status_badge.dart';

/// Structured desktop data table displaying customer records and actions.
class CustomerTable extends StatelessWidget {
  const CustomerTable({
    super.key,
    required this.customers,
    required this.onViewDetails,
    required this.onViewSubscriptions,
    required this.onViewWallet,
    required this.onToggleStatus,
  });

  final List<AdminCustomerModel> customers;
  final ValueChanged<AdminCustomerModel> onViewDetails;
  final ValueChanged<AdminCustomerModel> onViewSubscriptions;
  final ValueChanged<AdminCustomerModel> onViewWallet;
  final ValueChanged<AdminCustomerModel> onToggleStatus;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tableWidth = constraints.maxWidth < 1040
              ? 1040.0
              : constraints.maxWidth;

          return ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: tableWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTableHeader(),
                    const Divider(height: 1, color: AppColors.border),
                    ...customers.asMap().entries.map((entry) {
                      final index = entry.key;
                      final customer = entry.value;
                      return _buildRow(
                        customer: customer,
                        isLast: index == customers.length - 1,
                      );
                    }),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          SizedBox(width: 122, child: _headerText('Customer ID')),
          Expanded(flex: 3, child: _headerText('Customer')),
          SizedBox(width: 136, child: _headerText('Phone')),
          Expanded(flex: 3, child: _headerText('Area / Address')),
          SizedBox(width: 92, child: _headerText('Active Subs')),
          SizedBox(width: 102, child: _headerText('Wallet')),
          SizedBox(width: 104, child: _headerText('Status')),
          SizedBox(width: 104, child: _headerText('Joined')),
          SizedBox(width: 188, child: _headerText('Actions', alignEnd: true)),
        ],
      ),
    );
  }

  Widget _headerText(String label, {bool alignEnd = false}) {
    return BaseText(
      value: label,
      showTranslation: false,
      textAlign: alignEnd ? TextAlign.right : TextAlign.left,
      style: boldTextStyle(
        fontSize: fontSize12,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _buildRow({
    required AdminCustomerModel customer,
    required bool isLast,
  }) {
    final isActive = customer.status == AdminCustomerStatus.active;

    return InkWell(
      key: Key('admin_customer_row_${customer.id}'),
      onTap: () => onViewDetails(customer),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 122,
              child: BaseText(
                value: customer.id,
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.primary,
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BaseText(
                      value: customer.name,
                      showTranslation: false,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: boldTextStyle(
                        fontSize: fontSize14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (customer.email != null) ...[
                      const SizedBox(height: 2),
                      BaseText(
                        value: customer.email!,
                        showTranslation: false,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: regularTextStyle(
                          fontSize: fontSize11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 136,
              child: BaseText(
                value: customer.maskedPhone,
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BaseText(
                      value: customer.area,
                      showTranslation: false,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: mediumTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    BaseText(
                      value: customer.address,
                      showTranslation: false,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: regularTextStyle(
                        fontSize: fontSize11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 92,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: customer.activeSubscriptionCount > 0
                        ? AppColors.primary.withValues(alpha: 0.1)
                        : AppColors.background,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: customer.activeSubscriptionCount > 0
                          ? AppColors.primary.withValues(alpha: 0.25)
                          : AppColors.border,
                    ),
                  ),
                  child: BaseText(
                    value: '${customer.activeSubscriptionCount} active',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize11,
                      color: customer.activeSubscriptionCount > 0
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 102,
              child: BaseText(
                value: customer.formattedBalance,
                showTranslation: false,
                style: boldTextStyle(
                  fontSize: fontSize14,
                  color: customer.walletBalanceInr < 100
                      ? AppColors.error
                      : AppColors.primary,
                ),
              ),
            ),
            SizedBox(
              width: 104,
              child: Align(
                alignment: Alignment.centerLeft,
                child: CustomerStatusBadge(status: customer.status),
              ),
            ),
            SizedBox(
              width: 104,
              child: BaseText(
                value: customer.joinedDate,
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            SizedBox(
              width: 188,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    key: Key('admin_customer_view_details_${customer.id}'),
                    tooltip: 'View Details',
                    onPressed: () => onViewDetails(customer),
                    icon: const Icon(
                      Icons.person_search_outlined,
                      size: 19,
                      color: AppColors.primary,
                    ),
                  ),
                  IconButton(
                    key: Key('admin_customer_view_subs_${customer.id}'),
                    tooltip: 'View Subscriptions',
                    onPressed: () => onViewSubscriptions(customer),
                    icon: const Icon(
                      Icons.autorenew_rounded,
                      size: 19,
                      color: AppColors.info,
                    ),
                  ),
                  IconButton(
                    key: Key('admin_customer_view_wallet_${customer.id}'),
                    tooltip: 'View Wallet',
                    onPressed: () => onViewWallet(customer),
                    icon: const Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 19,
                      color: AppColors.reward,
                    ),
                  ),
                  Tooltip(
                    message: isActive
                        ? 'Deactivate customer'
                        : 'Activate customer',
                    child: Switch.adaptive(
                      key: Key('admin_customer_toggle_${customer.id}'),
                      value: isActive,
                      activeThumbColor: AppColors.surface,
                      activeTrackColor: AppColors.primary,
                      onChanged: (_) => onToggleStatus(customer),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
