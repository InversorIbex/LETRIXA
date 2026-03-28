// services/sync_service.dart
// SyncService — Solo para usuarios PREMIUM de LETRIXA
// Sincroniza stats, logros y perfil entre dispositivo y Supabase
//
// Principio de diseño:
// - NUNCA bloquea el juego: todos los errores se capturan y logean
// - Política de merge: el valor MÁS ALTO siempre gana (nunca se pierde progreso)
// - Los usuarios FREE no son afectados en absoluto por este servicio

import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'achievement_service.dart';
import 'stats_service.dart';

class SyncService {
  static SupabaseClient get _client => Supabase.instance.client;

  // ============================================================================
  // VERIFICACIÓN DE ESTADO PREMIUM
  // ============================================================================

  /// Verificar si el usuario es premium (consulta local SharedPreferences)
  static Future<bool> isPremium(String playerId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('is_premium') == true;
  }

  // ============================================================================
  // SUBIDA: dispositivo → nube
  // ============================================================================

  /// Subir datos locales a Supabase (device → cloud)
  /// Llamar cuando: usuario activa premium, o al iniciar app si es premium
  static Future<void> uploadToCloud(String playerId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stats = await StatsService.getStats();
      final achievements = await AchievementService.loadAchievements();
      final totalPoints = await AchievementService.getTotalPoints();
      final unlockedCount = achievements.where((a) => a.isUnlocked).length;

      // Construir practice_stats JSONB con estructura por tamaño de tablero
      final practiceStats = <String, dynamic>{};
      for (final size in ['4x4', '5x5', '6x6']) {
        final gamesKey = 'practice_${size}_games';
        final wordsKey = 'practice_${size}_words';
        final timeKey  = 'practice_${size}_total_time';
        final games = (stats[gamesKey] ?? 0) as int;
        practiceStats[size] = {
          'gamesPlayed':  games,
          'totalWords':   (stats[wordsKey] ?? 0) as int,
          'averageTime':  _safeAverage(stats[timeKey], games),
        };
      }

      final playerName  = prefs.getString('player_name') ?? '';
      final playerAvatar = prefs.getString('player_avatar') ?? '';
      final language    = prefs.getString('player_language') ?? 'es';
      final deviceId    = _getOrCreateDeviceId(prefs);

      // Upsert del perfil completo
      await _client.from('profiles').upsert({
        'id':                        playerId,
        'name':                      playerName,
        'avatar':                    playerAvatar,
        'language':                  language,
        'total_words_found':         (stats['total_words_found']      ?? 0) as int,
        'total_games_played':        (stats['total_games']            ?? 0) as int,
        'multiplayer_wins':          (stats['multiplayer_wins']       ?? 0) as int,
        'multiplayer_games':         (stats['multiplayer_games']      ?? 0) as int,
        'daily_challenge_streak':    (stats['daily_challenge_streak'] ?? 0) as int,
        'daily_challenge_max_streak':(stats['best_daily_streak']      ?? 0) as int,
        'daily_challenge_total':     (stats['daily_challenge_completed'] ?? 0) as int,
        'achievement_points':        totalPoints,
        'achievements_unlocked':     unlockedCount,
        'practice_stats':            practiceStats,
        'last_sync_at':              DateTime.now().toIso8601String(),
        'last_device_id':            deviceId,
        'updated_at':                DateTime.now().toIso8601String(),
      });

      // Upsert de logros en lote
      if (achievements.isNotEmpty) {
        final rows = achievements.map((a) => {
          'user_id':        playerId,
          'achievement_id': a.id,
          'category':       a.category.name,
          'current_value':  a.currentValue,
          'target_value':   a.targetValue,
          'is_unlocked':    a.isUnlocked,
          'unlocked_at':    a.unlockedAt?.toIso8601String(),
          'points':         a.points,
          'updated_at':     DateTime.now().toIso8601String(),
        }).toList();

        await _client.from('user_achievements').upsert(rows);
      }

      debugPrint('✅ SyncService: datos subidos a la nube para $playerId');
    } catch (e) {
      debugPrint('❌ SyncService.uploadToCloud: $e');
    }
  }

  // ============================================================================
  // DESCARGA: nube → dispositivo
  // ============================================================================

  /// Descargar datos de Supabase al dispositivo (cloud → device)
  /// Llamar cuando: usuario reinstala app y activa premium
  static Future<void> downloadFromCloud(String playerId) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Leer perfil de la nube
      final profileData = await _client
          .from('profiles')
          .select()
          .eq('id', playerId)
          .maybeSingle();

      if (profileData == null) {
        debugPrint('⚠️ SyncService: no se encontró perfil en la nube para $playerId');
        return;
      }

      // Leer stats locales actuales para merge
      final localStats = await StatsService.getStats();

      // Merge con política "el valor más alto gana"
      final mergedStats = Map<String, dynamic>.from(localStats);

      mergedStats['total_words_found'] = _maxOf(
        localStats['total_words_found'],
        profileData['total_words_found'],
      );
      mergedStats['multiplayer_wins'] = _maxOf(
        localStats['multiplayer_wins'],
        profileData['multiplayer_wins'],
      );
      mergedStats['multiplayer_games'] = _maxOf(
        localStats['multiplayer_games'],
        profileData['multiplayer_games'],
      );
      mergedStats['daily_challenge_streak'] = _maxOf(
        localStats['daily_challenge_streak'],
        profileData['daily_challenge_streak'],
      );
      mergedStats['best_daily_streak'] = _maxOf(
        localStats['best_daily_streak'],
        profileData['daily_challenge_max_streak'],
      );
      mergedStats['daily_challenge_completed'] = _maxOf(
        localStats['daily_challenge_completed'],
        profileData['daily_challenge_total'],
      );

      // Merge practice_stats por tamaño de tablero
      final cloudPractice = profileData['practice_stats'] as Map<String, dynamic>? ?? {};
      for (final entry in cloudPractice.entries) {
        final sizeKey = entry.key; // '4x4', '5x5', '6x6'
        final data    = entry.value as Map<String, dynamic>;
        mergedStats['practice_${sizeKey}_games'] = _maxOf(
          localStats['practice_${sizeKey}_games'],
          data['gamesPlayed'],
        );
        mergedStats['practice_${sizeKey}_words'] = _maxOf(
          localStats['practice_${sizeKey}_words'],
          data['totalWords'],
        );
      }

      await prefs.setString('user_stats', jsonEncode(mergedStats));

      // Restaurar nombre y avatar si no existen localmente
      if (prefs.getString('player_name') == null || prefs.getString('player_name')!.isEmpty) {
        await prefs.setString('player_name', (profileData['name'] as String?) ?? '');
      }
      if (prefs.getString('player_avatar') == null || prefs.getString('player_avatar')!.isEmpty) {
        await prefs.setString('player_avatar', (profileData['avatar'] as String?) ?? '');
      }

      // Descargar y mergear logros
      await _downloadAndMergeAchievements(playerId, prefs);

      debugPrint('✅ SyncService: datos descargados de la nube para $playerId');
    } catch (e) {
      debugPrint('❌ SyncService.downloadFromCloud: $e');
    }
  }

  static Future<void> _downloadAndMergeAchievements(
    String playerId,
    SharedPreferences prefs,
  ) async {
    try {
      final cloudRows = await _client
          .from('user_achievements')
          .select()
          .eq('user_id', playerId);

      if (cloudRows.isEmpty) return;

      // Construir mapa cloud por achievement_id
      final cloudMap = <String, Map<String, dynamic>>{};
      for (final row in cloudRows) {
        cloudMap[row['achievement_id'] as String] = row;
      }

      // Obtener definiciones base de todos los logros (sin progreso)
      final allDefinitions = AchievementService.getAllAchievements();

      // Leer progreso local actual directamente de SharedPreferences (bypass caché)
      final savedData     = prefs.getString('achievements');
      final savedProgress = savedData != null
          ? jsonDecode(savedData) as Map<String, dynamic>
          : <String, dynamic>{};

      final Map<String, dynamic> mergedData = {};

      for (final base in allDefinitions) {
        final local = savedProgress[base.id] as Map<String, dynamic>?;
        final cloud = cloudMap[base.id];

        // Valores de partida: la definición base sin progreso
        int       mergedValue     = 0;
        bool      mergedUnlocked  = false;
        DateTime? mergedUnlockedAt;

        // Merge con valores locales
        if (local != null) {
          mergedValue     = (local['currentValue']  as int?)  ?? 0;
          mergedUnlocked  = (local['isUnlocked']    as bool?) ?? false;
          if (local['unlockedAt'] != null) {
            mergedUnlockedAt = DateTime.tryParse(local['unlockedAt'].toString());
          }
        }

        // Merge con valores cloud (el valor más alto gana)
        if (cloud != null) {
          final cloudValue    = (cloud['current_value'] as int?)  ?? 0;
          final cloudUnlocked = (cloud['is_unlocked']   as bool?) ?? false;
          DateTime? cloudUnlockedAt;
          if (cloud['unlocked_at'] != null) {
            cloudUnlockedAt = DateTime.tryParse(cloud['unlocked_at'].toString());
          }

          if (cloudValue > mergedValue)  mergedValue     = cloudValue;
          if (cloudUnlocked)              mergedUnlocked  = true;
          if (cloudUnlockedAt != null && mergedUnlockedAt == null) {
            mergedUnlockedAt = cloudUnlockedAt;
          }
        }

        // Guardar usando el formato completo de toJson() para que
        // Achievement.fromJson() pueda parsear correctamente en la próxima carga
        final merged = base.copyWith(
          currentValue: mergedValue,
          isUnlocked:   mergedUnlocked,
          unlockedAt:   mergedUnlockedAt,
        );
        mergedData[base.id] = merged.toJson();
      }

      await prefs.setString('achievements', jsonEncode(mergedData));
      // Invalidar caché para que la próxima llamada a loadAchievements()
      // lea los datos mergeados desde SharedPreferences
      AchievementService.invalidateCache();
    } catch (e) {
      debugPrint('❌ SyncService._downloadAndMergeAchievements: $e');
    }
  }

  // ============================================================================
  // SYNC INCREMENTAL
  // ============================================================================

  /// Sync incremental en background — solo sube datos si el usuario es premium
  /// Llamar cada vez que se abre la app
  static Future<void> incrementalSync(String playerId) async {
    try {
      final premium = await isPremium(playerId);
      if (!premium) return;

      await uploadToCloud(playerId);
      debugPrint('✅ SyncService: sync incremental completado');
    } catch (e) {
      debugPrint('❌ SyncService.incrementalSync: $e');
    }
  }

  // ============================================================================
  // ACTIVACIÓN DE PREMIUM
  // ============================================================================

  /// Activar premium para un usuario
  /// - Guarda localmente primero (offline-first)
  /// - Luego sincroniza con Supabase
  /// - Finalmente sube todos los datos existentes
  static Future<void> activatePremium({
    required String playerId,
    required String transactionId,
  }) async {
    try {
      final prefs  = await SharedPreferences.getInstance();
      final now    = DateTime.now();
      final expires = now.add(const Duration(days: 365 * 5)); // 5 años

      // 1. Guardar localmente
      await prefs.setBool('is_premium', true);
      await prefs.setString('premium_purchased_at', now.toIso8601String());
      await prefs.setString('premium_expires_at', expires.toIso8601String());
      await prefs.setString('premium_transaction_id', transactionId);

      // 2. Actualizar en Supabase
      await _client.from('profiles').upsert({
        'id':                     playerId,
        'is_premium':             true,
        'premium_purchased_at':   now.toIso8601String(),
        'premium_expires_at':     expires.toIso8601String(),
        'premium_transaction_id': transactionId,
        'updated_at':             now.toIso8601String(),
      });

      // 3. Sincronizar todos los datos existentes
      await uploadToCloud(playerId);

      debugPrint('✅ SyncService: premium activado para $playerId (expira: $expires)');
    } catch (e) {
      debugPrint('❌ SyncService.activatePremium: $e');
    }
  }

  // ============================================================================
  // HELPERS PRIVADOS
  // ============================================================================

  /// Devuelve el mayor de dos valores enteros (admite null → 0)
  static int _maxOf(dynamic a, dynamic b) {
    final intA = (a is int) ? a : int.tryParse(a?.toString() ?? '') ?? 0;
    final intB = (b is int) ? b : int.tryParse(b?.toString() ?? '') ?? 0;
    return intA > intB ? intA : intB;
  }

  /// Calcula la media sin dividir por cero
  static int _safeAverage(dynamic total, dynamic count) {
    final t = (total is int) ? total : int.tryParse(total?.toString() ?? '') ?? 0;
    final c = (count  is int) ? count  : int.tryParse(count?.toString()  ?? '') ?? 0;
    if (c == 0) return 0;
    return (t / c).round();
  }

  /// Obtiene o crea un device_id persistente
  static String _getOrCreateDeviceId(SharedPreferences prefs) {
    final existing = prefs.getString('device_id');
    if (existing != null && existing.isNotEmpty) return existing;
    final newId = 'device_${DateTime.now().millisecondsSinceEpoch}';
    prefs.setString('device_id', newId);
    return newId;
  }
}
