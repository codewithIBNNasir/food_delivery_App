import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dinedrop/models/models.dart';

class RestaurantService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Restaurant>> fetchRestaurants() async {
    try {
      final snapshot = await _firestore.collection('restaurants').get();
      if (snapshot.docs.isEmpty) {
        return _fallbackRestaurants;
      }

      return snapshot.docs.map((doc) {
        final data = doc.data();
        final menu = (data['menu'] as List<dynamic>? ?? const [])
            .map((item) => FoodItem(
                  id: item['id'] as String,
                  restaurantId: doc.id,
                  title: item['title'] as String,
                  description: item['description'] as String,
                  imageUrl: item['imageUrl'] as String,
                  price: (item['price'] as num).toDouble(),
                  category: item['category'] as String,
                  isPopular: item['isPopular'] as bool? ?? false,
                  rating: (item['rating'] as num?)?.toDouble() ?? 4.8,
                ))
            .toList();

        return Restaurant(
          id: doc.id,
          name: data['name'] as String,
          description: data['description'] as String,
          imageUrl: data['imageUrl'] as String,
          coverUrl: data['coverUrl'] as String,
          rating: (data['rating'] as num).toDouble(),
          deliveryTime: data['deliveryTime'] as String,
          deliveryFee: (data['deliveryFee'] as num).toDouble(),
          isOpen: data['isOpen'] as bool? ?? true,
          categories: List<String>.from(data['categories'] as List<dynamic>),
          menu: menu,
        );
      }).toList();
    } catch (_) {
      return _fallbackRestaurants;
    }
  }

  Future<List<FoodCategory>> fetchCategories() async {
    return const [
      FoodCategory(id: 'pizza', title: 'Pizza', icon: 'pizza'),
      FoodCategory(id: 'burger', title: 'Burgers', icon: 'lunch_dining'),
      FoodCategory(id: 'dessert', title: 'Desserts', icon: 'icecream'),
      FoodCategory(id: 'asian', title: 'Asian', icon: 'ramen_dining'),
      FoodCategory(id: 'healthy', title: 'Healthy', icon: 'eco'),
    ];
  }
}

const _fallbackRestaurants = [
  Restaurant(
    id: 'r1',
    name: 'Sora Sushi Lab',
    description: 'Precision sushi and small plates with silky late-night vibes.',
    imageUrl:
        'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?auto=format&fit=crop&w=900&q=80',
    coverUrl:
        'https://images.unsplash.com/photo-1559339352-11d035aa65de?auto=format&fit=crop&w=1400&q=80',
    rating: 4.9,
    deliveryTime: '20-25 min',
    deliveryFee: 299,
    isOpen: true,
    categories: ['Sushi', 'Japanese'],
    menu: [
      FoodItem(
        id: 'f1',
        restaurantId: 'r1',
        title: 'Salmon Rose Roll',
        description: 'Salmon, avocado, yuzu mayo, tobiko pearls.',
        imageUrl:
            'https://images.unsplash.com/photo-1611143669185-af224c5e3252?auto=format&fit=crop&w=900&q=80',
        price: 1750,
        category: 'Signature',
        isPopular: true,
      ),
      FoodItem(
        id: 'f2',
        restaurantId: 'r1',
        title: 'Miso Truffle Udon',
        description: 'Rich miso broth, mushrooms, truffle oil, soft egg.',
        imageUrl:
            'https://images.unsplash.com/photo-1617093727343-374698b1b08d?auto=format&fit=crop&w=900&q=80',
        price: 1500,
        category: 'Bowls',
      ),
    ],
  ),
  Restaurant(
    id: 'r2',
    name: 'Ember Smashhouse',
    description: 'Double-seared smash burgers, loaded fries, house shakes.',
    imageUrl:
        'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&w=900&q=80',
    coverUrl:
        'https://images.unsplash.com/photo-1550547660-d9450f859349?auto=format&fit=crop&w=1400&q=80',
    rating: 4.7,
    deliveryTime: '15-20 min',
    deliveryFee: 250,
    isOpen: true,
    categories: ['Burgers', 'American'],
    menu: [
      FoodItem(
        id: 'f3',
        restaurantId: 'r2',
        title: 'Prime Double Smash',
        description: 'Two beef patties, smoked cheddar, ember sauce.',
        imageUrl:
            'https://images.unsplash.com/photo-1586190848861-99aa4a171e90?auto=format&fit=crop&w=900&q=80',
        price: 1450,
        category: 'Burgers',
        isPopular: true,
      ),
      FoodItem(
        id: 'f4',
        restaurantId: 'r2',
        title: 'Volcano Fries',
        description: 'Crisp fries, jalapeno cheese, onion ash crunch.',
        imageUrl:
            'https://images.unsplash.com/photo-1576107232684-1279f390859f?auto=format&fit=crop&w=900&q=80',
        price: 800,
        category: 'Sides',
      ),
    ],
  ),
  Restaurant(
    id: 'r3',
    name: 'Botanic Bowl Co.',
    description: 'Bright grains, grilled greens, and protein-packed bowls.',
    imageUrl:
        'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=900&q=80',
    coverUrl:
        'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=1400&q=80',
    rating: 4.8,
    deliveryTime: '25-30 min',
    deliveryFee: 199,
    isOpen: false,
    categories: ['Healthy', 'Bowls'],
    menu: [
      FoodItem(
        id: 'f5',
        restaurantId: 'r3',
        title: 'Glow Harvest Bowl',
        description: 'Brown rice, sweet potato, kale, tahini citrus drizzle.',
        imageUrl:
            'https://images.unsplash.com/photo-1546793665-c74683f339c1?auto=format&fit=crop&w=900&q=80',
        price: 1300,
        category: 'Bowls',
        isPopular: true,
      ),
      FoodItem(
        id: 'f6',
        restaurantId: 'r3',
        title: 'Matcha Chia Pudding',
        description: 'Coconut chia pudding with fresh berries and granola.',
        imageUrl:
            'https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&w=900&q=80',
        price: 750,
        category: 'Dessert',
      ),
    ],
  ),
];
