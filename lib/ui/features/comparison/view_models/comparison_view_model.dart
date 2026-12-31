import 'package:flutter/foundation.dart';
import 'package:gastos/data/repositories/scratchpad_repository.dart';
import 'package:gastos/domain/models/comparison_state.dart';

class ComparisonViewModel extends ChangeNotifier {
  ComparisonViewModel({required ScratchpadRepository repository})
    : _repository = repository,
      _state = repository.loadComparison();

  final ScratchpadRepository _repository;
  ComparisonState _state;
  int _resetVersion = 0;

  ComparisonState get state => _state;
  int get resetVersion => _resetVersion;
  ComparisonEvaluation get evaluation => _state.evaluate();

  void _update(ComparisonState next) {
    _state = next;
    notifyListeners();
    _repository.saveComparison(_state);
  }

  void setCategory(MeasurementCategory category) {
    if (_state.category == category) return;
    final defaultUnit = category.defaultUnit;
    final updatedItems = _state.items
        .map((item) => item.copyWith(unit: defaultUnit))
        .toList(growable: false);
    _update(_state.copyWith(category: category, items: updatedItems));
  }

  void setRateBasis(RateBasis basis) {
    if (_state.rateBasis == basis) return;
    _update(_state.copyWith(rateBasis: basis));
  }

  void addItem() {
    final next = ComparisonItem(
      id: _newId(),
      unit: _state.category.defaultUnit,
    );
    _update(_state.copyWith(items: [..._state.items, next]));
  }

  void removeItem(String id) {
    if (_state.items.length <= 2) return;
    final next = _state.items.where((i) => i.id != id).toList(growable: false);
    _update(_state.copyWith(items: next));
  }

  void updateItem(
    String id, {
    String? name,
    double? price,
    bool clearPrice = false,
    double? packCount,
    double? amountPerUnit,
    bool clearAmount = false,
    MeasurementUnit? unit,
  }) {
    final next = _state.items
        .map(
          (i) => i.id == id
              ? i.copyWith(
                  name: name,
                  price: price,
                  clearPrice: clearPrice,
                  packCount: packCount,
                  amountPerUnit: amountPerUnit,
                  clearAmount: clearAmount,
                  unit: unit,
                )
              : i,
        )
        .toList(growable: false);
    _update(_state.copyWith(items: next));
  }

  void reset() {
    _resetVersion++;
    _update(
      ComparisonState.initial(
        category: _state.category,
        rateBasis: _state.rateBasis,
      ),
    );
  }

  static int _idCounter = 0;
  static String _newId() {
    _idCounter++;
    return 'cmp_${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
  }
}
