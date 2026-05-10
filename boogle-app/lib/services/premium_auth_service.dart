// services/premium_auth_service.dart
// Autenticación premium de LETRIXA: Google OAuth + Email OTP.
// Solo para usuarios que quieren activar PREMIUM y sincronizar datos a la nube.

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'sync_service.dart';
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
  /// Vincula el player_id local con el UUID de Supabase Auth,
  /// activa premium y sube todos los datos locales.
  static Future<void> onAuthSuccess({
    required String localPlayerId,
    required String displayName,
    required String avatar,
    required String language,
    required String transactionId,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('No hay sesión autenticada');

    final prefs = await SharedPreferences.getInstance();

    // 1. Actualizar el player_id local al UUID de Supabase Auth
    await prefs.setString('player_id', user.id);
    await prefs.setString('old_player_id', localPlayerId);

    // 2. Upsert del perfil en Supabase con datos del usuario
    final now = DateTime.now();
    final expires = now.add(const Duration(days: 365 * 5));
    await _supabase.from('profiles').upsert({
      'id':                     user.id,
      'name':                   displayName,
      'avatar':                 avatar,
      'language':               language,
      'is_premium':             true,
      'premium_purchased_at':   now.toIso8601String(),
      'premium_expires_at':     expires.toIso8601String(),
      'premium_transaction_id': transactionId,
      'updated_at':             now.toIso8601String(),
    });

    // 3. Marcar como premium localmente
    await prefs.setBool('is_premium', true);
    await prefs.setString('premium_transaction_id', transactionId);
    await prefs.setString('premium_expires_at', expires.toIso8601String());

    // 4. Subir todos los datos locales a la nube
    await SyncService.uploadToCloud(user.id);

    debugPrint('✅ PremiumAuthService: premium activado para ${user.id}');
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
