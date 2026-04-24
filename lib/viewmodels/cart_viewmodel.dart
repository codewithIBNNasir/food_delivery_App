import 'package:dinedrop/app/app_locator.dart';
import 'package:dinedrop/models/cart_item.dart';
import 'package:dinedrop/services/cart_service.dart';
import 'package:stacked/stacked.dart';

class CartViewModel extends ReactiveViewModel {
  final _cartService = locator<CartService>();

  @override
  List<ListenableServiceMixin> get listenableServices => [_cartService];

  List<CartItem> get items => _cartService.items;
  double get subtotal => _cartService.subtotal;
  double get discount => _cartService.discount;
  double get deliveryFee => _cartService.deliveryFee;
  double get total => _cartService.total;

  void updateQuantity(String id, int quantity) => _cartService.updateQuantity(id, quantity);
  void removeItem(String id) => _cartService.removeItem(id);
  void applyPromo(String value) => _cartService.applyPromoCode(value);
}
