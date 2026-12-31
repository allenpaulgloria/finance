import 'package:flutter/material.dart';
import 'package:gastos/domain/models/cost_per_use_state.dart';
import 'package:gastos/ui/core/theme/app_theme.dart';
import 'package:gastos/ui/core/utils/number_formatter.dart';
import 'package:gastos/ui/features/cost_per_use/view_models/cost_per_use_view_model.dart';

class CostPerUseView extends StatelessWidget {
  const CostPerUseView({super.key, required this.viewModel});

  final CostPerUseViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final state = viewModel.state;
        final comparison = state.isCompareMode ? viewModel.comparison : null;
        final gastosColors = context.gastosColors;

        final nameA = state.itemA.name.trim().isEmpty
            ? 'Option A'
            : state.itemA.name.trim();
        final nameB = state.itemB.name.trim().isEmpty
            ? 'Option B'
            : state.itemB.name.trim();

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            // Single vs Compare Toggle
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Single Item')),
                ButtonSegment(value: true, label: Text('Compare A vs B')),
              ],
              selected: {state.isCompareMode},
              onSelectionChanged: (set) => viewModel.setCompareMode(set.first),
            ),

            // Comparison Verdict Banner
            if (comparison != null) ...[
              const SizedBox(height: 12),
              _ComparisonVerdictBanner(
                comparison: comparison,
                nameA: nameA,
                nameB: nameB,
              ),
            ],

            const SizedBox(height: 12),

            _CostPerUseCard(
              key: ValueKey('cpu_a_${viewModel.resetVersion}'),
              slotKeyPrefix: 'cpu_a',
              badgeLabel: state.isCompareMode ? 'Option A' : null,
              isWinner:
                  comparison != null &&
                  (comparison.winner == CostWinner.a ||
                      comparison.winner == CostWinner.tie),
              isTie: comparison?.winner == CostWinner.tie,
              item: state.itemA,
              onChanged: viewModel.updateItemA,
            ),

            if (state.isCompareMode) ...[
              const SizedBox(height: 12),
              _CostPerUseCard(
                key: ValueKey('cpu_b_${viewModel.resetVersion}'),
                slotKeyPrefix: 'cpu_b',
                badgeLabel: 'Option B',
                isWinner:
                    comparison != null &&
                    (comparison.winner == CostWinner.b ||
                        comparison.winner == CostWinner.tie),
                isTie: comparison?.winner == CostWinner.tie,
                item: state.itemB,
                onChanged: viewModel.updateItemB,
              ),
            ],

            if (!state.isCompareMode && state.itemA.price == null) ...[
              const SizedBox(height: 16),
              Text(
                'Enter an item price and expected uses (or frequency × lifespan) to see how much each use really costs.',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: gastosColors.mutedText),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _ComparisonVerdictBanner extends StatelessWidget {
  const _ComparisonVerdictBanner({
    required this.comparison,
    required this.nameA,
    required this.nameB,
  });

  final CostPerUseComparison comparison;
  final String nameA;
  final String nameB;

  @override
  Widget build(BuildContext context) {
    final gastosColors = context.gastosColors;

    final String headline;
    final String? subtitle;

    if (comparison.winner == CostWinner.tie) {
      headline = 'Tied — Both options have the exact same cost per use';
      subtitle = null;
    } else {
      final winnerName = comparison.winner == CostWinner.a ? nameA : nameB;
      final loserName = comparison.winner == CostWinner.a ? nameB : nameA;
      headline =
          '$winnerName wins — ${NumberFormatter.percent(comparison.percentCheaperPerUse)} lower cost / use';
      if (comparison.winsImmediately) {
        subtitle = 'Lower upfront price and lower cost per use.';
      } else if (comparison.breakEvenUses != null) {
        subtitle =
            'Break-even: use $winnerName at least ${comparison.breakEvenUses} times to beat $loserName.';
      } else {
        subtitle = null;
      }
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: gastosColors.positiveContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: gastosColors.positive.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.insights_rounded,
            color: gastosColors.onPositiveContainer,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  headline,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: gastosColors.onPositiveContainer,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: gastosColors.onPositiveContainer.withValues(
                        alpha: 0.9,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CostPerUseCard extends StatefulWidget {
  const _CostPerUseCard({
    super.key,
    required this.slotKeyPrefix,
    required this.badgeLabel,
    required this.isWinner,
    required this.isTie,
    required this.item,
    required this.onChanged,
  });

  final String slotKeyPrefix;
  final String? badgeLabel;
  final bool isWinner;
  final bool isTie;
  final CostPerUseItem item;
  final ValueChanged<CostPerUseItem> onChanged;

  @override
  State<_CostPerUseCard> createState() => _CostPerUseCardState();
}

class _CostPerUseCardState extends State<_CostPerUseCard> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _directUsesCtrl;
  late final TextEditingController _freqUsesCtrl;
  late final TextEditingController _lifespanCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.item.name);
    _priceCtrl = TextEditingController(
      text: NumberFormatter.editable(widget.item.price),
    );
    _directUsesCtrl = TextEditingController(
      text: NumberFormatter.editable(widget.item.directTotalUses),
    );
    _freqUsesCtrl = TextEditingController(
      text: NumberFormatter.editable(widget.item.usesPerPeriod),
    );
    _lifespanCtrl = TextEditingController(
      text: NumberFormatter.editable(widget.item.lifespanValue),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _directUsesCtrl.dispose();
    _freqUsesCtrl.dispose();
    _lifespanCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gastosColors = context.gastosColors;
    final item = widget.item;
    final cpu = item.costPerUse;
    final totalUses = item.totalUses;
    final costPerMonth = item.costPerMonth;
    final costPerYear = item.costPerYear;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: widget.isWinner
              ? gastosColors.positive
              : gastosColors.subtleBorder,
          width: widget.isWinner ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (widget.badgeLabel != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      widget.badgeLabel!,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: TextField(
                    controller: _nameCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: widget.badgeLabel == null
                          ? 'Item name (optional)'
                          : 'Name (optional)',
                      isDense: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    onChanged: (val) =>
                        widget.onChanged(item.copyWith(name: val)),
                  ),
                ),
                if (widget.isWinner)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: gastosColors.positiveContainer,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      widget.isTie ? 'Tied' : 'Lower Cost/Use',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: gastosColors.onPositiveContainer,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            TextField(
              key: Key('${widget.slotKeyPrefix}_price'),
              controller: _priceCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Item Price',
                hintText: 'e.g. 2500',
              ),
              onChanged: (raw) {
                final val = NumberFormatter.parse(raw);
                widget.onChanged(
                  item.copyWith(price: val, clearPrice: val == null),
                );
              },
            ),
            const SizedBox(height: 12),

            SegmentedButton<UsageInputMode>(
              segments: const [
                ButtonSegment(
                  value: UsageInputMode.totalUses,
                  label: Text('Total Uses'),
                ),
                ButtonSegment(
                  value: UsageInputMode.frequencyLifespan,
                  label: Text('Freq × Lifespan'),
                ),
              ],
              selected: {item.inputMode},
              onSelectionChanged: (set) =>
                  widget.onChanged(item.copyWith(inputMode: set.first)),
            ),
            const SizedBox(height: 12),

            if (item.inputMode == UsageInputMode.totalUses)
              TextField(
                key: Key('${widget.slotKeyPrefix}_total_uses'),
                controller: _directUsesCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Expected Total Uses',
                  hintText: 'e.g. 100',
                ),
                onChanged: (raw) {
                  final val = NumberFormatter.parse(raw);
                  widget.onChanged(
                    item.copyWith(
                      directTotalUses: val,
                      clearDirectTotalUses: val == null,
                    ),
                  );
                },
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      key: Key('${widget.slotKeyPrefix}_freq_uses'),
                      controller: _freqUsesCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Uses',
                        hintText: 'e.g. 3',
                      ),
                      onChanged: (raw) {
                        final val = NumberFormatter.parse(raw);
                        widget.onChanged(
                          item.copyWith(
                            usesPerPeriod: val,
                            clearUsesPerPeriod: val == null,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<FrequencyPeriod>(
                      initialValue: item.frequencyPeriod,
                      decoration: const InputDecoration(labelText: 'Per'),
                      items: FrequencyPeriod.values
                          .map(
                            (p) => DropdownMenuItem(
                              value: p,
                              child: Text('per ${p.label}'),
                            ),
                          )
                          .toList(),
                      onChanged: (p) {
                        if (p != null) {
                          widget.onChanged(item.copyWith(frequencyPeriod: p));
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      key: Key('${widget.slotKeyPrefix}_lifespan'),
                      controller: _lifespanCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Lifespan',
                        hintText: 'e.g. 2',
                      ),
                      onChanged: (raw) {
                        final val = NumberFormatter.parse(raw);
                        widget.onChanged(
                          item.copyWith(
                            lifespanValue: val,
                            clearLifespanValue: val == null,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<LifespanUnit>(
                      initialValue: item.lifespanUnit,
                      decoration: const InputDecoration(labelText: 'Unit'),
                      items: LifespanUnit.values
                          .map(
                            (u) => DropdownMenuItem(
                              value: u,
                              child: Text(u.label),
                            ),
                          )
                          .toList(),
                      onChanged: (u) {
                        if (u != null) {
                          widget.onChanged(item.copyWith(lifespanUnit: u));
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],

            // Result Panel
            if (cpu != null && totalUses != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'COST PER USE',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                        color: gastosColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      NumberFormatter.amount(cpu),
                      style: AppTheme.tabular(
                        Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: widget.isWinner
                              ? gastosColors.positive
                              : Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        _MetricPair(
                          label: 'Total Uses',
                          value: NumberFormatter.compact(totalUses),
                        ),
                        if (costPerMonth != null)
                          _MetricPair(
                            label: 'Cost / Month',
                            value: NumberFormatter.amount(costPerMonth),
                          ),
                        if (costPerYear != null)
                          _MetricPair(
                            label: 'Cost / Year',
                            value: NumberFormatter.amount(costPerYear),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],

            // Quick Reference strip for Total Uses mode
            if (item.inputMode == UsageInputMode.totalUses &&
                item.price != null &&
                item.price! > 0) ...[
              const SizedBox(height: 10),
              Text(
                'Quick Reference',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: gastosColors.mutedText,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  for (final uses in const [10, 50, 100, 365])
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: uses == 365 ? 0 : 6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: gastosColors.subtleBorder,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                '${uses}x',
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(color: gastosColors.mutedText),
                              ),
                              Text(
                                NumberFormatter.amount(item.price! / uses),
                                style: AppTheme.tabular(
                                  Theme.of(context).textTheme.labelMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MetricPair extends StatelessWidget {
  const _MetricPair({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: context.gastosColors.mutedText),
        ),
        Text(
          value,
          style: AppTheme.tabular(
            Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}
