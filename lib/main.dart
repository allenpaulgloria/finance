import 'package:flutter/material.dart';
import 'package:gastos/app.dart';
import 'package:gastos/data/repositories/scratchpad_repository.dart';
import 'package:gastos/data/services/local_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final repository = ScratchpadRepository(store: SharedPreferencesStore(prefs));
  runApp(GastosApp(repository: repository));
}
