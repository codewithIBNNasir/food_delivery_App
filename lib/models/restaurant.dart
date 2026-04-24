import 'package:dinedrop/models/food_item.dart';

class Restaurant {
  const Restaurant({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.coverUrl,
    required this.rating,
    required this.deliveryTime,
    required this.deliveryFee,
    required this.isOpen,
    required this.categories,
    required this.menu,
  });

  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final String coverUrl;
  final double rating;
  final String deliveryTime;
  final double deliveryFee;
  final bool isOpen;
  final List<String> categories;
  final List<FoodItem> menu;
}
