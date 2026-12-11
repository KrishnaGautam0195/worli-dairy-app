import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../models/rider_models.dart';

/// Backend-connected Rider data contract implemented by [SupabaseRiderRepository].
abstract class RiderRepository {
  String? get currentUserId;

  Future<RiderOperationalSettings> fetchOperationalSettings();

  Future<RiderProfileDetails?> fetchRiderProfile();

  Future<RiderRouteSnapshot> fetchTodayRouteSnapshot();

  Future<List<RiderHistoryEntry>> fetchDeliveryHistory({
    required DateTime startDateIst,
    required DateTime endDateIst,
  });

  Future<String> uploadProofPhoto({
    required String stopId,
    required String clientRequestId,
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  });

  Future<RiderSubmitDeliveryResult> submitDeliveryOnline({
    required String stopId,
    required String clientRequestId,
    required RiderDeliveryOutcome outcome,
    String? failureReason,
    String? failureNote,
    double? latitude,
    double? longitude,
    String? proofPhotoPath,
  });

  Future<RiderOfflineSyncResult> syncOfflineEvent({
    required RiderLocalQueuedEvent event,
  });
}

/// Resolves the shared [RiderRepository] registered in GetX or registers the
/// production Supabase repository.
class RiderRepositoryResolver {
  const RiderRepositoryResolver._();

  static RiderRepository resolve() {
    if (Get.isRegistered<RiderRepository>()) {
      return Get.find<RiderRepository>();
    }
    return Get.put<RiderRepository>(SupabaseRiderRepository(), permanent: true);
  }
}

/// Typed user-facing API error for Rider operations.
class RiderApiException implements Exception {
  const RiderApiException(
    this.message, {
    this.isLockout = false,
    this.isNetworkError = false,
    this.isConflict = false,
    this.isPermissionOrStorageError = false,
  });

  final String message;
  final bool isLockout;
  final bool isNetworkError;
  final bool isConflict;
  final bool isPermissionOrStorageError;

  @override
  String toString() => message;
}

/// Production Supabase implementation integrating Rider tables, RPCs, and Storage.
class SupabaseRiderRepository implements RiderRepository {
  SupabaseRiderRepository({this.clientOverride});

  static const String proofBucketName = 'delivery-proof';

  final SupabaseClient? clientOverride;

  SupabaseClient _requireClient() {
    if (clientOverride != null) return clientOverride!;
    if (!SupabaseBootstrap.isInitialized) {
      throw const RiderApiException(
        'Supabase is not configured. Please check SUPABASE_URL and SUPABASE_ANON_KEY.',
      );
    }
    return Supabase.instance.client;
  }

  @override
  String? get currentUserId {
    if (clientOverride != null) return clientOverride!.auth.currentUser?.id;
    if (!SupabaseBootstrap.isInitialized) return null;
    return Supabase.instance.client.auth.currentUser?.id;
  }

  String _requireRiderId(SupabaseClient client) {
    final uid = client.auth.currentUser?.id;
    if (uid == null || uid.trim().isEmpty) {
      throw const RiderApiException(
        'Your Rider session has expired. Please sign in again.',
      );
    }
    return uid;
  }

  RiderApiException _translateError(Object error, String fallbackMessage) {
    if (error is RiderApiException) return error;

    if (error is StorageException) {
      final msg = error.message.trim();
      final lower = msg.toLowerCase();
      final isPerm =
          lower.contains('policy') ||
          lower.contains('permission') ||
          lower.contains('unauthorized') ||
          lower.contains('row-level') ||
          error.statusCode == '403';
      return RiderApiException(
        isPerm
            ? 'Proof upload permission was denied by Storage policy.'
            : (msg.isNotEmpty
                  ? 'Proof photo upload failed: $msg'
                  : 'Proof photo upload failed. Please try again.'),
        isPermissionOrStorageError: true,
      );
    }

    if (error is PostgrestException) {
      final msg = error.message.trim();
      final lower = msg.toLowerCase();
      final isLockout =
          lower.contains('lockout') ||
          lower.contains('07:00') ||
          lower.contains('7:00') ||
          lower.contains('missed delivery window') ||
          lower.contains('delivery window');
      if (isLockout) {
        return RiderApiException(
          msg.isNotEmpty ? msg : 'Delivery window closed at 07:00 IST. Unfinished stops are finalized as Missed delivery window.',
          isLockout: true,
          isConflict: true,
        );
      }

      final isConflict =
          lower.contains('already') ||
          lower.contains('finalized') ||
          lower.contains('conflict') ||
          lower.contains('duplicate');
      if (isConflict) {
        return RiderApiException(
          msg.isNotEmpty
              ? msg
              : 'This stop already has a finalized server outcome.',
          isConflict: true,
        );
      }

      if (lower.contains('permission') ||
          lower.contains('row-level') ||
          lower.contains('not authorized') ||
          lower.contains('not found')) {
        return const RiderApiException(
          'You do not have permission or the requested route stop was not found.',
          isPermissionOrStorageError: true,
        );
      }

      if (msg.isNotEmpty && msg.length <= 220 && !lower.contains('sqlstate')) {
        return RiderApiException(msg);
      }
      return RiderApiException(fallbackMessage);
    }

    if (error is TimeoutException) {
      return const RiderApiException(
        'Request timed out. You can queue offline actions when disconnected.',
        isNetworkError: true,
      );
    }

    final lower = error.toString().toLowerCase();
    if (lower.contains('socketexception') ||
        lower.contains('clientexception') ||
        lower.contains('network') ||
        lower.contains('connection') ||
        lower.contains('failed host lookup')) {
      return const RiderApiException(
        'Network connection unavailable while reaching Worli Dairy.',
        isNetworkError: true,
      );
    }

    debugPrint('SupabaseRiderRepository error: $error');
    return RiderApiException(fallbackMessage);
  }

  Never _rethrowFriendly(Object error, String fallbackMessage) {
    throw _translateError(error, fallbackMessage);
  }

  @override
  Future<RiderOperationalSettings> fetchOperationalSettings() async {
    try {
      final client = _requireClient();
      _requireRiderId(client);
      final row = await client
          .from('application_settings')
          .select(
            'rider_delivery_lockout, order_cutoff_time, business_timezone, business_name',
          )
          .limit(1)
          .maybeSingle();
      if (row == null) return const RiderOperationalSettings();
      return RiderOperationalSettings.fromMap(Map<String, dynamic>.from(row));
    } catch (_) {
      return const RiderOperationalSettings();
    }
  }

  @override
  Future<RiderProfileDetails?> fetchRiderProfile() async {
    try {
      final client = _requireClient();
      final uid = _requireRiderId(client);

      final profileRow = await client
          .from('profiles')
          .select('id, full_name, phone, role, is_active, created_at')
          .eq('id', uid)
          .maybeSingle();
      if (profileRow == null) return null;

      Map<String, dynamic>? riderRow;
      try {
        final rawRider = await client
            .from('rider_profiles')
            .select(
              'id, employee_code, vehicle_info, availability_status, created_at, updated_at',
            )
            .eq('id', uid)
            .maybeSingle();
        if (rawRider != null) {
          riderRow = Map<String, dynamic>.from(rawRider);
        }
      } catch (e) {
        debugPrint('Optional rider_profiles query returned error: $e');
      }

      return RiderProfileDetails.fromMaps(
        profile: Map<String, dynamic>.from(profileRow),
        riderProfile: riderRow,
      );
    } catch (e) {
      _rethrowFriendly(e, 'Unable to load your Rider profile right now.');
    }
  }

  @override
  Future<RiderRouteSnapshot> fetchTodayRouteSnapshot() async {
    try {
      final client = _requireClient();
      final uid = _requireRiderId(client);

      final settingsFuture = fetchOperationalSettings();
      final profileFuture = fetchRiderProfile();

      final todayIso = RiderIstTimeUtils.formatIsoDate(
        RiderIstTimeUtils.todayIst(),
      );

      final routeRows = await client
          .from('delivery_routes')
          .select(
            'id, delivery_date, rider_id, status, created_at, updated_at, cancelled_at',
          )
          .eq('rider_id', uid)
          .eq('delivery_date', todayIso)
          .order('created_at', ascending: false);

      final parsedRoutes = routeRows
          .map((r) => RiderRouteSummary.fromMap(Map<String, dynamic>.from(r)))
          .toList();

      RiderRouteSummary? activeRoute;
      for (final r in parsedRoutes) {
        if (!r.isCancelled) {
          activeRoute = r;
          break;
        }
      }

      final offlineRows = await client
          .from('offline_delivery_events')
          .select(
            'id, rider_id, stop_id, client_event_id, outcome, failure_reason, failure_note, device_recorded_at, received_at, latitude, longitude, proof_photo_path, verification_note, reconciliation_status, decision_by, decision_at, decision_reason, delivery_record_id',
          )
          .eq('rider_id', uid)
          .order('received_at', ascending: false)
          .limit(100);

      final offlineEvents = offlineRows
          .map(
            (r) =>
                RiderOfflineServerEvent.fromMap(Map<String, dynamic>.from(r)),
          )
          .toList();

      final latestOfflineByStop = <String, RiderOfflineServerEvent>{};
      for (final ev in offlineEvents) {
        latestOfflineByStop.putIfAbsent(ev.stopId, () => ev);
      }

      var stops = <RiderRouteStop>[];
      if (activeRoute != null) {
        final stopRows = await client
            .from('delivery_route_stops')
            .select(
              'id, route_id, daily_order_id, sequence_no, released_at, created_at, '
              'daily_orders(id, consumer_id, product_id, delivery_address_id, source, delivery_date, quantity, unit_price_paise, total_amount_paise, delivery_address_snapshot, status, amount_due_paise, payment_status, created_at, '
              'products(id, product_name, description, category, unit, price_paise, image_url)), '
              'delivery_records(id, stop_id, rider_id, outcome, failure_reason, failure_note, recorded_at, latitude, longitude, proof_photo_path, client_request_id)',
            )
            .eq('route_id', activeRoute.id)
            .order('sequence_no', ascending: true);

        stops = stopRows.map((row) {
          final map = Map<String, dynamic>.from(row);
          final stopId = map['id']?.toString() ?? '';
          return RiderRouteStop.fromMap(
            map,
            offlineEvent: latestOfflineByStop[stopId],
          );
        }).toList()..sort((a, b) => a.sequenceNo.compareTo(b.sequenceNo));
      }

      final results = await Future.wait([settingsFuture, profileFuture]);
      return RiderRouteSnapshot(
        profile: results[1] as RiderProfileDetails?,
        settings: results[0] as RiderOperationalSettings,
        route: activeRoute,
        stops: stops,
        offlineEvents: offlineEvents,
      );
    } catch (e) {
      _rethrowFriendly(e, "Unable to load today's route from server.");
    }
  }

  @override
  Future<List<RiderHistoryEntry>> fetchDeliveryHistory({
    required DateTime startDateIst,
    required DateTime endDateIst,
  }) async {
    try {
      final client = _requireClient();
      final uid = _requireRiderId(client);

      // Convert IST calendar boundaries [startDate 00:00:00+05:30 .. endDate+1 00:00:00+05:30) to UTC.
      final startUtc = DateTime.utc(
        startDateIst.year,
        startDateIst.month,
        startDateIst.day,
      ).subtract(RiderIstTimeUtils.istOffset);
      final endExclusiveUtc = DateTime.utc(
        endDateIst.year,
        endDateIst.month,
        endDateIst.day + 1,
      ).subtract(RiderIstTimeUtils.istOffset);

      final rows = await client
          .from('delivery_records')
          .select(
            'id, stop_id, rider_id, outcome, failure_reason, failure_note, recorded_at, latitude, longitude, proof_photo_path, client_request_id, '
            'delivery_route_stops(id, route_id, daily_order_id, sequence_no, released_at, '
            'daily_orders(id, product_id, delivery_date, quantity, delivery_address_snapshot, status, payment_status, amount_due_paise, '
            'products(id, product_name, category, unit)))',
          )
          .eq('rider_id', uid)
          .gte('recorded_at', startUtc.toIso8601String())
          .lt('recorded_at', endExclusiveUtc.toIso8601String())
          .order('recorded_at', ascending: false)
          .limit(150);

      final offlineRows = await client
          .from('offline_delivery_events')
          .select('delivery_record_id, reconciliation_status')
          .eq('rider_id', uid)
          .not('delivery_record_id', 'is', null);

      final reconciliationByRecordId = <String, String>{};
      for (final r in offlineRows) {
        final recId = r['delivery_record_id']?.toString();
        final status = r['reconciliation_status']?.toString();
        if (recId != null && status != null) {
          reconciliationByRecordId[recId] = status;
        }
      }

      return rows.map((raw) {
        final map = Map<String, dynamic>.from(raw);
        final id = map['id']?.toString() ?? '';
        return RiderHistoryEntry.fromMap(
          map,
          reconciliationStatus: reconciliationByRecordId[id],
        );
      }).toList();
    } catch (e) {
      _rethrowFriendly(e, 'Unable to load delivery history right now.');
    }
  }

  @override
  Future<String> uploadProofPhoto({
    required String stopId,
    required String clientRequestId,
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    try {
      final client = _requireClient();
      final uid = _requireRiderId(client);
      final todayIso = RiderIstTimeUtils.formatIsoDate(
        RiderIstTimeUtils.todayIst(),
      );
      final ext = _safeExtension(fileName);
      final objectPath = '$uid/$todayIso/${stopId}_$clientRequestId.$ext';

      await client.storage
          .from(proofBucketName)
          .uploadBinary(
            objectPath,
            bytes,
            fileOptions: FileOptions(contentType: mimeType, upsert: false),
          );
      return objectPath;
    } catch (e) {
      _rethrowFriendly(e, 'Unable to upload proof photo right now.');
    }
  }

  String _safeExtension(String fileName) {
    final dot = fileName.lastIndexOf('.');
    if (dot != -1 && dot < fileName.length - 1) {
      final raw = fileName.substring(dot + 1).toLowerCase();
      if (raw == 'jpg' || raw == 'jpeg' || raw == 'png' || raw == 'webp') {
        return raw;
      }
    }
    return 'jpg';
  }

  @override
  Future<RiderSubmitDeliveryResult> submitDeliveryOnline({
    required String stopId,
    required String clientRequestId,
    required RiderDeliveryOutcome outcome,
    String? failureReason,
    String? failureNote,
    double? latitude,
    double? longitude,
    String? proofPhotoPath,
  }) async {
    try {
      final client = _requireClient();
      _requireRiderId(client);

      final params = <String, dynamic>{
        'p_stop_id': stopId,
        'p_client_request_id': clientRequestId,
        'p_outcome': outcome.apiValue,
        if (failureReason != null && failureReason.trim().isNotEmpty)
          'p_failure_reason': failureReason.trim(),
        if (failureNote != null && failureNote.trim().isNotEmpty)
          'p_failure_note': failureNote.trim(),
        if (latitude != null && longitude != null) ...{
          'p_latitude': latitude,
          'p_longitude': longitude,
        },
        if (proofPhotoPath != null && proofPhotoPath.trim().isNotEmpty)
          'p_proof_photo_path': proofPhotoPath.trim(),
      };

      final response = await client.rpc(
        'rider_submit_delivery',
        params: params,
      );

      final map = _extractRpcMap(response);
      final resolvedOutcome =
          RiderDeliveryOutcome.tryParse(map['outcome']?.toString()) ?? outcome;
      final resolvedReason = map['failure_reason']?.toString() ?? failureReason;
      final lockoutRejected =
          map['locked_out'] == true ||
          RiderFailureReason.isMissedDeliveryWindow(resolvedReason) ||
          (map['message']?.toString().toLowerCase().contains('lockout') ??
              false);

      return RiderSubmitDeliveryResult(
        outcome: resolvedOutcome,
        recordId: (map['delivery_record_id'] ?? map['id'])?.toString(),
        recordedAt: RiderIstTimeUtils.parseTimestamp(
          map['recorded_at']?.toString(),
        ),
        failureReason: resolvedReason,
        isLockoutRejected: lockoutRejected,
        message: map['message']?.toString(),
      );
    } catch (e) {
      _rethrowFriendly(e, 'Unable to submit delivery update right now.');
    }
  }

  @override
  Future<RiderOfflineSyncResult> syncOfflineEvent({
    required RiderLocalQueuedEvent event,
  }) async {
    try {
      final client = _requireClient();
      _requireRiderId(client);

      final params = <String, dynamic>{
        'p_client_event_id': event.clientEventId,
        'p_stop_id': event.stopId,
        'p_outcome': event.outcome.apiValue,
        'p_device_recorded_at': event.deviceRecordedAtUtc
            .toUtc()
            .toIso8601String(),
        if (event.failureReason != null &&
            event.failureReason!.trim().isNotEmpty)
          'p_failure_reason': event.failureReason!.trim(),
        if (event.failureNote != null && event.failureNote!.trim().isNotEmpty)
          'p_failure_note': event.failureNote!.trim(),
        if (event.latitude != null && event.longitude != null) ...{
          'p_latitude': event.latitude,
          'p_longitude': event.longitude,
        },
        if (event.uploadedProofPhotoPath != null &&
            event.uploadedProofPhotoPath!.trim().isNotEmpty)
          'p_proof_photo_path': event.uploadedProofPhotoPath!.trim(),
        'p_evidence_metadata': event.evidenceMetadata,
      };

      final response = await client.rpc(
        'rider_sync_offline_delivery_event',
        params: params,
      );

      final map = _extractRpcMap(response);
      final recStatus =
          (map['reconciliation_status'] ?? map['status'] ?? 'pending')
              .toString();
      final decisionReason =
          (map['decision_reason'] ?? map['verification_note'] ?? map['message'])
              ?.toString();
      final deliveryRecordId = map['delivery_record_id']?.toString();

      final lowerStatus = recStatus.toLowerCase();
      final lowerReason = (decisionReason ?? '').toLowerCase();
      final isConflict =
          map['conflict'] == true ||
          map['locked_out'] == true ||
          lowerStatus.contains('reject') ||
          lowerStatus.contains('conflict') ||
          lowerStatus.contains('lockout') ||
          lowerReason.contains('lockout') ||
          lowerReason.contains('missed delivery window');

      return RiderOfflineSyncResult(
        reconciliationStatus: recStatus,
        eventId: (map['event_id'] ?? map['id'])?.toString(),
        deliveryRecordId: deliveryRecordId,
        decisionReason: decisionReason,
        receivedAt: RiderIstTimeUtils.parseTimestamp(
          map['received_at']?.toString(),
        ),
        isConflictOrLockout: isConflict,
      );
    } catch (e) {
      final translated = _translateError(
        e,
        'Unable to synchronize offline delivery event right now.',
      );
      if (translated.isLockout || translated.isConflict) {
        return RiderOfflineSyncResult(
          reconciliationStatus: translated.isLockout
              ? 'lockout_rejected'
              : 'conflict',
          decisionReason: translated.message,
          isConflictOrLockout: true,
        );
      }
      throw translated;
    }
  }

  Map<String, dynamic> _extractRpcMap(dynamic response) {
    if (response is Map<String, dynamic>) return response;
    if (response is Map) return Map<String, dynamic>.from(response);
    if (response is List && response.isNotEmpty) {
      final first = response.first;
      if (first is Map<String, dynamic>) return first;
      if (first is Map) return Map<String, dynamic>.from(first);
    }
    return const <String, dynamic>{};
  }
}
