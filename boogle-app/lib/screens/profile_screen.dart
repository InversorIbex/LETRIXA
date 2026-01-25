// screens/profile_screen.dart - % Victorias SOLO MULTIJUGADOR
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
  // ✨ CAMBIO: Ahora usamos estadísticas de multijugador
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
    final userLanguage = authProvider.language ?? authProvider.getLanguageOrDetect();
    
    // ✨ CAMBIO: Cargar estadísticas de multijugador en lugar de generales
    final multiplayerStats = await StatsService.getMultiplayerStats();
    final wordsPercentage = await StatsService.getWordsPercentageByLength();
    final totalWords = await StatsService.getTotalWordsFound();
    final topWords = await StatsService.getTopWords();
    final dailyChallengeStats = await DailyChallengeService.getStats(userLanguage);
    
    setState(() {
      // ✨ CAMBIO: Guardar estadísticas de multijugador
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
      if (_totalWords >= levels[i]['min']! && _totalWords < levels[i]['max']!) {
        currentLevel = levels[i];
        if (i + 1 < levels.length) nextLevel = levels[i + 1];
        break;
      }
    }
    
    if (currentLevel == null) currentLevel = levels.last;
    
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

  void _changeNameAndAvatar() async {
    // Implementación para cambiar nombre y avatar
  }

  Widget _buildLanguageSelector(AuthProvider authProvider, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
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
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.accent],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.language, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.translate('language'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3748),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: GameLanguage.values.map((language) {
              final isSelected = authProvider.language == language;
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => authProvider.setLanguage(language),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? const LinearGradient(colors: [AppColors.primary, AppColors.accent])
                          : null,
                      color: isSelected ? null : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getLanguageName(language, l10n),
                      style: TextStyle(
                        color: isSelected ? Colors.white : const Color(0xFF2D3748),
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _getLanguageName(GameLanguage language, AppLocalizations l10n) {
    switch (language) {
      case GameLanguage.es:
        return l10n.translate('spanish');
      case GameLanguage.enUS:
        return l10n.translate('englishUS');
      case GameLanguage.enGB:
        return l10n.translate('englishUK');
      case GameLanguage.fr:
        return l10n.translate('french');
      case GameLanguage.de:
        return l10n.translate('german');
      case GameLanguage.ptBR:
        return l10n.translate('portugueseBR');
      case GameLanguage.ptPT:
        return l10n.translate('portuguesePT');
    }
  }

  // ✨ CAMBIO: Ahora muestra % victorias SOLO de multijugador
  Widget _buildGeneralStatsEnhanced(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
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
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.accent],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.bar_chart, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.translate('statistics'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3748),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // ✨ CAMBIO: Dos círculos - Victorias multijugador y Total de palabras
          Row(
            children: [
              // Círculo 1: % Victorias en Partidas (solo multijugador)
              Expanded(
                child: Column(
                  children: [
                    SizedBox(
                      width: 120,
                      height: 120,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: _multiplayerWinRate / 100,
                            strokeWidth: 10,
                            backgroundColor: Colors.grey.shade200,
                            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${_multiplayerWinRate.toStringAsFixed(0)}%',
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                              Text(
                                l10n.translate('victories'),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$_multiplayerWins / $_multiplayerGames',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(width: 20),
              
              // Círculo 2: Total de palabras
              Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            Colors.purple.shade300,
                            Colors.purple.shade500,
                          ],
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$_totalWords',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            l10n.translate('words'),
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.translate('totalWords'),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWordsByLength(AppLocalizations l10n) {
    if (_wordsPercentageByLength.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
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
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.accent],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.text_fields, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.translate('wordsByLength'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3748),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          WordsByLengthChart(data: _wordsPercentageByLength),
        ],
      ),
    );
  }

  Widget _buildDailyChallengeStats(AppLocalizations l10n) {
    if (_isLoadingDailyChallenge) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final total = _dailyChallengeStats['total'] ?? 0;
    final won = _dailyChallengeStats['won'] ?? 0;
    final winPercentage = _dailyChallengeStats['winPercentage'] ?? 0.0;
    final currentStreak = _dailyChallengeStats['currentStreak'] ?? 0;
    final maxStreak = _dailyChallengeStats['maxStreak'] ?? 0;
    final attempts = _dailyChallengeStats['attempts'] ?? [0, 0, 0, 0, 0, 0];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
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
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.accent],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.calendar_today, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.translate('dailyChallenge'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3748),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Icons.emoji_events,
                  value: '$won',
                  label: l10n.translate('won'),
                  color: Colors.green.shade600,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.local_fire_department,
                  value: '$currentStreak',
                  label: l10n.translate('currentStreak'),
                  color: Colors.orange.shade600,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.star,
                  value: '$maxStreak',
                  label: l10n.translate('maxStreak'),
                  color: Colors.amber.shade600,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          DailyChallengeAttemptsChart(attempts: attempts),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopWords(AppLocalizations l10n) {
    if (_topWords.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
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
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.accent],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.star, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.translate('topWords'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3748),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _topWords.length,
            itemBuilder: (context, index) {
              final word = _topWords[index];
              final medals = ['🥇', '🥈', '🥉'];
              final medal = index < 3 ? medals[index] : '${index + 1}.';
              
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: index < 3
                      ? LinearGradient(
                          colors: [
                            AppColors.primary.withValues(alpha: 0.1),
                            AppColors.accent.withValues(alpha: 0.05),
                          ],
                        )
                      : null,
                  color: index >= 3 ? Colors.grey.shade100 : null,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 40,
                      child: Text(
                        medal,
                        style: TextStyle(
                          fontSize: index < 3 ? 24 : 16,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        word.key.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2D3748),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${word.value}×',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}