import 'package:flutter/foundation.dart';
import 'dictionary_service.dart';
import 'settings_service.dart';
import '../models/game_room.dart';

class InitializationService {
  static bool _isInitialized = false;
  
  /// Inicializa todos los servicios necesarios
  static Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      // 1. Cargar configuración del usuario
      debugPrint('🔧 Cargando configuración...');
      await SettingsService.getSettings();
      
      // 2. Pre-cargar diccionarios en español (idioma por defecto)
      debugPrint('📚 Pre-cargando diccionario español...');
      DictionaryService.setLanguage(GameLanguage.es);
      await DictionaryService.initializeLanguage(GameLanguage.es);
      
      // 3. Pequeño delay para que se vea el splash (mínimo 2 segundos)
      debugPrint('✨ Preparando interfaz...');
      await Future.delayed(const Duration(milliseconds: 1500));
      
      _isInitialized = true;
      debugPrint('✅ Inicialización completada');
    } catch (e) {
      debugPrint('❌ Error en inicialización: $e');
      // Continuar aunque haya errores - mejor experiencia
      _isInitialized = true;
    }
  }
  
  /// Verifica si hay conexión a Internet
  static Future<bool> checkConnectivity() async {
    try {
      // Intentar una operación simple de Supabase
      // Si falla, asumir que no hay conexión
      return true; // Por ahora siempre true, se puede mejorar
    } catch (e) {
      return false;
    }
  }
}