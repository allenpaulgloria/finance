import 'package:flutter/material.dart';
import 'package:gastos/domain/models/shopping_state.dart';
import 'package:gastos/ui/core/theme/app_theme.dart';
import 'package:gastos/ui/core/utils/number_formatter.dart';
import 'package:gastos/ui/features/shopping/view_models/shopping_view_model.dart';

class ShoppingView extends StatefulWidget {
  const ShoppingView({super.key, required this.viewModel});

  final ShoppingViewModel viewModel;

  @override
  State<ShoppingView> createState() => _ShoppingViewState();
}

class _ShoppingViewState extends State<ShoppingView> {
  final _nameController = TextEditingController();
  final _qtyNoteController = TextEditingController();
  final _priceController = TextEditingController();
  final _nameFocusNode = FocusNode();

  @override
  void dispose() {
    _nameController.dispose();
    _qtyNoteController.dispose();
    _priceController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _submitNewItem() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    final price = NumberFormatter.parse(_priceController.text);
    widget.viewModel.addItem(
      name: name,
      qtyNote: _qtyNoteController.text.trim(),
      price: price,
    );
    _nameController.clear();
    _qtyNoteController.clear();
    _priceController.clear();
    _nameFocusNode.requestFocus();
  }

  Future<void> _showEditItemSheet(ShoppingItem item) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _EditShoppingItemSheet(
        item: item,
        onSave: (name, qtyNote, price) {
          widget.viewModel.updateItem(
            item.id,
            name: name,
            qtyNote: qtyNote,
            price: price,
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
        final unchecked = state.uncheckedItems;
        final checked = state.checkedItems;
        final gastosColors = context.gastosColors;
        final progress = state.totalCount == 0
            ? 0.0
            : state.checkedCount / state.totalCount;

        return Column(
          children: [
            // Quick-Add Card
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
                              key: const Key('shop_name_field'),
                              controller: _nameController,
                              focusNode: _nameFocusNode,
                              textCapitalization: TextCapitalization.sentences,
                              textInputAction: TextInputAction.done,
                              decoration: const InputDecoration(
                                hintText: 'Add shopping item...',
                              ),
                              onSubmitted: (_) => _submitNewItem(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            key: const Key('shop_add_button'),
                            onPressed: _submitNewItem,
                            child: const Icon(Icons.add),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextField(
                              key: const Key('shop_qty_field'),
                              controller: _qtyNoteController,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                hintText: 'Qty / note (e.g. 2 packs)',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: TextField(
                              key: const Key('shop_price_field'),
                              controller: _priceController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              textInputAction: TextInputAction.done,
                              decoration: const InputDecoration(
                                hintText: 'Price (opt.)',
                              ),
                              onSubmitted: (_) => _submitNewItem(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Summary Strip
            if (state.totalCount > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: gastosColors.subtleBorder),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Checked ${state.checkedCount} / ${state.totalCount}',
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          if (state.hasAnyPrice)
                            Text(
                              'Checked: ${NumberFormatter.amount(state.checkedTotal)}  •  Total: ${NumberFormatter.amount(state.allItemsTotal)}',
                              style: AppTheme.tabular(
                                Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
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
                          color: progress == 1.0
                              ? gastosColors.positive
                              : Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Checklist
            Expanded(
              child: state.totalCount == 0
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.shopping_basket_outlined,
                              size: 40,
                              color: gastosColors.mutedText,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Your shopping list is empty',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Add items above with optional qty/note and price.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: gastosColors.mutedText),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      children: [
                        for (final item in unchecked) ...[
                          _ShoppingItemTile(
                            item: item,
                            onToggle: () =>
                                widget.viewModel.toggleChecked(item.id),
                            onTap: () => _showEditItemSheet(item),
                            onDelete: () =>
                                widget.viewModel.removeItem(item.id),
                          ),
                          const SizedBox(height: 8),
                        ],
                        if (checked.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.only(top: 10, bottom: 8),
                            child: Text(
                              'Checked (${checked.length})',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: gastosColors.mutedText,
                                  ),
                            ),
                          ),
                          for (final item in checked) ...[
                            _ShoppingItemTile(
                              item: item,
                              onToggle: () =>
                                  widget.viewModel.toggleChecked(item.id),
                              onTap: () => _showEditItemSheet(item),
                              onDelete: () =>
                                  widget.viewModel.removeItem(item.id),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ],
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _ShoppingItemTile extends StatelessWidget {
  const _ShoppingItemTile({
    required this.item,
    required this.onToggle,
    required this.onTap,
    required this.onDelete,
  });

  final ShoppingItem item;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final gastosColors = context.gastosColors;
    final muted = item.isChecked;

    return Dismissible(
      key: ValueKey('shop_${item.id}'),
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
        color: muted
            ? Theme.of(context).colorScheme.surfaceContainerLow
            : Theme.of(context).cardTheme.color,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Row(
              children: [
                Checkbox(
                  value: item.isChecked,
                  onChanged: (_) => onToggle(),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          decoration: muted ? TextDecoration.lineThrough : null,
                          color: muted ? gastosColors.mutedText : null,
                        ),
                      ),
                      if (item.qtyNote.isNotEmpty)
                        Text(
                          item.qtyNote,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: gastosColors.mutedText),
                        ),
                    ],
                  ),
                ),
                if (item.price != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    NumberFormatter.amount(item.price!),
                    style: AppTheme.tabular(
                      Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: muted ? gastosColors.mutedText : null,
                        decoration: muted ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                ],
                IconButton(
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.close,
                    size: 18,
                    color: gastosColors.mutedText,
                  ),
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Remove item',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EditShoppingItemSheet extends StatefulWidget {
  const _EditShoppingItemSheet({required this.item, required this.onSave});

  final ShoppingItem item;
  final void Function(String name, String qtyNote, double? price) onSave;

  @override
  State<_EditShoppingItemSheet> createState() => _EditShoppingItemSheetState();
}

class _EditShoppingItemSheetState extends State<_EditShoppingItemSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _priceCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.item.name);
    _qtyCtrl = TextEditingController(text: widget.item.qtyNote);
    _priceCtrl = TextEditingController(
      text: NumberFormatter.editable(widget.item.price),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    widget.onSave(
      name,
      _qtyCtrl.text.trim(),
      NumberFormatter.parse(_priceCtrl.text),
    );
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
            'Edit Shopping Item',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameCtrl,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Item Name'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _qtyCtrl,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Qty / Note (optional)',
                    hintText: 'e.g. 2 packs, 500g',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _priceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Price (opt.)',
                    hintText: '0.00',
                  ),
                  onSubmitted: (_) => _save(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
    );
  }
}
