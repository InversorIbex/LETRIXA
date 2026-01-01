import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class GameStats {
  final bool won;
  final List<String> words;
  final DateTime date;
  final int totalScore;

  GameStats({
    required this.won,
    required this.words,
    required this.date,
    required this.totalScore,
  });

  Map<String, dynamic> toJson() => {
        'won': won,
        'words': words,
        'date': date.toIso8601String(),
        'totalScore': totalScore,
      };

  factory GameStats.fromJson(Map<String, dynamic> json) => GameStats(
        won: json['won'] as bool,
        words: List<String>.from(json['words'] as List),
        date: DateTime.parse(json['date'] as String),
        totalScore: json['totalScore'] as int,
      );
}

class StatsService {
  static const String _gamesKey = 'player_games';
  static const String _wordsKey = 'player_words_count';
  static const String _statsKey = 'game_stats';

  /// Guarda una partida completada
  static Future<void> saveGame({
    required bool won,
    required List<String> words,
    required int totalScore,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final gamesJson = prefs.getStringList(_gamesKey) ?? [];
    
    final game = GameStats(
      won: won,
      words: words,
      date: DateTime.now(),
      totalScore: totalScore,
    );
    
    gamesJson.add(jsonEncode(game.toJson()));
    await prefs.setStringList(_gamesKey, gamesJson);
    
    // Guardar conteo de palabras
    final wordsCountJson = prefs.getString(_wordsKey) ?? '{}';
    final wordsCount = Map<String, int>.from(jsonDecode(wordsCountJson) as Map);
    
    for (final word in words) {
      wordsCount[word.toUpperCase()] = (wordsCount[word.toUpperCase()] ?? 0) + 1;
    }
    
    await prefs.setString(_wordsKey, jsonEncode(wordsCount));
  }

  /// Obtiene todas las partidas guardadas
  static Future<List<GameStats>> getGames() async {
    final prefs = await SharedPreferences.getInstance();
    final gamesJson = prefs.getStringList(_gamesKey) ?? [];
    
    return gamesJson.map((json) {
      return GameStats.fromJson(jsonDecode(json) as Map<String, dynamic>);
    }).toList();
  }

  /// Calcula el porcentaje de partidas ganadas
  static Future<double> getWinPercentage() async {
    final games = await getGames();
    if (games.isEmpty) return 0.0;
    
    final wins = games.where((g) => g.won).length;
    return (wins / games.length) * 100;
  }

  /// Calcula el porcentaje de palabras encontradas por longitud
  static Future<Map<int, double>> getWordsPercentageByLength() async {
    final games = await getGames();
    if (games.isEmpty) {
      return {3: 0.0, 4: 0.0, 5: 0.0, 6: 0.0};
    }
    
    final wordsByLength = <int, int>{3: 0, 4: 0, 5: 0, 6: 0};
    int totalWords = 0;
    
    for (final game in games) {
      for (final word in game.words) {
        final length = word.length;
        if (length >= 3 && length <= 5) {
          wordsByLength[length] = (wordsByLength[length] ?? 0) + 1;
        } else if (length >= 6) {
          wordsByLength[6] = (wordsByLength[6] ?? 0) + 1;
        }
        totalWords++;
      }
    }
    
    if (totalWords == 0) {
      return {3: 0.0, 4: 0.0, 5: 0.0, 6: 0.0};
    }
    
    return {
      3: (wordsByLength[3]! / totalWords) * 100,
      4: (wordsByLength[4]! / totalWords) * 100,
      5: (wordsByLength[5]! / totalWords) * 100,
      6: (wordsByLength[6]! / totalWords) * 100,
    };
  }

  /// Obtiene el total de palabras encontradas
  static Future<int> getTotalWordsFound() async {
    final games = await getGames();
    return games.fold<int>(0, (sum, game) => sum + game.words.length);
  }

  /// Obtiene las 10 palabras más encontradas
  static Future<List<MapEntry<String, int>>> getTopWords({int limit = 10}) async {
    final prefs = await SharedPreferences.getInstance();
    final wordsCountJson = prefs.getString(_wordsKey) ?? '{}';
    final wordsCount = Map<String, int>.from(jsonDecode(wordsCountJson) as Map);
    
    final sorted = wordsCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return sorted.take(limit).toList();
  }

  /// Obtener total de partidas jugadas
static Future<int> getTotalGamesPlayed() async {
  final prefs = await SharedPreferences.getInstance();
  final stats = prefs.getString(_statsKey);
  if (stats == null) return 0;
  
  final data = json.decode(stats);
  return (data['gamesPlayed'] as int?) ?? 0;
}

/// Obtener total de partidas ganadas
static Future<int> getTotalGamesWon() async {
  final prefs = await SharedPreferences.getInstance();
  final stats = prefs.getString(_statsKey);
  if (stats == null) return 0;
  
  final data = json.decode(stats);
  return (data['gamesWon'] as int?) ?? 0;
}
}





