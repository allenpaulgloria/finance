import 'package:flutter/material.dart';
import 'package:gastos/data/repositories/scratchpad_repository.dart';
import 'package:gastos/ui/core/theme/app_theme.dart';
import 'package:gastos/ui/core/theme/theme_view_model.dart';
import 'package:gastos/ui/core/widgets/broken_peso_icon.dart';
import 'package:gastos/ui/core/widgets/confirm_dialog.dart';
import 'package:gastos/ui/features/cash/view_models/cash_view_model.dart';
import 'package:gastos/ui/features/cash/views/cash_view.dart';
import 'package:gastos/ui/features/comparison/view_models/comparison_view_model.dart';
import 'package:gastos/ui/features/comparison/views/comparison_view.dart';
import 'package:gastos/ui/features/cost_per_use/view_models/cost_per_use_view_model.dart';
import 'package:gastos/ui/features/cost_per_use/views/cost_per_use_view.dart';
import 'package:gastos/ui/features/restaurant/view_models/restaurant_view_model.dart';
import 'package:gastos/ui/features/restaurant/views/restaurant_view.dart';
import 'package:gastos/ui/features/shopping/view_models/shopping_view_model.dart';
import 'package:gastos/ui/features/shopping/views/shopping_view.dart';

class GastosApp extends StatefulWidget {
  const GastosApp({super.key, required this.repository});

  final ScratchpadRepository repository;

  @override
  State<GastosApp> createState() => _GastosAppState();
}

class _GastosAppState extends State<GastosApp> {
  late final ThemeViewModel _themeViewModel;
  late final CashViewModel _cashViewModel;
  late final ShoppingViewModel _shoppingViewModel;
  late final RestaurantViewModel _restaurantViewModel;
  late final ComparisonViewModel _comparisonViewModel;
  late final CostPerUseViewModel _costPerUseViewModel;

  @override
  void initState() {
    super.initState();
    _themeViewModel = ThemeViewModel(repository: widget.repository);
    _cashViewModel = CashViewModel(repository: widget.repository);
    _shoppingViewModel = ShoppingViewModel(repository: widget.repository);
    _restaurantViewModel = RestaurantViewModel(repository: widget.repository);
    _comparisonViewModel = ComparisonViewModel(repository: widget.repository);
    _costPerUseViewModel = CostPerUseViewModel(repository: widget.repository);
  }

  @override
  void dispose() {
    _themeViewModel.dispose();
    _cashViewModel.dispose();
    _shoppingViewModel.dispose();
    _restaurantViewModel.dispose();
    _comparisonViewModel.dispose();
    _costPerUseViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _themeViewModel,
      builder: (context, _) {
        return MaterialApp(
          title: 'Gastos',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _themeViewModel.themeMode,
          home: GastosShell(
            themeViewModel: _themeViewModel,
            cashViewModel: _cashViewModel,
            shoppingViewModel: _shoppingViewModel,
            restaurantViewModel: _restaurantViewModel,
            comparisonViewModel: _comparisonViewModel,
            costPerUseViewModel: _costPerUseViewModel,
          ),
        );
      },
    );
  }
}

class GastosShell extends StatefulWidget {
  const GastosShell({
    super.key,
    required this.themeViewModel,
    required this.cashViewModel,
    required this.shoppingViewModel,
    required this.restaurantViewModel,
    required this.comparisonViewModel,
    required this.costPerUseViewModel,
  });

  final ThemeViewModel themeViewModel;
  final CashViewModel cashViewModel;
  final ShoppingViewModel shoppingViewModel;
  final RestaurantViewModel restaurantViewModel;
  final ComparisonViewModel comparisonViewModel;
  final CostPerUseViewModel costPerUseViewModel;

  @override
  State<GastosShell> createState() => _GastosShellState();
}

class _GastosShellState extends State<GastosShell> {
  int _selectedIndex = 0;

  static const _tabTitles = [
    'Gastos',
    'Shopping List',
    'Restaurant Orders',
    'Unit Compare',
    'Cost Per Use',
  ];

  Future<void> _handleClearCurrentTab() async {
    switch (_selectedIndex) {
      case 0:
        final confirmed = await showConfirmResetDialog(
          context,
          title: 'Clear Cash & Expenses?',
          message:
              'This clears starting cash, extra cash, and all expense entries.',
        );
        if (confirmed) widget.cashViewModel.reset();
      case 1:
        final confirmed = await showConfirmResetDialog(
          context,
          title: 'Clear Entire Shopping List?',
          message: 'This removes all unchecked and checked shopping items.',
        );
        if (confirmed) widget.shoppingViewModel.clearAll();
      case 2:
        final confirmed = await showConfirmResetDialog(
          context,
          title: 'Clear Restaurant Orders?',
          message: 'This removes all logged dishes and served statuses.',
        );
        if (confirmed) widget.restaurantViewModel.reset();
      case 3:
        final confirmed = await showConfirmResetDialog(
          context,
          title: 'Reset Unit Comparison?',
          message: 'This clears all comparison items back to two blank cards.',
        );
        if (confirmed) widget.comparisonViewModel.reset();
      case 4:
        final confirmed = await showConfirmResetDialog(
          context,
          title: 'Reset Cost Per Use?',
          message: 'This clears all entered prices and usage estimates.',
        );
        if (confirmed) widget.costPerUseViewModel.reset();
    }
  }

  List<Widget> _buildAppBarActions(BuildContext context) {
    final platformBrightness = MediaQuery.platformBrightnessOf(context);
    final isDark = widget.themeViewModel.isEffectivelyDark(platformBrightness);

    return [
      if (_selectedIndex == 1)
        ListenableBuilder(
          listenable: widget.shoppingViewModel,
          builder: (context, _) {
            if (widget.shoppingViewModel.state.checkedCount == 0) {
              return const SizedBox.shrink();
            }
            return TextButton(
              onPressed: widget.shoppingViewModel.clearChecked,
              child: const Text('Clear checked'),
            );
          },
        ),
      IconButton(
        key: const Key('clear_tab_button'),
        onPressed: _handleClearCurrentTab,
        icon: const Icon(Icons.refresh_rounded),
        tooltip: 'Reset this tab',
      ),
      IconButton(
        key: const Key('theme_toggle_button'),
        onPressed: () => widget.themeViewModel.toggle(platformBrightness),
        icon: Icon(
          isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
        ),
        tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BrokenPesoIcon(size: 26),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                _tabTitles[_selectedIndex],
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: _buildAppBarActions(context),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          CashView(viewModel: widget.cashViewModel),
          ShoppingView(viewModel: widget.shoppingViewModel),
          RestaurantView(viewModel: widget.restaurantViewModel),
          ComparisonView(viewModel: widget.comparisonViewModel),
          CostPerUseView(viewModel: widget.costPerUseViewModel),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          FocusScope.of(context).unfocus();
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.payments_outlined),
            selectedIcon: Icon(Icons.payments),
            label: 'Cash',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Shop',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu),
            label: 'Dine',
          ),
          NavigationDestination(
            icon: Icon(Icons.balance_outlined),
            selectedIcon: Icon(Icons.balance),
            label: 'Compare',
          ),
          NavigationDestination(
            icon: Icon(Icons.calculate_outlined),
            selectedIcon: Icon(Icons.calculate),
            label: 'Cost/Use',
          ),
        ],
      ),
    );
  }
}
