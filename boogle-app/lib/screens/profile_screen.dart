// screens/profile_screen.dart - VERSIÓN CORREGIDA SIN NAVEGACIÓN FORZADA
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/auth_provider.dart';
import '../models/game_room.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/duel_service.dart';
import '../services/bot_progress_service.dart';
import '../utils/bot_names.dart';
import '../services/stats_service.dart';
import '../services/daily_challenge_service.dart';
import '../services/player_registration_service.dart';
import '../services/ranking_service.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import '../widgets/avatar_widget.dart';
import '../widgets/stats_charts.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  double _multiplayerWinRate = 0.0;
  // Puntuación local multijugador acumulada — se usa como fallback para
  // inferir la liga (mismos umbrales que `get_league_for_score` en BD).
  int _multiplayerScore = 0;
  // Puntuación de temporada del SERVIDOR (misma fuente que Rankings). Cuando
  // está disponible, manda sobre la local para que la liga del perfil coincida
  // exactamente con la del ranking. -1 = aún no cargada / jugador no registrado.
  int _seasonScore = -1;
  int _seasonLeagueLevel = 0;
  int _multiplayerGames = 0;
  int _multiplayerWins = 0;
  int _multiplayerWords = 0;
  
  Map<int, double> _wordsPercentageByLength = {};
  int _totalWords = 0;
  int _totalGames = 0;
  String _longestWord = '';
  List<MapEntry<String, int>> _topWords = [];
  bool _isLoading = true;
  
  Map<String, dynamic> _dailyChallengeStats = {};
  List<String> _dailyResults = [];
  bool _isLoadingDailyChallenge = true;

  // Stats del Modo Duelo (cacheadas localmente desde el último getMyDuels).
  DuelStats _duelStats = const DuelStats();

  // Stats de Modo Bot (multijugador vs BOT).
  int _botGamesPlayed = 0;
  int _botWins = 0;
  // botId → partidas jugadas (orden desc), para el top 3.
  List<MapEntry<String, int>> _topBots = [];
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _loadStats();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadStats() async {
    setState(() {
      _isLoading = true;
      _isLoadingDailyChallenge = true;
    });
    
    final authProvider = context.read<AuthProvider>();
    
    // 🔧 Obtener idioma con fallback
    final userLanguage = authProvider.language ?? authProvider.getLanguageOrDetect();
    
    // ✅ CAMBIO: Cargar estadísticas de multijugador
    final multiplayerStats = await StatsService.getMultiplayerStats();
    final wordsPercentage = await StatsService.getWordsPercentageByLength();
    final totalWords = await StatsService.getTotalWordsFound();
    final totalGames = await StatsService.getTotalGamesPlayed();
    final longestWord = await StatsService.getLongestWord();
    final topWords = await StatsService.getTopWords();
    final dailyChallengeStats = await DailyChallengeService.getStats(userLanguage);
    final dailyResults = await DailyChallengeService.getRecentResults(userLanguage);
    // Stats de duelo: cacheadas (la bandeja las refresca cuando se abre).
    final duelStats = await DuelService.getCachedStats();

    // Stats de Modo Bot.
    final botPlayed = await BotProgressService.getPlayed();
    final botWinsBy = await BotProgressService.getWinsByBot();
    final botGamesPlayed = botPlayed.values.fold<int>(0, (a, b) => a + b);
    final botWins = botWinsBy.values.fold<int>(0, (a, b) => a + b);
    final topBots = botPlayed.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Puntuación de temporada del servidor (misma fuente que Rankings) para
    // que la insignia de liga del perfil coincida con la del ranking.
    int seasonScore = -1;
    int seasonLeague = 0;
    try {
      final prefs = await SharedPreferences.getInstance();
      final playerId = prefs.getString('player_id');
      final rankLang = prefs.getString('player_language') ?? userLanguage.localeCode;
      if (playerId != null && playerId.isNotEmpty) {
        final ranking = await RankingService.fetchGlobal(
          language: rankLang,
          playerId: playerId,
        );
        if (ranking?.myRank != null) {
          seasonScore = ranking!.myRank!.score;
          seasonLeague = ranking.myRank!.leagueLevel;
        }
      }
    } catch (e) {
      debugPrint('Profile: no se pudo cargar season_score: $e');
    }

    debugPrint('📊 Daily stats: $dailyChallengeStats');
    debugPrint('📊 Total words: $totalWords, Top words: ${topWords.length}');

    setState(() {
      _multiplayerWinRate = multiplayerStats['win_rate'] ?? 0.0;
      _multiplayerScore   = (multiplayerStats['total_score'] ?? 0) as int;
      _seasonScore        = seasonScore;
      _seasonLeagueLevel  = seasonLeague;
      _multiplayerGames   = (multiplayerStats['total_games'] ?? 0) as int;
      _multiplayerWins    = (multiplayerStats['total_wins'] ?? 0) as int;
      _multiplayerWords   = (multiplayerStats['total_words'] ?? 0) as int;

      _wordsPercentageByLength = wordsPercentage;
      _totalWords = totalWords;
      _totalGames = totalGames;
      _longestWord = longestWord;
      _topWords = topWords;
      _dailyChallengeStats = dailyChallengeStats;
      _dailyResults = dailyResults;
      _duelStats = duelStats;
      _botGamesPlayed = botGamesPlayed;
      _botWins = botWins;
      _topBots = topBots.take(3).toList();
      _isLoading = false;
      _isLoadingDailyChallenge = false;
    });
  }

  /// Devuelve el índice de liga 1..6 según la puntuación multijugador.
  /// Idénticos umbrales que la función `get_league_for_score` de Supabase
  /// (migración 013).
  int _leagueLevelFromScore(int score) {
    if (score >= 50000) return 6;
    if (score >= 20000) return 5;
    if (score >= 8000)  return 4;
    if (score >= 3000)  return 3;
    if (score >= 800)   return 2;
    return 1;
  }

  /// Recarga los datos cuando la pestaña vuelve a ser visible
  void refreshStats() {
    _loadStats();
  }

  String _getPlayerLevel() {
    if (_totalWords < 50) return 'Principiante';
    if (_totalWords < 150) return 'Aficionado';
    if (_totalWords < 300) return 'Experto';
    if (_totalWords < 500) return 'Maestro';
    return 'Leyenda';
  }

  static const String _shareUrl = 'https://letrixa.vercel.app';

  /// Botón pequeño de compartir para la cabecera de cada sección de stats.
  Widget _sectionShareButton(VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(
          Icons.share_rounded,
          size: 18,
          color: Colors.white.withValues(alpha: 0.55),
        ),
      ),
    );
  }

  Future<void> _shareGeneralStats(AppLocalizations l10n) async {
    final text = '🔤 LETRIXA — ${l10n.translate('generalStats')}\n'
        '${l10n.translate('profileTotalGames')}: $_totalGames\n'
        '${l10n.translate('totalWords')}: $_totalWords\n'
        '${l10n.translate('profileLongestWord')}: '
        '${_longestWord.isEmpty ? '—' : _longestWord}\n\n$_shareUrl';
    await Share.share(text);
  }

  Future<void> _shareWordsByLength(AppLocalizations l10n) async {
    final buf = StringBuffer('🔤 LETRIXA — ${l10n.translate('wordsByLength')}\n');
    final sorted = _wordsPercentageByLength.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    for (final e in sorted) {
      buf.writeln('${e.key}: ${e.value.toStringAsFixed(0)}%');
    }
    buf.write('\n$_shareUrl');
    await Share.share(buf.toString());
  }

  Future<void> _shareDailyChallenge(AppLocalizations l10n) async {
    final s = _dailyChallengeStats;
    final text = '📅 LETRIXA — ${l10n.translate('dailyChallenge')}\n'
        '${l10n.translate('games')}: ${s['total'] ?? 0}\n'
        '${l10n.translate('wins')}: ${s['won'] ?? 0}\n'
        '${l10n.translate('currentStreak')}: ${s['currentStreak'] ?? 0}\n'
        '${l10n.translate('maxStreak')}: ${s['maxStreak'] ?? 0}\n\n$_shareUrl';
    await Share.share(text);
  }

  Future<void> _shareMultiplayer(AppLocalizations l10n) async {
    final score = _seasonScore >= 0 ? _seasonScore : _multiplayerScore;
    final text = '🎮 LETRIXA — ${l10n.translate('profileMultiplayerTitle')}\n'
        '${l10n.translate('profileMpPlayed')}: $_multiplayerGames\n'
        '${l10n.translate('profileMpWins')}: $_multiplayerWins\n'
        '${l10n.translate('profileMpWinRate')}: '
        '${_multiplayerWinRate.toStringAsFixed(0)}%\n'
        '${l10n.translate('profileMpPoints')}: $score\n\n$_shareUrl';
    await Share.share(text);
  }

  Future<void> _shareDuel(AppLocalizations l10n) async {
    final s = _duelStats;
    final text = '⚔️ LETRIXA — ${l10n.translate('duel_hub_duel_title')}\n'
        '${l10n.translate('duel_stats_played')}: ${s.duelsPlayed}\n'
        '${l10n.translate('duel_stats_wins')}: ${s.duelWins}\n'
        '${l10n.translate('duel_stats_best_streak')}: ${s.duelBestStreak}\n\n$_shareUrl';
    await Share.share(text);
  }

  Future<void> _shareBots(AppLocalizations l10n, GameLanguage lang) async {
    final buf = StringBuffer('🤖 LETRIXA — ${l10n.translate('botStatsTitle')}\n');
    buf.writeln('${l10n.translate('profileMpPlayed')}: $_botGamesPlayed');
    buf.writeln('${l10n.translate('profileMpWins')}: $_botWins');
    if (_topBots.isNotEmpty) {
      buf.writeln('${l10n.translate('topBotsTitle')}:');
      for (final e in _topBots) {
        buf.writeln('• ${BotNames.of(e.key, lang)} (${e.value})');
      }
    }
    buf.write('\n$_shareUrl');
    await Share.share(buf.toString());
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final l10n = AppLocalizations.of(context);
    final lang = authProvider.language ?? authProvider.getLanguageOrDetect();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          l10n.translate('profile'),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded, color: Colors.white),
            tooltip: l10n.translate('settings'),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
          IconButton(
            icon: const Icon(Icons.share_rounded, color: Colors.white),
            tooltip: l10n.translate('shareProfile'),
            onPressed: () {
              final name = authProvider.displayName ?? 'Jugador';
              final text = '$name en LETRIXA\n'
                  '${l10n.translate('totalWords')}: $_totalWords\n'
                  '${l10n.translate('topWords')}: ${_topWords.take(3).map((e) => e.key).join(', ')}\n\n'
                  'https://letrixa.com';
              Share.share(text, subject: l10n.translate('shareProfile'));
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradientFor(context),
        ),
        child: SafeArea(
          child: _isLoading
              ? const Center(
                  child: SizedBox(
                    width: 50,
                    height: 50,
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                )
              : FadeTransition(
                  opacity: _fadeAnimation,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildProfileHeader(authProvider, l10n),
                        const SizedBox(height: 24),
                        _buildLanguageSelector(authProvider, l10n),
                        const SizedBox(height: 24),
                        _buildGeneralStatsEnhanced(l10n),
                        const SizedBox(height: 24),
                        _buildWordsByLength(l10n),
                        const SizedBox(height: 24),
                        _buildDailyChallengeStats(l10n),
                        const SizedBox(height: 24),
                        _buildMultiplayerStats(l10n),
                        const SizedBox(height: 24),
                        _buildDuelStats(l10n),
                        const SizedBox(height: 24),
                        _buildBotsStats(l10n, lang),
                        const SizedBox(height: 24),
                        _buildTopWords(l10n),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(AuthProvider authProvider, AppLocalizations l10n) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardGradientColors = isDark
        ? [AppColors.darkSurface, AppColors.darkSurfaceElevated]
        : [Colors.white.withValues(alpha: 0.98), Colors.white.withValues(alpha: 0.92)];
    final nameColor = isDark ? AppColors.darkTextPrimary : const Color(0xFF2D3748);
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: cardGradientColors,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.15),
            blurRadius: 25,
            offset: const Offset(0, 12),
            spreadRadius: -5,
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary.withValues(alpha: 0.3),
                      AppColors.accent.withValues(alpha: 0.3),
                    ],
                  ),
                ),
              ),
              Container(
                width: 135,
                height: 135,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary.withValues(alpha: 0.5),
                      AppColors.accent.withValues(alpha: 0.5),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.4),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
              ),
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: AvatarWidget(
                    avatar: authProvider.avatar ?? 'avatar1',
                    size: 110,
                    showBorder: false,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF667eea),
                        Color(0xFF764ba2),
                      ],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF667eea).withValues(alpha: 0.5),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _changeNameAndAvatar,
                      customBorder: const CircleBorder(),
                      child: const Padding(
                        padding: EdgeInsets.all(10),
                        child: Icon(
                          Icons.edit_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          Text(
            authProvider.playerName ?? 'Jugador',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: nameColor,
              letterSpacing: -0.5,
            ),
          ),
          
          const SizedBox(height: 12),
          
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.amber.shade300,
                  Colors.orange.shade400,
                  Colors.deepOrange.shade500,
                ],
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.workspace_premium,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  _getPlayerLevel(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),
          _buildLeagueBadge(),

          const SizedBox(height: 16),

          _buildLevelProgress(),
          
          const SizedBox(height: 8),
          
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.emoji_events_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  '$_totalWords ${l10n.translate('wordsFound')}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Insignia de la liga actual (Arcilla → Maestro LETRIXA) calculada a
  /// partir de la puntuación multijugador local. Los umbrales coinciden
  /// con la función `get_league_for_score` de la migración 013 de
  /// Supabase, por lo que la insignia local refleja el mismo tier que
  /// vería el jugador al ir premium y subir su season_score.
  Widget _buildLeagueBadge() {
    // Si tenemos la puntuación de temporada del servidor (misma fuente que
    // Rankings) la usamos para que liga y puntos coincidan con el ranking.
    // Si no, caemos a la puntuación local como fallback.
    final hasSeason = _seasonScore >= 0;
    final score = hasSeason ? _seasonScore : _multiplayerScore;
    final level = hasSeason && _seasonLeagueLevel > 0
        ? _seasonLeagueLevel.clamp(1, RankingService.leagueNames.length - 1)
        : _leagueLevelFromScore(score);
    final name = RankingService.leagueNames[level];
    final color = Color(RankingService.leagueColors[level]);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.7), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.shield, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            'Liga $name',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '· $score pts',
            style: TextStyle(
              color: color.withValues(alpha: 0.8),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelProgress() {
    final l10n = AppLocalizations.of(context);
    
    final levels = [
      {'name': 'Principiante', 'min': 0, 'max': 50, 'icon': '🌱'},
      {'name': 'Aficionado', 'min': 50, 'max': 150, 'icon': '📚'},
      {'name': 'Experto', 'min': 150, 'max': 300, 'icon': '🎯'},
      {'name': 'Maestro', 'min': 300, 'max': 500, 'icon': '🏆'},
      {'name': 'Leyenda', 'min': 500, 'max': 999999, 'icon': '👑'},
    ];
    
    Map<String, dynamic>? currentLevel;
    Map<String, dynamic>? nextLevel;
    
    for (int i = 0; i < levels.length; i++) {
      if (_totalWords >= (levels[i]['min']! as int) && _totalWords < (levels[i]['max']! as int)) {
        currentLevel = levels[i];
        if (i + 1 < levels.length) nextLevel = levels[i + 1];
        break;
      }
    }
    
    currentLevel ??= levels.last;
    
    final currentMin = currentLevel['min'] as int;
    final currentMax = currentLevel['max'] as int;
    final wordsInLevel = _totalWords - currentMin;
    final totalNeeded = currentMax - currentMin;
    final progress = (wordsInLevel / totalNeeded).clamp(0.0, 1.0);
    final wordsRemaining = currentMax - _totalWords;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(currentLevel['icon'] as String, style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 8),
                  Text(
                    currentLevel['name'] as String,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary),
                  ),
                ],
              ),
              if (nextLevel != null)
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_forward, size: 16, color: Colors.grey.shade400),
                      const SizedBox(width: 4),
                      Text(nextLevel['icon'] as String, style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          nextLevel['name'] as String,
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          
          Row(
            children: List.generate(10, (index) {
              final filled = index < (progress * 10).floor();
              return Expanded(
                child: Container(
                  height: 8,
                  margin: EdgeInsets.only(right: index < 9 ? 4 : 0),
                  decoration: BoxDecoration(
                    gradient: filled ? const LinearGradient(colors: [AppColors.primary, AppColors.accent]) : null,
                    color: filled ? null : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }),
          ),
          
          const SizedBox(height: 8),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$_totalWords ${l10n.translate('words').toLowerCase()}',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary),
              ),
              if (nextLevel != null)
                Flexible(
                  child: Text(
                    'Faltan $wordsRemaining para ${nextLevel['name']}',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontStyle: FontStyle.italic),
                    overflow: TextOverflow.ellipsis,
                  ),
                )
              else
                Text(
                  '¡Nivel máximo!',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.amber.shade600),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSelector(AuthProvider authProvider, AppLocalizations l10n) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardGradientColors = isDark
        ? [AppColors.darkSurface, AppColors.darkSurfaceElevated]
        : [Colors.white.withValues(alpha: 0.98), Colors.white.withValues(alpha: 0.92)];
    final titleColor = isDark ? AppColors.darkTextPrimary : const Color(0xFF2D3748);
    final subtitleColor = isDark ? AppColors.darkTextSecondary : Colors.grey.shade600;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: cardGradientColors,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.15),
            blurRadius: 25,
            offset: const Offset(0, 12),
            spreadRadius: -5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.blue.shade400,
                      Colors.purple.shade500,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.language_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.translate('changeLanguage'),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.translate('selectPreferredLanguage'),
                      style: TextStyle(
                        fontSize: 13,
                        color: subtitleColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // 🔧 SELECTOR CON 7 IDIOMAS
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: GameLanguage.values.map((language) {
              return _buildModernLanguageOption(
                language,
                language.flag,
                language.displayName,
                language.localeCode,
                authProvider.language ?? authProvider.getLanguageOrDetect(),
                _getLanguageColor(language),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Color _getLanguageColor(GameLanguage language) {
    switch (language) {
      case GameLanguage.es:
        return const Color(0xFFFF6B6B);
      case GameLanguage.enUS:
        return const Color(0xFF4ECDC4);
      case GameLanguage.enGB:
        return const Color(0xFF45B7D1);
      case GameLanguage.fr:
        return const Color(0xFF95E1D3);
      case GameLanguage.de:
        return const Color(0xFFFFA07A);
      case GameLanguage.ptBR:
        return const Color(0xFF98D8C8);
      case GameLanguage.ptPT:
        return const Color(0xFF6BCB77);
    }
  }

  Widget _buildModernLanguageOption(
    GameLanguage language,
    String flag,
    String name,
    String code,
    GameLanguage currentLanguage,
    Color accentColor,
  ) {
    final isSelected = language == currentLanguage;
    final authProvider = context.read<AuthProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final chipBg = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.grey.shade50;
    final chipBorder = isDark
        ? Colors.white.withValues(alpha: 0.15)
        : Colors.grey.shade200;
    final chipText = isDark
        ? AppColors.darkTextPrimary
        : const Color(0xFF2D3748);

    return InkWell(
      onTap: () async {
        if (language != currentLanguage) {
          await authProvider.setLanguage(language);
          if (mounted) {
            _loadStats();
          }
        }
      },
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        width: 90,
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    accentColor,
                    accentColor.withValues(alpha: 0.8),
                  ],
                )
              : null,
          color: isSelected ? null : chipBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.transparent : chipBorder,
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                    spreadRadius: 1,
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.25)
                    : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Text(
                flag,
                style: TextStyle(
                  fontSize: isSelected ? 36 : 32,
                  height: 1,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : chipText,
                letterSpacing: 0.3,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (isSelected) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required Color color,
    required IconData icon,
    required String title,
    required Widget content,
    String? subtitle,
    Widget? trailing,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
            spreadRadius: -2,
          ),
          const BoxShadow(
            color: Color(0x18000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 4,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withValues(alpha: 0.4)],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: color, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Colors.white.withValues(alpha: 0.95),
                              letterSpacing: 0.6,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withValues(alpha: 0.5),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (trailing != null)
                      trailing
                    else
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: color.withValues(alpha: 0.6),
                              blurRadius: 6,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4, left: 46),
                  child: Container(
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          color.withValues(alpha: 0.3),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                content,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGeneralStatsEnhanced(AppLocalizations l10n) {
    return _buildSectionCard(
      color: AppColors.primary,
      icon: Icons.bar_chart_rounded,
      title: l10n.translate('generalStats').toUpperCase(),
      trailing: _sectionShareButton(() => _shareGeneralStats(l10n)),
      content: Row(
        children: [
          Expanded(
            child: _buildGeneralStatTile(
              icon: Icons.sports_esports_rounded,
              value: '$_totalGames',
              label: l10n.translate('profileTotalGames'),
              color: AppColors.secondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildGeneralStatTile(
              icon: Icons.straighten_rounded,
              value: _longestWord.isEmpty ? '—' : _longestWord,
              label: _longestWord.isEmpty
                  ? l10n.translate('profileLongestWord')
                  : '${l10n.translate('profileLongestWord')} (${_longestWord.length})',
              color: AppColors.primary,
              valueFontSize: _longestWord.length >= 9 ? 16 : 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGeneralStatTile({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    double valueFontSize = 26,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.25), width: 1.5),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                fontSize: valueFontSize,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: value.length > 6 ? 0.5 : 0,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withValues(alpha: 0.65),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWordsByLength(AppLocalizations l10n) {
    return _buildSectionCard(
      color: AppColors.accent,
      icon: Icons.format_size_rounded,
      title: l10n.translate('wordsByLength').toUpperCase(),
      trailing: _sectionShareButton(() => _shareWordsByLength(l10n)),
      content: WordsLengthChart(wordsPercentage: _wordsPercentageByLength),
    );
  }

  Widget _buildDailyChallengeStats(AppLocalizations l10n) {
    return _buildSectionCard(
      color: AppColors.warning,
      icon: Icons.calendar_today_rounded,
      title: l10n.translate('dailyChallenge').toUpperCase(),
      trailing: _sectionShareButton(() => _shareDailyChallenge(l10n)),
      content: _isLoadingDailyChallenge
          ? const Center(
              child: SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(color: AppColors.warning),
              ),
            )
          : Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildDailyStat(
                        l10n.translate('games'),
                        '${_dailyChallengeStats['total'] ?? 0}',
                        Icons.games,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDailyStat(
                        l10n.translate('wins'),
                        '${_dailyChallengeStats['won'] ?? 0}',
                        Icons.check_circle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                WinRatePieChart(
                  winPercentage: _dailyChallengeStats['winPercentage'] ?? 0.0,
                ),
                const SizedBox(height: 24),
                StreakCalendar(
                  currentStreak: _dailyChallengeStats['currentStreak'] ?? 0,
                  maxStreak: _dailyChallengeStats['maxStreak'] ?? 0,
                  dailyResults: _dailyResults,
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.translate('attemptsDistribution'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 12),
                AttemptsDistributionChart(
                  attempts: (_dailyChallengeStats['attempts'] as List?)?.cast<int>() ?? [],
                  total: _dailyChallengeStats['total'] as int? ?? 1,
                ),
              ],
            ),
    );
  }

  Widget _buildDailyStat(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.25), width: 1),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.warning, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withValues(alpha: 0.6),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Card de Multijugador en tiempo real: stats agregadas de las partidas
  /// multijugador en salas (StatsService.getMultiplayerStats). Mismo look
  /// que la card de Duelo para mantener coherencia visual.
  Widget _buildMultiplayerStats(AppLocalizations l10n) {
    final hasData = _multiplayerGames > 0;
    return _buildSectionCard(
      color: AppColors.primary,
      icon: Icons.groups_rounded,
      title: l10n.translate('profileMultiplayerTitle').toUpperCase(),
      trailing: _sectionShareButton(() => _shareMultiplayer(l10n)),
      subtitle: hasData
          ? l10n.translate('profileMultiplayerSubtitle')
          : l10n.translate('profileMultiplayerEmpty'),
      content: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _duelStatTile(
                  Icons.sports_esports,
                  '$_multiplayerGames',
                  l10n.translate('profileMpPlayed'),
                  AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _duelStatTile(
                  Icons.emoji_events,
                  '$_multiplayerWins',
                  l10n.translate('profileMpWins'),
                  AppColors.success,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _duelStatTile(
                  Icons.percent_rounded,
                  '${_multiplayerWinRate.toStringAsFixed(0)}%',
                  l10n.translate('profileMpWinRate'),
                  AppColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _duelStatTile(
                  Icons.text_fields,
                  '$_multiplayerWords',
                  l10n.translate('profileMpWords'),
                  AppColors.accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _duelStatTile(
                  Icons.stars_rounded,
                  '${_seasonScore >= 0 ? _seasonScore : _multiplayerScore}',
                  l10n.translate('profileMpPoints'),
                  AppColors.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Card del Modo Duelo en el perfil: marcador head-to-head global del
  /// jugador. Stats vienen cacheadas desde `DuelService.getCachedStats()`,
  /// que se refresca cada vez que se abre la bandeja de duelos.
  Widget _buildDuelStats(AppLocalizations l10n) {
    final s = _duelStats;
    return _buildSectionCard(
      color: AppColors.pink,
      icon: Icons.sports_kabaddi_rounded,
      title: l10n.translate('duel_hub_duel_title').toUpperCase(),
      trailing: _sectionShareButton(() => _shareDuel(l10n)),
      subtitle: s.duelsPlayed == 0
          ? l10n.translate('duel_stats_empty_hint')
          : l10n
              .translate('duel_stats_winrate')
              .replaceAll('{rate}', s.winRate.toStringAsFixed(0)),
      content: Column(
        children: [
          // Fila 1: jugados / ganados / perdidos
          Row(
            children: [
              Expanded(
                child: _duelStatTile(
                  Icons.sports_esports,
                  '${s.duelsPlayed}',
                  l10n.translate('duel_stats_played'),
                  AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _duelStatTile(
                  Icons.emoji_events,
                  '${s.duelWins}',
                  l10n.translate('duel_stats_wins'),
                  AppColors.success,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _duelStatTile(
                  Icons.close_rounded,
                  '${s.duelLosses}',
                  l10n.translate('duel_stats_losses'),
                  AppColors.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Fila 2: empates / racha actual / mejor racha
          Row(
            children: [
              Expanded(
                child: _duelStatTile(
                  Icons.handshake,
                  '${s.duelDraws}',
                  l10n.translate('duel_stats_draws'),
                  AppColors.warning,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _duelStatTile(
                  Icons.local_fire_department,
                  '${s.duelWinStreak}',
                  l10n.translate('duel_stats_current_streak'),
                  Colors.orange.shade400,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _duelStatTile(
                  Icons.workspace_premium,
                  '${s.duelBestStreak}',
                  l10n.translate('duel_stats_best_streak'),
                  AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // CTA opcional: ir a la bandeja para refrescar.
          TextButton.icon(
            onPressed: () {
              Navigator.pushNamed(context, '/duel-inbox')
                  .then((_) => _loadStats());
            },
            icon: const Icon(Icons.inbox_rounded, size: 18,
                color: AppColors.pink),
            label: Text(
              l10n.translate('duel_inbox_title'),
              style: const TextStyle(
                color: AppColors.pink,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _duelStatTile(
      IconData icon, String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withValues(alpha: 0.7),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  /// Sección de Modo Bot en el perfil: partidas jugadas/ganadas contra bots
  /// y top 3 de bots contra los que más se ha jugado.
  Widget _buildBotsStats(AppLocalizations l10n, GameLanguage lang) {
    final medalColors = [
      Colors.amber.shade300,
      Colors.blueGrey.shade300,
      const Color(0xFFCD7F32),
    ];
    return _buildSectionCard(
      color: AppColors.accent,
      icon: Icons.smart_toy_rounded,
      title: l10n.translate('botStatsTitle').toUpperCase(),
      trailing: _sectionShareButton(() => _shareBots(l10n, lang)),
      content: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _duelStatTile(
                  Icons.sports_esports,
                  '$_botGamesPlayed',
                  l10n.translate('profileMpPlayed'),
                  AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _duelStatTile(
                  Icons.emoji_events,
                  '$_botWins',
                  l10n.translate('profileMpWins'),
                  AppColors.success,
                ),
              ),
            ],
          ),
          if (_topBots.isNotEmpty) ...[
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.translate('topBotsTitle'),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 10),
            ..._topBots.asMap().entries.map((entry) {
              final index = entry.key;
              final botId = entry.value.key;
              final played = entry.value.value;
              final medalColor = medalColors[index.clamp(0, 2)];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: medalColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: medalColor.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.emoji_events_rounded,
                        color: medalColor, size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        BotNames.of(botId, lang),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: AppColors.accent.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        '$played×',
                        style: const TextStyle(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildTopWords(AppLocalizations l10n) {
    final medalColors = [
      Colors.amber.shade300,
      Colors.blueGrey.shade300,
      const Color(0xFFCD7F32),
    ];

    return _buildSectionCard(
      color: AppColors.secondary,
      icon: Icons.star_rounded,
      title: l10n.translate('topWords').toUpperCase(),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _topWords.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  l10n.translate('noWords'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 14,
                  ),
                ),
              ),
            )
          : Column(
              children: _topWords.asMap().entries.map((entry) {
                final index = entry.key;
                final wordEntry = entry.value;
                final isMedal = index < 3;
                final medalColor = isMedal ? medalColors[index] : null;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: isMedal
                        ? medalColor!.withValues(alpha: 0.08)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isMedal
                          ? medalColor!.withValues(alpha: 0.35)
                          : Colors.white.withValues(alpha: 0.08),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 32,
                        child: isMedal
                            ? Icon(Icons.emoji_events_rounded, color: medalColor, size: 26)
                            : Text(
                                '${index + 1}',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.4),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                                textAlign: TextAlign.center,
                              ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          wordEntry.key.toUpperCase(),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: isMedal ? medalColor : Colors.white.withValues(alpha: 0.85),
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.secondary.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          '${wordEntry.value}×',
                          style: const TextStyle(
                            color: AppColors.secondary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          if (_topWords.isNotEmpty) ...[
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _confirmResetTopWords,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white.withValues(alpha: 0.6),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 32),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: Text(
                  l10n.translate('resetTopWords'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Confirma y vacía el listado de palabras más encontradas.
  Future<void> _confirmResetTopWords() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n.translate('resetTopWords'),
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(
          l10n.translate('resetTopWordsConfirm'),
          style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              l10n.translate('cancel'),
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.pink),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.translate('reset')),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await StatsService.clearWordsHistory();
    if (!mounted) return;
    setState(() => _topWords = []);
  }

  Future<void> _changeNameAndAvatar() async {
    final authProvider = context.read<AuthProvider>();
    final l10n = AppLocalizations.of(context);
    final isPremium = authProvider.isPremium;
    final currentName = authProvider.playerName ?? '';

    // El sufijo "-XYZ" se preserva para usuarios free.
    String suffix = '';
    String initialEditable = currentName;
    final dashIdx = currentName.indexOf('-');
    if (dashIdx > 0) {
      suffix = currentName.substring(dashIdx); // ej: "-3K7"
      if (!isPremium) {
        initialEditable = currentName.substring(0, dashIdx); // "MANU"
      }
    }

    final TextEditingController nameController =
        TextEditingController(text: initialEditable);
    String selectedAvatar =
        authProvider.avatar ?? 'assets/images/avatars/Avatar_1.webp';
    String? errorText;
    bool isSaving = false;

    String? validate(String value) {
      final v = value.trim().toUpperCase();
      if (isPremium) {
        // Premium: nombre completo, 6-12 chars, A-Z y 0-9, empieza por letra
        if (v.length < 6) return 'Mínimo 6 caracteres';
        if (v.length > 12) return 'Máximo 12 caracteres';
        if (!RegExp(r'^[A-Z]').hasMatch(v)) return 'Debe empezar por letra';
        if (!RegExp(r'^[A-Z][A-Z0-9]*$').hasMatch(v)) {
          return 'Solo letras y números';
        }
      } else {
        // Free: solo la parte base; sufijo se mantiene
        return PlayerRegistrationService.validateBaseName(v);
      }
      return null;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(l10n.translate('editProfile')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                    LengthLimitingTextInputFormatter(isPremium ? 12 : 8),
                  ],
                  onChanged: (v) =>
                      setDialogState(() => errorText = validate(v)),
                  decoration: InputDecoration(
                    labelText: isPremium ? 'Nombre completo' : 'Tu nombre',
                    helperText: isPremium
                        ? '6-12 caracteres, letras y números, empieza por letra'
                        : '4-8 caracteres. El sufijo $suffix no se puede cambiar.',
                    helperMaxLines: 2,
                    suffixText: isPremium ? null : suffix,
                    suffixStyle: const TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                    errorText: errorText,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.translate('chooseAvatar'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    'assets/images/avatars/Avatar_1.webp',
                    'assets/images/avatars/Avatar_2.webp',
                    'assets/images/avatars/Avatar_3.webp',
                    'assets/images/avatars/Avatar_4.webp',
                    'assets/images/avatars/Avatar_5.webp',
                    'assets/images/avatars/Avatar_6.webp',
                    'assets/images/avatars/Avatar_7.webp',
                    'assets/images/avatars/Avatar_8.webp',
                    'assets/images/avatars/Avatar_9.webp',
                    'assets/images/avatars/Avatar_10.webp',
                  ].map((avatar) {
                    return GestureDetector(
                      onTap: () => setDialogState(() => selectedAvatar = avatar),
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: selectedAvatar == avatar
                              ? AppColors.primary
                              : Colors.grey.shade200,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selectedAvatar == avatar
                                ? AppColors.accent
                                : Colors.grey,
                            width: selectedAvatar == avatar ? 3 : 1,
                          ),
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            avatar,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.person);
                            },
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(dialogCtx),
              child: Text(l10n.translate('cancel')),
            ),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      final input = nameController.text.trim();
                      final err = validate(input);
                      if (err != null) {
                        setDialogState(() => errorText = err);
                        return;
                      }
                      setDialogState(() {
                        isSaving = true;
                        errorText = null;
                      });
                      final saved = await _saveProfileEdit(
                        newName: input.toUpperCase(),
                        avatar: selectedAvatar,
                        suffix: suffix,
                        isPremium: isPremium,
                      );
                      if (!ctx.mounted) return;
                      if (saved == null) {
                        Navigator.pop(dialogCtx);
                      } else {
                        setDialogState(() {
                          isSaving = false;
                          errorText = saved;
                        });
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      width: 18, height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(l10n.translate('save')),
            ),
          ],
        ),
      ),
    );
  }

  /// Persiste el nombre nuevo:
  /// 1. Llama a la edge function `update-display-name` (BD).
  /// 2. Si la BD devuelve OK, guarda el nombre final en SharedPreferences.
  ///
  /// Devuelve null si todo OK, o un mensaje de error legible si falla.
  Future<String?> _saveProfileEdit({
    required String newName,
    required String avatar,
    required String suffix,
    required bool isPremium,
  }) async {
    final authProvider = context.read<AuthProvider>();

    // Para premium: nombre tal cual. Para free: pegamos el sufijo guardado
    // sólo localmente (la BD lo recompone igual server-side).
    final localFinalName = isPremium ? newName : '$newName$suffix';

    // Capturar antes de actualizar localmente para comparar correctamente.
    final previousName = authProvider.playerName ?? '';

    // Avatar siempre se guarda local (no requiere BD)
    await authProvider.setPlayerInfo(
      localFinalName, avatar,
      language: authProvider.language,
    );

    // Sincronizar nombre con BD (solo si cambió)
    final shouldSync = previousName != localFinalName;
    if (shouldSync) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final playerId = prefs.getString('player_id') ?? '';
        final deviceId = await PlayerRegistrationService.getDeviceId();

        final response = await Supabase.instance.client.functions.invoke(
          'update-display-name',
          body: {
            'new_name':  newName,
            'player_id': playerId,
            'device_id': deviceId,
          },
        );

        if (response.status != 200) {
          final err = (response.data as Map?)?['error']?.toString() ?? 'unknown';
          debugPrint('⚠️ update-display-name HTTP ${response.status} err=$err data=${response.data}');
          if (err == 'name_taken') return 'Ese nombre ya está en uso';
          if (err == 'invalid_base_format' || err == 'invalid_name_format') {
            return 'Formato de nombre no válido';
          }
          // En caso de otro error, revertimos el nombre local
          await authProvider.setPlayerInfo(
            previousName, avatar,
            language: authProvider.language,
          );
          return 'No se pudo guardar el nombre ($err)';
        }

        // Server pudo haber normalizado el nombre — usar el devuelto
        debugPrint('✅ update-display-name OK data=${response.data}');
        final data = response.data as Map<String, dynamic>;
        final serverName = data['display_name'] as String?;
        if (serverName != null && serverName != localFinalName) {
          await authProvider.setPlayerInfo(
            serverName, avatar,
            language: authProvider.language,
          );
          // Persistir también en player_display_name
          final prefs2 = await SharedPreferences.getInstance();
          await prefs2.setString('player_display_name', serverName);
        }
      } catch (e) {
        // Sin red u otro error — revertimos
        debugPrint('❌ update-display-name exception: $e');
        await authProvider.setPlayerInfo(
          previousName, avatar,
          language: authProvider.language,
        );
        return 'Sin conexión, no se pudo actualizar el nombre';
      }
    }

    _loadStats();
    return null;
  }
}