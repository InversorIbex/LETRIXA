// providers/auth_provider.dart - AÑADIR ESTOS MÉTODOS

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/game_room.dart';
import '../services/premium_promo.dart';
import 'dart:ui';

class AuthProvider with ChangeNotifier {
  String? _playerId;
  String? _playerName;
  String? _avatar;
  GameLanguage? _language;
  bool _isPremium = false;

  String? get playerId    => _playerId;
  String? get playerName  => _playerName;
  /// Display name con sufijo único (p.ej. "MANU-3K7"). Equivale a playerName.
  String? get displayName => _playerName;
  String? get avatar      => _avatar;
  GameLanguage? get language => _language;
  /// Ventajas premium activas: compra verificada (SharedPreferences) o la
  /// promoción gratuita para todos hasta el 31-dic ([PremiumPromo]).
  bool get isPremium => _isPremium || PremiumPromo.isActive;

  /// Solo la compra verificada de Google Play, sin contar la promoción. Para
  /// decidir si tiene sentido seguir ofreciendo la compra.
  bool get isPaidPremium => _isPremium;

  /// Cargar información del jugador desde SharedPreferences
  Future<void> loadPlayerInfo() async {
    final prefs = await SharedPreferences.getInstance();

    // Cargar player_id real (UUID de Supabase asignado en el registro).
    // Fallback: device_id (registro previo) o un UUID v4 local persistido,
    // de forma que el mismo dispositivo conserve su ID entre sesiones aunque
    // el registro en Supabase no haya completado todavía. Cuando
    // verifyOrRecoverPlayer() corra, sustituirá este local-only UUID por el
    // real de la DB.
    final savedId = prefs.getString('player_id');
    final savedDeviceId = prefs.getString('player_device_id');
    if (savedId != null && savedId.isNotEmpty) {
      _playerId = savedId;
    } else if (savedDeviceId != null && savedDeviceId.isNotEmpty) {
      _playerId = savedDeviceId;
    } else {
      _playerId = const Uuid().v4();
      await prefs.setString('player_id', _playerId!);
    }

    // Display name con sufijo (p.ej. "MANU-3K7")
    _playerName = prefs.getString('player_display_name') ??
        prefs.getString('player_name'); // compatibilidad

    _avatar     = prefs.getString('player_avatar');
    _isPremium  = prefs.getBool('is_premium') == true;

    final languageStr = prefs.getString('player_language');
    if (languageStr != null && languageStr.isNotEmpty) {
      final parsed = parseStoredLanguage(languageStr);
      _language = parsed;
      // Normalizar a enum.name si venía en formato antiguo (código de locale
      // como 'en_GB'/'pt_BR' o 'en'/'pt'). Así un usuario que actualiza la app
      // conserva su idioma elegido en lugar de caer a inglés por no parsear.
      if (parsed != null && parsed.name != languageStr) {
        await prefs.setString('player_language', parsed.name);
      }
    }

    notifyListeners();
  }

  /// Convierte el valor guardado en `player_language` a [GameLanguage].
  /// Pública porque `main()` la necesita antes de construir el árbol, para
  /// arrancar ya con el idioma elegido (ver el locale inicial en main.dart).
  /// Acepta el formato actual (nombre del enum: 'es', 'enUS', 'enGB', ...),
  /// el código de locale de versiones anteriores ('en_US', 'pt_BR', ...) y
  /// los códigos cortos heredados ('en' → UK, 'pt' → PT). Devuelve null solo
  /// si no se reconoce el idioma (primera instalación mostrará el selector).
  static GameLanguage? parseStoredLanguage(String value) {
    // 1) Nombre del enum (formato actual)
    for (final lang in GameLanguage.values) {
      if (lang.name == value) return lang;
    }
    // 2) Código de locale / formato antiguo
    switch (value) {
      case 'en':
        return GameLanguage.enGB;
      case 'pt':
        return GameLanguage.ptPT;
    }
    final normalized = value.replaceAll('-', '_');
    for (final lang in GameLanguage.values) {
      if (lang.localeCode == normalized) return lang;
    }
    return null;
  }

  /// Guardar información del jugador (nombre, avatar, idioma)
  Future<void> setPlayerInfo(
    String name,
    String avatar, {
    GameLanguage? language,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('player_name', name);
    await prefs.setString('player_avatar', avatar);
    
    _playerName = name;
    _avatar = avatar;
    
    // 🆕 Guardar idioma si se proporciona
    if (language != null) {
      await prefs.setString('player_language', language.name);
      _language = language;
    }
    
    notifyListeners();
  }

  /// 🆕 Cambiar solo el idioma
  Future<void> setLanguage(GameLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('player_language', language.name);
    _language = language;
    notifyListeners();
  }

  /// 🆕 Obtener idioma o detectar del dispositivo
  GameLanguage getLanguageOrDetect() {
    if (_language != null) {
      return _language!;
    }
    
    // Detectar del dispositivo
    final deviceLocale = PlatformDispatcher.instance.locale;
    return GameLanguage.fromLocale(deviceLocale);
  }

  /// Actualizar nombre del jugador
  Future<void> updatePlayerName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('player_name', name);
    _playerName = name;
    notifyListeners();
  }

  /// Actualizar avatar del jugador
  Future<void> updateAvatar(String avatar) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('player_avatar', avatar);
    _avatar = avatar;
    notifyListeners();
  }

  /// Recarga el estado premium desde SharedPreferences.
  /// Llamar después de activar premium para actualizar la UI.
  Future<void> reloadPremiumStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _isPremium = prefs.getBool('is_premium') == true;

    // Si el player_id cambió (por activación premium con Supabase Auth), recargarlo
    final savedId = prefs.getString('player_id');
    if (savedId != null && savedId != _playerId) {
      _playerId = savedId;
    }

    notifyListeners();
  }

  /// Limpiar toda la información del jugador
  Future<void> clearPlayerInfo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('player_name');
    await prefs.remove('player_avatar');
    await prefs.remove('player_language');
    await prefs.remove('player_id');
    _playerName = null;
    _avatar = null;
    _language = null;
    _playerId = null;
    notifyListeners();
  }
}