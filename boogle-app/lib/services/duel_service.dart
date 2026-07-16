// services/duel_service.dart — Cliente del Modo Duelo.
//
// Envuelve las Edge Functions del duelo. Todas reciben el `player_id` actual
// (UUID de Supabase, persistido en SharedPreferences) y se invocan vía
// `Supabase.instance.client.functions.invoke(...)`.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/duel.dart';
import '../models/game_room.dart';
import 'player_registration_service.dart';

/// Error tipado del flujo de duelo. `code` puede ser uno de los errores
/// esperados (`expired`, `full`, `already_played`) o un error genérico
/// (`network`, `not_found`, `server`, `unknown`).
///
/// `extra` lleva campos adicionales que la Edge Function devuelva junto al
/// error — p.ej. en `full` viene `creatorUsername` y `language` para poder
/// ofrecer "retar de vuelta" en la UI.
class DuelException implements Exception {
  final String code;
  final String? detail;
  final Map<String, dynamic>? extra;
  DuelException(this.code, [this.detail, this.extra]);

  bool get isExpired => code == 'expired';
  bool get isFull => code == 'full';
  bool get isAlreadyPlayed => code == 'already_played';

  @override
  String toString() => 'DuelException($code${detail != null ? ': $detail' : ''})';
}

/// Resultado de aceptar un duelo: el tablero a jugar + el objetivo del creador.
///
/// `legacyBoardWords` solo viene poblado para duelos creados antes del cambio
/// 2026-05-23. En duelos nuevos llega vacío y el cliente valida con su dict
/// local (`DictionaryService.isValidWord`).
class DuelAcceptResult {
  final String duelId;
  final GameLanguage language;
  final List<List<String>> boardLetters;
  final Map<String, int> legacyBoardWords;
  final int timeLimitSeconds;
  final int creatorScore;
  final String creatorUsername;
  final bool isCreator;

  const DuelAcceptResult({
    required this.duelId,
    required this.language,
    required this.boardLetters,
    required this.legacyBoardWords,
    required this.timeLimitSeconds,
    required this.creatorScore,
    required this.creatorUsername,
    required this.isCreator,
  });

  /// `true` si este duelo viene del flujo viejo (lleva el mapa precomputado).
  bool get isLegacy => legacyBoardWords.isNotEmpty;
}

/// Resultado de enviar la puntuación de un duelo.
class DuelSubmitResult {
  /// `true` si el duelo quedó resuelto (todos los participantes terminaron).
  final bool resolved;
  final DuelResult? result;
  final String? opponentUsername;
  final int? yourScore;
  final int? opponentScore;
  final Map<String, int> opponentWords;
  final int headToHeadWins;
  final int headToHeadLosses;

  /// ELO del jugador tras el duelo y variación aplicada (Liga).
  /// [eloDelta] es 0 si la partida no puntuó (tope diario o demasiados duelos
  /// hoy contra el mismo rival — ver `elo_is_eligible` en la migración 032).
  final int? elo;
  final int eloDelta;

  const DuelSubmitResult({
    required this.resolved,
    this.result,
    this.opponentUsername,
    this.yourScore,
    this.opponentScore,
    this.opponentWords = const {},
    this.headToHeadWins = 0,
    this.headToHeadLosses = 0,
    this.elo,
    this.eloDelta = 0,
  });
}

/// Estadísticas agregadas de duelo del jugador (de public_players).
class DuelStats {
  final int duelWins;
  final int duelLosses;
  final int duelDraws;
  final int duelWinStreak;
  final int duelBestStreak;
  final int duelsCreated;

  const DuelStats({
    this.duelWins = 0,
    this.duelLosses = 0,
    this.duelDraws = 0,
    this.duelWinStreak = 0,
    this.duelBestStreak = 0,
    this.duelsCreated = 0,
  });

  /// Duelos completados (jugados hasta el final).
  int get duelsPlayed => duelWins + duelLosses + duelDraws;

  /// % de victorias sobre el total de duelos jugados (0..100).
  double get winRate {
    if (duelsPlayed == 0) return 0;
    return (duelWins / duelsPlayed) * 100;
  }

  factory DuelStats.fromJson(Map<String, dynamic> json) => DuelStats(
        duelWins: (json['duelWins'] as num?)?.toInt() ?? 0,
        duelLosses: (json['duelLosses'] as num?)?.toInt() ?? 0,
        duelDraws: (json['duelDraws'] as num?)?.toInt() ?? 0,
        duelWinStreak: (json['duelWinStreak'] as num?)?.toInt() ?? 0,
        duelBestStreak: (json['duelBestStreak'] as num?)?.toInt() ?? 0,
        duelsCreated: (json['duelsCreated'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'duelWins': duelWins,
        'duelLosses': duelLosses,
        'duelDraws': duelDraws,
        'duelWinStreak': duelWinStreak,
        'duelBestStreak': duelBestStreak,
        'duelsCreated': duelsCreated,
      };
}

/// Las tres listas de la bandeja de duelos + las stats del jugador.
typedef MyDuels = ({
  List<Duel> received,
  List<Duel> sent,
  List<Duel> history,
  DuelStats stats,
});

class DuelService {
  static SupabaseClient get _client => Supabase.instance.client;

  // Clave de SharedPreferences para cachear las stats de duelo del jugador.
  // Se rellena automáticamente en cada `getMyDuels()` y se lee desde Perfil
  // y Logros sin tener que repetir la llamada de red.
  static const _kCachedStatsKey = 'duel_stats_cache';

  /// Stats cacheadas localmente (última respuesta de get-my-duels).
  /// Devuelve [DuelStats()] vacío si no hay cache aún.
  static Future<DuelStats> getCachedStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kCachedStatsKey);
      if (raw == null || raw.isEmpty) return const DuelStats();
      final json = jsonDecode(raw);
      if (json is! Map) return const DuelStats();
      return DuelStats.fromJson(Map<String, dynamic>.from(json));
    } catch (_) {
      return const DuelStats();
    }
  }

  static Future<void> _saveCachedStats(DuelStats stats) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kCachedStatsKey, jsonEncode(stats.toJson()));
    } catch (_) {
      // No bloqueante: el caché es best-effort.
    }
  }

  // ── Identidad del jugador ──────────────────────────────────────────────
  /// `player_id` actual desde SharedPreferences (mismo que AuthProvider).
  static Future<String?> _currentPlayerId() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('player_id');
    if (id != null && id.isNotEmpty) return id;
    final device = prefs.getString('player_device_id');
    return (device != null && device.isNotEmpty) ? device : null;
  }

  static Future<String> _currentUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('player_display_name') ??
        prefs.getString('player_name') ??
        'Player';
  }

  /// Invoca una Edge Function y devuelve el cuerpo JSON decodificado.
  /// Lanza [DuelException] con un código tipado ante errores.
  static Future<Map<String, dynamic>> _invoke(
    String fn,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _client.functions.invoke(fn, body: body);
      final data = response.data;

      if (response.status != 200) {
        final code = (data is Map && data['error'] is String)
            ? data['error'] as String
            : 'server';
        throw DuelException(code, 'HTTP ${response.status}');
      }
      if (data is! Map) {
        throw DuelException('unknown', 'respuesta inesperada');
      }
      final map = Map<String, dynamic>.from(data);

      // Errores de negocio devueltos con HTTP 200 (expired/full/already_played).
      final err = map['error'];
      if (err is String) {
        final extra = Map<String, dynamic>.from(map)..remove('error');
        throw DuelException(err, null, extra.isEmpty ? null : extra);
      }
      return map;
    } on DuelException {
      rethrow;
    } catch (e) {
      debugPrint('DuelService._invoke($fn) error: $e');
      throw DuelException('network', e.toString());
    }
  }

  // ── 1. Crear duelo ──────────────────────────────────────────────────────
  static Future<({String duelId, String shareUrl})> createDuel({
    required GameLanguage language,
    required List<List<String>> boardLetters,
    required int timeLimitSeconds,
    required int creatorScore,
    required Map<String, int> creatorWords,
    String? rematchOf,
  }) async {
    final playerId = await _currentPlayerId();
    if (playerId == null) throw DuelException('no_player');
    final username = await _currentUsername();

    final map = await _invoke('create-duel', {
      'creatorId': playerId,
      'creatorUsername': username,
      'language': language.localeCode,
      'boardLetters': boardLetters,
      'timeLimitSeconds': timeLimitSeconds,
      'creatorScore': creatorScore,
      'creatorWords': creatorWords,
      if (rematchOf != null) 'rematchOf': rematchOf,
    });

    return (
      duelId: map['duelId'] as String,
      shareUrl: map['shareUrl'] as String,
    );
  }

  // ── 2. Aceptar duelo ────────────────────────────────────────────────────
  static Future<DuelAcceptResult> acceptDuel(String duelId) async {
    final playerId = await _currentPlayerId();
    if (playerId == null) throw DuelException('no_player');
    final username = await _currentUsername();

    final map = await _invoke('accept-duel', {
      'duelId': duelId,
      'playerId': playerId,
      'username': username,
    });

    final duel = Map<String, dynamic>.from(map['duel'] as Map);
    return DuelAcceptResult(
      duelId: duel['id'] as String,
      language: gameLanguageFromCode((duel['language'] as String?) ?? 'en_GB'),
      boardLetters: Duel.parseBoard(duel['boardLetters']),
      // Solo viene poblado en duelos antiguos. Los nuevos llegan null/vacío
      // y el cliente valida con DictionaryService local.
      legacyBoardWords: Duel.parseWords(duel['boardWords']),
      timeLimitSeconds: (duel['timeLimitSeconds'] as num?)?.toInt() ?? 90,
      creatorScore: (map['creatorScore'] as num?)?.toInt() ?? 0,
      creatorUsername: (map['creatorUsername'] as String?) ?? '—',
      isCreator: map['isCreator'] as bool? ?? false,
    );
  }

  // ── 3. Enviar puntuación ────────────────────────────────────────────────
  static Future<DuelSubmitResult> submitScore({
    required String duelId,
    required int score,
    required Map<String, int> wordsFound,
  }) async {
    final playerId = await _currentPlayerId();
    if (playerId == null) throw DuelException('no_player');
    // El duelo mueve ELO: el servidor exige probar posesión de la cuenta free
    // (mismo control que el reto diario).
    final deviceId = await PlayerRegistrationService.getDeviceId();

    final map = await _invoke('submit-duel-score', {
      'duelId': duelId,
      'playerId': playerId,
      'deviceId': deviceId,
      'score': score,
      'wordsFound': wordsFound,
    });

    final opponent = map['opponent'];
    final h2h = map['headToHead'];
    return DuelSubmitResult(
      resolved: map['resolved'] as bool? ?? false,
      result: duelResultFromString(map['result'] as String?),
      opponentUsername:
          opponent is Map ? opponent['username'] as String? : null,
      opponentWords: opponent is Map
          ? Duel.parseWords(opponent['wordsFound'])
          : const {},
      yourScore: (map['yourScore'] as num?)?.toInt(),
      opponentScore: (map['opponentScore'] as num?)?.toInt(),
      headToHeadWins: h2h is Map ? ((h2h['wins'] as num?)?.toInt() ?? 0) : 0,
      headToHeadLosses: h2h is Map ? ((h2h['losses'] as num?)?.toInt() ?? 0) : 0,
      elo: (map['elo'] as num?)?.toInt(),
      eloDelta: (map['eloDelta'] as num?)?.toInt() ?? 0,
    );
  }

  // ── 4. Bandeja de duelos ────────────────────────────────────────────────
  static Future<MyDuels> getMyDuels() async {
    final playerId = await _currentPlayerId();
    if (playerId == null) throw DuelException('no_player');

    final map = await _invoke('get-my-duels', {'playerId': playerId});

    List<Duel> parseList(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .map((e) => Duel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }

    final stats = map['stats'] is Map
        ? DuelStats.fromJson(Map<String, dynamic>.from(map['stats'] as Map))
        : const DuelStats();
    // Cacheamos las stats para que Perfil/Logros las puedan mostrar sin
    // tener que pedirlas otra vez (la bandeja es la fuente de actualización).
    await _saveCachedStats(stats);

    return (
      received: parseList(map['received']),
      sent: parseList(map['sent']),
      history: parseList(map['history']),
      stats: stats,
    );
  }
}
