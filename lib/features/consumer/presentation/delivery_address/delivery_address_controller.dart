import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../authentication/auth_session_service.dart';
import '../../data/consumer_repository.dart';
import '../../models/consumer_models.dart';

class ConsumerDeliveryAddressController extends GetxController {
  ConsumerDeliveryAddressController({ConsumerRepository? repository})
    : _repositoryOverride = repository;

  final ConsumerRepository? _repositoryOverride;
  ConsumerRepository get _repository =>
      _repositoryOverride ?? ConsumerRepositoryResolver.resolve();

  final TextEditingController recipientNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressLineController = TextEditingController();
  final TextEditingController landmarkController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController postalCodeController = TextEditingController();
  final TextEditingController instructionsController = TextEditingController();

  final RxList<ConsumerAddress> addresses = <ConsumerAddress>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool showForm = false.obs;
  final RxBool isDefaultAddress = false.obs;
  final RxnString editingAddressId = RxnString();
  final RxnString loadError = RxnString();
  final RxnString submitError = RxnString();
  final RxnString successBanner = RxnString();

  final RxString recipientError = ''.obs;
  final RxString phoneError = ''.obs;
  final RxString addressLineError = ''.obs;
  final RxString cityError = ''.obs;
  final RxString stateError = ''.obs;
  final RxString postalError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadAddresses();
  }

  @override
  void onClose() {
    recipientNameController.dispose();
    phoneController.dispose();
    addressLineController.dispose();
    landmarkController.dispose();
    cityController.dispose();
    stateController.dispose();
    postalCodeController.dispose();
    instructionsController.dispose();
    super.onClose();
  }

  Future<void> loadAddresses() async {
    isLoading.value = true;
    loadError.value = null;
    try {
      final list = await _repository.fetchAddresses();
      addresses.assignAll(list);
      if (list.isEmpty && !showForm.value) {
        startAddAddress();
      }
    } on ConsumerApiException catch (e) {
      loadError.value = e.message;
    } catch (_) {
      loadError.value = 'Unable to load saved addresses.';
    } finally {
      isLoading.value = false;
    }
  }

  void startAddAddress() {
    editingAddressId.value = null;
    final authUser = Get.isRegistered<AuthSessionService>()
        ? Get.find<AuthSessionService>().currentUser
        : null;
    recipientNameController.text = authUser?.name ?? '';
    phoneController.text = authUser?.phone ?? '';
    addressLineController.clear();
    landmarkController.clear();
    cityController.text = 'Mumbai';
    stateController.text = 'Maharashtra';
    postalCodeController.clear();
    instructionsController.clear();
    isDefaultAddress.value = addresses.isEmpty;
    _clearFieldErrors();
    submitError.value = null;
    successBanner.value = null;
    showForm.value = true;
  }

  void startEditAddress(ConsumerAddress address) {
    editingAddressId.value = address.id;
    recipientNameController.text = address.recipientName;
    phoneController.text = address.phone;
    addressLineController.text = address.addressLine;
    landmarkController.text = address.landmark ?? '';
    cityController.text = address.city;
    stateController.text = address.state;
    postalCodeController.text = address.postalCode;
    instructionsController.text = address.deliveryInstructions ?? '';
    isDefaultAddress.value = address.isDefault;
    _clearFieldErrors();
    submitError.value = null;
    successBanner.value = null;
    showForm.value = true;
  }

  void cancelForm() {
    if (addresses.isNotEmpty) {
      showForm.value = false;
      submitError.value = null;
    } else {
      Get.back();
    }
  }

  void _clearFieldErrors() {
    recipientError.value = '';
    phoneError.value = '';
    addressLineError.value = '';
    cityError.value = '';
    stateError.value = '';
    postalError.value = '';
  }

  Future<void> saveAddress() async {
    if (isSubmitting.value) return;

    final input = ConsumerAddressInput(
      recipientName: recipientNameController.text,
      phone: phoneController.text,
      addressLine: addressLineController.text,
      landmark: landmarkController.text,
      city: cityController.text,
      state: stateController.text,
      postalCode: postalCodeController.text,
      deliveryInstructions: instructionsController.text,
      isDefault: isDefaultAddress.value,
    );

    final errors = input.validateFields();
    recipientError.value = errors['recipientName'] ?? '';
    phoneError.value = errors['phone'] ?? '';
    addressLineError.value = errors['addressLine'] ?? '';
    cityError.value = errors['city'] ?? '';
    stateError.value = errors['state'] ?? '';
    postalError.value = errors['postalCode'] ?? '';

    if (errors.isNotEmpty) return;

    isSubmitting.value = true;
    submitError.value = null;
    successBanner.value = null;

    try {
      final editId = editingAddressId.value;
      if (editId == null) {
        await _repository.createAddress(input);
        successBanner.value = 'Delivery address added.';
      } else {
        await _repository.updateAddress(editId, input);
        successBanner.value = 'Delivery address updated.';
      }
      showForm.value = false;
      await loadAddresses();
    } on ConsumerApiException catch (e) {
      submitError.value = e.message;
    } catch (_) {
      submitError.value = 'Unable to save address right now.';
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> setDefault(ConsumerAddress address) async {
    if (isSubmitting.value || address.isDefault) return;
    isSubmitting.value = true;
    submitError.value = null;
    try {
      await _repository.setDefaultAddress(address.id);
      successBanner.value = 'Default delivery address updated.';
      await loadAddresses();
    } on ConsumerApiException catch (e) {
      submitError.value = e.message;
    } catch (_) {
      submitError.value = 'Unable to update default address.';
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> deleteAddress(ConsumerAddress address) async {
    if (isSubmitting.value) return;
    isSubmitting.value = true;
    submitError.value = null;
    try {
      await _repository.deleteAddress(address.id);
      successBanner.value = 'Address deleted.';
      await loadAddresses();
    } on ConsumerApiException catch (e) {
      submitError.value = e.message;
    } catch (_) {
      submitError.value =
          'Unable to delete address. It may be linked to existing orders.';
    } finally {
      isSubmitting.value = false;
    }
  }
}
