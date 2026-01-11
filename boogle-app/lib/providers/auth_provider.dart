// providers/auth_provider.dart - AÑADIR ESTOS MÉTODOS

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_room.dart';
import 'dart:ui';

class AuthProvider with ChangeNotifier {
  String? _playerId;
  String? _playerName;
  String? _avatar;
  GameLanguage? _language;

  String? get playerId => _playerId;
  String? get playerName => _playerName;
  String? get avatar => _avatar;
  GameLanguage? get language => _language;

  // Constructor que genera un ID único
  AuthProvider() {
    _playerId = DateTime.now().millisecondsSinceEpoch.toString();
  }

  /// Cargar información del jugador desde SharedPreferences
  Future<void> loadPlayerInfo() async {
    final prefs = await SharedPreferences.getInstance();
    _playerName = prefs.getString('player_name');
    _avatar = prefs.getString('player_avatar');
    
    // 🆕 Cargar idioma guardado
    final languageStr = prefs.getString('player_language');
    if (languageStr != null) {
      try {
        _language = GameLanguage.values.firstWhere(
          (e) => e.name == languageStr,
        );
      } catch (e) {
        _language = null;
      }
    }
    
    notifyListeners();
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

  /// Limpiar toda la información del jugador
  Future<void> clearPlayerInfo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('player_name');
    await prefs.remove('player_avatar');
    await prefs.remove('player_language');
    _playerName = null;
    _avatar = null;
    _language = null;
    notifyListeners();
  }
}