// services/upgrade_service.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'player_registration_service.dart';
import 'score_service.dart';
import 'score_sync_service.dart';
import 'stats_service.dart';
import 'achievement_service.dart';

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

      // ── 1. Vincular public_player con auth_user_id ──────────────────────
      onStep(UpgradeStep.linking);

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

      final pending = await ScoreService.getPendingScore();
      await ScoreSyncService.syncImmediately(
        playerId: playerId,
        language: language,
        score: pending,
      );
      await ScoreService.clearPendingScore();

      // ── 3. Subir estadísticas locales ───────────────────────────────────
      onStep(UpgradeStep.syncingStats);
      await _syncStatsToSupabase(playerId, language);

      // ── 4. Subir logros locales ─────────────────────────────────────────
      onStep(UpgradeStep.syncingAchievements);
      await _syncAchievementsToSupabase(playerId);

      // ── 5. Marcar como premium localmente ──────────────────────────────
      await prefs.setBool('is_premium', true);
      await prefs.setString('auth_user_id', user.id);

      onStep(UpgradeStep.done);
      return const UpgradeResult(success: true);

    } catch (e) {
      debugPrint('UpgradeService.completePremiumUpgrade error: $e');
      return UpgradeResult(success: false, error: e.toString());
    }
  }

  // -------------------------------------------------------------------------
  // Subir estadísticas locales a Supabase (snapshot en profiles)
  // -------------------------------------------------------------------------
  static Future<void> _syncStatsToSupabase(
      String playerId, String language) async {
    try {
      final stats = await StatsService.getStats();
      final authId = _supabase.auth.currentUser?.id;
      if (authId == null) return;

      await _supabase.from('profiles').update({
        'total_points': stats['total_score'] ?? 0,
        'wins':         stats['multiplayer_wins'] ?? 0,
        'updated_at':   DateTime.now().toIso8601String(),
      }).eq('id', authId);

      debugPrint('✅ Stats sincronizadas');
    } catch (e) {
      debugPrint('_syncStatsToSupabase error (no crítico): $e');
    }
  }

  // -------------------------------------------------------------------------
  // Subir logros locales a Supabase (user_achievements)
  // -------------------------------------------------------------------------
  static Future<void> _syncAchievementsToSupabase(String playerId) async {
    try {
      final achievements = await AchievementService.loadAchievements();
      final unlocked = achievements.where((a) => a.isUnlocked).toList();

      if (unlocked.isEmpty) return;

      final rows = unlocked.map((a) => {
        'user_id':        playerId,
        'achievement_id': a.id,
        'category':       a.category.name,
        'current_value':  a.currentValue,
        'target_value':   a.targetValue,
        'is_unlocked':    true,
        'unlocked_at':    a.unlockedAt?.toIso8601String(),
        'points':         a.points,
      }).toList();

      await _supabase
          .from('user_achievements')
          .upsert(rows, onConflict: 'user_id,achievement_id');

      debugPrint('✅ ${unlocked.length} logros sincronizados');
    } catch (e) {
      debugPrint('_syncAchievementsToSupabase error (no crítico): $e');
    }
  }

  // -------------------------------------------------------------------------
  // Verificar si el usuario actual es premium
  // -------------------------------------------------------------------------
  static Future<bool> isPremium() async {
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

      // Buscar el public_player vinculado a este auth_user_id
      final player = await _supabase
          .from('public_players')
          .select('id, display_name, language, global_score, season_score, current_league')
          .eq('auth_user_id', user.id)
          .maybeSingle();

      if (player == null) return false;

      // Restaurar player_id y datos básicos
      await prefs.setString('player_id', player['id'] as String);
      await prefs.setString('player_display_name', player['display_name'] as String);
      await prefs.setString('player_name', player['display_name'] as String);
      await prefs.setString('player_language', (player['language'] as String?) ?? 'es');
      await prefs.setBool('is_premium', true);
      await prefs.setString('auth_user_id', user.id);

      // Restaurar perfil (avatar, nombre)
      final profile = await _supabase
          .from('profiles')
          .select('avatar, name')
          .eq('id', user.id)
          .maybeSingle();

      if (profile != null && profile['avatar'] != null) {
        await prefs.setString('player_avatar', profile['avatar'] as String);
      }

      debugPrint('✅ Datos restaurados desde la nube');
      return true;
    } catch (e) {
      debugPrint('restoreFromCloud error: $e');
      return false;
    }
  }
}
