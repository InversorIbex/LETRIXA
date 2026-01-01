import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AudioService {
  static final AudioPlayer _soundPlayer = AudioPlayer();
  static final AudioPlayer _backgroundPlayer = AudioPlayer();
  
  static bool _masterVolume = true;
  static bool _tapSound = true;
  static bool _successSound = true;
  static bool _errorSound = true;
  static bool _celebrationSound = true;
  
  static bool _isInitialized = false;

  /// Inicializar el servicio de audio
  static Future<void> initialize() async {
    if (_isInitialized) return;
    
    // Cargar configuración guardada
    final prefs = await SharedPreferences.getInstance();
    _masterVolume = prefs.getBool('audio_master') ?? true;
    _tapSound = prefs.getBool('audio_tap') ?? true;
    _successSound = prefs.getBool('audio_success') ?? true;
    _errorSound = prefs.getBool('audio_error') ?? true;
    _celebrationSound = prefs.getBool('audio_celebration') ?? true;
    
    // Configurar jugadores
    await _soundPlayer.setReleaseMode(ReleaseMode.stop);
    await _backgroundPlayer.setReleaseMode(ReleaseMode.loop);
    
    _isInitialized = true;
  }

  /// Obtener configuración actual
  static Future<Map<String, bool>> getSettings() async {
    if (!_isInitialized) await initialize();
    
    return {
      'master': _masterVolume,
      'tap': _tapSound,
      'success': _successSound,
      'error': _errorSound,
      'celebration': _celebrationSound,
    };
  }

  /// Configurar volumen maestro
  static Future<void> setMasterVolume(bool enabled) async {
    _masterVolume = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('audio_master', enabled);
    
    if (!enabled) {
      await stopAll();
    }
  }

  /// Configurar sonido de tap
  static Future<void> setTapSound(bool enabled) async {
    _tapSound = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('audio_tap', enabled);
  }

  /// Configurar sonido de éxito
  static Future<void> setSuccessSound(bool enabled) async {
    _successSound = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('audio_success', enabled);
  }

  /// Configurar sonido de error
  static Future<void> setErrorSound(bool enabled) async {
    _errorSound = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('audio_error', enabled);
  }

  /// Configurar sonido de celebración
  static Future<void> setCelebrationSound(bool enabled) async {
    _celebrationSound = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('audio_celebration', enabled);
  }

  /// Reproducir un sonido específico
  static Future<void> play(String soundName) async {
    if (!_isInitialized) await initialize();
    
    if (!_masterVolume) return;
    
    // Verificar si el sonido específico está habilitado
    bool shouldPlay = false;
    switch (soundName) {
      case 'tap':
        shouldPlay = _tapSound;
        break;
      case 'success':
        shouldPlay = _successSound;
        break;
      case 'error':
        shouldPlay = _errorSound;
        break;
      default:
        shouldPlay = true;
    }
    
    if (!shouldPlay) return;

    try {
      await _soundPlayer.stop();
      await _soundPlayer.play(AssetSource('sounds/$soundName.mp3'));
    } catch (e) {
      print('Error reproduciendo sonido $soundName: $e');
    }
  }

  /// Reproducir música de fondo
  static Future<void> playBackground(String soundName) async {
    if (!_isInitialized) await initialize();
    
    if (!_masterVolume) return;
    
    // Verificar si celebration está habilitada
    if (soundName == 'celebration' && !_celebrationSound) return;

    try {
      await _backgroundPlayer.stop();
      await _backgroundPlayer.play(AssetSource('sounds/$soundName.mp3'));
    } catch (e) {
      print('Error reproduciendo música de fondo $soundName: $e');
    }
  }

  /// Detener todos los sonidos
  static Future<void> stopAll() async {
    try {
      await _soundPlayer.stop();
      await _backgroundPlayer.stop();
    } catch (e) {
      print('Error deteniendo sonidos: $e');
    }
  }

  /// Pausar música de fondo
  static Future<void> pauseBackground() async {
    try {
      await _backgroundPlayer.pause();
    } catch (e) {
      print('Error pausando música de fondo: $e');
    }
  }

  /// Reanudar música de fondo
  static Future<void> resumeBackground() async {
    try {
      await _backgroundPlayer.resume();
    } catch (e) {
      print('Error reanudando música de fondo: $e');
    }
  }

  /// Liberar recursos
  static Future<void> dispose() async {
    await _soundPlayer.dispose();
    await _backgroundPlayer.dispose();
  }
}