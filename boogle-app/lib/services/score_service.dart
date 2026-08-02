import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum GameMode { classic, infinite, explorer, daily, multiplayer }

/// Puntos acumulados localmente durante la sesión actual.
/// Se envían al servidor la próxima vez que el jugador abre la app (free)
/// o inmediatamente al terminar la partida (premium).
class PendingScore {
  final int soloPts;
  final int multiPts;
  final int multiWins;
  final int multiLosses; // nº de partidas multi RT terminadas en ÚLTIMO lugar
  final int challengePts;
  final int? challengeAttempt; // 1-5
  final int? challengeTimeSec;

  const PendingScore({
    this.soloPts = 0,
    this.multiPts = 0,
    this.multiWins = 0,
    this.multiLosses = 0,
    this.challengePts = 0,
    this.challengeAttempt,
    this.challengeTimeSec,
  });

  PendingScore copyWith({
    int? soloPts,
    int? multiPts,
    int? multiWins,
    int? multiLosses,
    int? challengePts,
    int? challengeAttempt,
    int? challengeTimeSec,
  }) => PendingScore(
    soloPts: soloPts ?? this.soloPts,
    multiPts: multiPts ?? this.multiPts,
    multiWins: multiWins ?? this.multiWins,
    multiLosses: multiLosses ?? this.multiLosses,
    challengePts: challengePts ?? this.challengePts,
    challengeAttempt: challengeAttempt ?? this.challengeAttempt,
    challengeTimeSec: challengeTimeSec ?? this.challengeTimeSec,
  );

  Map<String, dynamic> toJson() => {
    'solo_pts': soloPts,
    'multi_pts': multiPts,
    'multi_wins': multiWins,
    'multi_losses': multiLosses,
    'challenge_pts': challengePts,
    'challenge_attempt': challengeAttempt,
    'challenge_time_s': challengeTimeSec,
  };

  factory PendingScore.fromJson(Map<String, dynamic> j) => PendingScore(
    soloPts: j['solo_pts'] ?? 0,
    multiPts: j['multi_pts'] ?? 0,
    multiWins: j['multi_wins'] ?? 0,
    multiLosses: j['multi_losses'] ?? 0,
    challengePts: j['challenge_pts'] ?? 0,
    challengeAttempt: j['challenge_attempt'],
    challengeTimeSec: j['challenge_time_s'],
  );

  bool get isEmpty =>
      soloPts == 0 &&
      multiPts == 0 &&
      challengePts == 0 &&
      multiWins == 0 &&
      multiLosses == 0;

  static const empty = PendingScore();
}

class ScoreService {
  static const _keyPending = 'pending_score_today';
  static const _keyPendingDate = 'pending_score_date';
  static const _keyWinStreak = 'multi_win_streak';

  // -------------------------------------------------------------------------
  // TABLA DE PUNTOS BASE
  // -------------------------------------------------------------------------

  /// Puntos por longitud de palabra (tabla oficial LETRIXA)
  static int pointsForWord(String word) {
    switch (word.length) {
      case 3: return 1;
      case 4: return 3;
      case 5: return 5;
      case 6: return 7;
      case 7: return 10;
      default: return word.length >= 8 ? 15 : 0;
    }
  }

  /// Alias para mantener compatibilidad con código que llame calculateScore(length)
  static int calculateScore(int wordLength) {
    switch (wordLength) {
      case 3: return 1;
      case 4: return 3;
      case 5: return 5;
      case 6: return 7;
      case 7: return 10;
      default: return wordLength >= 8 ? 15 : 0;
    }
  }

  // -------------------------------------------------------------------------
  // CÁLCULO POR MODO
  // -------------------------------------------------------------------------

  /// Puntuación final de una partida individual (clásico, infinito, explorador)
  /// [words] lista de palabras encontradas
  /// [mode] modo de juego
  /// [timeRemainingRatio] (solo clásico) fracción de tiempo restante 0.0–1.0
  /// [totalPossibleWords] (solo explorador) total de palabras posibles en el tablero
  static int calculateSoloScore({
    required List<String> words,
    required GameMode mode,
    double timeRemainingRatio = 0.0,
    int totalPossibleWords = 0,
  }) {
    int base = words.fold(0, (sum, w) => sum + pointsForWord(w));

    switch (mode) {
      case GameMode.classic:
        int total = base + 5; // bonus completar
        if (timeRemainingRatio > 0.5) {
          total += (base * 0.20).round(); // bonus velocidad sobre base de palabras
        }
        return total;

      case GameMode.infinite:
        return (base * 0.8).round();

      case GameMode.explorer:
        int total = (base * 0.6).round();
        if (totalPossibleWords > 0 &&
            words.length / totalPossibleWords > 0.8) {
          total += 10; // bonus completar >80%
        }
        return total;

      default:
        return base;
    }
  }

  /// Puntuación del reto diario
  /// [attempt] número de intento en que se encontró la palabra (1-5), null si no encontrada
  /// [elapsedSeconds] segundos desde que empezó el reto hasta que lo completó
  ///
  /// total = base(intento) + bonus_de_tiempo.
  /// Bonus de tiempo: máximo 35, decae linealmente hasta 0 a los 300 s (5 min).
  /// Máximo absoluto = 135 (1.er intento e instante 0). Ver [_maxChallengePoints]
  /// en daily_challenge_screen.dart.
  static ({int total, int base, int timebonus}) calculateChallengeScore({
    required int? attempt,
    required int elapsedSeconds,
  }) {
    if (attempt == null || attempt < 1 || attempt > 5) {
      return (total: 0, base: 0, timebonus: 0);
    }

    const basePoints = [0, 100, 80, 60, 40, 20];
    final base = basePoints[attempt];
    // 35 puntos que bajan 7 cada 60 s → llegan a 0 exactamente a los 300 s.
    final timebonus = (base > 0)
        ? (35 - (elapsedSeconds * 7 / 60).floor()).clamp(0, 35)
        : 0;

    return (total: base + timebonus, base: base, timebonus: timebonus);
  }

  /// Puntuación de una partida multijugador
  /// [words] palabras encontradas por este jugador en la partida
  /// [won] si ganó la partida
  static Future<int> calculateMultiScore({
    required List<String> words,
    required bool won,
  }) async {
    int pts = words.fold(0, (sum, w) => sum + pointsForWord(w));
    pts += 5; // bonus participación

    if (won) {
      final streak = await _getAndIncrementWinStreak();
      if (streak >= 3) {
        pts += 40;
      } else if (streak == 2) {
        pts += 35;
      } else {
        pts += 30; // primera victoria / streak reiniciado
      }
    } else {
      await _resetWinStreak();
    }

    return pts;
  }

  /// Puntos de ranking de una partida contra un BOT del roster.
  ///
  /// Mismo cálculo que [calculateMultiScore] con dos diferencias, y las dos a
  /// propósito:
  ///   • La prima por ganar es la mitad, igual que hace `award_match_points`
  ///     (migración 038) con las partidas contra bot: el bot es relleno cuando
  ///     no hay nadie, y farmearlo no debe ser la vía rápida al ranking.
  ///   • NO toca la racha de victorias del multijugador real: la racha es
  ///     contra personas.
  static int calculateBotScore({
    required List<String> words,
    required bool won,
  }) {
    int pts = words.fold(0, (sum, w) => sum + pointsForWord(w));
    pts += 5;            // bonus participación
    if (won) pts += 15;  // media prima de victoria
    return pts;
  }

  // -------------------------------------------------------------------------
  // GESTIÓN DE STREAK DE VICTORIAS MULTIJUGADOR
  // -------------------------------------------------------------------------

  static Future<int> _getAndIncrementWinStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_keyWinStreak) ?? 0;
    final newStreak = current + 1;
    await prefs.setInt(_keyWinStreak, newStreak);
    return newStreak;
  }

  static Future<void> _resetWinStreak() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyWinStreak, 0);
  }

  static Future<int> getWinStreak() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyWinStreak) ?? 0;
  }

  // -------------------------------------------------------------------------
  // ACUMULACIÓN LOCAL DE PUNTOS PENDIENTES DE ENVÍO
  //
  // El pendiente se guarda por IDIOMA: { "es": {...}, "fr": {...} }. Cada
  // partida acumula en el bucket del idioma en que se jugó, y el sync envía
  // cada bucket bajo SU idioma (antes todo se atribuía al idioma del perfil
  // en el momento del sync, lo que falseaba las stats por idioma al cambiar
  // de idioma entre jugar y sincronizar).
  // -------------------------------------------------------------------------

  /// Añade puntos de una partida individual al acumulado del idioma jugado.
  static Future<void> addSoloScore(int pts, {required String language}) async {
    await _modifyBucket(language, (p) => p.copyWith(soloPts: p.soloPts + pts));
  }

  /// Añade puntos de reto diario al acumulado del idioma jugado.
  static Future<void> addChallengeScore({
    required int pts,
    required int attempt,
    required int timeSec,
    required String language,
  }) async {
    await _modifyBucket(language, (p) => p.copyWith(
      challengePts: pts,
      challengeAttempt: attempt,
      challengeTimeSec: timeSec,
    ));
  }

  /// Añade puntos multijugador al acumulado del idioma jugado.
  /// [lost] = el jugador terminó en ÚLTIMO lugar de la sala (penalización).
  static Future<void> addMultiScore({
    required int pts,
    required bool won,
    bool lost = false,
    required String language,
  }) async {
    await _modifyBucket(language, (p) => p.copyWith(
      multiPts: p.multiPts + pts,
      multiWins: p.multiWins + (won ? 1 : 0),
      multiLosses: p.multiLosses + (lost ? 1 : 0),
    ));
  }

  /// Devuelve el acumulado pendiente por idioma SIN filtro de fecha (para el
  /// sync del día anterior). Si encuentra el formato plano antiguo, lo migra a
  /// un único bucket bajo [legacyFallback].
  static Future<Map<String, PendingScore>> getPendingByLanguage({
    String? legacyFallback,
  }) async {
    return _readBuckets(legacyFallback: legacyFallback);
  }

  /// Devuelve la fecha en que se guardó el acumulado pendiente (puede ser de otro día)
  static Future<String?> getPendingDate() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyPendingDate);
  }

  /// Borra el acumulado local (llamar después de enviarlo al servidor)
  static Future<void> clearPendingScore() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyPending);
    await prefs.setString(_keyPendingDate, _today());
  }

  /// Pone a cero UN modo ('solo' | 'multi' | 'challenge') dentro del bucket de
  /// un idioma, tras haberlo enviado con éxito.
  ///
  /// El envío es por idioma Y por modo, porque el servidor solo acepta un modo
  /// por llamada. Con ese reparto, borrar el pendiente entero al primer acierto
  /// tiraría lo que aún no se ha enviado, y no borrar nada lo reenviaría en el
  /// siguiente intento (pagando dos veces). De ahí el borrado a este detalle.
  static Future<void> clearLanguageMode(String language, String mode) async {
    final prefs = await SharedPreferences.getInstance();
    final buckets = await _readBuckets();
    final cur = buckets[language];
    if (cur == null) return;

    late final PendingScore next;
    if (mode == 'solo') {
      next = cur.copyWith(soloPts: 0);
    } else if (mode == 'multi') {
      next = cur.copyWith(multiPts: 0, multiWins: 0, multiLosses: 0);
    } else {
      // challenge: se reconstruye para poder dejar los campos opcionales a null
      next = PendingScore(
        soloPts: cur.soloPts,
        multiPts: cur.multiPts,
        multiWins: cur.multiWins,
        multiLosses: cur.multiLosses,
      );
    }

    if (next.isEmpty) {
      buckets.remove(language);
    } else {
      buckets[language] = next;
    }

    if (buckets.isEmpty) {
      await prefs.remove(_keyPending);
      await prefs.setString(_keyPendingDate, _today());
      return;
    }
    final encoded = buckets.map((k, v) => MapEntry(k, v.toJson()));
    await prefs.setString(_keyPending, jsonEncode(encoded));
  }

  // -------------------------------------------------------------------------
  // PRIVADOS
  // -------------------------------------------------------------------------

  static String _today() =>
      DateTime.now().toIso8601String().substring(0, 10);

  /// Lee el mapa { idioma: PendingScore } de SharedPreferences. Acepta el
  /// formato antiguo plano ({ "solo_pts": ... }) y lo migra a un bucket bajo
  /// [legacyFallback] (o "es") para no perder puntos al actualizar la app.
  static Future<Map<String, PendingScore>> _readBuckets({
    String? legacyFallback,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_keyPending);
    if (json == null) return {};
    try {
      final decoded = jsonDecode(json);
      if (decoded is Map<String, dynamic>) {
        final isLegacyFlat = decoded.containsKey('solo_pts') ||
            decoded.containsKey('multi_pts') ||
            decoded.containsKey('challenge_pts');
        if (isLegacyFlat) {
          return {(legacyFallback ?? 'es'): PendingScore.fromJson(decoded)};
        }
        return decoded.map((k, v) =>
            MapEntry(k, PendingScore.fromJson(v as Map<String, dynamic>)));
      }
    } catch (_) {}
    return {};
  }

  static Future<void> _modifyBucket(
    String language,
    PendingScore Function(PendingScore) transform,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final today = _today();

    // Al cambiar de día NO se tira lo pendiente: si el envío de ayer falló (sin
    // red), vaciarlo aquí borraba esos puntos para siempre. Se conservan los
    // buckets y su fecha original; el envío los subirá bajo esa fecha, que es
    // justo cuando se jugaron. Solo se reinicia la fecha cuando no queda nada
    // pendiente que arrastrar.
    final savedDate = prefs.getString(_keyPendingDate);
    var buckets = await _readBuckets(legacyFallback: language);
    final hasPending = buckets.values.any((p) => !p.isEmpty);
    if (savedDate != today && !hasPending) {
      buckets = {};
      await prefs.setString(_keyPendingDate, today);
    }

    final current = buckets[language] ?? PendingScore.empty;
    buckets[language] = transform(current);

    final encoded = buckets.map((k, v) => MapEntry(k, v.toJson()));
    await prefs.setString(_keyPending, jsonEncode(encoded));
    debugPrint('📊 ScoreService: pendiente[$language] → ${buckets[language]!.toJson()}');
  }
}
