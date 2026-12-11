import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../authentication/auth_models.dart';
import '../../../authentication/auth_session_service.dart';
import '../../data/rider_repository.dart';
import '../../models/rider_models.dart';
import '../../models/rider_sync_status_models.dart';
import '../../services/rider_connectivity_service.dart';
import '../../services/rider_offline_queue_service.dart';

class RiderDashboardController extends GetxController {
  RiderDashboardController({
    RiderRepository? repository,
    RiderConnectivityService? connectivityService,
    RiderOfflineQueueService? offlineQueueService,
  }) : _injectedRepository = repository,
       _injectedConnectivity = connectivityService,
       _injectedQueue = offlineQueueService;

  final RiderRepository? _injectedRepository;
  final RiderConnectivityService? _injectedConnectivity;
  final RiderOfflineQueueService? _injectedQueue;

  final AuthSessionService _sessionService = Get.find<AuthSessionService>();

  RiderRepository get _repository =>
      _injectedRepository ?? RiderRepositoryResolver.resolve();
  RiderConnectivityService get _connectivity =>
      _injectedConnectivity ?? RiderConnectivityResolver.resolve();
  RiderOfflineQueueService get _offlineQueue =>
      _injectedQueue ?? RiderOfflineQueueResolver.resolve();

  final RxInt currentIndex = 0.obs;
  final Rxn<RiderRouteSnapshot> routeSnapshot = Rxn<RiderRouteSnapshot>();
  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();

  Worker? _syncFinishWorker;
  Worker? _connectivityWorker;

  bool get isOnline => _connectivity.isOnline.value;

  int get pendingBadgeCount =>
      _offlineQueue.pendingRetryCount +
      _offlineQueue.failedCount +
      _offlineQueue.conflictCount +
      _offlineQueue.awaitingReconciliationCount;

  RiderNetworkSyncState get syncState {
    if (!_connectivity.isOnline.value) {
      return RiderNetworkSyncState.offline;
    }
    if (_offlineQueue.isSyncing.value) {
      return RiderNetworkSyncState.syncing;
    }
    if (_offlineQueue.failedCount > 0 ||
        _offlineQueue.conflictCount > 0 ||
        _offlineQueue.lastSyncHadErrors.value) {
      return RiderNetworkSyncState.syncFailed;
    }
    if (_offlineQueue.lastSyncAtUtc.value != null &&
        _offlineQueue.pendingRetryCount == 0) {
      return RiderNetworkSyncState.syncCompleted;
    }
    return RiderNetworkSyncState.online;
  }

  @override
  void onInit() {
    super.onInit();
    if (!_sessionService.isAuthenticated ||
        _sessionService.currentRole != UserRole.rider) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.offAllNamed(AppRoutes.roleSelection);
      });
      return;
    }

    _offlineQueue.loadForCurrentRider();

    _syncFinishWorker = ever<bool>(_offlineQueue.isSyncing, (syncing) {
      if (!syncing && _connectivity.isOnline.value) {
        unawaited(refreshAll());
      }
    });

    _connectivityWorker = ever<bool>(_connectivity.isOnline, (online) {
      if (online) {
        unawaited(refreshAll());
      }
    });

    unawaited(refreshAll());
  }

  Future<void> refreshAll() async {
    isLoading.value = routeSnapshot.value == null;
    errorMessage.value = null;
    try {
      final snapshot = await _repository.fetchTodayRouteSnapshot();
      routeSnapshot.value = snapshot;
      await _offlineQueue.applyServerReconciliation(snapshot.offlineEvents);
    } on RiderApiException catch (e) {
      errorMessage.value = e.message;
    } catch (e) {
      errorMessage.value = 'Unable to load Rider dashboard right now.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> triggerManualSync() async {
    await _offlineQueue.syncPendingEvents();
    await refreshAll();
  }

  void changeTab(int index) {
    currentIndex.value = index;
  }

  void openPendingSync() {
    Get.toNamed(AppRoutes.riderPendingSync);
  }

  @override
  void onClose() {
    _syncFinishWorker?.dispose();
    _connectivityWorker?.dispose();
    super.onClose();
  }
}
