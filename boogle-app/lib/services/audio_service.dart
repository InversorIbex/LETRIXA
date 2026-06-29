// services/audio_service.dart - VERSIÓN COMPATIBLE CON SETTINGS SCREEN
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AudioService {
  static final AudioPlayer _effectsPlayer = AudioPlayer();
  static final AudioPlayer _backgroundPlayer = AudioPlayer();
  // Reproductor dedicado para el "tic" de cuenta atrás (últimos 5 s) para que
  // no corte ni sea cortado por los efectos de tap/acierto/error.
  static final AudioPlayer _countdownPlayer = AudioPlayer();

  static double _masterVolume = 1.0;
  static bool _tapEnabled = true;
  static bool _successEnabled = true;
  static bool _errorEnabled = true;
  static bool _celebrationEnabled = true;
  static bool _countdownEnabled = true;

  static double _effectsVolume = 1.0;
  static double _backgroundVolume = 0.7;

  /// Inicializar el servicio de audio
  static Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Leer master volume (priorizar bool, luego double)
      final masterBool = prefs.getBool('sound_master');
      if (masterBool != null) {
        _masterVolume = masterBool ? 1.0 : 0.0;
      } else {
        final masterDouble = prefs.getDouble('master_volume');
        _masterVolume = masterDouble ?? 1.0; // ✅ Por defecto: 1.0 (activado)
      }
      
      _tapEnabled = prefs.getBool('sound_tap') ?? true; // ✅ Por defecto: true
      _successEnabled = prefs.getBool('sound_success') ?? true; // ✅ Por defecto: true
      _errorEnabled = prefs.getBool('sound_error') ?? true; // ✅ Por defecto: true
      _celebrationEnabled = prefs.getBool('sound_celebration') ?? true; // ✅ Por defecto: true
      _countdownEnabled = prefs.getBool('sound_countdown') ?? true; // ✅ Por defecto: true

      _effectsVolume = prefs.getDouble('volume_effects') ?? 1.0;
      _backgroundVolume = prefs.getDouble('volume_background') ?? 0.7;
      
      debugPrint('✅ AudioService inicializado - Master: $_masterVolume, Tap: $_tapEnabled');
    } catch (e) {
      debugPrint('❌ Error inicializando AudioService: $e');
    }
  }

  /// ✅ Obtener configuración de audio (para settings_screen)
  static Future<Map<String, dynamic>> getSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Leer master volume correctamente
    bool masterValue = true; // ✅ Por defecto: true
    final masterBool = prefs.getBool('sound_master');
    if (masterBool != null) {
      masterValue = masterBool;
    } else {
      final masterDouble = prefs.getDouble('master_volume');
      if (masterDouble != null) {
        masterValue = masterDouble > 0.0;
      }
    }
    
    return {
      'master': masterValue,
      'tap': prefs.getBool('sound_tap') ?? true,
      'success': prefs.getBool('sound_success') ?? true,
      'error': prefs.getBool('sound_error') ?? true,
      'celebration': prefs.getBool('sound_celebration') ?? true,
      'countdown': prefs.getBool('sound_countdown') ?? true,
    };
  }

  /// Reproducir el "tic" de cuenta atrás (últimos 5 segundos). Usa un
  /// reproductor propio y el sonido `countdown.wav`.
  static Future<void> playCountdown() async {
    if (!_countdownEnabled || _masterVolume == 0) return;
    try {
      await _countdownPlayer.play(
        AssetSource('sounds/countdown.wav'),
        volume: _effectsVolume * _masterVolume,
      );
    } catch (e) {
      debugPrint('Error playing countdown sound: $e');
    }
  }

  /// Configurar sonido de cuenta atrás
  static Future<void> setCountdownSound(bool enabled) async {
    _countdownEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound_countdown', enabled);
  }

  /// Obtener estado del sonido de cuenta atrás
  static bool get isCountdownEnabled => _countdownEnabled;

  /// Reproducir sonido de efecto
  static Future<void> play(String name) async {
    try {
      bool enabled = false;
      
      switch (name) {
        case 'tap':
          enabled = _tapEnabled;
          break;
        case 'success':
          enabled = _successEnabled;
          break;
        case 'error':
          enabled = _errorEnabled;
          break;
        default:
          enabled = true;
      }
      
      if (!enabled || _masterVolume == 0) return;
      
      final assetPath = 'sounds/$name.mp3';  // ✅ SIN "assets/" al inicio
      
      await _effectsPlayer.play(
        AssetSource(assetPath),
        volume: _effectsVolume * _masterVolume,
      );
    } catch (e) {
      debugPrint('Error playing sound $name: $e');
    }
  }

  /// Reproducir música de fondo con soporte de loop
  static Future<void> playBackground(String name, {bool loop = false}) async {
    if (!_celebrationEnabled || _masterVolume == 0) return;

    try {
      await _backgroundPlayer.stop();
      
      final assetPath = 'sounds/$name.mp3';  // ✅ SIN "assets/" al inicio
      
      // ✅ Configurar modo de reproducción ANTES de play
      if (loop) {
        await _backgroundPlayer.setReleaseMode(ReleaseMode.loop);
      } else {
        await _backgroundPlayer.setReleaseMode(ReleaseMode.release);
      }
      
      await _backgroundPlayer.play(
        AssetSource(assetPath),
        volume: _backgroundVolume * _masterVolume,
      );
    } catch (e) {
      debugPrint('Error playing background sound: $e');
    }
  }

  /// ✅ Detener música de fondo
  static Future<void> stopBackground() async {
    try {
      await _backgroundPlayer.stop();
    } catch (e) {
      debugPrint('Error stopping background: $e');
    }
  }

  /// Detener todos los sonidos
  static Future<void> stopAll() async {
    try {
      await _effectsPlayer.stop();
      await _backgroundPlayer.stop();
      await _countdownPlayer.stop();
    } catch (e) {
      debugPrint('Error stopping all sounds: $e');
    }
  }

  /// ✅ COMPATIBILIDAD CON SETTINGS SCREEN
  
  /// Configurar volumen maestro (acepta bool para on/off o double para 0.0-1.0)
  static Future<void> setMasterVolume(dynamic volume) async {
    if (volume is bool) {
      // Si es bool, convertir a 0.0 (off) o 1.0 (on)
      _masterVolume = volume ? 1.0 : 0.0;
    } else if (volume is double) {
      // Si es double, usar directamente
      _masterVolume = volume.clamp(0.0, 1.0);
    } else if (volume is int) {
      // Si es int, convertir a double
      _masterVolume = volume.toDouble().clamp(0.0, 1.0);
    } else {
      debugPrint('⚠️ setMasterVolume: tipo no soportado: ${volume.runtimeType}');
      return;
    }
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('master_volume', _masterVolume);
    
    // ✅ Guardar también como bool para settings_screen
    if (volume is bool) {
      await prefs.setBool('sound_master', volume);
    } else {
      await prefs.setBool('sound_master', _masterVolume > 0.0);
    }
    
    // Actualizar volumen del reproductor de fondo si está sonando
    await _backgroundPlayer.setVolume(_backgroundVolume * _masterVolume);
    
    // Si es bool y es false, detener música
    if (volume is bool && !volume) {
      await stopBackground();
    }
  }
  
  /// Habilitar/deshabilitar sonido maestro (alias para claridad)
  static Future<void> setMasterSoundEnabled(bool enabled) async {
    await setMasterVolume(enabled);
  }

  /// Configurar sonido de tap
  static Future<void> setTapSound(bool enabled) async {
    _tapEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound_tap', enabled);
  }

  /// Configurar sonido de success
  static Future<void> setSuccessSound(bool enabled) async {
    _successEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound_success', enabled);
  }

  /// Configurar sonido de error
  static Future<void> setErrorSound(bool enabled) async {
    _errorEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound_error', enabled);
  }

  /// Configurar sonido de celebración
  static Future<void> setCelebrationSound(bool enabled) async {
    _celebrationEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound_celebration', enabled);
    
    if (!enabled) {
      await stopBackground();
    }
  }

  /// ✅ MÉTODOS ALTERNATIVOS (por compatibilidad)
  
  /// Configurar si el sonido de tap está habilitado (alias)
  static Future<void> setTapEnabled(bool enabled) async {
    await setTapSound(enabled);
  }

  /// Configurar si el sonido de success está habilitado (alias)
  static Future<void> setSuccessEnabled(bool enabled) async {
    await setSuccessSound(enabled);
  }

  /// Configurar si el sonido de error está habilitado (alias)
  static Future<void> setErrorEnabled(bool enabled) async {
    await setErrorSound(enabled);
  }

  /// Configurar si la música de fondo está habilitada (alias)
  static Future<void> setBackgroundEnabled(bool enabled) async {
    await setCelebrationSound(enabled);
  }

  /// Configurar volumen de efectos
  static Future<void> setEffectsVolume(double volume) async {
    _effectsVolume = volume.clamp(0.0, 1.0);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('volume_effects', _effectsVolume);
  }

  /// Configurar volumen de música de fondo
  static Future<void> setBackgroundVolume(double volume) async {
    _backgroundVolume = volume.clamp(0.0, 1.0);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('volume_background', _backgroundVolume);
    
    await _backgroundPlayer.setVolume(_backgroundVolume * _masterVolume);
  }

  /// Obtener estado de tap sound
  static bool get isTapEnabled => _tapEnabled;

  /// Obtener estado de success sound
  static bool get isSuccessEnabled => _successEnabled;

  /// Obtener estado de error sound
  static bool get isErrorEnabled => _errorEnabled;

  /// Obtener estado de background music
  static bool get isBackgroundEnabled => _celebrationEnabled;
  
  /// Obtener estado de celebration sound
  static bool get isCelebrationEnabled => _celebrationEnabled;

  /// Obtener volumen maestro
  static double get masterVolume => _masterVolume;

  /// Obtener volumen de efectos
  static double get effectsVolume => _effectsVolume;

  /// Obtener volumen de música de fondo
  static double get backgroundVolume => _backgroundVolume;
}