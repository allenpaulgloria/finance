import 'package:flutter/foundation.dart';
import 'package:gastos/data/repositories/scratchpad_repository.dart';
import 'package:gastos/domain/models/cost_per_use_state.dart';

class CostPerUseViewModel extends ChangeNotifier {
  CostPerUseViewModel({required ScratchpadRepository repository})
    : _repository = repository,
      _state = repository.loadCostPerUse();

  final ScratchpadRepository _repository;
  CostPerUseState _state;
  int _resetVersion = 0;

  CostPerUseState get state => _state;
  int get resetVersion => _resetVersion;
  CostPerUseComparison? get comparison => _state.compare();

  void _update(CostPerUseState next) {
    _state = next;
    notifyListeners();
    _repository.saveCostPerUse(_state);
  }

  void setCompareMode(bool isCompare) {
    if (_state.isCompareMode == isCompare) return;
    _update(_state.copyWith(isCompareMode: isCompare));
  }

  void updateItemA(CostPerUseItem item) {
    _update(_state.copyWith(itemA: item));
  }

  void updateItemB(CostPerUseItem item) {
    _update(_state.copyWith(itemB: item));
  }

  void reset() {
    _resetVersion++;
    _update(CostPerUseState(isCompareMode: _state.isCompareMode));
  }
}
