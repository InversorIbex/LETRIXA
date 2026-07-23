// screens/waiting_room_screen.dart - VERSIÓN CORREGIDA
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/game_provider.dart';
import '../providers/auth_provider.dart';
import '../services/reconnection_service.dart';
import '../services/room_cleanup_service.dart';
import '../widgets/animated_player_card.dart';
import '../widgets/avatar_widget.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';

class WaitingRoomScreen extends StatefulWidget {
  const WaitingRoomScreen({
    super.key,
    this.oneVsOne = false,
    this.opponentName,
  });

  /// Presentación 1v1 con un amigo: oculta el código de sala y el QR y muestra
  /// una cabecera VS "Tú vs {amigo} — esperando a que acepte…". La fontanería
  /// (Realtime, arranque de ronda, navegación al juego) es la misma que en el
  /// modo salas normal; solo cambia lo que se ve.
  final bool oneVsOne;

  /// Nombre del amigo invitado, para la cabecera VS mientras aún no se ha unido.
  final String? opponentName;

  @override
  State<WaitingRoomScreen> createState() => _WaitingRoomScreenState();
}

class _WaitingRoomScreenState extends State<WaitingRoomScreen> {
  bool _isReconnecting = false;
  bool _hasNavigated = false;
  RealtimeChannel? _roomChannel;
  RealtimeChannel? _roundChannel;
  GameProvider? _gameProvider;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _gameProvider = context.read<GameProvider>();
      _gameProvider!.addListener(_onGameProviderChanged);
      _initializeRoom();
    });
  }

  void _onGameProviderChanged() {
    if (_gameProvider?.isGameActive == true && !_hasNavigated && mounted) {
      _hasNavigated = true;
      _navigateToGame();
    }
  }

  Future<void> _initializeRoom() async {
    if (!mounted) return;
    
    final gameProvider = context.read<GameProvider>();
    final roomCode = gameProvider.currentRoom?.code;

    if (roomCode == null) {
      _showError(AppLocalizations.of(context).translate('noActiveRoom'));
      Navigator.pop(context);
      return;
    }

    // Validar que la sala no haya expirado
    await _validateRoom(roomCode);

    // Configurar reconexión
    ReconnectionService.addReconnectionCallback(_reconnectToRoom);

    // Verificar si ya hay una ronda activa
    await _checkForActiveRound();

    // Configurar canales Realtime
    _setupRealtimeChannels();

    // Fallback de polling: comprueba cada 2 s si la partida ya arrancó
    // (cubre casos donde el evento Realtime llega tarde o se pierde)
    _pollTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      _checkForActiveRound();
    });
  }

  Future<void> _validateRoom(String roomCode) async {
    try {
      await RoomCleanupService.validateRoom(roomCode);
    } catch (e) {
      if (!mounted) return;
      
      if (e.toString().contains('expirado')) {
        _showExpiredDialog();
      } else {
        _showError('${AppLocalizations.of(context).translate('errorValidatingRoom')}: $e');
        Navigator.pop(context);
      }
    }
  }

  void _setupRealtimeChannels() {
    if (!mounted) return;
    
    final gameProvider = context.read<GameProvider>();
    final roomCode = gameProvider.currentRoom?.code;

    if (roomCode == null) return;

    final supabase = Supabase.instance.client;

    // Canal para cambios en la sala (status='playing')
    _roomChannel = supabase
        .channel('room:$roomCode')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'game_rooms',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'code',
            value: roomCode,
          ),
          callback: (payload) {
            if (!mounted) return;
            
            final status = payload.newRecord['status'] as String?;
            if (status == 'playing') {
              debugPrint('🎮 Partida iniciada - navegando al juego');
              _navigateToGame();
            }
          },
        )
        .subscribe();

    // Canal para detección de nueva ronda
    _roundChannel = supabase
        .channel('round:$roomCode')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'game_rounds',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'room_code',
            value: roomCode,
          ),
          callback: (payload) {
            if (!mounted) return;
            
            debugPrint('🎯 Nueva ronda detectada');
            _navigateToGame();
          },
        )
        .subscribe();

    debugPrint('✅ Canales Realtime configurados para sala $roomCode');
  }

  Future<void> _checkForActiveRound() async {
    if (!mounted) return;
    
    final gameProvider = context.read<GameProvider>();
    final roomCode = gameProvider.currentRoom?.code;

    if (roomCode == null) return;

    try {
      final supabase = Supabase.instance.client;
      final response = await supabase
          .from('game_rounds')
          .select('id, board, round_number')
          .eq('room_code', roomCode)
          .order('round_number', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response != null && mounted) {
        debugPrint('🎮 Ronda activa encontrada - navegando al juego');
        _navigateToGame();
      }
    } catch (e) {
      debugPrint('❌ Error verificando ronda activa: $e');
    }
  }

  Future<void> _navigateToGame() async {
    if (!mounted) return;

    final gameProvider = context.read<GameProvider>();
    final roomCode = gameProvider.currentRoom?.code;

    if (roomCode == null) return;

    try {
      // Navegar a la pantalla de juego
      // El tablero se cargará en la pantalla de juego
      Navigator.pushReplacementNamed(
        context,
        '/game',
        arguments: roomCode,
      );
    } catch (e) {
      debugPrint('❌ Error navegando al juego: $e');
      if (mounted) {
        _showError(AppLocalizations.of(context).translate('errorLoadingGame'));
      }
    }
  }

  Future<void> _reconnectToRoom() async {
    if (!mounted) return;

    setState(() => _isReconnecting = true);

    try {
      // Reiniciar canales Realtime
      await _roomChannel?.unsubscribe();
      await _roundChannel?.unsubscribe();

      _setupRealtimeChannels();

      // Verificar si hay ronda activa
      await _checkForActiveRound();

      if (mounted) {
        setState(() => _isReconnecting = false);
      }
    } catch (e) {
      debugPrint('❌ Error en reconexión: $e');
      if (mounted) {
        setState(() => _isReconnecting = false);
      }
    }
  }

  Future<void> _startGame() async {
    if (!mounted) return;

    final l10n = AppLocalizations.of(context);
    final gameProvider = context.read<GameProvider>();
    final authProvider = context.read<AuthProvider>();

    // Verificar que es el host
    if (gameProvider.currentRoom?.hostId != authProvider.playerId) {
      _showError(l10n.translate('onlyHostCanStart'));
      return;
    }

    // Verificar que hay al menos 2 jugadores
    if (gameProvider.players.length < 2) {
      _showError(l10n.translate('needTwoPlayers'));
      return;
    }

    try {
      await gameProvider.startMultiplayerGame();
      // La navegación se maneja automáticamente por Realtime
    } catch (e) {
      if (mounted) {
        _showError('${l10n.translate('errorStartingGame')}: $e');
      }
    }
  }

  void _showExpiredDialog() {
    if (!mounted) return;

    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 32),
            const SizedBox(width: 12),
            Text(l10n.translate('roomExpiredTitle')),
          ],
        ),
        content: Text(
          l10n.translate('roomExpiredBody'),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Cerrar diálogo
              Navigator.pop(context); // Volver al menú
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.translate('understood')),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<bool> _showExitDialog() async {
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: const Icon(Icons.warning_amber_rounded,
            color: Colors.orange, size: 36),
        title: Text(
          l10n.translate('leaveRoomQuestion'),
          textAlign: TextAlign.center,
        ),
        content: Text(
          l10n.translate('leaveRoomWarning'),
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(l10n.translate('leave')),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context, false),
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

    return result ?? false;
  }

  @override
  void dispose() {
    _gameProvider?.removeListener(_onGameProviderChanged);
    _roomChannel?.unsubscribe();
    _roundChannel?.unsubscribe();
    _pollTimer?.cancel();
    ReconnectionService.removeReconnectionCallback(_reconnectToRoom);
    super.dispose();
  }

  /// Cabecera VS del modo 1v1: yo a la izquierda, el rival a la derecha. Si el
  /// amigo aún no se ha unido, su lado aparece en espera ("esperando…").
  Widget _buildVsHeader(
    AppLocalizations l10n,
    List<dynamic> players,
    AuthProvider authProvider,
  ) {
    final myId = authProvider.playerId;
    final me = players.firstWhere(
      (p) => p.id == myId,
      orElse: () => null,
    );
    final opponent = players.firstWhere(
      (p) => p.id != myId,
      orElse: () => null,
    );

    final myAvatar = (me?.avatar as String?) ??
        authProvider.avatar ??
        'assets/images/avatars/Avatar_1.webp';
    final myName =
        (me?.name as String?) ?? authProvider.playerName ?? l10n.translate('you');

    final opponentJoined = opponent != null;
    final oppAvatar = opponentJoined ? opponent.avatar as String : null;
    final oppName = opponentJoined
        ? opponent.name as String
        : (widget.opponentName ?? '—');

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _vsSide(myAvatar, myName, waiting: false)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  'VS',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),
              Expanded(
                child: _vsSide(oppAvatar, oppName, waiting: !opponentJoined),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (!opponentJoined)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    color: Colors.white.withValues(alpha: 0.85),
                    strokeWidth: 2,
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    l10n.translate('waitingForPlayers'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _vsSide(String? avatar, String name, {required bool waiting}) {
    return Column(
      children: [
        Opacity(
          opacity: waiting ? 0.5 : 1,
          child: avatar != null
              ? AvatarWidget(
                  avatar: avatar,
                  size: 68,
                  showBorder: true,
                  borderColor: Colors.white.withValues(alpha: 0.6),
                  borderWidth: 2,
                )
              : Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.15),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.4),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.person_outline_rounded,
                    color: Colors.white.withValues(alpha: 0.7),
                    size: 34,
                  ),
                ),
        ),
        const SizedBox(height: 8),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        final shouldExit = await _showExitDialog();
        if (shouldExit && mounted) {
          nav.pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.primary,
        appBar: AppBar(
          title: Text(l10n.translate(
              widget.oneVsOne ? 'friendsPlayNow' : 'waitingRoomTitle')),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              final nav = Navigator.of(context);
              final shouldExit = await _showExitDialog();
              if (shouldExit && mounted) {
                nav.pop();
              }
            },
          ),
        ),
        body: Container(
          decoration: BoxDecoration(
          gradient: AppColors.primaryGradientFor(context),
          ),
          child: Consumer<GameProvider>(
            builder: (context, gameProvider, _) {
              final room = gameProvider.currentRoom;
              final players = gameProvider.players;
              final authProvider = context.read<AuthProvider>();
              final isHost = room?.hostId == authProvider.playerId;

              if (room == null) {
                return const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                );
              }

              return SafeArea(
                child: Column(
                  children: [
                    // Cabecera: VS 1v1 con un amigo, o el código de sala normal.
                    if (widget.oneVsOne)
                      _buildVsHeader(l10n, players, authProvider)
                    else
                      Container(
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              l10n.translate('roomCode'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              room.code,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 8,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.translate('boardSizeLabel').replaceAll('{size}', '${room.boardSize}'),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Indicador de reconexión
                    if (_isReconnecting)
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.orange.withValues(alpha: 0.5),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                color: Colors.orange,
                                strokeWidth: 2,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              l10n.translate('reconnecting'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 16),

                    // Botón ALL-IN-ONE: jugadores + acción
                    // Subimos el botón aquí (antes estaba al fondo y muchos
                    // hosts se quedaban esperando creyendo que la app no
                    // respondía). Ahora siempre es lo primero después del
                    // código de la sala.
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          if (!widget.oneVsOne) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  l10n.translate('playersTitle'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.blue.shade400,
                                        Colors.purple.shade500,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.blue.withValues(alpha: 0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    '${players.length}/${gameProvider.currentRoom?.maxPlayers ?? 4}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                          ],

                          if (isHost)
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: players.length >= 2 ? _startGame : null,
                                icon: const Icon(Icons.play_arrow_rounded, size: 24),
                                label: Text(
                                  players.length < 2
                                      ? l10n.translate('waitingForPlayers')
                                      : l10n.translate('startGameCount').replaceAll('{count}', '${players.length}'),
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Theme.of(context).brightness == Brightness.dark
                                      ? AppColors.primary
                                      : Colors.white,
                                  foregroundColor: Theme.of(context).brightness == Brightness.dark
                                      ? Colors.white
                                      : AppColors.primary,
                                  disabledBackgroundColor:
                                      Colors.white.withValues(alpha: 0.25),
                                  disabledForegroundColor: Colors.white.withValues(alpha: 0.7),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 6,
                                ),
                              ),
                            )
                          else
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.3),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 14, height: 14,
                                    child: CircularProgressIndicator(
                                      color: Colors.white.withValues(alpha: 0.8),
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    l10n.translate('waitingForHost'),
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.95),
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Lista de jugadores (debajo del botón). En 1v1 la cabecera
                    // VS ya muestra a los dos, así que aquí solo dejamos espacio.
                    if (widget.oneVsOne)
                      const Spacer()
                    else
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          itemCount: players.length,
                          itemBuilder: (context, index) {
                            final player = players[index];
                            return AnimatedPlayerCard(
                              player: player,
                              isCurrentPlayer: player.id == authProvider.playerId,
                            );
                          },
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}