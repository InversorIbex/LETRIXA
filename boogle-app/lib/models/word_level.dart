// models/word_level.dart — Escalera de niveles por PALABRAS ENCONTRADAS.
//
// Es el progreso "de toda la vida" del jugador (distinto del ELO, que mide cómo
// juegas hoy, y de los logros, que son hitos sueltos).
//
// La escalera anterior se acababa en 500 palabras: un jugador normal tocaba
// techo en un mes y a partir de ahí el perfil no tenía nada que ofrecerle. Esta
// llega a 30.000 con saltos cada vez más grandes (de +50 al principio a +4.000
// al final), así que los primeros niveles caen en la primera sesión —que es
// cuando enganchan— y los últimos son un objetivo de años.
class WordLevel {
  const WordLevel({
    required this.level,
    required this.nameKey,
    required this.icon,
    required this.minWords,
  });

  final int level;

  /// Clave de l10n del nombre del nivel.
  final String nameKey;

  final String icon;

  /// Palabras necesarias para ENTRAR en este nivel.
  final int minWords;

  /// Escalera completa. `minWords` del siguiente = techo de este.
  static const List<WordLevel> ladder = [
    WordLevel(level: 1,  nameKey: 'simpleLevelBeginner',  icon: '🌱', minWords: 0),
    WordLevel(level: 2,  nameKey: 'simpleLevelAmateur',   icon: '📚', minWords: 50),
    WordLevel(level: 3,  nameKey: 'wlApprentice',         icon: '✏️', minWords: 150),
    WordLevel(level: 4,  nameKey: 'wlExplorer',           icon: '🧭', minWords: 300),
    WordLevel(level: 5,  nameKey: 'simpleLevelExpert',    icon: '🎯', minWords: 500),
    WordLevel(level: 6,  nameKey: 'wlVeteran',            icon: '🛡️', minWords: 800),
    WordLevel(level: 7,  nameKey: 'simpleLevelMaster',    icon: '🏆', minWords: 1200),
    WordLevel(level: 8,  nameKey: 'wlScholar',            icon: '🎓', minWords: 1800),
    WordLevel(level: 9,  nameKey: 'wlVirtuoso',           icon: '🎻', minWords: 2600),
    WordLevel(level: 10, nameKey: 'wlChampion',           icon: '🥇', minWords: 3600),
    WordLevel(level: 11, nameKey: 'wlElite',              icon: '💎', minWords: 5000),
    WordLevel(level: 12, nameKey: 'wlSage',               icon: '🦉', minWords: 6800),
    WordLevel(level: 13, nameKey: 'wlGrandMaster',        icon: '♟️', minWords: 9000),
    WordLevel(level: 14, nameKey: 'wlOracle',             icon: '🔮', minWords: 11500),
    WordLevel(level: 15, nameKey: 'wlTitan',              icon: '⚡', minWords: 14500),
    WordLevel(level: 16, nameKey: 'wlMyth',               icon: '🐉', minWords: 18000),
    WordLevel(level: 17, nameKey: 'simpleLevelLegend',    icon: '👑', minWords: 22000),
    WordLevel(level: 18, nameKey: 'wlImmortal',           icon: '🌟', minWords: 26000),
    WordLevel(level: 19, nameKey: 'wlSupreme',            icon: '🏛️', minWords: 30000),
  ];

  static WordLevel get first => ladder.first;
  static WordLevel get last => ladder.last;

  bool get isMax => level == last.level;

  /// Nivel actual según las palabras encontradas.
  static WordLevel forWords(int words) {
    var current = ladder.first;
    for (final l in ladder) {
      if (words >= l.minWords) {
        current = l;
      } else {
        break;
      }
    }
    return current;
  }

  /// Siguiente nivel, o null si ya está en el último.
  static WordLevel? nextAfter(WordLevel level) {
    final i = ladder.indexWhere((l) => l.level == level.level);
    if (i < 0 || i + 1 >= ladder.length) return null;
    return ladder[i + 1];
  }

  /// Progreso 0..1 dentro del nivel actual (1 si ya está en el último).
  static double progress(int words) {
    final current = forWords(words);
    final next = nextAfter(current);
    if (next == null) return 1;
    final span = next.minWords - current.minWords;
    if (span <= 0) return 1;
    return ((words - current.minWords) / span).clamp(0.0, 1.0);
  }

  /// Palabras que faltan para el siguiente nivel (0 si ya está en el último).
  static int wordsToNext(int words) {
    final next = nextAfter(forWords(words));
    if (next == null) return 0;
    return (next.minWords - words).clamp(0, next.minWords);
  }
}
