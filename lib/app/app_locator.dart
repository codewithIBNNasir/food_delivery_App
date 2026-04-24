import 'package:dinedrop/services/auth_service.dart';
import 'package:dinedrop/services/cart_service.dart';
import 'package:dinedrop/services/favorites_service.dart';
import 'package:dinedrop/services/firestore_service.dart';
import 'package:dinedrop/services/location_service.dart';
import 'package:dinedrop/services/notification_service.dart';
import 'package:dinedrop/services/order_service.dart';
import 'package:dinedrop/services/realtime_database_service.dart';
import 'package:dinedrop/services/restaurant_service.dart';
import 'package:get_it/get_it.dart';
import 'package:stacked_services/stacked_services.dart';

final locator = GetIt.instance;

Future<void> setupLocator() async {
  locator
    ..registerLazySingleton(NavigationService.new)
    ..registerLazySingleton(AuthService.new)
    ..registerLazySingleton(FirestoreService.new)
    ..registerLazySingleton(RealtimeDatabaseService.new)
    ..registerLazySingleton(RestaurantService.new)
    ..registerLazySingleton(CartService.new)
    ..registerLazySingleton(FavoritesService.new)
    ..registerLazySingleton(OrderService.new)
    ..registerLazySingleton(LocationService.new)
    ..registerLazySingleton(NotificationService.new);

  await locator<NotificationService>().initialise();
}
