import 'package:dinedrop/app/app_locator.dart';
import 'package:dinedrop/app/app_router.dart';
import 'package:dinedrop/models/models.dart';
import 'package:dinedrop/services/auth_service.dart';
import 'package:dinedrop/services/cart_service.dart';
import 'package:dinedrop/services/order_service.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

class CheckoutViewModel extends BaseViewModel {
  final _authService = locator<AuthService>();
  final _cartService = locator<CartService>();
  final _orderService = locator<OrderService>();
  final _navigationService = locator<NavigationService>();

  late Address selectedAddress;
  String selectedPayment = 'Cash on Delivery';
  final nameController = TextEditingController();
  final contactController = TextEditingController();
  final addressController = TextEditingController();
  final extraInfoController = TextEditingController();
  final tipController = TextEditingController();
  String? errorMessage;

  UserProfile get user => _authService.currentUser!;
  List<CartItem> get items => _cartService.items;
  double get total => _cartService.total;
  double get tipAmount => double.tryParse(tipController.text.trim()) ?? 0;
  double get grandTotal => total + tipAmount;
  bool get canConfirm =>
      nameController.text.trim().isNotEmpty &&
      contactController.text.trim().isNotEmpty &&
      addressController.text.trim().isNotEmpty;

  void initialise() {
    selectedAddress = user.addresses.first;
    nameController.text = user.name;
    contactController.text = user.phone;
    addressController.text = selectedAddress.fullText;
    for (final controller in [
      nameController,
      contactController,
      addressController,
      extraInfoController,
      tipController,
    ]) {
      controller.addListener(notifyListeners);
    }
  }

  void selectAddress(Address address) {
    selectedAddress = address;
    addressController.text = address.fullText;
    notifyListeners();
  }

  void selectPayment(String method) {
    selectedPayment = method;
    notifyListeners();
  }

  Future<void> confirmOrder() async {
    errorMessage = null;
    notifyListeners();
    setBusy(true);
    try {
      final order = await _orderService.createOrder(
        userId: user.id,
        items: items,
        address: selectedAddress,
        customerName: nameController.text.trim(),
        contactNumber: contactController.text.trim(),
        deliveryAddressText: addressController.text.trim(),
        extraInformation: extraInfoController.text.trim(),
        tipAmount: tipAmount,
        paymentMethod: selectedPayment,
        subtotal: total,
      );
      _cartService.clear();
      await _navigationService.navigateTo(
        AppRoutes.orderSummary,
        arguments: order,
      );
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    } finally {
      setBusy(false);
    }
  }

  @override
  void dispose() {
    for (final controller in [
      nameController,
      contactController,
      addressController,
      extraInfoController,
      tipController,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }
}
