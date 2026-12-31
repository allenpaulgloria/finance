import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastos/app.dart';
import 'package:gastos/data/repositories/scratchpad_repository.dart';
import 'package:gastos/data/services/local_storage_service.dart';
import 'package:gastos/ui/features/cost_per_use/views/cost_per_use_view.dart';

void main() {
  Widget buildTestApp() {
    final repo = ScratchpadRepository(store: MemoryKeyValueStore());
    return GastosApp(repository: repo);
  }

  testWidgets('Cash tab computes Change to Return and supports resetting', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());

    // Enter starting cash
    await tester.enterText(find.byKey(const Key('starting_cash_field')), '1000');
    await tester.pump();
    expect(find.text('1,000.00'), findsAtLeastNWidgets(2));

    // Add an expense via bottom sheet
    await tester.tap(find.text('Expense'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Unit Price'), '125');
    await tester.enterText(find.widgetWithText(TextField, 'Qty'), '2');
    await tester.enterText(
      find.widgetWithText(TextField, 'Label (optional)'),
      'Coffee',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add Expense'));
    await tester.pumpAndSettle();

    expect(find.text('Coffee'), findsOneWidget);
    expect(find.text('750.00'), findsOneWidget); // Change to Return
    expect(find.text('250.00'), findsAtLeastNWidgets(2)); // Line total + Total Spent

    // Reset Cash tab via AppBar button
    await tester.tap(find.byKey(const Key('clear_tab_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Clear'));
    await tester.pumpAndSettle();

    expect(find.text('Coffee'), findsNothing);
    expect(find.text('No expenses logged yet'), findsOneWidget);
  });

  testWidgets('Shopping tab adds items, checks off to bottom, and computes totals', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());

    await tester.tap(find.text('Shop'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('shop_name_field')), 'Eggs');
    await tester.enterText(find.byKey(const Key('shop_qty_field')), '1 tray');
    await tester.enterText(find.byKey(const Key('shop_price_field')), '210');
    await tester.tap(find.byKey(const Key('shop_add_button')));
    await tester.pumpAndSettle();

    expect(find.text('Eggs'), findsOneWidget);
    expect(find.text('Checked 0 / 1'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(find.text('Checked 1 / 1'), findsOneWidget);
    expect(find.text('Checked (1)'), findsOneWidget);
    expect(find.text('Clear checked'), findsOneWidget);
  });

  testWidgets('Restaurant tab logs orders without prices and tracks Served count', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());

    await tester.tap(find.text('Dine'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('dine_dish_field')), 'Pork Sisig');
    await tester.enterText(find.byKey(const Key('dine_note_field')), 'extra chili');
    await tester.tap(find.byKey(const Key('dine_add_button')));
    await tester.pumpAndSettle();

    expect(find.text('Pork Sisig'), findsOneWidget);
    expect(find.text('Served 0 / 1'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(find.text('All Served (1 / 1)'), findsOneWidget);
  });

  testWidgets('Unit Compare tab highlights Best Value across items', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());

    await tester.tap(find.text('Compare'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('compare_price_0')), '100');
    await tester.enterText(find.byKey(const Key('compare_amount_0')), '500');
    await tester.enterText(find.byKey(const Key('compare_price_1')), '150');
    await tester.enterText(find.byKey(const Key('compare_amount_1')), '1000');
    await tester.pumpAndSettle();

    expect(find.text('Best Value'), findsOneWidget);
    expect(find.textContaining('Item 2 is Best Value'), findsOneWidget);
  });

  testWidgets('Cost Per Use tab computes single cost/use and A vs B comparison', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());

    await tester.tap(find.text('Cost/Use'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('cpu_a_price')), '1000');
    await tester.enterText(find.byKey(const Key('cpu_a_total_uses')), '50');
    await tester.pumpAndSettle();

    expect(find.text('20.00'), findsAtLeastNWidgets(2));

    // Switch to Compare A vs B
    await tester.tap(find.text('Compare A vs B'));
    await tester.pumpAndSettle();

    final cpuScrollable = find
        .descendant(
          of: find.byType(CostPerUseView),
          matching: find.byType(Scrollable),
        )
        .first;

    await tester.scrollUntilVisible(
      find.byKey(const Key('cpu_b_total_uses')),
      250,
      scrollable: cpuScrollable,
    );
    await tester.enterText(find.byKey(const Key('cpu_b_price')), '2000');
    await tester.enterText(find.byKey(const Key('cpu_b_total_uses')), '200');
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.textContaining('Option B wins'),
      -250,
      scrollable: cpuScrollable,
    );
    expect(find.textContaining('Option B wins'), findsOneWidget);
    expect(
      find.textContaining('Break-even: use Option B at least 100 times'),
      findsOneWidget,
    );
  });

  testWidgets('AppBar theme toggle switches theme cleanly', (tester) async {
    await tester.pumpWidget(buildTestApp());

    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
    await tester.tap(find.byKey(const Key('theme_toggle_button')));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
  });
}
