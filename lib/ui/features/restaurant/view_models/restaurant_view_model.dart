import 'package:flutter/foundation.dart';
import 'package:gastos/data/repositories/scratchpad_repository.dart';
import 'package:gastos/domain/models/restaurant_state.dart';

class RestaurantViewModel extends ChangeNotifier {
  RestaurantViewModel({required ScratchpadRepository repository})
    : _repository = repository,
      _state = repository.loadRestaurant();

  final ScratchpadRepository _repository;
  RestaurantState _state;

  RestaurantState get state => _state;

  void _update(RestaurantState next) {
    _state = next;
    notifyListeners();
    _repository.saveRestaurant(_state);
  }

  void addOrder({
    required String dishName,
    int quantity = 1,
    String note = '',
  }) {
    final trimmed = dishName.trim();
    if (trimmed.isEmpty) return;
    final order = OrderItem(
      id: _newId(),
      dishName: trimmed,
      quantity: quantity.clamp(1, 999),
      note: note.trim(),
    );
    _update(_state.copyWith(orders: [..._state.orders, order]));
  }

  void updateOrder(
    String id, {
    required String dishName,
    required int quantity,
    String note = '',
  }) {
    final trimmed = dishName.trim();
    if (trimmed.isEmpty) return;
    final next = _state.orders
        .map(
          (o) => o.id == id
              ? o.copyWith(
                  dishName: trimmed,
                  quantity: quantity.clamp(1, 999),
                  note: note.trim(),
                )
              : o,
        )
        .toList(growable: false);
    _update(_state.copyWith(orders: next));
  }

  void incrementQuantity(String id) {
    final next = _state.orders
        .map(
          (o) => o.id == id
              ? o.copyWith(quantity: (o.quantity + 1).clamp(1, 999))
              : o,
        )
        .toList(growable: false);
    _update(_state.copyWith(orders: next));
  }

  void decrementQuantity(String id) {
    final next = _state.orders
        .map(
          (o) => o.id == id
              ? o.copyWith(quantity: (o.quantity - 1).clamp(1, 999))
              : o,
        )
        .toList(growable: false);
    _update(_state.copyWith(orders: next));
  }

  void toggleServed(String id) {
    final next = _state.orders
        .map((o) => o.id == id ? o.copyWith(isServed: !o.isServed) : o)
        .toList(growable: false);
    _update(_state.copyWith(orders: next));
  }

  void removeOrder(String id) {
    final next = _state.orders.where((o) => o.id != id).toList(growable: false);
    _update(_state.copyWith(orders: next));
  }

  void reset() {
    _update(const RestaurantState());
  }

  static int _idCounter = 0;
  static String _newId() {
    _idCounter++;
    return '${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
  }
}
