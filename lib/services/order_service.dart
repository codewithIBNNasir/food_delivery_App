import 'dart:async';
import 'dart:developer';

import 'package:dinedrop/app/app_locator.dart';
import 'package:dinedrop/models/models.dart';
import 'package:dinedrop/services/realtime_database_service.dart';
import 'package:stacked/stacked.dart';
import 'package:uuid/uuid.dart';

class OrderService with ListenableServiceMixin {
  OrderService() {
    listenToReactiveValues([_orders]);
  }

  final RealtimeDatabaseService _realtimeDatabaseService =
      locator<RealtimeDatabaseService>();
  final Uuid _uuid = const Uuid();
  final ReactiveValue<List<FoodOrder>> _orders = ReactiveValue<List<FoodOrder>>([]);

  List<FoodOrder> get orders => _orders.value;

  Future<FoodOrder> createOrder({
    required String userId,
    required List<CartItem> items,
    required Address address,
    required String customerName,
    required String contactNumber,
    required String deliveryAddressText,
    required String extraInformation,
    required double tipAmount,
    required String paymentMethod,
    required double subtotal,
  }) async {
    final orderId = _uuid.v4();
    final restaurantName = items.first.item.restaurantId == 'r2'
        ? 'Ember Smashhouse'
        : items.first.item.restaurantId == 'r3'
            ? 'Botanic Bowl Co.'
            : 'Sora Sushi Lab';
    final restaurantId = items.first.item.restaurantId;
    final deliveryFee = subtotal == 0 ? 0.0 : 299.0;
    final tax = subtotal * 0.05;
    final estimatedDeliveryTime = _estimatedDeliveryMinutes(items);

    final order = FoodOrder(
      id: orderId,
      userId: userId,
      restaurantId: restaurantId,
      restaurantName: restaurantName,
      items: items,
      address: address,
      customerName: customerName,
      contactNumber: contactNumber,
      deliveryAddressText: deliveryAddressText,
      paymentMethod: paymentMethod,
      orderStatus: 'pending',
      stage: OrderStage.placed,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      tax: tax,
      total: subtotal + deliveryFee + tax + tipAmount,
      createdAt: DateTime.now(),
      riderLat: 37.7899,
      riderLng: -122.4013,
      estimatedDeliveryMinutes: estimatedDeliveryTime,
      extraInformation: extraInformation,
      tipAmount: tipAmount,
    );

    _orders.value = [order, ...orders];
    await _persist(order);
    unawaited(_simulateProgress(order));
    return order;
  }

  Future<void> submitReview({
    required String orderId,
    required double rating,
    required String note,
  }) async {
    return;
  }

  Future<void> reorder(FoodOrder order) async {
    _orders.value = [order.copyWith(stage: OrderStage.placed), ...orders];
  }

  Future<void> _persist(FoodOrder order) async {
    try {
      await _realtimeDatabaseService.setDocument(
        path: 'orders/${order.id}',
        data: order.toMap(),
      );
    } on TimeoutException {
      throw Exception(
        'Order save timed out. Check internet or Realtime Database rules and try again.',
      );
    } catch (error, stackTrace) {
      log('Order save failed', error: error, stackTrace: stackTrace);
      throw Exception(
        'Order could not be saved. Check Firebase Realtime Database permissions.',
      );
    }
  }

  Future<void> _simulateProgress(FoodOrder order) async {
    final stages = [
      OrderStage.preparing,
      OrderStage.riderAssigned,
      OrderStage.onTheWay,
      OrderStage.delivered,
    ];
    for (var i = 0; i < stages.length; i++) {
      await Future<void>.delayed(const Duration(seconds: 5));
      _orders.value = orders
          .map(
            (entry) => entry.id == order.id
                ? entry.copyWith(
                    orderStatus: _statusForStage(stages[i]),
                    stage: stages[i],
                    riderLat: entry.riderLat - (0.002 * (i + 1)),
                    riderLng: entry.riderLng + (0.0016 * (i + 1)),
                  )
                : entry,
          )
      .toList();
    }
  }

  int _estimatedDeliveryMinutes(List<CartItem> items) {
    final totalItems = items.fold<int>(0, (sum, item) => sum + item.quantity);
    return 25 + (totalItems * 5);
  }
}

String _statusForStage(OrderStage stage) {
  switch (stage) {
    case OrderStage.preparing:
      return 'preparing';
    case OrderStage.riderAssigned:
      return 'rider_assigned';
    case OrderStage.onTheWay:
      return 'on_the_way';
    case OrderStage.delivered:
      return 'delivered';
    case OrderStage.placed:
      return 'pending';
  }
}
