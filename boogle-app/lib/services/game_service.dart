// services/game_service.dart - VERSIÓN COMPLETA Y DEFINITIVA
import 'package:flutter/foundation.dart';
import 'dart:math';
import '../models/game_room.dart';
import '../utils/constants.dart';
import 'dictionary_service.dart';
import 'score_service.dart';

class GameService {
  static final Random _random = Random();

  /// Genera un tablero aleatorio del tamaño especificado
  static List<List<String>> generateBoard(int size, [GameLanguage? language]) {
    final board = List<List<String>>.generate(
      size,
      (_) => List<String>.generate(size, (_) => ''),
    );

    // Crear lista de letras según distribución del idioma
    final distribution = language != null
        ? LetterDistribution.getLettersForLanguage(language)
        : LetterDistribution.letters;
    final letters = <String>[];
    distribution.forEach((letter, count) {
      for (int i = 0; i < count; i++) {
        letters.add(letter);
      }
    });

    // Llenar tablero
    for (int i = 0; i < size; i++) {
      for (int j = 0; j < size; j++) {
        board[i][j] = letters[_random.nextInt(letters.length)];
      }
    }

    return board;
  }

  /// ✅ Verifica que todas las letras de un path sean adyacentes
  /// Esto asegura que el jugador pueda realmente formar la palabra
  static bool isPathAdjacent(List<Map<String, int>> path) {
    if (path.length < 2) return true;
    
    for (int i = 0; i < path.length - 1; i++) {
      final current = path[i];
      final next = path[i + 1];
      
      final rowDiff = (next['row']! - current['row']!).abs();
      final colDiff = (next['col']! - current['col']!).abs();
      
      // Verificar que sean adyacentes (incluye diagonales)
      // rowDiff y colDiff deben ser 0 o 1, nunca mayores
      if (rowDiff > 1 || colDiff > 1) {
        return false;  // ❌ Letras no adyacentes
      }
      
      // Verificar que no sea la misma celda
      if (rowDiff == 0 && colDiff == 0) {
        return false;  // ❌ Misma celda repetida
      }
    }
    
    return true;  // ✅ Todas las letras son adyacentes
  }

  /// ✅ Genera tablero con 2 palabras bonus VERIFICADAS.
  /// Ejecuta el trabajo pesado en un isolate de fondo para no bloquear la UI.
  static Future<Map<String, dynamic>> generateBoardWithBonus(
    int size,
    GameLanguage language,
  ) async {
    final allWords = await DictionaryService.getAllWords(language);

    // Una sola pasada para separar por longitud (en vez de 3 `.where()` sobre
    // ~131k palabras), y MUESTREO pequeño de cada longitud antes de pasar al
    // isolate. El generador solo prueba ~200 combinaciones, así que no necesita
    // las decenas de miles de palabras del diccionario; copiar todas esas
    // strings al isolate era justo lo que hacía que crear el tablero tardara
    // mucho en móviles flojos. Con unos cientos basta y sobra para la variedad.
    final words4 = <String>[];
    final words5 = <String>[];
    final words6 = <String>[];
    for (final w in allWords) {
      switch (w.length) {
        case 4:
          words4.add(w);
          break;
        case 5:
          words5.add(w);
          break;
        case 6:
          words6.add(w);
          break;
      }
    }

    if (words5.isEmpty || words6.isEmpty) {
      return {
        'board': generateBoard(size, language),
        'bonus': null,
        'hintPath': null,
        'hintWord': null,
      };
    }

    // Muestra aleatoria de cada longitud (sin copiar la lista completa).
    List<String> sample(List<String> src, int n) {
      if (src.length <= n) return List<String>.from(src);
      final seen = <int>{};
      final out = <String>[];
      while (out.length < n) {
        final i = _random.nextInt(src.length);
        if (seen.add(i)) out.add(src[i]);
      }
      return out;
    }

    final sample4 = sample(words4, 120);
    final sample5 = sample(words5, 250);
    final sample6 = sample(words6, 250);

    // Construir el pool de letras del idioma en el isolate principal y pasarlo.
    final letterPool = <String>[];
    LetterDistribution.getLettersForLanguage(language)
        .forEach((letter, count) {
      for (int i = 0; i < count; i++) {
        letterPool.add(letter);
      }
    });

    return compute(_generateBoardWithBonusIsolate, <String, dynamic>{
      'size': size,
      'letterPool': letterPool,
      'words4': sample4,
      'words5': sample5,
      'words6': sample6,
    });
  }

  /// Versión SÍNCRONA y PURA del generador con bonus. Recibe los inputs ya
  /// preparados (pool de letras + listas de palabras por longitud) para que
  /// pueda correr dentro de un isolate de fondo sin necesidad de
  /// `DictionaryService`.
  static Map<String, dynamic> generateBoardWithBonusSync({
    required int size,
    required List<String> letterPool,
    required List<String> words4,
    required List<String> words5,
    required List<String> words6,
  }) {
    List<List<String>> randomFill(int s) => List.generate(
        s, (_) => List.generate(s, (_) => letterPool[_random.nextInt(letterPool.length)]));

    if (words5.isEmpty || words6.isEmpty || letterPool.isEmpty) {
      return {
        'board': randomFill(size),
        'bonus': null,
        'hintPath': null,
        'hintWord': null,
      };
    }

    for (int attempt = 0; attempt < 200; attempt++) {
      final word5 = words5[_random.nextInt(words5.length)].toUpperCase();
      final word6 = words6[_random.nextInt(words6.length)].toUpperCase();

      List<List<String>> board = List.generate(
        size,
        (_) => List.generate(size, (_) => ''),
      );

      final result5 = _placeWordInEmptyBoard(board, word5, size);
      if (result5 == null) continue;
      board = result5['board'];
      final path5 = result5['path'];
      if (!isPathAdjacent(path5)) continue;

      final result6 = _placeWordInEmptyBoard(board, word6, size);
      if (result6 == null) continue;
      board = result6['board'];
      final path6 = result6['path'];
      if (!isPathAdjacent(path6)) continue;

      String? hintWord;
      List<Map<String, int>>? hintPath;
      if (words4.isNotEmpty) {
        for (int h = 0; h < 10; h++) {
          final word4 = words4[_random.nextInt(words4.length)].toUpperCase();
          final result4 = _placeWordInEmptyBoard(board, word4, size);
          if (result4 != null && isPathAdjacent(result4['path'])) {
            board = result4['board'];
            hintWord = word4;
            hintPath = result4['path'];
            break;
          }
        }
      }

      for (int i = 0; i < size; i++) {
        for (int j = 0; j < size; j++) {
          if (board[i][j].isEmpty) {
            board[i][j] = letterPool[_random.nextInt(letterPool.length)];
          }
        }
      }

      if (!_verifyWordInBoard(board, word5, path5) ||
          !_verifyWordInBoard(board, word6, path6)) {
        continue;
      }

      return {
        'board': board,
        'bonus': [
          {'word': word5, 'path': path5, 'basePoints': 5},
          {'word': word6, 'path': path6, 'basePoints': 8},
        ],
        'hintWord': hintWord,
        'hintPath': hintPath,
      };
    }

    return {
      'board': randomFill(size),
      'bonus': null,
      'hintWord': null,
      'hintPath': null,
    };
  }
  
  /// ✅ Colocar palabra en tablero vacío/parcial
  static Map<String, dynamic>? _placeWordInEmptyBoard(
    List<List<String>> board,
    String word,
    int size,
  ) {
    // Copiar tablero
    List<List<String>> newBoard = board.map((row) => List<String>.from(row)).toList();
    
    // Buscar posiciones vacías o ya ocupadas
    List<Map<String, int>> emptyPositions = [];
    for (int i = 0; i < size; i++) {
      for (int j = 0; j < size; j++) {
        emptyPositions.add({'row': i, 'col': j});
      }
    }
    
    // Intentar desde 20 posiciones aleatorias
    emptyPositions.shuffle(_random);
    
    for (var startPos in emptyPositions.take(20)) {
      final startRow = startPos['row']!;
      final startCol = startPos['col']!;
      
      List<Map<String, int>> path = [];
      Set<String> visited = {};
      
      // Colocar primera letra
      newBoard[startRow][startCol] = word[0];
      path.add({'row': startRow, 'col': startCol});
      visited.add('$startRow,$startCol');
      
      int currentRow = startRow;
      int currentCol = startCol;
      
      bool success = true;
      
      // Colocar letras restantes
      for (int i = 1; i < word.length; i++) {
        List<Map<String, int>> adjacent = [];
        
        // Buscar celdas adyacentes disponibles
        for (int dr = -1; dr <= 1; dr++) {
          for (int dc = -1; dc <= 1; dc++) {
            if (dr == 0 && dc == 0) continue;
            
            final newRow = currentRow + dr;
            final newCol = currentCol + dc;
            
            if (newRow >= 0 && newRow < size &&
                newCol >= 0 && newCol < size &&
                !visited.contains('$newRow,$newCol') &&
                (newBoard[newRow][newCol].isEmpty || newBoard[newRow][newCol] == word[i])) {
              adjacent.add({'row': newRow, 'col': newCol});
            }
          }
        }
        
        if (adjacent.isEmpty) {
          success = false;
          break;
        }
        
        // Elegir celda aleatoria
        final nextCell = adjacent[_random.nextInt(adjacent.length)];
        final nextRow = nextCell['row']!;
        final nextCol = nextCell['col']!;
        
        newBoard[nextRow][nextCol] = word[i];
        path.add({'row': nextRow, 'col': nextCol});
        visited.add('$nextRow,$nextCol');
        
        currentRow = nextRow;
        currentCol = nextCol;
      }
      
      if (success) {
        // Verificar que no es línea perfectamente recta
        final rows = path.map((p) => p['row']).toSet();
        final cols = path.map((p) => p['col']).toSet();
        
        if ((rows.length == 1 && cols.length == word.length) ||
            (cols.length == 1 && rows.length == word.length)) {
          continue;
        }
        
        return {
          'board': newBoard,
          'path': path,
        };
      }
      
      // Restaurar tablero para siguiente intento
      newBoard = board.map((row) => List<String>.from(row)).toList();
    }
    
    return null;
  }
  
  /// ✅ Verificar que palabra está realmente en el tablero
  static bool _verifyWordInBoard(
    List<List<String>> board,
    String word,
    List<Map<String, int>> path,
  ) {
    if (path.length != word.length) return false;
    
    for (int i = 0; i < path.length; i++) {
      final pos = path[i];
      final row = pos['row']!;
      final col = pos['col']!;
      
      if (board[row][col] != word[i]) {
        debugPrint('❌ Letra esperada: ${word[i]}, encontrada: ${board[row][col]} en ($row,$col)');
        return false;
      }
    }
    
    return true;
  }

  /// ✅ Intenta colocar una palabra específica en el tablero
  /// Genera paths naturales que son más probables de ser adyacentes
  static Map<String, dynamic>? tryPlaceWord(
    List<List<String>> board,
    String word,
    int size,
  ) {
    // Punto de inicio aleatorio
    final startRow = _random.nextInt(size);
    final startCol = _random.nextInt(size);
    
    List<Map<String, int>> path = [];
    Set<String> visited = {};
    List<List<String>> newBoard = board.map((row) => List<String>.from(row)).toList();
    
    // Colocar primera letra
    newBoard[startRow][startCol] = word[0];
    path.add({'row': startRow, 'col': startCol});
    visited.add('$startRow,$startCol');
    
    int currentRow = startRow;
    int currentCol = startCol;
    
    // Colocar letras restantes
    for (int i = 1; i < word.length; i++) {
      // Encontrar celdas adyacentes disponibles
      List<Map<String, int>> adjacent = [];
      
      for (int dr = -1; dr <= 1; dr++) {
        for (int dc = -1; dc <= 1; dc++) {
          if (dr == 0 && dc == 0) continue;
          
          final newRow = currentRow + dr;
          final newCol = currentCol + dc;
          
          if (newRow >= 0 && newRow < size &&
              newCol >= 0 && newCol < size &&
              !visited.contains('$newRow,$newCol')) {
            adjacent.add({'row': newRow, 'col': newCol});
          }
        }
      }
      
      if (adjacent.isEmpty) {
        return null; // No se puede colocar (sin celdas adyacentes disponibles)
      }
      
      // Elegir celda aleatoria de las adyacentes
      final nextCell = adjacent[_random.nextInt(adjacent.length)];
      final nextRow = nextCell['row']!;
      final nextCol = nextCell['col']!;
      
      newBoard[nextRow][nextCol] = word[i];
      path.add({'row': nextRow, 'col': nextCol});
      visited.add('$nextRow,$nextCol');
      
      currentRow = nextRow;
      currentCol = nextCol;
    }
    
    // ✅ Verificación más permisiva
    // Solo rechazar si es completamente horizontal O completamente vertical
    final rows = path.map((p) => p['row']).toSet();
    final cols = path.map((p) => p['col']).toSet();
    
    // Rechazar solo si es una línea perfectamente recta
    if ((rows.length == 1 && cols.length == word.length) ||  // Horizontal perfecta
        (cols.length == 1 && rows.length == word.length)) {  // Vertical perfecta
      return null; // Demasiado lineal
    }
    
    return {
      'board': newBoard,
      'path': path,
    };
  }

  /// ✅ Encuentra palabras posibles con límites OPTIMIZADOS.
  /// Corre el DFS en un isolate de fondo para no bloquear la UI (antes
  /// congelaba 5–8 s la pantalla y disparaba el ANR de Android).
  static Future<Map<int, List<String>>> findAllPossibleWords(
    List<List<String>> board,
    GameLanguage language,
  ) async {
    final allWords = await DictionaryService.getAllWords(language);
    return compute(_findAllPossibleWordsIsolate, <String, dynamic>{
      'board': board,
      'dict': allWords,
    });
  }

  /// Versión SÍNCRONA y PURA del DFS de búsqueda. Recibe un Set de palabras
  /// válidas (en mayúsculas) y un tablero. No depende de DictionaryService,
  /// así que puede correr en un isolate de fondo.
  static Map<int, List<String>> findAllPossibleWordsSync(
    List<List<String>> board,
    Set<String> dict,
  ) {
    // Cuenta TODAS las palabras del tablero por longitud (3,4,5,6 y 7+). Ya no
    // hay tope por longitud: gracias a la poda por prefijo el coste es de
    // milisegundos, así que el modo explorador puede mostrar el total real.
    final Map<int, Set<String>> wordsByLength = {
      3: {}, 4: {}, 5: {}, 6: {}, 7: {},
    };

    // PODA POR PREFIJO: lista ordenada del diccionario + búsqueda binaria. Sin
    // ella, en tableros pobres en palabras (donde `allFull()` no se cumple
    // nunca) el DFS explora TODOS los caminos hasta longitud 10 y explota
    // combinatoriamente en 5x5/6x6 → era lo que hacía que el modo explorador
    // "tardara mucho en crear el tablero" en móviles lentos. El orden se calcula
    // aquí, dentro del isolate, así que no bloquea la UI.
    final List<String> sorted = dict.toList()..sort();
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

    void dfs(int row, int col, String currentWord, Set<String> visited) {
      if (row < 0 || row >= board.length ||
          col < 0 || col >= board.length ||
          visited.contains('$row,$col')) {
        return;
      }
      final newWord = currentWord + board[row][col];
      // Si el camino formado ya no es prefijo de ninguna palabra, cortar la rama.
      if (!isPrefix(newWord)) return;
      final newVisited = Set<String>.from(visited)..add('$row,$col');

      if (newWord.length >= 3 && dict.contains(newWord)) {
        final cat = newWord.length <= 6 ? newWord.length : 7;
        wordsByLength[cat]!.add(newWord.toLowerCase());
      }

      if (newWord.length >= 10) return;

      for (int dr = -1; dr <= 1; dr++) {
        for (int dc = -1; dc <= 1; dc++) {
          if (dr == 0 && dc == 0) continue;
          dfs(row + dr, col + dc, newWord, newVisited);
        }
      }
    }

    for (int r = 0; r < board.length; r++) {
      for (int c = 0; c < board.length; c++) {
        dfs(r, c, '', <String>{});
      }
    }

    return {
      3: wordsByLength[3]!.toList(),
      4: wordsByLength[4]!.toList(),
      5: wordsByLength[5]!.toList(),
      6: wordsByLength[6]!.toList(),
      7: wordsByLength[7]!.toList(),
    };
  }

  /// Encuentra todas las palabras válidas en el tablero usando DFS
  static List<String> findAllWords(List<List<String>> board, GameLanguage language) {
    final found = <String>{};
    final visited = List.generate(
      board.length,
      (_) => List.generate(board.length, (_) => false),
    );

    void dfs(int row, int col, String currentWord) {
      if (row < 0 ||
          row >= board.length ||
          col < 0 ||
          col >= board.length ||
          visited[row][col]) {
        return;
      }

      currentWord += board[row][col];
      
      if (currentWord.length >= GameConfig.minWordLength &&
          DictionaryService.isValidWord(currentWord, language)) {
        found.add(currentWord);
      }

      if (currentWord.length >= 10) return; // Límite de longitud

      visited[row][col] = true;

      // Explorar 8 direcciones
      for (int dr = -1; dr <= 1; dr++) {
        for (int dc = -1; dc <= 1; dc++) {
          if (dr == 0 && dc == 0) continue;
          dfs(row + dr, col + dc, currentWord);
        }
      }

      visited[row][col] = false;
    }

    for (int i = 0; i < board.length; i++) {
      for (int j = 0; j < board.length; j++) {
        dfs(i, j, '');
      }
    }

    return found.toList()..sort((a, b) => b.length.compareTo(a.length));
  }

  /// Valida si una palabra puede formarse en el tablero
  static bool isValidPath(
    List<List<String>> board,
    String word,
    List<Map<String, int>> path,
  ) {
    if (word.length != path.length) return false;

    // Verificar que las letras coincidan
    for (int i = 0; i < path.length; i++) {
      final pos = path[i];
      if (board[pos['row']!][pos['col']!] != word[i]) {
        return false;
      }
    }

    // Verificar que las celdas sean adyacentes
    for (int i = 1; i < path.length; i++) {
      final prev = path[i - 1];
      final curr = path[i];
      final dr = (curr['row']! - prev['row']!).abs();
      final dc = (curr['col']! - prev['col']!).abs();
      if (dr > 1 || dc > 1 || (dr == 0 && dc == 0)) {
        return false;
      }
    }

    // Verificar que no se repitan celdas
    final positions = path.map((p) => '${p['row']},${p['col']}').toSet();
    if (positions.length != path.length) return false;

    return true;
  }

  /// Calcula la puntuación de una palabra — delega al ScoreService centralizado
  static int calculateScore(String word) =>
      ScoreService.pointsForWord(word);
}

// ─────────────────────────────────────────────────────────────────────────────
// Entry-points para `compute()` (deben ser top-level o static).
// Hacen el trabajo CPU-bound en un isolate de fondo para no bloquear la UI.
// ─────────────────────────────────────────────────────────────────────────────

Map<int, List<String>> _findAllPossibleWordsIsolate(
    Map<String, dynamic> params) {
  final List<List<String>> board = (params['board'] as List)
      .map((r) => List<String>.from(r as List))
      .toList();
  final Set<String> dict = Set<String>.from(params['dict'] as List);
  return GameService.findAllPossibleWordsSync(board, dict);
}

Map<String, dynamic> _generateBoardWithBonusIsolate(
    Map<String, dynamic> params) {
  return GameService.generateBoardWithBonusSync(
    size: params['size'] as int,
    letterPool: (params['letterPool'] as List).cast<String>(),
    words4: (params['words4'] as List).cast<String>(),
    words5: (params['words5'] as List).cast<String>(),
    words6: (params['words6'] as List).cast<String>(),
  );
}