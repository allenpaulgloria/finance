import 'package:flutter/foundation.dart';
import 'package:gastos/data/repositories/scratchpad_repository.dart';
import 'package:gastos/domain/models/cash_state.dart';

class CashViewModel extends ChangeNotifier {
  CashViewModel({required ScratchpadRepository repository})
    : _repository = repository,
      _state = repository.loadCash();

  final ScratchpadRepository _repository;
  CashState _state;
  int _resetVersion = 0;

  CashState get state => _state;
  int get resetVersion => _resetVersion;

  void _update(CashState next) {
    _state = next;
    notifyListeners();
    _repository.saveCash(_state);
  }

  void setStartingCash(double amount) {
    final sanitized = amount < 0 ? 0.0 : amount;
    if ((_state.startingCash - sanitized).abs() < 1e-9) return;
    _update(_state.copyWith(startingCash: sanitized));
  }

  void addExtraCash({required String label, required double amount}) {
    if (amount <= 0) return;
    final entry = CashAddition(
      id: _newId(),
      label: label.trim(),
      amount: amount,
    );
    _update(_state.copyWith(extraCashList: [..._state.extraCashList, entry]));
  }

  void updateExtraCash(
    String id, {
    required String label,
    required double amount,
  }) {
    if (amount <= 0) return;
    final next = _state.extraCashList
        .map(
          (e) => e.id == id
              ? e.copyWith(label: label.trim(), amount: amount)
              : e,
        )
        .toList(growable: false);
    _update(_state.copyWith(extraCashList: next));
  }

  void removeExtraCash(String id) {
    final next = _state.extraCashList
        .where((e) => e.id != id)
        .toList(growable: false);
    _update(_state.copyWith(extraCashList: next));
  }

  void addExpense({
    required String label,
    required double quantity,
    required double unitPrice,
  }) {
    if (quantity <= 0 || unitPrice < 0) return;
    final entry = ExpenseEntry(
      id: _newId(),
      label: label.trim(),
      quantity: quantity,
      unitPrice: unitPrice,
    );
    _update(_state.copyWith(expenses: [entry, ..._state.expenses]));
  }

  void updateExpense(
    String id, {
    required String label,
    required double quantity,
    required double unitPrice,
  }) {
    if (quantity <= 0 || unitPrice < 0) return;
    final next = _state.expenses
        .map(
          (e) => e.id == id
              ? e.copyWith(
                  label: label.trim(),
                  quantity: quantity,
                  unitPrice: unitPrice,
                )
              : e,
        )
        .toList(growable: false);
    _update(_state.copyWith(expenses: next));
  }

  void removeExpense(String id) {
    final next = _state.expenses
        .where((e) => e.id != id)
        .toList(growable: false);
    _update(_state.copyWith(expenses: next));
  }

  void reset() {
    _resetVersion++;
    _update(const CashState());
  }

  static int _idCounter = 0;
  static String _newId() {
    _idCounter++;
    return '${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
  }
}
