import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/rider_models.dart';

/// Photo proof card with real Camera/Gallery capture, memory preview, and error/retry support.
class RiderPhotoProofCard extends StatelessWidget {
  const RiderPhotoProofCard({
    super.key,
    required this.isSelected,
    required this.photoProof,
    required this.uploadedPath,
    required this.isBusy,
    required this.onSelectMethod,
    required this.onTakePhoto,
    required this.onChooseGallery,
    required this.onRemovePhoto,
  });

  final bool isSelected;
  final RiderPickedPhotoProof? photoProof;
  final String? uploadedPath;
  final bool isBusy;
  final VoidCallback onSelectMethod;
  final VoidCallback onTakePhoto;
  final VoidCallback onChooseGallery;
  final VoidCallback onRemovePhoto;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoProof != null;

    return Container(
      key: const Key('proof_method_photo_card'),
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.border,
          width: isSelected ? 1.8 : 1.1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onSelectMethod,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Row(
                children: [
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: BaseText(
                      value: '1. Delivery Photo Proof',
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  if (isSelected) const _SelectedMethodPill(),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: hasPhoto
                        ? AppColors.delivered.withValues(alpha: 0.08)
                        : AppColors.background,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: hasPhoto
                          ? AppColors.delivered.withValues(alpha: 0.4)
                          : AppColors.border,
                    ),
                  ),
                  child: hasPhoto
                      ? Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SizedBox(
                                width: double.infinity,
                                height: 160,
                                child: Image.memory(
                                  photoProof!.bytes,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    color: AppColors.accent.withValues(
                                      alpha: 0.25,
                                    ),
                                    alignment: Alignment.center,
                                    child: BaseText(
                                      value:
                                          '${photoProof!.sourceLabel} (${photoProof!.fileName})',
                                      showTranslation: false,
                                      style: boldTextStyle(
                                        fontSize: fontSize13,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            BaseText(
                              value: uploadedPath != null
                                  ? 'Uploaded to Storage: $uploadedPath'
                                  : '${photoProof!.sourceLabel} • Ready to upload to bucket delivery-proof',
                              showTranslation: false,
                              style: semiBoldTextStyle(
                                fontSize: fontSize12,
                                color: AppColors.delivered,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    key: const Key(
                                      'proof_replace_photo_button',
                                    ),
                                    onPressed: isBusy ? null : onTakePhoto,
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.primary,
                                      side: const BorderSide(
                                        color: AppColors.primary,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.sync_rounded,
                                      size: 16,
                                    ),
                                    label: Text(
                                      'Retake',
                                      style: semiBoldTextStyle(
                                        fontSize: fontSize12,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    key: const Key('proof_remove_photo_button'),
                                    onPressed: isBusy ? null : onRemovePhoto,
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.error,
                                      side: const BorderSide(
                                        color: AppColors.error,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 16,
                                    ),
                                    label: Text(
                                      'Remove',
                                      style: semiBoldTextStyle(
                                        fontSize: fontSize12,
                                        color: AppColors.error,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            const Icon(
                              Icons.add_a_photo_outlined,
                              size: 30,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(height: 6),
                            BaseText(
                              value: 'No delivery photo attached yet',
                              showTranslation: false,
                              style: semiBoldTextStyle(
                                fontSize: fontSize13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 44,
                  child: ElevatedButton.icon(
                    key: const Key('proof_take_photo_button'),
                    onPressed: isBusy ? null : onTakePhoto,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.surface,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.camera_alt_outlined, size: 18),
                    label: Text(
                      'Take Photo',
                      style: semiBoldTextStyle(
                        fontSize: fontSize14,
                        color: AppColors.surface,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 44,
                  child: OutlinedButton.icon(
                    key: const Key('proof_gallery_button'),
                    onPressed: isBusy ? null : onChooseGallery,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.photo_library_outlined, size: 18),
                    label: Text(
                      'Choose from Gallery',
                      style: semiBoldTextStyle(
                        fontSize: fontSize14,
                        color: AppColors.primary,
                      ),
                    ),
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

/// Real device Timestamp & GPS proof card (accepted by backend as alternative to photo).
class RiderTimestampGpsProofCard extends StatelessWidget {
  const RiderTimestampGpsProofCard({
    super.key,
    required this.isSelected,
    required this.gpsProof,
    required this.isBusy,
    required this.onSelectMethod,
    required this.onCaptureLocation,
  });

  final bool isSelected;
  final RiderCapturedGpsProof? gpsProof;
  final bool isBusy;
  final VoidCallback onSelectMethod;
  final VoidCallback onCaptureLocation;

  @override
  Widget build(BuildContext context) {
    final isCaptured = gpsProof != null;

    return Container(
      key: const Key('proof_method_gps_card'),
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.border,
          width: isSelected ? 1.8 : 1.1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onSelectMethod,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Row(
                children: [
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: BaseText(
                      value: '2. Timestamp & GPS Location',
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  if (isSelected) const _SelectedMethodPill(),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isCaptured
                        ? AppColors.delivered.withValues(alpha: 0.08)
                        : AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isCaptured
                          ? AppColors.delivered.withValues(alpha: 0.4)
                          : AppColors.border,
                    ),
                  ),
                  child: Column(
                    children: [
                      _GpsDetailRow(
                        label: 'Location capture status',
                        value: isCaptured
                            ? 'GPS Coordinates Captured'
                            : 'Not captured yet',
                        valueColor: isCaptured
                            ? AppColors.delivered
                            : AppColors.pending,
                      ),
                      const Divider(height: 14, color: AppColors.border),
                      _GpsDetailRow(
                        label: 'Device Capture Time (IST)',
                        value: isCaptured
                            ? RiderIstTimeUtils.formatIstDateTime(
                                gpsProof!.capturedAtUtc,
                              )
                            : 'Pending capture',
                      ),
                      const Divider(height: 14, color: AppColors.border),
                      _GpsDetailRow(
                        label: 'Latitude',
                        value: isCaptured
                            ? gpsProof!.latitude.toStringAsFixed(6)
                            : '—',
                      ),
                      const Divider(height: 14, color: AppColors.border),
                      _GpsDetailRow(
                        label: 'Longitude',
                        value: isCaptured
                            ? gpsProof!.longitude.toStringAsFixed(6)
                            : '—',
                      ),
                      const Divider(height: 14, color: AppColors.border),
                      _GpsDetailRow(
                        label: 'Accuracy',
                        value: gpsProof?.accuracyMeters != null
                            ? '± ${gpsProof!.accuracyMeters!.toStringAsFixed(1)} m'
                            : '—',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 44,
                  child: ElevatedButton.icon(
                    key: const Key('proof_capture_location_button'),
                    onPressed: isBusy ? null : onCaptureLocation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.surface,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.my_location_rounded, size: 18),
                    label: Text(
                      isCaptured
                          ? 'Re-capture GPS Location'
                          : 'Capture GPS Location',
                      style: semiBoldTextStyle(
                        fontSize: fontSize14,
                        color: AppColors.surface,
                      ),
                    ),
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

class _GpsDetailRow extends StatelessWidget {
  const _GpsDetailRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: BaseText(
            value: label,
            showTranslation: false,
            style: mediumTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: BaseText(
            value: value,
            showTranslation: false,
            textAlign: TextAlign.end,
            style: boldTextStyle(
              fontSize: fontSize12,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _SelectedMethodPill extends StatelessWidget {
  const _SelectedMethodPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(999),
      ),
      child: BaseText(
        value: 'Selected',
        showTranslation: false,
        style: boldTextStyle(
          fontSize: fontSize11,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

/// Pre-submission summary & backend confirmation/queued outcome card.
class RiderProofSummaryCard extends StatelessWidget {
  const RiderProofSummaryCard({
    super.key,
    required this.selectedMethod,
    required this.isReadyToSubmit,
    required this.isServerConfirmed,
    required this.isQueuedOffline,
    required this.attachmentSummary,
    this.confirmedTimeDisplay,
  });

  final RiderProofCaptureMethod? selectedMethod;
  final bool isReadyToSubmit;
  final bool isServerConfirmed;
  final bool isQueuedOffline;
  final String attachmentSummary;
  final String? confirmedTimeDisplay;

  @override
  Widget build(BuildContext context) {
    final borderColor = isServerConfirmed
        ? AppColors.delivered
        : (isQueuedOffline ? AppColors.pending : AppColors.border);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isServerConfirmed
            ? AppColors.delivered.withValues(alpha: 0.1)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor,
          width: isServerConfirmed || isQueuedOffline ? 1.4 : 1.1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isServerConfirmed
                    ? Icons.verified_rounded
                    : (isQueuedOffline
                          ? Icons.schedule_rounded
                          : Icons.assignment_turned_in_outlined),
                color: isServerConfirmed
                    ? AppColors.delivered
                    : (isQueuedOffline ? AppColors.pending : AppColors.primary),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: BaseText(
                  value: isServerConfirmed
                      ? 'Delivered & Verified by Backend'
                      : (isQueuedOffline
                            ? 'Queued Offline — Not Yet Confirmed'
                            : 'Proof Summary Before Submission'),
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize15,
                    color: isServerConfirmed
                        ? AppColors.delivered
                        : AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _GpsDetailRow(
            label: 'Selected proof method',
            value: selectedMethod?.label ?? 'None selected',
          ),
          const SizedBox(height: 6),
          _GpsDetailRow(label: 'Attached proof', value: attachmentSummary),
          if (confirmedTimeDisplay != null) ...[
            const SizedBox(height: 6),
            _GpsDetailRow(
              label: 'Server timestamp',
              value: confirmedTimeDisplay!,
            ),
          ],
          if (!isReadyToSubmit && !isServerConfirmed && !isQueuedOffline) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.pending.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: BaseText(
                value: 'Select Photo Proof or Timestamp + GPS Proof before confirming delivery.',
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
