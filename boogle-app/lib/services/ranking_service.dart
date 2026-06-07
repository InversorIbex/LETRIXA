// services/ranking_service.dart
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ── Modelos ──────────────────────────────────────────────────────────────────

class RankingEntry {
  final int rank;
  final String displayName;
  final int leagueLevel;       // 1-6
  final int score;
  final int? challengeAttempt; // solo ranking diario

  const RankingEntry({
    required this.rank,
    required this.displayName,
    required this.leagueLevel,
    required this.score,
    this.challengeAttempt,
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
  );

  factory RankingEntry.fromLeague(Map<String, dynamic> j, int pos) => RankingEntry(
    rank:        pos,
    displayName: j['display_name'] as String? ?? '???',
    leagueLevel: _toInt(j['current_league'], fallback: 1),
    score:       _toInt(j['season_score']),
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

  const MyRankData({
    this.rank,
    required this.score,
    required this.leagueLevel,
    this.challengeAttempt,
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

  /// Nombres de las 6 ligas (índice 0 no usado)
  static const leagueNames = [
    '',
    'Arcilla',
    'Bronce',
    'Plata',
    'Oro',
    'Zafiro',
    'Maestro LETRIXA',
  ];

  /// Puntos mínimos de temporada para cada liga (índice 0 no usado).
  /// Coincide con `get_league_for_score` (migración 013).
  static const leagueThresholds = [
    0,
    0,      // 1 Arcilla
    800,    // 2 Bronce
    3000,   // 3 Plata
    8000,   // 4 Oro
    20000,  // 5 Zafiro
    50000,  // 6 Maestro
  ];

  /// Colores ARGB de cada liga (índice 0 no usado)
  static const leagueColors = [
    0xFF888780,
    0xFFE27B5C,  // 1 Arcilla  (coral)
    0xFFEF9F27,  // 2 Bronce   (amber)
    0xFFB4B2A9,  // 3 Plata    (gray)
    0xFFFFD700,  // 4 Oro      (gold)
    0xFF378ADD,  // 5 Zafiro   (blue)
    0xFF7F77DD,  // 6 Maestro  (purple)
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
          score: mr['season_score'] as int? ?? mr['challenge_pts'] as int? ?? 0,
          leagueLevel: mr['current_league'] as int? ?? 1,
          challengeAttempt: mr['challenge_attempt'] as int?,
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
