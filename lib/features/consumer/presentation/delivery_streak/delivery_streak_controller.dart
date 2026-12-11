import 'package:get/get.dart';

import '../../data/consumer_repository.dart';
import '../../models/consumer_models.dart';

class ConsumerDeliveryStreakController extends GetxController {
  ConsumerDeliveryStreakController({ConsumerRepository? repository})
    : _repositoryOverride = repository;

  final ConsumerRepository? _repositoryOverride;
  ConsumerRepository get _repository =>
      _repositoryOverride ?? ConsumerRepositoryResolver.resolve();

  final Rx<DeliveryStreakOverview> overview = DeliveryStreakOverview.empty.obs;
  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadStreak();
  }

  Future<void> loadStreak() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      overview.value = await _repository.fetchStreakAndRewards();
    } on ConsumerApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unable to load delivery streak details.';
    } finally {
      isLoading.value = false;
    }
  }
}
