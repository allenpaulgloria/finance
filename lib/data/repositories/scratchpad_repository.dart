import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:gastos/data/services/local_storage_service.dart';
import 'package:gastos/domain/models/cash_state.dart';
import 'package:gastos/domain/models/comparison_state.dart';
import 'package:gastos/domain/models/cost_per_use_state.dart';
import 'package:gastos/domain/models/restaurant_state.dart';
import 'package:gastos/domain/models/shopping_state.dart';

/// Persists only the latest active snapshot for each independent scratchpad tool.
class ScratchpadRepository {
  ScratchpadRepository({required this.store});

  final KeyValueStore store;

  static const _themeKey = 'gastos.v1.theme_mode';
  static const _cashKey = 'gastos.v1.cash';
  static const _shoppingKey = 'gastos.v1.shopping';
  static const _restaurantKey = 'gastos.v1.restaurant';
  static const _comparisonKey = 'gastos.v1.comparison';
  static const _costPerUseKey = 'gastos.v1.cost_per_use';

  ThemeMode loadThemeMode() {
    final raw = store.getString(_themeKey);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    await store.setString(_themeKey, mode.name);
  }

  CashState loadCash() {
    return _readJson(_cashKey, CashState.fromJson, () => const CashState());
  }

  Future<void> saveCash(CashState state) async {
    await _writeJson(_cashKey, state.toJson());
  }

  ShoppingState loadShopping() {
    return _readJson(
      _shoppingKey,
      ShoppingState.fromJson,
      () => const ShoppingState(),
    );
  }

  Future<void> saveShopping(ShoppingState state) async {
    await _writeJson(_shoppingKey, state.toJson());
  }

  RestaurantState loadRestaurant() {
    return _readJson(
      _restaurantKey,
      RestaurantState.fromJson,
      () => const RestaurantState(),
    );
  }

  Future<void> saveRestaurant(RestaurantState state) async {
    await _writeJson(_restaurantKey, state.toJson());
  }

  ComparisonState loadComparison() {
    return _readJson(
      _comparisonKey,
      ComparisonState.fromJson,
      ComparisonState.initial,
    );
  }

  Future<void> saveComparison(ComparisonState state) async {
    await _writeJson(_comparisonKey, state.toJson());
  }

  CostPerUseState loadCostPerUse() {
    return _readJson(
      _costPerUseKey,
      CostPerUseState.fromJson,
      () => const CostPerUseState(),
    );
  }

  Future<void> saveCostPerUse(CostPerUseState state) async {
    await _writeJson(_costPerUseKey, state.toJson());
  }

  T _readJson<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
    T Function() fallback,
  ) {
    final raw = store.getString(key);
    if (raw == null || raw.isEmpty) return fallback();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return fromJson(decoded);
      }
      return fallback();
    } catch (_) {
      return fallback();
    }
  }

  Future<void> _writeJson(String key, Map<String, dynamic> json) async {
    await store.setString(key, jsonEncode(json));
  }
}
