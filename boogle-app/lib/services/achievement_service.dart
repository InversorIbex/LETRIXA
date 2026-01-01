import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/achievement.dart';
import '../services/notification_service.dart';
import '../services/stats_service.dart';
import '../services/daily_challenge_service.dart';
import '../models/game_room.dart';  

class AchievementService {
  static const String _achievementsKey = 'achievements';
  static List<Achievement>? _cachedAchievements;

  /// Obtener todos los logros definidos
  static List<Achievement> getAllAchievements() {
    return [
      // PALABRAS
      Achievement(
        id: 'first_word',
        title: '¡Primera Palabra!',
        description: 'Encuentra tu primera palabra',
        icon: '🎯',
        category: AchievementCategory.words,
        targetValue: 1,
        points: 10,
      ),
      Achievement(
        id: 'word_collector_10',
        title: 'Coleccionista',
        description: 'Encuentra 10 palabras',
        icon: '📚',
        category: AchievementCategory.words,
        targetValue: 10,
        points: 20,
      ),
      Achievement(
        id: 'word_collector_50',
        title: 'Aficionado',
        description: 'Encuentra 50 palabras',
        icon: '📖',
        category: AchievementCategory.words,
        targetValue: 50,
        points: 50,
      ),
      Achievement(
        id: 'word_collector_100',
        title: 'Experto en Palabras',
        description: 'Encuentra 100 palabras',
        icon: '🎓',
        category: AchievementCategory.words,
        targetValue: 100,
        points: 100,
      ),
      Achievement(
        id: 'word_collector_500',
        title: 'Maestro del Lenguaje',
        description: 'Encuentra 500 palabras',
        icon: '👑',
        category: AchievementCategory.words,
        targetValue: 500,
        points: 250,
      ),
      Achievement(
        id: 'long_word',
        title: 'Palabra Larga',
        description: 'Encuentra una palabra de 7+ letras',
        icon: '📏',
        category: AchievementCategory.words,
        targetValue: 1,
        points: 30,
      ),
      
      // PARTIDAS
      Achievement(
        id: 'first_game',
        title: '¡Primera Partida!',
        description: 'Completa tu primera partida',
        icon: '🎮',
        category: AchievementCategory.games,
        targetValue: 1,
        points: 10,
      ),
      Achievement(
        id: 'first_win',
        title: '¡Primera Victoria!',
        description: 'Gana tu primera partida',
        icon: '🏆',
        category: AchievementCategory.games,
        targetValue: 1,
        points: 25,
      ),
      Achievement(
        id: 'win_streak_3',
        title: 'En Racha',
        description: 'Gana 3 partidas seguidas',
        icon: '🔥',
        category: AchievementCategory.games,
        targetValue: 3,
        points: 50,
      ),
      Achievement(
        id: 'games_10',
        title: 'Jugador Activo',
        description: 'Juega 10 partidas',
        icon: '🎲',
        category: AchievementCategory.games,
        targetValue: 10,
        points: 30,
      ),
      Achievement(
        id: 'games_50',
        title: 'Veterano',
        description: 'Juega 50 partidas',
        icon: '⭐',
        category: AchievementCategory.games,
        targetValue: 50,
        points: 100,
      ),
      
      // RETO DIARIO
      Achievement(
        id: 'daily_first',
        title: 'Primer Reto',
        description: 'Completa tu primer reto diario',
        icon: '📅',
        category: AchievementCategory.dailyChallenge,
        targetValue: 1,
        points: 15,
      ),
      Achievement(
        id: 'daily_streak_3',
        title: 'Racha de 3',
        description: 'Completa el reto diario 3 días seguidos',
        icon: '🔥',
        category: AchievementCategory.dailyChallenge,
        targetValue: 3,
        points: 40,
      ),
      Achievement(
        id: 'daily_streak_7',
        title: 'Semana Perfecta',
        description: 'Completa el reto diario 7 días seguidos',
        icon: '🌟',
        category: AchievementCategory.dailyChallenge,
        targetValue: 7,
        points: 100,
      ),
      Achievement(
        id: 'daily_streak_30',
        title: 'Mes Legendario',
        description: 'Completa el reto diario 30 días seguidos',
        icon: '👑',
        category: AchievementCategory.dailyChallenge,
        targetValue: 30,
        points: 500,
      ),
      Achievement(
        id: 'daily_first_try',
        title: 'Primer Intento',
        description: 'Completa el reto diario en el primer intento',
        icon: '🎯',
        category: AchievementCategory.dailyChallenge,
        targetValue: 1,
        points: 50,
      ),
      
      // SOCIAL
      Achievement(
        id: 'multiplayer_first',
        title: 'Social',
        description: 'Juega tu primera partida multijugador',
        icon: '👥',
        category: AchievementCategory.social,
        targetValue: 1,
        points: 20,
      ),
      Achievement(
        id: 'multiplayer_win',
        title: 'Campeón Multijugador',
        description: 'Gana una partida multijugador',
        icon: '🏅',
        category: AchievementCategory.social,
        targetValue: 1,
        points: 30,
      ),
    ];
  }

  /// Cargar progreso de logros
  static Future<List<Achievement>> loadAchievements() async {
    if (_cachedAchievements != null) return _cachedAchievements!;
    
    final prefs = await SharedPreferences.getInstance();
    final allAchievements = getAllAchievements();
    
    // Cargar progreso guardado
    final savedData = prefs.getString(_achievementsKey);
    if (savedData == null) {
      _cachedAchievements = allAchievements;
      return allAchievements;
    }
    
    final Map<String, dynamic> savedProgress = json.decode(savedData);
    
    // Combinar con progreso guardado
    _cachedAchievements = allAchievements.map((achievement) {
      if (savedProgress.containsKey(achievement.id)) {
        final saved = Achievement.fromJson(savedProgress[achievement.id]);
        return achievement.copyWith(
          currentValue: saved.currentValue,
          isUnlocked: saved.isUnlocked,
          unlockedAt: saved.unlockedAt,
        );
      }
      return achievement;
    }).toList();
    
    return _cachedAchievements!;
  }

  /// Guardar progreso de logros
  static Future<void> _saveAchievements(List<Achievement> achievements) async {
    final prefs = await SharedPreferences.getInstance();
    
    final Map<String, dynamic> data = {};
    for (var achievement in achievements) {
      data[achievement.id] = achievement.toJson();
    }
    
    await prefs.setString(_achievementsKey, json.encode(data));
    _cachedAchievements = achievements;
  }

  /// Actualizar progreso de un logro
  static Future<List<Achievement>> updateProgress(String achievementId, int value) async {
    final achievements = await loadAchievements();
    final index = achievements.indexWhere((a) => a.id == achievementId);
    
    if (index == -1) return achievements;
    
    final achievement = achievements[index];
    if (achievement.isUnlocked) return achievements;
    
    final newValue = (achievement.currentValue + value).clamp(0, achievement.targetValue);
    final updated = achievement.copyWith(currentValue: newValue);
    
    achievements[index] = updated;
    
    // Verificar si se desbloqueó
    if (updated.isCompleted && !updated.isUnlocked) {
      achievements[index] = updated.copyWith(
        isUnlocked: true,
        unlockedAt: DateTime.now(),
      );
      
      // Mostrar notificación
      await _notifyAchievementUnlocked(achievements[index]);
    }
    
    await _saveAchievements(achievements);
    return achievements;
  }

  /// Notificar logro desbloqueado
  static Future<void> _notifyAchievementUnlocked(Achievement achievement) async {
    await NotificationService.showAchievementNotification(
      title: '🏆 ¡Logro Desbloqueado!',
      message: '${achievement.icon} ${achievement.title} (+${achievement.points} pts)',
    );
  }

 /// Verificar todos los logros automáticamente
static Future<void> checkAchievements() async {
  final totalWords = await StatsService.getTotalWordsFound();
  final gamesPlayed = await StatsService.getTotalGamesPlayed();
  final gamesWon = await StatsService.getTotalGamesWon();
  
  // CAMBIO AQUÍ: Obtener idioma del usuario
  final prefs = await SharedPreferences.getInstance();
  final languageStr = prefs.getString('language') ?? 'es';
  final language = GameLanguage.values.firstWhere(
    (e) => e.name == languageStr,
    orElse: () => GameLanguage.es,
  );
  
  final dailyStats = await DailyChallengeService.getStats(language);
  
  // Palabras
  if (totalWords >= 1) await updateProgress('first_word', 1);
  if (totalWords >= 10) await updateProgress('word_collector_10', totalWords);
  if (totalWords >= 50) await updateProgress('word_collector_50', totalWords);
  if (totalWords >= 100) await updateProgress('word_collector_100', totalWords);
  if (totalWords >= 500) await updateProgress('word_collector_500', totalWords);
  
  // Partidas
  if (gamesPlayed >= 1) await updateProgress('first_game', 1);
  if (gamesPlayed >= 10) await updateProgress('games_10', gamesPlayed);
  if (gamesPlayed >= 50) await updateProgress('games_50', gamesPlayed);
  
  // Victorias
  if (gamesWon >= 1) await updateProgress('first_win', 1);
  
  // Reto diario
  final dailyTotal = dailyStats['total'] as int? ?? 0;
  final currentStreak = dailyStats['currentStreak'] as int? ?? 0;
  
  if (dailyTotal >= 1) await updateProgress('daily_first', 1);
  if (currentStreak >= 3) await updateProgress('daily_streak_3', currentStreak);
  if (currentStreak >= 7) await updateProgress('daily_streak_7', currentStreak);
  if (currentStreak >= 30) await updateProgress('daily_streak_30', currentStreak);
}

  /// Obtener puntos totales
  static Future<int> getTotalPoints() async {
    final achievements = await loadAchievements();
    return achievements
        .where((a) => a.isUnlocked)
        .fold<int>(0, (sum, a) => sum + a.points);
  }

  /// Obtener logros por categoría
  static Future<Map<AchievementCategory, List<Achievement>>> getAchievementsByCategory() async {
    final achievements = await loadAchievements();
    final Map<AchievementCategory, List<Achievement>> grouped = {};
    
    for (var category in AchievementCategory.values) {
      grouped[category] = achievements
          .where((a) => a.category == category)
          .toList();
    }
    
    return grouped;
  }

  /// Resetear todos los logros (para testing)
  static Future<void> resetAllAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_achievementsKey);
    _cachedAchievements = null;
  }
}