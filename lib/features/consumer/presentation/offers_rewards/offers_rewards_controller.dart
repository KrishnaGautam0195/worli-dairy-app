import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../data/consumer_repository.dart';
import '../../models/consumer_models.dart';

class ConsumerOffersRewardsController extends GetxController {
  ConsumerOffersRewardsController({ConsumerRepository? repository})
    : _repositoryOverride = repository;

  final ConsumerRepository? _repositoryOverride;
  ConsumerRepository get _repository =>
      _repositoryOverride ?? ConsumerRepositoryResolver.resolve();

  final RxList<ConsumerOffer> offers = <ConsumerOffer>[].obs;
  final RxList<OfferRedemptionRecord> redemptions =
      <OfferRedemptionRecord>[].obs;
  final Rx<DeliveryStreakOverview> streak = DeliveryStreakOverview.empty.obs;
  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadOffersAndRewards();
  }

  Future<void> loadOffersAndRewards() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final results = await Future.wait<dynamic>([
        _repository.fetchAvailableOffers(limit: 30),
        _repository.fetchOfferRedemptionHistory(limit: 20),
        _repository.fetchStreakAndRewards(),
      ]);
      offers.assignAll(results[0] as List<ConsumerOffer>);
      redemptions.assignAll(results[1] as List<OfferRedemptionRecord>);
      streak.value = results[2] as DeliveryStreakOverview;
    } on ConsumerApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unable to load offers and streak rewards.';
    } finally {
      isLoading.value = false;
    }
  }

  void openOfferDetails(ConsumerOffer offer) {
    Get.toNamed(AppRoutes.consumerOfferDetails, arguments: offer);
  }

  void openDeliveryStreak() {
    Get.toNamed(AppRoutes.consumerDeliveryStreak);
  }
}
