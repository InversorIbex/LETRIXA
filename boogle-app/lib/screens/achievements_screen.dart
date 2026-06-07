// screens/achievements_screen.dart - VERSIÓN CORREGIDA COMPLETA
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/auth_provider.dart';
import '../services/achievement_service.dart';
import '../services/duel_service.dart';
import '../services/stats_service.dart';
import '../services/daily_challenge_service.dart';
import '../services/season_badge_service.dart';
import '../services/ranking_service.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import '../models/achievement.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => AchievementsScreenState();
}

class AchievementsScreenState extends State<AchievementsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Achievement> _achievements = [];
  bool _isLoading = true;
  int _totalPoints = 0;
  double _progressPercentage = 0.0;
  
  // Estadísticas de práctica
  Map<String, dynamic> _practiceStats = {};
  bool _isLoadingPractice = true;
  
  // Estadísticas de streak
  Map<String, dynamic> _streakStats = {};
  bool _isLoadingStreak = true;

  // Estadísticas del Modo Duelo (cacheadas desde getMyDuels).
  DuelStats _duelStats = const DuelStats();

  // Insignias de fin de temporada (league_history vía edge function).
  List<SeasonBadge> _seasonBadges = [];
  bool _isLoadingBadges = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 7, vsync: this);
    _loadAchievements();
    _loadPracticeStats();
    _loadStreakStats();
    _loadDuelStats();
    _loadSeasonBadges();
  }

  /// Fuerza recarga de logros invalidando la caché. Llamar al entrar en la tab.
  void refreshAchievements() {
    AchievementService.invalidateCache();
    _loadAchievements();
    _loadPracticeStats();
    _loadStreakStats();
    _loadDuelStats();
    _loadSeasonBadges();
  }

  Future<void> _loadDuelStats() async {
    final stats = await DuelService.getCachedStats();
    if (!mounted) return;
    setState(() => _duelStats = stats);
  }

  Future<void> _loadSeasonBadges() async {
    setState(() => _isLoadingBadges = true);
    final playerId = context.read<AuthProvider>().playerId ?? '';
    final badges = await SeasonBadgeService.fetchMyBadges(playerId);
    if (!mounted) return;
    setState(() {
      _seasonBadges = badges;
      _isLoadingBadges = false;
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAchievements() async {
    setState(() => _isLoading = true);
    
    try {
      final achievements = await AchievementService.loadAchievements();
      final totalPoints = await AchievementService.getTotalPoints();
      
      final unlockedCount = achievements.where((a) => a.isUnlocked).length;
      final totalCount = achievements.length;
      
      setState(() {
        _achievements = achievements;
        _totalPoints = totalPoints;
        _progressPercentage = totalCount > 0 ? (unlockedCount / totalCount * 100) : 0.0;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading achievements: $e');
      setState(() {
        _achievements = [];
        _totalPoints = 0;
        _progressPercentage = 0.0;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadPracticeStats() async {
    setState(() => _isLoadingPractice = true);
    
    try {
      final stats4x4 = await StatsService.getPracticeStatsBySize(4);
      final stats5x5 = await StatsService.getPracticeStatsBySize(5);
      final stats6x6 = await StatsService.getPracticeStatsBySize(6);
      
      setState(() {
        _practiceStats = {
          '4x4': stats4x4,
          '5x5': stats5x5,
          '6x6': stats6x6,
        };
        _isLoadingPractice = false;
      });
    } catch (e) {
      debugPrint('Error loading practice stats: $e');
      setState(() {
        _practiceStats = {
          '4x4': {'gamesPlayed': 0, 'totalWords': 0, 'averageTime': 0},
          '5x5': {'gamesPlayed': 0, 'totalWords': 0, 'averageTime': 0},
          '6x6': {'gamesPlayed': 0, 'totalWords': 0, 'averageTime': 0},
        };
        _isLoadingPractice = false;
      });
    }
  }

  Future<void> _loadStreakStats() async {
    setState(() => _isLoadingStreak = true);
    
    try {
      final authProvider = context.read<AuthProvider>();
      final userLanguage = authProvider.language ?? authProvider.getLanguageOrDetect();
      final dailyStats = await DailyChallengeService.getStats(userLanguage);
      
      setState(() {
        _streakStats = {
          'currentStreak': dailyStats['currentStreak'] ?? 0,
          'maxStreak': dailyStats['maxStreak'] ?? 0,
          'totalDays': dailyStats['total'] ?? 0,
        };
        _isLoadingStreak = false;
      });
    } catch (e) {
      debugPrint('Error loading streak stats: $e');
      setState(() {
        _streakStats = {
          'currentStreak': 0,
          'maxStreak': 0,
          'totalDays': 0,
        };
        _isLoadingStreak = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unlockedCount = _achievements.where((a) => a.isUnlocked).length;
    final totalCount = _achievements.length;
    
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          l10n.translate('achievements'),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradientFor(context),
        ),
        child: SafeArea(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                )
              : Column(
                  children: [
                    // ============================================================
                    // HEADER SUPERIOR - PUNTOS Y PROGRESO
                    // ============================================================
                    Container(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          // Trofeo con contador
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                children: [
                                  const Icon(
                                    Icons.emoji_events,
                                    color: Colors.amber,
                                    size: 40,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '$unlockedCount/$totalCount',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n.translate('unlocked'),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white.withValues(alpha: 0.9),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          
                          // Puntos
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                children: [
                                  const Icon(
                                    Icons.stars,
                                    color: Colors.amber,
                                    size: 40,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '$_totalPoints',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n.translate('points'),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white.withValues(alpha: 0.9),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Barra de progreso total
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.translate('totalProgress'),
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                '${_progressPercentage.toStringAsFixed(1)}%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: _progressPercentage / 100,
                              backgroundColor: Colors.white.withValues(alpha: 0.2),
                              valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                              minHeight: 8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // ============================================================
                    // PESTAÑAS
                    // ============================================================
                    TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      indicatorColor: Colors.white,
                      indicatorWeight: 3,
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.white.withValues(alpha: 0.6),
                      labelStyle: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                      tabs: [
                        Tab(text: l10n.translate('words')),
                        Tab(text: l10n.translate('streak')),
                        Tab(text: l10n.translate('dailyChallenge')),
                        Tab(text: l10n.translate('social')),
                        Tab(text: l10n.translate('practice')),
                        Tab(text: l10n.translate('duel_hub_duel_title')),
                        Tab(text: l10n.translate('seasonBadgesTab')),
                      ],
                    ),
                    
                    // ============================================================
                    // CONTENIDO DE PESTAÑAS
                    // ============================================================
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildAchievementsList(AchievementCategory.words, l10n),
                          _buildStreakTab(l10n),
                          _buildAchievementsList(AchievementCategory.dailyChallenge, l10n),
                          _buildAchievementsList(AchievementCategory.social, l10n),
                          _buildPracticeTab(l10n),
                          _buildDuelTab(l10n),
                          _buildSeasonBadgesTab(l10n),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildAchievementsList(AchievementCategory category, AppLocalizations l10n) {
    final categoryAchievements = _achievements
        .where((a) => a.category == category)
        .toList()
      // Ordenar: DESBLOQUEADOS ARRIBA, BLOQUEADOS ABAJO
      ..sort((a, b) {
        if (a.isUnlocked && !b.isUnlocked) return -1;
        if (!a.isUnlocked && b.isUnlocked) return 1;
        return 0;
      });

    if (categoryAchievements.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.emoji_events_outlined,
              size: 80,
              color: Colors.white.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.translate('noAchievementsYet'),
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: categoryAchievements.length,
      itemBuilder: (context, index) {
        return _buildAchievementCard(categoryAchievements[index], l10n);
      },
    );
  }

  Widget _buildAchievementCard(Achievement achievement, AppLocalizations l10n) {
    final isUnlocked = achievement.isUnlocked;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUnlocked
            ? Colors.white.withValues(alpha: 0.9)
            : Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: isUnlocked
            ? Border.all(color: Colors.amber.withValues(alpha: 0.3), width: 2)
            : null,
      ),
      child: Row(
        children: [
          // Emoji del logro (sin candado)
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: isUnlocked
                  ? Colors.amber.withValues(alpha: 0.2)
                  : Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                achievement.icon,
                style: TextStyle(
                  fontSize: 28,
                  color: isUnlocked ? null : Colors.white.withValues(alpha: 0.3),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.translate(achievement.title),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isUnlocked
                        ? const Color(0xFF2D3748)
                        : Colors.white.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.translate(achievement.description),
                  style: TextStyle(
                    fontSize: 12,
                    color: isUnlocked
                        ? Colors.grey.shade600
                        : Colors.white.withValues(alpha: 0.4),
                  ),
                ),
                if (!isUnlocked && achievement.targetValue > 0) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: achievement.currentValue / achievement.targetValue,
                            backgroundColor: Colors.white.withValues(alpha: 0.2),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.amber.withValues(alpha: 0.6),
                            ),
                            minHeight: 6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${achievement.currentValue}/${achievement.targetValue}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          
          const SizedBox(width: 12),

          // Puntos
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isUnlocked
                    ? [AppColors.primary, AppColors.accent]
                    : [Colors.grey.shade400, Colors.grey.shade600],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '+${achievement.points}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),

          if (isUnlocked) ...[
            const SizedBox(width: 6),
            IconButton(
              icon: const Icon(Icons.share_rounded, size: 20),
              color: AppColors.primary,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              tooltip: 'Compartir logro',
              onPressed: () async {
                final text = '🏅 LETRIXA - Logro desbloqueado\n'
                    '"${l10n.translate(achievement.title)}"\n'
                    '${l10n.translate(achievement.description)}\n'
                    '¡Juega y consigue tus propios logros!';
                await Share.share(text, subject: 'Logro en LETRIXA');
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStreakTab(AppLocalizations l10n) {
    if (_isLoadingStreak) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    // Filtrar logros de streak
    final streakAchievements = _achievements
        .where((a) => 
          a.id.contains('streak') || 
          (a.category == AchievementCategory.dailyChallenge && a.id.contains('daily_streak'))
        )
        .toList()
      // DESBLOQUEADOS ARRIBA
      ..sort((a, b) {
        if (a.isUnlocked && !b.isUnlocked) return -1;
        if (!a.isUnlocked && b.isUnlocked) return 1;
        return 0;
      });

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Card de estadísticas
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange.shade400, Colors.deepOrange.shade600],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.local_fire_department, color: Colors.white, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.translate('streakStats'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                Row(
                  children: [
                    Expanded(
                      child: _buildStreakStatCard(
                        l10n.translate('currentStreak'),
                        '${_streakStats['currentStreak']}',
                        Icons.local_fire_department,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStreakStatCard(
                        l10n.translate('maxStreak'),
                        '${_streakStats['maxStreak']}',
                        Icons.emoji_events,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildStreakStatCard(
                  l10n.translate('totalDailyChallenges'),
                  '${_streakStats['totalDays']}',
                  Icons.calendar_today,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Logros de rachas
          if (streakAchievements.isNotEmpty)
            ...streakAchievements.map((achievement) => _buildAchievementCard(achievement, l10n))
          else
            Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Text(
                  l10n.translate('noAchievementsYet'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 16,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Pestaña Duelo: card con stats agregadas + logros de la categoría.
  Widget _buildDuelTab(AppLocalizations l10n) {
    final s = _duelStats;
    final duelAchievements = _achievements
        .where((a) => a.category == AchievementCategory.duel)
        .toList()
      ..sort((a, b) {
        if (a.isUnlocked && !b.isUnlocked) return -1;
        if (!a.isUnlocked && b.isUnlocked) return 1;
        return 0;
      });

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // ── Card de stats ────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.pink, AppColors.accent],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.pink.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.sports_kabaddi_rounded,
                        color: Colors.white, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.translate('duel_hub_duel_title'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (s.duelsPlayed > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${s.winRate.toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _duelStreakCard(
                        l10n.translate('duel_stats_played'),
                        '${s.duelsPlayed}',
                        Icons.sports_esports,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _duelStreakCard(
                        l10n.translate('duel_stats_wins'),
                        '${s.duelWins}',
                        Icons.emoji_events,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _duelStreakCard(
                        l10n.translate('duel_stats_losses'),
                        '${s.duelLosses}',
                        Icons.close_rounded,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _duelStreakCard(
                        l10n.translate('duel_stats_draws'),
                        '${s.duelDraws}',
                        Icons.handshake,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _duelStreakCard(
                        l10n.translate('duel_stats_current_streak'),
                        '${s.duelWinStreak}',
                        Icons.local_fire_department,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _duelStreakCard(
                        l10n.translate('duel_stats_best_streak'),
                        '${s.duelBestStreak}',
                        Icons.workspace_premium,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Logros de duelo ──────────────────────────────────────────
          if (duelAchievements.isNotEmpty)
            ...duelAchievements
                .map((a) => _buildAchievementCard(a, l10n))
          else
            Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Text(
                  l10n.translate('noAchievementsYet'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 16,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Tile reutilizado por la pestaña de Duelo. Mismo look que streak.
  Widget _duelStreakCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withValues(alpha: 0.9),
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// Pestaña Insignias: medallas de fin de temporada (top 1/3/10 por idioma).
  /// Cada temporada dura 3 meses; al cerrarse se otorgan en `league_history`.
  Widget _buildSeasonBadgesTab(AppLocalizations l10n) {
    if (_isLoadingBadges) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cabecera explicativa
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.amber.shade400, Colors.deepOrange.shade400],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.amber.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.military_tech_rounded,
                    color: Colors.white, size: 34),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.translate('seasonBadgesIntro'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          if (_seasonBadges.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  Icon(Icons.workspace_premium_outlined,
                      size: 72, color: Colors.white.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  Text(
                    l10n.translate('seasonBadgesEmpty'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            )
          else
            ..._seasonBadges.map((b) => _buildBadgeCard(b, l10n)),
        ],
      ),
    );
  }

  Widget _buildBadgeCard(SeasonBadge badge, AppLocalizations l10n) {
    final leagueIdx =
        badge.finalLeague.clamp(0, RankingService.leagueColors.length - 1);
    final leagueColor = Color(RankingService.leagueColors[leagueIdx]);
    final leagueName = RankingService.leagueNames[leagueIdx];

    Color badgeColor;
    switch (badge.badge) {
      case 'gold':
        badgeColor = const Color(0xFFFFD700);
        break;
      case 'silver':
        badgeColor = const Color(0xFFC0C0C0);
        break;
      default:
        badgeColor = const Color(0xFFCD7F32);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: badgeColor.withValues(alpha: 0.6), width: 2),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(badge.medalEmoji,
                  style: const TextStyle(fontSize: 30)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  badge.seasonName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3748),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.shield, size: 14, color: leagueColor),
                    const SizedBox(width: 4),
                    Text(
                      'Liga $leagueName',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: leagueColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  badge.finalRank != null
                      ? '${l10n.translate('seasonBadgesRank')} #${badge.finalRank} · ${badge.seasonScore} pts'
                      : '${badge.seasonScore} pts',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakStatCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withValues(alpha: 0.9),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPracticeTab(AppLocalizations l10n) {
    if (_isLoadingPractice) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    // ✅ NUEVO: Filtrar logros relacionados con palabras (aplican a modo individual)
    final practiceAchievements = _achievements
        .where((a) => a.category == AchievementCategory.words)
        .toList()
      // DESBLOQUEADOS ARRIBA
      ..sort((a, b) {
        if (a.isUnlocked && !b.isUnlocked) return -1;
        if (!a.isUnlocked && b.isUnlocked) return 1;
        return 0;
      });

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // ============================================================
          // ESTADÍSTICAS POR TAMAÑO DE TABLERO
          // ============================================================
          Text(
            l10n.translate('practiceStats'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          _buildPracticeModeCardSimple('4x4', _practiceStats['4x4'] ?? {}, l10n, Colors.green),
          const SizedBox(height: 14),
          _buildPracticeModeCardSimple('5x5', _practiceStats['5x5'] ?? {}, l10n, Colors.blue),
          const SizedBox(height: 14),
          _buildPracticeModeCardSimple('6x6', _practiceStats['6x6'] ?? {}, l10n, Colors.purple),
          
          const SizedBox(height: 30),
          
          // ============================================================
          // LOGROS DE PALABRAS (aplican a modo individual)
          // ============================================================
          Text(
            l10n.translate('wordAchievements'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          
          Text(
            l10n.translate('wordAchievementsDesc'),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 13,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 16),
          
          // Logros de palabras
          if (practiceAchievements.isNotEmpty)
            ...practiceAchievements.map((achievement) => _buildAchievementCard(achievement, l10n))
          else
            Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Text(
                  l10n.translate('noAchievementsYet'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 16,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
  
  Widget _buildPracticeModeCardSimple(
    String mode,
    Map<String, dynamic> stats,
    AppLocalizations l10n,
    MaterialColor color,
  ) {
    final gamesPlayed = stats['gamesPlayed'] ?? 0;
    final totalWords = stats['totalWords'] ?? 0;
    final avgWords = gamesPlayed > 0 ? (totalWords / gamesPlayed).toStringAsFixed(1) : '0.0';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.shade400, color.shade600],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  mode,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.translate('practiceMode'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Solo 3 estadísticas
          Row(
            children: [
              Expanded(
                child: _buildSimpleStat(
                  Icons.games,
                  '$gamesPlayed',
                  l10n.translate('gamesPlayed'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSimpleStat(
                  Icons.text_fields,
                  '$totalWords',
                  l10n.translate('totalWords'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSimpleStat(
                  Icons.analytics,
                  avgWords,
                  l10n.translate('avgWords'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleStat(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              color: Colors.white.withValues(alpha: 0.9),
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}