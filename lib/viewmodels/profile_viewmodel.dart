import 'package:dinedrop/app/app_locator.dart';
import 'package:dinedrop/app/app_router.dart';
import 'package:dinedrop/models/models.dart';
import 'package:dinedrop/services/auth_service.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

class ProfileViewModel extends ReactiveViewModel {
  final _authService = locator<AuthService>();
  final _navigationService = locator<NavigationService>();

  @override
  List<ListenableServiceMixin> get listenableServices => [_authService];

  UserProfile? get user => _authService.currentUser;

  String get displayName {
    final name = user?.name.trim() ?? '';
    return name.isEmpty ? 'Customer' : name;
  }

  String get email => (user?.email.trim().isNotEmpty ?? false)
      ? user!.email
      : 'No email';

  String get phone => (user?.phone.trim().isNotEmpty ?? false)
      ? user!.phone
      : 'No phone';

  List<Address> get addresses => user?.addresses ?? const [];

  Future<void> openFavorites() async {
    await _navigationService.navigateTo(AppRoutes.favorites);
  }

  Future<void> openOrders() async {
    await _navigationService.navigateTo(AppRoutes.orders);
  }

  Future<void> logout() async {
    await _authService.logout();
    await _navigationService.clearStackAndShow(AppRoutes.login);
  }
}
