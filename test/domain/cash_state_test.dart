import 'package:flutter_test/flutter_test.dart';
import 'package:gastos/domain/models/cash_state.dart';

void main() {
  group('CashState', () {
    test('computes total cash, total spent, and positive change to return', () {
      const state = CashState(
        startingCash: 1000,
        extraCashList: [
          CashAddition(id: 'c1', label: 'ATM', amount: 500),
          CashAddition(id: 'c2', label: '', amount: 250),
        ],
        expenses: [
          ExpenseEntry(id: 'e1', label: 'Coffee', quantity: 2, unitPrice: 145),
          ExpenseEntry(id: 'e2', label: 'Parking', quantity: 1, unitPrice: 60),
        ],
      );

      expect(state.totalExtraCash, 750);
      expect(state.totalCash, 1750);
      expect(state.totalSpent, 350);
      expect(state.changeToReturn, 1400);
      expect(state.isOverspent, isFalse);
    });

    test('flags overspend when expenses exceed total cash', () {
      const state = CashState(
        startingCash: 200,
        expenses: [
          ExpenseEntry(id: 'e1', label: 'Lunch', quantity: 1, unitPrice: 275.5),
        ],
      );

      expect(state.changeToReturn, closeTo(-75.5, 1e-9));
      expect(state.isOverspent, isTrue);
    });

    test('handles exact zero change without flagging overspend', () {
      const state = CashState(
        startingCash: 100,
        expenses: [
          ExpenseEntry(id: 'e1', label: 'Item', quantity: 3, unitPrice: 33.33333333333),
        ],
      );

      expect(state.isOverspent, isFalse);
    });

    test('round-trips JSON cleanly', () {
      const original = CashState(
        startingCash: 1500.5,
        extraCashList: [CashAddition(id: 'c1', label: 'Mom', amount: 300)],
        expenses: [
          ExpenseEntry(id: 'e1', label: 'Milk', quantity: 2.5, unitPrice: 80),
        ],
      );

      final restored = CashState.fromJson(original.toJson());
      expect(restored.startingCash, 1500.5);
      expect(restored.extraCashList.length, 1);
      expect(restored.extraCashList.first.label, 'Mom');
      expect(restored.expenses.length, 1);
      expect(restored.expenses.first.quantity, 2.5);
      expect(restored.expenses.first.total, 200);
    });
  });
}
