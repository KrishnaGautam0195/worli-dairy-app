import 'package:get/get.dart';

import '../../models/rider_sync_status_models.dart';
import '../dashboard/dashboard_controller.dart';
import '../widgets/rider_sync_status_widgets.dart';

class RiderPendingSyncController extends GetxController {
  final RxList<RiderQueuedActionItem> queueItems =
      <RiderQueuedActionItem>[...RiderQueuedActionItem.sampleQueue].obs;
  final RxSet<String> expandedRefs = <String>{}.obs;
  final Rx<RiderSimulatedRetryOutcome> simulatedOutcome =
      RiderSimulatedRetryOutcome.success.obs;
  final RxnString syncFeedbackMessage = RxnString();
  final RxBool syncFeedbackIsError = false.obs;
  final RxString lastSyncTime = '08 Dec 2026, 06:18 AM'.obs;

  RiderNetworkSyncState get connectionStatus {
    if (Get.isRegistered<RiderDashboardController>()) {
      return Get.find<RiderDashboardController>().syncState.value;
    }
    return RiderNetworkSyncState.online;
  }

  int get pendingCount => queueItems
      .where(
        (item) =>
            item.syncStatus == RiderQueueItemSyncStatus.pending ||
            item.syncStatus == RiderQueueItemSyncStatus.syncing,
      )
      .length;

  int get syncedCount => queueItems
      .where((item) => item.syncStatus == RiderQueueItemSyncStatus.synced)
      .length;

  int get failedCount => queueItems
      .where((item) => item.syncStatus == RiderQueueItemSyncStatus.failed)
      .length;

  bool isExpanded(String localReference) =>
      expandedRefs.contains(localReference);

  void toggleExpanded(String localReference) {
    if (expandedRefs.contains(localReference)) {
      expandedRefs.remove(localReference);
    } else {
      expandedRefs.add(localReference);
    }
  }

  void setSimulatedOutcome(RiderSimulatedRetryOutcome outcome) {
    simulatedOutcome.value = outcome;
  }

  void retrySync() {
    if (simulatedOutcome.value == RiderSimulatedRetryOutcome.success) {
      final updated = queueItems
          .map(
            (item) => item.copyWith(
              syncStatus: RiderQueueItemSyncStatus.synced,
              failureMessage: null,
            ),
          )
          .toList();
      queueItems.assignAll(updated);
      lastSyncTime.value = '08 Dec 2026, 06:34 AM (Updated)';
      syncFeedbackIsError.value = false;
      syncFeedbackMessage.value =
          'Sync completed — All queued actions synchronized cleanly without duplicates.';
      _updateDashboardSyncState(RiderNetworkSyncState.syncCompleted);
    } else {
      final updated = queueItems.map((item) {
        if (item.syncStatus == RiderQueueItemSyncStatus.synced) {
          return item;
        }
        return item.copyWith(
          syncStatus: RiderQueueItemSyncStatus.failed,
          failureMessage:
              'Simulated retry error — local reference ${item.localReference} remains queued.',
        );
      }).toList();
      queueItems.assignAll(updated);
      syncFeedbackIsError.value = true;
      syncFeedbackMessage.value =
          'Sync failed — Some actions could not be synchronized. Local queue preserved safely.';
      _updateDashboardSyncState(RiderNetworkSyncState.syncFailed);
    }
  }

  void resetSampleQueue() {
    queueItems.assignAll(RiderQueuedActionItem.sampleQueue);
    syncFeedbackMessage.value = null;
    syncFeedbackIsError.value = false;
    lastSyncTime.value = '08 Dec 2026, 06:18 AM';
    _updateDashboardSyncState(RiderNetworkSyncState.online);
  }

  void openActionDetails(RiderQueuedActionItem item) {
    Get.bottomSheet<void>(
      RiderSyncActionDetailsSheet(
        item: item,
        onClose: () => Get.back<void>(),
      ),
      isScrollControlled: true,
    );
  }

  void _updateDashboardSyncState(RiderNetworkSyncState state) {
    if (Get.isRegistered<RiderDashboardController>()) {
      Get.find<RiderDashboardController>().setSyncState(state);
    }
  }

  void backToDashboard() => Get.back<void>();
}
