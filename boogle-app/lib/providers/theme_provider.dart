// providers/theme_provider.dart - Gestión del modo claro/oscuro/sistema
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provider que gestiona el [ThemeMode] de la app (claro / oscuro / sistema)
/// y lo persiste en SharedPreferences.
///
/// La clave histórica era `dark_mode` (bool). Migramos a `theme_mode` (string).
/// Si encontramos la vieja la respetamos una vez y luego la borramos.
class ThemeProvider extends ChangeNotifier {
  static const String _themeModeKey = 'theme_mode';
  static const String _legacyDarkModeKey = 'dark_mode';

  ThemeMode _mode = ThemeMode.system;
  bool _loaded = false;

  ThemeMode get mode => _mode;
  bool get isLoaded => _loaded;

  /// Cargar la preferencia persistida. Llamar al arrancar la app.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_themeModeKey);

    if (stored != null) {
      _mode = _parse(stored);
    } else if (prefs.containsKey(_legacyDarkModeKey)) {
      // Migración: bool antiguo → ThemeMode explícito.
      final wasDark = prefs.getBool(_legacyDarkModeKey) ?? false;
      _mode = wasDark ? ThemeMode.dark : ThemeMode.light;
      await prefs.setString(_themeModeKey, _serialize(_mode));
      await prefs.remove(_legacyDarkModeKey);
    } else {
      _mode = ThemeMode.system;
    }

    _loaded = true;
    notifyListeners();
  }

  Future<void> setMode(ThemeMode mode) async {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, _serialize(mode));
  }

  static String _serialize(ThemeMode mode) => switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };

  static ThemeMode _parse(String value) => switch (value) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
}
