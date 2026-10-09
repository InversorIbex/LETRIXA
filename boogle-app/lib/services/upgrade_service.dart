// services/upgrade_service.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'player_registration_service.dart';
import 'premium_promo.dart';
import 'score_service.dart';
import 'score_sync_service.dart';
import 'sync_service.dart';

/// Resultado de cada paso del proceso de upgrade
enum UpgradeStep {
  authenticating,      // autenticando con Google/email
  linking,             // vinculando cuenta en DB
  syncingScore,        // subiendo puntuación acumulada
  syncingStats,        // subiendo estadísticas
  syncingAchievements, // subiendo logros
  done,
  error,
}

class UpgradeResult {
  final bool success;
  final String? error;
  const UpgradeResult({required this.success, this.error});
}

class UpgradeService {
  static final _supabase = Supabase.instance.client;

  // -------------------------------------------------------------------------
  // PASO PRINCIPAL — llamar después de que Supabase Auth sea exitoso
  // El usuario ya está autenticado (currentUser != null)
  // -------------------------------------------------------------------------
  static Future<UpgradeResult> completePremiumUpgrade({
    required void Function(UpgradeStep) onStep,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        return const UpgradeResult(success: false, error: 'no_authenticated_user');
      }

      final prefs       = await SharedPreferences.getInstance();
      final playerId    = prefs.getString('player_id');
      final deviceId    = await PlayerRegistrationService.getDeviceId();
      final displayName = prefs.getString('player_display_name')
                       ?? prefs.getString('player_name')
                       ?? '';
      final avatar   = prefs.getString('player_avatar') ?? 'avatar_1';
      final language = prefs.getString('player_language') ?? 'es';

      if (playerId == null || playerId.isEmpty) {
        return const UpgradeResult(success: false, error: 'no_player_id_local');
      }

      // ⚠️ El login/vinculación NO concede premium. Requiere una compra de
      // Google Play ya verificada (is_premium local = true tras
      // validate-google-play-receipt). Sin compra, vincular cuenta solo sirve
      // para sincronizar datos, pero el usuario sigue siendo free.
      // Con el Premium de la promoción también se puede vincular la cuenta
      // para la copia en la nube.
      final alreadyPremium =
          PremiumPromo.grantsPremium || (prefs.getBool('is_premium') ?? false);
      if (!alreadyPremium) {
        return const UpgradeResult(success: false, error: 'requires_purchase');
      }

      // ── 1. Vincular public_player con auth_user_id ──────────────────────
      onStep(UpgradeStep.linking);

      // ¿Esta cuenta ya tenía un jugador (otro móvil o reinstalación)? Se
      // adopta ese jugador en lugar de intentar vincular el recién creado,
      // que fallaría con auth_already_linked.
      if (await restoreFromCloud()) {
        onStep(UpgradeStep.done);
        return const UpgradeResult(success: true);
      }

      final linkResponse = await _supabase.functions.invoke(
        'link-premium-account',
        body: {
          'player_id':    playerId,
          'device_id':    deviceId,
          'display_name': displayName,
          'avatar':       avatar,
          'language':     language,
        },
      );

      if (linkResponse.status != 200) {
        final err = (linkResponse.data as Map?)?['error'] ?? 'link_failed';
        return UpgradeResult(success: false, error: err.toString());
      }

      final linkData = linkResponse.data as Map<String, dynamic>;
      if (linkData['ok'] != true) {
        return UpgradeResult(
          success: false,
          error: linkData['error']?.toString() ?? 'link_failed',
        );
      }

      // ── 2. Subir puntuación acumulada pendiente ─────────────────────────
      onStep(UpgradeStep.syncingScore);

      final pendingByLang =
          await ScoreService.getPendingByLanguage(legacyFallback: language);
      for (final entry in pendingByLang.entries) {
        if (entry.value.isEmpty) continue;
        await ScoreSyncService.syncImmediately(
          playerId: playerId,
          language: entry.key,
          score: entry.value,
        );
      }
      await ScoreService.clearPendingScore();

      // ── 3. Sincronizar datos (stats + logros) con la nube ───────────────
      // Servicio único de backup, keyed por la cuenta autenticada: descarga +
      // merge ("gana el más alto") y luego sube el resultado.
      onStep(UpgradeStep.syncingStats);
      await SyncService.downloadFromCloud();
      onStep(UpgradeStep.syncingAchievements);
      await SyncService.uploadToCloud();

      // ── 4. Guardar el vínculo de cuenta ─────────────────────────────────
      // El usuario YA es premium (compra verificada; comprobado arriba). Aquí
      // solo guardamos auth_user_id para poder restaurar en otro dispositivo.
      await prefs.setString('auth_user_id', user.id);

      onStep(UpgradeStep.done);
      return const UpgradeResult(success: true);

    } catch (e) {
      debugPrint('UpgradeService.completePremiumUpgrade error: $e');
      return UpgradeResult(success: false, error: e.toString());
    }
  }

  // (Los antiguos _syncStatsToSupabase / _syncAchievementsToSupabase se
  // eliminaron: el backup de datos ahora va por SyncService, keyed por la
  // cuenta autenticada — fuente única de verdad.)

  // -------------------------------------------------------------------------
  // Verificar si el usuario actual es premium
  // -------------------------------------------------------------------------
  /// Ventajas premium: compra verificada o promoción de por vida.
  static Future<bool> isPremium() async {
    if (PremiumPromo.grantsPremium) return true;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('is_premium') ?? false;
  }

  // -------------------------------------------------------------------------
  // Restaurar datos desde Supabase (cuando reinstala o cambia de móvil)
  // -------------------------------------------------------------------------
  static Future<bool> restoreFromCloud() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return false;

      final prefs = await SharedPreferences.getInstance();
      final previousPlayerId = prefs.getString('player_id');

      // Buscar el public_player vinculado a este auth_user_id
      final player = await _supabase
          .from('public_players')
          .select('id, display_name, language, global_score, season_score, current_league, account_type, created_at')
          .eq('auth_user_id', user.id)
          .maybeSingle();

      if (player == null) return false;

      // ⚠️ Solo se restaura premium si el servidor confirma account_type
      // 'premium' (que únicamente concede la compra verificada de Google Play).
      // Una cuenta vinculada sin compra sigue siendo free.
      final isPremiumVerified = player['account_type'] == 'premium';
      // Premium de por vida de la promoción: alta anterior al corte.
      await PremiumPromo.markIfJoinedBefore(player['created_at'] as String?);

      // Restaurar player_id y datos básicos
      await prefs.setString('player_id', player['id'] as String);
      await prefs.setString('player_display_name', player['display_name'] as String);
      await prefs.setString('player_name', player['display_name'] as String);
      await prefs.setString('player_language', (player['language'] as String?) ?? 'es');
      await prefs.setBool('is_premium', isPremiumVerified);
      await prefs.setString('auth_user_id', user.id);

      // Jugador adoptado desde otro dispositivo: atarlo a ESTE. Las Edge
      // Functions exigen a los free que el device_id coincida, y en BD sigue
      // el del móvil anterior (link_player_to_auth lo re-ata, migración 050).
      if (previousPlayerId != player['id']) {
        await _rebindToThisDevice(player['id'] as String);
      }

      // Restaurar perfil (avatar, nombre)
      final profile = await _supabase
          .from('profiles')
          .select('avatar, name')
          .eq('id', user.id)
          .maybeSingle();

      if (profile != null && profile['avatar'] != null) {
        await prefs.setString('player_avatar', profile['avatar'] as String);
      }

      // Restaurar stats + logros desde la nube (keyed por la cuenta).
      await SyncService.downloadFromCloud();

      debugPrint('✅ Datos restaurados desde la nube');
      return true;
    } catch (e) {
      debugPrint('restoreFromCloud error: $e');
      return false;
    }
  }

  static Future<void> _rebindToThisDevice(String playerId) async {
    try {
      final deviceId = await PlayerRegistrationService.getDeviceId();
      final res = await _supabase.functions.invoke(
        'link-premium-account',
        body: {'player_id': playerId, 'device_id': deviceId},
      );
      debugPrint('UpgradeService: re-vinculado a este dispositivo (${res.status})');
    } catch (e) {
      debugPrint('UpgradeService: no se pudo re-vincular el dispositivo: $e');
    }
  }
}
