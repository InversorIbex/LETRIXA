// models/player.dart - VERSIÓN ACTUALIZADA
class Player {
  final String id;
  final String name;
  final String avatar;
  final bool isHost;
  int score;
  int wins;
  List<String> wordsFound; // 🆕 NUEVO: para tracking en partidas multijugador

  Player({
    required this.id,
    required this.name,
    required this.avatar,
    this.isHost = false,
    this.score = 0,
    this.wins = 0,
    List<String>? wordsFound, // 🆕 NUEVO
  }) : wordsFound = wordsFound ?? [];

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['player_id'] as String? ?? json['id'] as String,
      name: json['player_name'] as String? ?? json['name'] as String,
      avatar: json['player_avatar'] as String? ?? json['avatar'] as String,
      isHost: json['is_host'] as bool? ?? false,
      score: json['score'] as int? ?? 0,
      wins: json['wins'] as int? ?? 0,
      wordsFound: (json['words_found'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList() ?? [], // 🆕 NUEVO
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatar': avatar,
      'is_host': isHost,
      'score': score,
      'wins': wins,
      'words_found': wordsFound, // 🆕 NUEVO
    };
  }

  // 🆕 NUEVO: Copiar con modificaciones
  Player copyWith({
    String? id,
    String? name,
    String? avatar,
    bool? isHost,
    int? score,
    int? wins,
    List<String>? wordsFound,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      isHost: isHost ?? this.isHost,
      score: score ?? this.score,
      wins: wins ?? this.wins,
      wordsFound: wordsFound ?? this.wordsFound,
    );
  }

  // 🆕 NUEVO: Agregar palabra encontrada
  void addWord(String word) {
    if (!wordsFound.contains(word.toLowerCase())) {
      wordsFound.add(word.toLowerCase());
    }
  }

  // 🆕 NUEVO: Resetear para nueva partida
  void reset() {
    score = 0;
    wordsFound.clear();
  }
}



