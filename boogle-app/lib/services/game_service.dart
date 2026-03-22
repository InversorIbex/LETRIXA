// services/game_service.dart - VERSIÓN COMPLETA Y DEFINITIVA
import 'package:flutter/foundation.dart';
import 'dart:math';
import '../models/game_room.dart';
import '../utils/constants.dart';
import 'dictionary_service.dart';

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

  /// ✅ Genera tablero con 2 palabras bonus VERIFICADAS
  static Future<Map<String, dynamic>> generateBoardWithBonus(
    int size,
    GameLanguage language,
  ) async {
    final allWords = await DictionaryService.getAllWords(language);
    
    // Filtrar palabras
    final words4 = allWords.where((w) => w.length == 4).toList();
    final words5 = allWords.where((w) => w.length == 5).toList();
    final words6 = allWords.where((w) => w.length == 6).toList();
    
    if (words5.isEmpty || words6.isEmpty) {
      return {
        'board': generateBoard(size, language),
        'bonus': null,
        'hintPath': null,
        'hintWord': null,
      };
    }
    
    // ✅ INTENTAR 200 veces
    for (int attempt = 0; attempt < 200; attempt++) {
      final word5 = words5[_random.nextInt(words5.length)].toUpperCase();
      final word6 = words6[_random.nextInt(words6.length)].toUpperCase();
      
      // ✅ EMPEZAR CON TABLERO VACÍO
      List<List<String>> board = List.generate(
        size,
        (_) => List.generate(size, (_) => ''),
      );
      
      // ✅ PASO 1: Colocar palabra de 5 letras
      final result5 = _placeWordInEmptyBoard(board, word5, size);
      if (result5 == null) continue;
      
      board = result5['board'];
      final path5 = result5['path'];
      
      // ✅ Verificar adyacencia
      if (!isPathAdjacent(path5)) continue;
      
      // ✅ PASO 2: Colocar palabra de 6 letras
      final result6 = _placeWordInEmptyBoard(board, word6, size);
      if (result6 == null) continue;
      
      board = result6['board'];
      final path6 = result6['path'];
      
      // ✅ Verificar adyacencia
      if (!isPathAdjacent(path6)) continue;
      
      // ✅ PASO 3: Intentar colocar palabra pista de 4 letras
      String? hintWord;
      List<Map<String, int>>? hintPath;
      
      if (words4.isNotEmpty) {
        for (int hintAttempt = 0; hintAttempt < 10; hintAttempt++) {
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
      
      // ✅ PASO 4: LLENAR resto del tablero con letras del idioma
      final letters = <String>[];
      LetterDistribution.getLettersForLanguage(language).forEach((letter, count) {
        for (int i = 0; i < count; i++) {
          letters.add(letter);
        }
      });
      
      for (int i = 0; i < size; i++) {
        for (int j = 0; j < size; j++) {
          if (board[i][j].isEmpty) {
            board[i][j] = letters[_random.nextInt(letters.length)];
          }
        }
      }
      
      // ✅ VERIFICACIÓN FINAL: Las palabras están realmente en el tablero
      final word5Check = _verifyWordInBoard(board, word5, path5);
      final word6Check = _verifyWordInBoard(board, word6, path6);
      
      if (!word5Check || !word6Check) {
        debugPrint('⚠️ Palabras bonus no verificadas en tablero');
        continue;
      }
      
      // ✅ ÉXITO: Devolver tablero con bonus VERIFICADAS
      return {
        'board': board,
        'bonus': [
          {
            'word': word5,
            'path': path5,
            'basePoints': 50,
          },
          {
            'word': word6,
            'path': path6,
            'basePoints': 80,
          },
        ],
        'hintWord': hintWord,
        'hintPath': hintPath,
      };
    }
    
    // ❌ No se pudo después de 200 intentos → Tablero SIN bonus
    debugPrint('⚠️ No se pudieron colocar palabras bonus después de 200 intentos');
    
    return {
      'board': generateBoard(size),
      'bonus': null,  // ✅ CRÍTICO: NO devolver bonus si no están en tablero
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

  /// ✅ Encuentra palabras posibles con límites OPTIMIZADOS
  static Future<Map<int, List<String>>> findAllPossibleWords(
    List<List<String>> board,
    GameLanguage language,
  ) async {
    // ✅ LÍMITES OPTIMIZADOS para velocidad
    final Map<int, int> maxWordsPerLength = {
      3: 15,   // 15 palabras de 3 letras
      4: 10,   // 10 palabras de 4 letras (era 15)
      5: 7,    // 7 palabras de 5 letras (era 15)
      6: 4,    // 4 palabras de 6 letras (era 5)
      7: 3,    // 3 palabras de 7+ letras
    };
    
    Map<int, Set<String>> wordsByLength = {
      3: {},
      4: {},
      5: {},
      6: {},
      7: {},  // 7+ agrupadas
    };
    
    // Recorrer todas las posiciones como punto de inicio
    for (int row = 0; row < board.length; row++) {
      for (int col = 0; col < board.length; col++) {
        _dfsSearchWords(
          board,
          row,
          col,
          '',
          {},
          wordsByLength,
          language,
          maxWordsPerLength,
        );
      }
    }
    
    // Convertir Sets a Lists
    return {
      3: wordsByLength[3]!.toList(),
      4: wordsByLength[4]!.toList(),
      5: wordsByLength[5]!.toList(),
      6: wordsByLength[6]!.toList(),
      7: wordsByLength[7]!.toList(),
    };
  }

  /// ✅ DFS con límites por longitud
  static void _dfsSearchWords(
    List<List<String>> board,
    int row,
    int col,
    String currentWord,
    Set<String> visited,
    Map<int, Set<String>> results,
    GameLanguage language,
    Map<int, int> maxWordsPerLength,
  ) {
    // Caso base: fuera de límites o ya visitada
    if (row < 0 || row >= board.length ||
        col < 0 || col >= board.length ||
        visited.contains('$row,$col')) {
      return;
    }
    
    // Añadir letra actual
    currentWord += board[row][col];
    visited = Set.from(visited)..add('$row,$col');
    
    // Si es palabra válida de 3+ letras, añadir
    if (currentWord.length >= 3 && 
        DictionaryService.isValidWord(currentWord, language)) {
      int len = currentWord.length;
      int category = len <= 6 ? len : 7;
      
      // Solo añadir si no se alcanzó el límite
      if (results[category]!.length < maxWordsPerLength[category]!) {
        results[category]!.add(currentWord.toLowerCase());
      }
    }
    
    // OPTIMIZACIÓN: Si todas las categorías alcanzaron su límite, parar
    bool allCategoriesFull = true;
    for (var entry in maxWordsPerLength.entries) {
      if (results[entry.key]!.length < entry.value) {
        allCategoriesFull = false;
        break;
      }
    }
    if (allCategoriesFull) return;
    
    // OPTIMIZACIÓN: Límite de profundidad
    if (currentWord.length >= 10) return;
    
    // Explorar vecinos (8 direcciones)
    for (int dr = -1; dr <= 1; dr++) {
      for (int dc = -1; dc <= 1; dc++) {
        if (dr == 0 && dc == 0) continue;
        _dfsSearchWords(
          board,
          row + dr,
          col + dc,
          currentWord,
          visited,
          results,
          language,
          maxWordsPerLength,
        );
      }
    }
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

  /// Calcula la puntuación de una palabra
  /// 3 letras: 1 punto, 4 letras: 2 puntos, 5 letras: 3 puntos, etc.
  static int calculateScore(String word) {
    final length = word.length;
    if (length < 3) return 0;
    // Progresión lineal: puntos = longitud - 2
    return length - 2;
  }
}