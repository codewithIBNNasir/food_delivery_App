import 'package:collection/collection.dart';
import 'package:dinedrop/app/app_locator.dart';
import 'package:dinedrop/models/models.dart';
import 'package:dinedrop/services/cart_service.dart';
import 'package:dinedrop/services/favorites_service.dart';
import 'package:stacked/stacked.dart';

class RestaurantViewModel extends ReactiveViewModel {
  RestaurantViewModel(this.restaurant);

  final Restaurant restaurant;
  final _cartService = locator<CartService>();
  final _favoritesService = locator<FavoritesService>();

  String selectedTab = 'All';

  List<String> get tabs => ['All', ...restaurant.menu.map((item) => item.category).toSet()];
  List<FoodItem> get visibleItems => selectedTab == 'All'
      ? restaurant.menu
      : restaurant.menu.where((item) => item.category == selectedTab).toList();

  @override
  List<ListenableServiceMixin> get listenableServices => [_favoritesService];

  bool isRestaurantFavorite() => _favoritesService.isRestaurantFavorite(restaurant.id);
  bool isFoodFavorite(String id) => _favoritesService.isFoodFavorite(id);

  void toggleRestaurantFavorite() {
    _favoritesService.toggleRestaurant(restaurant.id);
    notifyListeners();
  }

  void toggleFoodFavorite(String id) {
    _favoritesService.toggleFood(id);
    notifyListeners();
  }

  void selectTab(String tab) {
    selectedTab = tab;
    notifyListeners();
  }

  void addToCart(FoodItem item) {
    _cartService.addItem(item);
  }

  FoodItem? popularItem() => restaurant.menu.firstWhereOrNull((item) => item.isPopular);
}
