// utils/locale_helper.dart
import 'dart:ui';
import '../models/game_room.dart';

class LocaleHelper {
  /// Detectar idioma del dispositivo
  static GameLanguage detectDeviceLanguage() {
    final locale = PlatformDispatcher.instance.locale;
    return GameLanguage.fromLocale(locale);
  }
  
  /// Lista de todos los idiomas soportados
  static List<GameLanguage> get supportedLanguages => GameLanguage.values;
  
  /// Obtener Locale desde GameLanguage
  static Locale getLocale(GameLanguage language) {
    return language.toLocale();
  }
}