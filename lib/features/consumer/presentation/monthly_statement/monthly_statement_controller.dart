import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../data/consumer_repository.dart';
import '../../models/consumer_models.dart';

class ConsumerMonthlyStatementController extends GetxController {
  ConsumerMonthlyStatementController({ConsumerRepository? repository})
    : _repositoryOverride = repository;

  final ConsumerRepository? _repositoryOverride;
  ConsumerRepository get _repository =>
      _repositoryOverride ?? ConsumerRepositoryResolver.resolve();

  final Rx<DateTime> selectedMonth = DateTime(
    IstTimeUtils.todayIst().year,
    IstTimeUtils.todayIst().month,
    1,
  ).obs;

  final Rx<WalletOverview> overview = WalletOverview.empty.obs;
  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadStatement();
  }

  Future<void> loadStatement() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      overview.value = await _repository.fetchWalletOverview(limit: 100);
    } on ConsumerApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unable to load monthly statement right now.';
    } finally {
      isLoading.value = false;
    }
  }

  String get formattedMonth =>
      DateFormat('MMMM yyyy').format(selectedMonth.value);

  List<WalletTransactionRecord> get monthTransactions {
    final target = selectedMonth.value;
    return overview.value.transactions.where((tx) {
      final dt = tx.createdAt;
      if (dt == null) return false;
      final ist = dt.toUtc().add(IstTimeUtils.istOffset);
      return ist.year == target.year && ist.month == target.month;
    }).toList();
  }

  int get monthlyCreditsPaise => monthTransactions
      .where((t) => t.isCredit)
      .fold<int>(0, (sum, t) => sum + t.amountPaise.abs());

  int get monthlyDebitsPaise => monthTransactions
      .where((t) => !t.isCredit)
      .fold<int>(0, (sum, t) => sum + t.amountPaise.abs());

  void previousMonth() {
    final current = selectedMonth.value;
    selectedMonth.value = DateTime(current.year, current.month - 1, 1);
  }

  void nextMonth() {
    final current = selectedMonth.value;
    selectedMonth.value = DateTime(current.year, current.month + 1, 1);
  }
}
