import 'package:flutter/foundation.dart';

@immutable
class ShoppingItem {
  const ShoppingItem({
    required this.id,
    required this.name,
    this.qtyNote = '',
    this.price,
    this.isChecked = false,
  });

  final String id;
  final String name;
  final String qtyNote;
  final double? price;
  final bool isChecked;

  ShoppingItem copyWith({
    String? id,
    String? name,
    String? qtyNote,
    double? price,
    bool clearPrice = false,
    bool? isChecked,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      qtyNote: qtyNote ?? this.qtyNote,
      price: clearPrice ? null : (price ?? this.price),
      isChecked: isChecked ?? this.isChecked,
    );
  }

  factory ShoppingItem.fromJson(Map<String, dynamic> json) {
    return ShoppingItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      qtyNote: json['qtyNote'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble(),
      isChecked: json['isChecked'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'qtyNote': qtyNote,
      'price': price,
      'isChecked': isChecked,
    };
  }
}

@immutable
class ShoppingState {
  const ShoppingState({this.items = const []});

  final List<ShoppingItem> items;

  List<ShoppingItem> get uncheckedItems =>
      items.where((i) => !i.isChecked).toList(growable: false);

  List<ShoppingItem> get checkedItems =>
      items.where((i) => i.isChecked).toList(growable: false);

  int get totalCount => items.length;

  int get checkedCount => items.where((i) => i.isChecked).length;

  bool get hasAnyPrice => items.any((i) => i.price != null);

  double get checkedTotal =>
      checkedItems.fold(0.0, (sum, i) => sum + (i.price ?? 0.0));

  double get allItemsTotal =>
      items.fold(0.0, (sum, i) => sum + (i.price ?? 0.0));

  ShoppingState copyWith({List<ShoppingItem>? items}) {
    return ShoppingState(items: items ?? this.items);
  }

  factory ShoppingState.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return ShoppingState(
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(ShoppingItem.fromJson)
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() {
    return {'items': items.map((i) => i.toJson()).toList()};
  }
}
