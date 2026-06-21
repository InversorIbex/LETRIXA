// services/stats_service.dart - VERSIÓN CORREGIDA
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StatsService {
  // Claves de almacenamiento
  static const String _prefsKey = 'user_stats';
  static const String _wordsHistoryKey = 'words_history';
  
  // ============================================================================
  // MÉTODOS DE ACTUALIZACIÓN DE ESTADÍSTICAS
  // ============================================================================
  
  /// Actualizar estadísticas de partida de práctica
  static Future<void> updatePracticeStats({
    required int wordsFound,
    required int totalScore,
    required int boardSize,
    required int timeSpent,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final statsJson = prefs.getString(_prefsKey);
      
      Map<String, dynamic> stats;
      if (statsJson != null) {
        stats = jsonDecode(statsJson);
      } else {
        stats = _getDefaultStats();
      }
      
      // Actualizar estadísticas generales
      stats['total_games'] = (stats['total_games'] ?? 0) + 1;
      stats['total_words_found'] = (stats['total_words_found'] ?? 0) + wordsFound;
      stats['total_score'] = (stats['total_score'] ?? 0) + totalScore;
      
      // Actualizar estadísticas de práctica
      stats['practice_games'] = (stats['practice_games'] ?? 0) + 1;
      stats['practice_words'] = (stats['practice_words'] ?? 0) + wordsFound;
      stats['practice_score'] = (stats['practice_score'] ?? 0) + totalScore;
      
      // Actualizar mejor puntuación
      if (totalScore > (stats['best_score'] ?? 0)) {
        stats['best_score'] = totalScore;
      }
      
      // Actualizar mejor racha de palabras
      if (wordsFound > (stats['best_word_streak'] ?? 0)) {
        stats['best_word_streak'] = wordsFound;
      }
      
      // Actualizar por tamaño de tablero
      final boardKey = 'board_${boardSize}x$boardSize';
      stats[boardKey] = (stats[boardKey] ?? 0) + 1;
      
      // ✨ NUEVO: Estadísticas específicas por tamaño
      final sizeKey = 'practice_${boardSize}x$boardSize';
      stats['${sizeKey}_games'] = (stats['${sizeKey}_games'] ?? 0) + 1;
      stats['${sizeKey}_words'] = (stats['${sizeKey}_words'] ?? 0) + wordsFound;
      stats['${sizeKey}_total_time'] = (stats['${sizeKey}_total_time'] ?? 0) + timeSpent;
      
      // Actualizar mejor tiempo si es el primero o mejor que el anterior
      final currentBest = stats['${sizeKey}_best_time'] ?? 0;
      if (currentBest == 0 || (timeSpent > 0 && timeSpent < currentBest)) {
        stats['${sizeKey}_best_time'] = timeSpent;
      }
      
      // Contar victorias por tamaño (estimación: 10+ palabras = victoria)
      if (wordsFound >= 10) {
        stats['${sizeKey}_won'] = (stats['${sizeKey}_won'] ?? 0) + 1;
      }
      
      // Actualizar tiempo total jugado (en segundos)
      stats['total_time_played'] = (stats['total_time_played'] ?? 0) + timeSpent;
      
      // Actualizar última partida
      stats['last_game_date'] = DateTime.now().toIso8601String();
      stats['last_game_type'] = 'practice';
      
      // Guardar
      await prefs.setString(_prefsKey, jsonEncode(stats));
      
      debugPrint('✅ Practice stats updated');
    } catch (e) {
      debugPrint('❌ Error updating practice stats: $e');
    }
  }

  /// Actualizar estadísticas de partida multijugador
  static Future<void> updateMultiplayerStats({
    required int wordsFound,
    required int totalScore,
    required bool won,
    required int boardSize,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final statsJson = prefs.getString(_prefsKey);
      
      Map<String, dynamic> stats;
      if (statsJson != null) {
        stats = jsonDecode(statsJson);
      } else {
        stats = _getDefaultStats();
      }
      
      // Actualizar estadísticas generales
      stats['total_games'] = (stats['total_games'] ?? 0) + 1;
      stats['total_words_found'] = (stats['total_words_found'] ?? 0) + wordsFound;
      stats['total_score'] = (stats['total_score'] ?? 0) + totalScore;
      
      // Actualizar estadísticas de multijugador
      stats['multiplayer_games'] = (stats['multiplayer_games'] ?? 0) + 1;
      stats['multiplayer_words'] = (stats['multiplayer_words'] ?? 0) + wordsFound;
      stats['multiplayer_score'] = (stats['multiplayer_score'] ?? 0) + totalScore;
      
      if (won) {
        stats['multiplayer_wins'] = (stats['multiplayer_wins'] ?? 0) + 1;
      }
      
      // Actualizar mejor puntuación
      if (totalScore > (stats['best_score'] ?? 0)) {
        stats['best_score'] = totalScore;
      }
      
      // Actualizar mejor racha de palabras
      if (wordsFound > (stats['best_word_streak'] ?? 0)) {
        stats['best_word_streak'] = wordsFound;
      }
      
      // Actualizar por tamaño de tablero
      final boardKey = 'board_${boardSize}x$boardSize';
      stats[boardKey] = (stats[boardKey] ?? 0) + 1;
      
      // Actualizar última partida
      stats['last_game_date'] = DateTime.now().toIso8601String();
      stats['last_game_type'] = 'multiplayer';
      
      // Guardar
      await prefs.setString(_prefsKey, jsonEncode(stats));
      
      debugPrint('✅ Multiplayer stats updated');
    } catch (e) {
      debugPrint('❌ Error updating multiplayer stats: $e');
    }
  }

  /// Actualizar estadísticas del reto diario
  static Future<void> updateDailyChallengeStats({
    required bool completed,
    required int attempts,
    required int wordsFound,
    required int totalScore,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final statsJson = prefs.getString(_prefsKey);
      
      Map<String, dynamic> stats;
      if (statsJson != null) {
        stats = jsonDecode(statsJson);
      } else {
        stats = _getDefaultStats();
      }
      
      // Actualizar estadísticas generales
      stats['total_games'] = (stats['total_games'] ?? 0) + 1;
      stats['total_words_found'] = (stats['total_words_found'] ?? 0) + wordsFound;
      stats['total_score'] = (stats['total_score'] ?? 0) + totalScore;
      
      // Actualizar estadísticas del reto diario
      stats['daily_challenge_attempts'] = (stats['daily_challenge_attempts'] ?? 0) + 1;
      
      if (completed) {
        stats['daily_challenge_completed'] = (stats['daily_challenge_completed'] ?? 0) + 1;
        
        // Actualizar racha
        final lastCompletedDate = stats['last_daily_completed'];
        if (lastCompletedDate != null) {
          final lastDate = DateTime.parse(lastCompletedDate);
          final today = DateTime.now();
          final difference = today.difference(lastDate).inDays;
          
          if (difference == 1) {
            // Racha continúa
            stats['daily_challenge_streak'] = (stats['daily_challenge_streak'] ?? 0) + 1;
          } else if (difference > 1) {
            // Racha rota
            stats['daily_challenge_streak'] = 1;
          }
        } else {
          stats['daily_challenge_streak'] = 1;
        }
        
        stats['last_daily_completed'] = DateTime.now().toIso8601String();
        
        // Actualizar mejor racha
        if ((stats['daily_challenge_streak'] ?? 0) > (stats['best_daily_streak'] ?? 0)) {
          stats['best_daily_streak'] = stats['daily_challenge_streak'];
        }
      }
      
      // Actualizar última partida
      stats['last_game_date'] = DateTime.now().toIso8601String();
      stats['last_game_type'] = 'daily_challenge';
      
      // Guardar
      await prefs.setString(_prefsKey, jsonEncode(stats));
      
      debugPrint('✅ Daily challenge stats updated');
    } catch (e) {
      debugPrint('❌ Error updating daily challenge stats: $e');
    }
  }

  // ============================================================================
  // MÉTODOS DE OBTENCIÓN DE ESTADÍSTICAS
  // ============================================================================
  
  /// Obtener todas las estadísticas
  static Future<Map<String, dynamic>> getStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final statsJson = prefs.getString(_prefsKey);
      
      if (statsJson != null) {
        return jsonDecode(statsJson);
      }
      
      return _getDefaultStats();
    } catch (e) {
      debugPrint('❌ Error getting stats: $e');
      return _getDefaultStats();
    }
  }

  /// ✅ CORREGIDO: Obtener estadísticas de práctica por tamaño de cuadrícula
  static Future<Map<String, dynamic>> getPracticeStatsBySize(int size) async {
    try {
      // ✅ CORREGIDO: Leer del JSON en lugar de claves individuales
      final stats = await getStats();
      
      final sizeKey = 'practice_${size}x$size';
      final gamesPlayed = stats['${sizeKey}_games'] ?? 0;
      final gamesWon = stats['${sizeKey}_won'] ?? 0;
      final totalWords = stats['${sizeKey}_words'] ?? 0;
      final bestTime = stats['${sizeKey}_best_time'] ?? 0;
      final totalTime = stats['${sizeKey}_total_time'] ?? 0;
      
      // Calcular tiempo promedio
      final averageTime = gamesPlayed > 0 ? (totalTime / gamesPlayed).round() : 0;
      
      return {
        'gamesPlayed': gamesPlayed,
        'gamesWon': gamesWon,
        'totalWords': totalWords,
        'bestTime': bestTime,
        'averageTime': averageTime,
      };
    } catch (e) {
      debugPrint('❌ Error getting practice stats by size: $e');
      return {
        'gamesPlayed': 0,
        'gamesWon': 0,
        'totalWords': 0,
        'bestTime': 0,
        'averageTime': 0,
      };
    }
  }

  /// Obtener estadísticas de multijugador
  static Future<Map<String, dynamic>> getMultiplayerStats() async {
    try {
      final stats = await getStats();
      
      return {
        'total_games': stats['multiplayer_games'] ?? 0,
        'total_wins': stats['multiplayer_wins'] ?? 0,
        'total_words': stats['multiplayer_words'] ?? 0,
        'total_score': stats['multiplayer_score'] ?? 0,
        'win_rate': _calculateWinRate(
          stats['multiplayer_wins'] ?? 0,
          stats['multiplayer_games'] ?? 0,
        ),
      };
    } catch (e) {
      debugPrint('❌ Error getting multiplayer stats: $e');
      return {
        'total_games': 0,
        'total_wins': 0,
        'total_words': 0,
        'total_score': 0,
        'win_rate': 0.0,
      };
    }
  }

  /// Obtener estadísticas de práctica
  static Future<Map<String, dynamic>> getPracticeStats() async {
    try {
      final stats = await getStats();
      
      return {
        'total_games': stats['practice_games'] ?? 0,
        'total_words': stats['practice_words'] ?? 0,
        'total_score': stats['practice_score'] ?? 0,
      };
    } catch (e) {
      debugPrint('❌ Error getting practice stats: $e');
      return {
        'total_games': 0,
        'total_words': 0,
        'total_score': 0,
      };
    }
  }

  /// Obtener estadísticas del reto diario
  static Future<Map<String, dynamic>> getDailyChallengeStats() async {
    try {
      final stats = await getStats();
      
      return {
        'total_attempts': stats['daily_challenge_attempts'] ?? 0,
        'total_completed': stats['daily_challenge_completed'] ?? 0,
        'current_streak': stats['daily_challenge_streak'] ?? 0,
        'best_streak': stats['best_daily_streak'] ?? 0,
        'completion_rate': _calculateCompletionRate(
          stats['daily_challenge_completed'] ?? 0,
          stats['daily_challenge_attempts'] ?? 0,
        ),
      };
    } catch (e) {
      debugPrint('❌ Error getting daily challenge stats: $e');
      return {
        'total_attempts': 0,
        'total_completed': 0,
        'current_streak': 0,
        'best_streak': 0,
        'completion_rate': 0.0,
      };
    }
  }

  /// Obtener porcentaje de victorias
  static Future<double> getWinPercentage() async {
    try {
      final stats = await getStats();
      
      final totalGames = (stats['practice_games'] ?? 0) as int;
      if (totalGames == 0) return 0.0;
      
      // Calcular basado en promedio de palabras por juego
      final practiceWords = stats['practice_words'] ?? 0;
      final avgWordsPerGame = totalGames > 0 ? practiceWords / totalGames : 0;
      
      // Estimación: si promedio >= 10 palabras por juego, es victoria
      final estimatedWins = avgWordsPerGame >= 10 ? totalGames : (totalGames * 0.5).round();
      
      return (estimatedWins / totalGames * 100).clamp(0.0, 100.0);
    } catch (e) {
      debugPrint('❌ Error getting win percentage: $e');
      return 0.0;
    }
  }

  /// Obtener distribución de palabras por longitud
  static Future<Map<int, double>> getWordsPercentageByLength() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_wordsHistoryKey) ?? '{}';
      final history = Map<String, dynamic>.from(jsonDecode(raw));

      Map<int, int> lengthCounts = {};
      int totalWords = 0;

      for (final entry in history.entries) {
        final length = entry.key.length;
        final count = entry.value as int;
        lengthCounts[length] = (lengthCounts[length] ?? 0) + count;
        totalWords += count;
      }

      if (totalWords == 0) return {};

      return {
        for (final e in lengthCounts.entries)
          e.key: e.value / totalWords * 100,
      };
    } catch (e) {
      debugPrint('❌ Error getting words by length: $e');
      return {};
    }
  }

  /// Obtener total de palabras encontradas
  static Future<int> getTotalWordsFound() async {
    try {
      final stats = await getStats();
      return (stats['total_words_found'] ?? 0) as int;
    } catch (e) {
      debugPrint('❌ Error getting total words: $e');
      return 0;
    }
  }

  ///  Obtener total de partidas jugadas (todos los modos)
  static Future<int> getTotalGamesPlayed() async {
    try {
      final stats = await getStats();
      return (stats['total_games'] ?? 0) as int;
    } catch (e) {
      debugPrint('❌ Error getting total games played: $e');
      return 0;
    }
  }

  /// Obtener total de partidas ganadas
  static Future<int> getTotalGamesWon() async {
    try {
      final stats = await getStats();
      
      // Sumar victorias de multijugador
      final multiplayerWins = (stats['multiplayer_wins'] ?? 0) as int;
      
      // Para práctica, estimamos basado en palabras encontradas
      final practiceGames = (stats['practice_games'] ?? 0) as int;
      final practiceWords = (stats['practice_words'] ?? 0) as int;
      
      int practiceWins = 0;
      if (practiceGames > 0) {
        final avgWordsPerGame = practiceWords / practiceGames;
        // Consideramos victoria si encontró 10+ palabras en promedio
        practiceWins = avgWordsPerGame >= 10 ? practiceGames : (practiceGames * 0.5).round();
      }
      
      // Reto diario completados
      final dailyChallengeWins = (stats['daily_challenge_completed'] ?? 0) as int;
      
      return multiplayerWins + practiceWins + dailyChallengeWins;
    } catch (e) {
      debugPrint('❌ Error getting total games won: $e');
      return 0;
    }
  }

  /// Obtener la palabra más larga encontrada (de todo el historial).
  /// Devuelve cadena vacía si aún no hay palabras.
  static Future<String> getLongestWord() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_wordsHistoryKey) ?? '{}';
      final history = Map<String, dynamic>.from(jsonDecode(raw));
      var longest = '';
      for (final word in history.keys) {
        if (word.length > longest.length) longest = word;
      }
      return longest.toUpperCase();
    } catch (e) {
      debugPrint('❌ Error getting longest word: $e');
      return '';
    }
  }

  /// Obtener las palabras más usadas (top 10)
  static Future<List<MapEntry<String, int>>> getTopWords() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_wordsHistoryKey) ?? '{}';
      final history = Map<String, int>.from(jsonDecode(raw));
      final sorted = history.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      return sorted.take(10).toList();
    } catch (e) {
      debugPrint('❌ Error getting top words: $e');
      return [];
    }
  }

  /// Vacía únicamente el historial de palabras (listado "más encontradas"),
  /// sin tocar el resto de estadísticas.
  static Future<void> clearWordsHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_wordsHistoryKey);
      debugPrint('✅ Words history cleared');
    } catch (e) {
      debugPrint('❌ Error clearing words history: $e');
    }
  }

  // ============================================================================
  // MÉTODOS DE GUARDADO
  // ============================================================================

  /// Guardar palabra en historial (formato Map<palabra, veces encontrada>)
  static Future<void> saveWordToHistory(String word) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_wordsHistoryKey) ?? '{}';
      final history = Map<String, int>.from(jsonDecode(raw));
      final key = word.toUpperCase();
      history[key] = (history[key] ?? 0) + 1;
      await prefs.setString(_wordsHistoryKey, jsonEncode(history));
    } catch (e) {
      debugPrint('❌ Error saving word to history: $e');
    }
  }

  /// Guardar resultado de partida
  static Future<void> saveGame({
    required bool won,
    required List<String> words,
    required int totalScore,
    int? boardSize,
    int? timeSpent,
  }) async {
    try {
      // Guardar estadísticas
      await updatePracticeStats(
        wordsFound: words.length,
        totalScore: totalScore,
        boardSize: boardSize ?? 4,
        timeSpent: timeSpent ?? 0,
      );
      
      // Guardar palabras en historial
      for (var word in words) {
        await saveWordToHistory(word);
      }
      
      debugPrint('✅ Game saved - Words: ${words.length}, Score: $totalScore');
    } catch (e) {
      debugPrint('❌ Error saving game: $e');
    }
  }

  // ============================================================================
  // MÉTODOS AUXILIARES
  // ============================================================================
  
  /// Obtener estadísticas por defecto
  static Map<String, dynamic> _getDefaultStats() {
    return {
      // Generales
      'total_games': 0,
      'total_words_found': 0,
      'total_score': 0,
      'total_time_played': 0,
      'best_score': 0,
      'best_word_streak': 0,
      
      // Práctica
      'practice_games': 0,
      'practice_words': 0,
      'practice_score': 0,
      
      // Multijugador
      'multiplayer_games': 0,
      'multiplayer_wins': 0,
      'multiplayer_words': 0,
      'multiplayer_score': 0,
      
      // Reto diario
      'daily_challenge_attempts': 0,
      'daily_challenge_completed': 0,
      'daily_challenge_streak': 0,
      'best_daily_streak': 0,
      
      // Por tamaño de tablero
      'board_4x4': 0,
      'board_5x5': 0,
      'board_6x6': 0,
      
      // ✨ NUEVO: Estadísticas específicas por tamaño
      'practice_4x4_games': 0,
      'practice_4x4_won': 0,
      'practice_4x4_words': 0,
      'practice_4x4_best_time': 0,
      'practice_4x4_total_time': 0,
      
      'practice_5x5_games': 0,
      'practice_5x5_won': 0,
      'practice_5x5_words': 0,
      'practice_5x5_best_time': 0,
      'practice_5x5_total_time': 0,
      
      'practice_6x6_games': 0,
      'practice_6x6_won': 0,
      'practice_6x6_words': 0,
      'practice_6x6_best_time': 0,
      'practice_6x6_total_time': 0,
    };
  }

  /// Calcular porcentaje de victorias
  static double _calculateWinRate(int wins, int totalGames) {
    if (totalGames == 0) return 0.0;
    return (wins / totalGames) * 100;
  }

  /// Calcular porcentaje de completado
  static double _calculateCompletionRate(int completed, int total) {
    if (total == 0) return 0.0;
    return (completed / total) * 100;
  }

  // ============================================================================
  // MÉTODOS DE UTILIDAD
  // ============================================================================
  
  /// Resetear todas las estadísticas
  static Future<void> resetStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefsKey);
      await prefs.remove(_wordsHistoryKey);
      debugPrint('✅ Stats reset');
    } catch (e) {
      debugPrint('❌ Error resetting stats: $e');
    }
  }

  /// Exportar estadísticas como JSON string
  static Future<String> exportStats() async {
    try {
      final stats = await getStats();
      return jsonEncode(stats);
    } catch (e) {
      debugPrint('❌ Error exporting stats: $e');
      return '{}';
    }
  }

  /// Importar estadísticas desde JSON string
  static Future<void> importStats(String jsonString) async {
    try {
      final stats = jsonDecode(jsonString);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, jsonEncode(stats));
      debugPrint('✅ Stats imported');
    } catch (e) {
      debugPrint('❌ Error importing stats: $e');
    }
  }

  /// Obtener resumen de estadísticas para mostrar
  static Future<Map<String, dynamic>> getSummary() async {
    try {
      final stats = await getStats();
      
      return {
        'total_games': stats['total_games'] ?? 0,
        'total_words': stats['total_words_found'] ?? 0,
        'total_score': stats['total_score'] ?? 0,
        'best_score': stats['best_score'] ?? 0,
        'best_streak': stats['best_word_streak'] ?? 0,
        'practice_games': stats['practice_games'] ?? 0,
        'multiplayer_games': stats['multiplayer_games'] ?? 0,
        'multiplayer_wins': stats['multiplayer_wins'] ?? 0,
        'daily_streak': stats['daily_challenge_streak'] ?? 0,
      };
    } catch (e) {
      debugPrint('❌ Error getting summary: $e');
      return {};
    }
  }

  /// Verificar si es un nuevo récord
  static Future<bool> isNewRecord(int score) async {
    try {
      final stats = await getStats();
      final bestScore = stats['best_score'] ?? 0;
      return score > bestScore;
    } catch (e) {
      debugPrint('❌ Error checking record: $e');
      return false;
    }
  }

  /// Obtener nivel del jugador basado en palabras encontradas
  static Future<String> getPlayerLevel() async {
    try {
      final totalWords = await getTotalWordsFound();
      
      if (totalWords < 50) return 'Principiante';
      if (totalWords < 150) return 'Aficionado';
      if (totalWords < 300) return 'Experto';
      if (totalWords < 500) return 'Maestro';
      return 'Leyenda';
    } catch (e) {
      debugPrint('❌ Error getting player level: $e');
      return 'Principiante';
    }
  }

  /// Obtener progreso hacia el siguiente nivel
  static Future<Map<String, dynamic>> getLevelProgress() async {
    try {
      final totalWords = await getTotalWordsFound();
      
      int currentThreshold = 0;
      int nextThreshold = 50;
      String currentLevel = 'Principiante';
      String nextLevel = 'Aficionado';
      
      if (totalWords >= 500) {
        currentThreshold = 500;
        nextThreshold = 500;
        currentLevel = 'Leyenda';
        nextLevel = 'Leyenda';
      } else if (totalWords >= 300) {
        currentThreshold = 300;
        nextThreshold = 500;
        currentLevel = 'Maestro';
        nextLevel = 'Leyenda';
      } else if (totalWords >= 150) {
        currentThreshold = 150;
        nextThreshold = 300;
        currentLevel = 'Experto';
        nextLevel = 'Maestro';
      } else if (totalWords >= 50) {
        currentThreshold = 50;
        nextThreshold = 150;
        currentLevel = 'Aficionado';
        nextLevel = 'Experto';
      }
      
      final progress = totalWords >= nextThreshold
          ? 100.0
          : ((totalWords - currentThreshold) / (nextThreshold - currentThreshold) * 100);
      
      return {
        'current_level': currentLevel,
        'next_level': nextLevel,
        'total_words': totalWords,
        'current_threshold': currentThreshold,
        'next_threshold': nextThreshold,
        'progress': progress.clamp(0.0, 100.0),
        'words_to_next_level': (nextThreshold - totalWords).clamp(0, nextThreshold),
      };
    } catch (e) {
      debugPrint('❌ Error getting level progress: $e');
      return {
        'current_level': 'Principiante',
        'next_level': 'Aficionado',
        'total_words': 0,
        'current_threshold': 0,
        'next_threshold': 50,
        'progress': 0.0,
        'words_to_next_level': 50,
      };
    }
  }
}