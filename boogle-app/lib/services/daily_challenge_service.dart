// services/daily_challenge_service.dart - VERSIÓN CORREGIDA
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';
import '../models/game_room.dart';
import 'dictionary_service.dart';

class DailyChallengeService {
  static const String _completedPrefix = 'daily_challenge_completed_';
  static const String _resultPrefix = 'daily_challenge_result_';
  static const String _statsPrefix = 'daily_challenge_stats_';

  /// Obtiene la palabra del día para un idioma específico
  static Future<String> getDailyWord(GameLanguage language) async {
    final now = DateTime.now();
    // 🔧 Seed único por día + idioma para palabras diferentes por idioma
    final seed = now.year * 10000 + now.month * 100 + now.day + language.index * 1000;
    final random = Random(seed);
    
    final allWords = DictionaryService.getAllWords(language);
    final sevenLetterWords = allWords.where((word) => word.length == 7).toList();
    
    // 🔧 Diccionario fallback actualizado para 7 idiomas
    if (sevenLetterWords.isEmpty) {
      final fallbackWords = {
        GameLanguage.es: ['EJEMPLO', 'PALABRA', 'LETRIXA', 'TABLERO', 'JUEGOS', 'GANADOR', 'JUGADOR'],
        GameLanguage.enUS: ['EXAMPLE', 'LETRIXA', 'LETTERS', 'PLAYERS', 'GAMING', 'WINNERS', 'FIGHTER'],
        GameLanguage.enGB: ['EXAMPLE', 'LETRIXA', 'LETTERS', 'PLAYERS', 'GAMING', 'WINNERS', 'FIGHTER'],
        GameLanguage.fr: ['EXEMPLE', 'LETRIXA', 'JOUEURS', 'TABLEAU', 'PARTIE', 'GAGNANT', 'COMBATS'],
        GameLanguage.de: ['BEISPIEL', 'LETRIXA', 'SPIELER', 'GEWINNER', 'KAMPFEN', 'BUCHSTAB', 'TABELLE'],
        GameLanguage.ptBR: ['EXEMPLO', 'LETRIXA', 'PALAVRA', 'JOGADOR', 'VENCEDOR', 'PARTIDA', 'TABULEIRO'],
        GameLanguage.ptPT: ['EXEMPLO', 'LETRIXA', 'PALAVRA', 'JOGADOR', 'VENCEDOR', 'PARTIDA', 'TABULEIRO'],
      };
      
      final words = fallbackWords[language];
      if (words == null || words.isEmpty) {
        // Fallback final si no hay palabras para el idioma
        return 'LETRIXA';
      }
      return words[random.nextInt(words.length)];
    }
    
    final selectedWord = sevenLetterWords[random.nextInt(sevenLetterWords.length)];
    return selectedWord.toUpperCase();
  }

  /// Obtiene el número del reto (días desde el 1 de enero de 2026)
  static int getChallengeNumber() {
    final now = DateTime.now();
    final startDate = DateTime(2026, 1, 1);
    final difference = now.difference(startDate);
    return difference.inDays + 1;
  }

  /// Verifica si el reto de hoy ya está completado PARA UN IDIOMA ESPECÍFICO
  static Future<bool> isTodayCompleted(GameLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    final today = _getTodayKey();
    // 🔧 Key específica por idioma
    final key = '$_completedPrefix${language.name}_$today';
    return prefs.getBool(key) ?? false;
  }

  /// Guarda el resultado del reto PARA UN IDIOMA ESPECÍFICO
  static Future<void> saveChallengeResult({
    required int challengeNumber,
    required bool won,
    required int attempts,
    required GameLanguage language,
    required String word,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final today = _getTodayKey();
    // 🔧 Keys específicas por idioma
    final completedKey = '$_completedPrefix${language.name}_$today';
    final resultKey = '$_resultPrefix${language.name}_$today';
    
    await prefs.setBool(completedKey, true);
    await prefs.setString(resultKey, '$challengeNumber|$won|$attempts|$word');
    
    // Actualizar estadísticas POR IDIOMA
    await _updateStats(language, won, attempts);
  }

  /// Obtiene el resultado del reto de hoy si existe PARA UN IDIOMA ESPECÍFICO
  static Future<Map<String, dynamic>?> getTodayResult(GameLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    final today = _getTodayKey();
    // 🔧 Key específica por idioma
    final resultKey = '$_resultPrefix${language.name}_$today';
    
    final resultString = prefs.getString(resultKey);
    if (resultString == null) return null;
    
    final parts = resultString.split('|');
    if (parts.length != 4) return null;
    
    return {
      'challengeNumber': int.parse(parts[0]),
      'won': parts[1] == 'true',
      'attempts': int.parse(parts[2]),
      'word': parts[3],
    };
  }

  /// Obtiene las estadísticas del reto diario PARA UN IDIOMA ESPECÍFICO
  static Future<Map<String, dynamic>> getStats(GameLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    // 🔧 Key específica por idioma
    final statsKey = '$_statsPrefix${language.name}';
    
    final statsString = prefs.getString(statsKey);
    if (statsString == null) {
      return {
        'total': 0,
        'won': 0,
        'winPercentage': 0.0,
        'currentStreak': 0,
        'maxStreak': 0,
        'attempts': [0, 0, 0, 0, 0, 0], // 5 intentos + 1 para fallos
      };
    }
    
    final parts = statsString.split('|');
    if (parts.length < 10) {
      return {
        'total': 0,
        'won': 0,
        'winPercentage': 0.0,
        'currentStreak': 0,
        'maxStreak': 0,
        'attempts': [0, 0, 0, 0, 0, 0],
      };
    }
    
    final total = int.parse(parts[0]);
    final won = int.parse(parts[1]);
    final currentStreak = int.parse(parts[2]);
    final maxStreak = int.parse(parts[3]);
    final attempts = parts.sublist(4, 10).map((e) => int.parse(e)).toList();
    
    return {
      'total': total,
      'won': won,
      'winPercentage': total > 0 ? (won / total * 100) : 0.0,
      'currentStreak': currentStreak,
      'maxStreak': maxStreak,
      'attempts': attempts,
    };
  }

  /// Actualiza las estadísticas después de completar un reto POR IDIOMA
  static Future<void> _updateStats(GameLanguage language, bool won, int attempts) async {
    final prefs = await SharedPreferences.getInstance();
    // 🔧 Key específica por idioma
    final statsKey = '$_statsPrefix${language.name}';
    
    final currentStats = await getStats(language);
    
    final total = currentStats['total'] as int;
    final wonCount = currentStats['won'] as int;
    final currentStreak = currentStats['currentStreak'] as int;
    final maxStreak = currentStats['maxStreak'] as int;
    final attemptsList = currentStats['attempts'] as List<int>;
    
    // Actualizar contadores
    final newTotal = total + 1;
    final newWon = won ? wonCount + 1 : wonCount;
    
    // Actualizar racha
    int newCurrentStreak = currentStreak;
    int newMaxStreak = maxStreak;
    
    if (won) {
      newCurrentStreak = currentStreak + 1;
      if (newCurrentStreak > newMaxStreak) {
        newMaxStreak = newCurrentStreak;
      }
    } else {
      newCurrentStreak = 0;
    }
    
    // Actualizar distribución de intentos
    final newAttemptsList = List<int>.from(attemptsList);
    if (won && attempts >= 1 && attempts <= 5) {
      newAttemptsList[attempts - 1]++;
    } else if (!won) {
      newAttemptsList[5]++; // Fallido
    }
    
    // Guardar estadísticas
    final statsString = [
      newTotal,
      newWon,
      newCurrentStreak,
      newMaxStreak,
      ...newAttemptsList,
    ].join('|');
    
    await prefs.setString(statsKey, statsString);
    
    // Verificar racha: si no jugó ayer, resetear
    await _checkAndUpdateStreak(language);
  }

  /// Verifica si la racha debe resetearse (si no jugó ayer) POR IDIOMA
  static Future<void> _checkAndUpdateStreak(GameLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    // 🔧 Keys específicas por idioma
    final lastPlayedKey = 'daily_challenge_last_played_${language.name}';
    final statsKey = '$_statsPrefix${language.name}';
    
    final today = DateTime.now();
    final todayKey = _getTodayKey();
    final lastPlayed = prefs.getString(lastPlayedKey);
    
    // Guardar que jugó hoy
    await prefs.setString(lastPlayedKey, todayKey);
    
    if (lastPlayed != null) {
      final lastPlayedDate = DateTime.parse(lastPlayed);
      final yesterday = today.subtract(const Duration(days: 1));
      
      // Si el último día jugado NO fue ayer ni hoy, resetear racha
      if (lastPlayedDate.year != yesterday.year ||
          lastPlayedDate.month != yesterday.month ||
          lastPlayedDate.day != yesterday.day) {
        if (lastPlayedDate.year != today.year ||
            lastPlayedDate.month != today.month ||
            lastPlayedDate.day != today.day) {
          // Resetear racha actual
          final currentStats = await getStats(language);
          final total = currentStats['total'] as int;
          final won = currentStats['won'] as int;
          final maxStreak = currentStats['maxStreak'] as int;
          final attemptsList = currentStats['attempts'] as List<int>;
          
          final statsString = [
            total,
            won,
            0, // currentStreak = 0
            maxStreak,
            ...attemptsList,
          ].join('|');
          
          await prefs.setString(statsKey, statsString);
        }
      }
    }
  }

  static String _getTodayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}