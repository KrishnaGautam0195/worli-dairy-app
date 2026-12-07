import 'package:get/get.dart';

import '../../../../../core/routes/app_routes.dart';
import '../../../../authentication/auth_models.dart';
import '../../../../authentication/auth_session_service.dart';
import '../../../models/rider_route_presentation_item.dart';
import '../../../services/rider_map_launcher_service.dart';
import '../../widgets/rider_map_error_dialog.dart';

class RiderTodaysRouteController extends GetxController {
  RiderTodaysRouteController({RiderMapLauncherService? mapLauncherService})
    : _injectedMapLauncher = mapLauncherService;

  final RiderMapLauncherService? _injectedMapLauncher;
  final AuthSessionService _sessionService = Get.find<AuthSessionService>();

  final Rx<RiderRouteViewState> viewState = RiderRouteViewState.stops.obs;

  RiderMapLauncherService get _mapLauncher =>
      _injectedMapLauncher ??
      (Get.isRegistered<RiderMapLauncherService>()
          ? Get.find<RiderMapLauncherService>()
          : RiderMapLauncherService());

  AuthUser? get currentUser => _sessionService.currentUser;
  bool get hasAssignedRoute => currentUser?.hasAssignedRoute ?? false;
  String get routeName =>
      currentUser?.assignedRouteName ?? 'Route Placeholder';
  String get currentDatePlaceholder => 'Date Placeholder';

  List<RiderStopPresentationItem> get sampleStops =>
      RiderStopPresentationItem.sampleStops;

  @override
  void onInit() {
    super.onInit();
    viewState.value = hasAssignedRoute
        ? RiderRouteViewState.stops
        : RiderRouteViewState.noRoute;
  }

  void setViewState(RiderRouteViewState state) {
    viewState.value = state;
  }

  void openStopDetails(RiderStopPresentationItem stop) {
    Get.toNamed(
      AppRoutes.riderStopDetails,
      arguments: stop,
    );
  }

  Future<void> openInMaps(RiderStopPresentationItem stop) async {
    final result = await _mapLauncher.openDirections(
      address: stop.addressPlaceholder,
      latitude: stop.latitude,
      longitude: stop.longitude,
    );

    if (!result.launched) {
      RiderMapErrorDialog.show(
        address: stop.addressPlaceholder,
        errorMessage:
            result.errorMessage ??
            'No map application could be opened on this device.',
      );
    }
  }
}
