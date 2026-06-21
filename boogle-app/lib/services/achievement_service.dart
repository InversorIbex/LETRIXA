// services/achievement_service.dart - VERSIÓN CON DIALOGS Y LETRI
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/achievement.dart';
import '../models/player_level.dart';
import '../services/stats_service.dart';
import '../services/daily_challenge_service.dart';
import '../services/sync_service.dart';
import '../models/game_room.dart';

class AchievementService {
  static const String _achievementsKey = 'achievements';
  static const String _pendingAchievementsKey = 'pending_achievements';
  static List<Achievement>? _cachedAchievements;

  /// ✅ NUEVO: Lista temporal de logros pendientes de mostrar
  static final List<Achievement> _pendingToShow = [];

  /// Logros ya notificados en esta sesión (evita popups duplicados)
  static final Set<String> _notifiedThisSession = {};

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

      // ============================================================================
      // MODO DUELO (5 logros)
      // ============================================================================
      Achievement(
        id: 'duel_first',
        title: 'ach_duel_first_title',
        description: 'ach_duel_first_desc',
        icon: '⚔️',
        category: AchievementCategory.duel,
        targetValue: 1,
        points: 25,
      ),
      Achievement(
        id: 'duel_win',
        title: 'ach_duel_win_title',
        description: 'ach_duel_win_desc',
        icon: '🥇',
        category: AchievementCategory.duel,
        targetValue: 1,
        points: 50,
      ),
      Achievement(
        id: 'duel_streak',
        title: 'ach_duel_streak_title',
        description: 'ach_duel_streak_desc',
        icon: '🔥',
        category: AchievementCategory.duel,
        targetValue: 3,
        points: 150,
      ),
      Achievement(
        id: 'duel_challenger',
        title: 'ach_duel_challenger_title',
        description: 'ach_duel_challenger_desc',
        icon: '📨',
        category: AchievementCategory.duel,
        targetValue: 10,
        points: 200,
      ),
      Achievement(
        id: 'duel_master',
        title: 'ach_duel_master_title',
        description: 'ach_duel_master_desc',
        icon: '👑',
        category: AchievementCategory.duel,
        targetValue: 25,
        points: 500,
      ),

      // ============================================================================
      // MODO vs BOT (8 logros) — derrotas y estrellas frente a las figuras literarias
      // ============================================================================
      Achievement(
        id: 'bot_first',
        title: 'ach_bot_first_title',
        description: 'ach_bot_first_desc',
        icon: '🤖',
        category: AchievementCategory.bot,
        targetValue: 1,
        points: 20,
      ),
      Achievement(
        id: 'bot_wins_10',
        title: 'ach_bot_wins_10_title',
        description: 'ach_bot_wins_10_desc',
        icon: '⚙️',
        category: AchievementCategory.bot,
        targetValue: 10,
        points: 50,
      ),
      Achievement(
        id: 'bot_wins_25',
        title: 'ach_bot_wins_25_title',
        description: 'ach_bot_wins_25_desc',
        icon: '🔩',
        category: AchievementCategory.bot,
        targetValue: 25,
        points: 100,
      ),
      Achievement(
        id: 'bot_expert',
        title: 'ach_bot_expert_title',
        description: 'ach_bot_expert_desc',
        icon: '🧠',
        category: AchievementCategory.bot,
        targetValue: 1,
        points: 100,
      ),
      Achievement(
        id: 'bot_perfect',
        title: 'ach_bot_perfect_title',
        description: 'ach_bot_perfect_desc',
        icon: '⭐',
        category: AchievementCategory.bot,
        targetValue: 1,
        points: 50,
      ),
      Achievement(
        id: 'bot_stars_25',
        title: 'ach_bot_stars_25_title',
        description: 'ach_bot_stars_25_desc',
        icon: '🌟',
        category: AchievementCategory.bot,
        targetValue: 25,
        points: 150,
      ),
      Achievement(
        id: 'bot_defeat_all',
        title: 'ach_bot_defeat_all_title',
        description: 'ach_bot_defeat_all_desc',
        icon: '📚',
        category: AchievementCategory.bot,
        targetValue: 17,
        points: 200,
      ),
      Achievement(
        id: 'bot_stars_all',
        title: 'ach_bot_stars_all_title',
        description: 'ach_bot_stars_all_desc',
        icon: '🏆',
        category: AchievementCategory.bot,
        targetValue: 51, // 17 bots × 3 estrellas
        points: 500,
      ),

      // ============================================================================
      // PARTIDAS JUGADAS (9 logros)
      // ============================================================================
      Achievement(id: 'games_1', title: 'achGames1', description: 'achGames1Desc', icon: '🎮', category: AchievementCategory.games, targetValue: 1, points: 10),
      Achievement(id: 'games_10', title: 'achGames10', description: 'achGames10Desc', icon: '🕹️', category: AchievementCategory.games, targetValue: 10, points: 20),
      Achievement(id: 'games_25', title: 'achGames25', description: 'achGames25Desc', icon: '🎲', category: AchievementCategory.games, targetValue: 25, points: 30),
      Achievement(id: 'games_50', title: 'achGames50', description: 'achGames50Desc', icon: '🏅', category: AchievementCategory.games, targetValue: 50, points: 50),
      Achievement(id: 'games_100', title: 'achGames100', description: 'achGames100Desc', icon: '🎯', category: AchievementCategory.games, targetValue: 100, points: 80),
      Achievement(id: 'games_250', title: 'achGames250', description: 'achGames250Desc', icon: '🔥', category: AchievementCategory.games, targetValue: 250, points: 120),
      Achievement(id: 'games_500', title: 'achGames500', description: 'achGames500Desc', icon: '💪', category: AchievementCategory.games, targetValue: 500, points: 200),
      Achievement(id: 'games_1000', title: 'achGames1000', description: 'achGames1000Desc', icon: '👑', category: AchievementCategory.games, targetValue: 1000, points: 350),
      Achievement(id: 'games_2500', title: 'achGames2500', description: 'achGames2500Desc', icon: '🌟', category: AchievementCategory.games, targetValue: 2500, points: 600),

      // ============================================================================
      // RACHAS (mejor racha del reto diario) (5 logros)
      // ============================================================================
      Achievement(id: 'best_streak_5', title: 'achBestStreak5', description: 'achBestStreak5Desc', icon: '🔥', category: AchievementCategory.streak, targetValue: 5, points: 30),
      Achievement(id: 'best_streak_15', title: 'achBestStreak15', description: 'achBestStreak15Desc', icon: '⚡', category: AchievementCategory.streak, targetValue: 15, points: 60),
      Achievement(id: 'best_streak_30', title: 'achBestStreak30', description: 'achBestStreak30Desc', icon: '🌶️', category: AchievementCategory.streak, targetValue: 30, points: 120),
      Achievement(id: 'best_streak_60', title: 'achBestStreak60', description: 'achBestStreak60Desc', icon: '🏆', category: AchievementCategory.streak, targetValue: 60, points: 200),
      Achievement(id: 'best_streak_180', title: 'achBestStreak180', description: 'achBestStreak180Desc', icon: '💎', category: AchievementCategory.streak, targetValue: 180, points: 400),

      // ============================================================================
      // PALABRAS LARGAS 9+ (4 logros)
      // ============================================================================
      Achievement(id: 'long_word_9', title: 'achLongWord9', description: 'achLongWord9Desc', icon: '📏', category: AchievementCategory.words, targetValue: 1, points: 40),
      Achievement(id: 'long_words_10_9', title: 'achLongWords109', description: 'achLongWords109Desc', icon: '📐', category: AchievementCategory.words, targetValue: 10, points: 80),
      Achievement(id: 'long_words_25_9', title: 'achLongWords259', description: 'achLongWords259Desc', icon: '🧠', category: AchievementCategory.words, targetValue: 25, points: 150),
      Achievement(id: 'long_words_50_9', title: 'achLongWords509', description: 'achLongWords509Desc', icon: '🧙', category: AchievementCategory.words, targetValue: 50, points: 250),

      // ============================================================================
      // RETO DIARIO (extra) (3 logros)
      // ============================================================================
      Achievement(id: 'daily_total_500', title: 'achDailyTotal500', description: 'achDailyTotal500Desc', icon: '📅', category: AchievementCategory.dailyChallenge, targetValue: 500, points: 300),
      Achievement(id: 'daily_total_1000', title: 'achDailyTotal1000', description: 'achDailyTotal1000Desc', icon: '🗓️', category: AchievementCategory.dailyChallenge, targetValue: 1000, points: 500),
      Achievement(id: 'daily_streak_180', title: 'achDailyStreak180', description: 'achDailyStreak180Desc', icon: '🔥', category: AchievementCategory.dailyChallenge, targetValue: 180, points: 350),

      // ============================================================================
      // MULTIJUGADOR (extra) (2 logros)
      // ============================================================================
      Achievement(id: 'multiplayer_games_50', title: 'achMpGames50', description: 'achMpGames50Desc', icon: '🎮', category: AchievementCategory.social, targetValue: 50, points: 60),
      Achievement(id: 'multiplayer_wins_1000', title: 'achMpWins1000', description: 'achMpWins1000Desc', icon: '👑', category: AchievementCategory.social, targetValue: 1000, points: 600),

      // ============================================================================
      // DUELO (extra) (4 logros)
      // ============================================================================
      Achievement(id: 'duel_played_10', title: 'achDuelPlayed10', description: 'achDuelPlayed10Desc', icon: '⚔️', category: AchievementCategory.duel, targetValue: 10, points: 40),
      Achievement(id: 'duel_played_25', title: 'achDuelPlayed25', description: 'achDuelPlayed25Desc', icon: '🛡️', category: AchievementCategory.duel, targetValue: 25, points: 80),
      Achievement(id: 'duel_wins_50', title: 'achDuelWins50', description: 'achDuelWins50Desc', icon: '🏆', category: AchievementCategory.duel, targetValue: 50, points: 200),
      Achievement(id: 'duel_streak_5', title: 'achDuelStreak5', description: 'achDuelStreak5Desc', icon: '🔥', category: AchievementCategory.duel, targetValue: 5, points: 100),

      // ============================================================================
      // MODO BOT (extra) (4 logros)
      // ============================================================================
      Achievement(id: 'bot_wins_50', title: 'achBotWins50', description: 'achBotWins50Desc', icon: '🤖', category: AchievementCategory.bot, targetValue: 50, points: 150),
      Achievement(id: 'bot_wins_100', title: 'achBotWins100', description: 'achBotWins100Desc', icon: '🦾', category: AchievementCategory.bot, targetValue: 100, points: 300),
      Achievement(id: 'bot_defeat_10', title: 'achBotDefeat10', description: 'achBotDefeat10Desc', icon: '🎖️', category: AchievementCategory.bot, targetValue: 10, points: 120),
      Achievement(id: 'bot_stars_40', title: 'achBotStars40', description: 'achBotStars40Desc', icon: '⭐', category: AchievementCategory.bot, targetValue: 40, points: 250),
    ];
  }

  /// Evalúa los logros del Modo Duelo a partir de las stats agregadas del
  /// jugador (provienen de public_players vía get-my-duels). Debe llamarse
  /// tras crear o resolver un duelo. Respeta el Set _notifiedThisSession,
  /// así que no dispara notificaciones duplicadas.
  static Future<void> checkDuelAchievements({
    required int duelsPlayed,
    required int duelWins,
    required int duelWinStreak,
    required int duelsCreated,
  }) async {
    await setProgress('duel_first', duelsPlayed >= 1 ? 1 : 0);
    await setProgress('duel_win', duelWins >= 1 ? 1 : 0);
    await setProgress('duel_streak', duelWinStreak.clamp(0, 3));
    await setProgress('duel_challenger', duelsCreated.clamp(0, 10));
    await setProgress('duel_master', duelWins.clamp(0, 25));
    await setProgress('duel_played_10', duelsPlayed.clamp(0, 10));
    await setProgress('duel_played_25', duelsPlayed.clamp(0, 25));
    await setProgress('duel_wins_50', duelWins.clamp(0, 50));
    await setProgress('duel_streak_5', duelWinStreak.clamp(0, 5));
  }

  /// Evalúa los logros del modo vs BOT a partir del progreso agregado del
  /// jugador (lo aportará el servicio de progreso de bots en la fase 2).
  /// Llamar al terminar una partida contra un bot.
  ///   [totalBotWins]      victorias totales contra bots (suma de partidas)
  ///   [distinctDefeated]  nº de bots distintos derrotados (0..17)
  ///   [totalStars]        estrellas totales acumuladas (0..51)
  ///   [beatExpertBot]     ¿ha vencido alguna vez a un bot de nivel experto?
  ///   [gotThreeStars]     ¿ha logrado alguna vez 3 estrellas contra un bot?
  static Future<void> checkBotAchievements({
    required int totalBotWins,
    required int distinctDefeated,
    required int totalStars,
    required bool beatExpertBot,
    required bool gotThreeStars,
  }) async {
    await setProgress('bot_first', totalBotWins >= 1 ? 1 : 0);
    await setProgress('bot_wins_10', totalBotWins.clamp(0, 10));
    await setProgress('bot_wins_25', totalBotWins.clamp(0, 25));
    await setProgress('bot_expert', beatExpertBot ? 1 : 0);
    await setProgress('bot_perfect', gotThreeStars ? 1 : 0);
    await setProgress('bot_stars_25', totalStars.clamp(0, 25));
    await setProgress('bot_defeat_all', distinctDefeated.clamp(0, 17));
    await setProgress('bot_stars_all', totalStars.clamp(0, 51));
    await setProgress('bot_wins_50', totalBotWins.clamp(0, 50));
    await setProgress('bot_wins_100', totalBotWins.clamp(0, 100));
    await setProgress('bot_defeat_10', distinctDefeated.clamp(0, 10));
    await setProgress('bot_stars_40', totalStars.clamp(0, 40));
  }

  /// Cargar progreso de logros
  static Future<List<Achievement>> loadAchievements() async {
    if (_cachedAchievements != null) return _cachedAchievements!;
    
    final prefs = await SharedPreferences.getInstance();
    final allAchievements = getAllAchievements();
    
    final savedData = prefs.getString(_achievementsKey);
    if (savedData == null) {
      _cachedAchievements = allAchievements;
      return allAchievements;
    }
    
    final Map<String, dynamic> savedProgress = json.decode(savedData);
    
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
    
    if (updated.isCompleted && !updated.isUnlocked) {
      achievements[index] = updated.copyWith(
        isUnlocked: true,
        unlockedAt: DateTime.now(),
      );
      
      // ✅ NUEVO: Añadir a lista de pendientes (una sola vez por sesión)
      if (!_notifiedThisSession.contains(achievementId)) {
        _notifiedThisSession.add(achievementId);
        _pendingToShow.add(achievements[index]);
        await _savePendingAchievement(achievements[index]);
      }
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
    
    if (updated.isCompleted && !updated.isUnlocked) {
      achievements[index] = updated.copyWith(
        isUnlocked: true,
        unlockedAt: DateTime.now(),
      );
      
      // ✅ NUEVO: Añadir a lista de pendientes (una sola vez por sesión)
      if (!_notifiedThisSession.contains(achievementId)) {
        _notifiedThisSession.add(achievementId);
        _pendingToShow.add(achievements[index]);
        await _savePendingAchievement(achievements[index]);
      }
    }

    await _saveAchievements(achievements);
    return achievements;
  }

  // ============================================================================
  // ✅ NUEVO: SISTEMA DE LOGROS PENDIENTES
  // ============================================================================

  /// Guardar logro pendiente en SharedPreferences (por si cierran la app)
  static Future<void> _savePendingAchievement(Achievement achievement) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList(_pendingAchievementsKey) ?? [];
    existing.add(json.encode(achievement.toJson()));
    await prefs.setStringList(_pendingAchievementsKey, existing);
  }

  /// Obtener logros pendientes de mostrar.
  ///
  /// IMPORTANTE: ya NO limpia la lista. La UI debe llamar a
  /// [markAchievementShown] por cada logro tras mostrarlo con éxito,
  /// para que si el dialog falla los pendientes sobrevivan.
  static Future<List<Achievement>> getPendingAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    final pending = prefs.getStringList(_pendingAchievementsKey) ?? [];

    final List<Achievement> achievements = [];
    final Set<String> seenIds = {};

    for (var jsonStr in pending) {
      try {
        final a = Achievement.fromJson(jsonDecode(jsonStr));
        if (seenIds.add(a.id)) {
          achievements.add(a);
        }
      } catch (e) {
        debugPrint('Error parsing pending achievement: $e');
      }
    }

    for (final a in _pendingToShow) {
      if (seenIds.add(a.id)) {
        achievements.add(a);
      }
    }

    return achievements;
  }

  /// Marcar un logro como ya mostrado: lo borra de la lista temporal
  /// y de SharedPreferences. Debe llamarse después de cerrar el dialog.
  static Future<void> markAchievementShown(String achievementId) async {
    _pendingToShow.removeWhere((a) => a.id == achievementId);

    final prefs = await SharedPreferences.getInstance();
    final pending = prefs.getStringList(_pendingAchievementsKey) ?? [];
    if (pending.isEmpty) return;

    final remaining = <String>[];
    for (final jsonStr in pending) {
      try {
        final a = Achievement.fromJson(jsonDecode(jsonStr));
        if (a.id != achievementId) {
          remaining.add(jsonStr);
        }
      } catch (_) {
        // Si no se puede parsear, lo dejamos por si acaso
        remaining.add(jsonStr);
      }
    }

    if (remaining.isEmpty) {
      await prefs.remove(_pendingAchievementsKey);
    } else {
      await prefs.setStringList(_pendingAchievementsKey, remaining);
    }
  }

  /// Verificar si hay logros pendientes sin obtenerlos
  static Future<bool> hasPendingAchievements() async {
    if (_pendingToShow.isNotEmpty) return true;
    
    final prefs = await SharedPreferences.getInstance();
    final pending = prefs.getStringList(_pendingAchievementsKey) ?? [];
    return pending.isNotEmpty;
  }

  /// Verificar todos los logros automáticamente
  static Future<void> checkAchievements() async {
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
    
    final longWords6 = await _countLongWords(6);
    final longWords7 = await _countLongWords(7);
    final longWords8 = await _countLongWords(8);
    final longWords9 = await _countLongWords(9);

    final totalGames = await StatsService.getTotalGamesPlayed();
    final bestStreak = dailyStats['maxStreak'] as int? ?? 0;
    final allStats = await StatsService.getStats();
    final multiplayerGames = (allStats['multiplayer_games'] ?? 0) as int;
    
    // Palabras encontradas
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
    
    // Palabras largas 6+
    await setProgress('long_word_6', longWords6 >= 1 ? 1 : 0);
    await setProgress('long_words_10_6', longWords6.clamp(0, 10));
    await setProgress('long_words_50_6', longWords6.clamp(0, 50));
    await setProgress('long_words_100_6', longWords6.clamp(0, 100));
    await setProgress('long_words_250_6', longWords6.clamp(0, 250));
    
    // Palabras largas 7+
    await setProgress('long_word_7', longWords7 >= 1 ? 1 : 0);
    await setProgress('long_words_10_7', longWords7.clamp(0, 10));
    await setProgress('long_words_25_7', longWords7.clamp(0, 25));
    await setProgress('long_words_50_7', longWords7.clamp(0, 50));
    await setProgress('long_words_100_7', longWords7.clamp(0, 100));
    await setProgress('long_words_250_7', longWords7.clamp(0, 250));
    
    // Palabras largas 8+
    await setProgress('long_word_8', longWords8 >= 1 ? 1 : 0);
    await setProgress('long_words_5_8', longWords8.clamp(0, 5));
    await setProgress('long_words_10_8', longWords8.clamp(0, 10));
    await setProgress('long_words_25_8', longWords8.clamp(0, 25));
    await setProgress('long_words_50_8', longWords8.clamp(0, 50));
    await setProgress('long_words_100_8', longWords8.clamp(0, 100));
    await setProgress('long_words_250_8', longWords8.clamp(0, 250));
    
    // Multijugador
    await setProgress('multiplayer_first', multiplayerWins >= 1 ? 1 : 0);
    await setProgress('multiplayer_win', multiplayerWins >= 1 ? 1 : 0);
    await setProgress('multiplayer_wins_5', multiplayerWins.clamp(0, 5));
    await setProgress('multiplayer_wins_10', multiplayerWins.clamp(0, 10));
    await setProgress('multiplayer_wins_25', multiplayerWins.clamp(0, 25));
    await setProgress('multiplayer_wins_50', multiplayerWins.clamp(0, 50));
    await setProgress('multiplayer_wins_100', multiplayerWins.clamp(0, 100));
    await setProgress('multiplayer_wins_250', multiplayerWins.clamp(0, 250));
    await setProgress('multiplayer_wins_500', multiplayerWins.clamp(0, 500));
    
    // Daily Challenge - Rachas
    await setProgress('daily_streak_3', currentStreak.clamp(0, 3));
    await setProgress('daily_streak_7', currentStreak.clamp(0, 7));
    await setProgress('daily_streak_14', currentStreak.clamp(0, 14));
    await setProgress('daily_streak_30', currentStreak.clamp(0, 30));
    await setProgress('daily_streak_60', currentStreak.clamp(0, 60));
    await setProgress('daily_streak_100', currentStreak.clamp(0, 100));
    await setProgress('daily_streak_365', currentStreak.clamp(0, 365));
    
    // Daily Challenge - Total
    await setProgress('daily_first', dailyTotal >= 1 ? 1 : 0);
    await setProgress('daily_total_10', dailyTotal.clamp(0, 10));
    await setProgress('daily_total_25', dailyTotal.clamp(0, 25));
    await setProgress('daily_total_50', dailyTotal.clamp(0, 50));
    await setProgress('daily_total_100', dailyTotal.clamp(0, 100));
    await setProgress('daily_total_250', dailyTotal.clamp(0, 250));
    await setProgress('daily_total_500', dailyTotal.clamp(0, 500));
    await setProgress('daily_total_1000', dailyTotal.clamp(0, 1000));
    await setProgress('daily_streak_180', currentStreak.clamp(0, 180));

    // Palabras largas 9+
    await setProgress('long_word_9', longWords9 >= 1 ? 1 : 0);
    await setProgress('long_words_10_9', longWords9.clamp(0, 10));
    await setProgress('long_words_25_9', longWords9.clamp(0, 25));
    await setProgress('long_words_50_9', longWords9.clamp(0, 50));

    // Partidas jugadas (total)
    await setProgress('games_1', totalGames >= 1 ? 1 : 0);
    await setProgress('games_10', totalGames.clamp(0, 10));
    await setProgress('games_25', totalGames.clamp(0, 25));
    await setProgress('games_50', totalGames.clamp(0, 50));
    await setProgress('games_100', totalGames.clamp(0, 100));
    await setProgress('games_250', totalGames.clamp(0, 250));
    await setProgress('games_500', totalGames.clamp(0, 500));
    await setProgress('games_1000', totalGames.clamp(0, 1000));
    await setProgress('games_2500', totalGames.clamp(0, 2500));

    // Mejor racha del reto diario
    await setProgress('best_streak_5', bestStreak.clamp(0, 5));
    await setProgress('best_streak_15', bestStreak.clamp(0, 15));
    await setProgress('best_streak_30', bestStreak.clamp(0, 30));
    await setProgress('best_streak_60', bestStreak.clamp(0, 60));
    await setProgress('best_streak_180', bestStreak.clamp(0, 180));

    // Multijugador (extra)
    await setProgress('multiplayer_games_50', multiplayerGames.clamp(0, 50));
    await setProgress('multiplayer_wins_1000', multiplayerWins.clamp(0, 1000));

    // Si es premium y hay sesión, sincronizar en background (no bloquea el
    // juego). El backup va ligado a la cuenta autenticada; uploadToCloud se
    // omite solo si no hay sesión.
    if (prefs.getBool('is_premium') == true) {
      unawaited(SyncService.uploadToCloud());
    }
  }

  /// Obtener victorias multijugador
  static Future<int> _getMultiplayerWins() async {
    final stats = await StatsService.getStats();
    return (stats['multiplayer_wins'] ?? 0) as int;
  }

  /// Contar palabras largas (words_history es Map<palabra, veces>)
  static Future<int> _countLongWords(int minLength) async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString('words_history');

    if (historyJson == null) return 0;

    final decoded = json.decode(historyJson);
    if (decoded is Map) {
      return decoded.keys.where((word) => word.toString().length >= minLength).length;
    } else if (decoded is List) {
      return decoded.where((word) => word.toString().length >= minLength).length;
    }
    return 0;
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

  /// Invalidar caché en memoria (próxima llamada a loadAchievements releerá SharedPreferences)
  static void invalidateCache() {
    _cachedAchievements = null;
  }

  /// Resetear todos los logros (para testing)
  static Future<void> resetAllAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_achievementsKey);
    await prefs.remove(_pendingAchievementsKey);
    _cachedAchievements = null;
    _pendingToShow.clear();
    _notifiedThisSession.clear();
  }
}