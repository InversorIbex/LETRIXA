import 'package:shared_preferences/shared_preferences.dart';

class GdprService {
  static const String _gdprConsentKey = 'gdpr_consent_given';
  static const String _gdprConsentDateKey = 'gdpr_consent_date';
  static const String _privacyPolicyVersionKey = 'privacy_policy_version';
  static const String _analyticsConsentKey = 'analytics_consent';

  // Versión actual de la política de privacidad. Subida a 1.1.0 (2026-07-19)
  // por cambio material: se declara la recogida en servidor, AdMob (AD_ID),
  // Firebase y el borrado de cuenta. Subir la versión fuerza que TODOS los
  // usuarios vuelvan a ver el consentimiento (RGPD) con la política nueva.
  static const String currentPolicyVersion = '1.1.0';
  
  /// Verifica si el usuario ya dio su consentimiento GDPR
  static Future<bool> hasGivenConsent() async {
    final prefs = await SharedPreferences.getInstance();
    final hasConsent = prefs.getBool(_gdprConsentKey) ?? false;
    final version = prefs.getString(_privacyPolicyVersionKey) ?? '';
    
    // Verificar que el consentimiento sea para la versión actual
    return hasConsent && version == currentPolicyVersion;
  }
  
  /// Guarda el consentimiento del usuario.
  /// [analytics] indica si acepta la analítica no esencial (Firebase Analytics
  /// + Crashlytics). Por defecto true para no romper llamadas antiguas, pero
  /// las pantallas de consentimiento pasan el valor real del interruptor.
  static Future<void> giveConsent({bool analytics = true}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_gdprConsentKey, true);
    await prefs.setString(_gdprConsentDateKey, DateTime.now().toIso8601String());
    await prefs.setString(_privacyPolicyVersionKey, currentPolicyVersion);
    await prefs.setBool(_analyticsConsentKey, analytics);
  }

  /// ¿Aceptó el usuario la analítica no esencial? Devuelve false mientras no
  /// haya un consentimiento válido dado (RGPD: por defecto NADA de analítica).
  static Future<bool> getAnalyticsConsent() async {
    if (!await hasGivenConsent()) return false;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_analyticsConsentKey) ?? false;
  }
  
  /// Revoca el consentimiento (para testing o si el usuario lo solicita)
  static Future<void> revokeConsent() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_gdprConsentKey);
    await prefs.remove(_gdprConsentDateKey);
    await prefs.remove(_privacyPolicyVersionKey);
  }
  
  /// Obtiene la fecha en que se dio el consentimiento
  static Future<DateTime?> getConsentDate() async {
    final prefs = await SharedPreferences.getInstance();
    final dateString = prefs.getString(_gdprConsentDateKey);
    if (dateString == null) return null;
    return DateTime.tryParse(dateString);
  }
  
  /// Verifica si el usuario está en la UE (basado en zona horaria)
  static bool isLikelyInEU() {
    final now = DateTime.now();
    final offset = now.timeZoneOffset.inHours;
    
    // Zonas horarias de la UE: UTC+0 a UTC+3
    return offset >= 0 && offset <= 3;
  }
}