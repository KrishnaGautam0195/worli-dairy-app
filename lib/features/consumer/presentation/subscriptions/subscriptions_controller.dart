import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../data/consumer_repository.dart';
import '../../models/consumer_models.dart';

class ConsumerSubscriptionsController extends GetxController {
  ConsumerSubscriptionsController({ConsumerRepository? repository})
    : _repositoryOverride = repository;

  final ConsumerRepository? _repositoryOverride;
  ConsumerRepository get _repository =>
      _repositoryOverride ?? ConsumerRepositoryResolver.resolve();

  final RxList<ConsumerSubscription> subscriptions =
      <ConsumerSubscription>[].obs;
  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadSubscriptions();
  }

  Future<void> loadSubscriptions() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final list = await _repository.fetchSubscriptions();
      subscriptions.assignAll(list);
    } on ConsumerApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unable to load subscriptions right now.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> openCreateSubscription() async {
    await Get.toNamed(AppRoutes.consumerCreateSubscription);
    await loadSubscriptions();
  }

  Future<void> openSubscriptionDetails(ConsumerSubscription item) async {
    await Get.toNamed(AppRoutes.consumerSubscriptionDetails, arguments: item);
    await loadSubscriptions();
  }
}
