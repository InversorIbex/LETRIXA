// lib/app_config.dart
import 'package:flutter/foundation.dart';

class AppConfig {
  // Supabase configuration
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  // Validación
  static bool get isConfigured {
    return supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
  }

  // Debug helper (NO expone valores reales)
  static void validateConfig() {
    if (!isConfigured) {
      throw Exception(
        '❌ CONFIGURACIÓN FALTANTE!\n'
        'Debes ejecutar la app con --dart-define:\n'
        'flutter run --dart-define=SUPABASE_URL=tu_url --dart-define=SUPABASE_ANON_KEY=tu_key\n'
        '\nO configurar en tu IDE (ver README.md)',
      );
    }
    
  // ... (en validateConfig)
if (kDebugMode) {
  debugPrint('✅ Supabase configurado correctamente');
}
  }
}