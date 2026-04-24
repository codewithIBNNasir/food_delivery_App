class FoodItem {
  const FoodItem({
    required this.id,
    required this.restaurantId,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.price,
    required this.category,
    this.isPopular = false,
    this.rating = 4.8,
  });

  final String id;
  final String restaurantId;
  final String title;
  final String description;
  final String imageUrl;
  final double price;
  final String category;
  final bool isPopular;
  final double rating;
}
