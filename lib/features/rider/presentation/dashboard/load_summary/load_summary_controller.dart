import 'package:get/get.dart';

import '../../../data/rider_repository.dart';
import '../../../models/rider_models.dart';
import '../dashboard_controller.dart';

class RiderLoadSummaryController extends GetxController {
  RiderLoadSummaryController({RiderRepository? repository})
    : _injectedRepository = repository;

  final RiderRepository? _injectedRepository;

  RiderDashboardController? get _dashboard =>
      Get.isRegistered<RiderDashboardController>()
      ? Get.find<RiderDashboardController>()
      : null;

  RiderRepository get _repository =>
      _injectedRepository ?? RiderRepositoryResolver.resolve();

  final Rxn<RiderRouteSnapshot> _standaloneSnapshot = Rxn<RiderRouteSnapshot>();
  final RxBool _standaloneLoading = false.obs;
  final RxnString _standaloneError = RxnString();

  final RxSet<String> collectedKeys = <String>{}.obs;

  RiderRouteSnapshot? get snapshot =>
      _dashboard?.routeSnapshot.value ?? _standaloneSnapshot.value;

  bool get isLoading => _dashboard?.isLoading.value ?? _standaloneLoading.value;

  String? get errorMessage =>
      _dashboard?.errorMessage.value ?? _standaloneError.value;

  RiderLoadCalculationResult get loadResult =>
      snapshot?.loadSummary ?? RiderLoadCalculationResult.empty;

  List<RiderCalculatedLoadItem> get items => loadResult.items;

  String get deliveryDateLabel =>
      snapshot?.route?.displayDate ??
      RiderIstTimeUtils.formatDisplayDate(RiderIstTimeUtils.todayIst());

  int get collectedCount =>
      items.where((i) => collectedKeys.contains(i.key)).length;
  int get pendingCount => items.length - collectedCount;

  bool isCollected(String itemKey) => collectedKeys.contains(itemKey);

  @override
  void onInit() {
    super.onInit();
    if (_dashboard == null) {
      refreshLoad();
    }
  }

  Future<void> refreshLoad() async {
    final dash = _dashboard;
    if (dash != null) {
      await dash.refreshAll();
      return;
    }

    _standaloneLoading.value = true;
    _standaloneError.value = null;
    try {
      _standaloneSnapshot.value = await _repository.fetchTodayRouteSnapshot();
    } on RiderApiException catch (e) {
      _standaloneError.value = e.message;
    } catch (_) {
      _standaloneError.value = 'Unable to load route stock summary right now.';
    } finally {
      _standaloneLoading.value = false;
    }
  }

  void toggleItemCollected(String itemKey) {
    if (collectedKeys.contains(itemKey)) {
      collectedKeys.remove(itemKey);
    } else {
      collectedKeys.add(itemKey);
    }
  }

  void returnToDashboard() {
    if (Get.isRegistered<RiderDashboardController>()) {
      Get.find<RiderDashboardController>().changeTab(0);
    } else {
      Get.back<void>();
    }
  }
}
