import 'package:flutter_test/flutter_test.dart';
import 'package:gastos/domain/models/comparison_state.dart';

void main() {
  group('ComparisonState', () {
    test('normalizes g vs kg and identifies best value and % difference', () {
      const state = ComparisonState(
        category: MeasurementCategory.weight,
        rateBasis: RateBasis.per100,
        items: [
          ComparisonItem(
            id: 'a',
            name: 'Small',
            price: 100,
            packCount: 1,
            amountPerUnit: 500,
            unit: MeasurementUnit.g,
          ),
          ComparisonItem(
            id: 'b',
            name: 'Big',
            price: 160,
            packCount: 1,
            amountPerUnit: 1,
            unit: MeasurementUnit.kg,
          ),
        ],
      );

      final eval = state.evaluate();
      expect(eval.hasComparison, isTrue);
      expect(eval.isTie, isFalse);
      expect(eval.bestItemIds, ['b']);
      expect(eval.results['b']!.rate, closeTo(16.0, 1e-9));
      expect(eval.results['a']!.rate, closeTo(20.0, 1e-9));
      expect(eval.results['a']!.percentMoreExpensive, closeTo(25.0, 1e-9));
      expect(eval.savingsVsNextBestPercent, closeTo(20.0, 1e-9));
    });

    test('handles multi-pack volume (6 x 330 ml vs 1.5 L) and per1 rate basis', () {
      const state = ComparisonState(
        category: MeasurementCategory.volume,
        rateBasis: RateBasis.per1,
        items: [
          ComparisonItem(
            id: 'pack',
            price: 198,
            packCount: 6,
            amountPerUnit: 330,
            unit: MeasurementUnit.ml,
          ),
          ComparisonItem(
            id: 'bottle',
            price: 90,
            packCount: 1,
            amountPerUnit: 1.5,
            unit: MeasurementUnit.l,
          ),
        ],
      );

      final eval = state.evaluate();
      expect(eval.results['pack']!.rate, closeTo(0.10, 1e-9));
      expect(eval.results['bottle']!.rate, closeTo(0.06, 1e-9));
      expect(eval.bestItemIds, ['bottle']);
    });

    test('handles exact ties gracefully', () {
      const state = ComparisonState(
        category: MeasurementCategory.count,
        rateBasis: RateBasis.per100, // Count always evaluates per 1 pc
        items: [
          ComparisonItem(id: '1', price: 50, packCount: 1, amountPerUnit: 10, unit: MeasurementUnit.pcs),
          ComparisonItem(id: '2', price: 100, packCount: 2, amountPerUnit: 10, unit: MeasurementUnit.pcs),
        ],
      );

      final eval = state.evaluate();
      expect(eval.isTie, isTrue);
      expect(eval.bestItemIds, containsAll(['1', '2']));
      expect(eval.results['1']!.rate, closeTo(5.0, 1e-9));
      expect(eval.results['1']!.isTie, isTrue);
    });

    test('round-trips JSON cleanly', () {
      final original = ComparisonState(
        category: MeasurementCategory.volume,
        rateBasis: RateBasis.per1,
        items: const [
          ComparisonItem(id: 'a', name: 'Cans', price: 150, packCount: 6, amountPerUnit: 330, unit: MeasurementUnit.ml),
          ComparisonItem(id: 'b', name: 'Bottle', price: 95, packCount: 1, amountPerUnit: 1.5, unit: MeasurementUnit.l),
        ],
      );

      final restored = ComparisonState.fromJson(original.toJson());
      expect(restored.category, MeasurementCategory.volume);
      expect(restored.rateBasis, RateBasis.per1);
      expect(restored.items.length, 2);
      expect(restored.items.first.packCount, 6);
    });
  });
}
