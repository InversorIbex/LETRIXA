// services/season_badge_service.dart
// Lee las insignias de fin de temporada del jugador desde la edge function
// `get-my-badges` (que consulta `league_history`). Las insignias se otorgan al
// cerrar cada temporada (3 meses) a los mejores de cada idioma.
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Una insignia de temporada conseguida por el jugador.
class SeasonBadge {
  final int seasonId;
  final String seasonName;
  final DateTime? seasonEndsAt;
  final int finalLeague; // 1-6
  final int? finalRank; // posición final en su idioma
  final String badge; // 'gold' | 'silver' | 'bronze'
  final int seasonScore;

  const SeasonBadge({
    required this.seasonId,
    required this.seasonName,
    required this.seasonEndsAt,
    required this.finalLeague,
    required this.finalRank,
    required this.badge,
    required this.seasonScore,
  });

  /// Emoji de medalla según el badge.
  String get medalEmoji {
    switch (badge) {
      case 'gold':
        return '🥇';
      case 'silver':
        return '🥈';
      case 'bronze':
        return '🥉';
      default:
        return '🏅';
    }
  }

  Map<String, dynamic> toJson() => {
        'season_id': seasonId,
        'season_name': seasonName,
        'season_ends_at': seasonEndsAt?.toIso8601String(),
        'final_league': finalLeague,
        'final_rank': finalRank,
        'badge': badge,
        'season_score': seasonScore,
      };

  factory SeasonBadge.fromJson(Map<String, dynamic> j) => SeasonBadge(
        seasonId: _toInt(j['season_id']),
        seasonName: j['season_name'] as String? ?? 'Temporada',
        seasonEndsAt: j['season_ends_at'] != null
            ? DateTime.tryParse(j['season_ends_at'].toString())
            : null,
        finalLeague: _toInt(j['final_league'], fallback: 1),
        finalRank: j['final_rank'] == null ? null : _toInt(j['final_rank']),
        badge: j['badge'] as String? ?? 'bronze',
        seasonScore: _toInt(j['season_score']),
      );

  static int _toInt(dynamic v, {int fallback = 0}) {
    if (v == null) return fallback;
    if (v is int) return v;
    if (v is double) return v.toInt();
    return int.tryParse(v.toString()) ?? fallback;
  }
}

/// Insignia del RETO DIARIO (migración 045). Es una competición aparte de la
/// del ranking global: se acumulan los puntos del reto durante la temporada y
/// solo el PODIO de cada idioma se lleva medalla.
class ChallengeBadge {
  final int seasonId;
  final String seasonName;
  final DateTime? seasonEndsAt;
  final String language;   // idioma en el que se consiguió
  final int? finalRank;    // 1, 2 o 3
  final String badge;      // 'gold' | 'silver' | 'bronze'
  final int totalPts;      // puntos del reto acumulados en la temporada
  final int daysPlayed;    // retos completados
  final int bestPts;       // mejor reto de la temporada
  final int perfectDays;   // acertados al primer intento

  const ChallengeBadge({
    required this.seasonId,
    required this.seasonName,
    required this.seasonEndsAt,
    required this.language,
    required this.finalRank,
    required this.badge,
    required this.totalPts,
    required this.daysPlayed,
    required this.bestPts,
    required this.perfectDays,
  });

  String get medalEmoji {
    switch (badge) {
      case 'gold':
        return '🥇';
      case 'silver':
        return '🥈';
      case 'bronze':
        return '🥉';
      default:
        return '🏅';
    }
  }

  Map<String, dynamic> toJson() => {
        'season_id': seasonId,
        'season_name': seasonName,
        'season_ends_at': seasonEndsAt?.toIso8601String(),
        'language': language,
        'final_rank': finalRank,
        'badge': badge,
        'season_score': totalPts,
        'days_played': daysPlayed,
        'best_pts': bestPts,
        'perfect_days': perfectDays,
      };

  factory ChallengeBadge.fromJson(Map<String, dynamic> j) => ChallengeBadge(
        seasonId: SeasonBadge._toInt(j['season_id']),
        seasonName: j['season_name'] as String? ?? 'Temporada',
        seasonEndsAt: j['season_ends_at'] != null
            ? DateTime.tryParse(j['season_ends_at'].toString())
            : null,
        language: j['language'] as String? ?? '',
        finalRank:
            j['final_rank'] == null ? null : SeasonBadge._toInt(j['final_rank']),
        badge: j['badge'] as String? ?? 'bronze',
        totalPts: SeasonBadge._toInt(j['season_score']),
        daysPlayed: SeasonBadge._toInt(j['days_played']),
        bestPts: SeasonBadge._toInt(j['best_pts']),
        perfectDays: SeasonBadge._toInt(j['perfect_days']),
      );
}

/// Las dos competiciones que reparten insignias al cerrar temporada.
class MyBadges {
  final List<SeasonBadge> league;
  final List<ChallengeBadge> challenge;

  const MyBadges({this.league = const [], this.challenge = const []});

  bool get isEmpty => league.isEmpty && challenge.isEmpty;
}

class SeasonBadgeService {
  static final _supabase = Supabase.instance.client;
  static const _cacheKey = 'season_badges_cache';
  static const _challengeCacheKey = 'challenge_badges_cache';

  /// Descarga las insignias del jugador (ranking global + reto diario).
  /// Devuelve listas vacías si no hay ninguna, o la caché local si falla la red.
  static Future<MyBadges> fetchMyBadges(String playerId) async {
    if (playerId.isEmpty) return _readCache();
    try {
      final response = await _supabase.functions.invoke(
        'get-my-badges',
        method: HttpMethod.get,
        queryParameters: {'player_id': playerId},
      );

      if (response.status != 200) {
        debugPrint('get-my-badges HTTP ${response.status}');
        return _readCache();
      }

      final data = response.data as Map<String, dynamic>;
      final badges = ((data['badges'] as List?) ?? [])
          .map((e) => SeasonBadge.fromJson(e as Map<String, dynamic>))
          .toList();
      // `challenge_badges` no existe en la versión antigua de la función: si
      // falta, simplemente no hay insignias de reto todavía.
      final challenge = ((data['challenge_badges'] as List?) ?? [])
          .map((e) => ChallengeBadge.fromJson(e as Map<String, dynamic>))
          .toList();

      final result = MyBadges(league: badges, challenge: challenge);
      await _writeCache(result);
      return result;
    } catch (e) {
      debugPrint('SeasonBadgeService.fetchMyBadges error: $e');
      return _readCache();
    }
  }

  static Future<MyBadges> _readCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(_cacheKey) ?? [];
      final rawCh = prefs.getStringList(_challengeCacheKey) ?? [];
      return MyBadges(
        league: raw
            .map((s) =>
                SeasonBadge.fromJson(jsonDecode(s) as Map<String, dynamic>))
            .toList(),
        challenge: rawCh
            .map((s) =>
                ChallengeBadge.fromJson(jsonDecode(s) as Map<String, dynamic>))
            .toList(),
      );
    } catch (_) {
      return const MyBadges();
    }
  }

  static Future<void> _writeCache(MyBadges badges) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
          _cacheKey, badges.league.map((b) => jsonEncode(b.toJson())).toList());
      await prefs.setStringList(_challengeCacheKey,
          badges.challenge.map((b) => jsonEncode(b.toJson())).toList());
    } catch (_) {
      // best-effort
    }
  }
}
