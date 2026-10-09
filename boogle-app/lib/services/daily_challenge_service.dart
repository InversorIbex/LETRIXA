// services/daily_challenge_service.dart - VERSIÓN CORREGIDA CON FIX STREAK
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_room.dart';

class DailyChallengeService {
  static const String _completedPrefix = 'daily_challenge_completed_';
  static const String _resultPrefix = 'daily_challenge_result_';
  static const String _statsPrefix = 'daily_challenge_stats_';
  static const String _progressPrefix = 'daily_challenge_progress_';
  static const String _startTimePrefix = 'daily_challenge_start_';

  /// Una misma letra repetida 3+ veces seguidas. Señal de palabra malformada:
  /// corrupción de dígrafos en es/pt (`ll`→`lll`, `rr`→`rrr`) e interjecciones
  /// tipo "AHHH"/"MMM"/"BRRR" presentes en varios diccionarios. NUNCA deben
  /// servirse como palabra del reto diario (aunque en alemán existan compuestos
  /// válidos con triple consonante, son malos candidatos para un juego de
  /// adivinar y los excluimos igual). Red de seguridad independiente del estado
  /// del diccionario.
  static final RegExp _malformedWord = RegExp(r'(.)\1\1');

  /// `true` si la palabra es un candidato "limpio" para el reto diario.
  static bool _isCleanDailyWord(String word) =>
      !_malformedWord.hasMatch(word.toLowerCase());

  /// Semilla FIJA para barajar las listas del reto (idéntica en todos los
  /// dispositivos). Cambiarla reordena para TODOS la secuencia de palabras.
  static const int _dailyShuffleSeed = 20260101;

  /// Caché en memoria de la permutación determinista por idioma.
  static final Map<GameLanguage, List<String>> _dailyWordsCache = {};

  /// Carga el diccionario CURADO del reto diario para [language] (listas de
  /// palabras de 7 letras en `assets/dictionary/daily_challenge/daily_<id>.json`),
  /// lo filtra (7 letras + sin malformaciones) y lo baraja con una semilla FIJA
  /// por idioma. La permutación es la misma para todos los usuarios, así que
  /// recorriéndola por número de reto nadie ve una palabra repetida hasta agotar
  /// la lista (miles de palabras ⇒ años sin repetición).
  static Future<List<String>> _loadDailyWords(GameLanguage language) async {
    final cached = _dailyWordsCache[language];
    if (cached != null) return cached;
    try {
      final raw = await rootBundle.loadString(
        'assets/dictionary/daily_challenge/daily_${language.name}.json',
      );
      final list = (jsonDecode(raw) as List)
          .map((e) => e.toString())
          // El tablero y la rejilla trabajan SIEMPRE en mayúsculas y con 7
          // celdas. Exigimos que la palabra siga teniendo 7 letras en
          // mayúsculas: descarta la 'ß' alemana (toUpperCase → "SS" = 8) y
          // cualquier otro carácter que se expanda. Las demás letras
          // especiales (ä ö ü, ı ş ğ, ł ą ę…) no cambian de longitud y van bien.
          .where((w) =>
              w.length == 7 && w.toUpperCase().length == 7 && _isCleanDailyWord(w))
          .toList()
        ..shuffle(Random(_dailyShuffleSeed + language.index));
      _dailyWordsCache[language] = list;
      return list;
    } catch (e) {
      debugPrint('Reto diario: no se pudo cargar daily_${language.name}.json: $e');
      return const [];
    }
  }

  /// Obtiene la palabra del día para un idioma específico. Recorre la
  /// permutación curada por número de reto (una palabra por día, sin repetir
  /// hasta agotar la lista). Cae a un mini-fallback solo si el asset faltara.
  static Future<String> getDailyWord(GameLanguage language) async {
    final words = await _loadDailyWords(language);
    final challengeIndex = getChallengeNumber() - 1; // 0-based

    if (words.isEmpty) {
      const fallbackWords = {
        GameLanguage.es: ['EJEMPLO', 'PALABRA', 'LETRIXA', 'TABLERO', 'GANADOR', 'JUGADOR', 'PARTIDA'],
        GameLanguage.enUS: ['EXAMPLE', 'LETRIXA', 'LETTERS', 'PLAYERS', 'WINNERS', 'FIGHTER', 'KINGDOM'],
        GameLanguage.enGB: ['EXAMPLE', 'LETRIXA', 'LETTERS', 'PLAYERS', 'WINNERS', 'FIGHTER', 'KINGDOM'],
        GameLanguage.fr: ['EXEMPLE', 'LETRIXA', 'JOUEURS', 'TABLEAU', 'GAGNANT', 'COMBATS', 'ROYAUME'],
        GameLanguage.de: ['LETRIXA', 'SPIELER', 'KAMPFEN', 'TABELLE', 'KONIGEN'],
        GameLanguage.ptBR: ['EXEMPLO', 'LETRIXA', 'PALAVRA', 'JOGADOR', 'PARTIDA', 'VITORIA', 'COMBATE'],
        GameLanguage.ptPT: ['EXEMPLO', 'LETRIXA', 'PALAVRA', 'JOGADOR', 'PARTIDA', 'VITORIA', 'COMBATE'],
      };
      final fb = fallbackWords[language] ?? const ['LETRIXA'];
      return fb[challengeIndex % fb.length];
    }

    final raw = words[challengeIndex % words.length];
    switch (language) {
      case GameLanguage.fr:
        return _withoutFrenchAccents(raw.toUpperCase());
      case GameLanguage.tr:
        // toUpperCase() no conoce el turco: 'i' → 'I' en vez de 'İ'.
        return raw.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();
      default:
        return raw.toUpperCase();
    }
  }

  /// El tablero y el diccionario franceses van SIN acentos (como el español):
  /// la lista curada sí los lleva, así que se quitan al servir la palabra. Se
  /// hace aquí y no en la lista para no alterar la permutación: el reto de cada
  /// día sigue siendo el mismo en versiones viejas y nuevas. Si quitar la
  /// ligadura cambia la longitud (rancœur → RANCOEUR, 8), se deja como estaba.
  static String _withoutFrenchAccents(String word) {
    const map = {
      'À': 'A', 'Â': 'A', 'Ä': 'A', 'Ç': 'C', 'É': 'E', 'È': 'E', 'Ê': 'E',
      'Ë': 'E', 'Î': 'I', 'Ï': 'I', 'Ô': 'O', 'Ö': 'O', 'Ù': 'U', 'Û': 'U',
      'Ü': 'U', 'Ÿ': 'Y',
    };
    final plain = word.split('').map((c) => map[c] ?? c).join();
    return plain.length == word.length ? plain : word;
  }

  /// Día 1 del reto diario: el reto del 2026-07-13 es el #1. Mover esta fecha
  /// renumera la cuenta y reordena qué palabra toca cada día.
  static final DateTime _challengeEpoch = DateTime.utc(2026, 7, 13);

  /// Número del reto de hoy (días de CALENDARIO desde [_challengeEpoch], 1-based).
  ///
  /// Se compara en UTC a partir de la fecha local (no de `DateTime.now()`
  /// directamente): así el contador avanza exactamente a las 00:00 locales, igual
  /// que las claves de SharedPreferences (`_getTodayKey`). Restar instantes reales
  /// daría 24 h "cortas" tras el cambio de hora de primavera y el número no
  /// cambiaría hasta la 01:00, desincronizándose de la fecha guardada.
  static int getChallengeNumber() {
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final number = today.difference(_challengeEpoch).inDays + 1;
    // Un reloj del dispositivo atrasado no debe mostrar "#0" o números negativos.
    return number < 1 ? 1 : number;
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
  /// victoria o por agotar los 5 intentos). También limpia el instante de
  /// inicio persistido.
  static Future<void> clearProgress(GameLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    final today = _getTodayKey();
    await prefs.remove('$_progressPrefix${language.name}_$today');
    await prefs.remove('$_startTimePrefix${language.name}_$today');
  }

  /// Devuelve el instante de inicio del reto de hoy para [language], creándolo
  /// (= ahora) la PRIMERA vez que se abre el reto ese día. Se persiste para que
  /// el cronómetro y los puntos NO se reinicien al cerrar y reabrir la app a
  /// mitad de reto (antes [_startTime] vivía solo en memoria y volvía a 0).
  static Future<DateTime> getOrCreateStartTime(GameLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    final today = _getTodayKey();
    final key = '$_startTimePrefix${language.name}_$today';
    final stored = prefs.getString(key);
    if (stored != null) {
      final parsed = DateTime.tryParse(stored);
      if (parsed != null) return parsed;
    }
    final now = DateTime.now();
    await prefs.setString(key, now.toIso8601String());
    return now;
  }

  /// Devuelve el instante de inicio persistido del reto de hoy para [language]
  /// SIN crearlo. `null` si el jugador aún no ha empezado a jugar hoy. Se usa
  /// para reanudar el cronómetro de un reto ya iniciado sin arrancarlo por el
  /// mero hecho de abrir la pantalla (el crono debe empezar al primer toque).
  static Future<DateTime?> getStartTimeIfExists(GameLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    final today = _getTodayKey();
    final stored = prefs.getString('$_startTimePrefix${language.name}_$today');
    return stored != null ? DateTime.tryParse(stored) : null;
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