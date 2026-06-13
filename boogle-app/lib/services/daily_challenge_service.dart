// services/daily_challenge_service.dart - VERSIÓN CORREGIDA CON FIX STREAK
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';
import '../models/game_room.dart';
import 'dictionary_service.dart';

class DailyChallengeService {
  static const String _completedPrefix = 'daily_challenge_completed_';
  static const String _resultPrefix = 'daily_challenge_result_';
  static const String _statsPrefix = 'daily_challenge_stats_';
  static const String _progressPrefix = 'daily_challenge_progress_';

  /// Obtiene la palabra del día para un idioma específico
  static Future<String> getDailyWord(GameLanguage language) async {
    final now = DateTime.now();
    // Seed único por día + idioma para palabras diferentes por idioma
    final seed = now.year * 10000 + now.month * 100 + now.day + language.index * 1000;
    final random = Random(seed);
    
    final allWords = await DictionaryService.getAllWords(language);  // ✅ await añadido
    final sevenLetterWords = allWords.where((word) => word.length == 7).toList();
    
    // Diccionario fallback con SOLO palabras de 7 letras
    if (sevenLetterWords.isEmpty) {
      final fallbackWords = {
        GameLanguage.es: ['EJEMPLO', 'PALABRA', 'LETRIXA', 'TABLERO', 'GANADOR', 'JUGADOR', 'PARTIDA'],
        GameLanguage.enUS: ['EXAMPLE', 'LETRIXA', 'LETTERS', 'PLAYERS', 'WINNERS', 'FIGHTER', 'KINGDOM'],
        GameLanguage.enGB: ['EXAMPLE', 'LETRIXA', 'LETTERS', 'PLAYERS', 'WINNERS', 'FIGHTER', 'KINGDOM'],
        GameLanguage.fr: ['EXEMPLE', 'LETRIXA', 'JOUEURS', 'TABLEAU', 'GAGNANT', 'COMBATS', 'ROYAUME'],
        GameLanguage.de: ['BEISPIEL', 'LETRIXA', 'SPIELER', 'GEWINNER', 'KAMPFEN', 'TABELLE', 'KONIGEN'],
        GameLanguage.ptBR: ['EXEMPLO', 'LETRIXA', 'PALAVRA', 'JOGADOR', 'PARTIDA', 'VITORIA', 'COMBATE'],
        GameLanguage.ptPT: ['EXEMPLO', 'LETRIXA', 'PALAVRA', 'JOGADOR', 'PARTIDA', 'VITORIA', 'COMBATE'],
      };
      
      final words = fallbackWords[language];
      if (words == null || words.isEmpty) {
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
    final key = '$_completedPrefix${language.name}_$today';
    return prefs.getBool(key) ?? false;
  }

  /// Verifica si el reto de hoy está completado usando el código de idioma
  /// almacenado en SharedPreferences (e.g. 'es', 'enUS', 'fr').
  static Future<bool> isCompletedToday(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    final today = _getTodayKey();
    final key = '$_completedPrefix${languageCode}_$today';
    return prefs.getBool(key) ?? false;
  }

  /// Guarda el resultado del reto PARA UN IDIOMA ESPECÍFICO.
  ///
  /// [statesEncoded] (opcional): codificación 5x7 de estados de letra
  /// (dígitos 0..3 separados por coma por intento). Necesaria para poder
  /// restaurar el grid de colores al compartir el resultado más tarde.
  /// [attemptsEncoded] (opcional): palabras de cada intento separadas por
  /// coma. Necesaria para repintar el tablero cuando se vuelve a abrir el
  /// reto ya completado.
  static Future<void> saveChallengeResult({
    required int challengeNumber,
    required bool won,
    required int attempts,
    required GameLanguage language,
    required String word,
    String? statesEncoded,
    String? attemptsEncoded,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final today = _getTodayKey();
    final completedKey = '$_completedPrefix${language.name}_$today';
    final resultKey = '$_resultPrefix${language.name}_$today';

    await prefs.setBool(completedKey, true);
    // Formato: challengeNumber|won|attempts|word[|statesEncoded|attemptsEncoded]
    final buffer = StringBuffer('$challengeNumber|$won|$attempts|$word');
    if (statesEncoded != null && attemptsEncoded != null) {
      buffer.write('|$statesEncoded|$attemptsEncoded');
    }
    await prefs.setString(resultKey, buffer.toString());

    // Actualizar estadísticas POR IDIOMA
    await _updateStats(language, won, attempts);
  }

  /// Guarda el progreso EN CURSO del reto de hoy (intentos parciales antes de
  /// terminar) PARA UN IDIOMA ESPECÍFICO. Esto evita que un usuario pueda
  /// "reiniciar" sus intentos cerrando la app a mitad de reto.
  ///
  /// Solo debe llamarse cuando el reto NO está terminado todavía. El resultado
  /// final se guarda con [saveChallengeResult].
  static Future<void> saveProgress({
    required GameLanguage language,
    required int challengeNumber,
    required int currentAttempt,
    required String statesEncoded,
    required String attemptsEncoded,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final today = _getTodayKey();
    final key = '$_progressPrefix${language.name}_$today';
    // Formato: challengeNumber|currentAttempt|statesEncoded|attemptsEncoded
    final value =
        '$challengeNumber|$currentAttempt|$statesEncoded|$attemptsEncoded';
    await prefs.setString(key, value);
  }

  /// Recupera el progreso EN CURSO del reto de hoy si existe (y corresponde al
  /// reto de hoy). Devuelve null si no hay progreso parcial guardado.
  static Future<Map<String, dynamic>?> getProgress(GameLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    final today = _getTodayKey();
    final key = '$_progressPrefix${language.name}_$today';
    final raw = prefs.getString(key);
    if (raw == null) return null;

    final parts = raw.split('|');
    if (parts.length < 4) return null;

    return {
      'challengeNumber': int.tryParse(parts[0]) ?? 0,
      'currentAttempt': int.tryParse(parts[1]) ?? 0,
      'statesEncoded': parts[2],
      'attemptsEncoded': parts[3],
    };
  }

  /// Borra el progreso en curso (se llama al terminar el reto, ya sea por
  /// victoria o por agotar los 5 intentos).
  static Future<void> clearProgress(GameLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    final today = _getTodayKey();
    final key = '$_progressPrefix${language.name}_$today';
    await prefs.remove(key);
  }

  /// Obtiene el resultado del reto de hoy si existe PARA UN IDIOMA ESPECÍFICO
  static Future<Map<String, dynamic>?> getTodayResult(GameLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    final today = _getTodayKey();
    final resultKey = '$_resultPrefix${language.name}_$today';

    final resultString = prefs.getString(resultKey);
    if (resultString == null) return null;

    final parts = resultString.split('|');
    if (parts.length < 4) return null;

    return {
      'challengeNumber': int.parse(parts[0]),
      'won': parts[1] == 'true',
      'attempts': int.parse(parts[2]),
      'word': parts[3],
      // Pueden faltar en resultados guardados con formato anterior
      'statesEncoded': parts.length > 4 ? parts[4] : null,
      'attemptsEncoded': parts.length > 5 ? parts[5] : null,
    };
  }

  /// Obtiene las estadísticas del reto diario PARA UN IDIOMA ESPECÍFICO
  static Future<Map<String, dynamic>> getStats(GameLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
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

  /// Devuelve el estado de cada uno de los últimos [days] días del reto
  /// diario PARA UN IDIOMA: `'won'` (resuelto), `'lost'` (fallado) o
  /// `'none'` (no jugado). El primer elemento es el día más antiguo y el
  /// último es hoy. Se reconstruye a partir de las claves de resultado por
  /// fecha (`daily_challenge_result_<lang>_<YYYY-MM-DD>`).
  static Future<List<String>> getRecentResults(
    GameLanguage language, {
    int days = 28,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now();
    final results = <String>[];

    for (int i = days - 1; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      final key = '$_resultPrefix${language.name}_${_getDateKey(date)}';
      final raw = prefs.getString(key);
      if (raw == null) {
        results.add('none');
        continue;
      }
      final parts = raw.split('|');
      final won = parts.length > 1 && parts[1] == 'true';
      results.add(won ? 'won' : 'lost');
    }
    return results;
  }

  /// Actualiza las estadísticas después de completar un reto POR IDIOMA
  static Future<void> _updateStats(GameLanguage language, bool won, int attempts) async {
    final prefs = await SharedPreferences.getInstance();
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

  /// ✅ CORREGIDO: Verifica si la racha debe resetearse (si no jugó ayer) POR IDIOMA
  static Future<void> _checkAndUpdateStreak(GameLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    final lastPlayedKey = 'daily_challenge_last_played_${language.name}';
    final statsKey = '$_statsPrefix${language.name}';
    
    final today = DateTime.now();
    final todayKey = _getTodayKey();
    final lastPlayedStr = prefs.getString(lastPlayedKey);
    
    // Guardar que jugó hoy
    await prefs.setString(lastPlayedKey, todayKey);
    
    if (lastPlayedStr == null) {
      // Primera vez jugando, no resetear nada
      return;
    }
    
    // Si ya jugó hoy, no hacer nada más
    if (lastPlayedStr == todayKey) {
      return;
    }
    
    // Verificar si jugó ayer
    final yesterday = today.subtract(const Duration(days: 1));
    final yesterdayKey = _getDateKey(yesterday);
    
    // Si el último día NO fue ayer, resetear streak
    if (lastPlayedStr != yesterdayKey) {
      // Resetear currentStreak a 0
      final currentStats = await getStats(language);
      final total = currentStats['total'] as int;
      final won = currentStats['won'] as int;
      final maxStreak = currentStats['maxStreak'] as int;
      final attemptsList = currentStats['attempts'] as List<int>;
      
      final statsString = [
        total,
        won,
        0,  // currentStreak = 0
        maxStreak,
        ...attemptsList,
      ].join('|');
      
      await prefs.setString(statsKey, statsString);
    }
  }

  static String _getTodayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  /// ✅ NUEVO: Helper para formatear cualquier fecha
  static String _getDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}