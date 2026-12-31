import 'package:flutter/foundation.dart';
import 'package:gastos/data/repositories/scratchpad_repository.dart';
import 'package:gastos/domain/models/shopping_state.dart';

class ShoppingViewModel extends ChangeNotifier {
  ShoppingViewModel({required ScratchpadRepository repository})
    : _repository = repository,
      _state = repository.loadShopping();

  final ScratchpadRepository _repository;
  ShoppingState _state;

  ShoppingState get state => _state;

  void _update(ShoppingState next) {
    _state = next;
    notifyListeners();
    _repository.saveShopping(_state);
  }

  void addItem({required String name, String qtyNote = '', double? price}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final item = ShoppingItem(
      id: _newId(),
      name: trimmed,
      qtyNote: qtyNote.trim(),
      price: price != null && price >= 0 ? price : null,
    );
    _update(_state.copyWith(items: [item, ..._state.items]));
  }

  void updateItem(
    String id, {
    required String name,
    String qtyNote = '',
    double? price,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final next = _state.items
        .map(
          (i) => i.id == id
              ? i.copyWith(
                  name: trimmed,
                  qtyNote: qtyNote.trim(),
                  price: price != null && price >= 0 ? price : null,
                  clearPrice: price == null || price < 0,
                )
              : i,
        )
        .toList(growable: false);
    _update(_state.copyWith(items: next));
  }

  void toggleChecked(String id) {
    final next = _state.items
        .map((i) => i.id == id ? i.copyWith(isChecked: !i.isChecked) : i)
        .toList(growable: false);
    _update(_state.copyWith(items: next));
  }

  void removeItem(String id) {
    final next = _state.items.where((i) => i.id != id).toList(growable: false);
    _update(_state.copyWith(items: next));
  }

  void clearChecked() {
    final next = _state.items.where((i) => !i.isChecked).toList(growable: false);
    _update(_state.copyWith(items: next));
  }

  void clearAll() {
    _update(const ShoppingState());
  }

  static int _idCounter = 0;
  static String _newId() {
    _idCounter++;
    return '${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
  }
}
