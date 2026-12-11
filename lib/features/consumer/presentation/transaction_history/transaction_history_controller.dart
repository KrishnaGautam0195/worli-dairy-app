import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../data/consumer_repository.dart';
import '../../models/consumer_models.dart';

class ConsumerTransactionHistoryController extends GetxController {
  ConsumerTransactionHistoryController({ConsumerRepository? repository})
    : _repositoryOverride = repository;

  final ConsumerRepository? _repositoryOverride;
  ConsumerRepository get _repository =>
      _repositoryOverride ?? ConsumerRepositoryResolver.resolve();

  final Rx<WalletOverview> overview = WalletOverview.empty.obs;
  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  Future<void> loadHistory() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      overview.value = await _repository.fetchWalletOverview(limit: 50);
    } on ConsumerApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unable to load wallet transaction history.';
    } finally {
      isLoading.value = false;
    }
  }

  void openTransactionDetails(WalletTransactionRecord item) {
    Get.toNamed(AppRoutes.consumerTransactionDetails, arguments: item);
  }
}
