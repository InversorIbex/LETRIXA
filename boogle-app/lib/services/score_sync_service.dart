import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'score_service.dart';
import 'player_registration_service.dart';

class ScoreSyncService {
  static final _supabase = Supabase.instance.client;
  static const _keyLastSyncDate = 'last_score_sync_date';

  // -------------------------------------------------------------------------
  // ENVÍO DIARIO (free users) — llamar al arrancar la app
  // Envía la puntuación acumulada del día ANTERIOR
  // -------------------------------------------------------------------------
  static Future<void> syncDailyIfNeeded({
    required String playerId,
    required String language,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final lastSync = prefs.getString(_keyLastSyncDate);

      if (lastSync == today) return;

      // Leer sin filtro de fecha (puede ser de ayer o de varios días atrás).
      // El acumulado va por idioma: cada bucket se envía bajo SU idioma. El
      // idioma del perfil solo se usa como respaldo para datos en formato viejo.
      final buckets =
          await ScoreService.getPendingByLanguage(legacyFallback: language);
      final hasPending = buckets.values.any((p) => !p.isEmpty);

      if (!hasPending) {
        await prefs.setString(_keyLastSyncDate, today);
        // Reportar actividad aunque no haya puntuación
        await PlayerRegistrationService.reportDailyActivity(
          playerId: playerId,
          scoreDelta: 0,
        );
        return;
      }

      // Usar la fecha real en que se acumularon los puntos, no hardcodear ayer
      final pendingDate = await ScoreService.getPendingDate();
      final yesterday = DateTime.now()
          .subtract(const Duration(days: 1))
          .toIso8601String()
          .substring(0, 10);
      final submitDate = pendingDate ?? yesterday;

      for (final entry in buckets.entries) {
        if (entry.value.isEmpty) continue;
        await _submitScore(
          playerId: playerId,
          date: submitDate,
          language: entry.key,
          pending: entry.value,
        );
      }

      await ScoreService.clearPendingScore();
      await prefs.setString(_keyLastSyncDate, today);
    } catch (e) {
      debugPrint('ScoreSyncService.syncDailyIfNeeded error: $e');
    }
  }

  // -------------------------------------------------------------------------
  // ENVÍO INMEDIATO (premium users) — llamar al terminar cada partida
  // -------------------------------------------------------------------------
  static Future<void> syncImmediately({
    required String playerId,
    required String language,
    required PendingScore score,
  }) async {
    try {
      final today = DateTime.now().toIso8601String().substring(0, 10);
      await _submitScore(
        playerId: playerId,
        date: today,
        language: language,
        pending: score,
      );
    } catch (e) {
      debugPrint('ScoreSyncService.syncImmediately error: $e');
      // Si falla, acumular localmente como fallback (se enviará en el sync diario)
      if (score.soloPts > 0) {
        await ScoreService.addSoloScore(score.soloPts, language: language);
      }
      if (score.multiPts > 0 || score.multiLosses > 0) {
        await ScoreService.addMultiScore(
          pts: score.multiPts,
          won: score.multiWins > 0,
          lost: score.multiLosses > 0,
          language: language,
        );
      }
      if (score.challengePts > 0) {
        await ScoreService.addChallengeScore(
          pts: score.challengePts,
          attempt: score.challengeAttempt ?? 0,
          timeSec: score.challengeTimeSec ?? 0,
          language: language,
        );
      }
    }
  }

  // -------------------------------------------------------------------------
  // PRIVADO — llamada a la Edge Function
  // -------------------------------------------------------------------------
  static Future<void> _submitScore({
    required String playerId,
    required String date,
    required String language,
    required PendingScore pending,
  }) async {
    final deviceId = await PlayerRegistrationService.getDeviceId();

    // Infer mode for server-side coherence checks (priority matches server).
    final String mode;
    if (pending.challengePts > 0) {
      mode = 'challenge';
    } else if (pending.multiPts > 0 || pending.multiLosses > 0) {
      mode = 'multi';
    } else {
      mode = 'solo';
    }

    final body = <String, dynamic>{
      'player_id': playerId,
      'device_id': deviceId,
      'date': date,
      'language': language,
      'mode': mode,
      ...pending.toJson(),
    };

    // For challenge mode the duration is the existing challenge_time_s.
    if (mode == 'challenge' && pending.challengeTimeSec != null) {
      body['duration_seconds'] = pending.challengeTimeSec;
    }

    final response = await _supabase.functions.invoke(
      'submit-daily-score',
      body: body,
    );

    if (response.status != 200) {
      throw Exception('submit-daily-score HTTP ${response.status}');
    }
    debugPrint('✅ ScoreSyncService: puntuación enviada OK ($date)');
  }

  // -------------------------------------------------------------------------
  // Helper
  // -------------------------------------------------------------------------
  static Future<bool> isPremium() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('is_premium') ?? false;
  }
}
