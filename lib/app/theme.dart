import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _seed = Color(0xFFE65100);

final lightTheme = ThemeData(
  colorSchemeSeed: _seed,
  brightness: Brightness.light,
  useMaterial3: true,
);

final darkTheme = ThemeData(
  colorSchemeSeed: _seed,
  brightness: Brightness.dark,
  useMaterial3: true,
);

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void set(ThemeMode mode) => state = mode;
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);
