import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/game_provider.dart';
import '../providers/auth_provider.dart';
import '../l10n/app_localizations.dart';
import '../utils/constants.dart';
import '../utils/error_messages.dart';
import '../widgets/avatar_widget.dart';

class WaitingRoomScreen extends StatefulWidget {
  const WaitingRoomScreen({super.key});

  @override
  State<WaitingRoomScreen> createState() => _WaitingRoomScreenState();
}

class _WaitingRoomScreenState extends State<WaitingRoomScreen> {
  GameProvider? _gameProvider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _subscribeToGameStart();
      }
    });
  }

  Timer? _pollingTimer;

  void _subscribeToGameStart() {
    if (!mounted) return;
    
    _gameProvider = context.read<GameProvider>();
    
    // Escuchar cambios en el estado del juego
    _gameProvider?.addListener(_onGameStateChanged);
    
    // Verificar estado inicial
    _checkGameStatus();
    
    // Polling extremadamente agresivo para detectar inicio del juego (cada 100ms)
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted || _gameProvider == null) {
        timer.cancel();
        return;
      }
      _checkGameStatus();
    });
  }

  void _checkGameStatus() async {
    if (!mounted || _gameProvider == null) return;
    
    // Verificar directamente en la base de datos si hay una ronda activa
    try {
      final roomCode = _gameProvider!.currentRoom?.code;
      if (roomCode != null) {
        // Verificar estado de la sala
        final roomResponse = await Supabase.instance.client
            .from('game_rooms')
            .select('status')
            .eq('code', roomCode)
            .maybeSingle();
        
        if (roomResponse != null && roomResponse['status'] == 'playing') {
          // Verificar si hay una ronda activa (con retry rápido)
          Map<String, dynamic>? roundResponse;
          for (int i = 0; i < 3; i++) {
            try {
              final response = await Supabase.instance.client
                  .from('game_rounds')
                  .select()
                  .eq('room_code', roomCode)
                  .order('round_number', ascending: false)
                  .limit(1)
                  .maybeSingle();
              
              if (response != null && response['board'] != null) {
                roundResponse = response;
                break;
              }
            } catch (e) {
              debugPrint('Error cargando ronda en intento ${i + 1}: $e');
            }
            
            if (roundResponse == null && i < 2) {
              await Future.delayed(const Duration(milliseconds: 100));
            }
          }
          
          if (roundResponse != null && roundResponse['board'] != null) {
            // Hay una ronda activa con tablero, navegar inmediatamente
            _pollingTimer?.cancel();
            
            // Forzar que el GameProvider cargue la ronda inmediatamente si no está cargada
            final roomCode = _gameProvider!.currentRoom?.code;
            if (roomCode != null && 
                (_gameProvider!.currentBoard == null || _gameProvider!.currentBoard!.isEmpty)) {
              // Cargar la ronda directamente usando el método público
              _gameProvider!.loadCurrentRoundForClient(roomCode);
            }
            
            // Navegar inmediatamente (la ronda se cargará en background)
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                Navigator.pushReplacementNamed(context, '/game');
              }
            });
            return;
          }
        }
      }
    } catch (e) {
      debugPrint('Error verificando estado del juego: $e');
    }
    
    // Si el juego ya está activo, navegar inmediatamente
    if (_gameProvider!.isGameActive && 
        _gameProvider!.currentBoard != null &&
        _gameProvider!.currentBoard!.isNotEmpty) {
      _pollingTimer?.cancel();
      Navigator.pushReplacementNamed(context, '/game');
    }
  }

  void _onGameStateChanged() {
    if (!mounted || _gameProvider == null) return;
    
    // Si el juego ha comenzado y hay tablero, navegar a la pantalla de juego
    if (_gameProvider!.isGameActive && 
        _gameProvider!.currentBoard != null && 
        _gameProvider!.currentBoard!.isNotEmpty) {
      _pollingTimer?.cancel();
      // Usar addPostFrameCallback para asegurar que el estado esté actualizado
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && 
            _gameProvider != null &&
            _gameProvider!.isGameActive && 
            _gameProvider!.currentBoard != null &&
            _gameProvider!.currentBoard!.isNotEmpty) {
          Navigator.pushReplacementNamed(context, '/game');
        }
      });
    }
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _gameProvider?.removeListener(_onGameStateChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.watch<GameProvider>();
    final authProvider = context.watch<AuthProvider>();
    
    final isHost = gameProvider.currentRoom?.hostId == authProvider.playerId;
    
    debugPrint('WaitingRoom - isHost: $isHost, hostId: ${gameProvider.currentRoom?.hostId}, playerId: ${authProvider.playerId}');
    debugPrint('WaitingRoom - players: ${gameProvider.players.length}');

    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.waitingRoomTitle),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary,
              AppColors.secondary,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                // Código de sala
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Código de Sala',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.white70,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        gameProvider.currentRoom?.code ?? '',
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 4,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                
                // Lista de jugadores
                Text(
                  'Jugadores (${gameProvider.players.length})',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                      ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemCount: gameProvider.players.length,
                    itemBuilder: (context, index) {
                      final player = gameProvider.players[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AvatarWidget(
                              avatar: player.avatar,
                              size: 50,
                              showBorder: true,
                              borderColor: Colors.white,
                              borderWidth: 2,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                player.name,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (player.isHost)
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.accent,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'HOST',
                                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                
                // Botón de iniciar (solo para host)
                if (isHost)
                  Column(
                    children: [
                      if (gameProvider.players.length < 2)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.orange, width: 2),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.info_outline, color: Colors.orange),
                              const SizedBox(width: 8),
                              Text(
                                'Esperando más jugadores... (mínimo 2)',
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.success, width: 2),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.check_circle, color: AppColors.success),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      '${gameProvider.players.length} jugadores listos',
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                      textAlign: TextAlign.center,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Puedes iniciar ahora o esperar más jugadores',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.white70,
                                    ),
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 16),
                      if (gameProvider.players.length >= 2)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () async {
                        if (!mounted) return;
                        
                        try {
                          // Mostrar indicador de carga
                          if (!mounted) return;
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) => const Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                          
                          await gameProvider.startGame();
                          
                          // Verificar que el tablero esté listo antes de navegar
                          int attempts = 0;
                          while (attempts < 10 && 
                                 (gameProvider.currentBoard == null || 
                                  gameProvider.currentBoard!.isEmpty)) {
                            await Future.delayed(const Duration(milliseconds: 200));
                            attempts++;
                          }
                          
                          if (mounted) {
                            // Cerrar diálogo de carga usando rootNavigator
                            Navigator.of(context, rootNavigator: true).pop();
                            
                            // Verificar una vez más que todo esté listo
                            if (mounted && 
                                gameProvider.isGameActive && 
                                gameProvider.currentBoard != null &&
                                gameProvider.currentBoard!.isNotEmpty) {
                              Navigator.pushReplacementNamed(context, '/game');
                            } else if (mounted) {
                              // Si aún no está listo, mostrar error
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(ErrorMessages.boardNotReady),
                                  backgroundColor: AppColors.error,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          }
                        } catch (e) {
                          if (mounted) {
                            // Cerrar diálogo si hay error
                            Navigator.of(context, rootNavigator: true).pop();
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(ErrorMessages.getFriendlyMessage(e)),
                                  backgroundColor: AppColors.error,
                                  behavior: SnackBarBehavior.floating,
                                  duration: const Duration(seconds: 4),
                                ),
                              );
                            }
                          }
                        }
                      },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.success,
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Iniciar Partida',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Flexible(
                          child: Text(
                            'Esperando a que el host inicie...',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: Colors.white,
                                ),
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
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

