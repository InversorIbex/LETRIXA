// services/premium_auth_service.dart
// Autenticación premium de LETRIXA: Google OAuth + Email OTP.
// Solo para usuarios que quieren activar PREMIUM y sincronizar datos a la nube.

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'sync_service.dart';
import 'upgrade_service.dart';
import 'player_registration_service.dart';

class PremiumAuthService {
  static SupabaseClient get _supabase => Supabase.instance.client;

  // ============================================================================
  // MODO TEST — código promo para desarrollo/QA
  // ============================================================================

  static const String _testPromoCode = 'LETRIXA-DEV-2024';

  /// Activa premium localmente con un código de prueba y propaga el cambio
  /// al servidor (Supabase) para que `public_players.account_type` también
  /// sea 'premium'. Sin esto, las edge functions que validan account_type
  /// (p.ej. create-custom-league) rechazan al jugador con 'not_premium'.
  /// Devuelve true si el código es válido.
  static Future<bool> activateTestPremium(String promoCode) async {
    // Backdoor de QA: solo en debug. En release el premium va siempre por la
    // compra verificada de Google Play.
    if (!kDebugMode) return false;
    if (promoCode.trim().toUpperCase() != _testPromoCode) return false;

    final prefs = await SharedPreferences.getInstance();

    // Marcar premium localmente — sin esperar al server (offline first).
    await prefs.setBool('is_premium', true);
    await prefs.setString(
      'premium_transaction_id',
      'TEST-${DateTime.now().millisecondsSinceEpoch}',
    );
    await prefs.setString(
      'premium_expires_at',
      DateTime.now().add(const Duration(days: 30)).toIso8601String(),
    );

    // Propagar al server. Si el endpoint falla (sin red, edge function no
    // desplegada, etc.) seguimos siendo premium localmente, pero las
    // funciones server-side rechazarán al jugador hasta que se sincronice.
    try {
      final playerId = prefs.getString('player_id');
      final deviceId = await PlayerRegistrationService.getDeviceId();
      if (playerId != null && playerId.isNotEmpty) {
        final response = await _supabase.functions.invoke(
          'activate-test-promo',
          body: {
            'promo_code': _testPromoCode,
            'player_id':  playerId,
            'device_id':  deviceId,
          },
        );
        if (response.status == 200) {
          debugPrint('🎉 activate-test-promo OK (server)');
        } else {
          debugPrint('⚠️ activate-test-promo HTTP ${response.status}: ${response.data}');
        }
      }
    } catch (e) {
      debugPrint('⚠️ activate-test-promo error: $e');
    }

    debugPrint('🎉 PremiumAuthService: TEST PREMIUM ACTIVADO');
    return true;
  }

  // ============================================================================
  // EMAIL OTP (6 dígitos)
  // ============================================================================

  /// Paso 1: envía un OTP de 6 dígitos al email indicado.
  static Future<void> sendEmailOTP(String email) async {
    await _supabase.auth.signInWithOtp(
      email: email,
      shouldCreateUser: true,
    );
  }

  /// Paso 2: verifica el código OTP de 6 dígitos.
  /// Lanza excepción si el código es incorrecto o ha expirado.
  static Future<AuthResponse> verifyEmailOTP({
    required String email,
    required String token,
  }) async {
    return await _supabase.auth.verifyOTP(
      email: email,
      token: token,
      type: OtpType.email,
    );
  }

  // ============================================================================
  // GOOGLE OAuth
  // ============================================================================

  /// Inicia el flujo OAuth de Google.
  /// Devuelve true si se inició correctamente (el resultado viene via deep link).
  static Future<bool> signInWithGoogle() async {
    try {
      return await _supabase.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'io.supabase.letrixa://login-callback',
      );
    } catch (e) {
      debugPrint('PremiumAuthService: error Google sign-in: $e');
      return false;
    }
  }

  // ============================================================================
  // POST-AUTENTICACIÓN: migrar datos locales → cuenta premium en la nube
  // ============================================================================

  /// Llamar después de cualquier autenticación exitosa (Google o Email OTP).
  /// VINCULA la cuenta para sincronizar datos. NO concede premium (eso lo hace
  /// solo la compra verificada de Google Play). El `player_id` del juego
  /// (public_players) NO cambia: se enlaza con `auth_user_id` para poder
  /// recuperarlo en otro dispositivo.
  static Future<void> onAuthSuccess({
    required String localPlayerId,
    required String displayName,
    required String avatar,
    required String language,
    required String transactionId,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('No hay sesión autenticada');

    // 1. ¿La cuenta YA estaba vinculada a un jugador? (reinstalación con login
    //    previo, o login en OTRO dispositivo). Si es así, ADOPTAMOS ese jugador
    //    original (player_id + premium + datos) en lugar de enlazar el nuevo.
    final adopted = await UpgradeService.restoreFromCloud();
    if (adopted) {
      // restoreFromCloud ya restauró identidad, premium (si account_type) y
      // descargó stats/logros. Re-subimos el merge para dejar todo consistente.
      await SyncService.uploadToCloud();
      debugPrint('✅ PremiumAuthService: cuenta existente adoptada para ${user.id}');
      return;
    }

    // 2. Primera vinculación de esta cuenta: enlazar el player_id ACTUAL con
    //    la cuenta (auth_user_id). El player_id NO cambia (rankings/duelos).
    //    `link-premium-account` hace `public_players.auth_user_id = uid`.
    final deviceId = await PlayerRegistrationService.getDeviceId();
    if (localPlayerId.isNotEmpty) {
      try {
        await _supabase.functions.invoke('link-premium-account', body: {
          'player_id':    localPlayerId,
          'device_id':    deviceId,
          'display_name': displayName,
          'avatar':       avatar,
          'language':     language,
        });
      } catch (e) {
        debugPrint('⚠️ link-premium-account falló (no fatal): $e');
      }
    }

    // 3. Sincronizar datos (download+merge, luego upload). Keyed por cuenta.
    await SyncService.downloadFromCloud();
    await SyncService.uploadToCloud();

    debugPrint('✅ PremiumAuthService: cuenta vinculada y datos sincronizados para ${user.id}');
  }

  // ============================================================================
  // RESTAURAR SESIÓN (al abrir la app)
  // ============================================================================

  /// Comprueba si hay sesión activa y si el premium no ha expirado.
  static Future<bool> restoreSession() async {
    final session = _supabase.auth.currentSession;
    if (session == null) return false;

    final prefs = await SharedPreferences.getInstance();
    final expiresStr = prefs.getString('premium_expires_at');
    if (expiresStr != null) {
      final expires = DateTime.tryParse(expiresStr);
      if (expires != null && DateTime.now().isAfter(expires)) {
        await prefs.setBool('is_premium', false);
        return false;
      }
    }

    return true;
  }

  static Future<void> signOut() async {
    await _supabase.auth.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_premium', false);
    await prefs.remove('premium_transaction_id');
  }
}
