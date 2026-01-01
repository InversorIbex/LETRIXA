enum RoomStatus { waiting, playing, finished }

enum GameLanguage { es, en, fr }

class GameRoom {
  final String code;
  final String hostId;
  final int boardSize;
  final GameLanguage language;
  final RoomStatus status;
  final DateTime? createdAt;

  GameRoom({
    required this.code,
    required this.hostId,
    required this.boardSize,
    required this.language,
    required this.status,
    this.createdAt,
  });

  factory GameRoom.fromJson(Map<String, dynamic> json) {
    return GameRoom(
      code: json['code'] as String,
      hostId: json['host_id'] as String,
      boardSize: json['board_size'] as int,
      language: _languageFromString(json['language'] as String? ?? 'es'),
      status: _statusFromString(json['status'] as String),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'host_id': hostId,
      'board_size': boardSize,
      'language': _languageToString(language),
      'status': _statusToString(status),
      'created_at': createdAt?.toIso8601String(),
    };
  }

  static GameLanguage _languageFromString(String language) {
    switch (language) {
      case 'en':
        return GameLanguage.en;
      case 'fr':
        return GameLanguage.fr;
      case 'es':
      default:
        return GameLanguage.es;
    }
  }

  static String _languageToString(GameLanguage language) {
    switch (language) {
      case GameLanguage.en:
        return 'en';
      case GameLanguage.fr:
        return 'fr';
      case GameLanguage.es:
        return 'es';
    }
  }

  static RoomStatus _statusFromString(String status) {
    switch (status) {
      case 'waiting':
        return RoomStatus.waiting;
      case 'playing':
        return RoomStatus.playing;
      case 'finished':
        return RoomStatus.finished;
      default:
        return RoomStatus.waiting;
    }
  }

  static String _statusToString(RoomStatus status) {
    switch (status) {
      case RoomStatus.waiting:
        return 'waiting';
      case RoomStatus.playing:
        return 'playing';
      case RoomStatus.finished:
        return 'finished';
    }
  }
}


