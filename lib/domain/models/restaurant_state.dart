import 'package:flutter/foundation.dart';

@immutable
class OrderItem {
  const OrderItem({
    required this.id,
    required this.dishName,
    this.quantity = 1,
    this.note = '',
    this.isServed = false,
  });

  final String id;
  final String dishName;
  final int quantity;
  final String note;
  final bool isServed;

  OrderItem copyWith({
    String? id,
    String? dishName,
    int? quantity,
    String? note,
    bool? isServed,
  }) {
    return OrderItem(
      id: id ?? this.id,
      dishName: dishName ?? this.dishName,
      quantity: quantity ?? this.quantity,
      note: note ?? this.note,
      isServed: isServed ?? this.isServed,
    );
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] as String? ?? '',
      dishName: json['dishName'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt().clamp(1, 999) ?? 1,
      note: json['note'] as String? ?? '',
      isServed: json['isServed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dishName': dishName,
      'quantity': quantity,
      'note': note,
      'isServed': isServed,
    };
  }
}

@immutable
class RestaurantState {
  const RestaurantState({this.orders = const []});

  final List<OrderItem> orders;

  int get totalOrderCount => orders.length;

  int get servedOrderCount => orders.where((o) => o.isServed).length;

  int get totalPortions => orders.fold(0, (sum, o) => sum + o.quantity);

  int get servedPortions =>
      orders.where((o) => o.isServed).fold(0, (sum, o) => sum + o.quantity);

  bool get allServed =>
      orders.isNotEmpty && servedOrderCount == totalOrderCount;

  RestaurantState copyWith({List<OrderItem>? orders}) {
    return RestaurantState(orders: orders ?? this.orders);
  }

  factory RestaurantState.fromJson(Map<String, dynamic> json) {
    final rawOrders = json['orders'] as List<dynamic>? ?? const [];
    return RestaurantState(
      orders: rawOrders
          .whereType<Map<String, dynamic>>()
          .map(OrderItem.fromJson)
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() {
    return {'orders': orders.map((o) => o.toJson()).toList()};
  }
}
