import 'dart:math';
import '../models/game_room.dart';
import '../utils/constants.dart';
import 'dictionary_service.dart';

class GameService {
  static final Random _random = Random();

  /// Genera un tablero aleatorio del tamaño especificado
  static List<List<String>> generateBoard(int size) {
    final board = List<List<String>>.generate(
      size,
      (_) => List<String>.generate(size, (_) => ''),
    );

    // Crear lista de letras según distribución
    final letters = <String>[];
    LetterDistribution.letters.forEach((letter, count) {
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

  /// Encuentra todas las palabras válidas en el tablero usando DFS
  static List<String> findAllWords(List<List<String>> board, [GameLanguage? language]) {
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

