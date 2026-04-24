import 'package:dinedrop/models/address.dart';
import 'package:dinedrop/models/cart_item.dart';
import 'package:dinedrop/models/food_item.dart';

enum OrderStage { placed, preparing, riderAssigned, onTheWay, delivered }

class FoodOrder {
  const FoodOrder({
    required this.id,
    required this.userId,
    required this.restaurantId,
    required this.restaurantName,
    required this.items,
    required this.address,
    required this.customerName,
    required this.contactNumber,
    required this.deliveryAddressText,
    required this.paymentMethod,
    required this.orderStatus,
    required this.stage,
    required this.subtotal,
    required this.deliveryFee,
    required this.tax,
    required this.total,
    required this.createdAt,
    required this.riderLat,
    required this.riderLng,
    required this.estimatedDeliveryMinutes,
    this.extraInformation = '',
    this.tipAmount = 0,
  });

  final String id;
  final String userId;
  final String restaurantId;
  final String restaurantName;
  final List<CartItem> items;
  final Address address;
  final String customerName;
  final String contactNumber;
  final String deliveryAddressText;
  final String paymentMethod;
  final String orderStatus;
  final OrderStage stage;
  final double subtotal;
  final double deliveryFee;
  final double tax;
  final double total;
  final DateTime createdAt;
  final double riderLat;
  final double riderLng;
  final int estimatedDeliveryMinutes;
  final String extraInformation;
  final double tipAmount;

  FoodOrder copyWith({
    String? orderStatus,
    OrderStage? stage,
    double? riderLat,
    double? riderLng,
  }) {
    return FoodOrder(
      id: id,
      userId: userId,
      restaurantId: restaurantId,
      restaurantName: restaurantName,
      items: items,
      address: address,
      customerName: customerName,
      contactNumber: contactNumber,
      deliveryAddressText: deliveryAddressText,
      paymentMethod: paymentMethod,
      orderStatus: orderStatus ?? this.orderStatus,
      stage: stage ?? this.stage,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      tax: tax,
      total: total,
      createdAt: createdAt,
      riderLat: riderLat ?? this.riderLat,
      riderLng: riderLng ?? this.riderLng,
      estimatedDeliveryMinutes: estimatedDeliveryMinutes,
      extraInformation: extraInformation,
      tipAmount: tipAmount,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'orderId': id,
      'userId': userId,
      'restaurantId': restaurantId,
      'restaurantName': restaurantName,
      'customerName': customerName,
      'contactNumber': contactNumber,
      'deliveryAddressText': deliveryAddressText,
      'paymentMethod': paymentMethod,
      'orderStatus': orderStatus,
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'tax': tax,
      'tipAmount': tipAmount,
      'totalAmount': total,
      'createdAt': createdAt.toIso8601String(),
      'estimatedDeliveryTime': estimatedDeliveryMinutes,
      'extraInformation': extraInformation,
      'items': items
          .map(
            (item) => {
              'id': item.item.id,
              'restaurantId': item.item.restaurantId,
              'name': item.item.title,
              'description': item.item.description,
              'imageUrl': item.item.imageUrl,
              'category': item.item.category,
              'price': item.item.price,
              'quantity': item.quantity,
              'itemTotal': item.total,
            },
          )
          .toList(),
    };
  }

  factory FoodOrder.fromMap(Map<String, dynamic> map) {
    final itemMaps = (map['items'] as List<dynamic>? ?? const []);
    return FoodOrder(
      id: (map['orderId'] ?? map['id'] ?? '') as String,
      userId: (map['userId'] ?? '') as String,
      restaurantId: (map['restaurantId'] ?? '') as String,
      restaurantName: (map['restaurantName'] ?? '') as String,
      items: itemMaps
          .map(
            (entry) => CartItem(
              item: FoodItem(
                id: (entry['id'] ?? '') as String,
                restaurantId: (entry['restaurantId'] ?? '') as String,
                title: (entry['name'] ?? '') as String,
                description: (entry['description'] ?? '') as String,
                imageUrl: (entry['imageUrl'] ?? '') as String,
                price: (entry['price'] as num?)?.toDouble() ?? 0,
                category: (entry['category'] ?? '') as String,
              ),
              quantity: (entry['quantity'] as num?)?.toInt() ?? 1,
            ),
          )
          .toList(),
      address: Address(
        id: 'delivery',
        label: 'Delivery',
        line1: (map['deliveryAddressText'] ?? '') as String,
        city: '',
        latitude: 0,
        longitude: 0,
      ),
      customerName: (map['customerName'] ?? '') as String,
      contactNumber: (map['contactNumber'] ?? '') as String,
      deliveryAddressText: (map['deliveryAddressText'] ?? '') as String,
      paymentMethod: (map['paymentMethod'] ?? '') as String,
      orderStatus: (map['orderStatus'] ?? 'pending') as String,
      stage: _stageFromStatus((map['orderStatus'] ?? 'pending') as String),
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0,
      deliveryFee: (map['deliveryFee'] as num?)?.toDouble() ?? 0,
      tax: (map['tax'] as num?)?.toDouble() ?? 0,
      total: (map['totalAmount'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.tryParse((map['createdAt'] ?? '') as String) ?? DateTime.now(),
      riderLat: 37.7899,
      riderLng: -122.4013,
      estimatedDeliveryMinutes: (map['estimatedDeliveryTime'] as num?)?.toInt() ?? 25,
      extraInformation: (map['extraInformation'] ?? '') as String,
      tipAmount: (map['tipAmount'] as num?)?.toDouble() ?? 0,
    );
  }
}

OrderStage _stageFromStatus(String status) {
  switch (status) {
    case 'preparing':
      return OrderStage.preparing;
    case 'rider_assigned':
      return OrderStage.riderAssigned;
    case 'on_the_way':
      return OrderStage.onTheWay;
    case 'delivered':
      return OrderStage.delivered;
    default:
      return OrderStage.placed;
  }
}
