// services/matchmaking_service.dart — Cliente del emparejamiento en tiempo real.
//
// El servidor empareja y CREA la sala; a partir de ahí la partida es la misma
// que ya existía (GameProvider + game_rooms/game_rounds/player_words). Si en 8
// segundos no aparece nadie, el servidor asigna un BOT y la partida se juega en
// local contra BotEngine.
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/bot_player.dart';
import '../models/game_room.dart';
import 'player_registration_service.dart';

/// Rival humano encontrado: la sala ya existe con los dos jugadores dentro.
class MatchFound {
  final String roomCode;
  final bool isHost;
  final int boardSize;
  final String opponentId;
  final String opponentName;
  final String opponentAvatar;
  final int opponentElo;

  const MatchFound({
    required this.roomCode,
    required this.isHost,
    required this.boardSize,
    required this.opponentId,
    required this.opponentName,
    required this.opponentAvatar,
    required this.opponentElo,
  });
}

/// Rival bot asignado por el servidor tras agotar la espera.
///
/// El bot llega con nombre y avatar de jugador (el roster imita a personas) y
/// con un ELO cercano al del jugador. [level] alimenta el ritmo de BotEngine.
class BotOpponent {
  final String botId;
  final String username;
  final String avatar; // 'Avatar_3'
  final BotLevel level;
  final int elo;

  /// El bot es de otro idioma (pasa ~12% de las veces: es un juego global).
  final bool isForeign;

  const BotOpponent({
    required this.botId,
    required this.username,
    required this.avatar,
    required this.level,
    required this.elo,
    required this.isForeign,
  });

  /// Adaptador al modelo que consume BotGameScreen/BotEngine.
  BotPlayer toBotPlayer() => BotPlayer(
        id: botId,
        name: username,
        avatarAsset: 'assets/images/avatars/$avatar.webp',
        level: level,
      );

  static BotLevel _levelFrom(String? raw) {
    switch (raw) {
      case 'easy':
        return BotLevel.easy;
      case 'hard':
        return BotLevel.hard;
      case 'expert':
        return BotLevel.expert;
      default:
        return BotLevel.medium;
    }
  }

  factory BotOpponent.fromJson(Map<String, dynamic> j) => BotOpponent(
        botId: j['botId'] as String,
        username: (j['username'] as String?) ?? '—',
        avatar: (j['avatar'] as String?) ?? 'Avatar_1',
        level: _levelFrom(j['level'] as String?),
        elo: (j['elo'] as num?)?.toInt() ?? 1000,
        isForeign: j['isForeign'] as bool? ?? false,
      );
}

/// Rival humano que espera en OTRO formato del que hemos pedido. No es un
/// emparejamiento: es una propuesta que el jugador tiene que aceptar (el
/// servidor no crea nada hasta entonces). Ver migración 039.
class CrossFormatOffer {
  final String rivalId;
  final String rivalName;
  final String rivalAvatar;
  final int rivalElo;

  /// El formato que espera el rival — el que se jugaría si se acepta.
  final int boardSize;
  final int rounds;

  const CrossFormatOffer({
    required this.rivalId,
    required this.rivalName,
    required this.rivalAvatar,
    required this.rivalElo,
    required this.boardSize,
    required this.rounds,
  });
}

/// Resultado de un sondeo de búsqueda: o sigue esperando, o hay rival, o hay
/// una propuesta de formato distinto que decidir.
class MatchPoll {
  final MatchFound? match;
  final BotOpponent? bot;
  final CrossFormatOffer? offer;
  final int waitedSeconds;

  /// El servidor nos ha reservado porque un humano está decidiendo si se pasa a
  /// nuestra partida (on_hold). Solo puede ser true con status 'waiting'; el
  /// cliente lo usa para no rendirse a un bot mientras dure.
  final bool onHold;

  const MatchPoll.waiting(this.waitedSeconds, {this.onHold = false})
      : match = null,
        bot = null,
        offer = null;
  const MatchPoll.matched(this.match)
      : bot = null,
        offer = null,
        waitedSeconds = 0,
        onHold = false;
  const MatchPoll.bot(this.bot)
      : match = null,
        offer = null,
        waitedSeconds = 0,
        onHold = false;
  const MatchPoll.crossFormat(this.offer, this.waitedSeconds)
      : match = null,
        bot = null,
        onHold = false;

  bool get isWaiting => match == null && bot == null && offer == null;
}

/// ELO resultante de una partida ya registrada en el servidor.
class MatchEloResult {
  final int? elo;
  final int eloDelta;

  /// `false` si la partida no puntuó (tope diario, farmeo del mismo rival, o
  /// bot por encima del techo de Oro).
  final bool rated;

  const MatchEloResult({this.elo, this.eloDelta = 0, this.rated = false});

  factory MatchEloResult.fromJson(Map<String, dynamic> j) => MatchEloResult(
        elo: (j['elo'] as num?)?.toInt(),
        eloDelta: (j['eloDelta'] as num?)?.toInt() ?? 0,
        rated: j['rated'] as bool? ?? false,
      );
}

class MatchmakingService {
  static SupabaseClient get _client => Supabase.instance.client;

  /// Cadencia de sondeo de la búsqueda.
  static const pollInterval = Duration(milliseconds: 1500);

  static Future<String?> _playerId() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('player_id');
    return (id != null && id.isNotEmpty) ? id : null;
  }

  static Future<Map<String, dynamic>> _invoke(
    String fn,
    Map<String, dynamic> body,
  ) async {
    final res = await _client.functions.invoke(fn, body: body);
    final data = res.data;
    if (res.status != 200 || data is! Map) {
      throw Exception('$fn: HTTP ${res.status}');
    }
    final map = Map<String, dynamic>.from(data);
    if (map['error'] is String) throw Exception('$fn: ${map['error']}');
    return map;
  }

  /// Un sondeo de búsqueda. Se llama en bucle cada [pollInterval] mientras la
  /// pantalla de búsqueda esté abierta.
  ///
  /// [forceBot] se rinde de inmediato y pide rival bot (botón "jugar contra la
  /// máquina" o cuando el usuario no quiere esperar más).
  ///
  /// [acceptRivalId] acepta una [CrossFormatOffer]: empareja con ESE rival y en
  /// SU formato, sin volver a buscar.
  ///
  /// [excludeIds] son los rivales cuya oferta ya se ha rechazado; el servidor no
  /// las repite.
  static Future<MatchPoll> poll({
    required GameLanguage language,
    required int boardSize,
    required int rounds,
    required String displayName,
    required String avatar,
    bool forceBot = false,
    String? acceptRivalId,
    Iterable<String> excludeIds = const [],
  }) async {
    final playerId = await _playerId();
    if (playerId == null) throw Exception('no_player');
    final deviceId = await PlayerRegistrationService.getDeviceId();

    final map = await _invoke('find-match', {
      'playerId': playerId,
      'deviceId': deviceId,
      'language': language.localeCode,
      'boardSize': boardSize,
      'rounds': rounds,
      'displayName': displayName,
      'avatar': avatar,
      if (forceBot) 'forceBot': true,
      if (acceptRivalId != null) 'acceptRivalId': acceptRivalId,
      if (excludeIds.isNotEmpty) 'excludeIds': excludeIds.toList(),
    });

    switch (map['status']) {
      case 'matched':
        final opp = Map<String, dynamic>.from(map['opponent'] as Map);
        return MatchPoll.matched(MatchFound(
          roomCode: map['roomCode'] as String,
          isHost: map['isHost'] as bool? ?? false,
          boardSize: (map['boardSize'] as num?)?.toInt() ?? boardSize,
          opponentId: (opp['playerId'] as String?) ?? '',
          opponentName: (opp['username'] as String?) ?? '—',
          opponentAvatar: (opp['avatar'] as String?) ?? 'Avatar_1',
          opponentElo: (opp['elo'] as num?)?.toInt() ?? 1000,
        ));
      case 'bot':
        return MatchPoll.bot(
          BotOpponent.fromJson(Map<String, dynamic>.from(map['bot'] as Map)),
        );
      case 'offer':
        final opp = Map<String, dynamic>.from(map['opponent'] as Map);
        final offer = Map<String, dynamic>.from(map['offer'] as Map);
        return MatchPoll.crossFormat(
          CrossFormatOffer(
            rivalId: (opp['playerId'] as String?) ?? '',
            rivalName: (opp['username'] as String?) ?? '—',
            rivalAvatar: (opp['avatar'] as String?) ?? 'Avatar_1',
            rivalElo: (opp['elo'] as num?)?.toInt() ?? 1000,
            boardSize: (offer['boardSize'] as num?)?.toInt() ?? boardSize,
            rounds: (offer['rounds'] as num?)?.toInt() ?? rounds,
          ),
          (map['waitedSeconds'] as num?)?.toInt() ?? 0,
        );
      // 'gone': el rival de la oferta ya no estaba. Equivale a seguir buscando.
      default:
        return MatchPoll.waiting(
          (map['waitedSeconds'] as num?)?.toInt() ?? 0,
          onHold: map['onHold'] as bool? ?? false,
        );
    }
  }

  /// Abandonar la búsqueda. Best-effort: si falla, la fila caduca sola a los 2
  /// minutos (find_match purga las búsquedas abandonadas).
  static Future<void> cancel() async {
    try {
      final playerId = await _playerId();
      if (playerId == null) return;
      await _invoke('cancel-match', {'playerId': playerId});
    } catch (e) {
      debugPrint('MatchmakingService.cancel: $e');
    }
  }

  /// Cierra una partida EN TIEMPO REAL y devuelve el ELO resultante.
  ///
  /// No se envía el marcador: el servidor lo calcula sumando las palabras que ya
  /// están en `player_words`. Llaman los dos clientes; solo el primero registra.
  static Future<MatchEloResult> reportRealtimeMatch(String roomCode) async {
    final playerId = await _playerId();
    if (playerId == null) throw Exception('no_player');
    final deviceId = await PlayerRegistrationService.getDeviceId();

    final map = await _invoke('report-match', {
      'playerId': playerId,
      'deviceId': deviceId,
      'roomCode': roomCode,
    });
    return MatchEloResult.fromJson(map);
  }

  /// Cierra una partida contra BOT (se juega en local, así que el marcador va
  /// desde aquí) y devuelve el ELO resultante.
  static Future<MatchEloResult> reportBotMatch({
    required String botId,
    required int botElo,
    required int myScore,
    required int botScore,
    required GameLanguage language,
    required int boardSize,
  }) async {
    final playerId = await _playerId();
    if (playerId == null) throw Exception('no_player');
    final deviceId = await PlayerRegistrationService.getDeviceId();

    final map = await _invoke('report-match', {
      'playerId': playerId,
      'deviceId': deviceId,
      'botId': botId,
      'botElo': botElo,
      'myScore': myScore,
      'botScore': botScore,
      'language': language.localeCode,
      'boardSize': boardSize,
    });
    return MatchEloResult.fromJson(map);
  }

  // ── Reintento del reporte de partida en tiempo real ────────────────────────
  // Si al terminar una partida puntuable no hay conexión, el ELO se perdía en
  // silencio. Ahora la sala se guarda como pendiente y se reintenta al
  // reconectar y al abrir la app. Es SEGURO reintentar: record_realtime_match es
  // idempotente por sala (solo el primer registro cuenta) y recalcula desde
  // `player_words`, que siguen en BD hasta que el janitor las purga (>24 h).
  // NOTA: solo se reintenta el tiempo real; el reporte de BOT no es idempotente
  // (insertaría una partida duplicada), así que ese no se encola.
  static const _kPendingReports = 'pending_ranked_reports';

  static Future<void> savePendingReport(String roomCode) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_kPendingReports) ?? <String>[];
    if (!list.contains(roomCode)) {
      list.add(roomCode);
      await prefs.setStringList(_kPendingReports, list);
    }
  }

  static Future<void> clearPendingReport(String roomCode) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_kPendingReports) ?? <String>[];
    if (list.remove(roomCode)) {
      await prefs.setStringList(_kPendingReports, list);
    }
  }

  /// Reintenta los reportes pendientes. Best-effort: los que fallen quedan para
  /// el próximo intento. Se llama al arrancar la app y al reconectar.
  static Future<void> retryPendingReports() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_kPendingReports) ?? <String>[];
    if (list.isEmpty) return;
    for (final roomCode in List<String>.from(list)) {
      try {
        await reportRealtimeMatch(roomCode);
        list.remove(roomCode);
      } catch (e) {
        debugPrint('retryPendingReports($roomCode): $e');
      }
    }
    await prefs.setStringList(_kPendingReports, list);
  }
}
