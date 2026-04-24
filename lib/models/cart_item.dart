import 'package:dinedrop/models/food_item.dart';

class CartItem {
  const CartItem({
    required this.item,
    this.quantity = 1,
  });

  final FoodItem item;
  final int quantity;

  CartItem copyWith({
    FoodItem? item,
    int? quantity,
  }) {
    return CartItem(
      item: item ?? this.item,
      quantity: quantity ?? this.quantity,
    );
  }

  double get total => item.price * quantity;
}
