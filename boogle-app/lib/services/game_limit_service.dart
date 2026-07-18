// services/game_limit_service.dart
// Controla el límite de partidas multijugador/día para usuarios FREE.
// Los usuarios PREMIUM tienen partidas ILIMITADAS (gancho de venta: el 1 vs 1
// sin tope es una de las razones para pasarse a premium).

import 'dart:async' show unawaited;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Excepción lanzada cuando un usuario FREE alcanza el límite diario.
class GameLimitExceededException implements Exception {
  const GameLimitExceededException();
  @override
  String toString() => 'GameLimitExceededException: límite diario de partidas alcanzado';
}

class GameLimitService {
  static const int freeLimit = 15;
  static const String _localCountKey = 'multiplayer_count_';
  static const String _localDateKey = 'multiplayer_date';

  // ============================================================================
  // API PÚBLICA
  // ============================================================================

  /// Devuelve true si el usuario puede crear una nueva partida hoy.
  static Future<bool> canCreateGame(String playerId, bool isPremium) async {
    if (isPremium) return true;
    final count = await _getTodayCount(playerId);
    return count < freeLimit;
  }

  /// Devuelve {used, limit, remaining} para mostrar en la UI.
  static Future<Map<String, int>> getTodayStatus(
      String playerId, bool isPremium) async {
    if (isPremium) {
      return {'used': 0, 'limit': 999, 'remaining': 999};
    }
    final count = await _getTodayCount(playerId);
    return {
      'used': count,
      'limit': freeLimit,
      'remaining': (freeLimit - count).clamp(0, freeLimit),
    };
  }

  /// Incrementa el contador al crear una sala con éxito.
  /// Actualiza local (inmediato) y remoto (fire-and-forget).
  static Future<void> incrementCount(String playerId, bool isPremium) async {
    if (isPremium) return;
    await _incrementLocal(playerId);
    unawaited(_incrementRemote(playerId));
  }

  // ============================================================================
  // PRIVADOS
  // ============================================================================

  static Future<int> _getTodayCount(String playerId) async {
    // Intentar desde Supabase (fuente de verdad en red)
    try {
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final response = await Supabase.instance.client
          .from('daily_game_counts')
          .select('count')
          .eq('player_id', playerId)
          .eq('game_date', today)
          .maybeSingle();

      if (response != null) {
        return response['count'] as int;
      }
    } catch (e) {
      debugPrint('GameLimitService: fallback a contador local: $e');
    }

    // Fallback: SharedPreferences (sin red)
    return await _getLocalCount(playerId);
  }

  static Future<int> _getLocalCount(String playerId) async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final savedDate = prefs.getString(_localDateKey);

    if (savedDate != today) {
      // Nuevo día: resetear contador
      await prefs.setString(_localDateKey, today);
      await prefs.setInt('$_localCountKey$playerId', 0);
      return 0;
    }

    return prefs.getInt('$_localCountKey$playerId') ?? 0;
  }

  static Future<void> _incrementLocal(String playerId) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await _getLocalCount(playerId);
    await prefs.setInt('$_localCountKey$playerId', current + 1);
  }

  static Future<void> _incrementRemote(String playerId) async {
    try {
      final today = DateTime.now().toIso8601String().substring(0, 10);
      await Supabase.instance.client.rpc('increment_game_count', params: {
        'p_player_id': playerId,
        'p_date': today,
      });
    } catch (e) {
      debugPrint('GameLimitService: fallo incremento remoto (ignorado): $e');
    }
  }
}
