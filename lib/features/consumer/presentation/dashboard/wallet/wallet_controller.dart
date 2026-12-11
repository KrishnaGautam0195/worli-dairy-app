import 'package:get/get.dart';

import '../../../../../core/routes/app_routes.dart';
import '../../../data/consumer_repository.dart';
import '../../../models/consumer_models.dart';

class ConsumerWalletController extends GetxController {
  ConsumerWalletController({ConsumerRepository? repository})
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
    loadWallet();
  }

  Future<void> loadWallet() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      overview.value = await _repository.fetchWalletOverview(limit: 10);
    } on ConsumerApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unable to load wallet details right now.';
    } finally {
      isLoading.value = false;
    }
  }

  void openTransactionHistory() {
    Get.toNamed(AppRoutes.consumerTransactionHistory);
  }

  void openTransactionDetails(WalletTransactionRecord tx) {
    Get.toNamed(AppRoutes.consumerTransactionDetails, arguments: tx);
  }

  void openMonthlyStatement() {
    Get.toNamed(AppRoutes.consumerMonthlyStatement);
  }
}
