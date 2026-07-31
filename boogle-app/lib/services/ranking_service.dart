// services/ranking_service.dart
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ── Modelos ──────────────────────────────────────────────────────────────────

class RankingEntry {
  final int rank;
  final String displayName;

  /// 1..11 (ver `elo_to_league`, migración 036).
  final int leagueLevel;

  /// Qué mide `score` depende del ranking, y son cosas distintas a propósito:
  ///   • global → PUNTOS de temporada (cuánto has jugado y cómo te ha ido)
  ///   • liga   → ELO (cómo de bueno eres ahora; sube y baja)
  ///   • reto   → puntos del reto diario ACUMULADOS en la temporada
  final int score;

  final int? challengeAttempt; // solo ranking del reto

  /// Retos completados en la temporada (solo ranking del reto).
  final int? daysPlayed;

  const RankingEntry({
    required this.rank,
    required this.displayName,
    required this.leagueLevel,
    required this.score,
    this.challengeAttempt,
    this.daysPlayed,
  });

  factory RankingEntry.fromGlobal(Map<String, dynamic> j) => RankingEntry(
    rank:         _toInt(j['rank_in_language']),
    displayName:  j['display_name'] as String? ?? '???',
    leagueLevel:  _toInt(j['current_league'], fallback: 1),
    score:        _toInt(j['season_score']),
  );

  factory RankingEntry.fromDaily(Map<String, dynamic> j) => RankingEntry(
    rank:              _toInt(j['rank_today']),
    displayName:       j['display_name'] as String? ?? '???',
    leagueLevel:       _toInt(j['current_league'], fallback: 1),
    score:             _toInt(j['challenge_pts']),
    challengeAttempt:  j['challenge_attempt'] == null
        ? null
        : _toInt(j['challenge_attempt']),
    daysPlayed:        j['days_played'] == null
        ? null
        : _toInt(j['days_played']),
  );

  factory RankingEntry.fromLeague(Map<String, dynamic> j, int pos) => RankingEntry(
    rank:        pos,
    displayName: j['display_name'] as String? ?? '???',
    leagueLevel: _toInt(j['current_league'], fallback: 1),
    score:       _toInt(j['elo'], fallback: 1000),
  );

  static int _toInt(dynamic v, {int fallback = 0}) {
    if (v == null) return fallback;
    if (v is int) return v;
    if (v is double) return v.toInt();
    return int.tryParse(v.toString()) ?? fallback;
  }
}

class ActiveSeason {
  final int id;
  final String name;
  final DateTime startsAt;
  final DateTime endsAt;

  const ActiveSeason({
    required this.id,
    required this.name,
    required this.startsAt,
    required this.endsAt,
  });

  /// Días que faltan para `ends_at` (negativo si ya pasó).
  int get daysRemaining {
    final today = DateTime.now();
    final t = DateTime(today.year, today.month, today.day);
    return endsAt.difference(t).inDays;
  }
}

class MyRankData {
  final int? rank;
  final int score;
  final int leagueLevel;
  final int? challengeAttempt;

  /// ELO del jugador (fuente de verdad del nivel). Se prefiere a `leagueLevel`
  /// (que viene de `current_league` en BD y puede quedar desincronizado).
  final int? elo;

  // ── Solo ranking del reto diario ──────────────────────────────────────────
  /// Retos completados en la temporada.
  final int? daysPlayed;
  /// Mejor reto de la temporada (puntos).
  final int? bestPts;
  /// Retos acertados al primer intento.
  final int? perfectDays;

  const MyRankData({
    this.rank,
    required this.score,
    required this.leagueLevel,
    this.challengeAttempt,
    this.elo,
    this.daysPlayed,
    this.bestPts,
    this.perfectDays,
  });
}

class RankingResult {
  final List<RankingEntry> entries;
  final MyRankData? myRank;
  final int? myLeague;
  final int? myLeaguePosition;

  const RankingResult({
    required this.entries,
    this.myRank,
    this.myLeague,
    this.myLeaguePosition,
  });
}

// ── Servicio ─────────────────────────────────────────────────────────────────

class RankingService {
  static final _supabase = Supabase.instance.client;

  /// Número de ligas (1..11). Son tramos de ELO desde la migración 036: antes
  /// eran 6 y salían de los puntos de temporada, que medían cuánto juegas y no
  /// cómo. Se ampliaron por arriba porque un jugador bueno tocaba techo y se
  /// quedaba sin nada que perseguir.
  ///
  /// El nombre de cada liga se traduce con la clave `leagueTier<N>`.
  static const leagueCount = 11;

  /// Nivel de salida: ELO 1000 = Bronce (tier 3). Un jugador nuevo que aún no
  /// aparece en el ranking (0 partidas) debe mostrarse aquí, NO en Iniciado (1).
  static const int startingLeague = 3;

  static String leagueKey(int level) =>
      'leagueTier${level.clamp(1, leagueCount)}';

  /// Nivel (1..11) que corresponde a un ELO dado. Mismos umbrales que
  /// `elo_to_league` (migración 036). Útil como respaldo cuando no tenemos la
  /// liga ya calculada por el servidor.
  static int leagueFromElo(int elo) {
    for (var i = leagueCount; i >= 1; i--) {
      if (elo >= leagueThresholds[i]) return i;
    }
    return 1;
  }

  /// Emoji de cada liga (índice 0 no usado).
  static const leagueEmojis = [
    '',
    '🌱', // 1  Iniciado
    '🪨', // 2  Aprendiz
    '🥉', // 3  Bronce
    '⚪', // 4  Plata
    '🥇', // 5  Oro
    '🔷', // 6  Zafiro
    '❤️', // 7  Rubí
    '💎', // 8  Diamante
    '👑', // 9  Maestro
    '🏛️', // 10 Gran Maestro
    '🔥', // 11 Leyenda
  ];

  /// ELO mínimo de cada liga (índice 0 no usado).
  /// Coincide con `elo_to_league` (migración 036).
  static const leagueThresholds = [
    0,
    0,     // 1  Iniciado
    900,   // 2  Aprendiz
    1000,  // 3  Bronce
    1150,  // 4  Plata
    1300,  // 5  Oro
    1500,  // 6  Zafiro
    1800,  // 7  Rubí
    2200,  // 8  Diamante
    2700,  // 9  Maestro
    3500,  // 10 Gran Maestro
    5000,  // 11 Leyenda
  ];

  /// Colores ARGB de cada liga (índice 0 no usado)
  static const leagueColors = [
    0xFF888780,
    0xFF9CA3AF,  // 1  Iniciado     (gris)
    0xFFE27B5C,  // 2  Aprendiz     (coral)
    0xFFEF9F27,  // 3  Bronce       (ámbar)
    0xFFB4B2A9,  // 4  Plata        (gris claro)
    0xFFFFD700,  // 5  Oro          (oro)
    0xFF378ADD,  // 6  Zafiro       (azul)
    0xFFE0245E,  // 7  Rubí         (rojo)
    0xFF22D3EE,  // 8  Diamante     (cian)
    0xFF7F77DD,  // 9  Maestro      (púrpura)
    0xFFA855F7,  // 10 Gran Maestro (violeta)
    0xFFFF7A00,  // 11 Leyenda      (naranja fuego)
  ];

  static Future<RankingResult?> fetchGlobal({
    required String language,
    String? playerId,
    int limit = 50,
  }) => _fetch(type: 'global', language: language, playerId: playerId, limit: limit);

  /// Devuelve la temporada activa (`seasons` table). Null si no hay.
  static Future<ActiveSeason?> fetchActiveSeason() async {
    try {
      final row = await _supabase
          .from('seasons')
          .select('id, name, started_at, ends_at')
          .eq('is_active', true)
          .maybeSingle();
      if (row == null) return null;
      return ActiveSeason(
        id:        (row['id'] as num).toInt(),
        name:      row['name'] as String? ?? '',
        startsAt:  DateTime.parse(row['started_at'] as String),
        endsAt:    DateTime.parse(row['ends_at'] as String),
      );
    } catch (e) {
      debugPrint('RankingService.fetchActiveSeason error: $e');
      return null;
    }
  }

  /// Ranking del RETO DIARIO acumulado durante la temporada (migración 045).
  /// Antes era una ventana móvil de 7 días: la puntuación bajaba sola al salir
  /// días de la ventana aunque siguieras jugando. Se conserva `type=daily` en
  /// la Edge Function para no romper las versiones ya publicadas.
  static Future<RankingResult?> fetchDaily({
    required String language,
    String? playerId,
    int limit = 50,
  }) => _fetch(type: 'daily', language: language, playerId: playerId, limit: limit);

  static Future<RankingResult?> fetchLeague({
    required String playerId,
    required String language,
    int limit = 50,
  }) => _fetch(type: 'league', language: language, playerId: playerId, limit: limit);

  static Future<RankingResult?> _fetch({
    required String type,
    required String language,
    String? playerId,
    int limit = 50,
  }) async {
    try {
      final params = <String, String>{
        'type': type,
        'lang': language,
        'limit': limit.toString(),
        if (playerId != null && playerId.isNotEmpty) 'player_id': playerId,
      };

      final response = await _supabase.functions.invoke(
        'get-rankings',
        method: HttpMethod.get,
        queryParameters: params,
      );

      if (response.status != 200) {
        debugPrint('get-rankings HTTP ${response.status}');
        return null;
      }

      final data = response.data as Map<String, dynamic>;
      final rawEntries = (data['entries'] as List?) ?? [];

      List<RankingEntry> entries;
      if (type == 'global') {
        entries = rawEntries
            .map((e) => RankingEntry.fromGlobal(e as Map<String, dynamic>))
            .toList();
      } else if (type == 'daily') {
        entries = rawEntries
            .map((e) => RankingEntry.fromDaily(e as Map<String, dynamic>))
            .toList();
      } else {
        entries = rawEntries
            .asMap()
            .entries
            .map((e) => RankingEntry.fromLeague(
                  e.value as Map<String, dynamic>, e.key + 1))
            .toList();
      }

      MyRankData? myRank;
      final mr = data['my_rank'] as Map<String, dynamic>?;
      if (mr != null) {
        myRank = MyRankData(
          rank: mr['rank_in_language'] as int? ?? mr['rank_today'] as int?,
          // Cada ranking mide una cosa distinta (ver RankingEntry.score).
          score: type == 'league'
              ? (mr['elo'] as int? ?? 1000)
              : (mr['challenge_pts'] as int? ?? mr['season_score'] as int? ?? 0),
          leagueLevel: mr['current_league'] as int? ?? 1,
          challengeAttempt: mr['challenge_attempt'] as int?,
          elo: mr['elo'] as int?,
          daysPlayed: mr['days_played'] as int?,
          bestPts: mr['best_pts'] as int?,
          perfectDays: mr['perfect_days'] as int?,
        );
      }

      return RankingResult(
        entries: entries,
        myRank: myRank,
        myLeague: data['my_league'] as int?,
        myLeaguePosition: data['my_position'] as int?,
      );
    } on FunctionException catch (e) {
      // 404 en league = jugador no registrado → resultado vacío (no error)
      if (type == 'league' && e.status == 404) {
        debugPrint('RankingService: jugador no encontrado en league (player_id=$playerId)');
        return const RankingResult(entries: []);
      }
      debugPrint('RankingService._fetch FunctionException: $e');
      return null;
    } catch (e) {
      debugPrint('RankingService._fetch error: $e');
      return null;
    }
  }
}
