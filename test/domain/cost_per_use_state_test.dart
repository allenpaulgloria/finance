import 'package:flutter_test/flutter_test.dart';
import 'package:gastos/domain/models/cost_per_use_state.dart';

void main() {
  group('CostPerUseState', () {
    test('calculates cost per use in direct total uses mode', () {
      const item = CostPerUseItem(
        name: 'Sneakers',
        price: 3000,
        inputMode: UsageInputMode.totalUses,
        directTotalUses: 150,
      );

      expect(item.totalUses, 150);
      expect(item.costPerUse, closeTo(20.0, 1e-9));
      expect(item.costPerMonth, isNull);
    });

    test('calculates total uses, cost/use, cost/month, and cost/year in frequency mode', () {
      const item = CostPerUseItem(
        name: 'Backpack',
        price: 2400,
        inputMode: UsageInputMode.frequencyLifespan,
        usesPerPeriod: 10,
        frequencyPeriod: FrequencyPeriod.month,
        lifespanValue: 2,
        lifespanUnit: LifespanUnit.years,
      );

      expect(item.totalUses, closeTo(240.0, 1e-9));
      expect(item.costPerUse, closeTo(10.0, 1e-9));
      expect(item.costPerMonth, closeTo(100.0, 1e-9));
      expect(item.costPerYear, closeTo(1200.0, 1e-9));
    });

    test('compares Option A vs B and computes break-even uses for pricier winner', () {
      const state = CostPerUseState(
        isCompareMode: true,
        itemA: CostPerUseItem(
          name: 'Budget',
          price: 500,
          inputMode: UsageInputMode.totalUses,
          directTotalUses: 50, // 10 / use
        ),
        itemB: CostPerUseItem(
          name: 'Durable',
          price: 1200,
          inputMode: UsageInputMode.totalUses,
          directTotalUses: 200, // 6 / use
        ),
      );

      final cmp = state.compare();
      expect(cmp, isNotNull);
      expect(cmp!.winner, CostWinner.b);
      expect(cmp.percentCheaperPerUse, closeTo(40.0, 1e-9));
      expect(cmp.winsImmediately, isFalse);
      expect(cmp.breakEvenUses, 120);
    });

    test('marks immediate winner when cheaper upfront also has lower cost/use', () {
      const state = CostPerUseState(
        isCompareMode: true,
        itemA: CostPerUseItem(price: 400, directTotalUses: 100), // 4/use
        itemB: CostPerUseItem(price: 600, directTotalUses: 100), // 6/use
      );

      final cmp = state.compare();
      expect(cmp!.winner, CostWinner.a);
      expect(cmp.winsImmediately, isTrue);
      expect(cmp.breakEvenUses, isNull);
    });

    test('round-trips JSON cleanly', () {
      const original = CostPerUseState(
        isCompareMode: true,
        itemA: CostPerUseItem(
          name: 'A',
          price: 1000,
          inputMode: UsageInputMode.frequencyLifespan,
          usesPerPeriod: 3,
          frequencyPeriod: FrequencyPeriod.week,
          lifespanValue: 18,
          lifespanUnit: LifespanUnit.months,
        ),
        itemB: CostPerUseItem(name: 'B', price: 500, directTotalUses: 40),
      );

      final restored = CostPerUseState.fromJson(original.toJson());
      expect(restored.isCompareMode, isTrue);
      expect(restored.itemA.frequencyPeriod, FrequencyPeriod.week);
      expect(restored.itemA.lifespanUnit, LifespanUnit.months);
      expect(restored.itemB.directTotalUses, 40);
    });
  });
}
