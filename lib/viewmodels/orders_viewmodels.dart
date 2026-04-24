import 'package:dinedrop/app/app_locator.dart';
import 'package:dinedrop/models/models.dart';
import 'package:dinedrop/services/favorites_service.dart';
import 'package:dinedrop/services/order_service.dart';
import 'package:dinedrop/services/restaurant_service.dart';
import 'package:stacked/stacked.dart';

class OrderHistoryViewModel extends ReactiveViewModel {
  final _orderService = locator<OrderService>();

  @override
  List<ListenableServiceMixin> get listenableServices => [_orderService];

  List<FoodOrder> get orders => _orderService.orders;

  Future<void> reorder(FoodOrder order) => _orderService.reorder(order);
  Future<void> submitReview({
    required String orderId,
    required double rating,
    required String note,
  }) =>
      _orderService.submitReview(orderId: orderId, rating: rating, note: note);
}

class FavoritesViewModel extends ReactiveViewModel {
  final _favoritesService = locator<FavoritesService>();
  final _restaurantService = locator<RestaurantService>();

  List<Restaurant> allRestaurants = [];

  @override
  List<ListenableServiceMixin> get listenableServices => [_favoritesService];

  Future<void> initialise() async {
    setBusy(true);
    allRestaurants = await _restaurantService.fetchRestaurants();
    setBusy(false);
  }

  List<Restaurant> get favoriteRestaurants => allRestaurants
      .where((restaurant) => _favoritesService.isRestaurantFavorite(restaurant.id))
      .toList();

  List<FoodItem> get favoriteFoods => allRestaurants
      .expand((restaurant) => restaurant.menu)
      .where((food) => _favoritesService.isFoodFavorite(food.id))
      .toList();
}

class OrderTrackingViewModel extends ReactiveViewModel {
  OrderTrackingViewModel(this.order);

  final FoodOrder order;
  final _orderService = locator<OrderService>();

  @override
  List<ListenableServiceMixin> get listenableServices => [_orderService];

  FoodOrder get liveOrder => _orderService.orders.firstWhere(
        (entry) => entry.id == order.id,
        orElse: () => order,
      );
}
