import 'package:flutter/material.dart';
import 'package:gastos/domain/models/comparison_state.dart';
import 'package:gastos/ui/core/theme/app_theme.dart';
import 'package:gastos/ui/core/utils/number_formatter.dart';
import 'package:gastos/ui/features/comparison/view_models/comparison_view_model.dart';

class ComparisonView extends StatelessWidget {
  const ComparisonView({super.key, required this.viewModel});

  final ComparisonViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final state = viewModel.state;
        final evaluation = viewModel.evaluation;
        final gastosColors = context.gastosColors;
        final rateSuffix = state.category.rateSuffix(state.rateBasis);

        String labelFor(int index, ComparisonItem item) {
          return item.name.trim().isEmpty ? 'Item ${index + 1}' : item.name;
        }

        String? bestSummaryText;
        if (evaluation.hasComparison) {
          if (evaluation.isTie) {
            bestSummaryText =
                'Tied for Best Value at ${NumberFormatter.unitRate(evaluation.bestRate!)} $rateSuffix';
          } else {
            final bestId = evaluation.bestItemIds.first;
            final bestIndex = state.items.indexWhere((i) => i.id == bestId);
            final bestName = bestIndex >= 0
                ? labelFor(bestIndex, state.items[bestIndex])
                : 'Best Item';
            final savings = evaluation.savingsVsNextBestPercent;
            bestSummaryText = savings != null
                ? '$bestName is Best Value (${NumberFormatter.percent(savings)} cheaper)'
                : '$bestName is Best Value';
          }
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            // Category Selector
            SegmentedButton<MeasurementCategory>(
              segments: const [
                ButtonSegment(
                  value: MeasurementCategory.weight,
                  label: Text('Weight (g/kg)'),
                ),
                ButtonSegment(
                  value: MeasurementCategory.volume,
                  label: Text('Volume (ml/L)'),
                ),
                ButtonSegment(
                  value: MeasurementCategory.count,
                  label: Text('Count (pcs)'),
                ),
              ],
              selected: {state.category},
              onSelectionChanged: (set) => viewModel.setCategory(set.first),
            ),

            // Rate Basis Toggle (Weight & Volume only)
            if (state.category != MeasurementCategory.count) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Show rate as',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: gastosColors.mutedText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SegmentedButton<RateBasis>(
                    segments: [
                      ButtonSegment(
                        value: RateBasis.per100,
                        label: Text('per 100 ${state.category.baseUnitSymbol}'),
                      ),
                      ButtonSegment(
                        value: RateBasis.per1,
                        label: Text('per 1 ${state.category.baseUnitSymbol}'),
                      ),
                    ],
                    selected: {state.rateBasis},
                    onSelectionChanged: (set) =>
                        viewModel.setRateBasis(set.first),
                  ),
                ],
              ),
            ],

            // Winner Summary Banner
            if (bestSummaryText != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: gastosColors.positiveContainer,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: gastosColors.positive.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.verified_rounded,
                      color: gastosColors.onPositiveContainer,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        bestSummaryText,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: gastosColors.onPositiveContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 12),

            // Dynamic Item Cards
            for (var i = 0; i < state.items.length; i++) ...[
              _ComparisonItemCard(
                key: ValueKey('${state.items[i].id}_${viewModel.resetVersion}'),
                index: i,
                item: state.items[i],
                category: state.category,
                rateBasis: state.rateBasis,
                result: evaluation.results[state.items[i].id],
                showComparisonBadges: evaluation.hasComparison,
                canRemove: state.items.length > 2,
                onChanged: ({
                  String? name,
                  double? price,
                  bool clearPrice = false,
                  double? packCount,
                  double? amountPerUnit,
                  bool clearAmount = false,
                  MeasurementUnit? unit,
                }) {
                  viewModel.updateItem(
                    state.items[i].id,
                    name: name,
                    price: price,
                    clearPrice: clearPrice,
                    packCount: packCount,
                    amountPerUnit: amountPerUnit,
                    clearAmount: clearAmount,
                    unit: unit,
                  );
                },
                onRemove: () => viewModel.removeItem(state.items[i].id),
              ),
              const SizedBox(height: 10),
            ],

            OutlinedButton.icon(
              key: const Key('compare_add_item_button'),
              onPressed: viewModel.addItem,
              icon: const Icon(Icons.add),
              label: const Text('Add Another Item'),
            ),
          ],
        );
      },
    );
  }
}

class _ComparisonItemCard extends StatefulWidget {
  const _ComparisonItemCard({
    super.key,
    required this.index,
    required this.item,
    required this.category,
    required this.rateBasis,
    required this.result,
    required this.showComparisonBadges,
    required this.canRemove,
    required this.onChanged,
    required this.onRemove,
  });

  final int index;
  final ComparisonItem item;
  final MeasurementCategory category;
  final RateBasis rateBasis;
  final ComparisonItemResult? result;
  final bool showComparisonBadges;
  final bool canRemove;
  final void Function({
    String? name,
    double? price,
    bool clearPrice,
    double? packCount,
    double? amountPerUnit,
    bool clearAmount,
    MeasurementUnit? unit,
  })
  onChanged;
  final VoidCallback onRemove;

  @override
  State<_ComparisonItemCard> createState() => _ComparisonItemCardState();
}

class _ComparisonItemCardState extends State<_ComparisonItemCard> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _packCtrl;
  late final TextEditingController _amountCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.item.name);
    _priceCtrl = TextEditingController(
      text: NumberFormatter.editable(widget.item.price),
    );
    _packCtrl = TextEditingController(
      text: NumberFormatter.editable(widget.item.packCount),
    );
    _amountCtrl = TextEditingController(
      text: NumberFormatter.editable(widget.item.amountPerUnit),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _packCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gastosColors = context.gastosColors;
    final res = widget.result;
    final isBest = widget.showComparisonBadges && (res?.isBest ?? false);
    final units = widget.category.units;
    final rateSuffix = widget.category.rateSuffix(widget.rateBasis);
    final totalBase = widget.item.totalBaseUnits;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isBest ? gastosColors.positive : gastosColors.subtleBorder,
          width: isBest ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row: editable name + badge + remove
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: 'Item ${widget.index + 1}',
                      isDense: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    onChanged: (val) => widget.onChanged(name: val),
                  ),
                ),
                if (widget.showComparisonBadges && res != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: res.isBest
                          ? gastosColors.positiveContainer
                          : gastosColors.warningContainer,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      res.isBest
                          ? (res.isTie ? 'Tied Best' : 'Best Value')
                          : '+${NumberFormatter.percent(res.percentMoreExpensive)}',
                      style: AppTheme.tabular(
                        Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: res.isBest
                              ? gastosColors.onPositiveContainer
                              : gastosColors.onWarningContainer,
                        ),
                      ),
                    ),
                  ),
                if (widget.canRemove)
                  IconButton(
                    onPressed: widget.onRemove,
                    icon: Icon(
                      Icons.delete_outline,
                      size: 20,
                      color: gastosColors.mutedText,
                    ),
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Remove item',
                  ),
              ],
            ),
            const SizedBox(height: 10),

            // Inputs row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    key: Key('compare_price_${widget.index}'),
                    controller: _priceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Price',
                      hintText: '0.00',
                    ),
                    onChanged: (raw) {
                      final val = NumberFormatter.parse(raw);
                      widget.onChanged(price: val, clearPrice: val == null);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TextField(
                    key: Key('compare_pack_${widget.index}'),
                    controller: _packCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Pack',
                      hintText: '1',
                    ),
                    onChanged: (raw) {
                      final val = NumberFormatter.parse(raw);
                      widget.onChanged(
                        packCount: (val != null && val > 0) ? val : 1.0,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: TextField(
                    key: Key('compare_amount_${widget.index}'),
                    controller: _amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: widget.category == MeasurementCategory.count
                          ? 'Count'
                          : 'Size',
                      hintText: widget.category == MeasurementCategory.count
                          ? '12'
                          : '330',
                    ),
                    onChanged: (raw) {
                      final val = NumberFormatter.parse(raw);
                      widget.onChanged(
                        amountPerUnit: val,
                        clearAmount: val == null,
                      );
                    },
                  ),
                ),
                if (units.length > 1) ...[
                  const SizedBox(width: 6),
                  Column(
                    children: [
                      DropdownButtonHideUnderline(
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).inputDecorationTheme.fillColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: gastosColors.subtleBorder,
                            ),
                          ),
                          child: DropdownButton<MeasurementUnit>(
                            value: units.contains(widget.item.unit)
                                ? widget.item.unit
                                : units.first,
                            isDense: true,
                            items: units
                                .map(
                                  (u) => DropdownMenuItem(
                                    value: u,
                                    child: Text(
                                      u.symbol,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (u) {
                              if (u != null) widget.onChanged(unit: u);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),

            // Live Rate Readout
            if (res != null && totalBase != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total: ${NumberFormatter.compact(totalBase)} ${widget.category.baseUnitSymbol}',
                      style: AppTheme.tabular(
                        Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: gastosColors.mutedText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '${NumberFormatter.unitRate(res.rate)} $rateSuffix',
                      style: AppTheme.tabular(
                        Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: isBest
                              ? gastosColors.positive
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
