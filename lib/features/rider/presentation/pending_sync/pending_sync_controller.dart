import 'dart:async';

import 'package:get/get.dart';

import '../../data/rider_repository.dart';
import '../../models/rider_models.dart';
import '../../models/rider_sync_status_models.dart';
import '../../services/rider_connectivity_service.dart';
import '../../services/rider_offline_queue_service.dart';
import '../dashboard/dashboard_controller.dart';
import '../widgets/rider_sync_status_widgets.dart';

class RiderPendingSyncController extends GetxController {
  RiderPendingSyncController({
    RiderOfflineQueueService? offlineQueueService,
    RiderConnectivityService? connectivityService,
    RiderRepository? repository,
  }) : _injectedQueue = offlineQueueService,
       _injectedConnectivity = connectivityService,
       _injectedRepository = repository;

  final RiderOfflineQueueService? _injectedQueue;
  final RiderConnectivityService? _injectedConnectivity;
  final RiderRepository? _injectedRepository;

  RiderOfflineQueueService get _offlineQueue =>
      _injectedQueue ?? RiderOfflineQueueResolver.resolve();
  RiderConnectivityService get _connectivity =>
      _injectedConnectivity ?? RiderConnectivityResolver.resolve();
  RiderRepository get _repository =>
      _injectedRepository ?? RiderRepositoryResolver.resolve();

  final RxSet<String> expandedIds = <String>{}.obs;
  final RxBool isRefreshingServer = false.obs;
  final RxList<RiderOfflineServerEvent> serverEvents =
      <RiderOfflineServerEvent>[].obs;

  List<RiderLocalQueuedEvent> get localItems => _offlineQueue.items.toList();

  bool get isSyncing => _offlineQueue.isSyncing.value;

  int get pendingCount => _offlineQueue.pendingRetryCount;
  int get awaitingReconciliationCount =>
      _offlineQueue.awaitingReconciliationCount;
  int get syncedCount => _offlineQueue.syncedCount;
  int get failedOrConflictCount =>
      _offlineQueue.failedCount + _offlineQueue.conflictCount;

  String? get syncFeedbackMessage => _offlineQueue.lastSyncMessage.value;
  bool get syncFeedbackIsError => _offlineQueue.lastSyncHadErrors.value;

  String get lastSyncTime =>
      RiderIstTimeUtils.formatIstDateTime(_offlineQueue.lastSyncAtUtc.value);

  RiderNetworkSyncState get connectionStatus {
    if (!_connectivity.isOnline.value) return RiderNetworkSyncState.offline;
    if (_offlineQueue.isSyncing.value) return RiderNetworkSyncState.syncing;
    if (failedOrConflictCount > 0 || syncFeedbackIsError) {
      return RiderNetworkSyncState.syncFailed;
    }
    if (_offlineQueue.lastSyncAtUtc.value != null && pendingCount == 0) {
      return RiderNetworkSyncState.syncCompleted;
    }
    return RiderNetworkSyncState.online;
  }

  @override
  void onInit() {
    super.onInit();
    unawaited(
      Future<void>.microtask(() async {
        _offlineQueue.loadForCurrentRider();
        await refreshServerReconciliation();
      }),
    );
  }

  bool isExpanded(String clientEventId) => expandedIds.contains(clientEventId);

  void toggleExpanded(String clientEventId) {
    if (expandedIds.contains(clientEventId)) {
      expandedIds.remove(clientEventId);
    } else {
      expandedIds.add(clientEventId);
    }
  }

  Future<void> retrySync() async {
    await _offlineQueue.syncPendingEvents();
    await refreshServerReconciliation();
    if (Get.isRegistered<RiderDashboardController>()) {
      await Get.find<RiderDashboardController>().refreshAll();
    }
  }

  Future<void> refreshServerReconciliation() async {
    isRefreshingServer.value = true;
    try {
      final snapshot = await _repository.fetchTodayRouteSnapshot();
      serverEvents.assignAll(snapshot.offlineEvents);
      await _offlineQueue.applyServerReconciliation(snapshot.offlineEvents);
    } catch (_) {
      // Keep local queue visible if offline or network unavailable.
    } finally {
      isRefreshingServer.value = false;
    }
  }

  Future<void> clearConfirmedSynced() async {
    await _offlineQueue.clearResolvedSyncedItems();
  }

  void openActionDetails(RiderLocalQueuedEvent item) {
    Get.bottomSheet<void>(
      RiderSyncEventDetailsSheet(item: item, onClose: () => Get.back<void>()),
      isScrollControlled: true,
    );
  }

  void backToDashboard() => Get.back<void>();
}
