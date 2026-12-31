import 'package:flutter/foundation.dart';

enum MeasurementCategory {
  weight,
  volume,
  count;

  String get label => switch (this) {
    MeasurementCategory.weight => 'Weight',
    MeasurementCategory.volume => 'Volume',
    MeasurementCategory.count => 'Count',
  };

  MeasurementUnit get defaultUnit => switch (this) {
    MeasurementCategory.weight => MeasurementUnit.g,
    MeasurementCategory.volume => MeasurementUnit.ml,
    MeasurementCategory.count => MeasurementUnit.pcs,
  };

  List<MeasurementUnit> get units => switch (this) {
    MeasurementCategory.weight => const [MeasurementUnit.g, MeasurementUnit.kg],
    MeasurementCategory.volume => const [MeasurementUnit.ml, MeasurementUnit.l],
    MeasurementCategory.count => const [MeasurementUnit.pcs],
  };

  String get baseUnitSymbol => switch (this) {
    MeasurementCategory.weight => 'g',
    MeasurementCategory.volume => 'ml',
    MeasurementCategory.count => 'pc',
  };

  String rateSuffix(RateBasis basis) {
    if (this == MeasurementCategory.count) return '/ pc';
    return basis == RateBasis.per100
        ? '/ 100 $baseUnitSymbol'
        : '/ 1 $baseUnitSymbol';
  }
}

enum MeasurementUnit {
  g,
  kg,
  ml,
  l,
  pcs;

  MeasurementCategory get category => switch (this) {
    MeasurementUnit.g || MeasurementUnit.kg => MeasurementCategory.weight,
    MeasurementUnit.ml || MeasurementUnit.l => MeasurementCategory.volume,
    MeasurementUnit.pcs => MeasurementCategory.count,
  };

  double get toBaseMultiplier => switch (this) {
    MeasurementUnit.g => 1.0,
    MeasurementUnit.kg => 1000.0,
    MeasurementUnit.ml => 1.0,
    MeasurementUnit.l => 1000.0,
    MeasurementUnit.pcs => 1.0,
  };

  String get symbol => switch (this) {
    MeasurementUnit.g => 'g',
    MeasurementUnit.kg => 'kg',
    MeasurementUnit.ml => 'ml',
    MeasurementUnit.l => 'L',
    MeasurementUnit.pcs => 'pcs',
  };
}

enum RateBasis { per100, per1 }

@immutable
class ComparisonItem {
  const ComparisonItem({
    required this.id,
    this.name = '',
    this.price,
    this.packCount = 1.0,
    this.amountPerUnit,
    this.unit = MeasurementUnit.g,
  });

  final String id;
  final String name;
  final double? price;
  final double packCount;
  final double? amountPerUnit;
  final MeasurementUnit unit;

  /// Total normalized quantity in base units (g, ml, or pcs).
  double? get totalBaseUnits {
    final amount = amountPerUnit;
    if (amount == null || amount <= 0 || packCount <= 0) return null;
    return packCount * amount * unit.toBaseMultiplier;
  }

  /// Normalized price per [basis] (Count always computes per 1 pc).
  double? rateFor(RateBasis basis) {
    final p = price;
    final total = totalBaseUnits;
    if (p == null || p <= 0 || total == null || total <= 0) return null;
    final scale =
        basis == RateBasis.per100 && unit.category != MeasurementCategory.count
        ? 100.0
        : 1.0;
    return (p / total) * scale;
  }

  ComparisonItem copyWith({
    String? id,
    String? name,
    double? price,
    bool clearPrice = false,
    double? packCount,
    double? amountPerUnit,
    bool clearAmount = false,
    MeasurementUnit? unit,
  }) {
    return ComparisonItem(
      id: id ?? this.id,
      name: name ?? this.name,
      price: clearPrice ? null : (price ?? this.price),
      packCount: packCount ?? this.packCount,
      amountPerUnit: clearAmount ? null : (amountPerUnit ?? this.amountPerUnit),
      unit: unit ?? this.unit,
    );
  }

  factory ComparisonItem.fromJson(Map<String, dynamic> json) {
    final unitName = json['unit'] as String? ?? 'g';
    final unit = MeasurementUnit.values.firstWhere(
      (u) => u.name == unitName,
      orElse: () => MeasurementUnit.g,
    );
    return ComparisonItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble(),
      packCount: (json['packCount'] as num?)?.toDouble() ?? 1.0,
      amountPerUnit: (json['amountPerUnit'] as num?)?.toDouble(),
      unit: unit,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'packCount': packCount,
      'amountPerUnit': amountPerUnit,
      'unit': unit.name,
    };
  }
}

@immutable
class ComparisonItemResult {
  const ComparisonItemResult({
    required this.rate,
    required this.isBest,
    required this.isTie,
    required this.percentMoreExpensive,
  });

  final double rate;
  final bool isBest;
  final bool isTie;
  final double percentMoreExpensive;
}

@immutable
class ComparisonEvaluation {
  const ComparisonEvaluation({
    required this.results,
    required this.bestItemIds,
    required this.bestRate,
    required this.savingsVsNextBestPercent,
  });

  final Map<String, ComparisonItemResult> results;
  final List<String> bestItemIds;
  final double? bestRate;

  /// How much cheaper the best option is compared to the runner-up (null if <2 valid or tied).
  final double? savingsVsNextBestPercent;

  bool get hasComparison => results.length >= 2 && bestRate != null;

  bool get isTie => bestItemIds.length > 1;
}

@immutable
class ComparisonState {
  const ComparisonState({
    this.category = MeasurementCategory.weight,
    this.rateBasis = RateBasis.per100,
    required this.items,
  });

  factory ComparisonState.initial({
    MeasurementCategory category = MeasurementCategory.weight,
    RateBasis rateBasis = RateBasis.per100,
  }) {
    final unit = category.defaultUnit;
    return ComparisonState(
      category: category,
      rateBasis: rateBasis,
      items: [
        ComparisonItem(id: 'item_1', unit: unit),
        ComparisonItem(id: 'item_2', unit: unit),
      ],
    );
  }

  final MeasurementCategory category;
  final RateBasis rateBasis;
  final List<ComparisonItem> items;

  ComparisonEvaluation evaluate() {
    final rates = <String, double>{};
    for (final item in items) {
      final r = item.rateFor(rateBasis);
      if (r != null) {
        rates[item.id] = r;
      }
    }

    if (rates.isEmpty) {
      return const ComparisonEvaluation(
        results: {},
        bestItemIds: [],
        bestRate: null,
        savingsVsNextBestPercent: null,
      );
    }

    final sortedRates = rates.values.toList()..sort();
    final bestRate = sortedRates.first;
    final tolerance = bestRate * 1e-9;

    final bestIds = <String>[];
    for (final entry in rates.entries) {
      if ((entry.value - bestRate).abs() <= tolerance) {
        bestIds.add(entry.key);
      }
    }

    final isTie = bestIds.length > 1;
    final results = <String, ComparisonItemResult>{};
    for (final entry in rates.entries) {
      final isBest = bestIds.contains(entry.key);
      final pctMore = isBest
          ? 0.0
          : ((entry.value - bestRate) / bestRate) * 100.0;
      results[entry.key] = ComparisonItemResult(
        rate: entry.value,
        isBest: isBest,
        isTie: isBest && isTie,
        percentMoreExpensive: pctMore,
      );
    }

    double? savingsVsNext;
    if (!isTie && sortedRates.length >= 2) {
      final runnerUp = sortedRates[1];
      if (runnerUp > 0) {
        savingsVsNext = ((runnerUp - bestRate) / runnerUp) * 100.0;
      }
    }

    return ComparisonEvaluation(
      results: results,
      bestItemIds: bestIds,
      bestRate: bestRate,
      savingsVsNextBestPercent: savingsVsNext,
    );
  }

  ComparisonState copyWith({
    MeasurementCategory? category,
    RateBasis? rateBasis,
    List<ComparisonItem>? items,
  }) {
    return ComparisonState(
      category: category ?? this.category,
      rateBasis: rateBasis ?? this.rateBasis,
      items: items ?? this.items,
    );
  }

  factory ComparisonState.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String? ?? 'weight';
    final category = MeasurementCategory.values.firstWhere(
      (c) => c.name == categoryName,
      orElse: () => MeasurementCategory.weight,
    );
    final basisName = json['rateBasis'] as String? ?? 'per100';
    final basis = RateBasis.values.firstWhere(
      (b) => b.name == basisName,
      orElse: () => RateBasis.per100,
    );
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    final parsedItems = rawItems
        .whereType<Map<String, dynamic>>()
        .map(ComparisonItem.fromJson)
        .toList(growable: false);
    if (parsedItems.length < 2) {
      return ComparisonState.initial(category: category, rateBasis: basis);
    }
    return ComparisonState(
      category: category,
      rateBasis: basis,
      items: parsedItems,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category.name,
      'rateBasis': rateBasis.name,
      'items': items.map((i) => i.toJson()).toList(),
    };
  }
}
