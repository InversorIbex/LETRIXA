// screens/results_screen.dart - VERSIÓN COMPLETA MEJORADA
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../providers/auth_provider.dart';
import '../models/player.dart';
import '../services/audio_service.dart';
import '../services/haptic_service.dart';
import '../services/achievement_service.dart';
import '../services/stats_service.dart';
import '../utils/constants.dart';
import '../widgets/avatar_widget.dart';
import '../widgets/confetti_animation.dart';
import '../mixins/achievement_checker_mixin.dart';
import '../services/ad_service.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen>
    with TickerProviderStateMixin, AchievementCheckerMixin {
  late AnimationController _scaleController;
  late AnimationController _slideController;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;
  
  bool _showConfetti = false;
  bool _statsUpdated = false;
  
  List<Player> _sortedPlayers = [];
  String? _currentPlayerId;

  @override
  void initState() {
    super.initState();
    
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _scaleAnimation = CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeResults();
    });
  }

  Future<void> _initializeResults() async {
    if (!mounted) return;
    
    final gameProvider = context.read<GameProvider>();
    final authProvider = context.read<AuthProvider>();
    
    _currentPlayerId = authProvider.playerId;
    
    // Ordenar jugadores por puntuación
    _sortedPlayers = List.from(gameProvider.players)
      ..sort((a, b) => b.score.compareTo(a.score));
    
    setState(() {});
    
    // Determinar si el jugador actual ganó
    final currentPlayer = _sortedPlayers.firstWhere(
      (p) => p.id == _currentPlayerId,
      orElse: () => _sortedPlayers.first,
    );
    
    final isWinner = currentPlayer.id == _sortedPlayers.first.id;
    
    if (isWinner) {
      setState(() => _showConfetti = true);
      await AudioService.playBackground('victory');
      await HapticService.success();
    } else {
      await AudioService.play('game_over');
    }
    
    // Animaciones
    _scaleController.forward();
    await Future.delayed(const Duration(milliseconds: 300));
    _slideController.forward();
    
    // Actualizar estadísticas y logros
    if (!_statsUpdated) {
      await _updateStatsAndAchievements();
      setState(() => _statsUpdated = true);
    }

    // Mostrar intersticial para usuarios FREE (entre partidas, nunca durante)
    if (!authProvider.isPremium && mounted) {
      await Future.delayed(const Duration(seconds: 2));
      await AdService.showInterstitialAd();
    }
  }

  Future<void> _updateStatsAndAchievements() async {
    try {
      final gameProvider = context.read<GameProvider>();
      final authProvider = context.read<AuthProvider>();
      
      // Encontrar jugador actual
      final currentPlayer = gameProvider.players.firstWhere(
        (p) => p.id == authProvider.playerId,
        orElse: () => gameProvider.players.first,
      );
      
      // Actualizar estadísticas
      await StatsService.updateMultiplayerStats(
        wordsFound: currentPlayer.wordsFound.length,
        totalScore: currentPlayer.score,
        won: currentPlayer.id == _sortedPlayers.first.id,
        boardSize: gameProvider.currentRoom?.boardSize ?? 4,
      );
      
      // Actualizar logros
      await AchievementService.updateProgress(
        'multiplayer_first',
        1,
      );
      
      if (currentPlayer.id == _sortedPlayers.first.id) {
        await AchievementService.updateProgress(
          'multiplayer_win',
          1,
        );
      }
      
      // Verificar logros especiales
      if (currentPlayer.wordsFound.length >= 15) {
        await AchievementService.updateProgress(
          'word_collector_10',
          1,
        );
      }
      
      await AchievementService.checkAchievements();
      if (mounted) await checkPendingAchievements();

      debugPrint('✅ Stats and achievements updated');
    } catch (e) {
      debugPrint('❌ Error updating stats: $e');
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _slideController.dispose();
    AudioService.stopAll();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.watch<GameProvider>();
    
    return ConfettiAnimation(
      shouldPlay: _showConfetti,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient,
          ),
          child: SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        _buildPodium(),
                        const SizedBox(height: 32),
                        _buildPlayersList(),
                        const SizedBox(height: 32),
                        _buildGameStats(gameProvider),
                        const SizedBox(height: 24),
                        _buildActions(),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    if (_sortedPlayers.isEmpty) {
      return const SizedBox.shrink();
    }
    
    final winner = _sortedPlayers.first;
    final isCurrentPlayerWinner = winner.id == _currentPlayerId;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isCurrentPlayerWinner
              ? [Colors.amber.shade400, Colors.orange.shade600]
              : [Colors.blue.shade400, Colors.blue.shade700],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Column(
          children: [
            Icon(
              isCurrentPlayerWinner ? Icons.emoji_events : Icons.flag,
              size: 64,
              color: Colors.white,
            ),
            const SizedBox(height: 12),
            Text(
              isCurrentPlayerWinner ? '¡VICTORIA!' : 'PARTIDA FINALIZADA',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isCurrentPlayerWinner
                  ? '¡Felicidades, has ganado!'
                  : 'Ganador: ${winner.name}',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withValues(alpha:0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPodium() {
    if (_sortedPlayers.length < 3) {
      return const SizedBox.shrink();
    }
    
    final first = _sortedPlayers[0];
    final second = _sortedPlayers[1];
    final third = _sortedPlayers.length > 2 ? _sortedPlayers[2] : null;
    
    return SlideTransition(
      position: _slideAnimation,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha:0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withValues(alpha:0.3),
            width: 2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Segundo lugar
            _buildPodiumPlace(
              player: second,
              place: 2,
              height: 100,
              color: Colors.grey.shade400,
            ),
            
            // Primer lugar
            _buildPodiumPlace(
              player: first,
              place: 1,
              height: 140,
              color: Colors.amber,
            ),
            
            // Tercer lugar
            if (third != null)
              _buildPodiumPlace(
                player: third,
                place: 3,
                height: 80,
                color: Colors.brown.shade400,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPodiumPlace({
    required Player player,
    required int place,
    required double height,
    required Color color,
  }) {
    final isCurrentPlayer = player.id == _currentPlayerId;
    
    return Column(
      children: [
        // Avatar con medalla
        Stack(
          children: [
            AvatarWidget(
              avatar: player.avatar,
              size: place == 1 ? 70 : 60,
              showBorder: true,
              borderColor: color,
              borderWidth: 3,
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 2,
                  ),
                ),
                child: Text(
                  place.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 8),
        
        // Nombre
        SizedBox(
          width: 80,
          child: Text(
            player.name,
            style: TextStyle(
              color: Colors.white,
              fontSize: isCurrentPlayer ? 14 : 12,
              fontWeight: isCurrentPlayer ? FontWeight.bold : FontWeight.w600,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        
        const SizedBox(height: 4),
        
        // Puntuación
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${player.score}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
        
        const SizedBox(height: 8),
        
        // Podio
        Container(
          width: 80,
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                color,
                color.withValues(alpha:0.6),
              ],
            ),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(8),
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha:0.3),
              width: 2,
            ),
          ),
          child: Center(
            child: Text(
              place == 1 ? '1°' : place == 2 ? '2°' : '3°',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlayersList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 8, bottom: 16),
          child: Text(
            'Clasificación Completa',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        
        ...List.generate(_sortedPlayers.length, (index) {
          final player = _sortedPlayers[index];
          final isCurrentPlayer = player.id == _currentPlayerId;
          
          return TweenAnimationBuilder<double>(
            duration: Duration(milliseconds: 400 + (index * 100)),
            tween: Tween(begin: 0.0, end: 1.0),
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 20 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isCurrentPlayer
                      ? [
                          AppColors.primary.withValues(alpha:0.4),
                          AppColors.primary.withValues(alpha:0.2),
                        ]
                      : [
                          Colors.white.withValues(alpha:0.15),
                          Colors.white.withValues(alpha:0.05),
                        ],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isCurrentPlayer
                      ? AppColors.primary
                      : Colors.white.withValues(alpha:0.2),
                  width: isCurrentPlayer ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  // Posición
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: _getPlaceColor(index + 1),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(width: 12),
                  
                  // Avatar
                  AvatarWidget(
                    avatar: player.avatar,
                    size: 50,
                    showBorder: true,
                    borderColor: Colors.white,
                    borderWidth: 2,
                  ),
                  
                  const SizedBox(width: 12),
                  
                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                player.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isCurrentPlayer) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'TÚ',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${player.wordsFound.length} palabras',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha:0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Puntuación
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: _getPlaceColor(index + 1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${player.score}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Color _getPlaceColor(int place) {
    switch (place) {
      case 1:
        return Colors.amber;
      case 2:
        return Colors.grey.shade400;
      case 3:
        return Colors.brown.shade400;
      default:
        return Colors.blue.shade600;
    }
  }

  Widget _buildGameStats(GameProvider gameProvider) {
    final currentPlayer = _sortedPlayers.firstWhere(
      (p) => p.id == _currentPlayerId,
      orElse: () => _sortedPlayers.first,
    );
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha:0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha:0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.analytics, color: Colors.white, size: 24),
              SizedBox(width: 12),
              Text(
                'Tus Estadísticas',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Icons.emoji_events,
                  label: 'Puntos',
                  value: '${currentPlayer.score}',
                  color: Colors.amber,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.article,
                  label: 'Palabras',
                  value: '${currentPlayer.wordsFound.length}',
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Icons.trending_up,
                  label: 'Mejor palabra',
                  value: _getBestWord(currentPlayer),
                  color: Colors.green,
                  isText: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.grid_4x4,
                  label: 'Tablero',
                  value: '${gameProvider.currentRoom?.boardSize ?? 4}x${gameProvider.currentRoom?.boardSize ?? 4}',
                  color: Colors.purple,
                  isText: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    bool isText = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha:0.5),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withValues(alpha:0.8),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: isText ? 14 : 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  String _getBestWord(Player player) {
    if (player.wordsFound.isEmpty) return '-';
    
    // Palabra más larga
    final longestWord = player.wordsFound.reduce(
      (curr, next) => curr.length > next.length ? curr : next,
    );
    
    return longestWord.toUpperCase();
  }

  Widget _buildActions() {
    return Column(
      children: [
        // Botón volver al inicio
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            icon: const Icon(Icons.home),
            label: const Text('Volver al Inicio'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        
        const SizedBox(height: 12),
        
        // Botón nueva partida
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
              Navigator.pushNamed(context, '/multiplayer-menu');
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Nueva Partida'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white, width: 2),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}