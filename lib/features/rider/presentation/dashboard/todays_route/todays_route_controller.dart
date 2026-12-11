import 'package:get/get.dart';

import '../../../../../core/routes/app_routes.dart';
import '../../../data/rider_repository.dart';
import '../../../models/rider_models.dart';
import '../../../services/rider_map_launcher_service.dart';
import '../../../services/rider_offline_queue_service.dart';
import '../../widgets/rider_map_error_dialog.dart';
import '../dashboard_controller.dart';

class RiderTodaysRouteController extends GetxController {
  RiderTodaysRouteController({
    RiderMapLauncherService? mapLauncherService,
    RiderRepository? repository,
    RiderOfflineQueueService? offlineQueueService,
  }) : _injectedMapLauncher = mapLauncherService,
       _injectedRepository = repository,
       _injectedQueue = offlineQueueService;

  final RiderMapLauncherService? _injectedMapLauncher;
  final RiderRepository? _injectedRepository;
  final RiderOfflineQueueService? _injectedQueue;

  RiderDashboardController? get _dashboard =>
      Get.isRegistered<RiderDashboardController>()
      ? Get.find<RiderDashboardController>()
      : null;

  RiderRepository get _repository =>
      _injectedRepository ?? RiderRepositoryResolver.resolve();
  RiderOfflineQueueService get _offlineQueue =>
      _injectedQueue ?? RiderOfflineQueueResolver.resolve();

  RiderMapLauncherService get _mapLauncher =>
      _injectedMapLauncher ??
      (Get.isRegistered<RiderMapLauncherService>()
          ? Get.find<RiderMapLauncherService>()
          : RiderMapLauncherService());

  final Rxn<RiderRouteSnapshot> _standaloneSnapshot = Rxn<RiderRouteSnapshot>();
  final RxBool _standaloneLoading = false.obs;
  final RxnString _standaloneError = RxnString();

  RiderRouteSnapshot? get snapshot =>
      _dashboard?.routeSnapshot.value ?? _standaloneSnapshot.value;

  bool get isLoading => _dashboard?.isLoading.value ?? _standaloneLoading.value;

  String? get errorMessage =>
      _dashboard?.errorMessage.value ?? _standaloneError.value;

  List<RiderRouteStop> get stops => snapshot?.stops ?? const [];

  String get routeDateBadge =>
      snapshot?.route?.displayDate ??
      RiderIstTimeUtils.formatDisplayDate(RiderIstTimeUtils.todayIst());

  @override
  void onInit() {
    super.onInit();
    if (_dashboard == null) {
      refreshRoute();
    }
  }

  Future<void> refreshRoute() async {
    final dash = _dashboard;
    if (dash != null) {
      await dash.refreshAll();
      return;
    }

    _standaloneLoading.value = true;
    _standaloneError.value = null;
    try {
      final fetched = await _repository.fetchTodayRouteSnapshot();
      _standaloneSnapshot.value = fetched;
      await _offlineQueue.applyServerReconciliation(fetched.offlineEvents);
    } on RiderApiException catch (e) {
      _standaloneError.value = e.message;
    } catch (_) {
      _standaloneError.value = "Unable to load today's route right now.";
    } finally {
      _standaloneLoading.value = false;
    }
  }

  RiderLocalQueuedEvent? queuedEventForStop(String stopId) {
    // Subscribe to observable list length so cards update when offline queue changes.
    final _ = _offlineQueue.items.length;
    return _offlineQueue.latestEventForStop(stopId);
  }

  Future<void> openStopDetails(RiderRouteStop stop) async {
    await Get.toNamed(AppRoutes.riderStopDetails, arguments: stop);
    await refreshRoute();
  }

  Future<void> openInMaps(RiderRouteStop stop) async {
    final result = await _mapLauncher.openDirections(
      address: stop.formattedAddress,
      latitude: stop.latitude,
      longitude: stop.longitude,
    );

    if (!result.launched) {
      RiderMapErrorDialog.show(
        address: stop.formattedAddress,
        errorMessage:
            result.errorMessage ??
            'No map application could be opened on this device.',
      );
    }
  }
}
