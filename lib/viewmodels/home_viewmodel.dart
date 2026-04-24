import 'package:dinedrop/app/app_locator.dart';
import 'package:dinedrop/models/models.dart';
import 'package:dinedrop/services/location_service.dart';
import 'package:dinedrop/services/restaurant_service.dart';
import 'package:stacked/stacked.dart';

class HomeViewModel extends BaseViewModel {
  final _restaurantService = locator<RestaurantService>();
  final _locationService = locator<LocationService>();

  List<Restaurant> _restaurants = [];
  List<FoodCategory> categories = [];
  String currentLocation = 'Locating...';
  String selectedCategory = 'All';
  String search = '';

  List<Restaurant> get restaurants {
    return _restaurants.where((restaurant) {
      final matchesCategory = selectedCategory == 'All' ||
          restaurant.categories.any(
            (category) =>
                category.toLowerCase().contains(selectedCategory.toLowerCase()),
          );
      final query = search.toLowerCase();
      final matchesSearch = restaurant.name.toLowerCase().contains(query) ||
          restaurant.categories.any((category) => category.toLowerCase().contains(query));
      return matchesCategory && matchesSearch;
    }).toList();
  }

  Future<void> initialise() async {
    setBusy(true);
    currentLocation = await _locationService.getCurrentLocationLabel();
    categories = [
      const FoodCategory(id: 'all', title: 'All', icon: 'grid_view'),
      ...await _restaurantService.fetchCategories(),
    ];
    _restaurants = await _restaurantService.fetchRestaurants();
    setBusy(false);
  }

  void updateSearch(String value) {
    search = value;
    notifyListeners();
  }

  void updateCategory(String value) {
    selectedCategory = value;
    notifyListeners();
  }
}
