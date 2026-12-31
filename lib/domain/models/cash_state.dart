import 'package:flutter/foundation.dart';

@immutable
class CashAddition {
  const CashAddition({
    required this.id,
    required this.label,
    required this.amount,
  });

  final String id;
  final String label;
  final double amount;

  CashAddition copyWith({String? id, String? label, double? amount}) {
    return CashAddition(
      id: id ?? this.id,
      label: label ?? this.label,
      amount: amount ?? this.amount,
    );
  }

  factory CashAddition.fromJson(Map<String, dynamic> json) {
    return CashAddition(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'label': label, 'amount': amount};
  }
}

@immutable
class ExpenseEntry {
  const ExpenseEntry({
    required this.id,
    required this.label,
    required this.quantity,
    required this.unitPrice,
  });

  final String id;
  final String label;
  final double quantity;
  final double unitPrice;

  double get total => quantity * unitPrice;

  ExpenseEntry copyWith({
    String? id,
    String? label,
    double? quantity,
    double? unitPrice,
  }) {
    return ExpenseEntry(
      id: id ?? this.id,
      label: label ?? this.label,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
    );
  }

  factory ExpenseEntry.fromJson(Map<String, dynamic> json) {
    return ExpenseEntry(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 1.0,
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'quantity': quantity,
      'unitPrice': unitPrice,
    };
  }
}

@immutable
class CashState {
  const CashState({
    this.startingCash = 0.0,
    this.extraCashList = const [],
    this.expenses = const [],
  });

  final double startingCash;
  final List<CashAddition> extraCashList;
  final List<ExpenseEntry> expenses;

  double get totalExtraCash =>
      extraCashList.fold(0.0, (sum, entry) => sum + entry.amount);

  double get totalCash => startingCash + totalExtraCash;

  double get totalSpent =>
      expenses.fold(0.0, (sum, entry) => sum + entry.total);

  double get changeToReturn => totalCash - totalSpent;

  bool get isOverspent => changeToReturn < -1e-9;

  bool get hasAnyData =>
      startingCash != 0.0 || extraCashList.isNotEmpty || expenses.isNotEmpty;

  CashState copyWith({
    double? startingCash,
    List<CashAddition>? extraCashList,
    List<ExpenseEntry>? expenses,
  }) {
    return CashState(
      startingCash: startingCash ?? this.startingCash,
      extraCashList: extraCashList ?? this.extraCashList,
      expenses: expenses ?? this.expenses,
    );
  }

  factory CashState.fromJson(Map<String, dynamic> json) {
    final rawExtra = json['extraCashList'] as List<dynamic>? ?? const [];
    final rawExpenses = json['expenses'] as List<dynamic>? ?? const [];
    return CashState(
      startingCash: (json['startingCash'] as num?)?.toDouble() ?? 0.0,
      extraCashList: rawExtra
          .whereType<Map<String, dynamic>>()
          .map(CashAddition.fromJson)
          .toList(growable: false),
      expenses: rawExpenses
          .whereType<Map<String, dynamic>>()
          .map(ExpenseEntry.fromJson)
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'startingCash': startingCash,
      'extraCashList': extraCashList.map((e) => e.toJson()).toList(),
      'expenses': expenses.map((e) => e.toJson()).toList(),
    };
  }
}
