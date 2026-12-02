import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists and broadcasts the user's selected [ThemeMode]
/// (`ThemeMode.system`, `ThemeMode.dark`, or `ThemeMode.light`).
class ThemeController extends ValueNotifier<ThemeMode> {
  static const String _storageKey = 'finimo_theme_mode';
  static final ThemeController instance = ThemeController._();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  ThemeController._() : super(ThemeMode.system);

  Future<void> loadSavedThemeMode() async {
    try {
      final saved = await _storage.read(key: _storageKey);
      if (saved == 'dark') {
        value = ThemeMode.dark;
      } else if (saved == 'light') {
        value = ThemeMode.light;
      } else {
        value = ThemeMode.system;
      }
    } catch (_) {
      // Fallback to system if secure storage is unavailable (e.g. in tests)
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (value == mode) return;
    value = mode;
    try {
      await _storage.write(key: _storageKey, value: mode.name);
    } catch (_) {
      // Ignore storage errors in test environments
    }
  }
}
