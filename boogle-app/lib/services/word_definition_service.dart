// services/word_definition_service.dart - VERSIÓN CORREGIDA
import '../models/game_room.dart';

class WordDefinitionService {
  // Diccionarios de definiciones básicas por idioma
  static final Map<GameLanguage, Map<String, String>> _definitions = {
    GameLanguage.es: {
      'PALABRA': 'Unidad lingüística dotada de significado',
      'JUGADOR': 'Persona que participa en un juego',
      'TABLERO': 'Superficie plana sobre la que se juega',
      'LETRIXA': 'Juego de palabras conectadas',
      'EJEMPLO': 'Modelo o muestra representativa',
      'GANADOR': 'Persona que vence en una competición',
      'PARTIDA': 'Conjunto de jugadas en un juego',
      'IDIOMA': 'Lengua de un pueblo o nación',
      'DESAFIO': 'Reto o prueba de habilidad',
      'VICTORIA': 'Triunfo en una competencia',
    },
    
    GameLanguage.enUS: {
      'PLAYER': 'A person who participates in a game',
      'BOARD': 'A flat surface for playing games',
      'LETRIXA': 'Word connection game',
      'EXAMPLE': 'A representative model or sample',
      'WINNER': 'Person who wins a competition',
      'GAMING': 'Activity of playing games',
      'FIGHTER': 'One who engages in combat',
      'LETTERS': 'Written symbols representing sounds',
      'PLAYERS': 'People who participate in games',
      'CHALLENGE': 'A test of ability or skill',
    },
    
    GameLanguage.enGB: {
      'PLAYER': 'A person who participates in a game',
      'BOARD': 'A flat surface for playing games',
      'LETRIXA': 'Word connection game',
      'EXAMPLE': 'A representative model or sample',
      'WINNER': 'Person who wins a competition',
      'GAMING': 'Activity of playing games',
      'FIGHTER': 'One who engages in combat',
      'LETTERS': 'Written symbols representing sounds',
      'PLAYERS': 'People who participate in games',
      'CHALLENGE': 'A test of ability or skill',
    },
    
    GameLanguage.fr: {
      'JOUEUR': 'Personne qui participe à un jeu',
      'TABLEAU': 'Surface plane pour jouer',
      'LETRIXA': 'Jeu de connexion de mots',
      'EXEMPLE': 'Modèle ou échantillon représentatif',
      'GAGNANT': 'Personne qui gagne une compétition',
      'PARTIE': 'Ensemble de coups dans un jeu',
      'COMBATS': 'Actions de se battre',
      'JOUEURS': 'Personnes qui participent aux jeux',
      'LANGUE': 'Système de communication',
      'DEFI': 'Test de capacité ou compétence',
    },
    
    GameLanguage.de: {
      'SPIELER': 'Person, die an einem Spiel teilnimmt',
      'TABELLE': 'Flache Oberfläche zum Spielen',
      'LETRIXA': 'Wortverbindungsspiel',
      'BEISPIEL': 'Repräsentatives Modell oder Muster',
      'GEWINNER': 'Person, die einen Wettbewerb gewinnt',
      'KAMPFEN': 'Handlung des Kämpfens',
      'BUCHSTAB': 'Geschriebene Symbole für Laute',
      'SPRACHE': 'System der Kommunikation',
      'WORT': 'Sprachliche Einheit mit Bedeutung',
      'HERAUSFORDERUNG': 'Test der Fähigkeit',
    },
    
    GameLanguage.ptBR: {
      'JOGADOR': 'Pessoa que participa de um jogo',
      'TABULEIRO': 'Superfície plana para jogos',
      'LETRIXA': 'Jogo de conexão de palavras',
      'EXEMPLO': 'Modelo ou amostra representativa',
      'VENCEDOR': 'Pessoa que vence uma competição',
      'PALAVRA': 'Unidade linguística com significado',
      'PARTIDA': 'Conjunto de jogadas em um jogo',
      'IDIOMA': 'Língua de um povo ou nação',
      'DESAFIO': 'Prova de habilidade',
      'VITORIA': 'Triunfo em uma competição',
    },
    
    GameLanguage.ptPT: {
      'JOGADOR': 'Pessoa que participa num jogo',
      'TABULEIRO': 'Superfície plana para jogos',
      'LETRIXA': 'Jogo de ligação de palavras',
      'EXEMPLO': 'Modelo ou amostra representativa',
      'VENCEDOR': 'Pessoa que vence numa competição',
      'PALAVRA': 'Unidade linguística com significado',
      'PARTIDA': 'Conjunto de jogadas num jogo',
      'IDIOMA': 'Língua de um povo ou nação',
      'DESAFIO': 'Prova de habilidade',
      'VITORIA': 'Triunfo numa competição',
    },
  };
  
  /// Obtiene la definición de una palabra en un idioma específico
  static String? getDefinition(String word, GameLanguage language) {
    final languageDefinitions = _definitions[language];
    if (languageDefinitions == null) return null;
    
    return languageDefinitions[word.toUpperCase()];
  }
  
  /// Genera una definición genérica si no existe una específica
  static String getGenericDefinition(String word, GameLanguage language) {
    switch (language) {
      case GameLanguage.es:
        return 'Palabra del día: ${word.toUpperCase()}';
        
      case GameLanguage.enUS:
        return 'Word of the day: ${word.toUpperCase()}';
        
      case GameLanguage.enGB:
        return 'Word of the day: ${word.toUpperCase()}';
        
      case GameLanguage.fr:
        return 'Mot du jour: ${word.toUpperCase()}';
        
      case GameLanguage.de:
        return 'Wort des Tages: ${word.toUpperCase()}';

      case GameLanguage.it:
        return 'Parola del giorno: ${word.toUpperCase()}';

      case GameLanguage.ptBR:
        return 'Palavra do dia: ${word.toUpperCase()}';

      case GameLanguage.ptPT:
        return 'Palavra do dia: ${word.toUpperCase()}';

      case GameLanguage.nl:
        return 'Woord van de dag: ${word.toUpperCase()}';

      case GameLanguage.id:
        return 'Kata hari ini: ${word.toUpperCase()}';

      case GameLanguage.tr:
        return 'Günün kelimesi: ${word.toUpperCase()}';

      case GameLanguage.pl:
        return 'Słowo dnia: ${word.toUpperCase()}';
    }
  }
  
  /// Verifica si existe una definición para una palabra
  static bool hasDefinition(String word, GameLanguage language) {
    return getDefinition(word, language) != null;
  }
  
  /// Obtiene todas las palabras con definición en un idioma
  static List<String> getDefinedWords(GameLanguage language) {
    final languageDefinitions = _definitions[language];
    if (languageDefinitions == null) return [];
    
    return languageDefinitions.keys.toList();
  }
  
  /// Obtiene la definición completa (específica o genérica)
  static String getFullDefinition(String word, GameLanguage language) {
    final specificDefinition = getDefinition(word, language);
    if (specificDefinition != null) {
      return specificDefinition;
    }
    return getGenericDefinition(word, language);
  }
}