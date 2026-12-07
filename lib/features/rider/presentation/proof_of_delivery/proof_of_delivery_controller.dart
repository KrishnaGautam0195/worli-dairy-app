import 'package:get/get.dart';

import '../../models/rider_proof_of_delivery_state.dart';
import '../../models/rider_route_presentation_item.dart';
import '../../models/rider_stop_details_presentation_data.dart';

class RiderProofOfDeliveryController extends GetxController {
  late final RiderStopDetailsPresentationData details;

  final Rxn<RiderProofMethod> selectedMethod = Rxn<RiderProofMethod>();
  final Rxn<RiderPhotoPlaceholderSource> photoSource =
      Rxn<RiderPhotoPlaceholderSource>();
  final RxBool isGpsCaptured = false.obs;
  final RxBool isSubmitted = false.obs;

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is RiderStopDetailsPresentationData) {
      details = arg;
    } else if (arg is RiderStopPresentationItem) {
      details = RiderStopDetailsPresentationData.fromRouteStop(arg);
    } else {
      details = RiderStopDetailsPresentationData.fromRouteStop(
        RiderStopPresentationItem.sampleStops.first,
      );
    }
  }

  bool get isReadyToSubmit {
    final method = selectedMethod.value;
    if (method == RiderProofMethod.photo) {
      return photoSource.value != null;
    }
    if (method == RiderProofMethod.timestampGps) {
      return isGpsCaptured.value;
    }
    return false;
  }

  String get attachmentSummary {
    final method = selectedMethod.value;
    if (method == null) {
      return 'No proof attached';
    }
    if (method == RiderProofMethod.photo) {
      return photoSource.value?.label ?? 'Photo not attached yet';
    }
    return isGpsCaptured.value
        ? '08 Dec 2026, 06:28 AM • 19.0176° N, 72.8162° E'
        : 'GPS location not captured yet';
  }

  void selectMethod(RiderProofMethod method) {
    selectedMethod.value = method;
    isSubmitted.value = false;
  }

  void attachPhoto(RiderPhotoPlaceholderSource source) {
    photoSource.value = source;
    selectedMethod.value = RiderProofMethod.photo;
    isSubmitted.value = false;
  }

  void replacePhoto() {
    final nextSource = photoSource.value == RiderPhotoPlaceholderSource.camera
        ? RiderPhotoPlaceholderSource.gallery
        : RiderPhotoPlaceholderSource.camera;
    attachPhoto(nextSource);
  }

  void removePhoto() {
    photoSource.value = null;
    isSubmitted.value = false;
  }

  void captureLocationPlaceholder() {
    isGpsCaptured.value = true;
    selectedMethod.value = RiderProofMethod.timestampGps;
    isSubmitted.value = false;
  }

  void submitProof() {
    if (!isReadyToSubmit) return;
    isSubmitted.value = true;
  }

  void backToDeliveryActions() => Get.back<void>();
}
