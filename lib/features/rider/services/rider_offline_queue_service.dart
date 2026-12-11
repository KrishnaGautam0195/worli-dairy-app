import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../core/services/shared_pref_service.dart';
import '../data/rider_repository.dart';
import '../models/rider_models.dart';
import 'rider_connectivity_service.dart';
import 'rider_device_capture_service.dart';

typedef QueueStringReader = String? Function(String key);
typedef QueueStringWriter = Future<bool> Function(String key, String value);

/// Persistent offline delivery event queue + server reconciliation manager.
///
/// Key invariants:
/// - Persists per-rider queue items locally using `SharedPreferences` (`SharedPrefService`).
/// - Generates a single RFC 4122 v4 `clientEventId` when an action is queued and
///   preserves it identically across every retry (never regenerated).
/// - Prevents duplicate active queue entries for the same `stopId`.
/// - Uploads local proof photos before invoking `rider_sync_offline_delivery_event`.
/// - Keeps server lockout rejections and reconciliation conflicts visible instead
///   of silently overwriting server-finalized outcomes.
class RiderOfflineQueueService extends GetxService {
  RiderOfflineQueueService({
    RiderRepository? repository,
    RiderConnectivityService? connectivityService,
    RiderDeviceCaptureService? captureService,
    QueueStringReader? readStorage,
    QueueStringWriter? writeStorage,
  }) : _injectedRepository = repository,
       _injectedConnectivity = connectivityService,
       _injectedCapture = captureService,
       _readStorage = readStorage ?? SharedPrefService.getString,
       _writeStorage = writeStorage ?? SharedPrefService.setString;

  static const String _storageKeyPrefix = 'rider_offline_delivery_queue_v1_';

  final RiderRepository? _injectedRepository;
  final RiderConnectivityService? _injectedConnectivity;
  final RiderDeviceCaptureService? _injectedCapture;
  final QueueStringReader _readStorage;
  final QueueStringWriter _writeStorage;

  RiderRepository get _repository =>
      _injectedRepository ?? RiderRepositoryResolver.resolve();
  RiderConnectivityService get _connectivity =>
      _injectedConnectivity ?? RiderConnectivityResolver.resolve();
  RiderDeviceCaptureService get _capture =>
      _injectedCapture ?? RiderDeviceCaptureResolver.resolve();

  final RxList<RiderLocalQueuedEvent> items = <RiderLocalQueuedEvent>[].obs;
  final RxBool isSyncing = false.obs;
  final Rxn<DateTime> lastSyncAtUtc = Rxn<DateTime>();
  final RxnString lastSyncMessage = RxnString();
  final RxBool lastSyncHadErrors = false.obs;

  String? _loadedRiderId;
  Worker? _connectivityWorker;

  @override
  void onInit() {
    super.onInit();
    loadForCurrentRider();
    _connectivityWorker = ever<bool>(_connectivity.isOnline, (online) {
      if (online && pendingRetryCount > 0) {
        unawaited(syncPendingEvents());
      }
    });
  }

  String _storageKey(String riderId) => '$_storageKeyPrefix$riderId';

  void loadForCurrentRider() {
    final riderId = _repository.currentUserId;
    if (riderId == null || riderId.trim().isEmpty) {
      _loadedRiderId = null;
      items.clear();
      return;
    }
    loadForRider(riderId);
  }

  void loadForRider(String riderId) {
    if (_loadedRiderId == riderId) return;
    _loadedRiderId = riderId;
    final raw = _readStorage(_storageKey(riderId));
    if (raw == null || raw.trim().isEmpty) {
      if (items.isNotEmpty) {
        items.clear();
      }
      return;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        final loaded = decoded
            .whereType<Map>()
            .map(
              (m) =>
                  RiderLocalQueuedEvent.fromJson(Map<String, dynamic>.from(m)),
            )
            .where(
              (e) =>
                  e.clientEventId.isNotEmpty &&
                  e.stopId.isNotEmpty &&
                  e.riderId == riderId,
            )
            .toList();
        items.assignAll(loaded);
        return;
      }
    } catch (e) {
      debugPrint('Failed to decode Rider offline queue: $e');
    }
    items.clear();
  }

  Future<void> _persist() async {
    final riderId = _loadedRiderId ?? _repository.currentUserId;
    if (riderId == null || riderId.trim().isEmpty) return;
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await _writeStorage(_storageKey(riderId), encoded);
  }

  int get pendingRetryCount => items
      .where(
        (e) =>
            e.syncStatus == RiderLocalSyncStatus.queued ||
            e.syncStatus == RiderLocalSyncStatus.failed ||
            e.syncStatus == RiderLocalSyncStatus.syncing,
      )
      .length;

  int get awaitingReconciliationCount => items
      .where((e) => e.syncStatus == RiderLocalSyncStatus.awaitingReconciliation)
      .length;

  int get conflictCount =>
      items.where((e) => e.syncStatus == RiderLocalSyncStatus.conflict).length;

  int get syncedCount =>
      items.where((e) => e.syncStatus == RiderLocalSyncStatus.synced).length;

  int get failedCount =>
      items.where((e) => e.syncStatus == RiderLocalSyncStatus.failed).length;

  RiderLocalQueuedEvent? activeEventForStop(String stopId) {
    for (final e in items) {
      if (e.stopId == stopId && e.isBlockingNewQueueForStop) {
        return e;
      }
    }
    return null;
  }

  RiderLocalQueuedEvent? latestEventForStop(String stopId) {
    for (final e in items) {
      if (e.stopId == stopId) return e;
    }
    return null;
  }

  /// Enqueues an offline delivery action once per stop with a stable UUID v4.
  ///
  /// Throws [RiderApiException] if an active/unreconciled queued action already
  /// exists for [stop.stopId] so duplicate events cannot be created.
  Future<RiderLocalQueuedEvent> enqueueStopAction({
    required RiderRouteStop stop,
    required RiderDeliveryOutcome outcome,
    String? failureReason,
    String? failureNote,
    RiderPickedPhotoProof? photoProof,
    RiderCapturedGpsProof? gpsProof,
    DateTime? deviceRecordedAtUtc,
  }) async {
    final riderId = _repository.currentUserId;
    if (riderId == null || riderId.trim().isEmpty) {
      throw const RiderApiException(
        'Cannot queue offline action without an active Rider session.',
      );
    }

    loadForRider(riderId);

    final existing = activeEventForStop(stop.stopId);
    if (existing != null) {
      throw RiderApiException(
        'Stop #${stop.sequenceNo} already has an offline event (${existing.syncStatus.label}) waiting for synchronization.',
        isConflict: true,
      );
    }

    if (outcome == RiderDeliveryOutcome.notDelivered &&
        (failureReason == null || failureReason.trim().isEmpty)) {
      throw const RiderApiException(
        'Please select a mandatory Not Delivered reason before saving.',
      );
    }

    if (outcome == RiderDeliveryOutcome.delivered &&
        photoProof == null &&
        gpsProof == null) {
      throw const RiderApiException(
        'Capture Delivery Photo or GPS Location proof before queueing a Delivered update.',
      );
    }

    final event = RiderLocalQueuedEvent(
      clientEventId: RiderRequestIdGenerator.newUuidV4(),
      riderId: riderId,
      stopId: stop.stopId,
      routeId: stop.routeId,
      stopNumber: stop.sequenceNo,
      customerName: stop.customerName,
      addressSummary: stop.formattedAddress,
      productSummary: '${stop.productName} (${stop.quantityAndUnitLabel})',
      outcome: outcome,
      failureReason: outcome == RiderDeliveryOutcome.notDelivered
          ? failureReason?.trim()
          : null,
      failureNote: failureNote?.trim().isNotEmpty == true
          ? failureNote!.trim()
          : null,
      deviceRecordedAtUtc: (deviceRecordedAtUtc ?? DateTime.now()).toUtc(),
      latitude: gpsProof?.latitude,
      longitude: gpsProof?.longitude,
      accuracyMeters: gpsProof?.accuracyMeters,
      localPhotoPath: photoProof?.localFilePath,
      evidenceMetadata: {
        'proof_method': photoProof != null
            ? 'photo'
            : (gpsProof != null ? 'timestamp_gps' : 'none'),
        if (photoProof != null) 'photo_source': photoProof.sourceLabel,
        if (photoProof != null) 'photo_file_name': photoProof.fileName,
        if (gpsProof?.accuracyMeters != null)
          'gps_accuracy_meters': gpsProof!.accuracyMeters,
        if (gpsProof != null)
          'gps_captured_at_utc': gpsProof.capturedAtUtc
              .toUtc()
              .toIso8601String(),
      },
      syncStatus: RiderLocalSyncStatus.queued,
    );

    items.insert(0, event);
    await _persist();
    return event;
  }

  /// Synchronizes all queued/failed events using their original `clientEventId` and payload.
  Future<void> syncPendingEvents() async {
    if (isSyncing.value) return;

    final riderId = _repository.currentUserId;
    if (riderId == null || riderId.trim().isEmpty) return;
    loadForRider(riderId);

    final online = await _connectivity.refreshStatus();
    if (!online) {
      lastSyncHadErrors.value = true;
      lastSyncMessage.value = 'Offline — No internet connection. Queued actions remain safely stored.';
      return;
    }

    final toProcess = items
        .where(
          (e) =>
              e.syncStatus == RiderLocalSyncStatus.queued ||
              e.syncStatus == RiderLocalSyncStatus.failed,
        )
        .toList();

    if (toProcess.isEmpty) {
      lastSyncHadErrors.value = false;
      lastSyncMessage.value = 'No pending local actions to upload. Refreshing server reconciliation status.';
      return;
    }

    isSyncing.value = true;
    lastSyncHadErrors.value = false;
    lastSyncMessage.value = null;

    var hadFailures = false;
    var hadConflicts = false;
    var submittedCount = 0;

    try {
      for (final current in toProcess) {
        final idx = items.indexWhere(
          (e) => e.clientEventId == current.clientEventId,
        );
        if (idx == -1) continue;

        var working = items[idx].copyWith(
          syncStatus: RiderLocalSyncStatus.syncing,
          lastAttemptAtUtc: DateTime.now().toUtc(),
          clearLastError: true,
        );
        items[idx] = working;

        try {
          // Upload photo proof first if queued offline with a local file and not uploaded yet.
          if (working.localPhotoPath != null &&
              working.localPhotoPath!.trim().isNotEmpty &&
              (working.uploadedProofPhotoPath == null ||
                  working.uploadedProofPhotoPath!.trim().isEmpty)) {
            final bytes = await _capture.readPhotoBytes(
              working.localPhotoPath!,
            );
            final fileName =
                working.evidenceMetadata['photo_file_name']?.toString() ??
                'proof.jpg';
            final mimeType = fileName.toLowerCase().endsWith('.png')
                ? 'image/png'
                : 'image/jpeg';
            final uploadedPath = await _repository.uploadProofPhoto(
              stopId: working.stopId,
              clientRequestId: working.clientEventId,
              bytes: bytes,
              fileName: fileName,
              mimeType: mimeType,
            );
            working = working.copyWith(uploadedProofPhotoPath: uploadedPath);
            items[idx] = working;
            await _persist();
          }

          final result = await _repository.syncOfflineEvent(event: working);
          submittedCount++;

          if (result.isConflictOrLockout) {
            hadConflicts = true;
            items[idx] = working.copyWith(
              syncStatus: RiderLocalSyncStatus.conflict,
              serverReconciliationStatus: result.reconciliationStatus,
              serverDecisionReason:
                  result.decisionReason ??
                  'Rejected by server lockout / reconciliation rules.',
              serverDeliveryRecordId: result.deliveryRecordId,
              retryCount: working.retryCount + 1,
            );
          } else if (result.isReconciled) {
            items[idx] = working.copyWith(
              syncStatus: RiderLocalSyncStatus.synced,
              serverReconciliationStatus: result.reconciliationStatus,
              serverDecisionReason: result.decisionReason,
              serverDeliveryRecordId: result.deliveryRecordId,
            );
          } else {
            items[idx] = working.copyWith(
              syncStatus: RiderLocalSyncStatus.awaitingReconciliation,
              serverReconciliationStatus: result.reconciliationStatus,
              serverDecisionReason: result.decisionReason,
            );
          }
          await _persist();
        } catch (e) {
          hadFailures = true;
          final msg = e is RiderApiException
              ? e.message
              : 'Sync failed — original reference ${working.clientEventId} remains queued for retry.';
          items[idx] = working.copyWith(
            syncStatus: RiderLocalSyncStatus.failed,
            lastErrorMessage: msg,
            retryCount: working.retryCount + 1,
          );
          await _persist();
        }
      }

      lastSyncAtUtc.value = DateTime.now().toUtc();
      lastSyncHadErrors.value = hadFailures || hadConflicts;
      if (hadConflicts && hadFailures) {
        lastSyncMessage.value = 'Some actions failed to upload and some hit server lockout/conflicts. Review items below.';
      } else if (hadConflicts) {
        lastSyncMessage.value = 'Server lockout or conflict detected on one or more stops. Server state preserved.';
      } else if (hadFailures) {
        lastSyncMessage.value = 'Some queued actions could not be uploaded and remain queued for retry.';
      } else if (submittedCount > 0) {
        lastSyncMessage.value =
            'Uploaded $submittedCount offline action(s). Server reconciliation status is shown below.';
      }
    } finally {
      isSyncing.value = false;
    }
  }

  /// Applies authoritative server reconciliation states from `offline_delivery_events`
  /// onto matching local queue entries without discarding conflicts.
  Future<void> applyServerReconciliation(
    List<RiderOfflineServerEvent> serverEvents,
  ) async {
    if (serverEvents.isEmpty) return;
    final riderId = _repository.currentUserId;
    if (riderId == null || riderId.trim().isEmpty) return;
    loadForRider(riderId);

    var changed = false;
    final byClientEventId = <String, RiderOfflineServerEvent>{
      for (final ev in serverEvents)
        if (ev.clientEventId.isNotEmpty) ev.clientEventId: ev,
    };

    for (var i = 0; i < items.length; i++) {
      final local = items[i];
      final server = byClientEventId[local.clientEventId];
      if (server == null) continue;

      final nextStatus = server.isRejectedOrConflict || server.isLockoutConflict
          ? RiderLocalSyncStatus.conflict
          : (server.isAccepted
                ? RiderLocalSyncStatus.synced
                : RiderLocalSyncStatus.awaitingReconciliation);

      if (local.syncStatus != nextStatus ||
          local.serverReconciliationStatus != server.reconciliationStatus ||
          local.serverDecisionReason != server.decisionReason ||
          local.serverDeliveryRecordId != server.deliveryRecordId) {
        items[i] = local.copyWith(
          syncStatus: nextStatus,
          serverReconciliationStatus: server.reconciliationStatus,
          serverDecisionReason:
              server.decisionReason ?? server.verificationNote,
          serverDeliveryRecordId: server.deliveryRecordId,
          clearLastError: !server.isRejectedOrConflict,
        );
        changed = true;
      }
    }

    if (changed) {
      await _persist();
    }
  }

  Future<void> clearResolvedSyncedItems() async {
    items.removeWhere((e) => e.syncStatus == RiderLocalSyncStatus.synced);
    await _persist();
  }

  @override
  void onClose() {
    _connectivityWorker?.dispose();
    super.onClose();
  }
}

class RiderOfflineQueueResolver {
  const RiderOfflineQueueResolver._();

  static RiderOfflineQueueService resolve() {
    if (Get.isRegistered<RiderOfflineQueueService>()) {
      return Get.find<RiderOfflineQueueService>();
    }
    return Get.put<RiderOfflineQueueService>(
      RiderOfflineQueueService(),
      permanent: true,
    );
  }
}
