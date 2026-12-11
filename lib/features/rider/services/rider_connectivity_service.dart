import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

typedef RiderConnectivityProbe = Future<bool> Function();

/// Monitors device network connectivity for Rider offline queuing & auto-sync.
class RiderConnectivityService extends GetxService {
  RiderConnectivityService({
    Connectivity? connectivity,
    Stream<bool>? connectivityStreamOverride,
    RiderConnectivityProbe? checkOnlineOverride,
    bool initialOnline = true,
  }) : _connectivity = connectivity ?? Connectivity(),
       _streamSource = connectivityStreamOverride,
       _onlineProbe = checkOnlineOverride,
       isOnline = initialOnline.obs;

  final Connectivity _connectivity;
  final Stream<bool>? _streamSource;
  final RiderConnectivityProbe? _onlineProbe;

  final RxBool isOnline;
  StreamSubscription<List<ConnectivityResult>>? _pluginSubscription;
  StreamSubscription<bool>? _customSubscription;

  @override
  void onInit() {
    super.onInit();
    _startListening();
    unawaited(refreshStatus());
  }

  void _startListening() {
    final overrideStream = _streamSource;
    if (overrideStream != null) {
      _customSubscription = overrideStream.listen((online) {
        isOnline.value = online;
      });
      return;
    }

    try {
      _pluginSubscription = _connectivity.onConnectivityChanged.listen((
        results,
      ) {
        isOnline.value = _resultsIndicateOnline(results);
      });
    } catch (_) {
      // Ignore plugin channel errors in headless unit tests.
    }
  }

  Future<bool> refreshStatus() async {
    final probe = _onlineProbe;
    if (probe != null) {
      final online = await probe();
      isOnline.value = online;
      return online;
    }

    try {
      final results = await _connectivity.checkConnectivity();
      final online = _resultsIndicateOnline(results);
      isOnline.value = online;
      return online;
    } catch (_) {
      return isOnline.value;
    }
  }

  /// Explicit state setter used in tests or manual connectivity synchronization.
  void setOnlineForTest(bool online) {
    isOnline.value = online;
  }

  static bool _resultsIndicateOnline(List<ConnectivityResult> results) {
    if (results.isEmpty) return false;
    return results.any((r) => r != ConnectivityResult.none);
  }

  @override
  void onClose() {
    unawaited(_pluginSubscription?.cancel());
    unawaited(_customSubscription?.cancel());
    super.onClose();
  }
}

class RiderConnectivityResolver {
  const RiderConnectivityResolver._();

  static RiderConnectivityService resolve() {
    if (Get.isRegistered<RiderConnectivityService>()) {
      return Get.find<RiderConnectivityService>();
    }
    return Get.put<RiderConnectivityService>(
      RiderConnectivityService(),
      permanent: true,
    );
  }
}
