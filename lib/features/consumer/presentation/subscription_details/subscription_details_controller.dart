import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../data/consumer_repository.dart';
import '../../models/consumer_models.dart';

class ConsumerSubscriptionDetailsController extends GetxController {
  ConsumerSubscriptionDetailsController({ConsumerRepository? repository})
    : _repositoryOverride = repository;

  final ConsumerRepository? _repositoryOverride;
  ConsumerRepository get _repository =>
      _repositoryOverride ?? ConsumerRepositoryResolver.resolve();

  final Rxn<ConsumerSubscription> subscription = Rxn<ConsumerSubscription>();
  final RxBool isSubmitting = false.obs;
  final RxnString actionError = RxnString();
  final RxnString actionSuccessMessage = RxnString();
  final Rx<BusinessCutoffSettings> cutoffSettings =
      const BusinessCutoffSettings().obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is ConsumerSubscription) {
      subscription.value = args;
    }
    _loadCutoff();
  }

  Future<void> _loadCutoff() async {
    cutoffSettings.value = await _repository.fetchCutoffSettings();
  }

  DateTime get earliestEligibleDate => IstTimeUtils.earliestEligibleDate(
    cutoffHour: cutoffSettings.value.cutoffHour,
    cutoffMinute: cutoffSettings.value.cutoffMinute,
  );

  String get cutoffExplanation => IstTimeUtils.cutoffExplanation(
    cutoffHour: cutoffSettings.value.cutoffHour,
    cutoffMinute: cutoffSettings.value.cutoffMinute,
  );

  Future<void> reloadSubscription() async {
    final current = subscription.value;
    if (current == null) return;
    try {
      final list = await _repository.fetchSubscriptions();
      final updated = list.where((s) => s.id == current.id).toList();
      if (updated.isNotEmpty) {
        subscription.value = updated.first;
      }
    } catch (_) {}
  }

  Future<void> openChangeQuantity() async {
    final sub = subscription.value;
    if (sub == null) return;
    await Get.toNamed(AppRoutes.consumerChangeQuantity, arguments: sub);
    await reloadSubscription();
  }

  Future<void> openSkipDelivery() async {
    final sub = subscription.value;
    if (sub == null) return;
    await Get.toNamed(AppRoutes.consumerSkipTomorrow, arguments: sub);
    await reloadSubscription();
  }

  Future<void> openPauseSubscription() async {
    final sub = subscription.value;
    if (sub == null) return;
    await Get.toNamed(AppRoutes.consumerPauseSubscription, arguments: sub);
    await reloadSubscription();
  }

  Future<void> resumeSubscription({DateTime? effectiveDate}) async {
    final sub = subscription.value;
    if (sub == null || isSubmitting.value) return;

    isSubmitting.value = true;
    actionError.value = null;
    actionSuccessMessage.value = null;

    try {
      final date = effectiveDate ?? earliestEligibleDate;
      final res = await _repository.resumeSubscription(
        subscriptionId: sub.id,
        effectiveDate: date,
      );
      final returnedDate = res.effectiveDate ?? date;
      actionSuccessMessage.value =
          'Subscription resumed. Effective date: ${IstTimeUtils.formatDisplayDate(returnedDate)}.';
      await reloadSubscription();
    } on ConsumerApiException catch (e) {
      actionError.value = e.message;
    } catch (_) {
      actionError.value = 'Unable to resume subscription right now.';
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> cancelSubscription({DateTime? effectiveDate}) async {
    final sub = subscription.value;
    if (sub == null || isSubmitting.value) return;

    isSubmitting.value = true;
    actionError.value = null;
    actionSuccessMessage.value = null;

    try {
      final date = effectiveDate ?? earliestEligibleDate;
      final res = await _repository.cancelSubscription(
        subscriptionId: sub.id,
        effectiveDate: date,
      );
      final returnedDate = res.effectiveDate ?? date;
      actionSuccessMessage.value =
          'Subscription cancelled. Effective date: ${IstTimeUtils.formatDisplayDate(returnedDate)}.';
      await reloadSubscription();
    } on ConsumerApiException catch (e) {
      actionError.value = e.message;
    } catch (_) {
      actionError.value = 'Unable to cancel subscription right now.';
    } finally {
      isSubmitting.value = false;
    }
  }
}
