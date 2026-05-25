// models/duel.dart — Modelo del Modo Duelo (reto asíncrono 1 contra 1)
import 'game_room.dart';

/// Resultado de un duelo desde la perspectiva del jugador.
enum DuelResult { win, lose, draw }

/// Estado del duelo.
enum DuelStatus { active, completed, expired }

DuelResult? duelResultFromString(String? value) {
  switch (value) {
    case 'win':
      return DuelResult.win;
    case 'lose':
      return DuelResult.lose;
    case 'draw':
      return DuelResult.draw;
    default:
      return null;
  }
}

DuelStatus duelStatusFromString(String? value) {
  switch (value) {
    case 'completed':
      return DuelStatus.completed;
    case 'expired':
      return DuelStatus.expired;
    default:
      return DuelStatus.active;
  }
}

/// Convierte el código de idioma almacenado en la fila del duelo
/// ('es', 'en_US', 'en_GB', 'fr', 'de', 'pt_BR', 'pt_PT') a [GameLanguage].
GameLanguage gameLanguageFromCode(String code) {
  switch (code) {
    case 'es':
      return GameLanguage.es;
    case 'en_US':
      return GameLanguage.enUS;
    case 'en_GB':
    case 'en':
      return GameLanguage.enGB;
    case 'fr':
      return GameLanguage.fr;
    case 'de':
      return GameLanguage.de;
    case 'pt_BR':
      return GameLanguage.ptBR;
    case 'pt_PT':
    case 'pt':
      return GameLanguage.ptPT;
    default:
      return GameLanguage.enGB;
  }
}

/// Un duelo. Las instancias provienen de `get-my-duels` (items de la bandeja,
/// sin tablero) o se construyen tras `accept-duel` (con tablero, para jugar).
///
/// El modelo conserva la semántica creador / oponente; [viewerIsCreator]
/// indica qué lado es "yo" para que la UI pinte tu marcador vs. el rival.
class Duel {
  final String id;
  final String language;
  final DuelStatus status;
  final DateTime? createdAt;
  final DateTime? expiresAt;

  // Marcador (puede faltar si el rival aún no jugó).
  final String creatorUsername;
  final int? creatorScore;
  final String? opponentUsername;
  final int? opponentScore;

  // Perspectiva del jugador que consulta.
  final bool viewerIsCreator;
  final DuelResult? result;

  final String? rematchOf;

  // Palabras encontradas por cada jugador — solo en items de historial
  // (duelos completados), usadas para "palabras que se te escaparon".
  final Map<String, int>? creatorWords;
  final Map<String, int>? opponentWords;

  // Datos de tablero — solo presentes cuando el duelo se va a jugar
  // (respuesta de accept-duel). Nulos en los items de la bandeja.
  final List<List<String>>? boardLetters;
  final Map<String, int>? boardWords;
  final int? timeLimitSeconds;

  /// URL para volver a compartir el reto. Solo viene en items de `sent`
  /// cuando el rival aún no se unió y el duelo no caducó.
  final String? shareUrl;

  const Duel({
    required this.id,
    required this.language,
    required this.status,
    this.createdAt,
    this.expiresAt,
    required this.creatorUsername,
    this.creatorScore,
    this.opponentUsername,
    this.opponentScore,
    this.viewerIsCreator = false,
    this.result,
    this.rematchOf,
    this.creatorWords,
    this.opponentWords,
    this.boardLetters,
    this.boardWords,
    this.timeLimitSeconds,
    this.shareUrl,
  });

  GameLanguage get gameLanguage => gameLanguageFromCode(language);

  bool get isExpired =>
      status == DuelStatus.expired ||
      (expiresAt != null && expiresAt!.isBefore(DateTime.now()));

  /// Nombre del jugador que consulta la bandeja.
  String get yourUsername =>
      viewerIsCreator ? creatorUsername : (opponentUsername ?? '');

  /// Nombre del rival desde la perspectiva del jugador.
  String? get rivalUsername =>
      viewerIsCreator ? opponentUsername : creatorUsername;

  int? get yourScore => viewerIsCreator ? creatorScore : opponentScore;
  int? get rivalScore => viewerIsCreator ? opponentScore : creatorScore;

  factory Duel.fromJson(Map<String, dynamic> json) {
    return Duel(
      id: json['id'] as String,
      language: (json['language'] as String?) ?? 'en_GB',
      status: duelStatusFromString(json['status'] as String?),
      createdAt: _parseDate(json['createdAt']),
      expiresAt: _parseDate(json['expiresAt']),
      creatorUsername: (json['creatorUsername'] as String?) ?? '—',
      creatorScore: (json['creatorScore'] as num?)?.toInt(),
      opponentUsername: json['opponentUsername'] as String?,
      opponentScore: (json['opponentScore'] as num?)?.toInt(),
      viewerIsCreator: json['viewerIsCreator'] as bool? ?? false,
      result: duelResultFromString(json['result'] as String?),
      rematchOf: json['rematchOf'] as String?,
      creatorWords:
          json['creatorWords'] != null ? parseWords(json['creatorWords']) : null,
      opponentWords: json['opponentWords'] != null
          ? parseWords(json['opponentWords'])
          : null,
      boardLetters: parseBoard(json['boardLetters']),
      boardWords: parseWords(json['boardWords']),
      timeLimitSeconds: (json['timeLimitSeconds'] as num?)?.toInt(),
      shareUrl: json['shareUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'language': language,
        'status': status.name,
        'createdAt': createdAt?.toIso8601String(),
        'expiresAt': expiresAt?.toIso8601String(),
        'creatorUsername': creatorUsername,
        'creatorScore': creatorScore,
        'opponentUsername': opponentUsername,
        'opponentScore': opponentScore,
        'viewerIsCreator': viewerIsCreator,
        'result': result?.name,
        'rematchOf': rematchOf,
        'creatorWords': creatorWords,
        'opponentWords': opponentWords,
        'boardLetters': boardLetters,
        'boardWords': boardWords,
        'timeLimitSeconds': timeLimitSeconds,
        'shareUrl': shareUrl,
      };

  static DateTime? _parseDate(dynamic value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value)?.toLocal();
    }
    return null;
  }

  /// Deserializa una rejilla `List<List<String>>` desde JSON.
  static List<List<String>> parseBoard(dynamic value) {
    if (value is List) {
      return value
          .map<List<String>>((row) =>
              (row as List).map((cell) => cell.toString()).toList())
          .toList();
    }
    return const [];
  }

  /// Deserializa el mapa { PALABRA: puntos }.
  static Map<String, int> parseWords(dynamic value) {
    if (value is Map) {
      return value.map<String, int>(
        (k, v) => MapEntry(k.toString(), (v as num).toInt()),
      );
    }
    return <String, int>{};
  }
}

/// Participante de un duelo. Soporta N participantes (futuro duelo grupal);
/// la v1 solo usa creador + 1 rival.
class DuelParticipant {
  final String playerId;
  final String username;
  final bool isCreator;
  final String status; // invited | playing | completed | declined
  final int? score;
  final Map<String, int>? wordsFound;
  final DateTime? finishedAt;

  const DuelParticipant({
    required this.playerId,
    required this.username,
    required this.isCreator,
    required this.status,
    this.score,
    this.wordsFound,
    this.finishedAt,
  });

  factory DuelParticipant.fromJson(Map<String, dynamic> json) {
    return DuelParticipant(
      playerId: json['playerId'] as String,
      username: (json['username'] as String?) ?? '—',
      isCreator: json['isCreator'] as bool? ?? false,
      status: (json['status'] as String?) ?? 'invited',
      score: (json['score'] as num?)?.toInt(),
      wordsFound: Duel.parseWords(json['wordsFound']),
      finishedAt: Duel._parseDate(json['finishedAt']),
    );
  }

  Map<String, dynamic> toJson() => {
        'playerId': playerId,
        'username': username,
        'isCreator': isCreator,
        'status': status,
        'score': score,
        'wordsFound': wordsFound,
        'finishedAt': finishedAt?.toIso8601String(),
      };
}
