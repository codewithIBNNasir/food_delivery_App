import 'package:dinedrop/app/app_locator.dart';
import 'package:dinedrop/app/app_router.dart';
import 'package:dinedrop/services/auth_service.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

class StartupViewModel extends BaseViewModel {
  final _authService = locator<AuthService>();
  final _navigationService = locator<NavigationService>();

  Future<void> initialise() async {
    await _authService.initialise();
    await Future<void>.delayed(const Duration(seconds: 2));
    await _navigationService.clearStackAndShow(
      _authService.isLoggedIn ? AppRoutes.home : AppRoutes.login,
    );
  }
}
