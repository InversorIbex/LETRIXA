// screens/join_room_screen.dart - VERSIÓN CORREGIDA
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../providers/game_provider.dart';
import '../providers/auth_provider.dart';
import '../services/room_cleanup_service.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import '../utils/error_messages.dart';

class JoinRoomScreen extends StatefulWidget {
  /// Código de sala prerrellenado (llega desde un enlace /join/<código>).
  final String? initialCode;

  const JoinRoomScreen({super.key, this.initialCode});

  @override
  State<JoinRoomScreen> createState() => _JoinRoomScreenState();
}

class _JoinRoomScreenState extends State<JoinRoomScreen> {
  final TextEditingController _codeController = TextEditingController();
  MobileScannerController? _scannerController;
  bool _isScanning = false;
  bool _isJoining = false;

  @override
  void initState() {
    super.initState();
    final code = widget.initialCode;
    if (code != null && code.isNotEmpty) {
      _codeController.text = code.toUpperCase();
    }
    // 🆕 Limpiar salas antiguas al entrar
    RoomCleanupService.cleanupOldRooms();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        title: Text(l10n.translate('joinRoom')),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradientFor(context),
        ),
        child: _isScanning ? _buildScanner() : _buildCodeInput(),
      ),
    );
  }

 Widget _buildCodeInput() {
  final l10n = AppLocalizations.of(context);
  return SafeArea(
    child: SingleChildScrollView( // 🔧 AÑADIDO SingleChildScrollView
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 20), // 🔧 Espaciado superior
          
          // 🎨 Icono grande
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.login,
              size: 64,
              color: Colors.white,
            ),
          ),
          
          const SizedBox(height: 32),
          
          Text(
            l10n.translate('enterCode'),
            style: const TextStyle(
              fontSize: 26,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 8),

          Text(
            l10n.translate('askCodeFromHost'),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 40),
          
          // Campo de código
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: TextField(
              controller: _codeController,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 36,
                letterSpacing: 8,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
              decoration: InputDecoration(
                hintText: 'ABC123',
                hintStyle: TextStyle(
                  color: AppColors.textSecondary.withValues(alpha: 0.3),
                  letterSpacing: 8,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                suffixIcon: _codeController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: AppColors.textSecondary),
                        onPressed: () {
                          _codeController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                counterText: '', // 🔧 OCULTAR contador de caracteres
              ),
              maxLength: 6,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9]')),
              ],
              onChanged: (value) => setState(() {}),
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Botón unirse
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _codeController.text.length == 6 && !_isJoining
                  ? _joinRoom
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
                disabledBackgroundColor: Colors.white.withValues(alpha: 0.3),
                disabledForegroundColor: Colors.white.withValues(alpha: 0.5),
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 8,
                shadowColor: AppColors.primary.withValues(alpha: 0.5),
              ),
              child: _isJoining
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      l10n.translate('join'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Divisor
          Row(
            children: [
              Expanded(
                child: Divider(color: Colors.white.withValues(alpha: 0.3), thickness: 1),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  l10n.translate('or'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              Expanded(
                child: Divider(color: Colors.white.withValues(alpha: 0.3), thickness: 1),
              ),
            ],
          ),
          
          const SizedBox(height: 32),
          
          // Botón escanear QR
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() => _isScanning = true);
              },
              icon: const Icon(Icons.qr_code_scanner, size: 24),
              label: Text(
                l10n.translate('scanQR'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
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
          
          const SizedBox(height: 24),
          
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
                  Icons.info_outline,
                  color: Colors.white.withValues(alpha: 0.8),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.translate('codesExpire'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 40), //  Espaciado inferior
        ],
      ),
    ),
  );
}

  Widget _buildScanner() {
    final l10n = AppLocalizations.of(context);
    // Un solo controller por sesión de escaneo: crearlo en cada build
    // dejaba sesiones de cámara colgando (mobile_scanner 7 es estricto con
    // el ciclo de vida del controller).
    final controller = _scannerController ??= MobileScannerController();

    return Stack(
      children: [
        MobileScanner(
          controller: controller,
          onDetect: (capture) {
            final List<Barcode> barcodes = capture.barcodes;
            for (final barcode in barcodes) {
              if (barcode.rawValue != null) {
                final code = barcode.rawValue!.toUpperCase();
                _codeController.text = code;
                setState(() => _isScanning = false);
                _scannerController?.dispose();
                _scannerController = null;
                _joinRoom();
                break;
              }
            }
          },
        ),
        
        // Overlay con guía
        Column(
          children: [
            Expanded(
              child: Container(
                color: Colors.black.withValues(alpha: 0.5),
                child: Center(
                  child: Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.white,
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),
            
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              color: AppColors.primary,
              child: Column(
                children: [
                  Text(
                    l10n.translate('scanQRHint'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() => _isScanning = false);
                        _scannerController?.dispose();
                        _scannerController = null;
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        l10n.translate('cancel'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // 🔧 MÉTODO CORREGIDO - Sin errores de BuildContext
  Future<void> _joinRoom() async {
    final l10n = AppLocalizations.of(context);
    final code = _codeController.text.toUpperCase().trim();

    if (code.isEmpty || code.length != 6) {
      _showError(l10n.translate('codeMustBe6'));
      return;
    }

    setState(() => _isJoining = true);

    try {
      // 🆕 Validar sala antes de unirse
      final room = await RoomCleanupService.validateRoom(code);

      // 🔧 CORRECCIÓN: Capturar providers ANTES de await
      if (!mounted) return;
      final gameProvider = context.read<GameProvider>();
      final authProvider = context.read<AuthProvider>();

      // Aviso si la sala usa un idioma distinto al del jugador. Las
      // partidas multijugador se juegan SIEMPRE en el idioma del
      // anfitrión (es lo que valida el diccionario), así que pedimos
      // confirmación para que el jugador no se sorprenda.
      // BD guarda 'en_US'/'pt_BR' con guión bajo y enum.name devuelve
      // 'enUS'/'ptBR' — normalizamos ambos para comparar.
      final roomLang = (room?['language'] as String?) ?? '';
      final myLang = authProvider.language?.name ?? '';
      final roomLangNorm = roomLang.toLowerCase().replaceAll('_', '');
      final myLangNorm   = myLang.toLowerCase();
      if (roomLangNorm.isNotEmpty &&
          myLangNorm.isNotEmpty &&
          roomLangNorm != myLangNorm) {
        final accept = await _confirmDifferentLanguage(roomLang, myLang);
        if (!accept) {
          if (mounted) setState(() => _isJoining = false);
          return;
        }
        if (!mounted) return;
      }

      // Ahora sí podemos hacer operaciones async
      await gameProvider.joinRoom(
        code,
        authProvider.playerName!,
        authProvider.avatar!,
        authProvider.playerId!
      );

      // 🔧 CORRECCIÓN: Verificar mounted antes de usar context
      if (!mounted) return;

      Navigator.pushReplacementNamed(context, '/waiting_room');

    } catch (e) {
      // 🔧 CORRECCIÓN: Verificar mounted antes de setState
      if (!mounted) return;
      
      setState(() => _isJoining = false);
      
      String errorMessage = ErrorMessages.getFriendlyMessage(e);

      // Mensajes personalizados para errores específicos
      if (e.toString().contains('expirado')) {
        errorMessage = l10n.translate('roomExpiredError');
      } else if (e.toString().contains('no encontrada')) {
        errorMessage = l10n.translate('roomNotFoundError');
      } else if (e.toString().contains('en curso')) {
        errorMessage = l10n.translate('roomInProgressError');
      }

      _showError(errorMessage);
    }
  }

  /// Diálogo de confirmación cuando la sala está en un idioma distinto al
  /// del jugador. Devuelve true si el jugador acepta unirse igualmente.
  Future<bool> _confirmDifferentLanguage(String roomLang, String myLang) async {
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.translate('differentLanguageTitle')),
        content: Text(
          l10n
              .translate('differentLanguageBody')
              .replaceAll('{room}', _friendlyLanguage(roomLang))
              .replaceAll('{mine}', _friendlyLanguage(myLang)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.translate('cancel')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.translate('join')),
          ),
        ],
      ),
    );
    return result == true;
  }

  String _friendlyLanguage(String code) {
    // Acepta tanto el formato BD ('en_US', 'pt_BR') como el del enum
    // ('enUS', 'ptBR').
    final norm = code.toLowerCase().replaceAll('_', '');
    switch (norm) {
      case 'es':    return 'Español';
      case 'enus':  return 'English (US)';
      case 'engb':  return 'English (UK)';
      case 'fr':    return 'Français';
      case 'de':    return 'Deutsch';
      case 'ptbr':  return 'Português (BR)';
      case 'ptpt':  return 'Português (PT)';
      default:      return code;
    }
  }

  void _showError(String message) {
    // 🔧 CORRECCIÓN: Verificar mounted
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message),
            ),
          ],
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }

  @override
  void dispose() {
    _codeController.dispose();
    _scannerController?.dispose();
    super.dispose();
  }
}