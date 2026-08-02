// screens/achievements_screen.dart - VERSIÓN CORREGIDA COMPLETA
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/auth_provider.dart';
import '../services/achievement_service.dart';
import '../services/season_badge_service.dart';
import '../services/ranking_service.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import '../models/achievement.dart';
import '../models/game_room.dart';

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
  // Insignias de fin de temporada: ranking global (league_history) y reto
  // diario (challenge_season_scores), vía edge function get-my-badges.
  MyBadges _badges = const MyBadges();
  bool _isLoadingBadges = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 8, vsync: this);
    _loadAchievements();
    _loadSeasonBadges();
  }

  /// Fuerza recarga de logros invalidando la caché. Llamar al entrar en la tab.
  void refreshAchievements() {
    AchievementService.invalidateCache();
    _loadAchievements();
    _loadSeasonBadges();
  }

  Future<void> _loadSeasonBadges() async {
    setState(() => _isLoadingBadges = true);
    final playerId = context.read<AuthProvider>().playerId ?? '';
    final badges = await SeasonBadgeService.fetchMyBadges(playerId);
    if (!mounted) return;
    setState(() {
      _badges = badges;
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

      if (!mounted) return;
      setState(() {
        _achievements = achievements;
        _totalPoints = totalPoints;
        _progressPercentage = totalCount > 0 ? (unlockedCount / totalCount * 100) : 0.0;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading achievements: $e');
      if (!mounted) return;
      setState(() {
        _achievements = [];
        _totalPoints = 0;
        _progressPercentage = 0.0;
        _isLoading = false;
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
                        Tab(text: l10n.translate('achCategoryBot')),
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
                          _buildAchievementsList(AchievementCategory.bot, l10n),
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

  /// Ordena dejando los DESBLOQUEADOS arriba y preservando el orden de
  /// definición (de menor a mayor dificultad) dentro de cada grupo.
  /// Nota: List.sort de Dart NO es estable y barajaba los bloqueados.
  List<Achievement> _orderedAchievements(Iterable<Achievement> items) {
    final list = items.toList();
    return [
      ...list.where((a) => a.isUnlocked),
      ...list.where((a) => !a.isUnlocked),
    ];
  }

  Widget _buildAchievementsList(AchievementCategory category, AppLocalizations l10n) {
    final categoryAchievements =
        _orderedAchievements(_achievements.where((a) => a.category == category));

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
              tooltip: l10n.translate('shareAchievementTooltip'),
              onPressed: () async {
                final text = '🏅 LETRIXA - ${l10n.translate('shareAchievementUnlocked')}\n'
                    '"${l10n.translate(achievement.title)}"\n'
                    '${l10n.translate(achievement.description)}\n'
                    '${l10n.translate('shareGetAchievements')}\n${AppUrls.playStore}';
                await Share.share(text,
                    subject: l10n.translate('shareAchievementSubject'));
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStreakTab(AppLocalizations l10n) {
    // Solo logros de rachas (sin cuadro de estadísticas).
    final streakAchievements = _orderedAchievements(_achievements.where((a) =>
        a.id.contains('streak') ||
        (a.category == AchievementCategory.dailyChallenge &&
            a.id.contains('daily_streak'))));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          if (streakAchievements.isNotEmpty)
            ...streakAchievements
                .map((achievement) => _buildAchievementCard(achievement, l10n))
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
    final duelAchievements =
        _orderedAchievements(_achievements.where((a) => a.category == AchievementCategory.duel));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // ── Logros de duelo ──────────────────────────────────────────
          // (El cuadro de resultados de Duelo se muestra en Perfil.)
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

          if (_badges.isEmpty)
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
          else ...[
            // Dos competiciones distintas y con reglas distintas (el global da
            // hasta el 10º; el reto solo al podio), así que van separadas: una
            // lista mezclada haría pensar que se ganan igual.
            if (_badges.challenge.isNotEmpty) ...[
              _buildBadgeSectionTitle(
                  '🏅', l10n.translate('badgesChallengeSection')),
              ..._badges.challenge.map((b) => _buildChallengeBadgeCard(b, l10n)),
              const SizedBox(height: 8),
            ],
            if (_badges.league.isNotEmpty) ...[
              _buildBadgeSectionTitle(
                  '🌍', l10n.translate('badgesGlobalSection')),
              ..._badges.league.map((b) => _buildBadgeCard(b, l10n)),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildBadgeSectionTitle(String emoji, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 15)),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 1,
              color: Colors.white.withValues(alpha: 0.15),
            ),
          ),
        ],
      ),
    );
  }

  /// Bandera del idioma en el que se ganó la insignia. En BD el idioma se
  /// guarda como nombre del enum ('enUS'), pero hay filas antiguas con el
  /// código de locale ('en_US'): se aceptan los dos. Null si no se reconoce.
  String? _languageFlag(String code) {
    if (code.isEmpty) return null;
    for (final l in GameLanguage.values) {
      if (l.name == code) return l.flag;
    }
    final norm = code.replaceAll('-', '_');
    for (final l in GameLanguage.values) {
      if (l.localeCode == norm) return l.flag;
    }
    return null;
  }

  /// Insignia del reto diario: además de la medalla enseña las cifras de la
  /// temporada (retos, mejor reto, perfectos), que es lo que la convierte en
  /// un dato de estadísticas y no solo en un adorno.
  Widget _buildChallengeBadgeCard(ChallengeBadge badge, AppLocalizations l10n) {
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

    final flag = _languageFlag(badge.language);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            badgeColor.withValues(alpha: 0.28),
            Colors.white.withValues(alpha: 0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: badgeColor.withValues(alpha: 0.6), width: 2),
      ),
      child: Column(
        children: [
          Row(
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
                      flag != null
                          ? '${badge.seasonName}  $flag'
                          : badge.seasonName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      badge.finalRank != null
                          ? '${l10n.translate('seasonBadgesRank')} #${badge.finalRank} · ${badge.totalPts} ${l10n.translate('rankingsPtsChallenge')}'
                          : '${badge.totalPts} ${l10n.translate('rankingsPtsChallenge')}',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.white.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _badgeStat('📅', '${badge.daysPlayed}',
                    l10n.translate('rankingsChallengeDays')),
              ),
              Expanded(
                child: _badgeStat('⭐', '${badge.bestPts}',
                    l10n.translate('rankingsChallengeBest')),
              ),
              Expanded(
                child: _badgeStat('🎯', '${badge.perfectDays}',
                    l10n.translate('rankingsChallengePerfect')),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _badgeStat(String emoji, String value, String label) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 14)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 10,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildBadgeCard(SeasonBadge badge, AppLocalizations l10n) {
    final leagueIdx =
        badge.finalLeague.clamp(0, RankingService.leagueColors.length - 1);
    final leagueColor = Color(RankingService.leagueColors[leagueIdx]);
    final leagueName =
        leagueIdx > 0 ? l10n.translate('leagueTier$leagueIdx') : '';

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

  Widget _buildPracticeTab(AppLocalizations l10n) {
    // Solo logros (palabras + partidas jugadas), sin cuadro de estadísticas.
    final practiceAchievements = _orderedAchievements(_achievements.where((a) =>
        a.category == AchievementCategory.words ||
        a.category == AchievementCategory.games));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          if (practiceAchievements.isNotEmpty)
            ...practiceAchievements
                .map((achievement) => _buildAchievementCard(achievement, l10n))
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
  
}