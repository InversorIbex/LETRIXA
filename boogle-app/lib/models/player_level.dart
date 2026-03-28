// models/player_level.dart - SISTEMA DE NIVELES
class PlayerLevel {
  final int level;
  final String id;
  final String nameKey; // Para i18n
  final String icon;
  final int requiredPoints;
  final List<String> requiredAchievements; // IDs de logros requeridos

  const PlayerLevel({
    required this.level,
    required this.id,
    required this.nameKey,
    required this.icon,
    required this.requiredPoints,
    required this.requiredAchievements,
  });

  /// Obtener todos los niveles definidos
  static List<PlayerLevel> getAllLevels() {
    return [
      // Nivel 1
      const PlayerLevel(
        level: 1,
        id: 'level_1',
        nameKey: 'levelApprentice',
        icon: '📝',
        requiredPoints: 0,
        requiredAchievements: [],
      ),
      
      // Nivel 2
      const PlayerLevel(
        level: 2,
        id: 'level_2',
        nameKey: 'levelWordHunter',
        icon: '🔍',
        requiredPoints: 50,
        requiredAchievements: ['first_word', 'word_collector_10'],
      ),
      
      // Nivel 3
      const PlayerLevel(
        level: 3,
        id: 'level_3',
        nameKey: 'levelNoviceScribe',
        icon: '✍️',
        requiredPoints: 150,
        requiredAchievements: ['word_collector_50', 'long_word_6'],
      ),
      
      // Nivel 4
      const PlayerLevel(
        level: 4,
        id: 'level_4',
        nameKey: 'levelEmergingPoet',
        icon: '📖',
        requiredPoints: 300,
        requiredAchievements: ['word_collector_100', 'long_word_7', 'daily_first'],
      ),
      
      // Nivel 5
      const PlayerLevel(
        level: 5,
        id: 'level_5',
        nameKey: 'levelBuddingLiterate',
        icon: '🎓',
        requiredPoints: 500,
        requiredAchievements: ['word_collector_250', 'long_words_50_6', 'daily_streak_3'],
      ),
      
      // Nivel 6
      const PlayerLevel(
        level: 6,
        id: 'level_6',
        nameKey: 'levelSkilledOrator',
        icon: '🎤',
        requiredPoints: 800,
        requiredAchievements: ['word_collector_500', 'long_words_100_6', 'multiplayer_first'],
      ),
      
      // Nivel 7
      const PlayerLevel(
        level: 7,
        id: 'level_7',
        nameKey: 'levelVerboseMaster',
        icon: '💬',
        requiredPoints: 1200,
        requiredAchievements: ['word_collector_1000', 'long_words_25_7', 'daily_streak_7', 'multiplayer_wins_5'],
      ),
      
      // Nivel 8
      const PlayerLevel(
        level: 8,
        id: 'level_8',
        nameKey: 'levelLexicalScholar',
        icon: '📚',
        requiredPoints: 1800,
        requiredAchievements: ['word_collector_2500', 'long_words_50_7', 'multiplayer_wins_10'],
      ),
      
      // Nivel 9
      const PlayerLevel(
        level: 9,
        id: 'level_9',
        nameKey: 'levelGrammarSage',
        icon: '🧙',
        requiredPoints: 2500,
        requiredAchievements: ['word_collector_5000', 'long_words_10_8', 'daily_streak_30'],
      ),
      
      // Nivel 10
      const PlayerLevel(
        level: 10,
        id: 'level_10',
        nameKey: 'levelProseVirtuoso',
        icon: '🎨',
        requiredPoints: 3500,
        requiredAchievements: ['word_collector_7500', 'long_words_25_8', 'multiplayer_wins_25'],
      ),
      
      // Nivel 11
      const PlayerLevel(
        level: 11,
        id: 'level_11',
        nameKey: 'levelDictionaryGuardian',
        icon: '🛡️',
        requiredPoints: 5000,
        requiredAchievements: ['word_collector_10000', 'long_words_100_7', 'daily_streak_60'],
      ),
      
      // Nivel 12
      const PlayerLevel(
        level: 12,
        id: 'level_12',
        nameKey: 'levelLinguisticArchitect',
        icon: '🏛️',
        requiredPoints: 7000,
        requiredAchievements: ['word_collector_15000', 'long_words_50_8', 'multiplayer_wins_50'],
      ),
      
      // Nivel 13
      const PlayerLevel(
        level: 13,
        id: 'level_13',
        nameKey: 'levelWordMagician',
        icon: '🪄',
        requiredPoints: 10000,
        requiredAchievements: ['word_collector_25000', 'long_words_100_8', 'daily_streak_100'],
      ),
      
      // Nivel 14
      const PlayerLevel(
        level: 14,
        id: 'level_14',
        nameKey: 'levelSyntaxEmperor',
        icon: '👑',
        requiredPoints: 15000,
        requiredAchievements: ['word_collector_50000', 'multiplayer_wins_100', 'daily_streak_365'],
      ),
      
      // Nivel 15
      const PlayerLevel(
        level: 15,
        id: 'level_15',
        nameKey: 'levelLexicalLegend',
        icon: '⭐',
        requiredPoints: 25000,
        requiredAchievements: ['word_collector_100000', 'multiplayer_wins_250', 'long_words_250_8'],
      ),
    ];
  }

  /// Obtener nivel actual del jugador basado en puntos y logros
  static PlayerLevel getCurrentLevel(int totalPoints, List<String> unlockedAchievementIds) {
    final levels = getAllLevels();
    
    // Comenzar desde el nivel más alto hacia abajo
    for (int i = levels.length - 1; i >= 0; i--) {
      final level = levels[i];
      
      // Verificar si tiene los puntos necesarios
      if (totalPoints >= level.requiredPoints) {
        // Verificar si tiene todos los logros requeridos
        final hasAllAchievements = level.requiredAchievements.every(
          (achievementId) => unlockedAchievementIds.contains(achievementId)
        );
        
        if (hasAllAchievements) {
          return level;
        }
      }
    }
    
    // Retornar nivel 1 por defecto
    return levels[0];
  }

  /// Obtener siguiente nivel
  static PlayerLevel? getNextLevel(int currentLevel) {
    final levels = getAllLevels();
    if (currentLevel >= levels.length) return null;
    return levels[currentLevel]; // currentLevel es índice base-0
  }

  /// Obtener progreso hacia el siguiente nivel
  static Map<String, dynamic> getLevelProgress(
    int totalPoints,
    List<String> unlockedAchievementIds,
  ) {
    final currentLevel = getCurrentLevel(totalPoints, unlockedAchievementIds);
    final nextLevel = getNextLevel(currentLevel.level);
    
    if (nextLevel == null) {
      // Nivel máximo alcanzado
      return {
        'current_level': currentLevel,
        'next_level': null,
        'points_progress': 100.0,
        'achievements_progress': 100.0,
        'overall_progress': 100.0,
        'missing_achievements': <String>[],
      };
    }
    
    // Calcular progreso de puntos
    final pointsNeeded = nextLevel.requiredPoints - currentLevel.requiredPoints;
    final pointsGained = totalPoints - currentLevel.requiredPoints;
    final pointsProgress = pointsNeeded > 0
        ? (pointsGained / pointsNeeded * 100).clamp(0.0, 100.0)
        : 100.0;
    
    // Calcular progreso de logros
    final totalAchievementsNeeded = nextLevel.requiredAchievements.length;
    final achievementsUnlocked = nextLevel.requiredAchievements
        .where((id) => unlockedAchievementIds.contains(id))
        .length;
    final achievementsProgress = totalAchievementsNeeded > 0
        ? (achievementsUnlocked / totalAchievementsNeeded * 100).clamp(0.0, 100.0)
        : 100.0;
    
    // Logros faltantes
    final missingAchievements = nextLevel.requiredAchievements
        .where((id) => !unlockedAchievementIds.contains(id))
        .toList();
    
    // Progreso general (promedio de ambos)
    final overallProgress = (pointsProgress + achievementsProgress) / 2;
    
    return {
      'current_level': currentLevel,
      'next_level': nextLevel,
      'points_progress': pointsProgress,
      'achievements_progress': achievementsProgress,
      'overall_progress': overallProgress,
      'missing_achievements': missingAchievements,
      'points_needed': nextLevel.requiredPoints - totalPoints,
      'achievements_needed': totalAchievementsNeeded - achievementsUnlocked,
    };
  }
}