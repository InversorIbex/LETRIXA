// services/bot_engine.dart
// "Cerebro" de los oponentes BOT. No bloquea la UI:
//   1) El tablero se genera al instante (GameService.generateBoard).
//   2) Aquí se calcula la lista COMPLETA de palabras del tablero en un ISOLATE
//      (compute), igual que el solver existente, así que la UI no se congela.
//   3) Un temporizador va "revelando" palabras con el ritmo y los límites del
//      nivel del bot, acumulando puntuación en vivo (ValueNotifier) para que la
//      pantalla muestre el marcador del bot subiendo.
//
// Uso típico desde la pantalla de partida:
//   final engine = BotEngine(bot);
//   await engine.prepare(board, language);   // rápido, en background
//   engine.start(roundSeconds: 120);         // empieza a "jugar"
//   // ... bind a engine.score / engine.foundWords ...
//   engine.dispose();                        // al salir / fin de ronda

import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/bot_player.dart';
import '../models/game_room.dart';
import 'dictionary_service.dart';
import 'game_service.dart';

class BotEngine {
  BotEngine(this.bot);

  final BotPlayer bot;
  final Random _rng = Random();

  /// Puntuación acumulada del bot (se actualiza en vivo).
  final ValueNotifier<int> score = ValueNotifier<int>(0);

  /// Palabras que el bot ha "encontrado" hasta ahora.
  final ValueNotifier<List<String>> foundWords =
      ValueNotifier<List<String>>(const []);

  /// true cuando el pool de palabras ya está calculado y el bot puede jugar.
  final ValueNotifier<bool> isReady = ValueNotifier<bool>(false);

  /// Cola ordenada de palabras que el bot irá revelando.
  final List<String> _queue = [];
  int _queueIndex = 0;
  Timer? _timer;
  bool _disposed = false;

  /// Calcula el pool de palabras del tablero (en un isolate) y prepara la cola
  /// del bot según su nivel (longitud máxima, cobertura y orden de preferencia).
  Future<void> prepare(
      List<List<String>> board, GameLanguage language) async {
    List<String> solutions;
    try {
      final allWords = await DictionaryService.getAllWords(language);
      solutions = await compute(
        _solveBoardIsolate,
        <String, dynamic>{'board': board, 'dict': allWords},
      );
    } catch (e) {
      // Si el solver falla por cualquier motivo, el bot juega vacío en vez de
      // dejar la partida colgada sin que se llame nunca a start().
      debugPrint('BotEngine.prepare error: $e');
      solutions = const <String>[];
    }
    if (_disposed) return;

    final tuning = bot.tuning;

    // 1) Filtrar por longitud máxima que el bot llega a manejar.
    final candidates = solutions
        .where((w) => w.length <= tuning.maxWordLength && w.length >= 3)
        .toList();

    // 2) Orden de REVELADO (clave para que el bot no sea imbatible):
    //    - easy/medium/hard: aleatorio puro → encuentran palabras "normales".
    //    - expert: aleatorio SESGADO hacia palabras largas (juego más fuerte)
    //      pero NUNCA estrictamente "las mejores primero": antes ordenábamos por
    //      puntuación descendente y el experto volcaba todas las palabras largas
    //      en los primeros segundos (físicamente imbatible). La clave aleatoria
    //      por palabra reparte el valor a lo largo de la ronda.
    final List<String> ordered;
    if (bot.level == BotLevel.expert) {
      final keyed = candidates
          .map((w) => MapEntry(w, _rng.nextDouble() / w.length))
          .toList()
        ..sort((a, b) => a.value.compareTo(b.value));
      ordered = keyed.map((e) => e.key).toList();
    } else {
      ordered = candidates..shuffle(_rng);
    }

    // 3) Aplicar cobertura (techo de cuántas palabras llegaría a encontrar).
    final cap = (ordered.length * tuning.coverage).floor();
    _queue
      ..clear()
      ..addAll(ordered.take(cap.clamp(0, ordered.length)));
    _queueIndex = 0;

    isReady.value = true;
  }

  /// Empieza a revelar palabras durante [roundSeconds]. Idempotente: si ya
  /// estaba corriendo, se reinicia el ritmo.
  void start({required int roundSeconds}) {
    _timer?.cancel();
    if (_disposed || _queue.isEmpty) return;
    _scheduleNext(roundSeconds);
  }

  /// Detiene el bot (fin de ronda o salida de pantalla).
  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    score.dispose();
    foundWords.dispose();
    isReady.dispose();
  }

  // --------------------------------------------------------------------------
  // Internos
  // --------------------------------------------------------------------------
  void _scheduleNext(int roundSeconds) {
    if (_disposed || _queueIndex >= _queue.length) return;

    // Intervalo medio entre hallazgos según el ritmo del nivel, con jitter
    // ±35% para que no parezca un metrónomo.
    final baseMs = (60000 / bot.tuning.wordsPerMinute).round();
    final jitter = 1.0 + (_rng.nextDouble() - 0.5) * 0.7; // 0.65 .. 1.35
    final delay = Duration(milliseconds: (baseMs * jitter).round());

    _timer = Timer(delay, () {
      if (_disposed || _queueIndex >= _queue.length) return;

      final word = _queue[_queueIndex++];
      final newList = List<String>.from(foundWords.value)..add(word);
      foundWords.value = newList;
      score.value += GameService.calculateScore(word);

      _scheduleNext(roundSeconds);
    });
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Entry-point para compute(): resuelve TODAS las palabras del tablero (sin el
// tope por longitud del solver de pistas), con un límite de seguridad para no
// agotar memoria en tableros 6x6 muy ricos. Devuelve palabras en MAYÚSCULAS.
//
// CLAVE: poda por PREFIJO. Sin ella, el DFS explora cada camino posible hasta
// longitud 10 y en tableros 5x5/6x6 explota (millones de caminos → el compute
// nunca terminaba y el bot no encontraba ninguna palabra). Con una lista
// ordenada de palabras y búsqueda binaria, cada rama del DFS se corta en cuanto
// el prefijo formado no es comienzo de ninguna palabra del diccionario.
// ─────────────────────────────────────────────────────────────────────────────
List<String> _solveBoardIsolate(Map<String, dynamic> params) {
  final List<List<String>> board = (params['board'] as List)
      .map((r) => List<String>.from(r as List).map((c) => c.toUpperCase()).toList())
      .toList();

  // Lista ordenada (para prefijos vía búsqueda binaria) + Set (para pertenencia).
  final List<String> sorted =
      (params['dict'] as List).map((w) => w.toString().toUpperCase()).toList()
        ..sort();
  final Set<String> dict = sorted.toSet();

  // ¿[p] es prefijo de alguna palabra del diccionario?
  bool isPrefix(String p) {
    int lo = 0, hi = sorted.length;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (sorted[mid].compareTo(p) < 0) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    return lo < sorted.length && sorted[lo].startsWith(p);
  }

  const int safetyCap = 600;
  final found = <String>{};
  final n = board.length;

  void dfs(int row, int col, String current, Set<String> visited) {
    if (row < 0 || row >= n || col < 0 || col >= n) return;
    final key = '$row,$col';
    if (visited.contains(key)) return;

    final word = current + board[row][col];
    // Poda: si el camino formado ya no es prefijo de ninguna palabra, cortar.
    if (!isPrefix(word)) return;

    if (word.length >= 3 && dict.contains(word)) {
      found.add(word);
      if (found.length >= safetyCap) return;
    }
    if (word.length >= 10) return;

    final newVisited = Set<String>.from(visited)..add(key);
    for (int dr = -1; dr <= 1; dr++) {
      for (int dc = -1; dc <= 1; dc++) {
        if (dr == 0 && dc == 0) continue;
        if (found.length >= safetyCap) return;
        dfs(row + dr, col + dc, word, newVisited);
      }
    }
  }

  for (int r = 0; r < n; r++) {
    for (int c = 0; c < n; c++) {
      if (found.length >= safetyCap) break;
      dfs(r, c, '', <String>{});
    }
  }

  return found.toList();
}
