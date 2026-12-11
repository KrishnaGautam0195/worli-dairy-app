import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/rider_models.dart';

/// Top summary card showing backend route date, identity, completion ratio, and live stop counts.
class RiderRouteProgressCard extends StatelessWidget {
  const RiderRouteProgressCard({super.key, required this.snapshot});

  final RiderRouteSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final route = snapshot.route;
    final dateLabel =
        route?.displayDate ??
        RiderIstTimeUtils.formatDisplayDate(RiderIstTimeUtils.todayIst());
    final riderName = snapshot.profile?.fullName ?? 'Rider Shift';
    final code = snapshot.profile?.employeeCode;
    final subtitle = code != null && code.trim().isNotEmpty
        ? '$riderName • $code'
        : riderName;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.16),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: BaseText(
                  value: dateLabel,
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: BaseText(
                  value: subtitle,
                  showTranslation: false,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: semiBoldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.surface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: BaseText(
                  value: route != null
                      ? 'Today\'s Route Progress (${route.status.toUpperCase()})'
                      : 'No Route Assigned',
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize15,
                    color: AppColors.surface,
                  ),
                ),
              ),
              BaseText(
                value: '${(snapshot.completionRatio * 100).round()}%',
                showTranslation: false,
                style: boldTextStyle(
                  fontSize: fontSize14,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: snapshot.completionRatio,
              minHeight: 8,
              backgroundColor: const Color(0xFF286950),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
            ),
          ),
          const SizedBox(height: 8),
          BaseText(
            value:
                'Server delivery lockout: ${snapshot.settings.lockoutDisplay}',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize11,
              color: AppColors.surface.withValues(alpha: 0.88),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _RouteStatTile(
                  label: 'Total Stops',
                  value: '${snapshot.totalStops}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RouteStatTile(
                  label: 'Delivered',
                  value: '${snapshot.deliveredStops}',
                  valueColor: AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _RouteStatTile(
                  label: 'Pending',
                  value: '${snapshot.pendingStops}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RouteStatTile(
                  label: 'Not Delivered',
                  value: '${snapshot.notDeliveredStops}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RouteStatTile extends StatelessWidget {
  const _RouteStatTile({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surface.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: label,
            showTranslation: false,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: regularTextStyle(
              fontSize: fontSize11,
              color: AppColors.surface.withValues(alpha: 0.88),
            ),
          ),
          const SizedBox(height: 2),
          BaseText(
            value: value,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize18,
              color: valueColor ?? AppColors.surface,
            ),
          ),
        ],
      ),
    );
  }
}

/// High-contrast status badge for each delivery stop.
class RiderStopStatusBadge extends StatelessWidget {
  const RiderStopStatusBadge({super.key, required this.status});

  final RiderStopFulfillmentStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: status.color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 15, color: status.color),
          const SizedBox(width: 5),
          BaseText(
            value: status.label,
            showTranslation: false,
            style: boldTextStyle(fontSize: fontSize12, color: status.color),
          ),
        ],
      ),
    );
  }
}

/// Ordered delivery stop card populated strictly from backend `RiderRouteStop` data.
class RiderStopCard extends StatelessWidget {
  const RiderStopCard({
    super.key,
    required this.stop,
    this.localQueuedEvent,
    required this.onViewDetails,
    required this.onOpenMaps,
  });

  final RiderRouteStop stop;
  final RiderLocalQueuedEvent? localQueuedEvent;
  final VoidCallback onViewDetails;
  final VoidCallback onOpenMaps;

  @override
  Widget build(BuildContext context) {
    final status = stop.fulfillmentStatus;
    final rec = stop.deliveryRecord;

    return Container(
      key: Key('rider_stop_card_${stop.stopId}'),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: BaseText(
                  value: 'Stop #${stop.sequenceNo}',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.surface,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: RiderStopStatusBadge(status: status),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: BaseText(
              value: stop.paymentStatus.label,
              showTranslation: false,
              style: mediumTextStyle(
                fontSize: fontSize11,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          if (localQueuedEvent != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: localQueuedEvent!.syncStatus.color.withValues(
                  alpha: 0.1,
                ),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: localQueuedEvent!.syncStatus.color.withValues(
                    alpha: 0.35,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    localQueuedEvent!.syncStatus.icon,
                    size: 15,
                    color: localQueuedEvent!.syncStatus.color,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: BaseText(
                      value:
                          'Offline Queue: ${localQueuedEvent!.syncStatus.label}'
                          '${localQueuedEvent!.serverDecisionReason != null ? ' — ${localQueuedEvent!.serverDecisionReason}' : ''}',
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize11,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          BaseText(
            value: stop.customerName,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          if (stop.customerPhone != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.phone_outlined,
                  size: 15,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                BaseText(
                  value: stop.customerPhone!,
                  showTranslation: false,
                  style: mediumTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: BaseText(
                  value: stop.formattedAddress,
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize14,
                    color: AppColors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: 'Ordered Product',
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: BaseText(
                        value: stop.productName.isNotEmpty
                            ? stop.productName
                            : 'Dairy Order',
                        showTranslation: false,
                        style: mediumTextStyle(
                          fontSize: fontSize14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    BaseText(
                      value: stop.quantityAndUnitLabel,
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (stop.deliveryInstructions != null &&
              stop.deliveryInstructions!.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.7),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: BaseText(
                      value: stop.deliveryInstructions!,
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (rec != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: status.color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: status.color.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (rec.recordedAt != null)
                    BaseText(
                      value: 'Recorded: ${rec.recordedTimeDisplay}',
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize12,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  if (rec.failureReason != null &&
                      rec.failureReason!.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: BaseText(
                        value:
                            'Reason: ${RiderFailureReason.formatForDisplay(rec.failureReason)}',
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.notDelivered,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: OutlinedButton.icon(
                    key: Key('stop_open_maps_${stop.stopId}'),
                    onPressed: onOpenMaps,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(
                        color: AppColors.primary,
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.directions_outlined, size: 18),
                    label: BaseText(
                      value: 'Open in Maps',
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  key: Key('stop_view_details_${stop.stopId}'),
                  text: 'View Details',
                  height: 46,
                  borderRadius: 12,
                  onPressed: onViewDetails,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Empty-state card for unassigned routes or zero-stop routes.
class RiderRouteMessageStateCard extends StatelessWidget {
  const RiderRouteMessageStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.badgeText,
  });

  final IconData icon;
  final String title;
  final String description;
  final String badgeText;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 28, color: AppColors.primary),
          ),
          const SizedBox(height: 14),
          BaseText(
            value: title,
            showTranslation: false,
            textAlign: TextAlign.center,
            style: boldTextStyle(
              fontSize: fontSize17,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          BaseText(
            value: description,
            showTranslation: false,
            textAlign: TextAlign.center,
            style: regularTextStyle(
              fontSize: fontSize14,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.border),
            ),
            child: BaseText(
              value: badgeText,
              showTranslation: false,
              style: semiBoldTextStyle(
                fontSize: fontSize12,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Error-state card with retry button used across Rider screens.
class RiderErrorStateCard extends StatelessWidget {
  const RiderErrorStateCard({
    super.key,
    required this.message,
    required this.onRetry,
    this.title = 'Unable to Load Data',
  });

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.notDelivered.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.notDelivered.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              color: AppColors.notDelivered,
              size: 28,
            ),
          ),
          const SizedBox(height: 12),
          BaseText(
            value: title,
            showTranslation: false,
            textAlign: TextAlign.center,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          BaseText(
            value: message,
            showTranslation: false,
            textAlign: TextAlign.center,
            style: regularTextStyle(
              fontSize: fontSize13,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          AppButton(
            text: 'Retry',
            height: 44,
            borderRadius: 12,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}

/// Shimmer loading skeleton for Today's Route.
class RiderRouteLoadingPlaceholder extends StatelessWidget {
  const RiderRouteLoadingPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppShimmer(height: 168, width: double.infinity, borderRadius: 18),
        const SizedBox(height: 16),
        ...List.generate(
          2,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppShimmer(height: 24, width: 110, borderRadius: 8),
                  SizedBox(height: 12),
                  AppShimmer(height: 18, width: 180, borderRadius: 8),
                  SizedBox(height: 8),
                  AppShimmer(
                    height: 36,
                    width: double.infinity,
                    borderRadius: 8,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
