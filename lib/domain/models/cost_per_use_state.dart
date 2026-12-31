import 'package:flutter/foundation.dart';

enum UsageInputMode { totalUses, frequencyLifespan }

enum FrequencyPeriod {
  day,
  week,
  month,
  year;

  String get label => switch (this) {
    FrequencyPeriod.day => 'day',
    FrequencyPeriod.week => 'week',
    FrequencyPeriod.month => 'month',
    FrequencyPeriod.year => 'year',
  };

  double get days => switch (this) {
    FrequencyPeriod.day => 1.0,
    FrequencyPeriod.week => 7.0,
    FrequencyPeriod.month => 30.4375,
    FrequencyPeriod.year => 365.25,
  };
}

enum LifespanUnit {
  weeks,
  months,
  years;

  String get label => switch (this) {
    LifespanUnit.weeks => 'weeks',
    LifespanUnit.months => 'months',
    LifespanUnit.years => 'years',
  };

  double get days => switch (this) {
    LifespanUnit.weeks => 7.0,
    LifespanUnit.months => 30.4375,
    LifespanUnit.years => 365.25,
  };
}

@immutable
class CostPerUseItem {
  const CostPerUseItem({
    this.name = '',
    this.price,
    this.inputMode = UsageInputMode.totalUses,
    this.directTotalUses,
    this.usesPerPeriod,
    this.frequencyPeriod = FrequencyPeriod.week,
    this.lifespanValue,
    this.lifespanUnit = LifespanUnit.years,
  });

  final String name;
  final double? price;
  final UsageInputMode inputMode;
  final double? directTotalUses;
  final double? usesPerPeriod;
  final FrequencyPeriod frequencyPeriod;
  final double? lifespanValue;
  final LifespanUnit lifespanUnit;

  double? get lifespanDays {
    if (inputMode != UsageInputMode.frequencyLifespan) return null;
    final val = lifespanValue;
    if (val == null || val <= 0) return null;
    return val * lifespanUnit.days;
  }

  double? get totalUses {
    if (inputMode == UsageInputMode.totalUses) {
      final uses = directTotalUses;
      if (uses == null || uses <= 0) return null;
      return uses;
    }
    final freq = usesPerPeriod;
    final days = lifespanDays;
    if (freq == null || freq <= 0 || days == null || days <= 0) return null;
    return freq * (days / frequencyPeriod.days);
  }

  double? get costPerUse {
    final p = price;
    final uses = totalUses;
    if (p == null || p <= 0 || uses == null || uses <= 0) return null;
    return p / uses;
  }

  double? get costPerMonth {
    final p = price;
    final days = lifespanDays;
    if (p == null || p <= 0 || days == null || days <= 0) return null;
    final months = days / FrequencyPeriod.month.days;
    return p / months;
  }

  double? get costPerYear {
    final p = price;
    final days = lifespanDays;
    if (p == null || p <= 0 || days == null || days <= 0) return null;
    final years = days / FrequencyPeriod.year.days;
    return p / years;
  }

  CostPerUseItem copyWith({
    String? name,
    double? price,
    bool clearPrice = false,
    UsageInputMode? inputMode,
    double? directTotalUses,
    bool clearDirectTotalUses = false,
    double? usesPerPeriod,
    bool clearUsesPerPeriod = false,
    FrequencyPeriod? frequencyPeriod,
    double? lifespanValue,
    bool clearLifespanValue = false,
    LifespanUnit? lifespanUnit,
  }) {
    return CostPerUseItem(
      name: name ?? this.name,
      price: clearPrice ? null : (price ?? this.price),
      inputMode: inputMode ?? this.inputMode,
      directTotalUses: clearDirectTotalUses
          ? null
          : (directTotalUses ?? this.directTotalUses),
      usesPerPeriod: clearUsesPerPeriod
          ? null
          : (usesPerPeriod ?? this.usesPerPeriod),
      frequencyPeriod: frequencyPeriod ?? this.frequencyPeriod,
      lifespanValue: clearLifespanValue
          ? null
          : (lifespanValue ?? this.lifespanValue),
      lifespanUnit: lifespanUnit ?? this.lifespanUnit,
    );
  }

  factory CostPerUseItem.fromJson(Map<String, dynamic> json) {
    final modeName = json['inputMode'] as String? ?? 'totalUses';
    final periodName = json['frequencyPeriod'] as String? ?? 'week';
    final unitName = json['lifespanUnit'] as String? ?? 'years';
    return CostPerUseItem(
      name: json['name'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble(),
      inputMode: UsageInputMode.values.firstWhere(
        (m) => m.name == modeName,
        orElse: () => UsageInputMode.totalUses,
      ),
      directTotalUses: (json['directTotalUses'] as num?)?.toDouble(),
      usesPerPeriod: (json['usesPerPeriod'] as num?)?.toDouble(),
      frequencyPeriod: FrequencyPeriod.values.firstWhere(
        (p) => p.name == periodName,
        orElse: () => FrequencyPeriod.week,
      ),
      lifespanValue: (json['lifespanValue'] as num?)?.toDouble(),
      lifespanUnit: LifespanUnit.values.firstWhere(
        (u) => u.name == unitName,
        orElse: () => LifespanUnit.years,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': price,
      'inputMode': inputMode.name,
      'directTotalUses': directTotalUses,
      'usesPerPeriod': usesPerPeriod,
      'frequencyPeriod': frequencyPeriod.name,
      'lifespanValue': lifespanValue,
      'lifespanUnit': lifespanUnit.name,
    };
  }
}

enum CostWinner { a, b, tie }

@immutable
class CostPerUseComparison {
  const CostPerUseComparison({
    required this.winner,
    required this.percentCheaperPerUse,
    required this.breakEvenUses,
    required this.winsImmediately,
  });

  final CostWinner winner;
  final double percentCheaperPerUse;

  /// Number of uses at which the pricier-upfront winner beats the cheaper option's cost/use.
  final int? breakEvenUses;

  /// True when the winner has both a lower cost/use AND a lower or equal upfront price.
  final bool winsImmediately;
}

@immutable
class CostPerUseState {
  const CostPerUseState({
    this.isCompareMode = false,
    this.itemA = const CostPerUseItem(),
    this.itemB = const CostPerUseItem(),
  });

  final bool isCompareMode;
  final CostPerUseItem itemA;
  final CostPerUseItem itemB;

  CostPerUseComparison? compare() {
    final cpuA = itemA.costPerUse;
    final cpuB = itemB.costPerUse;
    final priceA = itemA.price;
    final priceB = itemB.price;
    if (cpuA == null || cpuB == null || priceA == null || priceB == null) {
      return null;
    }

    final tolerance = (cpuA < cpuB ? cpuA : cpuB) * 1e-9;
    if ((cpuA - cpuB).abs() <= tolerance) {
      return const CostPerUseComparison(
        winner: CostWinner.tie,
        percentCheaperPerUse: 0.0,
        breakEvenUses: null,
        winsImmediately: false,
      );
    }

    final aWins = cpuA < cpuB;
    final winner = aWins ? CostWinner.a : CostWinner.b;
    final winnerPrice = aWins ? priceA : priceB;
    final loserPrice = aWins ? priceB : priceA;
    final winnerCpu = aWins ? cpuA : cpuB;
    final loserCpu = aWins ? cpuB : cpuA;

    final pctCheaper = ((loserCpu - winnerCpu) / loserCpu) * 100.0;
    final winsImmediately = winnerPrice <= loserPrice;
    final breakEven = winsImmediately
        ? null
        : (winnerPrice / loserCpu).ceil();

    return CostPerUseComparison(
      winner: winner,
      percentCheaperPerUse: pctCheaper,
      breakEvenUses: breakEven,
      winsImmediately: winsImmediately,
    );
  }

  CostPerUseState copyWith({
    bool? isCompareMode,
    CostPerUseItem? itemA,
    CostPerUseItem? itemB,
  }) {
    return CostPerUseState(
      isCompareMode: isCompareMode ?? this.isCompareMode,
      itemA: itemA ?? this.itemA,
      itemB: itemB ?? this.itemB,
    );
  }

  factory CostPerUseState.fromJson(Map<String, dynamic> json) {
    return CostPerUseState(
      isCompareMode: json['isCompareMode'] as bool? ?? false,
      itemA: json['itemA'] is Map<String, dynamic>
          ? CostPerUseItem.fromJson(json['itemA'] as Map<String, dynamic>)
          : const CostPerUseItem(),
      itemB: json['itemB'] is Map<String, dynamic>
          ? CostPerUseItem.fromJson(json['itemB'] as Map<String, dynamic>)
          : const CostPerUseItem(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isCompareMode': isCompareMode,
      'itemA': itemA.toJson(),
      'itemB': itemB.toJson(),
    };
  }
}
