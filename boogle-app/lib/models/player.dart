class Player {
  final String id;
  final String name;
  final String avatar;
  final bool isHost;
  int score;
  int wins;

  Player({
    required this.id,
    required this.name,
    required this.avatar,
    this.isHost = false,
    this.score = 0,
    this.wins = 0,
  });

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['player_id'] as String? ?? json['id'] as String,
      name: json['player_name'] as String? ?? json['name'] as String,
      avatar: json['player_avatar'] as String? ?? json['avatar'] as String,
      isHost: json['is_host'] as bool? ?? false,
      score: json['score'] as int? ?? 0,
      wins: json['wins'] as int? ?? 0,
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
    };
  }
}






