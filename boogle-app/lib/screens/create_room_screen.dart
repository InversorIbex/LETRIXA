// screens/create_room_screen.dart - VERSIÓN CORREGIDA CON withValues
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/game_provider.dart';
import '../providers/auth_provider.dart';
import '../services/room_cleanup_service.dart';
import '../services/game_limit_service.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import '../utils/error_messages.dart';

class CreateRoomScreen extends StatefulWidget {
  const CreateRoomScreen({super.key});

  @override
  State<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends State<CreateRoomScreen> {
  int _selectedBoardSize = 4;
  String? _roomCode;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // 🆕 Limpiar salas antiguas al entrar
    RoomCleanupService.cleanupOldRooms();
  }

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.watch<GameProvider>();
    

    if (_roomCode == null && !_isLoading) {
      return _buildBoardSizeSelection();
    }

    return _buildRoomCodeDisplay(gameProvider);
  }

  // 🎨 PANTALLA DE SELECCIÓN DE TAMAÑO
  Widget _buildBoardSizeSelection() {
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('createRoom')),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                
                Text(
                  l10n.translate('chooseBoardSize'),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        shadows: AppColors.textNeonShadow,
                      ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 32),
                
                _buildBoardSizeOption(4, '4x4', l10n.translate('oneMinute'), l10n),
                const SizedBox(height: 16),
                _buildBoardSizeOption(5, '5x5', l10n.translate('oneHalfMinutes'), l10n),
                const SizedBox(height: 16),
                _buildBoardSizeOption(6, '6x6', l10n.translate('twoMinutes'), l10n),
                
                const Spacer(),
                
                // 🆕 Información sobre expiración
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        color: Colors.white.withValues(alpha: 0.8),
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.translate('roomExpires24h'),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),

                // Contador de partidas para usuarios FREE
                Consumer<AuthProvider>(
                  builder: (context, auth, _) {
                    if (auth.isPremium || auth.playerId == null) {
                      return const SizedBox.shrink();
                    }
                    return FutureBuilder<Map<String, int>>(
                      future: GameLimitService.getTodayStatus(
                          auth.playerId!, false),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const SizedBox.shrink();
                        final used = snapshot.data!['used']!;
                        final remaining = snapshot.data!['remaining']!;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'Partidas hoy: $used/${GameLimitService.freeLimit}',
                            style: TextStyle(
                              color: remaining <= 2
                                  ? Colors.orange
                                  : Colors.white70,
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        );
                      },
                    );
                  },
                ),

                ElevatedButton(
                  onPressed: _createRoom,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 8,
                    shadowColor: AppColors.primary.withValues(alpha: 0.5),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          l10n.translate('createRoom'),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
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

  // 🎨 PANTALLA DE CÓDIGO DE SALA
  Widget _buildRoomCodeDisplay(GameProvider gameProvider) {
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('roomCode')),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Cancelar sala si vuelve atrás
            _cancelRoom();
          },
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                
                Text(
                  l10n.translate('shareThisCode'),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        shadows: AppColors.textNeonShadow,
                      ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 32),
                
                // QR Code
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: _roomCode != null
                        ? QrImageView(
                            data: _roomCode!,
                            size: 220,
                            backgroundColor: Colors.white,
                          )
                        : const SizedBox(
                            height: 220,
                            width: 220,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Código
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.primary,
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          _roomCode ?? '------',
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 8,
                            color: AppColors.primary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy, color: AppColors.primary),
                        onPressed: _copyCode,
                        tooltip: l10n.translate('copyCode'),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Jugadores en sala
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.2),
                        Colors.white.withValues(alpha: 0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.people,
                            color: Colors.white,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            l10n.translate('playersInRoom'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${gameProvider.players.length}',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Botón compartir
                OutlinedButton.icon(
                  onPressed: _shareCode,
                  icon: const Icon(Icons.share),
                  label: Text(l10n.translate('shareCode')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white, width: 2),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Botón ir a sala de espera
                if (gameProvider.players.length >= 2)
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, '/waiting_room');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 8,
                    ),
                    child: Text(
                      l10n.translate('goToWaitingRoom'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.orange,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.info_outline, color: Colors.orange),
                        const SizedBox(width: 8),
                        Text(
                          l10n.translate('waitingForPlayers'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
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

  Widget _buildBoardSizeOption(int size, String label, String time, AppLocalizations l10n) {
    final isSelected = _selectedBoardSize == size;
    
    return InkWell(
      onTap: () => setState(() => _selectedBoardSize = size),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.accent : Colors.white.withValues(alpha: 0.5),
            width: isSelected ? 3 : 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.accent.withAlpha(102),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppColors.accent
                      : Colors.white.withAlpha(179),
                  width: 2,
                ),
                color: isSelected ? AppColors.accent : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check,
                      size: 16,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? AppColors.primary : Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    time,
                    style: TextStyle(
                      fontSize: 16,
                      color: isSelected
                          ? AppColors.textSecondary
                          : Colors.white.withAlpha(204),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.arrow_forward_ios,
                color: AppColors.accent,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _createRoom() async {
    setState(() => _isLoading = true);

    try {
      final gameProvider = context.read<GameProvider>();
      final authProvider = context.read<AuthProvider>();

      // 🔧 Obtener idioma con fallback
      final userLanguage =
          authProvider.language ?? authProvider.getLanguageOrDetect();

      final code = await gameProvider.createRoom(
        authProvider.playerName!,
        authProvider.avatar!,
        _selectedBoardSize,
        authProvider.playerId!,
        language: userLanguage,
        isPremium: authProvider.isPremium,
      );

      setState(() {
        _roomCode = code;
        _isLoading = false;
      });
    } on GameLimitExceededException {
      setState(() => _isLoading = false);
      if (mounted) _showLimitDialog();
    } catch (e) {
      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ErrorMessages.getFriendlyMessage(e)),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _showLimitDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Límite diario alcanzado'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_clock, size: 64, color: Colors.orange),
            const SizedBox(height: 16),
            const Text(
              'Los usuarios gratuitos pueden crear '
              '${GameLimitService.freeLimit} partidas multijugador por día.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Mañana se restablece tu límite, o activa PREMIUM para partidas ilimitadas.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Mañana'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushNamed(context, '/premium');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary,
              foregroundColor: AppColors.background,
            ),
            child: const Text('Ver PREMIUM'),
          ),
        ],
      ),
    );
  }

  void _copyCode() {
    final l10n = AppLocalizations.of(context);
    
    if (_roomCode != null) {
      Clipboard.setData(ClipboardData(text: _roomCode!));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.translate('codeCopied')),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _shareCode() {
    final l10n = AppLocalizations.of(context);
    
    if (_roomCode != null) {
      Share.share(
        l10n.translate('joinMyGame').replaceAll('{code}', _roomCode!),
        subject: l10n.translate('letrixaInvitation'),
      );
    }
  }

  Future<void> _cancelRoom() async {
    if (_roomCode == null) {
      Navigator.pop(context);
      return;
    }
    
    final l10n = AppLocalizations.of(context);
    final gameProvider = context.read<GameProvider>();
    
    // Si hay otros jugadores en la sala, pedir confirmación
    if (gameProvider.players.length > 1) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange.shade600),
              const SizedBox(width: 12),
              Text(l10n.translate('cancelRoom')),
            ],
          ),
          content: Text(
            l10n.translate('cancelRoomWarning'),
            style: const TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.translate('stayInRoom')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: Text(l10n.translate('cancelRoomConfirm')),
            ),
          ],
        ),
      );
      
      if (confirm != true) return;
    }
    
    // Proceder a cancelar
    try {
      // 1. Salir de la sala
      await gameProvider.leaveRoom();
      
      // 2. Eliminar la sala si somos el host
      if (gameProvider.isHost) {
        await gameProvider.deleteRoom(_roomCode!);
      }
      
      // 3. Limpiar estado
      if (mounted) {
        setState(() => _roomCode = null);
      }
      
      // 4. Mostrar confirmación
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.translate('roomCancelled')),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
        
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('Error al cancelar sala: $e');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.translate('errorCancellingRoom')),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
        
        // Intentar salir de todas formas
        Navigator.pop(context);
      }
    }
  }
}