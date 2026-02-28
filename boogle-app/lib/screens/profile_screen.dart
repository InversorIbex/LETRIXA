// screens/profile_screen.dart - VERSIÓN CORREGIDA SIN NAVEGACIÓN FORZADA
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/game_room.dart';
import '../services/stats_service.dart';
import '../services/daily_challenge_service.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import '../widgets/avatar_widget.dart';
import '../widgets/stats_charts.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  // ✅ CAMBIO: Variables de multijugador
  double _multiplayerWinRate = 0.0;
  int _multiplayerGames = 0;
  int _multiplayerWins = 0;
  
  Map<int, double> _wordsPercentageByLength = {};
  int _totalWords = 0;
  List<MapEntry<String, int>> _topWords = [];
  bool _isLoading = true;
  
  Map<String, dynamic> _dailyChallengeStats = {};
  bool _isLoadingDailyChallenge = true;
  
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
    final topWords = await StatsService.getTopWords();
    final dailyChallengeStats = await DailyChallengeService.getStats(userLanguage);
    
    setState(() {
      // ✅ CAMBIO: Asignar stats de multijugador
      _multiplayerWinRate = multiplayerStats['win_rate'] ?? 0.0;
      _multiplayerGames = multiplayerStats['total_games'] ?? 0;
      _multiplayerWins = multiplayerStats['total_wins'] ?? 0;
      
      _wordsPercentageByLength = wordsPercentage;
      _totalWords = totalWords;
      _topWords = topWords;
      _dailyChallengeStats = dailyChallengeStats;
      _isLoading = false;
      _isLoadingDailyChallenge = false;
    });
  }

  String _getPlayerLevel() {
    if (_totalWords < 50) return 'Principiante';
    if (_totalWords < 150) return 'Aficionado';
    if (_totalWords < 300) return 'Experto';
    if (_totalWords < 500) return 'Maestro';
    return 'Leyenda';
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final l10n = AppLocalizations.of(context);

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
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF667eea),
              Color(0xFF764ba2),
              Color(0xFFf093fb),
            ],
          ),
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
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.98),
            Colors.white.withValues(alpha: 0.92),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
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
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: Color(0xFF2D3748),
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
                Icon(
                  Icons.emoji_events_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  '$_totalWords ${l10n.translate('wordsFound')}',
                  style: TextStyle(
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
                Row(
                  children: [
                    Icon(Icons.arrow_forward, size: 16, color: Colors.grey.shade400),
                    const SizedBox(width: 4),
                    Text(nextLevel['icon'] as String, style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 4),
                    Text(
                      nextLevel['name'] as String,
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ],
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
                Text(
                  'Faltan $wordsRemaining para ${nextLevel['name']}',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontStyle: FontStyle.italic),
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
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.98),
            Colors.white.withValues(alpha: 0.92),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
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
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2D3748),
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.translate('selectPreferredLanguage'),
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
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
          color: isSelected ? null : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.grey.shade200,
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
                color: isSelected ? Colors.white : const Color(0xFF2D3748),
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

  Widget _buildGeneralStatsEnhanced(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.blue.shade400,
            Colors.purple.shade500,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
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
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.bar_chart, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.translate('generalStats').toUpperCase(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // ✅ CAMBIO: Usar _multiplayerWinRate en lugar de _winPercentage
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              ProgressCircle(
                percentage: _multiplayerWinRate,
                label: l10n.translate('wins'),
                color: Colors.green.shade300,
                icon: Icons.emoji_events,
              ),
              ProgressCircle(
                percentage: _totalWords > 0 ? (_totalWords / 10).clamp(0, 100) : 0,
                label: '$_totalWords\n${l10n.translate('words')}',
                color: Colors.blue.shade300,
                icon: Icons.text_fields,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWordsByLength(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.pink.shade400,
            Colors.red.shade500,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.pink.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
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
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.format_size, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.translate('wordsByLength').toUpperCase(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          WordsLengthChart(wordsPercentage: _wordsPercentageByLength),
        ],
      ),
    );
  }

  Widget _buildDailyChallengeStats(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.orange.shade400, Colors.deepOrange.shade600],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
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
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.emoji_events, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.translate('dailyChallenge').toUpperCase(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          if (_isLoadingDailyChallenge)
            const Center(
              child: SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(color: Colors.white),
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: _buildDailyStat(l10n.translate('games'), '${_dailyChallengeStats['total'] ?? 0}', Icons.games),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDailyStat(l10n.translate('wins'), '${_dailyChallengeStats['won'] ?? 0}', Icons.check_circle),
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
            ),
            
            const SizedBox(height: 24),
            
            Text(
              l10n.translate('attemptsDistribution'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            
            AttemptsDistributionChart(
              attempts: (_dailyChallengeStats['attempts'] as List?)?.cast<int>() ?? [],
              total: _dailyChallengeStats['total'] as int? ?? 1,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDailyStat(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(14),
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
          const SizedBox(height: 2),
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

  Widget _buildTopWords(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.indigo.shade400,
            Colors.cyan.shade500,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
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
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.workspace_premium, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.translate('topWords').toUpperCase(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          if (_topWords.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  l10n.translate('noWords'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 14,
                  ),
                ),
              ),
            )
          else
            ..._topWords.asMap().entries.map((entry) {
              final index = entry.key;
              final wordEntry = entry.value;
              
              IconData? medalIcon;
              Color? medalColor;
              if (index == 0) {
                medalIcon = Icons.emoji_events;
                medalColor = Colors.amber.shade300;
              } else if (index == 1) {
                medalIcon = Icons.emoji_events;
                medalColor = Colors.grey.shade300;
              } else if (index == 2) {
                medalIcon = Icons.emoji_events;
                medalColor = Colors.brown.shade300;
              }
              
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                  border: index < 3
                      ? Border.all(color: medalColor!, width: 2)
                      : null,
                ),
                child: Row(
                  children: [
                    if (medalIcon != null)
                      Icon(medalIcon, color: medalColor, size: 28)
                    else
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.3),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        wordEntry.key.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${wordEntry.value}x',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Future<void> _changeNameAndAvatar() async {
    final authProvider = context.read<AuthProvider>();
    final l10n = AppLocalizations.of(context);
    final TextEditingController nameController = TextEditingController(
      text: authProvider.playerName ?? '',
    );
    String selectedAvatar = authProvider.avatar ?? 'assets/images/avatars/Avatar_1.webp';
    
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(l10n.translate('editProfile')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: l10n.translate('name'),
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
                      onTap: () => setState(() => selectedAvatar = avatar),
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
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.translate('cancel')),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  Navigator.pop(context, {
                    'name': nameController.text,
                    'avatar': selectedAvatar,
                  });
                }
              },
              child: Text(l10n.translate('save')),
            ),
          ],
        ),
      ),
    );
    
    if (result != null) {
      await authProvider.setPlayerInfo(
        result['name']!,
        result['avatar']!,
        language: authProvider.language,
      );
      _loadStats();
    }
  }
}