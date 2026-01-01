import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';
import '../models/game_room.dart';

class DictionaryService {
  static final Map<GameLanguage, Set<String>> _dictionaries = {};
  static final Map<GameLanguage, bool> _initialized = {};
  static GameLanguage? _currentLanguage;
  
  // Versión del diccionario - incrementar cuando se actualice
  static const String _dictionaryVersion = '3.0'; // Versión 3.0 = Multi-idioma

  static Future<void> initialize() async {
    // Inicializar todos los idiomas
    await initializeLanguage(GameLanguage.es);
  }

  

  static Future<void> initializeLanguage(GameLanguage language) async {
    if (_initialized[language] == true) return;

    try {
      // Intentar cargar desde cache local
      final prefs = await SharedPreferences.getInstance();
      final cachedVersion = prefs.getString('dictionary_version_${_languageToString(language)}');
      final cached = prefs.getString('dictionary_cache_${_languageToString(language)}');
      
      // Si la versión del caché coincide con la actual, usar caché
      if (cached != null && cachedVersion == _dictionaryVersion) {
        _dictionaries[language] = Set<String>.from(jsonDecode(cached));
        _initialized[language] = true;
        _currentLanguage = language;
        return;
      }
      
      // Si la versión no coincide o no hay caché, cargar desde assets
      String assetPath;
      switch (language) {
        case GameLanguage.es:
          assetPath = 'assets/dictionary/spanish_words.json';
          break;
        case GameLanguage.en:
          assetPath = 'assets/dictionary/english_words.json';
          break;
        case GameLanguage.fr:
          assetPath = 'assets/dictionary/french_words.json';
          break;
      }

      // Cargar desde assets
      final String data = await rootBundle.loadString(assetPath);
      final List<dynamic> words = jsonDecode(data);
      _dictionaries[language] = words.map((w) => w.toString().toUpperCase()).toSet();

      // Guardar en cache con la nueva versión
      await prefs.setString('dictionary_cache_${_languageToString(language)}', jsonEncode(_dictionaries[language]!.toList()));
      await prefs.setString('dictionary_version_${_languageToString(language)}', _dictionaryVersion);
      _initialized[language] = true;
      _currentLanguage = language;
    } catch (e) {
      // Si falla, usar diccionario mínimo
      _dictionaries[language] = _getMinimalDictionary(language);
      _initialized[language] = true;
      _currentLanguage = language;
    }
  }

  static void setLanguage(GameLanguage language) {
    _currentLanguage = language;
    // Inicializar el idioma si no está inicializado
    if (_initialized[language] != true) {
      initializeLanguage(language);
    }
  }

  static bool isValidWord(String word, [GameLanguage? language]) {
    final lang = language ?? _currentLanguage ?? GameLanguage.es;
    
    // Asegurar que el diccionario esté inicializado
    if (_initialized[lang] != true) {
      initializeLanguage(lang);
      return false; // Retornar false mientras se carga
    }
    
    final dictionary = _dictionaries[lang];
    if (dictionary == null) return false;
    
    // Rechazar palabras de menos de 3 letras (mínimo según GameConfig)
    if (word.length < GameConfig.minWordLength) return false;
    return dictionary.contains(word.toUpperCase());
  }

  /// Obtiene todas las palabras del diccionario para un idioma
  static List<String> getAllWords(GameLanguage language) {
  if (!_dictionaries.containsKey(language)) {
    initializeLanguage(language);
  }
  
  final dictionary = _dictionaries[language];
  if (dictionary == null) return [];
  
  return dictionary.toList();
}

  static String _languageToString(GameLanguage language) {
    switch (language) {
      case GameLanguage.es:
        return 'es';
      case GameLanguage.en:
        return 'en';
      case GameLanguage.fr:
        return 'fr';
    }
  }

  static Set<String> _getMinimalDictionary(GameLanguage language) {
    switch (language) {
      case GameLanguage.es:
        // Diccionario mínimo con palabras comunes en español
        return {
          'CASA', 'MESA', 'SILLA', 'PERRO', 'GATO', 'AGUA', 'FUEGO', 'TIERRA',
          'AIRE', 'SOL', 'LUNA', 'ESTRELLA', 'ARBOL', 'FLOR', 'HOJA', 'RAIZ',
          'PALABRA', 'LETRA', 'TEXTO', 'LIBRO', 'PAPEL', 'LAPIZ', 'BOLIGRAFO',
          'COCHE', 'AUTO', 'CARRETERA', 'CALLE', 'CIUDAD', 'PAIS', 'MUNDO',
          'AMOR', 'VIDA', 'TIEMPO', 'HORA', 'DIA', 'NOCHE', 'MANANA', 'TARDE',
          'COMIDA', 'PAN', 'LECHE', 'HUEVO', 'CARNE', 'PESCADO', 'FRUTA',
          'MANZANA', 'NARANJA', 'PLATANO', 'UVA', 'FRESA', 'CEREZA',
          'FAMILIA', 'PADRE', 'MADRE', 'HERMANO', 'HERMANA', 'HIJO', 'HIJA',
          'AMIGO', 'AMIGA', 'PERSONA', 'GENTE', 'HOMBRE', 'MUJER', 'NINO',
          'ESCUELA', 'CLASE', 'PROFESOR', 'ALUMNO', 'ESTUDIAR', 'APRENDER',
          'TRABAJO', 'OFICINA', 'EMPLEO', 'DINERO', 'COMPRAR', 'VENDER',
          'MUSICA', 'CANCION', 'BAILAR', 'CANTAR', 'TOCAR', 'INSTRUMENTO',
          'DEPORTE', 'FUTBOL', 'BALONCESTO', 'TENIS', 'NATACION', 'CORRER',
          'COLOR', 'ROJO', 'AZUL', 'VERDE', 'AMARILLO', 'NEGRO', 'BLANCO',
          'NUMERO', 'UNO', 'DOS', 'TRES', 'CUATRO', 'CINCO', 'SEIS', 'SIETE',
          'OCHO', 'NUEVE', 'DIEZ', 'CIEN', 'MIL', 'MILLON',
        };
      case GameLanguage.en:
        // Minimal dictionary with common English words
        return {
          'HOUSE', 'TABLE', 'CHAIR', 'DOG', 'CAT', 'WATER', 'FIRE', 'EARTH',
          'AIR', 'SUN', 'MOON', 'STAR', 'TREE', 'FLOWER', 'LEAF', 'ROOT',
          'WORD', 'LETTER', 'TEXT', 'BOOK', 'PAPER', 'PENCIL', 'PEN',
          'CAR', 'AUTO', 'ROAD', 'STREET', 'CITY', 'COUNTRY', 'WORLD',
          'LOVE', 'LIFE', 'TIME', 'HOUR', 'DAY', 'NIGHT', 'MORNING', 'AFTERNOON',
          'FOOD', 'BREAD', 'MILK', 'EGG', 'MEAT', 'FISH', 'FRUIT',
          'APPLE', 'ORANGE', 'BANANA', 'GRAPE', 'STRAWBERRY', 'CHERRY',
          'FAMILY', 'FATHER', 'MOTHER', 'BROTHER', 'SISTER', 'SON', 'DAUGHTER',
          'FRIEND', 'PERSON', 'PEOPLE', 'MAN', 'WOMAN', 'CHILD',
          'SCHOOL', 'CLASS', 'TEACHER', 'STUDENT', 'STUDY', 'LEARN',
          'WORK', 'OFFICE', 'JOB', 'MONEY', 'BUY', 'SELL',
          'MUSIC', 'SONG', 'DANCE', 'SING', 'PLAY', 'INSTRUMENT',
          'SPORT', 'FOOTBALL', 'BASKETBALL', 'TENNIS', 'SWIMMING', 'RUN',
          'COLOR', 'RED', 'BLUE', 'GREEN', 'YELLOW', 'BLACK', 'WHITE',
          'NUMBER', 'ONE', 'TWO', 'THREE', 'FOUR', 'FIVE', 'SIX', 'SEVEN',
          'EIGHT', 'NINE', 'TEN', 'HUNDRED', 'THOUSAND', 'MILLION',
        };
      case GameLanguage.fr:
        // Dictionnaire minimal avec mots français communs
        return {
          'MAISON', 'TABLE', 'CHAISE', 'CHIEN', 'CHAT', 'EAU', 'FEU', 'TERRE',
          'AIR', 'SOLEIL', 'LUNE', 'ETOILE', 'ARBRE', 'FLEUR', 'FEUILLE', 'RACINE',
          'MOT', 'LETTRE', 'TEXTE', 'LIVRE', 'PAPIER', 'CRAYON', 'STYLO',
          'VOITURE', 'AUTO', 'ROUTE', 'RUE', 'VILLE', 'PAYS', 'MONDE',
          'AMOUR', 'VIE', 'TEMPS', 'HEURE', 'JOUR', 'NUIT', 'MATIN', 'APRESMIDI',
          'NOURRITURE', 'PAIN', 'LAIT', 'OEUF', 'VIANDE', 'POISSON', 'FRUIT',
          'POMME', 'ORANGE', 'BANANE', 'RAISIN', 'FRAISE', 'CERISE',
          'FAMILLE', 'PERE', 'MERE', 'FRERE', 'SOEUR', 'FILS', 'FILLE',
          'AMI', 'AMIE', 'PERSONNE', 'GENS', 'HOMME', 'FEMME', 'ENFANT',
          'ECOLE', 'CLASSE', 'PROFESSEUR', 'ELEVE', 'ETUDIER', 'APPRENDRE',
          'TRAVAIL', 'BUREAU', 'EMPLOI', 'ARGENT', 'ACHETER', 'VENDRE',
          'MUSIQUE', 'CHANSON', 'DANSER', 'CHANTER', 'JOUER', 'INSTRUMENT',
          'SPORT', 'FOOTBALL', 'BASKETBALL', 'TENNIS', 'NATATION', 'COURIR',
          'COULEUR', 'ROUGE', 'BLEU', 'VERT', 'JAUNE', 'NOIR', 'BLANC',
          'NOMBRE', 'UN', 'DEUX', 'TROIS', 'QUATRE', 'CINQ', 'SIX', 'SEPT',
          'HUIT', 'NEUF', 'DIX', 'CENT', 'MILLE', 'MILLION',
        };
    }
  }
}

