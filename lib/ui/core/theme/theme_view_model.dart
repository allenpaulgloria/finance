import 'package:flutter/material.dart';
import 'package:gastos/data/repositories/scratchpad_repository.dart';

class ThemeViewModel extends ChangeNotifier {
  ThemeViewModel({required ScratchpadRepository repository})
    : _repository = repository,
      _themeMode = repository.loadThemeMode();

  final ScratchpadRepository _repository;
  ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;

  bool isEffectivelyDark(Brightness platformBrightness) {
    return switch (_themeMode) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system => platformBrightness == Brightness.dark,
    };
  }

  /// Toggles visibly between Light and Dark mode on every tap.
  Future<void> toggle(Brightness platformBrightness) async {
    final currentlyDark = isEffectivelyDark(platformBrightness);
    _themeMode = currentlyDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    await _repository.saveThemeMode(_themeMode);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _repository.saveThemeMode(_themeMode);
  }
}
