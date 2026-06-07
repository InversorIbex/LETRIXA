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

class SeasonBadgeService {
  static final _supabase = Supabase.instance.client;
  static const _cacheKey = 'season_badges_cache';

  /// Descarga las insignias del jugador. Devuelve lista vacía si no hay
  /// ninguna o si falla la red (cae a la caché local si existe).
  static Future<List<SeasonBadge>> fetchMyBadges(String playerId) async {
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
      final raw = (data['badges'] as List?) ?? [];
      final badges = raw
          .map((e) => SeasonBadge.fromJson(e as Map<String, dynamic>))
          .toList();

      await _writeCache(badges);
      return badges;
    } catch (e) {
      debugPrint('SeasonBadgeService.fetchMyBadges error: $e');
      return _readCache();
    }
  }

  static Future<List<SeasonBadge>> _readCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(_cacheKey);
      if (raw == null) return [];
      return raw
          .map((s) =>
              SeasonBadge.fromJson(jsonDecode(s) as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> _writeCache(List<SeasonBadge> badges) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = badges.map((b) => jsonEncode(b.toJson())).toList();
      await prefs.setStringList(_cacheKey, list);
    } catch (_) {
      // best-effort
    }
  }
}
