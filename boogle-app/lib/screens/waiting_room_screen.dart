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
import '../utils/constants.dart';

class WaitingRoomScreen extends StatefulWidget {
  const WaitingRoomScreen({super.key});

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
      _showError('No hay sala activa');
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
        _showError('Error al validar sala: $e');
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
        _showError('Error al cargar la partida');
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
    
    final gameProvider = context.read<GameProvider>();
    final authProvider = context.read<AuthProvider>();

    // Verificar que es el host
    if (gameProvider.currentRoom?.hostId != authProvider.playerId) {
      _showError('Solo el anfitrión puede iniciar la partida');
      return;
    }

    // Verificar que hay al menos 2 jugadores
    if (gameProvider.players.length < 2) {
      _showError('Se necesitan al menos 2 jugadores');
      return;
    }

    try {
      await gameProvider.startMultiplayerGame();
      // La navegación se maneja automáticamente por Realtime
    } catch (e) {
      if (mounted) {
        _showError('Error al iniciar partida: $e');
      }
    }
  }

  void _showExpiredDialog() {
    if (!mounted) return;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 32),
            SizedBox(width: 12),
            Text('Sala Expirada'),
          ],
        ),
        content: const Text(
          'Esta sala ha expirado por inactividad (más de 24 horas). Por favor, crea una nueva sala.',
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
            child: const Text('Entendido'),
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
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: const Icon(Icons.warning_amber_rounded,
            color: Colors.orange, size: 36),
        title: const Text(
          '¿Salir de la sala?',
          textAlign: TextAlign.center,
        ),
        content: const Text(
          'Si sales ahora, serás eliminado de la partida.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Salir'),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context, false),
            icon: const Icon(Icons.sports_esports_rounded, size: 20),
            label: const Text('Quedarse'),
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

  @override
  Widget build(BuildContext context) {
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
          title: const Text('Sala de Espera'),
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
                    // Header con código de sala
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
                          const Text(
                            'Código de Sala',
                            style: TextStyle(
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
                            'Tablero: ${room.boardSize}x${room.boardSize}',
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
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                color: Colors.orange,
                                strokeWidth: 2,
                              ),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Reconectando...',
                              style: TextStyle(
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
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Jugadores',
                                style: TextStyle(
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

                          if (isHost)
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: players.length >= 2 ? _startGame : null,
                                icon: const Icon(Icons.play_arrow_rounded, size: 24),
                                label: Text(
                                  players.length < 2
                                      ? 'Esperando jugadores...'
                                      : 'Iniciar Partida (${players.length})',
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
                                    'Esperando al anfitrión...',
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

                    // Lista de jugadores (debajo del botón)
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