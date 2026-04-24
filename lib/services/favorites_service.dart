import 'package:stacked/stacked.dart';

class FavoritesService with ListenableServiceMixin {
  FavoritesService() {
    listenToReactiveValues([_restaurantIds, _foodIds]);
  }

  final ReactiveValue<Set<String>> _restaurantIds =
      ReactiveValue<Set<String>>(<String>{});
  final ReactiveValue<Set<String>> _foodIds = ReactiveValue<Set<String>>(<String>{});

  Set<String> get restaurantIds => _restaurantIds.value;
  Set<String> get foodIds => _foodIds.value;

  bool isRestaurantFavorite(String id) => restaurantIds.contains(id);
  bool isFoodFavorite(String id) => foodIds.contains(id);

  void toggleRestaurant(String id) {
    final next = <String>{...restaurantIds};
    next.contains(id) ? next.remove(id) : next.add(id);
    _restaurantIds.value = next;
  }

  void toggleFood(String id) {
    final next = <String>{...foodIds};
    next.contains(id) ? next.remove(id) : next.add(id);
    _foodIds.value = next;
  }
}
