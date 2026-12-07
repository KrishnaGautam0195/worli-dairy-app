import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/delivery_presentation_item.dart';
import 'consumer_dashboard_widgets.dart';

class DeliveryStatusBadge extends StatelessWidget {
  final DeliveryStatus status;

  const DeliveryStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final color = status.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: 0.35),
          style: BorderStyle.solid,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 14, color: color),
          const SizedBox(width: 5),
          BaseText(
            value: status.label,
            showTranslation: false,
            style: semiBoldTextStyle(fontSize: fontSize11, color: color),
          ),
        ],
      ),
    );
  }
}

class DeliveryPresentationCard extends StatelessWidget {
  final DeliveryPresentationItem item;
  final VoidCallback onViewDetails;

  const DeliveryPresentationCard({
    super.key,
    required this.item,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              BaseText(
                value: item.dateLabel,
                showTranslation: false,
                style: boldTextStyle(
                  fontSize: fontSize15,
                  color: AppColors.textPrimary,
                ),
              ),
              DeliveryStatusBadge(status: item.status),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 15,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              BaseText(
                value: item.timeWindow,
                showTranslation: false,
                style: mediumTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(
                    Icons.local_drink_outlined,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BaseText(
                        value: item.productName,
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      BaseText(
                        value: '${item.quantityLabel}  •  ${item.unit}',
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
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: OutlinedButton.icon(
              key: Key('delivery_view_details_${item.id}'),
              onPressed: onViewDetails,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.visibility_outlined, size: 17),
              label: BaseText(
                value: 'View Details',
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DeliveryMonthlyCalendar extends StatelessWidget {
  final DateTime visibleMonth;
  final DateTime selectedDate;
  final Map<int, DeliveryStatus> sampleDayStatuses;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onSelectDate;

  const DeliveryMonthlyCalendar({
    super.key,
    required this.visibleMonth,
    required this.selectedDate,
    required this.sampleDayStatuses,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onSelectDate,
  });

  static const List<String> _weekdays = [
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(visibleMonth.year, visibleMonth.month, 1);
    final daysInMonth =
        DateTime(visibleMonth.year, visibleMonth.month + 1, 0).day;
    final leadingEmpty = firstDay.weekday % 7; // Sunday = 0
    final totalCells = leadingEmpty + daysInMonth;
    final rowCount = (totalCells / 7).ceil();

    return ConsumerDashboardCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                key: const Key('calendar_prev_month'),
                onPressed: onPreviousMonth,
                icon: const Icon(
                  Icons.chevron_left_rounded,
                  color: AppColors.textPrimary,
                ),
              ),
              Expanded(
                child: BaseText(
                  value: DateFormat('MMMM yyyy').format(visibleMonth),
                  showTranslation: false,
                  textAlign: TextAlign.center,
                  style: boldTextStyle(
                    fontSize: fontSize16,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                key: const Key('calendar_next_month'),
                onPressed: onNextMonth,
                icon: const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: _weekdays
                .map(
                  (day) => Expanded(
                    child: Center(
                      child: BaseText(
                        value: day,
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          ...List.generate(rowCount, (row) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: List.generate(7, (col) {
                  final cellIndex = row * 7 + col;
                  final dayNumber = cellIndex - leadingEmpty + 1;
                  if (dayNumber < 1 || dayNumber > daysInMonth) {
                    return const Expanded(child: SizedBox(height: 44));
                  }

                  final cellDate = DateTime(
                    visibleMonth.year,
                    visibleMonth.month,
                    dayNumber,
                  );
                  final isSelected =
                      DateUtils.isSameDay(cellDate, selectedDate);
                  final status = sampleDayStatuses[dayNumber];

                  return Expanded(
                    child: InkWell(
                      key: Key('calendar_day_$dayNumber'),
                      onTap: () => onSelectDate(cellDate),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        height: 44,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : status == DeliveryStatus.skipped
                                  ? AppColors.background
                                  : AppColors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : status != null
                                    ? status.color.withValues(alpha: 0.45)
                                    : AppColors.border,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            BaseText(
                              value: '$dayNumber',
                              showTranslation: false,
                              style: semiBoldTextStyle(
                                fontSize: fontSize13,
                                color: isSelected
                                    ? AppColors.surface
                                    : AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            if (status != null)
                              _buildStatusIndicator(status, isSelected)
                            else
                              const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            );
          }),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: const [
              _CalendarLegendItem(
                label: 'Delivered',
                status: DeliveryStatus.delivered,
              ),
              _CalendarLegendItem(
                label: 'Skipped',
                status: DeliveryStatus.skipped,
              ),
              _CalendarLegendItem(
                label: 'Not Delivered',
                status: DeliveryStatus.notDelivered,
              ),
              _CalendarLegendItem(
                label: 'Upcoming',
                status: DeliveryStatus.upcoming,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator(DeliveryStatus status, bool isSelected) {
    final indicatorColor = isSelected ? AppColors.surface : status.color;

    // Skipped uses a horizontal dash/ring marker so it is visually distinct
    // from Not Delivered (cross/filled error marker) and Delivered (solid dot).
    if (status == DeliveryStatus.skipped) {
      return Container(
        width: 10,
        height: 4,
        decoration: BoxDecoration(
          color: indicatorColor,
          borderRadius: BorderRadius.circular(2),
        ),
      );
    }

    if (status == DeliveryStatus.notDelivered) {
      return Icon(
        Icons.close_rounded,
        size: 10,
        color: indicatorColor,
      );
    }

    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        color: indicatorColor,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _CalendarLegendItem extends StatelessWidget {
  final String label;
  final DeliveryStatus status;

  const _CalendarLegendItem({
    required this.label,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (status == DeliveryStatus.skipped)
          Container(
            width: 12,
            height: 4,
            decoration: BoxDecoration(
              color: status.color,
              borderRadius: BorderRadius.circular(2),
            ),
          )
        else if (status == DeliveryStatus.notDelivered)
          Icon(Icons.close_rounded, size: 13, color: status.color)
        else
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: status.color,
              shape: BoxShape.circle,
            ),
          ),
        const SizedBox(width: 6),
        BaseText(
          value: label,
          showTranslation: false,
          style: mediumTextStyle(
            fontSize: fontSize12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
