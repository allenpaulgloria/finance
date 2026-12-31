import 'package:flutter_test/flutter_test.dart';
import 'package:gastos/domain/models/shopping_state.dart';

void main() {
  group('ShoppingState', () {
    test('partitions unchecked and checked items and computes optional price totals', () {
      const state = ShoppingState(
        items: [
          ShoppingItem(id: '1', name: 'Eggs', qtyNote: '1 tray', price: 210, isChecked: true),
          ShoppingItem(id: '2', name: 'Bread', qtyNote: '2 loaves', price: 150, isChecked: false),
          ShoppingItem(id: '3', name: 'Salt', isChecked: true),
        ],
      );

      expect(state.uncheckedItems.map((i) => i.id), ['2']);
      expect(state.checkedItems.map((i) => i.id), ['1', '3']);
      expect(state.checkedCount, 2);
      expect(state.totalCount, 3);
      expect(state.hasAnyPrice, isTrue);
      expect(state.checkedTotal, 210);
      expect(state.allItemsTotal, 360);
    });

    test('reports hasAnyPrice false when no prices are set', () {
      const state = ShoppingState(
        items: [ShoppingItem(id: '1', name: 'Tissue', qtyNote: '3 rolls')],
      );

      expect(state.hasAnyPrice, isFalse);
      expect(state.allItemsTotal, 0);
    });

    test('round-trips JSON cleanly', () {
      const original = ShoppingState(
        items: [
          ShoppingItem(id: '1', name: 'Soap', qtyNote: '2 bars', price: 95.5, isChecked: true),
          ShoppingItem(id: '2', name: 'Apples', isChecked: false),
        ],
      );

      final restored = ShoppingState.fromJson(original.toJson());
      expect(restored.items.length, 2);
      expect(restored.items[0].price, 95.5);
      expect(restored.items[0].isChecked, isTrue);
      expect(restored.items[1].price, isNull);
    });
  });
}
