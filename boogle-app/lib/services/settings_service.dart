import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  // Configuraciones principales
  static const String _soundEnabledKey = 'sound_enabled';
  static const String _hapticEnabledKey = 'haptic_enabled';
  static const String _notificationsEnabledKey = 'notifications_enabled';
  static const String _darkModeKey = 'dark_mode';
  
  // Configuraciones de sonidos específicos
  static const String _soundTapEnabledKey = 'sound_tap_enabled';
  static const String _soundSuccessEnabledKey = 'sound_success_enabled';
  static const String _soundErrorEnabledKey = 'sound_error_enabled';
  static const String _soundCelebrationEnabledKey = 'sound_celebration_enabled';

  /// Obtiene todas las configuraciones
  static Future<Map<String, bool>> getSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    return {
      'soundEnabled': prefs.getBool(_soundEnabledKey) ?? true,
      'hapticEnabled': prefs.getBool(_hapticEnabledKey) ?? true,
      'notificationsEnabled': prefs.getBool(_notificationsEnabledKey) ?? true,
      'darkMode': prefs.getBool(_darkModeKey) ?? false,
      // Sonidos específicos
      'sound_tap_enabled': prefs.getBool(_soundTapEnabledKey) ?? true,
      'sound_success_enabled': prefs.getBool(_soundSuccessEnabledKey) ?? true,
      'sound_error_enabled': prefs.getBool(_soundErrorEnabledKey) ?? true,
      'sound_celebration_enabled': prefs.getBool(_soundCelebrationEnabledKey) ?? true,
    };
  }

  /// Guarda una configuración específica
  static Future<void> setSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    
    final keyMap = {
      'soundEnabled': _soundEnabledKey,
      'hapticEnabled': _hapticEnabledKey,
      'notificationsEnabled': _notificationsEnabledKey,
      'darkMode': _darkModeKey,
      'sound_tap_enabled': _soundTapEnabledKey,
      'sound_success_enabled': _soundSuccessEnabledKey,
      'sound_error_enabled': _soundErrorEnabledKey,
      'sound_celebration_enabled': _soundCelebrationEnabledKey,
    };
    
    final prefKey = keyMap[key];
    if (prefKey != null) {
      await prefs.setBool(prefKey, value);
    }
  }

  /// Obtiene configuración de sonido
  static Future<bool> getSoundEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_soundEnabledKey) ?? true;
  }

  /// Guarda configuración de sonido
  static Future<void> setSoundEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundEnabledKey, enabled);
  }

  /// Obtiene configuración de haptic
  static Future<bool> getHapticEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_hapticEnabledKey) ?? true;
  }

  /// Guarda configuración de haptic
  static Future<void> setHapticEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hapticEnabledKey, enabled);
  }

  /// Resetea todas las configuraciones a valores por defecto
  static Future<void> resetToDefaults() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundEnabledKey, true);
    await prefs.setBool(_hapticEnabledKey, true);
    await prefs.setBool(_notificationsEnabledKey, true);
    await prefs.setBool(_darkModeKey, false);
    await prefs.setBool(_soundTapEnabledKey, true);
    await prefs.setBool(_soundSuccessEnabledKey, true);
    await prefs.setBool(_soundErrorEnabledKey, true);
    await prefs.setBool(_soundCelebrationEnabledKey, true);
  }
}