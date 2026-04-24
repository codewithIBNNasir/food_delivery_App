import 'package:dinedrop/core/constants/app_constants.dart';
import 'package:dinedrop/models/models.dart';
import 'package:stacked/stacked.dart';

class CartService with ListenableServiceMixin {
  CartService() {
    listenToReactiveValues([_items, _promoCode]);
  }

  final ReactiveValue<List<CartItem>> _items = ReactiveValue<List<CartItem>>([]);
  final ReactiveValue<String?> _promoCode = ReactiveValue<String?>(null);

  List<CartItem> get items => _items.value;
  String? get promoCode => _promoCode.value;

  double get subtotal =>
      items.fold(0, (sum, item) => sum + item.item.price * item.quantity);

  double get discount => promoCode == AppConstants.promoCode ? subtotal * 0.15 : 0;
  double get deliveryFee => items.isEmpty ? 0 : 3.49;
  double get total => subtotal - discount + deliveryFee;

  void addItem(FoodItem item) {
    final index = items.indexWhere((entry) => entry.item.id == item.id);
    if (index == -1) {
      _items.value = [...items, CartItem(item: item)];
      return;
    }
    updateQuantity(item.id, items[index].quantity + 1);
  }

  void updateQuantity(String itemId, int quantity) {
    if (quantity <= 0) {
      removeItem(itemId);
      return;
    }
    _items.value = items
        .map(
          (entry) => entry.item.id == itemId
              ? entry.copyWith(quantity: quantity)
              : entry,
        )
        .toList();
  }

  void removeItem(String itemId) {
    _items.value = items.where((entry) => entry.item.id != itemId).toList();
  }

  void applyPromoCode(String code) {
    _promoCode.value = code.trim().toUpperCase();
  }

  void clear() {
    _items.value = [];
    _promoCode.value = null;
  }
}
