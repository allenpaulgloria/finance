import 'package:flutter_test/flutter_test.dart';
import 'package:gastos/domain/models/restaurant_state.dart';

void main() {
  group('RestaurantState', () {
    test('tracks served order count, portions, and allServed flag', () {
      const state = RestaurantState(
        orders: [
          OrderItem(id: '1', dishName: 'Sinigang', quantity: 1, isServed: true),
          OrderItem(id: '2', dishName: 'Iced Tea', quantity: 3, note: 'no ice', isServed: false),
        ],
      );

      expect(state.totalOrderCount, 2);
      expect(state.servedOrderCount, 1);
      expect(state.totalPortions, 4);
      expect(state.servedPortions, 1);
      expect(state.allServed, isFalse);

      final allDone = state.copyWith(
        orders: state.orders.map((o) => o.copyWith(isServed: true)).toList(),
      );
      expect(allDone.allServed, isTrue);
      expect(allDone.servedPortions, 4);
    });

    test('round-trips JSON cleanly', () {
      const original = RestaurantState(
        orders: [
          OrderItem(id: '1', dishName: 'Sisig', quantity: 2, note: 'less spicy', isServed: true),
        ],
      );

      final restored = RestaurantState.fromJson(original.toJson());
      expect(restored.orders.length, 1);
      expect(restored.orders.first.dishName, 'Sisig');
      expect(restored.orders.first.quantity, 2);
      expect(restored.orders.first.note, 'less spicy');
      expect(restored.orders.first.isServed, isTrue);
    });
  });
}
