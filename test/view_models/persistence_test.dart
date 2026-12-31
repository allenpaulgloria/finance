import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastos/data/repositories/scratchpad_repository.dart';
import 'package:gastos/data/services/local_storage_service.dart';
import 'package:gastos/domain/models/comparison_state.dart';
import 'package:gastos/domain/models/cost_per_use_state.dart';
import 'package:gastos/ui/core/theme/theme_view_model.dart';
import 'package:gastos/ui/features/cash/view_models/cash_view_model.dart';
import 'package:gastos/ui/features/comparison/view_models/comparison_view_model.dart';
import 'package:gastos/ui/features/cost_per_use/view_models/cost_per_use_view_model.dart';
import 'package:gastos/ui/features/restaurant/view_models/restaurant_view_model.dart';
import 'package:gastos/ui/features/shopping/view_models/shopping_view_model.dart';

void main() {
  test('all view models persist and restore last input across restarts', () async {
    final store = MemoryKeyValueStore();
    final repo = ScratchpadRepository(store: store);

    final themeVm = ThemeViewModel(repository: repo);
    await themeVm.toggle(Brightness.light);

    final cashVm = CashViewModel(repository: repo);
    cashVm.setStartingCash(2000);
    cashVm.addExtraCash(label: 'ATM', amount: 500);
    cashVm.addExpense(label: 'Gas', quantity: 1, unitPrice: 1200);

    final shopVm = ShoppingViewModel(repository: repo);
    shopVm.addItem(name: 'Milk', qtyNote: '2L', price: 180);
    shopVm.toggleChecked(shopVm.state.items.first.id);

    final dineVm = RestaurantViewModel(repository: repo);
    dineVm.addOrder(dishName: 'Ramen', quantity: 2, note: 'extra chashu');
    dineVm.toggleServed(dineVm.state.orders.first.id);

    final compareVm = ComparisonViewModel(repository: repo);
    compareVm.setCategory(MeasurementCategory.volume);
    compareVm.updateItem(compareVm.state.items[0].id, price: 85, amountPerUnit: 1, unit: MeasurementUnit.l);

    final cpuVm = CostPerUseViewModel(repository: repo);
    cpuVm.setCompareMode(true);
    cpuVm.updateItemA(const CostPerUseItem(name: 'Jacket', price: 2500, directTotalUses: 100));

    // Simulate fresh app launch with the same backing store
    final freshRepo = ScratchpadRepository(store: store);
    expect(ThemeViewModel(repository: freshRepo).themeMode, ThemeMode.dark);

    final restoredCash = CashViewModel(repository: freshRepo);
    expect(restoredCash.state.totalCash, 2500);
    expect(restoredCash.state.changeToReturn, 1300);

    final restoredShop = ShoppingViewModel(repository: freshRepo);
    expect(restoredShop.state.items.single.name, 'Milk');
    expect(restoredShop.state.items.single.isChecked, isTrue);

    final restoredDine = RestaurantViewModel(repository: freshRepo);
    expect(restoredDine.state.orders.single.dishName, 'Ramen');
    expect(restoredDine.state.orders.single.isServed, isTrue);

    final restoredCompare = ComparisonViewModel(repository: freshRepo);
    expect(restoredCompare.state.category, MeasurementCategory.volume);
    expect(restoredCompare.state.items.first.price, 85);

    final restoredCpu = CostPerUseViewModel(repository: freshRepo);
    expect(restoredCpu.state.isCompareMode, isTrue);
    expect(restoredCpu.state.itemA.costPerUse, closeTo(25.0, 1e-9));
  });
}
