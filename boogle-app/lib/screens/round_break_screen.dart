// screens/round_break_screen.dart — Pantalla entre rondas con puntuaciones
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../providers/auth_provider.dart';
import '../models/player.dart';
import '../services/reaction_service.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import '../utils/reactions.dart';
import '../widgets/avatar_widget.dart';
import '../widgets/reaction_bar.dart';

class RoundBreakScreen extends StatefulWidget {
  const RoundBreakScreen({super.key});

  @override
  State<RoundBreakScreen> createState() => _RoundBreakScreenState();
}

class _RoundBreakScreenState extends State<RoundBreakScreen> with SingleTickerProviderStateMixin {
  // Tras este tiempo en la pantalla sin que avance la partida, asumimos que el
  // anfitrión podría haber cerrado la app y ofrecemos al non-host una salida
  // con resultados parciales.
  static const Duration _hostAbandonThreshold = Duration(seconds: 30);

  bool _hasNavigated = false;
  GameProvider? _gameProvider;
  Timer? _pollTimer;
  DateTime? _enteredAt;
  bool _hostAbandoned = false;

  Map<String, List<String>> _roundWords = {};
  Map<String, int> _roundScores = {};
  Map<String, int> _totalScores = {};
  bool _isLoading = true;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  // ── Reacciones ─────────────────────────────────────────────────────────────
  ReactionService? _reactions;
  ReactionKind? _myReaction;
  int _myReactionStamp = 0;
  ReactionKind? _oppReaction;
  int _oppReactionStamp = 0;

  @override
  void initState() {
    super.initState();
    _enteredAt = DateTime.now();
    _animController = AnimationController(duration: const Duration(milliseconds: 500), vsync: this);
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _gameProvider = context.read<GameProvider>();
      _gameProvider!.addListener(_onGameStateChanged);
      _loadStats();
      // Polling fallback: si Realtime no dispara, verificar cada 2s
      _pollTimer = Timer.periodic(const Duration(seconds: 2), (_) => _pollForNextRound());

      final roomCode = _gameProvider!.roomCode;
      final playerId = context.read<AuthProvider>().playerId;
      if (roomCode != null && playerId != null) {
        _reactions = ReactionService(roomCode: roomCode, playerId: playerId)
          ..connect((kind) {
            if (!mounted) return;
            setState(() {
              _oppReaction = kind;
              _oppReactionStamp++;
            });
          });
      }
    });
  }

  void _sendReaction(ReactionKind kind) {
    setState(() {
      _myReaction = kind;
      _myReactionStamp++;
    });
    _reactions?.send(kind);
  }

  void _onGameStateChanged() {
    if (!mounted || _hasNavigated) return;
    final gp = context.read<GameProvider>();

    if (gp.isGameFinished) {
      _pollTimer?.cancel();
      _hasNavigated = true;
      Navigator.pushReplacementNamed(context, '/results');
    } else if (!gp.isRoundBreak) {
      // Host inició la siguiente ronda
      _pollTimer?.cancel();
      _hasNavigated = true;
      final roomCode = gp.roomCode;
      if (roomCode != null) {
        Navigator.pushReplacementNamed(context, '/game', arguments: roomCode);
      }
    }
  }

  /// Polling fallback: verifica el estado de la sala directamente en BD
  Future<void> _pollForNextRound() async {
    if (!mounted || _hasNavigated) return;
    final gp = context.read<GameProvider>();
    if (gp.isHost) return; // El host controla el flujo, no necesita polling

    final roomCode = gp.roomCode;
    if (roomCode == null) return;

    try {
      await gp.pollRoundBreakStatus(roomCode);
    } catch (_) {}

    // Detección de abandono del anfitrión: si tras un tiempo razonable la sala
    // sigue en 'playing' sin nueva ronda, mostramos al jugador una salida.
    if (!_hostAbandoned && mounted && !_hasNavigated && _enteredAt != null) {
      if (DateTime.now().difference(_enteredAt!) > _hostAbandonThreshold) {
        setState(() => _hostAbandoned = true);
      }
    }
  }

  /// Fuerza el fin de la partida localmente con los datos disponibles en BD
  /// (rondas completadas hasta ahora). Lo usa el non-host cuando detecta que
  /// el anfitrión parece haberse desconectado.
  Future<void> _endGameLocally() async {
    if (!mounted || _hasNavigated) return;
    final gp = context.read<GameProvider>();
    _pollTimer?.cancel();
    try {
      await gp.endGame();
    } catch (e) {
      debugPrint('❌ Error finalizando partida localmente: $e');
    }
  }

  /// Sale de la sala (host o non-host) con confirmación.
  Future<bool> _confirmAndLeaveRoom() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: const Icon(Icons.warning_amber_rounded,
            color: Colors.orange, size: 36),
        title: Text(
          l10n.translate('leaveGameQuestion'),
          textAlign: TextAlign.center,
        ),
        content: Text(
          l10n.translate('leaveGameWarning'),
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(l10n.translate('leave')),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(ctx, false),
            icon: const Icon(Icons.sports_esports_rounded, size: 20),
            label: Text(l10n.translate('stay')),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                  horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return false;
    final gp = context.read<GameProvider>();
    _pollTimer?.cancel();
    try {
      await gp.leaveRoom();
    } catch (_) {}
    return true;
  }

  Future<void> _loadStats() async {
    final gp = context.read<GameProvider>();
    final roomCode = gp.roomCode;
    final round = gp.currentRound;

    if (roomCode == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final stats = await gp.loadRoundStats(roomCode, round);
      final totals = await gp.loadCumulativeScores(roomCode, round);
      if (mounted) {
        setState(() {
          _roundWords = Map<String, List<String>>.from(stats['words'] as Map);
          _roundScores = Map<String, int>.from(stats['scores'] as Map);
          _totalScores = totals;
          _isLoading = false;
        });
        _animController.forward();
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _continueToNextRound() async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final gp = context.read<GameProvider>();
    try {
      await gp.continueToNextRound();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.translate('errorStartingNextRound')}: $e'),
              backgroundColor: AppColors.error),
        );
      }
    }
  }

  Future<void> _endGameEarly() async {
    final l10n = AppLocalizations.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.translate('endGameQuestion')),
        content: Text(l10n.translate('endGamePartialWarning')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.translate('cancel')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error, foregroundColor: Colors.white),
            child: Text(l10n.translate('finish')),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await context.read<GameProvider>().endGame();
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _gameProvider?.removeListener(_onGameStateChanged);
    _reactions?.dispose();
    _animController.dispose();
    super.dispose();
  }

  Color _placeColor(int place) {
    switch (place) {
      case 1: return Colors.amber;
      case 2: return Colors.grey.shade400;
      case 3: return Colors.brown.shade400;
      default: return Colors.blue.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final gp = context.watch<GameProvider>();
    final auth = context.watch<AuthProvider>();
    final isHost = gp.isHost;
    final currentRound = gp.currentRound;
    final players = gp.players;

    // Ordenar por puntuación ACUMULADA (marcador global), con la puntuación de
    // esta ronda como desempate.
    final sortedPlayers = List<Player>.from(players)
      ..sort((a, b) {
        final totalB = _totalScores[b.id] ?? 0;
        final totalA = _totalScores[a.id] ?? 0;
        if (totalB != totalA) return totalB.compareTo(totalA);
        final scoreB = _roundScores[b.id] ?? 0;
        final scoreA = _roundScores[a.id] ?? 0;
        return scoreB.compareTo(scoreA);
      });

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        final left = await _confirmAndLeaveRoom();
        if (left && mounted) navigator.pop();
      },
      child: Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradientFor(context)),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.15),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.pause_circle_filled, color: Colors.white, size: 48),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.translate('roundFinished').replaceAll('{round}', '$currentRound'),
                      style: const TextStyle(
                        color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isHost
                          ? l10n.translate('decideWhenContinue')
                          : l10n.translate('waitingForHost'),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8), fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              // Reacciones: el descanso entre rondas es el momento natural para
              // "hablar" con el rival, y es cuando el jugador tiene las manos
              // libres.
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Column(
                  children: [
                    SizedBox(
                      height: 40,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ReactionBubble(
                            reaction: _oppReaction,
                            stamp: _oppReactionStamp,
                          ),
                          ReactionBubble(
                            reaction: _myReaction,
                            stamp: _myReactionStamp,
                            alignRight: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    ReactionBar(onSend: _sendReaction),
                  ],
                ),
              ),

              // Título tabla
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    const Icon(Icons.leaderboard, color: Colors.white70, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      l10n.translate('roundScore').replaceAll('{round}', '$currentRound'),
                      style: const TextStyle(
                        color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              // Lista de jugadores con puntuaciones
              Expanded(
                child: _isLoading
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(color: Colors.white),
                            const SizedBox(height: 12),
                            Text(l10n.translate('calculatingScores'), style: const TextStyle(color: Colors.white70)),
                          ],
                        ),
                      )
                    : FadeTransition(
                        opacity: _fadeAnim,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: sortedPlayers.length,
                          itemBuilder: (ctx, index) {
                            final player = sortedPlayers[index];
                            final words = _roundWords[player.id] ?? [];
                            final score = _roundScores[player.id] ?? 0;
                            final total = _totalScores[player.id] ?? score;
                            final isMe = player.id == auth.playerId;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: isMe
                                      ? [AppColors.primary.withValues(alpha: 0.35), AppColors.primary.withValues(alpha: 0.15)]
                                      : [Colors.white.withValues(alpha: 0.15), Colors.white.withValues(alpha: 0.05)],
                                ),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isMe ? AppColors.primary : Colors.white.withValues(alpha: 0.25),
                                  width: isMe ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  // Posición
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: _placeColor(index + 1),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: _placeColor(index + 1).withValues(alpha: 0.4),
                                          blurRadius: 6,
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${index + 1}',
                                        style: const TextStyle(
                                          color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),

                                  // Avatar
                                  AvatarWidget(
                                    avatar: player.avatar, size: 46,
                                    showBorder: isMe,
                                    borderColor: AppColors.primary,
                                    borderWidth: 2,
                                  ),
                                  const SizedBox(width: 10),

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
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: isMe ? FontWeight.bold : FontWeight.w600,
                                                  fontSize: 15,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            if (isMe) ...[
                                              const SizedBox(width: 6),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: AppColors.primary,
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: Text(l10n.translate('you'),
                                                    style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                                              ),
                                            ],
                                            if (player.isHost) ...[
                                              const SizedBox(width: 4),
                                              const Icon(Icons.star, color: Colors.amber, size: 14),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Row(
                                          children: [
                                            Icon(Icons.article_outlined, color: Colors.white.withValues(alpha: 0.6), size: 13),
                                            const SizedBox(width: 4),
                                            Text(
                                              l10n.translate('wordsCount').replaceAll('{count}', '${words.length}'),
                                              style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Puntuación de esta ronda
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: _placeColor(index + 1),
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: [
                                        BoxShadow(
                                          color: _placeColor(index + 1).withValues(alpha: 0.4),
                                          blurRadius: 6, offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      children: [
                                        // Marcador GLOBAL acumulado
                                        Text(
                                          '$total',
                                          style: const TextStyle(
                                            color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20,
                                          ),
                                        ),
                                        Text(
                                          l10n.translate('totalPts'),
                                          style: TextStyle(
                                            color: Colors.white.withValues(alpha: 0.8), fontSize: 9,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        // Aportación de ESTA ronda
                                        Text(
                                          l10n.translate('thisRoundPts').replaceAll('{score}', '$score'),
                                          style: TextStyle(
                                            color: Colors.white.withValues(alpha: 0.85),
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
              ),

              // Botones de acción
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.25),
                  border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.15))),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isHost) ...[
                      // Información de ronda
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          currentRound < gp.totalRounds
                              ? l10n
                                  .translate('roundXofY')
                                  .replaceAll('{current}', '${currentRound + 1}')
                                  .replaceAll('{total}', '${gp.totalRounds}')
                              : l10n.translate('lastRoundCompleted'),
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13),
                        ),
                      ),

                      if (currentRound < gp.totalRounds)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _continueToNextRound,
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: Text(l10n.translate('startRoundX').replaceAll('{round}', '${currentRound + 1}')),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).brightness == Brightness.dark
                                  ? AppColors.primary
                                  : Colors.white,
                              foregroundColor: Theme.of(context).brightness == Brightness.dark
                                  ? Colors.white
                                  : AppColors.primary,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 4,
                              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),

                      const SizedBox(height: 8),

                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _endGameEarly,
                          icon: const Icon(Icons.stop_circle_outlined),
                          label: Text(l10n.translate('endGameButton')),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white.withValues(alpha: 0.85),
                            side: BorderSide(color: Colors.white.withValues(alpha: 0.4)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ] else if (_hostAbandoned) ...[
                      // No-host: el anfitrión parece desconectado
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.warning.withValues(alpha: 0.6)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 22),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    l10n.translate('hostDisconnected'),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15, fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _endGameLocally,
                                icon: const Icon(Icons.flag),
                                label: Text(l10n.translate('viewPartialResults')),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Theme.of(context).brightness == Brightness.dark
                                      ? AppColors.primary
                                      : Colors.white,
                                  foregroundColor: Theme.of(context).brightness == Brightness.dark
                                      ? Colors.white
                                      : AppColors.primary,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final navigator = Navigator.of(context);
                                  final left = await _confirmAndLeaveRoom();
                                  if (left && mounted) navigator.pop();
                                },
                                icon: const Icon(Icons.exit_to_app),
                                label: Text(l10n.translate('leaveGameButton')),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white.withValues(alpha: 0.9),
                                  side: BorderSide(color: Colors.white.withValues(alpha: 0.4)),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      // No-host: esperando
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 16, height: 16,
                              child: CircularProgressIndicator(
                                color: Colors.white.withValues(alpha: 0.7), strokeWidth: 2,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              l10n.translate('waitingForHost'),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 16, fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
