/// Utilidad para contar palabras por longitud
class WordCounter {
  /// Cuenta palabras por longitud (3, 4, 5, 6+ letras)
  static Map<String, int> countByLength(List<String> words) {
    final counts = <String, int>{
      '3': 0,
      '4': 0,
      '5': 0,
      '6+': 0,
    };
    
    for (final word in words) {
      final length = word.length;
      if (length == 3) {
        counts['3'] = (counts['3'] ?? 0) + 1;
      } else if (length == 4) {
        counts['4'] = (counts['4'] ?? 0) + 1;
      } else if (length == 5) {
        counts['5'] = (counts['5'] ?? 0) + 1;
      } else if (length >= 6) {
        counts['6+'] = (counts['6+'] ?? 0) + 1;
      }
    }
    
    return counts;
  }
  
  /// Obtiene el total de palabras
  static int getTotal(List<String> words) {
    return words.length;
  }
}






