import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../models/rider_route_presentation_item.dart';
import '../../models/rider_stop_details_presentation_data.dart';
import '../../services/rider_map_launcher_service.dart';
import '../widgets/rider_map_error_dialog.dart';

class RiderStopDetailsController extends GetxController {
  RiderStopDetailsController({RiderMapLauncherService? mapLauncherService})
    : _injectedMapLauncher = mapLauncherService;

  final RiderMapLauncherService? _injectedMapLauncher;
  late final RiderStopDetailsPresentationData baseDetails;
  final Rx<RiderStopDetailsViewMode> viewMode =
      RiderStopDetailsViewMode.complete.obs;

  RiderMapLauncherService get _mapLauncher =>
      _injectedMapLauncher ??
      (Get.isRegistered<RiderMapLauncherService>()
          ? Get.find<RiderMapLauncherService>()
          : RiderMapLauncherService());

  RiderStopDetailsPresentationData get activeDetails =>
      viewMode.value == RiderStopDetailsViewMode.complete
      ? baseDetails
      : baseDetails.asMissingPlaceholder();

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is RiderStopDetailsPresentationData) {
      baseDetails = arg;
    } else if (arg is RiderStopPresentationItem) {
      baseDetails = RiderStopDetailsPresentationData.fromRouteStop(arg);
    } else {
      baseDetails = RiderStopDetailsPresentationData.fromRouteStop(
        RiderStopPresentationItem.sampleStops.first,
      );
    }
  }

  void setViewMode(RiderStopDetailsViewMode mode) {
    viewMode.value = mode;
  }

  void backToTodaysRoute() => Get.back<void>();

  void openDeliveryActions() {
    Get.toNamed(
      AppRoutes.riderDeliveryActions,
      arguments: activeDetails,
    );
  }

  Future<void> openInMaps() async {
    final details = activeDetails;
    final hasValidAddress =
        viewMode.value != RiderStopDetailsViewMode.missingInfo &&
        details.deliveryAddress.trim().isNotEmpty;

    final result = await _mapLauncher.openDirections(
      address: hasValidAddress ? details.deliveryAddress : '',
      latitude: hasValidAddress ? details.latitude : null,
      longitude: hasValidAddress ? details.longitude : null,
    );

    if (!result.launched) {
      RiderMapErrorDialog.show(
        address: details.deliveryAddress,
        errorMessage:
            result.errorMessage ??
            'No map application could be opened on this device.',
      );
    }
  }
}
