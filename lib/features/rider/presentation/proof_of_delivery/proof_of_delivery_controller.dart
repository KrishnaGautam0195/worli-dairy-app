import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../data/rider_repository.dart';
import '../../models/rider_models.dart';
import '../../services/rider_connectivity_service.dart';
import '../../services/rider_device_capture_service.dart';
import '../../services/rider_offline_queue_service.dart';
import '../dashboard/dashboard_controller.dart';

class RiderProofOfDeliveryController extends GetxController {
  RiderProofOfDeliveryController({
    RiderRepository? repository,
    RiderConnectivityService? connectivityService,
    RiderDeviceCaptureService? captureService,
    RiderOfflineQueueService? offlineQueueService,
  }) : _injectedRepository = repository,
       _injectedConnectivity = connectivityService,
       _injectedCapture = captureService,
       _injectedQueue = offlineQueueService;

  final RiderRepository? _injectedRepository;
  final RiderConnectivityService? _injectedConnectivity;
  final RiderDeviceCaptureService? _injectedCapture;
  final RiderOfflineQueueService? _injectedQueue;

  RiderRepository get _repository =>
      _injectedRepository ?? RiderRepositoryResolver.resolve();
  RiderConnectivityService get _connectivity =>
      _injectedConnectivity ?? RiderConnectivityResolver.resolve();
  RiderDeviceCaptureService get _capture =>
      _injectedCapture ?? RiderDeviceCaptureResolver.resolve();
  RiderOfflineQueueService get _offlineQueue =>
      _injectedQueue ?? RiderOfflineQueueResolver.resolve();

  final Rxn<RiderRouteStop> stop = Rxn<RiderRouteStop>();
  final Rxn<RiderProofCaptureMethod> selectedMethod =
      Rxn<RiderProofCaptureMethod>();
  final Rxn<RiderPickedPhotoProof> photoProof = Rxn<RiderPickedPhotoProof>();
  final RxnString uploadedPhotoPath = RxnString();
  final Rxn<RiderCapturedGpsProof> gpsProof = Rxn<RiderCapturedGpsProof>();

  final RxBool isCapturing = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isServerConfirmed = false.obs;
  final RxBool isQueuedOffline = false.obs;
  final RxBool isLockoutRejected = false.obs;
  final RxnString confirmedTimeDisplay = RxnString();
  final RxnString errorMessage = RxnString();
  final RxnString statusMessage = RxnString();

  String? _stableRequestId;

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is RiderRouteStop) {
      stop.value = arg;
      if (arg.fulfillmentStatus == RiderStopFulfillmentStatus.delivered &&
          arg.deliveryRecord != null) {
        isServerConfirmed.value = true;
        confirmedTimeDisplay.value = arg.deliveryRecord!.recordedTimeDisplay;
      }
      if (arg.isMissedDeliveryWindow) {
        isLockoutRejected.value = true;
      }
    } else {
      errorMessage.value = 'No stop was selected.';
    }
  }

  bool get isBusy => isCapturing.value || isSubmitting.value;

  bool get isReadyToSubmit {
    if (stop.value == null || !stop.value!.isEligibleForDelivery) return false;
    if (isServerConfirmed.value ||
        isQueuedOffline.value ||
        isLockoutRejected.value) {
      return false;
    }
    final method = selectedMethod.value;
    if (method == RiderProofCaptureMethod.photo) {
      return photoProof.value != null;
    }
    if (method == RiderProofCaptureMethod.timestampGps) {
      return gpsProof.value != null;
    }
    return false;
  }

  String get attachmentSummary {
    final method = selectedMethod.value;
    if (method == null) return 'No proof selected';
    if (method == RiderProofCaptureMethod.photo) {
      final p = photoProof.value;
      if (p == null) return 'Photo not attached yet';
      return uploadedPhotoPath.value ?? '${p.sourceLabel} (${p.fileName})';
    }
    final gps = gpsProof.value;
    if (gps == null) return 'GPS location not captured yet';
    return '${gps.latitude.toStringAsFixed(5)}, ${gps.longitude.toStringAsFixed(5)}';
  }

  void selectMethod(RiderProofCaptureMethod method) {
    selectedMethod.value = method;
    errorMessage.value = null;
  }

  Future<void> capturePhoto({required bool fromCamera}) async {
    if (isBusy) return;
    isCapturing.value = true;
    errorMessage.value = null;
    try {
      final picked = await _capture.pickPhoto(fromCamera: fromCamera);
      if (picked != null) {
        photoProof.value = picked;
        uploadedPhotoPath.value = null;
        selectedMethod.value = RiderProofCaptureMethod.photo;
      }
    } on RiderCaptureException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unable to capture photo right now.';
    } finally {
      isCapturing.value = false;
    }
  }

  void removePhoto() {
    photoProof.value = null;
    uploadedPhotoPath.value = null;
    errorMessage.value = null;
  }

  Future<void> captureGpsLocation() async {
    if (isBusy) return;
    isCapturing.value = true;
    errorMessage.value = null;
    try {
      final captured = await _capture.captureGpsLocation();
      gpsProof.value = captured;
      selectedMethod.value = RiderProofCaptureMethod.timestampGps;
    } on RiderCaptureException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unable to capture GPS location right now.';
    } finally {
      isCapturing.value = false;
    }
  }

  void promptSubmitConfirmation() {
    final current = stop.value;
    if (!isReadyToSubmit || current == null || isBusy) return;
    final offlineMode = !_connectivity.isOnline.value;

    Get.dialog<void>(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: BaseText(
          value: offlineMode
              ? 'Queue Delivery Offline?'
              : 'Confirm Delivery & Proof',
          showTranslation: false,
          style: boldTextStyle(
            fontSize: fontSize18,
            color: AppColors.textPrimary,
          ),
        ),
        content: BaseText(
          value:
              'Stop #${current.sequenceNo} (${current.customerName})\n'
              'Proof: $attachmentSummary\n\n'
              '${offlineMode ? 'You are currently offline. This delivery and proof will be stored locally and uploaded for server verification once connected.' : 'Submit this delivery completion to the Worli Dairy backend? Consumer wallets are never debited during Rider delivery.'}',
          showTranslation: false,
          style: regularTextStyle(
            fontSize: fontSize14,
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            key: const Key('proof_confirm_cancel_button'),
            onPressed: () => Get.back<void>(),
            child: Text(
              'Cancel',
              style: semiBoldTextStyle(
                fontSize: fontSize14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            key: const Key('proof_confirm_submit_button'),
            onPressed: () {
              Get.back<void>();
              unawaited(submitDeliveredWithProof());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.delivered,
              foregroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              offlineMode ? 'Save to Offline Queue' : 'Confirm Delivered',
              style: semiBoldTextStyle(
                fontSize: fontSize14,
                color: AppColors.surface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> submitDeliveredWithProof() async {
    final current = stop.value;
    if (current == null || !isReadyToSubmit || isBusy) return;

    isSubmitting.value = true;
    errorMessage.value = null;
    statusMessage.value = null;
    isLockoutRejected.value = false;

    final method = selectedMethod.value;
    final pickedPhoto = method == RiderProofCaptureMethod.photo
        ? photoProof.value
        : null;
    final capturedGps = method == RiderProofCaptureMethod.timestampGps
        ? gpsProof.value
        : null;

    try {
      final online = await _connectivity.refreshStatus();
      if (!online) {
        await _queueOffline(
          current: current,
          photo: pickedPhoto,
          gps: capturedGps,
          reasonPrefix: 'You are offline.',
        );
        return;
      }

      _stableRequestId ??= RiderRequestIdGenerator.newUuidV4();

      // Upload proof photo to Storage bucket `delivery-proof` first if photo proof is selected.
      String? photoPath = uploadedPhotoPath.value;
      if (pickedPhoto != null &&
          (photoPath == null || photoPath.trim().isEmpty)) {
        photoPath = await _repository.uploadProofPhoto(
          stopId: current.stopId,
          clientRequestId: _stableRequestId!,
          bytes: pickedPhoto.bytes,
          fileName: pickedPhoto.fileName,
          mimeType: pickedPhoto.mimeType,
        );
        uploadedPhotoPath.value = photoPath;
      }

      final result = await _repository.submitDeliveryOnline(
        stopId: current.stopId,
        clientRequestId: _stableRequestId!,
        outcome: RiderDeliveryOutcome.delivered,
        latitude: capturedGps?.latitude,
        longitude: capturedGps?.longitude,
        proofPhotoPath: photoPath,
      );

      if (result.isLockoutRejected) {
        isLockoutRejected.value = true;
        errorMessage.value = result.message ?? 'Delivery window closed at 07:00 AM IST. Stop finalized as missed delivery window.';
        await _refreshStopAndDashboard(current.stopId);
        return;
      }

      isServerConfirmed.value = true;
      confirmedTimeDisplay.value = RiderIstTimeUtils.formatIstDateTime(
        result.recordedAt ?? DateTime.now().toUtc(),
      );
      statusMessage.value = 'Delivery confirmed by Worli Dairy backend.';
      await _refreshStopAndDashboard(current.stopId);
    } on RiderApiException catch (e) {
      if (e.isLockout) {
        isLockoutRejected.value = true;
        errorMessage.value = e.message;
        await _refreshStopAndDashboard(current.stopId);
      } else if (e.isNetworkError) {
        await _queueOffline(
          current: current,
          photo: pickedPhoto,
          gps: capturedGps,
          reasonPrefix: 'Network connection was lost.',
        );
      } else {
        errorMessage.value = e.message;
      }
    } catch (_) {
      errorMessage.value = 'Unable to complete delivery submission. Please retry or switch proof method.';
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> _queueOffline({
    required RiderRouteStop current,
    required RiderPickedPhotoProof? photo,
    required RiderCapturedGpsProof? gps,
    required String reasonPrefix,
  }) async {
    try {
      final queued = await _offlineQueue.enqueueStopAction(
        stop: current,
        outcome: RiderDeliveryOutcome.delivered,
        photoProof: photo,
        gpsProof: gps,
      );
      isQueuedOffline.value = true;
      statusMessage.value =
          '$reasonPrefix Saved to offline queue (Ref ${queued.clientEventId.substring(0, 8)}). Delivery will sync and await server verification when connected.';
    } on RiderApiException catch (qErr) {
      errorMessage.value = qErr.message;
    } catch (_) {
      errorMessage.value = 'Unable to save delivery event offline.';
    }
  }

  Future<void> _refreshStopAndDashboard(String stopId) async {
    try {
      final snapshot = await _repository.fetchTodayRouteSnapshot();
      await _offlineQueue.applyServerReconciliation(snapshot.offlineEvents);
      if (Get.isRegistered<RiderDashboardController>()) {
        Get.find<RiderDashboardController>().routeSnapshot.value = snapshot;
      }
      final matched = snapshot.stops.where((s) => s.stopId == stopId).toList();
      if (matched.isNotEmpty) {
        stop.value = matched.first;
      }
    } catch (_) {
      // Ignore refresh failure after confirmed write or lockout.
    }
  }

  void backToDeliveryActions() => Get.back<void>();
}
