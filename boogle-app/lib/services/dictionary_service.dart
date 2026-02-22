// services/dictionary_service.dart - VERSIÓN ACTUALIZADA CON getAllWords ASYNC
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
  static const String _dictionaryVersion = '4.0'; // Versión 4.0 = 7 idiomas

  static Future<void> initialize() async {
    // Inicializar idioma por defecto
    await initializeLanguage(GameLanguage.enGB);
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
      
      // 🔧 Si la versión no coincide o no hay caché, cargar desde assets
      String assetPath;
      switch (language) {
        case GameLanguage.es:
          assetPath = 'assets/dictionary/spanish_words.json';
          break;
        case GameLanguage.enUS:
        case GameLanguage.enGB:
          assetPath = 'assets/dictionary/english_words.json';
          break;
        case GameLanguage.fr:
          assetPath = 'assets/dictionary/french_words.json';
          break;
        case GameLanguage.de:
          assetPath = 'assets/dictionary/deutsch_words.json';
          break;
        case GameLanguage.ptBR:
        case GameLanguage.ptPT:
          assetPath = 'assets/dictionary/portuguese_words.json';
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
    final lang = language ?? _currentLanguage ?? GameLanguage.enGB;
    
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

  /// 💡 MÉTODO ACTUALIZADO: Obtiene todas las palabras del diccionario para un idioma
  /// Ahora es async para garantizar que el diccionario esté completamente inicializado
  static Future<List<String>> getAllWords(GameLanguage language) async {
    // Si el diccionario no está inicializado, esperar a que se inicialice
    if (_initialized[language] != true) {
      await initializeLanguage(language);
    }
    
    final dictionary = _dictionaries[language];
    if (dictionary == null || dictionary.isEmpty) {
      // Si aún así está vacío, usar diccionario mínimo
      return _getMinimalDictionary(language).toList();
    }
    
    return dictionary.toList();
  }

  // 🔧 ACTUALIZADO: 7 idiomas
  static String _languageToString(GameLanguage language) {
    switch (language) {
      case GameLanguage.es:
        return 'es';
      case GameLanguage.enUS:
        return 'en_US';
      case GameLanguage.enGB:
        return 'en_GB';
      case GameLanguage.fr:
        return 'fr';
      case GameLanguage.de:
        return 'de';
      case GameLanguage.ptBR:
        return 'pt_BR';
      case GameLanguage.ptPT:
        return 'pt_PT';
    }
  }

  // 🔧 ACTUALIZADO: 7 idiomas con diccionarios mínimos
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
        
      case GameLanguage.enUS:
      case GameLanguage.enGB:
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
        
      case GameLanguage.de:
        // Minimales Wörterbuch mit häufigen deutschen Wörtern
        return {
          'HAUS', 'TISCH', 'STUHL', 'HUND', 'KATZE', 'WASSER', 'FEUER', 'ERDE',
          'LUFT', 'SONNE', 'MOND', 'STERN', 'BAUM', 'BLUME', 'BLATT', 'WURZEL',
          'WORT', 'BRIEF', 'TEXT', 'BUCH', 'PAPIER', 'BLEISTIFT', 'STIFT',
          'AUTO', 'WAGEN', 'STRASSE', 'STADT', 'LAND', 'WELT',
          'LIEBE', 'LEBEN', 'ZEIT', 'STUNDE', 'TAG', 'NACHT', 'MORGEN', 'NACHMITTAG',
          'ESSEN', 'BROT', 'MILCH', 'FLEISCH', 'FISCH', 'OBST',
          'APFEL', 'ORANGE', 'BANANE', 'TRAUBE', 'ERDBEERE', 'KIRSCHE',
          'FAMILIE', 'VATER', 'MUTTER', 'BRUDER', 'SCHWESTER', 'SOHN', 'TOCHTER',
          'FREUND', 'FREUNDIN', 'PERSON', 'LEUTE', 'MANN', 'FRAU', 'KIND',
          'SCHULE', 'KLASSE', 'LEHRER', 'SCHULER', 'STUDIEREN', 'LERNEN',
          'ARBEIT', 'BURO', 'GELD', 'KAUFEN', 'VERKAUFEN',
          'MUSIK', 'LIED', 'TANZEN', 'SINGEN', 'SPIELEN', 'INSTRUMENT',
          'SPORT', 'FUSSBALL', 'BASKETBALL', 'TENNIS', 'SCHWIMMEN', 'LAUFEN',
          'FARBE', 'ROT', 'BLAU', 'GRUN', 'GELB', 'SCHWARZ', 'WEISS',
          'ZAHL', 'EINS', 'ZWEI', 'DREI', 'VIER', 'FUNF', 'SECHS', 'SIEBEN',
          'ACHT', 'NEUN', 'ZEHN', 'HUNDERT', 'TAUSEND', 'MILLION',
        };
        
      case GameLanguage.ptBR:
      case GameLanguage.ptPT:
        // Dicionário mínimo com palavras portuguesas comuns
        return {
          'CASA', 'MESA', 'CADEIRA', 'CACHORRO', 'GATO', 'AGUA', 'FOGO', 'TERRA',
          'AR', 'SOL', 'LUA', 'ESTRELA', 'ARVORE', 'FLOR', 'FOLHA', 'RAIZ',
          'PALAVRA', 'LETRA', 'TEXTO', 'LIVRO', 'PAPEL', 'LAPIS', 'CANETA',
          'CARRO', 'AUTO', 'ESTRADA', 'RUA', 'CIDADE', 'PAIS', 'MUNDO',
          'AMOR', 'VIDA', 'TEMPO', 'HORA', 'DIA', 'NOITE', 'MANHA', 'TARDE',
          'COMIDA', 'PAO', 'LEITE', 'OVO', 'CARNE', 'PEIXE', 'FRUTA',
          'MACA', 'LARANJA', 'BANANA', 'UVA', 'MORANGO', 'CEREJA',
          'FAMILIA', 'PAI', 'MAE', 'IRMAO', 'IRMA', 'FILHO', 'FILHA',
          'AMIGO', 'AMIGA', 'PESSOA', 'GENTE', 'HOMEM', 'MULHER', 'CRIANCA',
          'ESCOLA', 'CLASSE', 'PROFESSOR', 'ALUNO', 'ESTUDAR', 'APRENDER',
          'TRABALHO', 'ESCRITORIO', 'EMPREGO', 'DINHEIRO', 'COMPRAR', 'VENDER',
          'MUSICA', 'CANCAO', 'DANCAR', 'CANTAR', 'TOCAR', 'INSTRUMENTO',
          'ESPORTE', 'FUTEBOL', 'BASQUETE', 'TENIS', 'NATACAO', 'CORRER',
          'COR', 'VERMELHO', 'AZUL', 'VERDE', 'AMARELO', 'PRETO', 'BRANCO',
          'NUMERO', 'UM', 'DOIS', 'TRES', 'QUATRO', 'CINCO', 'SEIS', 'SETE',
          'OITO', 'NOVE', 'DEZ', 'CEM', 'MIL', 'MILHAO',
        };
    }
  }
}