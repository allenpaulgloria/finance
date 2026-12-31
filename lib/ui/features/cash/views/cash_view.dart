import 'package:flutter/material.dart';
import 'package:gastos/domain/models/cash_state.dart';
import 'package:gastos/ui/core/theme/app_theme.dart';
import 'package:gastos/ui/core/utils/number_formatter.dart';
import 'package:gastos/ui/features/cash/view_models/cash_view_model.dart';

class CashView extends StatefulWidget {
  const CashView({super.key, required this.viewModel});

  final CashViewModel viewModel;

  @override
  State<CashView> createState() => _CashViewState();
}

class _CashViewState extends State<CashView> {
  late final TextEditingController _startingCashController;
  late int _lastResetVersion;

  @override
  void initState() {
    super.initState();
    _lastResetVersion = widget.viewModel.resetVersion;
    final initial = widget.viewModel.state.startingCash;
    _startingCashController = TextEditingController(
      text: initial == 0 ? '' : NumberFormatter.editable(initial),
    );
    widget.viewModel.addListener(_handleViewModelChanged);
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_handleViewModelChanged);
    _startingCashController.dispose();
    super.dispose();
  }

  void _handleViewModelChanged() {
    if (_lastResetVersion != widget.viewModel.resetVersion) {
      _lastResetVersion = widget.viewModel.resetVersion;
      _startingCashController.clear();
    }
  }

  Future<void> _showExtraCashSheet({CashAddition? existing}) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ExtraCashSheet(
        existing: existing,
        onSave: (label, amount) {
          if (existing == null) {
            widget.viewModel.addExtraCash(label: label, amount: amount);
          } else {
            widget.viewModel.updateExtraCash(
              existing.id,
              label: label,
              amount: amount,
            );
          }
        },
      ),
    );
  }

  Future<void> _showExpenseSheet({ExpenseEntry? existing}) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ExpenseSheet(
        existing: existing,
        onSave: (label, qty, unitPrice) {
          if (existing == null) {
            widget.viewModel.addExpense(
              label: label,
              quantity: qty,
              unitPrice: unitPrice,
            );
          } else {
            widget.viewModel.updateExpense(
              existing.id,
              label: label,
              quantity: qty,
              unitPrice: unitPrice,
            );
          }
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
        final scheme = Theme.of(context).colorScheme;
        final gastosColors = context.gastosColors;

        final Color summaryBg;
        final Color summaryFg;
        if (state.isOverspent) {
          summaryBg = scheme.errorContainer;
          summaryFg = scheme.onErrorContainer;
        } else if (state.totalCash > 0) {
          summaryBg = gastosColors.positiveContainer;
          summaryFg = gastosColors.onPositiveContainer;
        } else {
          summaryBg = scheme.surfaceContainerHighest;
          summaryFg = scheme.onSurface;
        }

        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'cash_add_expense_fab',
            onPressed: () => _showExpenseSheet(),
            icon: const Icon(Icons.add),
            label: const Text('Expense'),
          ),
          body: Column(
            children: [
              // Pinned Hero Summary Card
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: summaryBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: state.isOverspent
                          ? scheme.error.withValues(alpha: 0.35)
                          : gastosColors.subtleBorder,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            state.isOverspent
                                ? 'OVER BUDGET BY'
                                : 'CHANGE TO RETURN',
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                  color: summaryFg.withValues(alpha: 0.85),
                                ),
                          ),
                          if (state.isOverspent)
                            Icon(
                              Icons.warning_amber_rounded,
                              size: 20,
                              color: summaryFg,
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        NumberFormatter.amount(
                          state.isOverspent
                              ? state.changeToReturn.abs()
                              : state.changeToReturn,
                        ),
                        style: AppTheme.tabular(
                          Theme.of(context).textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: summaryFg,
                            height: 1.1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _MiniStat(
                              label: 'Total Cash',
                              value: NumberFormatter.amount(state.totalCash),
                              color: summaryFg,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 28,
                            color: summaryFg.withValues(alpha: 0.2),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _MiniStat(
                              label: 'Total Spent',
                              value: NumberFormatter.amount(state.totalSpent),
                              color: summaryFg,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  children: [
                    // Cash on Hand & Extra Cash Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    key: const Key('starting_cash_field'),
                                    controller: _startingCashController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    decoration: const InputDecoration(
                                      labelText: 'Starting Cash on Hand',
                                      hintText: '0.00',
                                    ),
                                    style: AppTheme.tabular(
                                      Theme.of(context).textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    onChanged: (raw) {
                                      final val =
                                          NumberFormatter.parse(raw) ?? 0.0;
                                      widget.viewModel.setStartingCash(val);
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                OutlinedButton.icon(
                                  onPressed: () => _showExtraCashSheet(),
                                  icon: const Icon(Icons.add, size: 18),
                                  label: const Text('Cash'),
                                ),
                              ],
                            ),
                            if (state.extraCashList.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Text(
                                'Extra Cash Received (+${NumberFormatter.amount(state.totalExtraCash)})',
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      color: gastosColors.mutedText,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 6),
                              for (final cash in state.extraCashList)
                                InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: () =>
                                      _showExtraCashSheet(existing: cash),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                      horizontal: 4,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.add_circle_outline,
                                          size: 16,
                                          color: gastosColors.positive,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            cash.label.isEmpty
                                                ? 'Extra Cash'
                                                : cash.label,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodyMedium,
                                          ),
                                        ),
                                        Text(
                                          '+${NumberFormatter.amount(cash.amount)}',
                                          style: AppTheme.tabular(
                                            Theme.of(
                                              context,
                                            ).textTheme.bodyMedium?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: gastosColors.positive,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () => widget.viewModel
                                              .removeExtraCash(cash.id),
                                          icon: const Icon(
                                            Icons.close,
                                            size: 18,
                                          ),
                                          visualDensity: VisualDensity.compact,
                                          tooltip: 'Remove extra cash',
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Expenses (${state.expenses.length})',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: gastosColors.mutedText,
                              ),
                        ),
                        if (state.expenses.isNotEmpty)
                          Text(
                            'Tap row to edit',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: gastosColors.mutedText),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (state.expenses.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 28,
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 36,
                                color: gastosColors.mutedText,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'No expenses logged yet',
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Tap "+ Expense" below to record an item with qty and unit price.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: gastosColors.mutedText),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      for (var i = 0; i < state.expenses.length; i++) ...[
                        _ExpenseRowCard(
                          entry: state.expenses[i],
                          fallbackLabel:
                              'Expense #${state.expenses.length - i}',
                          onTap: () =>
                              _showExpenseSheet(existing: state.expenses[i]),
                          onDelete: () => widget.viewModel.removeExpense(
                            state.expenses[i].id,
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: color.withValues(alpha: 0.78),
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: AppTheme.tabular(
            Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _ExpenseRowCard extends StatelessWidget {
  const _ExpenseRowCard({
    required this.entry,
    required this.fallbackLabel,
    required this.onTap,
    required this.onDelete,
  });

  final ExpenseEntry entry;
  final String fallbackLabel;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final gastosColors = context.gastosColors;
    final title = entry.label.isEmpty ? fallbackLabel : entry.label;
    final hasMultiple = (entry.quantity - 1.0).abs() > 1e-9;

    return Dismissible(
      key: ValueKey('expense_${entry.id}'),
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
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (hasMultiple)
                        Text(
                          '${NumberFormatter.compact(entry.quantity)} × ${NumberFormatter.amount(entry.unitPrice)}',
                          style: AppTheme.tabular(
                            Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: gastosColors.mutedText,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  NumberFormatter.amount(entry.total),
                  style: AppTheme.tabular(
                    Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.delete_outline,
                    size: 20,
                    color: gastosColors.mutedText,
                  ),
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Delete expense',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExtraCashSheet extends StatefulWidget {
  const _ExtraCashSheet({required this.existing, required this.onSave});

  final CashAddition? existing;
  final void Function(String label, double amount) onSave;

  @override
  State<_ExtraCashSheet> createState() => _ExtraCashSheetState();
}

class _ExtraCashSheetState extends State<_ExtraCashSheet> {
  late final TextEditingController _amountController;
  late final TextEditingController _labelController;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.existing != null
          ? NumberFormatter.editable(widget.existing!.amount)
          : '',
    );
    _labelController = TextEditingController(
      text: widget.existing?.label ?? '',
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _labelController.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = NumberFormatter.parse(_amountController.text);
    if (amount == null || amount <= 0) return;
    widget.onSave(_labelController.text, amount);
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
            widget.existing == null ? 'Add Extra Cash' : 'Edit Extra Cash',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountController,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Amount',
              hintText: 'e.g. 500',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _labelController,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Note (optional)',
              hintText: 'e.g. ATM, Cash from partner',
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _submit,
            child: Text(widget.existing == null ? 'Add Cash' : 'Save'),
          ),
        ],
      ),
    );
  }
}

class _ExpenseSheet extends StatefulWidget {
  const _ExpenseSheet({required this.existing, required this.onSave});

  final ExpenseEntry? existing;
  final void Function(String label, double qty, double unitPrice) onSave;

  @override
  State<_ExpenseSheet> createState() => _ExpenseSheetState();
}

class _ExpenseSheetState extends State<_ExpenseSheet> {
  late final TextEditingController _priceController;
  late final TextEditingController _qtyController;
  late final TextEditingController _labelController;

  @override
  void initState() {
    super.initState();
    _priceController = TextEditingController(
      text: widget.existing != null
          ? NumberFormatter.editable(widget.existing!.unitPrice)
          : '',
    );
    _qtyController = TextEditingController(
      text: widget.existing != null
          ? NumberFormatter.editable(widget.existing!.quantity)
          : '1',
    );
    _labelController = TextEditingController(
      text: widget.existing?.label ?? '',
    );
  }

  @override
  void dispose() {
    _priceController.dispose();
    _qtyController.dispose();
    _labelController.dispose();
    super.dispose();
  }

  void _stepQty(int delta) {
    final current = NumberFormatter.parse(_qtyController.text) ?? 1;
    final next = (current + delta).clamp(1, 9999);
    _qtyController.text = NumberFormatter.editable(next.toDouble());
    setState(() {});
  }

  void _submit() {
    final parsedPrice = NumberFormatter.parse(_priceController.text);
    final parsedQty = NumberFormatter.parse(_qtyController.text) ?? 1;
    if (parsedPrice == null || parsedPrice < 0 || parsedQty <= 0) {
      return;
    }
    widget.onSave(_labelController.text, parsedQty, parsedPrice);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final unitPrice = NumberFormatter.parse(_priceController.text) ?? 0;
    final qty = NumberFormatter.parse(_qtyController.text) ?? 0;
    final lineTotal = unitPrice * qty;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.existing == null ? 'Add Expense' : 'Edit Expense',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Total: ${NumberFormatter.amount(lineTotal)}',
                  style: AppTheme.tabular(
                    Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _priceController,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Unit Price',
                    hintText: '0.00',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: Row(
                  children: [
                    IconButton.outlined(
                      onPressed: () => _stepQty(-1),
                      icon: const Icon(Icons.remove, size: 18),
                      visualDensity: VisualDensity.compact,
                    ),
                    Expanded(
                      child: TextField(
                        controller: _qtyController,
                        textAlign: TextAlign.center,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Qty',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 12,
                          ),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    IconButton.outlined(
                      onPressed: () => _stepQty(1),
                      icon: const Icon(Icons.add, size: 18),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _labelController,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Label (optional)',
              hintText: 'e.g. Parking, Groceries, Coffee',
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _submit,
            child: Text(widget.existing == null ? 'Add Expense' : 'Save Changes'),
          ),
        ],
      ),
    );
  }
}
