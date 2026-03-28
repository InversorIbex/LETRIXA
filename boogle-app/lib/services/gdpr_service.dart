import 'package:shared_preferences/shared_preferences.dart';

class GdprService {
  static const String _gdprConsentKey = 'gdpr_consent_given';
  static const String _gdprConsentDateKey = 'gdpr_consent_date';
  static const String _privacyPolicyVersionKey = 'privacy_policy_version';
  
  // Versión actual de la política de privacidad
  static const String currentPolicyVersion = '1.0.0';
  
  /// Verifica si el usuario ya dio su consentimiento GDPR
  static Future<bool> hasGivenConsent() async {
    final prefs = await SharedPreferences.getInstance();
    final hasConsent = prefs.getBool(_gdprConsentKey) ?? false;
    final version = prefs.getString(_privacyPolicyVersionKey) ?? '';
    
    // Verificar que el consentimiento sea para la versión actual
    return hasConsent && version == currentPolicyVersion;
  }
  
  /// Guarda el consentimiento del usuario
  static Future<void> giveConsent() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_gdprConsentKey, true);
    await prefs.setString(_gdprConsentDateKey, DateTime.now().toIso8601String());
    await prefs.setString(_privacyPolicyVersionKey, currentPolicyVersion);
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