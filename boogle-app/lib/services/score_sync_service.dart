import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'score_service.dart';
import 'player_registration_service.dart';
import 'premium_promo.dart';

/// Rechazo de `submit-daily-score` con su código HTTP, para poder distinguir un
/// "no" definitivo (4xx) de un fallo pasajero (sin red, 5xx).
class ScoreSubmitException implements Exception {
  final int status;
  const ScoreSubmitException(this.status);

  @override
  String toString() => 'submit-daily-score HTTP $status';
}

class ScoreSyncService {
  static final _supabase = Supabase.instance.client;
  static const _keyLastSyncDate = 'last_score_sync_date';

  // -------------------------------------------------------------------------
  // ARRANQUE DE LA APP — reportar actividad y vaciar lo que quedara pendiente
  //
  // Ya no es "el envío diario del free": desde que TODO el mundo envía al
  // acabar la partida ([syncImmediately]), lo único que queda pendiente en el
  // móvil es lo que no se pudo enviar en su momento (sin red, o sin player_id
  // todavía). Se conserva el nombre porque lo llaman splash y ranking.
  // -------------------------------------------------------------------------
  static Future<void> syncDailyIfNeeded({
    required String playerId,
    required String language,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final today = DateTime.now().toIso8601String().substring(0, 10);

      // El reporte de actividad sí es una vez al día (solo mueve
      // last_played_at); el vaciado de pendientes, no: si el envío falla, hay
      // que reintentarlo en la siguiente ocasión y no al día siguiente.
      if (prefs.getString(_keyLastSyncDate) != today) {
        await PlayerRegistrationService.reportDailyActivity(
          playerId: playerId,
          scoreDelta: 0,
        );
        await prefs.setString(_keyLastSyncDate, today);
      }

      await flushPending(playerId: playerId, language: language);
    } catch (e) {
      debugPrint('ScoreSyncService.syncDailyIfNeeded error: $e');
    }
  }

  /// Sube lo que quedara acumulado en el móvil.
  ///
  /// Un envío = un idioma y UN modo: el servidor deduce el modo del cuerpo y
  /// solo cobra los puntos de ese modo (`pickPoints` en submit-daily-score), así
  /// que mandar el acumulado mezclado tiraba en silencio los puntos de los otros
  /// dos. Cada envío que sale bien se borra por separado para que un fallo a
  /// mitad no reenvíe (y pague dos veces) lo que ya subió.
  static Future<void> flushPending({
    required String playerId,
    required String language,
  }) async {
    // Leer sin filtro de fecha (puede ser de hoy, de ayer o de varios días
    // atrás). El acumulado va por idioma: cada bucket se envía bajo SU idioma.
    // El idioma del perfil solo se usa como respaldo para datos en formato viejo.
    final buckets =
        await ScoreService.getPendingByLanguage(legacyFallback: language);
    if (!buckets.values.any((p) => !p.isEmpty)) return;

    // Fecha real en la que se acumularon los puntos, no la de hoy.
    final submitDate = await ScoreService.getPendingDate() ??
        DateTime.now().toIso8601String().substring(0, 10);

    for (final entry in buckets.entries) {
      final p = entry.value;
      if (p.isEmpty) continue;

      final parts = <String, PendingScore>{};
      if (p.soloPts > 0) {
        parts['solo'] = PendingScore(soloPts: p.soloPts);
      }
      if (p.multiPts > 0 || p.multiLosses > 0) {
        // El servidor rechaza multi_wins > 1 (validateCoherence): un envío es
        // UNA partida. Al venir de varias partidas acumuladas se recorta a 1 —
        // los puntos, que es lo que mueve el ranking, van completos.
        parts['multi'] = PendingScore(
          multiPts: p.multiPts,
          multiWins: p.multiWins > 0 ? 1 : 0,
          multiLosses: p.multiLosses > 20 ? 20 : p.multiLosses,
        );
      }
      if (p.challengePts > 0) {
        parts['challenge'] = PendingScore(
          challengePts: p.challengePts,
          challengeAttempt: p.challengeAttempt,
          challengeTimeSec: p.challengeTimeSec,
        );
      }

      for (final part in parts.entries) {
        try {
          await _submitScore(
            playerId: playerId,
            date: submitDate,
            language: entry.key,
            pending: part.value,
          );
          await ScoreService.clearLanguageMode(entry.key, part.key);
        } catch (e) {
          debugPrint('ScoreSyncService.flushPending[${entry.key}/${part.key}]: $e');
          // Un 4xx es un NO definitivo del servidor (coherencia, o el reto de
          // ese día ya contabilizado): reintentarlo lo dejaría atascado en el
          // móvil para siempre, reenviándose en cada arranque. Solo se conserva
          // lo que falló por causas pasajeras (sin red, 5xx).
          final status = e is ScoreSubmitException
              ? e.status
              : e is FunctionException
                  ? e.status
                  : 0;
          if (status >= 400 && status < 500) {
            await ScoreService.clearLanguageMode(entry.key, part.key);
          }
        }
      }
    }
  }

  // -------------------------------------------------------------------------
  // ENVÍO INMEDIATO — al terminar cada partida, para TODO el mundo
  //
  // Antes solo lo hacían las cuentas premium; el resto acumulaba en el móvil y
  // sus puntos no llegaban al servidor hasta que volvían a abrir la app OTRO
  // día. Resultado: un jugador nuevo jugaba una tarde entera y no aparecía en
  // ningún ranking (season_score = 0, y ranking_global filtra > 0). Se quita
  // esa espera: el ranking se mueve al acabar la partida.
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
      // Un 4xx no va a cambiar por reintentarlo (coherencia, o el reto de hoy
      // ya contabilizado): guardarlo solo dejaría basura en el móvil.
      final status = e is ScoreSubmitException
          ? e.status
          : e is FunctionException
              ? e.status
              : 0;
      if (status >= 400 && status < 500) return;

      // Fallo pasajero: acumular en local y reintentar al abrir la app o el
      // ranking (flushPending).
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
      throw ScoreSubmitException(response.status);
    }
    debugPrint('✅ ScoreSyncService: puntuación enviada OK ($date)');
  }

  // -------------------------------------------------------------------------
  // Helper
  // -------------------------------------------------------------------------
  /// Ventajas premium: compra verificada o promoción de por vida.
  static Future<bool> isPremium() async {
    if (PremiumPromo.grantsPremium) return true;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('is_premium') ?? false;
  }
}
