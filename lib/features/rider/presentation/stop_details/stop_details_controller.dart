import 'dart:async';

import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/routes/app_routes.dart';
import '../../data/rider_repository.dart';
import '../../models/rider_models.dart';
import '../../services/rider_map_launcher_service.dart';
import '../../services/rider_offline_queue_service.dart';
import '../dashboard/dashboard_controller.dart';
import '../widgets/rider_map_error_dialog.dart';

class RiderStopDetailsController extends GetxController {
  RiderStopDetailsController({
    RiderMapLauncherService? mapLauncherService,
    RiderRepository? repository,
    RiderOfflineQueueService? offlineQueueService,
  }) : _injectedMapLauncher = mapLauncherService,
       _injectedRepository = repository,
       _injectedQueue = offlineQueueService;

  final RiderMapLauncherService? _injectedMapLauncher;
  final RiderRepository? _injectedRepository;
  final RiderOfflineQueueService? _injectedQueue;

  RiderRepository get _repository =>
      _injectedRepository ?? RiderRepositoryResolver.resolve();
  RiderOfflineQueueService get _offlineQueue =>
      _injectedQueue ?? RiderOfflineQueueResolver.resolve();
  RiderMapLauncherService get _mapLauncher =>
      _injectedMapLauncher ??
      (Get.isRegistered<RiderMapLauncherService>()
          ? Get.find<RiderMapLauncherService>()
          : RiderMapLauncherService());

  final Rxn<RiderRouteStop> stop = Rxn<RiderRouteStop>();
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();
  final RxString lockoutDisplay = '07:00 AM IST (Asia/Kolkata)'.obs;

  late final String _stopId;

  RiderLocalQueuedEvent? get queuedEvent {
    final _ = _offlineQueue.items.length;
    final currentStopId = stop.value?.stopId ?? _stopId;
    if (currentStopId.isEmpty) return null;
    return _offlineQueue.latestEventForStop(currentStopId);
  }

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is RiderRouteStop) {
      stop.value = arg;
      _stopId = arg.stopId;
    } else if (arg is String) {
      _stopId = arg;
      unawaited(refreshStop());
    } else {
      _stopId = '';
      errorMessage.value = 'No stop was selected.';
    }

    if (Get.isRegistered<RiderDashboardController>()) {
      final dash = Get.find<RiderDashboardController>();
      final settings = dash.routeSnapshot.value?.settings;
      if (settings != null) {
        lockoutDisplay.value = settings.lockoutDisplay;
      }
    }
  }

  Future<void> refreshStop() async {
    if (_stopId.isEmpty) return;
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final snapshot = await _repository.fetchTodayRouteSnapshot();
      lockoutDisplay.value = snapshot.settings.lockoutDisplay;
      await _offlineQueue.applyServerReconciliation(snapshot.offlineEvents);
      if (Get.isRegistered<RiderDashboardController>()) {
        Get.find<RiderDashboardController>().routeSnapshot.value = snapshot;
      }
      final matched = snapshot.stops.where((s) => s.stopId == _stopId).toList();
      if (matched.isNotEmpty) {
        stop.value = matched.first;
      } else if (stop.value == null) {
        errorMessage.value =
            'Stop details could not be found in today\'s route.';
      }
    } on RiderApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unable to refresh stop details right now.';
    } finally {
      isLoading.value = false;
    }
  }

  void backToTodaysRoute() => Get.back<void>();

  Future<void> openDeliveryActions() async {
    final current = stop.value;
    if (current == null) return;
    await Get.toNamed(AppRoutes.riderDeliveryActions, arguments: current);
    await refreshStop();
  }

  Future<void> callCustomer() async {
    final phone = stop.value?.customerPhone?.trim();
    if (phone == null || phone.isEmpty) return;
    final uri = Uri(scheme: 'tel', path: phone);
    try {
      await launchUrl(uri);
    } catch (_) {
      Get.snackbar('Dialer Unavailable', 'Customer phone: $phone');
    }
  }

  Future<void> openInMaps() async {
    final current = stop.value;
    if (current == null) return;
    final result = await _mapLauncher.openDirections(
      address: current.formattedAddress,
      latitude: current.latitude,
      longitude: current.longitude,
    );

    if (!result.launched) {
      RiderMapErrorDialog.show(
        address: current.formattedAddress,
        errorMessage:
            result.errorMessage ??
            'No map application could be opened on this device.',
      );
    }
  }
}
