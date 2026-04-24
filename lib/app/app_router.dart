import 'package:dinedrop/models/models.dart';
import 'package:dinedrop/ui/views/auth/login_view.dart';
import 'package:dinedrop/ui/views/auth/otp_view.dart';
import 'package:dinedrop/ui/views/auth/signup_view.dart';
import 'package:dinedrop/ui/views/cart/cart_view.dart';
import 'package:dinedrop/ui/views/checkout/checkout_view.dart';
import 'package:dinedrop/ui/views/favorites/favorites_view.dart';
import 'package:dinedrop/ui/views/home/home_view.dart';
import 'package:dinedrop/ui/views/orders/order_history_view.dart';
import 'package:dinedrop/ui/views/orders/order_summary_view.dart';
import 'package:dinedrop/ui/views/orders/order_tracking_view.dart';
import 'package:dinedrop/ui/views/orders/placing_order_view.dart';
import 'package:dinedrop/ui/views/orders/track_order_view.dart';
import 'package:dinedrop/ui/views/profile/profile_view.dart';
import 'package:dinedrop/ui/views/restaurant/restaurant_view.dart';
import 'package:dinedrop/ui/views/startup/startup_view.dart';
import 'package:flutter/material.dart';

class AppRoutes {
  static const startup = '/';
  static const login = '/login';
  static const signup = '/signup';
  static const otp = '/otp';
  static const home = '/home';
  static const restaurant = '/restaurant';
  static const cart = '/cart';
  static const checkout = '/checkout';
  static const tracking = '/tracking';
  static const favorites = '/favorites';
  static const orders = '/orders';
  static const profile = '/profile';
  static const placingOrder = '/placing-order';
  static const orderSummary = '/order-summary';
  static const trackOrder = '/track-order';
}

class OtpArguments {
  const OtpArguments({
    required this.phoneNumber,
  });

  final String phoneNumber;
}

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.startup:
        return _route(const StartupView());
      case AppRoutes.login:
        return _route(const LoginView());
      case AppRoutes.signup:
        return _route(const SignupView());
      case AppRoutes.otp:
        final args = settings.arguments as OtpArguments?;
        return _route(OtpView(phoneNumber: args?.phoneNumber ?? ''));
      case AppRoutes.home:
        return _route(const HomeView());
      case AppRoutes.restaurant:
        return _route(
          RestaurantView(restaurant: settings.arguments! as Restaurant),
        );
      case AppRoutes.cart:
        return _route(const CartView());
      case AppRoutes.checkout:
        return _route(const CheckoutView());
      case AppRoutes.tracking:
        return _route(
          OrderTrackingView(order: settings.arguments! as FoodOrder),
        );
      case AppRoutes.favorites:
        return _route(const FavoritesView());
      case AppRoutes.orders:
        return _route(const OrderHistoryView());
      case AppRoutes.profile:
        return _route(const ProfileView());
      case AppRoutes.placingOrder:
        return _route(PlacingOrderView(order: settings.arguments! as FoodOrder));
      case AppRoutes.orderSummary:
        return _route(OrderSummaryView(order: settings.arguments! as FoodOrder));
      case AppRoutes.trackOrder:
        return _route(TrackOrderView(order: settings.arguments! as FoodOrder));
      default:
        return _route(const StartupView());
    }
  }

  static PageRouteBuilder<dynamic> _route(Widget child) {
    return PageRouteBuilder<dynamic>(
      pageBuilder: (context, animation, secondaryAnimation) => FadeTransition(
          opacity: animation,
          child: child,
      ),
      transitionsBuilder: (_, animation, secondaryAnimation, child) {
        final offsetAnimation = Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        );

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: offsetAnimation,
            child: child,
          ),
        );
      },
    );
  }
}
