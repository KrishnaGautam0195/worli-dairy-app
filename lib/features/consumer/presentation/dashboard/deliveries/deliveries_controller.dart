import 'package:get/get.dart';

import '../../../../../core/routes/app_routes.dart';
import '../../../data/consumer_repository.dart';
import '../../../models/consumer_models.dart';

class ConsumerDeliveriesController extends GetxController {
  ConsumerDeliveriesController({ConsumerRepository? repository})
    : _repositoryOverride = repository;

  final ConsumerRepository? _repositoryOverride;
  ConsumerRepository get _repository =>
      _repositoryOverride ?? ConsumerRepositoryResolver.resolve();

  static const List<String> sectionTabs = ['Upcoming', 'All Orders'];

  final RxInt selectedTab = 0.obs;
  final RxList<ConsumerOrder> orders = <ConsumerOrder>[].obs;
  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadOrders();
  }

  List<ConsumerOrder> get upcomingOrders =>
      orders.where((o) => o.isUpcoming).toList();

  List<ConsumerOrder> get pastOrAllOrders => orders.toList();

  Future<void> loadOrders() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final list = await _repository.fetchOrders();
      orders.assignAll(list);
    } on ConsumerApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unable to load orders right now.';
    } finally {
      isLoading.value = false;
    }
  }

  void selectTab(int index) {
    selectedTab.value = index;
  }

  void openOrderDetails(ConsumerOrder order) {
    Get.toNamed(AppRoutes.consumerDeliveryDetails, arguments: order);
  }

  Future<void> openOneTimeAddon() async {
    await Get.toNamed(AppRoutes.consumerOneTimeAddon);
    await loadOrders();
  }
}
