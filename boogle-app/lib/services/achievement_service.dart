// services/achievement_service.dart - VERSIÓN CORREGIDA CON NOTIFICACIONES TRADUCIDAS
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/achievement.dart';
import '../models/player_level.dart';
import '../services/notification_service.dart';
import '../services/stats_service.dart';
import '../services/daily_challenge_service.dart';
import '../models/game_room.dart';

class AchievementService {
  static const String _achievementsKey = 'achievements';
  static List<Achievement>? _cachedAchievements;

  /// Obtener todos los logros definidos (80+ logros)
  static List<Achievement> getAllAchievements() {
    return [
      // ============================================================================
      // PALABRAS ENCONTRADAS (15 logros)
      // ============================================================================
      Achievement(
        id: 'first_word',
        title: 'achFirstWord',
        description: 'achFirstWordDesc',
        icon: '🎯',
        category: AchievementCategory.words,
        targetValue: 1,
        points: 10,
      ),
      Achievement(
        id: 'word_collector_10',
        title: 'achWordCollector10',
        description: 'achWordCollector10Desc',
        icon: '📚',
        category: AchievementCategory.words,
        targetValue: 10,
        points: 20,
      ),
      Achievement(
        id: 'word_collector_50',
        title: 'achWordCollector50',
        description: 'achWordCollector50Desc',
        icon: '📖',
        category: AchievementCategory.words,
        targetValue: 50,
        points: 50,
      ),
      Achievement(
        id: 'word_collector_100',
        title: 'achWordCollector100',
        description: 'achWordCollector100Desc',
        icon: '🎓',
        category: AchievementCategory.words,
        targetValue: 100,
        points: 100,
      ),
      Achievement(
        id: 'word_collector_250',
        title: 'achWordCollector250',
        description: 'achWordCollector250Desc',
        icon: '🔍',
        category: AchievementCategory.words,
        targetValue: 250,
        points: 150,
      ),
      Achievement(
        id: 'word_collector_500',
        title: 'achWordCollector500',
        description: 'achWordCollector500Desc',
        icon: '👑',
        category: AchievementCategory.words,
        targetValue: 500,
        points: 250,
      ),
      Achievement(
        id: 'word_collector_1000',
        title: 'achWordCollector1000',
        description: 'achWordCollector1000Desc',
        icon: '⚡',
        category: AchievementCategory.words,
        targetValue: 1000,
        points: 500,
      ),
      Achievement(
        id: 'word_collector_2500',
        title: 'achWordCollector2500',
        description: 'achWordCollector2500Desc',
        icon: '🌟',
        category: AchievementCategory.words,
        targetValue: 2500,
        points: 750,
      ),
      Achievement(
        id: 'word_collector_5000',
        title: 'achWordCollector5000',
        description: 'achWordCollector5000Desc',
        icon: '💎',
        category: AchievementCategory.words,
        targetValue: 5000,
        points: 1000,
      ),
      Achievement(
        id: 'word_collector_7500',
        title: 'achWordCollector7500',
        description: 'achWordCollector7500Desc',
        icon: '🏆',
        category: AchievementCategory.words,
        targetValue: 7500,
        points: 1500,
      ),
      Achievement(
        id: 'word_collector_10000',
        title: 'achWordCollector10000',
        description: 'achWordCollector10000Desc',
        icon: '👑',
        category: AchievementCategory.words,
        targetValue: 10000,
        points: 2000,
      ),
      Achievement(
        id: 'word_collector_15000',
        title: 'achWordCollector15000',
        description: 'achWordCollector15000Desc',
        icon: '🔥',
        category: AchievementCategory.words,
        targetValue: 15000,
        points: 3000,
      ),
      Achievement(
        id: 'word_collector_25000',
        title: 'achWordCollector25000',
        description: 'achWordCollector25000Desc',
        icon: '⚡',
        category: AchievementCategory.words,
        targetValue: 25000,
        points: 5000,
      ),
      Achievement(
        id: 'word_collector_50000',
        title: 'achWordCollector50000',
        description: 'achWordCollector50000Desc',
        icon: '🌌',
        category: AchievementCategory.words,
        targetValue: 50000,
        points: 10000,
      ),
      Achievement(
        id: 'word_collector_100000',
        title: 'achWordCollector100000',
        description: 'achWordCollector100000Desc',
        icon: '⭐',
        category: AchievementCategory.words,
        targetValue: 100000,
        points: 25000,
      ),

      // ============================================================================
      // PALABRAS LARGAS 6+ LETRAS (5 logros)
      // ============================================================================
      Achievement(
        id: 'long_word_6',
        title: 'achLongWord6',
        description: 'achLongWord6Desc',
        icon: '📏',
        category: AchievementCategory.words,
        targetValue: 1,
        points: 30,
      ),
      Achievement(
        id: 'long_words_10_6',
        title: 'achLongWords10_6',
        description: 'achLongWords10_6Desc',
        icon: '📐',
        category: AchievementCategory.words,
        targetValue: 10,
        points: 50,
      ),
      Achievement(
        id: 'long_words_50_6',
        title: 'achLongWords50_6',
        description: 'achLongWords50_6Desc',
        icon: '📊',
        category: AchievementCategory.words,
        targetValue: 50,
        points: 100,
      ),
      Achievement(
        id: 'long_words_100_6',
        title: 'achLongWords100_6',
        description: 'achLongWords100_6Desc',
        icon: '📈',
        category: AchievementCategory.words,
        targetValue: 100,
        points: 200,
      ),
      Achievement(
        id: 'long_words_250_6',
        title: 'achLongWords250_6',
        description: 'achLongWords250_6Desc',
        icon: '🎯',
        category: AchievementCategory.words,
        targetValue: 250,
        points: 500,
      ),

      // ============================================================================
      // PALABRAS LARGAS 7+ LETRAS (6 logros)
      // ============================================================================
      Achievement(
        id: 'long_word_7',
        title: 'achLongWord7',
        description: 'achLongWord7Desc',
        icon: '🎪',
        category: AchievementCategory.words,
        targetValue: 1,
        points: 50,
      ),
      Achievement(
        id: 'long_words_10_7',
        title: 'achLongWords10_7',
        description: 'achLongWords10_7Desc',
        icon: '🎭',
        category: AchievementCategory.words,
        targetValue: 10,
        points: 100,
      ),
      Achievement(
        id: 'long_words_25_7',
        title: 'achLongWords25_7',
        description: 'achLongWords25_7Desc',
        icon: '🎨',
        category: AchievementCategory.words,
        targetValue: 25,
        points: 200,
      ),
      Achievement(
        id: 'long_words_50_7',
        title: 'achLongWords50_7',
        description: 'achLongWords50_7Desc',
        icon: '🎬',
        category: AchievementCategory.words,
        targetValue: 50,
        points: 400,
      ),
      Achievement(
        id: 'long_words_100_7',
        title: 'achLongWords100_7',
        description: 'achLongWords100_7Desc',
        icon: '🎪',
        category: AchievementCategory.words,
        targetValue: 100,
        points: 800,
      ),
      Achievement(
        id: 'long_words_250_7',
        title: 'achLongWords250_7',
        description: 'achLongWords250_7Desc',
        icon: '🏅',
        category: AchievementCategory.words,
        targetValue: 250,
        points: 1500,
      ),

      // ============================================================================
      // PALABRAS LARGAS 8+ LETRAS (7 logros)
      // ============================================================================
      Achievement(
        id: 'long_word_8',
        title: 'achLongWord8',
        description: 'achLongWord8Desc',
        icon: '🚀',
        category: AchievementCategory.words,
        targetValue: 1,
        points: 100,
      ),
      Achievement(
        id: 'long_words_5_8',
        title: 'achLongWords5_8',
        description: 'achLongWords5_8Desc',
        icon: '🛸',
        category: AchievementCategory.words,
        targetValue: 5,
        points: 200,
      ),
      Achievement(
        id: 'long_words_10_8',
        title: 'achLongWords10_8',
        description: 'achLongWords10_8Desc',
        icon: '🌠',
        category: AchievementCategory.words,
        targetValue: 10,
        points: 400,
      ),
      Achievement(
        id: 'long_words_25_8',
        title: 'achLongWords25_8',
        description: 'achLongWords25_8Desc',
        icon: '🌟',
        category: AchievementCategory.words,
        targetValue: 25,
        points: 800,
      ),
      Achievement(
        id: 'long_words_50_8',
        title: 'achLongWords50_8',
        description: 'achLongWords50_8Desc',
        icon: '✨',
        category: AchievementCategory.words,
        targetValue: 50,
        points: 1500,
      ),
      Achievement(
        id: 'long_words_100_8',
        title: 'achLongWords100_8',
        description: 'achLongWords100_8Desc',
        icon: '💫',
        category: AchievementCategory.words,
        targetValue: 100,
        points: 3000,
      ),
      Achievement(
        id: 'long_words_250_8',
        title: 'achLongWords250_8',
        description: 'achLongWords250_8Desc',
        icon: '🌌',
        category: AchievementCategory.words,
        targetValue: 250,
        points: 5000,
      ),

      // ============================================================================
      // MULTIJUGADOR - SOLO VICTORIAS (9 logros)
      // ============================================================================
      Achievement(
        id: 'multiplayer_first',
        title: 'achMultiplayerFirst',
        description: 'achMultiplayerFirstDesc',
        icon: '👥',
        category: AchievementCategory.social,
        targetValue: 1,
        points: 20,
      ),
      Achievement(
        id: 'multiplayer_win',
        title: 'achMultiplayerWin',
        description: 'achMultiplayerWinDesc',
        icon: '🏅',
        category: AchievementCategory.social,
        targetValue: 1,
        points: 30,
      ),
      Achievement(
        id: 'multiplayer_wins_5',
        title: 'achMultiplayerWins5',
        description: 'achMultiplayerWins5Desc',
        icon: '🎖️',
        category: AchievementCategory.social,
        targetValue: 5,
        points: 100,
      ),
      Achievement(
        id: 'multiplayer_wins_10',
        title: 'achMultiplayerWins10',
        description: 'achMultiplayerWins10Desc',
        icon: '🏆',
        category: AchievementCategory.social,
        targetValue: 10,
        points: 200,
      ),
      Achievement(
        id: 'multiplayer_wins_25',
        title: 'achMultiplayerWins25',
        description: 'achMultiplayerWins25Desc',
        icon: '🥇',
        category: AchievementCategory.social,
        targetValue: 25,
        points: 500,
      ),
      Achievement(
        id: 'multiplayer_wins_50',
        title: 'achMultiplayerWins50',
        description: 'achMultiplayerWins50Desc',
        icon: '👑',
        category: AchievementCategory.social,
        targetValue: 50,
        points: 1000,
      ),
      Achievement(
        id: 'multiplayer_wins_100',
        title: 'achMultiplayerWins100',
        description: 'achMultiplayerWins100Desc',
        icon: '💪',
        category: AchievementCategory.social,
        targetValue: 100,
        points: 2000,
      ),
      Achievement(
        id: 'multiplayer_wins_250',
        title: 'achMultiplayerWins250',
        description: 'achMultiplayerWins250Desc',
        icon: '⚔️',
        category: AchievementCategory.social,
        targetValue: 250,
        points: 5000,
      ),
      Achievement(
        id: 'multiplayer_wins_500',
        title: 'achMultiplayerWins500',
        description: 'achMultiplayerWins500Desc',
        icon: '🔱',
        category: AchievementCategory.social,
        targetValue: 500,
        points: 10000,
      ),

      // ============================================================================
      // DAILY CHALLENGE - RACHAS (7 logros)
      // ============================================================================
      Achievement(
        id: 'daily_streak_3',
        title: 'achDailyStreak3',
        description: 'achDailyStreak3Desc',
        icon: '🔥',
        category: AchievementCategory.dailyChallenge,
        targetValue: 3,
        points: 40,
      ),
      Achievement(
        id: 'daily_streak_7',
        title: 'achDailyStreak7',
        description: 'achDailyStreak7Desc',
        icon: '🌟',
        category: AchievementCategory.dailyChallenge,
        targetValue: 7,
        points: 100,
      ),
      Achievement(
        id: 'daily_streak_14',
        title: 'achDailyStreak14',
        description: 'achDailyStreak14Desc',
        icon: '💫',
        category: AchievementCategory.dailyChallenge,
        targetValue: 14,
        points: 200,
      ),
      Achievement(
        id: 'daily_streak_30',
        title: 'achDailyStreak30',
        description: 'achDailyStreak30Desc',
        icon: '👑',
        category: AchievementCategory.dailyChallenge,
        targetValue: 30,
        points: 500,
      ),
      Achievement(
        id: 'daily_streak_60',
        title: 'achDailyStreak60',
        description: 'achDailyStreak60Desc',
        icon: '💎',
        category: AchievementCategory.dailyChallenge,
        targetValue: 60,
        points: 1000,
      ),
      Achievement(
        id: 'daily_streak_100',
        title: 'achDailyStreak100',
        description: 'achDailyStreak100Desc',
        icon: '🏆',
        category: AchievementCategory.dailyChallenge,
        targetValue: 100,
        points: 2000,
      ),
      Achievement(
        id: 'daily_streak_365',
        title: 'achDailyStreak365',
        description: 'achDailyStreak365Desc',
        icon: '⭐',
        category: AchievementCategory.dailyChallenge,
        targetValue: 365,
        points: 10000,
      ),

      // ============================================================================
      // DAILY CHALLENGE - COMPLETADOS (6 logros)
      // ============================================================================
      Achievement(
        id: 'daily_first',
        title: 'achDailyFirst',
        description: 'achDailyFirstDesc',
        icon: '📅',
        category: AchievementCategory.dailyChallenge,
        targetValue: 1,
        points: 15,
      ),
      Achievement(
        id: 'daily_total_10',
        title: 'achDailyTotal10',
        description: 'achDailyTotal10Desc',
        icon: '📆',
        category: AchievementCategory.dailyChallenge,
        targetValue: 10,
        points: 100,
      ),
      Achievement(
        id: 'daily_total_25',
        title: 'achDailyTotal25',
        description: 'achDailyTotal25Desc',
        icon: '🗓️',
        category: AchievementCategory.dailyChallenge,
        targetValue: 25,
        points: 250,
      ),
      Achievement(
        id: 'daily_total_50',
        title: 'achDailyTotal50',
        description: 'achDailyTotal50Desc',
        icon: '📋',
        category: AchievementCategory.dailyChallenge,
        targetValue: 50,
        points: 500,
      ),
      Achievement(
        id: 'daily_total_100',
        title: 'achDailyTotal100',
        description: 'achDailyTotal100Desc',
        icon: '📊',
        category: AchievementCategory.dailyChallenge,
        targetValue: 100,
        points: 1000,
      ),
      Achievement(
        id: 'daily_total_250',
        title: 'achDailyTotal250',
        description: 'achDailyTotal250Desc',
        icon: '📈',
        category: AchievementCategory.dailyChallenge,
        targetValue: 250,
        points: 2500,
      ),

      // ============================================================================
      // ESPECIAL (1 logro)
      // ============================================================================
      Achievement(
        id: 'daily_first_try',
        title: 'achDailyFirstTry',
        description: 'achDailyFirstTryDesc',
        icon: '🎯',
        category: AchievementCategory.dailyChallenge,
        targetValue: 1,
        points: 50,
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

  /// Establecer valor exacto (no sumar)
  static Future<List<Achievement>> setProgress(String achievementId, int value) async {
    final achievements = await loadAchievements();
    final index = achievements.indexWhere((a) => a.id == achievementId);
    
    if (index == -1) return achievements;
    
    final achievement = achievements[index];
    if (achievement.isUnlocked) return achievements;
    
    final newValue = value.clamp(0, achievement.targetValue);
    final updated = achievement.copyWith(currentValue: newValue);
    
    achievements[index] = updated;
    
    // Verificar si se desbloqueó
    if (updated.isCompleted && !updated.isUnlocked) {
      achievements[index] = updated.copyWith(
        isUnlocked: true,
        unlockedAt: DateTime.now(),
      );
      
      await _notifyAchievementUnlocked(achievements[index]);
    }
    
    await _saveAchievements(achievements);
    return achievements;
  }

  /// ✅ CORREGIDO: Notificar logro desbloqueado con traducción
  static Future<void> _notifyAchievementUnlocked(Achievement achievement) async {
    // Obtener idioma actual
    final prefs = await SharedPreferences.getInstance();
    final languageStr = prefs.getString('language') ?? 'es';
    final language = GameLanguage.values.firstWhere(
      (e) => e.name == languageStr,
      orElse: () => GameLanguage.es,
    );
    
    // Obtener título traducido
    final translatedTitle = _getAchievementTitle(achievement.title, language);
    
    await NotificationService.showAchievementNotification(
      title: '🏆 ${_getUnlockedText(language)}',
      message: '${achievement.icon} $translatedTitle (+${achievement.points} pts)',
    );
  }

  /// Verificar todos los logros automáticamente
  static Future<void> checkAchievements() async {
    // Obtener estadísticas
    final totalWords = await StatsService.getTotalWordsFound();
    final multiplayerWins = await _getMultiplayerWins();
    
    final prefs = await SharedPreferences.getInstance();
    final languageStr = prefs.getString('language') ?? 'es';
    final language = GameLanguage.values.firstWhere(
      (e) => e.name == languageStr,
      orElse: () => GameLanguage.es,
    );
    
    final dailyStats = await DailyChallengeService.getStats(language);
    final currentStreak = dailyStats['currentStreak'] as int? ?? 0;
    final dailyTotal = dailyStats['total'] as int? ?? 0;
    
    // Obtener conteo de palabras largas
    final longWords6 = await _countLongWords(6);
    final longWords7 = await _countLongWords(7);
    final longWords8 = await _countLongWords(8);
    
    // ============================================================================
    // PALABRAS ENCONTRADAS (progresivo)
    // ============================================================================
    await setProgress('first_word', totalWords >= 1 ? 1 : 0);
    await setProgress('word_collector_10', totalWords.clamp(0, 10));
    await setProgress('word_collector_50', totalWords.clamp(0, 50));
    await setProgress('word_collector_100', totalWords.clamp(0, 100));
    await setProgress('word_collector_250', totalWords.clamp(0, 250));
    await setProgress('word_collector_500', totalWords.clamp(0, 500));
    await setProgress('word_collector_1000', totalWords.clamp(0, 1000));
    await setProgress('word_collector_2500', totalWords.clamp(0, 2500));
    await setProgress('word_collector_5000', totalWords.clamp(0, 5000));
    await setProgress('word_collector_7500', totalWords.clamp(0, 7500));
    await setProgress('word_collector_10000', totalWords.clamp(0, 10000));
    await setProgress('word_collector_15000', totalWords.clamp(0, 15000));
    await setProgress('word_collector_25000', totalWords.clamp(0, 25000));
    await setProgress('word_collector_50000', totalWords.clamp(0, 50000));
    await setProgress('word_collector_100000', totalWords.clamp(0, 100000));
    
    // ============================================================================
    // PALABRAS LARGAS 6+
    // ============================================================================
    await setProgress('long_word_6', longWords6 >= 1 ? 1 : 0);
    await setProgress('long_words_10_6', longWords6.clamp(0, 10));
    await setProgress('long_words_50_6', longWords6.clamp(0, 50));
    await setProgress('long_words_100_6', longWords6.clamp(0, 100));
    await setProgress('long_words_250_6', longWords6.clamp(0, 250));
    
    // ============================================================================
    // PALABRAS LARGAS 7+
    // ============================================================================
    await setProgress('long_word_7', longWords7 >= 1 ? 1 : 0);
    await setProgress('long_words_10_7', longWords7.clamp(0, 10));
    await setProgress('long_words_25_7', longWords7.clamp(0, 25));
    await setProgress('long_words_50_7', longWords7.clamp(0, 50));
    await setProgress('long_words_100_7', longWords7.clamp(0, 100));
    await setProgress('long_words_250_7', longWords7.clamp(0, 250));
    
    // ============================================================================
    // PALABRAS LARGAS 8+
    // ============================================================================
    await setProgress('long_word_8', longWords8 >= 1 ? 1 : 0);
    await setProgress('long_words_5_8', longWords8.clamp(0, 5));
    await setProgress('long_words_10_8', longWords8.clamp(0, 10));
    await setProgress('long_words_25_8', longWords8.clamp(0, 25));
    await setProgress('long_words_50_8', longWords8.clamp(0, 50));
    await setProgress('long_words_100_8', longWords8.clamp(0, 100));
    await setProgress('long_words_250_8', longWords8.clamp(0, 250));
    
    // ============================================================================
    // MULTIJUGADOR (solo victorias)
    // ============================================================================
    await setProgress('multiplayer_first', multiplayerWins >= 1 ? 1 : 0);
    await setProgress('multiplayer_win', multiplayerWins >= 1 ? 1 : 0);
    await setProgress('multiplayer_wins_5', multiplayerWins.clamp(0, 5));
    await setProgress('multiplayer_wins_10', multiplayerWins.clamp(0, 10));
    await setProgress('multiplayer_wins_25', multiplayerWins.clamp(0, 25));
    await setProgress('multiplayer_wins_50', multiplayerWins.clamp(0, 50));
    await setProgress('multiplayer_wins_100', multiplayerWins.clamp(0, 100));
    await setProgress('multiplayer_wins_250', multiplayerWins.clamp(0, 250));
    await setProgress('multiplayer_wins_500', multiplayerWins.clamp(0, 500));
    
    // ============================================================================
    // DAILY CHALLENGE - Rachas
    // ============================================================================
    await setProgress('daily_streak_3', currentStreak.clamp(0, 3));
    await setProgress('daily_streak_7', currentStreak.clamp(0, 7));
    await setProgress('daily_streak_14', currentStreak.clamp(0, 14));
    await setProgress('daily_streak_30', currentStreak.clamp(0, 30));
    await setProgress('daily_streak_60', currentStreak.clamp(0, 60));
    await setProgress('daily_streak_100', currentStreak.clamp(0, 100));
    await setProgress('daily_streak_365', currentStreak.clamp(0, 365));
    
    // ============================================================================
    // DAILY CHALLENGE - Total completados
    // ============================================================================
    await setProgress('daily_first', dailyTotal >= 1 ? 1 : 0);
    await setProgress('daily_total_10', dailyTotal.clamp(0, 10));
    await setProgress('daily_total_25', dailyTotal.clamp(0, 25));
    await setProgress('daily_total_50', dailyTotal.clamp(0, 50));
    await setProgress('daily_total_100', dailyTotal.clamp(0, 100));
    await setProgress('daily_total_250', dailyTotal.clamp(0, 250));
  }

  /// Obtener victorias multijugador (SOLO)
  static Future<int> _getMultiplayerWins() async {
    final stats = await StatsService.getStats();
    return (stats['multiplayer_wins'] ?? 0) as int;
  }

  /// Contar palabras largas por longitud mínima
  static Future<int> _countLongWords(int minLength) async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString('words_history');
    
    if (historyJson == null) return 0;
    
    final List<dynamic> wordsList = json.decode(historyJson);
    return wordsList.where((word) => word.toString().length >= minLength).length;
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

  /// Obtener nivel actual del jugador
  static Future<PlayerLevel> getCurrentPlayerLevel() async {
    final totalPoints = await getTotalPoints();
    final achievements = await loadAchievements();
    final unlockedIds = achievements
        .where((a) => a.isUnlocked)
        .map((a) => a.id)
        .toList();
    
    return PlayerLevel.getCurrentLevel(totalPoints, unlockedIds);
  }

  /// Obtener progreso hacia el siguiente nivel
  static Future<Map<String, dynamic>> getLevelProgress() async {
    final totalPoints = await getTotalPoints();
    final achievements = await loadAchievements();
    final unlockedIds = achievements
        .where((a) => a.isUnlocked)
        .map((a) => a.id)
        .toList();
    
    return PlayerLevel.getLevelProgress(totalPoints, unlockedIds);
  }

  /// Resetear todos los logros (para testing)
  static Future<void> resetAllAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_achievementsKey);
    _cachedAchievements = null;
  }

  // ============================================================================
  // ✅ MÉTODOS HELPER PARA TRADUCCIONES
  // ============================================================================

  /// Helper: Texto "¡Logro Desbloqueado!" en cada idioma
  static String _getUnlockedText(GameLanguage language) {
    switch (language) {
      case GameLanguage.es:
        return '¡Logro Desbloqueado!';
      case GameLanguage.enUS:
      case GameLanguage.enGB:
        return 'Achievement Unlocked!';
      case GameLanguage.fr:
        return 'Succès Débloqué!';
      case GameLanguage.de:
        return 'Erfolg Freigeschaltet!';
      case GameLanguage.ptBR:
      case GameLanguage.ptPT:
        return 'Conquista Desbloqueada!';
    }
  }

  /// Helper: Título del logro traducido
  static String _getAchievementTitle(String titleKey, GameLanguage language) {
    // Mapa de traducciones por idioma (solo los más comunes)
    final translations = {
      'es': {
        'achFirstWord': 'Primera Palabra',
        'achWordCollector10': 'Coleccionista Novato',
        'achWordCollector50': 'Coleccionista',
        'achWordCollector100': 'Gran Coleccionista',
        'achWordCollector250': 'Maestro de Palabras',
        'achWordCollector500': 'Rey de Palabras',
        'achWordCollector1000': 'Leyenda de Palabras',
        'achWordCollector2500': 'Superestrella',
        'achWordCollector5000': 'Diamante',
        'achLongWord6': 'Palabra Larga',
        'achLongWord7': 'Palabrota',
        'achLongWord8': 'Mega Palabra',
        'achMultiplayerFirst': 'Primera Batalla',
        'achMultiplayerWin': 'Primera Victoria',
        'achMultiplayerWins5': 'Guerrero',
        'achMultiplayerWins10': 'Campeón',
        'achDailyStreak3': 'Racha de 3',
        'achDailyStreak7': 'Semana Perfecta',
        'achDailyStreak14': 'Dos Semanas',
        'achDailyStreak30': 'Mes Completo',
        'achDailyFirst': 'Primer Reto',
        'achDailyFirstTry': 'Perfecto',
      },
      'en': {
        'achFirstWord': 'First Word',
        'achWordCollector10': 'Rookie Collector',
        'achWordCollector50': 'Collector',
        'achWordCollector100': 'Great Collector',
        'achWordCollector250': 'Word Master',
        'achWordCollector500': 'Word King',
        'achWordCollector1000': 'Word Legend',
        'achWordCollector2500': 'Superstar',
        'achWordCollector5000': 'Diamond',
        'achLongWord6': 'Long Word',
        'achLongWord7': 'Big Word',
        'achLongWord8': 'Mega Word',
        'achMultiplayerFirst': 'First Battle',
        'achMultiplayerWin': 'First Victory',
        'achMultiplayerWins5': 'Warrior',
        'achMultiplayerWins10': 'Champion',
        'achDailyStreak3': '3-Day Streak',
        'achDailyStreak7': 'Perfect Week',
        'achDailyStreak14': 'Two Weeks',
        'achDailyStreak30': 'Full Month',
        'achDailyFirst': 'First Challenge',
        'achDailyFirstTry': 'Perfect',
      },
      'fr': {
        'achFirstWord': 'Premier Mot',
        'achWordCollector10': 'Collectionneur Débutant',
        'achWordCollector50': 'Collectionneur',
        'achWordCollector100': 'Grand Collectionneur',
        'achWordCollector250': 'Maître des Mots',
        'achWordCollector500': 'Roi des Mots',
        'achWordCollector1000': 'Légende des Mots',
        'achWordCollector2500': 'Superstar',
        'achWordCollector5000': 'Diamant',
        'achLongWord6': 'Mot Long',
        'achLongWord7': 'Grand Mot',
        'achLongWord8': 'Méga Mot',
        'achMultiplayerFirst': 'Première Bataille',
        'achMultiplayerWin': 'Première Victoire',
        'achMultiplayerWins5': 'Guerrier',
        'achMultiplayerWins10': 'Champion',
        'achDailyStreak3': 'Série de 3',
        'achDailyStreak7': 'Semaine Parfaite',
        'achDailyStreak14': 'Deux Semaines',
        'achDailyStreak30': 'Mois Complet',
        'achDailyFirst': 'Premier Défi',
        'achDailyFirstTry': 'Parfait',
      },
      'de': {
        'achFirstWord': 'Erstes Wort',
        'achWordCollector10': 'Anfänger Sammler',
        'achWordCollector50': 'Sammler',
        'achWordCollector100': 'Großer Sammler',
        'achWordCollector250': 'Wort Meister',
        'achWordCollector500': 'Wort König',
        'achWordCollector1000': 'Wort Legende',
        'achWordCollector2500': 'Superstar',
        'achWordCollector5000': 'Diamant',
        'achLongWord6': 'Langes Wort',
        'achLongWord7': 'Großes Wort',
        'achLongWord8': 'Mega Wort',
        'achMultiplayerFirst': 'Erste Schlacht',
        'achMultiplayerWin': 'Erster Sieg',
        'achMultiplayerWins5': 'Krieger',
        'achMultiplayerWins10': 'Champion',
        'achDailyStreak3': '3-Tage-Serie',
        'achDailyStreak7': 'Perfekte Woche',
        'achDailyStreak14': 'Zwei Wochen',
        'achDailyStreak30': 'Voller Monat',
        'achDailyFirst': 'Erste Herausforderung',
        'achDailyFirstTry': 'Perfekt',
      },
      'pt': {
        'achFirstWord': 'Primeira Palavra',
        'achWordCollector10': 'Colecionador Novato',
        'achWordCollector50': 'Colecionador',
        'achWordCollector100': 'Grande Colecionador',
        'achWordCollector250': 'Mestre das Palavras',
        'achWordCollector500': 'Rei das Palavras',
        'achWordCollector1000': 'Lenda das Palavras',
        'achWordCollector2500': 'Superstar',
        'achWordCollector5000': 'Diamante',
        'achLongWord6': 'Palavra Longa',
        'achLongWord7': 'Palavra Grande',
        'achLongWord8': 'Mega Palavra',
        'achMultiplayerFirst': 'Primeira Batalha',
        'achMultiplayerWin': 'Primeira Vitória',
        'achMultiplayerWins5': 'Guerreiro',
        'achMultiplayerWins10': 'Campeão',
        'achDailyStreak3': 'Sequência de 3',
        'achDailyStreak7': 'Semana Perfeita',
        'achDailyStreak14': 'Duas Semanas',
        'achDailyStreak30': 'Mês Completo',
        'achDailyFirst': 'Primeiro Desafio',
        'achDailyFirstTry': 'Perfeito',
      },
    };
    
    // Determinar qué idioma usar
    String langKey = 'en'; // default
    switch (language) {
      case GameLanguage.es:
        langKey = 'es';
        break;
      case GameLanguage.enUS:
      case GameLanguage.enGB:
        langKey = 'en';
        break;
      case GameLanguage.fr:
        langKey = 'fr';
        break;
      case GameLanguage.de:
        langKey = 'de';
        break;
      case GameLanguage.ptBR:
      case GameLanguage.ptPT:
        langKey = 'pt';
        break;
    }
    
    // Buscar traducción
    final langTranslations = translations[langKey];
    if (langTranslations != null && langTranslations.containsKey(titleKey)) {
      return langTranslations[titleKey]!;
    }
    
    // Fallback: devolver la clave
    return titleKey;
  }
}