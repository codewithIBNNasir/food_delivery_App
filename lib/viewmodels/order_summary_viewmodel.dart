import 'package:dinedrop/app/app_locator.dart';
import 'package:dinedrop/app/app_router.dart';
import 'package:dinedrop/models/models.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

class OrderSummaryViewModel extends ReactiveViewModel {
  OrderSummaryViewModel(this.order);

  final FoodOrder order;
  final _navigationService = locator<NavigationService>();

  String get deliveryRangeLabel =>
      '${order.estimatedDeliveryMinutes} - ${order.estimatedDeliveryMinutes + 5} Minutes';

  Future<void> openTrackOrder() async {
    await _navigationService.navigateTo(
      AppRoutes.trackOrder,
      arguments: order,
    );
  }

  Future<void> backToHome() async {
    await _navigationService.clearStackAndShow(AppRoutes.home);
  }
}
