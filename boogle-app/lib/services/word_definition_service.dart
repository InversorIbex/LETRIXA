import '../models/game_room.dart';

class WordDefinitionService {
  // Diccionarios de definiciones básicas (puedes expandir esto)
  static final Map<GameLanguage, Map<String, String>> _definitions = {
    GameLanguage.es: {
      // Añade aquí las palabras comunes y sus definiciones
      'PALABRA': 'Unidad lingüística dotada de significado',
      'JUGADOR': 'Persona que participa en un juego',
      'TABLERO': 'Superficie plana sobre la que se juega',
      // ... más palabras
    },
    GameLanguage.en: {
      'PLAYER': 'A person who participates in a game',
      'BOARD': 'A flat surface for playing games',
      // ... más palabras
    },
    GameLanguage.fr: {
      'JOUEUR': 'Personne qui participe à un jeu',
      'TABLEAU': 'Surface plane pour jouer',
      // ... más palabras
    },
  };
  
  /// Obtiene la definición de una palabra
  static String? getDefinition(String word, GameLanguage language) {
    final languageDefinitions = _definitions[language];
    if (languageDefinitions == null) return null;
    
    return languageDefinitions[word.toUpperCase()];
  }
  
  /// Genera una definición genérica si no existe
  static String getGenericDefinition(String word, GameLanguage language) {
    switch (language) {
      case GameLanguage.es:
        return 'Palabra del día: ${word.toUpperCase()}';
      case GameLanguage.en:
        return 'Word of the day: ${word.toUpperCase()}';
      case GameLanguage.fr:
        return 'Mot du jour: ${word.toUpperCase()}';
    }
  }
}