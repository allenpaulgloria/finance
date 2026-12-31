import 'package:flutter/material.dart';
import 'package:gastos/domain/models/restaurant_state.dart';
import 'package:gastos/ui/core/theme/app_theme.dart';
import 'package:gastos/ui/features/restaurant/view_models/restaurant_view_model.dart';

class RestaurantView extends StatefulWidget {
  const RestaurantView({super.key, required this.viewModel});

  final RestaurantViewModel viewModel;

  @override
  State<RestaurantView> createState() => _RestaurantViewState();
}

class _RestaurantViewState extends State<RestaurantView> {
  final _dishController = TextEditingController();
  final _noteController = TextEditingController();
  final _dishFocusNode = FocusNode();
  int _draftQty = 1;

  @override
  void dispose() {
    _dishController.dispose();
    _noteController.dispose();
    _dishFocusNode.dispose();
    super.dispose();
  }

  void _submitNewOrder() {
    final dish = _dishController.text.trim();
    if (dish.isEmpty) return;
    widget.viewModel.addOrder(
      dishName: dish,
      quantity: _draftQty,
      note: _noteController.text.trim(),
    );
    _dishController.clear();
    _noteController.clear();
    setState(() => _draftQty = 1);
    _dishFocusNode.requestFocus();
  }

  Future<void> _showEditOrderSheet(OrderItem order) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _EditOrderSheet(
        order: order,
        onSave: (dishName, quantity, note) {
          widget.viewModel.updateOrder(
            order.id,
            dishName: dishName,
            quantity: quantity,
            note: note,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final state = widget.viewModel.state;
        final gastosColors = context.gastosColors;
        final progress = state.totalOrderCount == 0
            ? 0.0
            : state.servedOrderCount / state.totalOrderCount;

        return Column(
          children: [
            // Quick-Add Order Card
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              key: const Key('dine_dish_field'),
                              controller: _dishController,
                              focusNode: _dishFocusNode,
                              textCapitalization: TextCapitalization.sentences,
                              textInputAction: TextInputAction.done,
                              decoration: const InputDecoration(
                                hintText: 'Add dish or drink...',
                              ),
                              onSubmitted: (_) => _submitNewOrder(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            key: const Key('dine_add_button'),
                            onPressed: _submitNewOrder,
                            child: const Icon(Icons.add),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              key: const Key('dine_note_field'),
                              controller: _noteController,
                              textCapitalization: TextCapitalization.sentences,
                              textInputAction: TextInputAction.done,
                              decoration: const InputDecoration(
                                hintText: 'Note (e.g. no ice, extra sauce)',
                              ),
                              onSubmitted: (_) => _submitNewOrder(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: gastosColors.subtleBorder,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: _draftQty > 1
                                      ? () => setState(() => _draftQty--)
                                      : null,
                                  icon: const Icon(Icons.remove, size: 18),
                                  visualDensity: VisualDensity.compact,
                                ),
                                Text(
                                  '$_draftQty',
                                  style: AppTheme.tabular(
                                    Theme.of(context).textTheme.titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => setState(() => _draftQty++),
                                  icon: const Icon(Icons.add, size: 18),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Served Progress Banner
            if (state.totalOrderCount > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: state.allServed
                        ? gastosColors.positiveContainer
                        : Theme.of(context).colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: gastosColors.subtleBorder),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              if (state.allServed) ...[
                                Icon(
                                  Icons.check_circle,
                                  size: 18,
                                  color: gastosColors.onPositiveContainer,
                                ),
                                const SizedBox(width: 6),
                              ],
                              Text(
                                state.allServed
                                    ? 'All Served (${state.servedOrderCount} / ${state.totalOrderCount})'
                                    : 'Served ${state.servedOrderCount} / ${state.totalOrderCount}',
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: state.allServed
                                          ? gastosColors.onPositiveContainer
                                          : null,
                                    ),
                              ),
                            ],
                          ),
                          Text(
                            '${state.totalPortions} ${state.totalPortions == 1 ? 'item' : 'items'} total',
                            style: AppTheme.tabular(
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: state.allServed
                                    ? gastosColors.onPositiveContainer
                                    : gastosColors.mutedText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 6,
                          color: state.allServed
                              ? gastosColors.positive
                              : Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Orders List
            Expanded(
              child: state.orders.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.restaurant_menu_outlined,
                              size: 40,
                              color: gastosColors.mutedText,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'No orders logged yet',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Log what your table ordered and check them off as they arrive.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: gastosColors.mutedText),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: state.orders.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final order = state.orders[index];
                        return _OrderCard(
                          order: order,
                          onToggleServed: () =>
                              widget.viewModel.toggleServed(order.id),
                          onIncrement: () =>
                              widget.viewModel.incrementQuantity(order.id),
                          onDecrement: () =>
                              widget.viewModel.decrementQuantity(order.id),
                          onTap: () => _showEditOrderSheet(order),
                          onDelete: () =>
                              widget.viewModel.removeOrder(order.id),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.onToggleServed,
    required this.onIncrement,
    required this.onDecrement,
    required this.onTap,
    required this.onDelete,
  });

  final OrderItem order;
  final VoidCallback onToggleServed;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final gastosColors = context.gastosColors;
    final served = order.isServed;

    return Dismissible(
      key: ValueKey('order_${order.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          Icons.delete_outline,
          color: Theme.of(context).colorScheme.onErrorContainer,
        ),
      ),
      child: Card(
        color: served
            ? gastosColors.positiveContainer.withValues(alpha: 0.35)
            : Theme.of(context).cardTheme.color,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Row(
              children: [
                Checkbox(
                  value: served,
                  onChanged: (_) => onToggleServed(),
                  activeColor: gastosColors.positive,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.dishName,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          decoration: served
                              ? TextDecoration.lineThrough
                              : null,
                          color: served ? gastosColors.mutedText : null,
                        ),
                      ),
                      if (order.note.isNotEmpty)
                        Text(
                          order.note,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: gastosColors.mutedText),
                        ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: order.quantity > 1 ? onDecrement : null,
                      icon: const Icon(Icons.remove_circle_outline, size: 20),
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Decrease quantity',
                    ),
                    Text(
                      '${order.quantity}',
                      style: AppTheme.tabular(
                        Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onIncrement,
                      icon: const Icon(Icons.add_circle_outline, size: 20),
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Increase quantity',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EditOrderSheet extends StatefulWidget {
  const _EditOrderSheet({required this.order, required this.onSave});

  final OrderItem order;
  final void Function(String dishName, int quantity, String note) onSave;

  @override
  State<_EditOrderSheet> createState() => _EditOrderSheetState();
}

class _EditOrderSheetState extends State<_EditOrderSheet> {
  late final TextEditingController _dishCtrl;
  late final TextEditingController _noteCtrl;
  late int _qty;

  @override
  void initState() {
    super.initState();
    _dishCtrl = TextEditingController(text: widget.order.dishName);
    _noteCtrl = TextEditingController(text: widget.order.note);
    _qty = widget.order.quantity;
  }

  @override
  void dispose() {
    _dishCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final dish = _dishCtrl.text.trim();
    if (dish.isEmpty) return;
    widget.onSave(dish, _qty, _noteCtrl.text.trim());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 4,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Edit Order',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _dishCtrl,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Dish Name'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                'Quantity',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              IconButton.outlined(
                onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                icon: const Icon(Icons.remove, size: 18),
                visualDensity: VisualDensity.compact,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  '$_qty',
                  style: AppTheme.tabular(
                    Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              IconButton.outlined(
                onPressed: () => setState(() => _qty++),
                icon: const Icon(Icons.add, size: 18),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteCtrl,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Note (optional)',
              hintText: 'e.g. no ice, less spicy',
            ),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
    );
  }
}
