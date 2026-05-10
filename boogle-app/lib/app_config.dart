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

  // ── AdMob ──────────────────────────────────────────────────────────────────
  // Test IDs públicos de Google. En release pasa los reales con --dart-define:
  //   --dart-define=ADMOB_BANNER_ID=ca-app-pub-XXX/YYY
  //   --dart-define=ADMOB_INTERSTITIAL_ID=ca-app-pub-XXX/YYY
  // El App ID (manifest) se inyecta vía manifestPlaceholders en build.gradle.kts.
  static const String _testBannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const String _testInterstitialId = 'ca-app-pub-3940256099942544/1033173712';

  static const String admobBannerId = String.fromEnvironment(
    'ADMOB_BANNER_ID',
    defaultValue: _testBannerId,
  );

  static const String admobInterstitialId = String.fromEnvironment(
    'ADMOB_INTERSTITIAL_ID',
    defaultValue: _testInterstitialId,
  );

  static bool get usingTestAds =>
      admobBannerId == _testBannerId || admobInterstitialId == _testInterstitialId;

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