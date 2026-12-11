import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import 'package:worli_dairy_app/app/app_router.dart';
import 'package:worli_dairy_app/core/routes/app_routes.dart';
import 'package:worli_dairy_app/core/services/shared_pref_service.dart';
import 'package:worli_dairy_app/core/theme/theme.dart';
import 'package:worli_dairy_app/features/authentication/auth_models.dart';
import 'package:worli_dairy_app/features/authentication/auth_session_service.dart';
import 'package:worli_dairy_app/features/rider/data/rider_repository.dart';
import 'package:worli_dairy_app/features/rider/models/rider_models.dart';
import 'package:worli_dairy_app/features/rider/presentation/dashboard/dashboard_screen.dart';
import 'package:worli_dairy_app/features/rider/presentation/delivery_actions/delivery_actions_controller.dart';
import 'package:worli_dairy_app/features/rider/presentation/delivery_actions/delivery_actions_screen.dart';
import 'package:worli_dairy_app/features/rider/presentation/pending_sync/pending_sync_screen.dart';
import 'package:worli_dairy_app/features/rider/presentation/proof_of_delivery/proof_of_delivery_controller.dart';
import 'package:worli_dairy_app/features/rider/presentation/proof_of_delivery/proof_of_delivery_screen.dart';
import 'package:worli_dairy_app/features/rider/services/rider_connectivity_service.dart';
import 'package:worli_dairy_app/features/rider/services/rider_device_capture_service.dart';
import 'package:worli_dairy_app/features/rider/services/rider_offline_queue_service.dart';

class FakeRiderRepository implements RiderRepository {
  @override
  String? currentUserId = 'rider-1';

  RiderOperationalSettings settingsToReturn = const RiderOperationalSettings();
  RiderProfileDetails? profileToReturn = const RiderProfileDetails(
    profileId: 'rider-1',
    fullName: 'Vikram Pawar',
    phone: '+919820011223',
    role: 'rider',
    isActive: true,
    employeeCode: 'RDR-101',
    availabilityStatus: 'available',
  );

  RiderRouteSnapshot? snapshotToReturn;
  Object? snapshotError;
  Completer<RiderRouteSnapshot>? snapshotCompleter;

  List<RiderHistoryEntry> historyToReturn = [];
  Object? historyError;

  String uploadedPathToReturn = 'rider-1/2026-12-11/stop-1_req-1.jpg';
  Object? uploadError;
  int uploadCalls = 0;

  RiderSubmitDeliveryResult submitResultToReturn =
      const RiderSubmitDeliveryResult(
        outcome: RiderDeliveryOutcome.delivered,
        recordId: 'rec-1',
      );
  Object? submitError;
  final List<Map<String, dynamic>> submittedOnlinePayloads = [];

  final List<RiderLocalQueuedEvent> syncedOfflineEvents = [];
  final List<String> invokedOperations = [];
  RiderOfflineSyncResult Function(RiderLocalQueuedEvent event)?
  syncOfflineHandler;
  Object? syncOfflineError;

  @override
  Future<RiderOperationalSettings> fetchOperationalSettings() async =>
      settingsToReturn;

  @override
  Future<RiderProfileDetails?> fetchRiderProfile() async => profileToReturn;

  @override
  Future<RiderRouteSnapshot> fetchTodayRouteSnapshot() async {
    invokedOperations.add('fetchTodayRouteSnapshot');
    if (snapshotCompleter != null) {
      return snapshotCompleter!.future;
    }
    if (snapshotError != null) throw snapshotError!;
    return snapshotToReturn ??
        RiderRouteSnapshot(
          profile: profileToReturn,
          settings: settingsToReturn,
          route: null,
          stops: const [],
          offlineEvents: const [],
        );
  }

  @override
  Future<List<RiderHistoryEntry>> fetchDeliveryHistory({
    required DateTime startDateIst,
    required DateTime endDateIst,
  }) async {
    invokedOperations.add('fetchDeliveryHistory');
    if (historyError != null) throw historyError!;
    return historyToReturn;
  }

  @override
  Future<String> uploadProofPhoto({
    required String stopId,
    required String clientRequestId,
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    uploadCalls++;
    invokedOperations.add('storage:delivery-proof:upload');
    if (uploadError != null) throw uploadError!;
    return uploadedPathToReturn;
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
    invokedOperations.add('rpc:rider_submit_delivery');
    submittedOnlinePayloads.add({
      'p_stop_id': stopId,
      'p_client_request_id': clientRequestId,
      'p_outcome': outcome.apiValue,
      'p_failure_reason': failureReason,
      'p_failure_note': failureNote,
      'p_latitude': latitude,
      'p_longitude': longitude,
      'p_proof_photo_path': proofPhotoPath,
    });
    if (submitError != null) throw submitError!;
    return submitResultToReturn;
  }

  @override
  Future<RiderOfflineSyncResult> syncOfflineEvent({
    required RiderLocalQueuedEvent event,
  }) async {
    invokedOperations.add('rpc:rider_sync_offline_delivery_event');
    syncedOfflineEvents.add(event);
    if (syncOfflineError != null) throw syncOfflineError!;
    if (syncOfflineHandler != null) {
      return syncOfflineHandler!(event);
    }
    return RiderOfflineSyncResult(
      reconciliationStatus: 'pending',
      eventId: 'srv-${event.clientEventId}',
      receivedAt: DateTime.utc(2026, 12, 11, 1, 10),
    );
  }
}

class FakeRiderCaptureService implements RiderDeviceCaptureService {
  RiderPickedPhotoProof? photoToReturn;
  Object? photoError;
  Uint8List bytesToRead = Uint8List.fromList([1, 2, 3, 4]);

  RiderCapturedGpsProof? gpsToReturn;
  Object? gpsError;

  @override
  Future<RiderPickedPhotoProof?> pickPhoto({required bool fromCamera}) async {
    if (photoError != null) throw photoError!;
    return photoToReturn;
  }

  @override
  Future<Uint8List> readPhotoBytes(String localFilePath) async {
    return bytesToRead;
  }

  @override
  Future<RiderCapturedGpsProof> captureGpsLocation() async {
    if (gpsError != null) throw gpsError!;
    return gpsToReturn ??
        RiderCapturedGpsProof(
          latitude: 19.0176,
          longitude: 72.8162,
          accuracyMeters: 9.5,
          capturedAtUtc: DateTime.utc(2026, 12, 11, 1, 0),
        );
  }
}

RiderRouteStop _makeStop({
  required String stopId,
  required int sequenceNo,
  String orderStatus = 'placed',
  RiderOrderPaymentStatus paymentStatus = RiderOrderPaymentStatus.pending,
  String productName = 'Cow Milk',
  String unit = '500 ml',
  int quantity = 2,
  String customerName = 'Meera Patil',
  DateTime? releasedAt,
  RiderDeliveryRecord? deliveryRecord,
}) {
  return RiderRouteStop(
    stopId: stopId,
    routeId: 'route-1',
    dailyOrderId: 'order-$stopId',
    sequenceNo: sequenceNo,
    orderStatus: orderStatus,
    paymentStatus: paymentStatus,
    amountDuePaise: paymentStatus == RiderOrderPaymentStatus.pending ? 6000 : 0,
    orderSource: 'subscription',
    productId: 'prod-${productName.toLowerCase().replaceAll(' ', '_')}',
    productName: productName,
    productUnit: unit,
    quantity: quantity,
    customerName: customerName,
    customerPhone: '+919820012345',
    formattedAddress: 'Flat 201, Sea View, Worli, Mumbai 400018',
    deliveryInstructions: 'Keep in milk bag outside door',
    latitude: 19.017,
    longitude: 72.816,
    releasedAt: releasedAt,
    deliveryDate: DateTime(2026, 12, 11),
    deliveryRecord: deliveryRecord,
  );
}

Widget _buildTestApp({String initialRoute = AppRoutes.riderNavigation}) {
  return Sizer(
    builder: (_, _, _) => GetMaterialApp(
      theme: AppTheme.lightTheme,
      initialRoute: initialRoute,
      getPages: AppRouter.buildPages(),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeRiderRepository fakeRepo;
  late FakeRiderCaptureService fakeCapture;
  late RiderConnectivityService fakeConnectivity;
  late RiderOfflineQueueService queueService;

  setUp(() async {
    Get.reset();
    SharedPreferences.setMockInitialValues({});
    await SharedPrefService.init();

    fakeRepo = FakeRiderRepository();
    fakeCapture = FakeRiderCaptureService();
    fakeConnectivity = RiderConnectivityService(
      checkOnlineOverride: () async => fakeConnectivity.isOnline.value,
      initialOnline: true,
    );
    queueService = RiderOfflineQueueService(
      repository: fakeRepo,
      connectivityService: fakeConnectivity,
      captureService: fakeCapture,
    );

    Get.put<AuthSessionService>(AuthSessionService(), permanent: true);
    Get.put<RiderRepository>(fakeRepo, permanent: true);
    Get.put<RiderDeviceCaptureService>(fakeCapture, permanent: true);
    Get.put<RiderConnectivityService>(fakeConnectivity, permanent: true);
    Get.put<RiderOfflineQueueService>(queueService, permanent: true);
  });

  tearDown(() {
    Get.reset();
  });

  group('Rider Models, Ordering & Load Summary Calculations', () {
    test(
      'parses route stop JSON with snapshot, product, payment, and record',
      () {
        final stop = RiderRouteStop.fromMap({
          'id': 'stop-uuid-1',
          'route_id': 'route-uuid-1',
          'daily_order_id': 'order-uuid-1',
          'sequence_no': 2,
          'released_at': null,
          'daily_orders': {
            'id': 'order-uuid-1',
            'consumer_id': 'cons-1',
            'product_id': 'prod-cow',
            'source': 'subscription',
            'delivery_date': '2026-12-11',
            'quantity': 3,
            'amount_due_paise': 9000,
            'payment_status': 'pending',
            'status': 'placed',
            'delivery_address_snapshot': {
              'recipient_name': 'Asha Kulkarni',
              'phone': '+919820199999',
              'address_line': 'Plot 14, Shivaji Park',
              'city': 'Mumbai',
              'state': 'Maharashtra',
              'postal_code': '400028',
              'latitude': 19.027,
              'longitude': 72.838,
              'delivery_instructions': 'Ring once',
            },
            'products': {
              'id': 'prod-cow',
              'product_name': 'Cow Milk',
              'unit': '500 ml',
              'category': 'Milk',
            },
          },
          'delivery_records': [
            {
              'id': 'rec-1',
              'stop_id': 'stop-uuid-1',
              'rider_id': 'rider-1',
              'outcome': 'not_delivered',
              'failure_reason': 'missed delivery window',
              'recorded_at': '2026-12-11T01:35:00Z',
              'client_request_id': 'req-123',
            },
          ],
        });

        expect(stop.sequenceNo, 2);
        expect(stop.customerName, 'Asha Kulkarni');
        expect(stop.customerPhone, '+919820199999');
        expect(stop.formattedAddress, contains('Plot 14, Shivaji Park'));
        expect(stop.productName, 'Cow Milk');
        expect(stop.productUnit, '500 ml');
        expect(stop.quantity, 3);
        expect(stop.paymentStatus, RiderOrderPaymentStatus.pending);
        expect(stop.fulfillmentStatus, RiderStopFulfillmentStatus.notDelivered);
        expect(stop.isMissedDeliveryWindow, isTrue);
        expect(stop.latitude, 19.027);
        expect(stop.longitude, 72.838);
      },
    );

    test('load summary groups by product+unit and excludes cancelled & released stops', () {
      final stops = [
        _makeStop(
          stopId: 's1',
          sequenceNo: 1,
          productName: 'Cow Milk',
          unit: '500 ml',
          quantity: 2,
        ),
        _makeStop(
          stopId: 's2',
          sequenceNo: 2,
          productName: 'Cow Milk',
          unit: '500 ml',
          quantity: 3,
        ),
        _makeStop(
          stopId: 's3',
          sequenceNo: 3,
          orderStatus: 'cancelled',
          productName: 'Cow Milk',
          unit: '500 ml',
          quantity: 5,
        ),
        _makeStop(
          stopId: 's4',
          sequenceNo: 4,
          releasedAt: DateTime.utc(2026, 12, 11, 0, 10),
          productName: 'Paneer',
          unit: '200 g',
          quantity: 4,
        ),
        _makeStop(
          stopId: 's5',
          sequenceNo: 5,
          productName: 'Curd',
          unit: '500 g',
          quantity: 1,
        ),
      ];

      final calc = RiderLoadCalculationResult.fromStops(stops);
      expect(calc.eligibleStopCount, 3);
      expect(calc.excludedStopCount, 2);
      expect(calc.totalUnits, 6);
      expect(calc.distinctProducts, 2);
      expect(calc.hasIncompleteData, isFalse);

      final cow = calc.items.firstWhere((e) => e.productName == 'Cow Milk');
      expect(cow.totalQuantity, 5);
      expect(cow.stopCount, 2);
    });

    test('load summary flags incomplete backend product/unit data cleanly', () {
      final calc = RiderLoadCalculationResult.fromStops([
        _makeStop(
          stopId: 's1',
          sequenceNo: 1,
          productName: '',
          unit: '',
          quantity: 0,
        ),
      ]);
      expect(calc.hasIncompleteData, isTrue);
      expect(calc.incompleteDataReason, isNotNull);
    });
  });

  group('Rider Role Guards & Navigation', () {
    testWidgets(
      'Consumer cannot open Rider routes and Rider is blocked from Consumer/Admin',
      (tester) async {
        final session = Get.find<AuthSessionService>();

        // Consumer session blocked from Rider route.
        session.setSession(
          const AuthUser(
            id: 'cons-1',
            name: 'Consumer User',
            phone: '+919876543210',
            role: UserRole.consumer,
            isActive: true,
          ),
        );
        expect(
          RoleGuardMiddleware(requiredRole: UserRole.rider)
              .redirect(AppRoutes.riderNavigation)
              ?.name,
          AppRoutes.consumerNavigation,
        );

        // Rider session blocked from Consumer & Admin routes, allowed on Rider route.
        session.setSession(
          const AuthUser(
            id: 'rider-1',
            name: 'Vikram Pawar',
            phone: '+919820011223',
            role: UserRole.rider,
            isActive: true,
          ),
        );
        expect(
          RoleGuardMiddleware(requiredRole: UserRole.rider)
              .redirect(AppRoutes.riderNavigation),
          isNull,
        );
        expect(
          RoleGuardMiddleware(requiredRole: UserRole.consumer)
              .redirect(AppRoutes.consumerNavigation)
              ?.name,
          AppRoutes.riderNavigation,
        );
        expect(
          AdminAuthMiddleware().redirect(AppRoutes.adminDashboard)?.name,
          AppRoutes.riderNavigation,
        );
      },
    );
  });

  group('Rider Delivery Submission, Payment Separation & Lockout', () {
    test('Delivered submission uploads photo proof to delivery-proof and invokes RPC without wallet debit', () async {
      final stop = _makeStop(
        stopId: 'stop-1',
        sequenceNo: 1,
        paymentStatus: RiderOrderPaymentStatus.pending,
      );
      expect(stop.isEligibleForDelivery, isTrue);

      fakeCapture.photoToReturn = RiderPickedPhotoProof(
        localFilePath: '/tmp/proof.jpg',
        fileName: 'proof.jpg',
        bytes: Uint8List.fromList([10, 20, 30]),
        mimeType: 'image/jpeg',
        sourceLabel: 'Camera Photo',
      );
      fakeRepo.submitResultToReturn = RiderSubmitDeliveryResult(
        outcome: RiderDeliveryOutcome.delivered,
        recordId: 'rec-100',
        recordedAt: DateTime.utc(2026, 12, 11, 1, 5),
      );

      final controller = Get.put(
        RiderProofOfDeliveryController(
          repository: fakeRepo,
          connectivityService: fakeConnectivity,
          captureService: fakeCapture,
          offlineQueueService: queueService,
        ),
      );
      controller.stop.value = stop;

      await controller.capturePhoto(fromCamera: true);
      expect(controller.isReadyToSubmit, isTrue);

      await controller.submitDeliveredWithProof();

      expect(fakeRepo.uploadCalls, 1);
      expect(fakeRepo.submittedOnlinePayloads.length, 1);
      final payload = fakeRepo.submittedOnlinePayloads.first;
      expect(payload['p_stop_id'], 'stop-1');
      expect(payload['p_outcome'], 'delivered');
      expect(payload['p_proof_photo_path'], fakeRepo.uploadedPathToReturn);
      expect(controller.isServerConfirmed.value, isTrue);
      // Verify zero wallet/payment RPCs invoked.
      expect(
        fakeRepo.invokedOperations.any((op) => op.contains('wallet')),
        isFalse,
      );
    });

    test('Not Delivered submission uses exact backend reason and handles 07:00 IST lockout', () async {
      final stop = _makeStop(stopId: 'stop-2', sequenceNo: 2);
      final controller = Get.put(
        RiderDeliveryActionsController(
          repository: fakeRepo,
          connectivityService: fakeConnectivity,
          offlineQueueService: queueService,
        ),
      );
      controller.stop.value = stop;

      // Mandatory reason check when offline queue called directly without reason.
      expect(
        () => queueService.enqueueStopAction(
          stop: stop,
          outcome: RiderDeliveryOutcome.notDelivered,
          failureReason: '',
        ),
        throwsA(isA<RiderApiException>()),
      );

      // Valid online submission uses exact schema value `'gate locked'`.
      await controller.submitNotDelivered(
        reason: RiderFailureReason.gateLocked,
        note: 'Main compound locked',
      );
      expect(
        fakeRepo.submittedOnlinePayloads.last['p_outcome'],
        'not_delivered',
      );
      expect(
        fakeRepo.submittedOnlinePayloads.last['p_failure_reason'],
        'gate locked',
      );

      // Server 07:00 IST lockout rejection shows lockout card state.
      fakeRepo.submitError = const RiderApiException(
        'Delivery window closed after 07:00 AM IST. Missed delivery window recorded.',
        isLockout: true,
        isConflict: true,
      );
      await controller.submitNotDelivered(
        reason: RiderFailureReason.customerUnavailable,
      );
      expect(controller.isServerLockoutActive, isTrue);
      expect(controller.canPerformDeliveryAction, isFalse);
      expect(controller.lockoutServerMessage.value, contains('07:00'));
    });

    test(
      'Camera/permission error prevents submission and surfaces clear error',
      () async {
        final stop = _makeStop(stopId: 'stop-3', sequenceNo: 3);
        fakeCapture.photoError = const RiderCaptureException(
          'Camera permission denied.',
          isPermissionDenied: true,
        );

        final controller = Get.put(
          RiderProofOfDeliveryController(
            repository: fakeRepo,
            connectivityService: fakeConnectivity,
            captureService: fakeCapture,
            offlineQueueService: queueService,
          ),
        );
        controller.stop.value = stop;

        await controller.capturePhoto(fromCamera: true);
        expect(controller.isReadyToSubmit, isFalse);
        expect(
          controller.errorMessage.value,
          contains('Camera permission denied'),
        );
        expect(fakeRepo.submittedOnlinePayloads, isEmpty);
      },
    );
  });

  group('Rider Offline Queue, Idempotency & Server Reconciliation', () {
    test('persists queued events, preserves clientEventId across retries, and prevents duplicates', () async {
      final stop = _makeStop(stopId: 'stop-off-1', sequenceNo: 1);
      final gps = RiderCapturedGpsProof(
        latitude: 19.018,
        longitude: 72.819,
        accuracyMeters: 8,
        capturedAtUtc: DateTime.utc(2026, 12, 11, 1, 20),
      );

      final queued = await queueService.enqueueStopAction(
        stop: stop,
        outcome: RiderDeliveryOutcome.delivered,
        gpsProof: gps,
      );
      final originalEventId = queued.clientEventId;

      // Duplicate queue attempt for same stop must be blocked.
      expect(
        () => queueService.enqueueStopAction(
          stop: stop,
          outcome: RiderDeliveryOutcome.delivered,
          gpsProof: gps,
        ),
        throwsA(isA<RiderApiException>()),
      );
      expect(queueService.items.length, 1);

      // Simulate restart by creating a new queue service reading from SharedPreferences.
      final reloadedQueue = RiderOfflineQueueService(
        repository: fakeRepo,
        connectivityService: fakeConnectivity,
        captureService: fakeCapture,
      );
      reloadedQueue.loadForRider('rider-1');
      expect(reloadedQueue.items.length, 1);
      expect(reloadedQueue.items.first.clientEventId, originalEventId);

      // First sync attempt fails transiently -> preserves failed status & original UUID.
      fakeRepo.syncOfflineError = const RiderApiException(
        'Temporary timeout',
        isNetworkError: true,
      );
      await reloadedQueue.syncPendingEvents();
      expect(reloadedQueue.items.first.syncStatus, RiderLocalSyncStatus.failed);
      expect(reloadedQueue.items.first.clientEventId, originalEventId);
      expect(reloadedQueue.items.first.retryCount, 1);

      // Second retry succeeds -> same clientEventId transmitted!
      fakeRepo.syncOfflineError = null;
      fakeRepo.syncOfflineHandler = (ev) => RiderOfflineSyncResult(
        reconciliationStatus: 'pending',
        eventId: 'srv-1',
        receivedAt: DateTime.utc(2026, 12, 11, 1, 25),
      );
      await reloadedQueue.syncPendingEvents();

      expect(fakeRepo.syncedOfflineEvents.length, 2);
      expect(fakeRepo.syncedOfflineEvents[0].clientEventId, originalEventId);
      expect(fakeRepo.syncedOfflineEvents[1].clientEventId, originalEventId);
      expect(
        reloadedQueue.items.first.syncStatus,
        RiderLocalSyncStatus.awaitingReconciliation,
      );

      // Server Admin reconciliation confirms delivery_record_id.
      await reloadedQueue.applyServerReconciliation([
        RiderOfflineServerEvent(
          id: 'srv-1',
          riderId: 'rider-1',
          stopId: stop.stopId,
          clientEventId: originalEventId,
          outcome: RiderDeliveryOutcome.delivered,
          reconciliationStatus: 'approved',
          deliveryRecordId: 'rec-final-1',
        ),
      ]);
      expect(reloadedQueue.items.first.syncStatus, RiderLocalSyncStatus.synced);
      expect(reloadedQueue.items.first.serverDeliveryRecordId, 'rec-final-1');
    });

    test('surfaces lockout conflict from server reconciliation without overwriting', () async {
      final stop = _makeStop(stopId: 'stop-lock-1', sequenceNo: 4);
      final queued = await queueService.enqueueStopAction(
        stop: stop,
        outcome: RiderDeliveryOutcome.delivered,
        gpsProof: RiderCapturedGpsProof(
          latitude: 19.01,
          longitude: 72.81,
          capturedAtUtc: DateTime.utc(2026, 12, 11, 1, 29),
        ),
      );

      fakeRepo.syncOfflineHandler = (_) => const RiderOfflineSyncResult(
        reconciliationStatus: 'lockout_rejected',
        decisionReason: 'Rejected: stop finalized as missed delivery window after 07:00 IST lockout.',
        isConflictOrLockout: true,
      );

      await queueService.syncPendingEvents();

      expect(queueService.items.first.clientEventId, queued.clientEventId);
      expect(
        queueService.items.first.syncStatus,
        RiderLocalSyncStatus.conflict,
      );
      expect(queueService.conflictCount, 1);
      expect(
        queueService.items.first.serverDecisionReason,
        contains('missed delivery window'),
      );
    });
  });

  group('Rider UI States: Loading, Empty, Error & Route Display', () {
    testWidgets(
      'displays loading shimmer, error retry, empty route, and ordered backend route stops',
      (tester) async {
        Get.find<AuthSessionService>().setSession(
          const AuthUser(
            id: 'rider-1',
            name: 'Vikram Pawar',
            phone: '+919820011223',
            role: UserRole.rider,
            isActive: true,
          ),
        );

        // 1. Loading state
        fakeRepo.snapshotCompleter = Completer<RiderRouteSnapshot>();
        await tester.pumpWidget(_buildTestApp());
        await tester.pump();
        expect(find.byType(RiderDashboardScreen), findsOneWidget);

        // 2. Complete with Error -> shows Error + Retry
        fakeRepo.snapshotCompleter!.completeError(
          const RiderApiException('Failed to fetch route'),
        );
        await tester.pumpAndSettle();
        expect(find.text("Couldn't Load Today's Route"), findsOneWidget);
        expect(find.text('Retry'), findsOneWidget);

        // 3. Retry returns Empty Route (`No route assigned`)
        fakeRepo.snapshotCompleter = null;
        fakeRepo.snapshotToReturn = RiderRouteSnapshot(
          profile: fakeRepo.profileToReturn,
          settings: fakeRepo.settingsToReturn,
          route: null,
          stops: const [],
          offlineEvents: const [],
        );
        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();
        expect(find.text('No route assigned'), findsOneWidget);

        // 4. Populate backend route with out-of-order stop inputs sorted cleanly + Load Summary + History
        fakeRepo.snapshotToReturn = RiderRouteSnapshot(
          profile: fakeRepo.profileToReturn,
          settings: fakeRepo.settingsToReturn,
          route: RiderRouteSummary(
            id: 'route-1',
            deliveryDate: DateTime(2026, 12, 11),
            riderId: 'rider-1',
            status: 'assigned',
          ),
          stops: [
            _makeStop(
              stopId: 's1',
              sequenceNo: 1,
              customerName: 'Ananya Rao',
              productName: 'Cow Milk',
              unit: '500 ml',
              quantity: 2,
            ),
            _makeStop(
              stopId: 's2',
              sequenceNo: 2,
              customerName: 'Ramesh Verma',
              productName: 'Fresh Curd',
              unit: '500 g',
              quantity: 1,
              deliveryRecord: RiderDeliveryRecord(
                id: 'rec-2',
                stopId: 's2',
                riderId: 'rider-1',
                outcome: RiderDeliveryOutcome.notDelivered,
                failureReason: 'missed delivery window',
                recordedAt: DateTime.utc(2026, 12, 11, 1, 35),
              ),
            ),
          ],
          offlineEvents: const [],
        );
        await tester.tap(find.byKey(const Key('todays_route_refresh_button')));
        await tester.pumpAndSettle();

        expect(find.text('Ananya Rao'), findsOneWidget);
        expect(find.text('Ramesh Verma'), findsOneWidget);
        expect(find.text('Missed delivery window'), findsNothing);
        expect(find.text('Reason: Missed delivery window'), findsOneWidget);
        expect(find.text('Total Stops'), findsOneWidget);

        // Switch to Offline mode -> Offline banner appears cleanly.
        fakeConnectivity.setOnlineForTest(false);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('dashboard_offline_banner')),
          findsOneWidget,
        );

        // Navigate to Pending Sync screen cleanly.
        await tester.tap(
          find.byKey(const Key('dashboard_open_pending_sync_button')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(RiderPendingSyncScreen), findsOneWidget);
        expect(find.text('Local Queue Empty'), findsOneWidget);
      },
    );

    testWidgets(
      'Delivery Actions disables Not Delivered continue until reason chosen and Proof screen blocks submit without proof',
      (tester) async {
        Get.find<AuthSessionService>().setSession(
          const AuthUser(
            id: 'rider-1',
            name: 'Vikram Pawar',
            phone: '+919820011223',
            role: UserRole.rider,
            isActive: true,
          ),
        );
        final stop = _makeStop(
          stopId: 'stop-ui-1',
          sequenceNo: 1,
          customerName: 'Kavita Sharma',
        );
        fakeRepo.snapshotToReturn = RiderRouteSnapshot(
          profile: fakeRepo.profileToReturn,
          settings: fakeRepo.settingsToReturn,
          route: RiderRouteSummary(
            id: 'route-1',
            deliveryDate: DateTime(2026, 12, 11),
            riderId: 'rider-1',
            status: 'assigned',
          ),
          stops: [stop],
          offlineEvents: const [],
        );

        await tester.pumpWidget(_buildTestApp());
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key('stop_view_details_stop-ui-1')),
        );
        await tester.tap(find.byKey(const Key('stop_view_details_stop-ui-1')));
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key('stop_details_delivery_actions_button')),
        );
        await tester.tap(
          find.byKey(const Key('stop_details_delivery_actions_button')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(RiderDeliveryActionsScreen), findsOneWidget);

        // Open Not Delivered sheet -> Continue disabled until reason is selected.
        await tester.ensureVisible(
          find.byKey(const Key('mark_as_not_delivered_button')),
        );
        await tester.tap(find.byKey(const Key('mark_as_not_delivered_button')));
        await tester.pumpAndSettle();
        expect(find.text('Select Not Delivered Reason'), findsOneWidget);

        // Tap Continue without selecting -> confirmation dialog should NOT open.
        await tester.tap(find.byKey(const Key('not_delivered_confirm_button')));
        await tester.pumpAndSettle();
        expect(find.text('Confirm Not Delivered'), findsNothing);

        // Close sheet and open Proof of Delivery -> Submit blocked when no proof attached.
        await tester.tap(find.byKey(const Key('not_delivered_cancel_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('mark_as_delivered_button')));
        await tester.pumpAndSettle();
        expect(find.byType(RiderProofOfDeliveryScreen), findsOneWidget);

        await tester.ensureVisible(
          find.byKey(const Key('submit_proof_button')),
        );
        await tester.tap(find.byKey(const Key('submit_proof_button')));
        await tester.pumpAndSettle();
        expect(find.text('Confirm Delivery & Proof'), findsNothing);
      },
    );
  });
}
