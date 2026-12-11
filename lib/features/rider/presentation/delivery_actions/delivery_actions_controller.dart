import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../data/rider_repository.dart';
import '../../models/rider_models.dart';
import '../../services/rider_connectivity_service.dart';
import '../../services/rider_offline_queue_service.dart';
import '../dashboard/dashboard_controller.dart';
import '../widgets/rider_delivery_actions_widgets.dart';

class RiderDeliveryActionsController extends GetxController {
  RiderDeliveryActionsController({
    RiderRepository? repository,
    RiderConnectivityService? connectivityService,
    RiderOfflineQueueService? offlineQueueService,
  }) : _injectedRepository = repository,
       _injectedConnectivity = connectivityService,
       _injectedQueue = offlineQueueService;

  final RiderRepository? _injectedRepository;
  final RiderConnectivityService? _injectedConnectivity;
  final RiderOfflineQueueService? _injectedQueue;

  RiderRepository get _repository =>
      _injectedRepository ?? RiderRepositoryResolver.resolve();
  RiderConnectivityService get _connectivity =>
      _injectedConnectivity ?? RiderConnectivityResolver.resolve();
  RiderOfflineQueueService get _offlineQueue =>
      _injectedQueue ?? RiderOfflineQueueResolver.resolve();

  final Rxn<RiderRouteStop> stop = Rxn<RiderRouteStop>();
  final RxBool isSubmitting = false.obs;
  final RxnString lockoutServerMessage = RxnString();
  final RxnString feedbackMessage = RxnString();
  final RxBool feedbackIsError = false.obs;
  final RxString lockoutDisplay = '07:00 AM IST (Asia/Kolkata)'.obs;

  String? _pendingClientRequestId;
  String? _pendingRequestStopId;

  bool get isOnline => _connectivity.isOnline.value;

  RiderLocalQueuedEvent? get activeQueuedEvent {
    final _ = _offlineQueue.items.length;
    final id = stop.value?.stopId;
    if (id == null || id.isEmpty) return null;
    return _offlineQueue.latestEventForStop(id);
  }

  bool get isServerLockoutActive =>
      (stop.value?.isMissedDeliveryWindow ?? false) ||
      lockoutServerMessage.value != null;

  bool get canPerformDeliveryAction {
    final current = stop.value;
    if (current == null) return false;
    if (isSubmitting.value) return false;
    if (isServerLockoutActive) return false;
    if (!current.isEligibleForDelivery) return false;
    final queued = activeQueuedEvent;
    if (queued != null && queued.isBlockingNewQueueForStop) return false;
    return true;
  }

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is RiderRouteStop) {
      stop.value = arg;
    } else {
      feedbackIsError.value = true;
      feedbackMessage.value = 'No stop was selected.';
    }

    if (Get.isRegistered<RiderDashboardController>()) {
      final settings =
          Get.find<RiderDashboardController>().routeSnapshot.value?.settings;
      if (settings != null) {
        lockoutDisplay.value = settings.lockoutDisplay;
      }
    }
  }

  Future<void> refreshStopFromServer() async {
    final currentStopId = stop.value?.stopId;
    if (currentStopId == null || currentStopId.isEmpty) return;
    try {
      final snapshot = await _repository.fetchTodayRouteSnapshot();
      lockoutDisplay.value = snapshot.settings.lockoutDisplay;
      await _offlineQueue.applyServerReconciliation(snapshot.offlineEvents);
      if (Get.isRegistered<RiderDashboardController>()) {
        Get.find<RiderDashboardController>().routeSnapshot.value = snapshot;
      }
      final matched = snapshot.stops
          .where((s) => s.stopId == currentStopId)
          .toList();
      if (matched.isNotEmpty) {
        stop.value = matched.first;
      }
    } catch (_) {
      // Preserve current screen state when refresh fails offline.
    }
  }

  Future<void> openMarkDeliveredWithProof() async {
    final current = stop.value;
    if (current == null || !canPerformDeliveryAction) return;

    await Get.toNamed(AppRoutes.riderProofOfDelivery, arguments: current);
    await refreshStopFromServer();
  }

  void openNotDeliveredSheet() {
    if (!canPerformDeliveryAction) return;

    Get.bottomSheet<void>(
      RiderNotDeliveredReasonSheet(
        onConfirm: (reason, note) {
          Get.back<void>();
          _promptNotDeliveredConfirmation(reason, note);
        },
        onCancel: () => Get.back<void>(),
      ),
      isScrollControlled: true,
    );
  }

  void _promptNotDeliveredConfirmation(
    RiderFailureReason reason,
    String? note,
  ) {
    final current = stop.value;
    if (current == null) return;
    final offlineMode = !_connectivity.isOnline.value;

    Get.dialog<void>(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: BaseText(
          value: offlineMode
              ? 'Queue Not Delivered Offline?'
              : 'Confirm Not Delivered',
          showTranslation: false,
          style: boldTextStyle(
            fontSize: fontSize18,
            color: AppColors.textPrimary,
          ),
        ),
        content: BaseText(
          value:
              'Stop #${current.sequenceNo} (${current.customerName})\n'
              'Reason: ${reason.label}'
              '${note != null && note.isNotEmpty ? '\nNote: $note' : ''}\n\n'
              '${offlineMode ? 'You are currently offline. This action will be saved in your offline queue and reconciled by the server once connected.' : 'This will submit Not Delivered to the Worli Dairy backend.'}',
          showTranslation: false,
          style: regularTextStyle(
            fontSize: fontSize14,
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            key: const Key('confirm_not_delivered_cancel_button'),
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
            key: const Key('confirm_not_delivered_submit_button'),
            onPressed: () {
              Get.back<void>();
              unawaited(submitNotDelivered(reason: reason, note: note));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.notDelivered,
              foregroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              offlineMode ? 'Save to Offline Queue' : 'Confirm Not Delivered',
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

  Future<void> submitNotDelivered({
    required RiderFailureReason reason,
    String? note,
  }) async {
    final current = stop.value;
    if (current == null || isSubmitting.value) return;

    isSubmitting.value = true;
    feedbackMessage.value = null;
    feedbackIsError.value = false;
    lockoutServerMessage.value = null;

    try {
      final online = await _connectivity.refreshStatus();
      if (!online) {
        final queued = await _offlineQueue.enqueueStopAction(
          stop: current,
          outcome: RiderDeliveryOutcome.notDelivered,
          failureReason: reason.apiValue,
          failureNote: note,
        );
        feedbackIsError.value = false;
        feedbackMessage.value =
            'Saved to offline queue (Ref ${queued.clientEventId.substring(0, 8)}). Delivery is not confirmed until synced with the server.';
        return;
      }

      if (_pendingRequestStopId != current.stopId ||
          _pendingClientRequestId == null) {
        _pendingRequestStopId = current.stopId;
        _pendingClientRequestId = RiderRequestIdGenerator.newUuidV4();
      }

      final result = await _repository.submitDeliveryOnline(
        stopId: current.stopId,
        clientRequestId: _pendingClientRequestId!,
        outcome: RiderDeliveryOutcome.notDelivered,
        failureReason: reason.apiValue,
        failureNote: note,
      );

      _pendingClientRequestId = null;
      _pendingRequestStopId = null;

      if (result.isLockoutRejected) {
        lockoutServerMessage.value =
            result.message ??
            'Delivery window closed at $lockoutDisplay. Customer is not charged for a missed delivery window.';
      } else {
        feedbackIsError.value = false;
        feedbackMessage.value = 'Not Delivered recorded on server.';
      }

      await refreshStopFromServer();
    } on RiderApiException catch (e) {
      if (e.isLockout) {
        _pendingClientRequestId = null;
        _pendingRequestStopId = null;
        lockoutServerMessage.value = e.message;
        feedbackIsError.value = true;
        feedbackMessage.value = e.message;
        await refreshStopFromServer();
      } else if (e.isNetworkError) {
        try {
          final queued = await _offlineQueue.enqueueStopAction(
            stop: current,
            outcome: RiderDeliveryOutcome.notDelivered,
            failureReason: reason.apiValue,
            failureNote: note,
          );
          _pendingClientRequestId = null;
          _pendingRequestStopId = null;
          feedbackIsError.value = false;
          feedbackMessage.value =
              'Network unavailable. Saved to offline queue (Ref ${queued.clientEventId.substring(0, 8)}) for automatic retry.';
        } catch (qErr) {
          feedbackIsError.value = true;
          feedbackMessage.value = qErr.toString();
        }
      } else {
        feedbackIsError.value = true;
        feedbackMessage.value = e.message;
      }
    } catch (_) {
      feedbackIsError.value = true;
      feedbackMessage.value =
          'Unable to submit Not Delivered update right now.';
    } finally {
      isSubmitting.value = false;
    }
  }

  void backToStopDetails() => Get.back<void>();
}
