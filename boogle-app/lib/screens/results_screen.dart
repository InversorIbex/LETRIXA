// screens/results_screen.dart - VERSIÓN COMPLETA MEJORADA
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/game_provider.dart';
import '../providers/auth_provider.dart';
import '../models/player.dart';
import '../services/audio_service.dart';
import '../services/haptic_service.dart';
import '../services/achievement_service.dart';
import '../services/stats_service.dart';
import '../services/score_service.dart';
import '../services/score_sync_service.dart';
import '../utils/app_localizations.dart';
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
  /// Sombra oscura para los nombres blancos: el fondo de resultados es un
  /// degradado neón (incluye una banda lima muy clara) sobre el que el blanco
  /// puro pierde contraste. La sombra garantiza legibilidad en cualquier banda.
  static const List<Shadow> _nameShadows = [
    Shadow(color: Color(0xB3000000), blurRadius: 4, offset: Offset(0, 1)),
  ];

  late AnimationController _scaleController;
  late AnimationController _slideController;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;
  
  bool _showConfetti = false;
  bool _statsUpdated = false;

  List<Player> _sortedPlayers = [];
  /// True cuando ya se ha intentado cargar la lista de jugadores. Distingue
  /// "todavía no sé" (primer frame → spinner) de "no hay partida que enseñar"
  /// (→ mensaje y salida). Sin esa distinción, el caso anómalo dejaba la
  /// pantalla girando para siempre.
  bool _playersLoaded = false;
  String? _currentPlayerId;
  // Indica el criterio que rompió el empate del primer puesto (si aplica),
  // para mostrarlo al usuario debajo del podio.
  String? _tiebreakReason;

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

    // Ordenar jugadores con criterios de desempate:
    //  1) Mayor puntuación gana.
    //  2) Empate → menos palabras gana (con la misma puntuación, menos
    //     palabras implica que de media son más largas, más mérito).
    //  3) Empate persiste → palabra más larga encontrada gana.
    _sortedPlayers = List.from(gameProvider.playersWithScores)
      ..sort(_comparePlayersForRanking);

    // Detectar si hubo empate en el primer puesto y por qué se rompió.
    if (mounted) {
      _tiebreakReason =
          _detectTiebreakReason(_sortedPlayers, AppLocalizations.of(context));
    }

    setState(() => _playersLoaded = true);

    // Defensa: si la lista está vacía (caso anómalo, p.ej. navegación a
    // /results sin estado de partida) no continuar para evitar excepciones
    // de "Bad state: No element" al tocar .first.
    if (_sortedPlayers.isEmpty) {
      debugPrint('⚠️ ResultsScreen montado sin jugadores cargados');
      return;
    }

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
    
    // Animaciones. El `mounted` no es decorativo: entre el sonido de victoria y
    // este punto hay varios `await`, y si el jugador sale de la pantalla
    // mientras tanto los controladores ya están dispose() — moverlos revienta
    // con "Null check operator used on a null value" dentro del Ticker.
    if (!mounted) return;
    _scaleController.forward();
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    _slideController.forward();

    // Actualizar estadísticas y logros
    if (!_statsUpdated) {
      await _updateStatsAndAchievements();
      if (!mounted) return;
      setState(() => _statsUpdated = true);
    }

    // Intersticial para usuarios FREE, entre partidas y NO en cada una: el
    // multijugador se repite mucho (sobre todo el 1v1) y un anuncio tras cada
    // partida cansa. Uno de cada 4 mantiene el ingreso y el incentivo a premium
    // ("sin anuncios") sin agobiar. (Práctica: cada 10; duelo: cada 3; bot: 5.)
    if (!authProvider.isPremium && mounted) {
      await Future.delayed(const Duration(seconds: 2));
      await AdService.maybeShowInterstitialEveryN(
        counterKey: 'ad_multi_since',
        everyN: 4,
      );
    }
  }

  Future<void> _updateStatsAndAchievements() async {
    try {
      final gameProvider = context.read<GameProvider>();
      final authProvider = context.read<AuthProvider>();

      // Si por algún motivo no hay jugadores en memoria (transición rara o
      // navegación a /results sin partida real), no actualizamos stats —
      // evita "Bad state: No element" en .first/.firstWhere.
      final players = gameProvider.playersWithScores;
      if (players.isEmpty || _sortedPlayers.isEmpty) {
        debugPrint('⚠️ ResultsScreen sin jugadores; omitiendo update de stats');
        return;
      }

      // Encontrar jugador actual
      final currentPlayer = players.firstWhere(
        (p) => p.id == authProvider.playerId,
        orElse: () => players.first,
      );

      final isWinner = currentPlayer.id == _sortedPlayers.first.id;
      // Último de la sala (penalización -10). Requiere ≥2 jugadores y no ser
      // a la vez primero (sala de 1 no penaliza).
      final isLast = _sortedPlayers.length > 1 &&
          currentPlayer.id == _sortedPlayers.last.id;

      // Actualizar estadísticas locales
      await StatsService.updateMultiplayerStats(
        wordsFound: currentPlayer.wordsFound.length,
        totalScore: currentPlayer.score,
        won: isWinner,
        boardSize: gameProvider.currentRoom?.boardSize ?? 4,
      );

      // Calcular y acumular puntuación de ranking multijugador
      final multiScore = await ScoreService.calculateMultiScore(
        words: currentPlayer.wordsFound,
        won: isWinner,
      );
      // Envío inmediato para todo el mundo (antes solo premium): el ranking se
      // mueve al acabar la partida. Si falla, syncImmediately lo acumula en
      // local y se reintenta al abrir la app.
      final prefs = await SharedPreferences.getInstance();
      final playerId = prefs.getString('player_id') ?? '';
      final language = prefs.getString('player_language') ?? 'es';
      if (playerId.isNotEmpty) {
        unawaited(ScoreSyncService.syncImmediately(
          playerId: playerId,
          language: language,
          score: PendingScore(
            multiPts: multiScore,
            multiWins: isWinner ? 1 : 0,
            multiLosses: isLast ? 1 : 0,
          ),
        ));
      } else {
        await ScoreService.addMultiScore(
            pts: multiScore, won: isWinner, lost: isLast, language: language);
      }
      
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

  /// Compara dos jugadores aplicando los criterios de desempate.
  /// Devuelve negativo si `a` va antes (mejor puesto) que `b`.
  static int _comparePlayersForRanking(Player a, Player b) {
    final scoreCmp = b.score.compareTo(a.score);
    if (scoreCmp != 0) return scoreCmp;

    // Empate en puntos → menos palabras = palabras más largas → gana
    final wordsCmp = a.wordsFound.length.compareTo(b.wordsFound.length);
    if (wordsCmp != 0) return wordsCmp;

    // Sigue el empate → palabra más larga encontrada gana
    final aMax = _longestWordLength(a.wordsFound);
    final bMax = _longestWordLength(b.wordsFound);
    return bMax.compareTo(aMax);
  }

  static int _longestWordLength(List<String> words) {
    if (words.isEmpty) return 0;
    return words.map((w) => w.length).reduce((x, y) => x > y ? x : y);
  }

  /// Si los dos primeros jugadores estaban empatados a puntos, devuelve un
  /// texto explicando por qué se decidió el ganador. Null si no hubo empate.
  static String? _detectTiebreakReason(List<Player> sorted, AppLocalizations l10n) {
    if (sorted.length < 2) return null;
    final first = sorted[0];
    final second = sorted[1];
    if (first.score != second.score) return null;

    if (first.wordsFound.length != second.wordsFound.length) {
      return l10n.translate('tiebreakWords');
    }
    final firstMax = _longestWordLength(first.wordsFound);
    final secondMax = _longestWordLength(second.wordsFound);
    if (firstMax != secondMax) {
      return l10n
          .translate('tiebreakLongest')
          .replaceAll('{letters}', '$firstMax');
    }
    return l10n.translate('tiebreakTotal');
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

    // Sin jugadores no hay resultados que pintar. Media pantalla los daba por
    // supuestos: `_buildGameStats` hacía `firstWhere(..., orElse: () => list.first)`
    // sobre la lista vacía y reventaba con "Bad state: No element" antes de que
    // nadie pudiera hacer nada. Se corta aquí, una vez, en lugar de repetir la
    // comprobación en cada _buildX.
    if (_sortedPlayers.isEmpty) {
      return _buildEmptyState(context);
    }

    return ConfettiAnimation(
      shouldPlay: _showConfetti,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
          gradient: AppColors.primaryGradientFor(context),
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
                        if (_tiebreakReason != null) ...[
                          const SizedBox(height: 12),
                          _buildTiebreakBanner(),
                        ],
                        // Solo en partidas de emparejamiento: las salas privadas
                        // (código/QR) no mueven la Liga.
                        if (gameProvider.isRankedMatch) ...[
                          const SizedBox(height: 16),
                          _buildEloBanner(gameProvider),
                        ],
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

  /// ELO resultante de una partida de emparejamiento. El registro va por red al
  /// terminar (GameProvider._reportRankedMatch), así que puede tardar un
  /// instante: hasta que llega, un indicador de carga.
  Widget _buildEloBanner(GameProvider gameProvider) {
    final result = gameProvider.rankedEloResult;

    if (result?.elo == null) {
      // Sin conexión: el reporte quedó encolado. Mostramos un aviso en vez de un
      // spinner infinito (antes se quedaba girando para siempre).
      if (gameProvider.rankedReportPending) {
        final l10n = AppLocalizations.of(context);
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded, color: Colors.white70, size: 20),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  l10n.translate('resultsEloPending'),
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ),
            ],
          ),
        );
      }
      return const SizedBox(
        height: 24,
        width: 24,
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
      );
    }

    final delta = result!.eloDelta;
    final color = delta > 0
        ? AppColors.secondary
        : delta < 0
            ? AppColors.error
            : Colors.white70;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.military_tech_rounded,
              color: Color(0xFFFFD54F), size: 24),
          const SizedBox(width: 8),
          Text(
            'ELO ${result.elo}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (delta != 0) ...[
            const SizedBox(width: 8),
            Text(
              delta > 0 ? '+$delta' : '$delta',
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
          // Mientras esperamos ACTIVAMENTE la confirmación del servidor, un
          // puntito de "sincronizando" discreto: el número ya es correcto casi
          // siempre. Si estamos sin conexión (reporte encolado), no giramos para
          // siempre: la estimación se queda y se registra al reconectar.
          if (gameProvider.rankedEloIsEstimate &&
              !gameProvider.rankedReportPending) ...[
            const SizedBox(width: 8),
            SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(
                strokeWidth: 1.6,
                color: Colors.white.withValues(alpha: 0.6),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Pantalla de resultados sin jugadores: mientras se cargan, un spinner; si
  /// ya se intentó y no hay nada, un aviso con salida (antes se quedaba
  /// colgada, porque `_initializeResults` también se rinde en ese caso).
  Widget _buildEmptyState(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradientFor(context),
        ),
        child: SafeArea(
          child: Center(
            child: _playersLoaded
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.sentiment_dissatisfied_rounded,
                          color: Colors.white, size: 48),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          l10n.translate('errorLoadingGame'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () {
                          context.read<GameProvider>().reset();
                          Navigator.of(context)
                              .popUntil((route) => route.isFirst);
                        },
                        icon: const Icon(Icons.home),
                        label: Text(l10n.translate('backToHome')),
                      ),
                    ],
                  )
                : const CircularProgressIndicator(color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    if (_sortedPlayers.isEmpty) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);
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
              isCurrentPlayerWinner
                  ? l10n.translate('victory')
                  : l10n.translate('gameFinished'),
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
                  ? l10n.translate('congratsYouWon')
                  : l10n.translate('winnerName').replaceAll('{name}', winner.name),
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

  Widget _buildTiebreakBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.55)),
      ),
      child: Row(
        children: [
          const Icon(Icons.balance, color: Colors.amber, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _tiebreakReason!,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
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
            Flexible(
              child: _buildPodiumPlace(
                player: second,
                place: 2,
                height: 100,
                color: Colors.grey.shade400,
              ),
            ),

            // Primer lugar
            Flexible(
              child: _buildPodiumPlace(
                player: first,
                place: 1,
                height: 140,
                color: Colors.amber,
              ),
            ),

            // Tercer lugar
            if (third != null)
              Flexible(
                child: _buildPodiumPlace(
                  player: third,
                  place: 3,
                  height: 80,
                  color: Colors.brown.shade400,
                ),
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
        Text(
          player.name,
          style: TextStyle(
            color: Colors.white,
            fontSize: isCurrentPlayer ? 14 : 12,
            fontWeight: isCurrentPlayer ? FontWeight.bold : FontWeight.w600,
            // El fondo es un degradado neón (incluye una banda lima muy clara):
            // sin sombra, el blanco se pierde sobre ella. Ver _nameShadows.
            shadows: _nameShadows,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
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
          width: double.infinity,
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
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 16),
          child: Text(
            l10n.translate('fullRanking'),
            style: const TextStyle(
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
                                  shadows: _nameShadows,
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
                                child: Text(
                                  l10n.translate('you'),
                                  style: const TextStyle(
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
                          l10n.translate('wordsCount').replaceAll('{count}', '${player.wordsFound.length}'),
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
    final l10n = AppLocalizations.of(context);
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
          Row(
            children: [
              const Icon(Icons.analytics, color: Colors.white, size: 24),
              const SizedBox(width: 12),
              Text(
                l10n.translate('yourStats'),
                style: const TextStyle(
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
                  label: l10n.translate('points'),
                  value: '${currentPlayer.score}',
                  color: Colors.amber,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.article,
                  label: l10n.translate('words'),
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
                  label: l10n.translate('bestWord'),
                  value: _getBestWord(currentPlayer),
                  color: Colors.green,
                  isText: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.grid_4x4,
                  label: l10n.translate('board'),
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

  Future<void> _shareResult() async {
    final l10n = AppLocalizations.of(context);
    final currentPlayer = _sortedPlayers.firstWhere(
      (p) => p.id == _currentPlayerId,
      orElse: () => _sortedPlayers.first,
    );
    final isWinner = currentPlayer.id == _sortedPlayers.first.id;
    final statsLine = l10n
        .translate('shareMultiStats')
        .replaceAll('{words}', '${currentPlayer.wordsFound.length}')
        .replaceAll('{score}', '${currentPlayer.score}');
    final text = '🏆 ${l10n.translate('shareMultiTitle')}\n'
        '${isWinner ? '🥇 ${l10n.translate('shareMultiWon')}' : '🎮 ${l10n.translate('shareMultiPlayed')}'}\n'
        '📝 $statsLine\n'
        '${l10n.translate('shareMultiCta')}\n${AppUrls.playStore}';
    await Share.share(text, subject: l10n.translate('shareMultiSubject'));
  }

  Widget _buildActions() {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        // Botón compartir
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _shareResult,
            icon: const Icon(Icons.share_rounded),
            label: Text(l10n.translate('shareResults')),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white, width: 2),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Botón volver al inicio
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              // Resetea el estado del provider para que no queden flags
              // (`_isGameFinished` etc.) ni suscripciones de la partida anterior
              // que afecten a la siguiente.
              context.read<GameProvider>().reset();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            icon: const Icon(Icons.home),
            label: Text(l10n.translate('backToHome')),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.primary
                  : Colors.white,
              foregroundColor: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : AppColors.primary,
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
              context.read<GameProvider>().reset();
              Navigator.of(context).popUntil((route) => route.isFirst);
              Navigator.pushNamed(context, '/multiplayer-menu');
            },
            icon: const Icon(Icons.refresh),
            label: Text(l10n.translate('newGame')),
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