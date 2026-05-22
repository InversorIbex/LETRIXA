// screens/welcome_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/player_registration_service.dart';
import '../utils/constants.dart';
import '../widgets/avatar_widget.dart';
import '../utils/app_localizations.dart';

// ============================================================================
// Widget de campo de nombre con validación en tiempo real + registro en DB
// ============================================================================

enum _UsernameState {
  idle,
  invalidFormat,
  readyToCheck,
  checking,
  available,
  networkError,
}

class _UsernameField extends StatefulWidget {
  final void Function(String displayName) onConfirmed;
  final String currentLanguage;

  const _UsernameField({
    required this.onConfirmed,
    required this.currentLanguage,
  });

  @override
  State<_UsernameField> createState() => _UsernameFieldState();
}

class _UsernameFieldState extends State<_UsernameField> {
  final _controller = TextEditingController();
  _UsernameState _state = _UsernameState.idle;
  String? _errorText;
  String? _confirmedDisplayName;
  Timer? _debounce;

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onTextChanged(String value) {
    _debounce?.cancel();
    setState(() {
      _confirmedDisplayName = null;
      final error = PlayerRegistrationService.validateBaseName(value);

      if (value.trim().isEmpty) {
        _state = _UsernameState.idle;
        _errorText = null;
      } else if (error != null) {
        _state = _UsernameState.invalidFormat;
        _errorText = error;
      } else {
        _state = _UsernameState.readyToCheck;
        _errorText = null;
      }
    });
  }

  Future<void> _checkAndRegister() async {
    final baseName = _controller.text.trim();
    if (!PlayerRegistrationService.isBaseNameValid(baseName)) return;

    setState(() {
      _state = _UsernameState.checking;
    });

    final result = await PlayerRegistrationService.registerFreePlayer(
      baseName: baseName,
      language: widget.currentLanguage,
      forceNew: true,
    );

    if (!mounted) return;

    if (result == null) {
      setState(() => _state = _UsernameState.networkError);
      return;
    }

    setState(() {
      _state = _UsernameState.available;
      _confirmedDisplayName = result.displayName;
    });

    // Notificar al padre con el display_name definitivo (incluye sufijo)
    widget.onConfirmed(result.displayName);
  }

  @override
  Widget build(BuildContext context) {
    Color borderColor;
    switch (_state) {
      case _UsernameState.invalidFormat:
        borderColor = Colors.red.shade400;
        break;
      case _UsernameState.available:
        borderColor = Colors.green.shade400;
        break;
      default:
        borderColor = Colors.white.withValues(alpha: 0.3);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          enabled: _state != _UsernameState.checking,
          maxLength: 8,
          textCapitalization: TextCapitalization.characters,
          style: const TextStyle(
            fontSize: 18,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            hintText: 'Tu nombre (4-8 caracteres)',
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
            counterText: '',
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.1),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: borderColor, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: borderColor, width: 2),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
          onChanged: _onTextChanged,
        ),

        const SizedBox(height: 8),

        _buildFeedback(),

        const SizedBox(height: 12),

        if (_state == _UsernameState.readyToCheck ||
            _state == _UsernameState.networkError)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _checkAndRegister,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                _state == _UsernameState.networkError
                    ? 'Reintentar'
                    : 'Comprobar disponibilidad',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFeedback() {
    switch (_state) {
      case _UsernameState.idle:
        return Text(
          'Tu nombre en el ranking tendrá un código único al final',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
        );

      case _UsernameState.invalidFormat:
        return Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red.shade400, size: 14),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                _errorText ?? '',
                style: TextStyle(color: Colors.red.shade400, fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        );

      case _UsernameState.readyToCheck:
        return Text(
          '¡Nombre válido! Comprueba si está disponible',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12),
        );

      case _UsernameState.checking:
        return Row(
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Colors.white.withValues(alpha: 0.7),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Comprobando que tu nombre no existe...',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 12,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        );

      case _UsernameState.available:
        return Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green.shade400, size: 16),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '¡Disponible! Tu usuario: ${_confirmedDisplayName ?? ""}',
                style: TextStyle(
                  color: Colors.green.shade400,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        );

      case _UsernameState.networkError:
        return Row(
          children: [
            Icon(Icons.wifi_off, color: Colors.orange.shade300, size: 14),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                'No se pudo comprobar. ¿Hay conexión?',
                style: TextStyle(color: Colors.orange.shade300, fontSize: 12),
              ),
            ),
          ],
        );
    }
  }
}

// ============================================================================
// WelcomeScreen principal
// ============================================================================

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  String? _selectedAvatar;
  String? _confirmedDisplayName;

  final List<String> _avatars = [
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
  ];

  Future<void> _continue() async {
    final localizations = AppLocalizations.of(context);

    if (_confirmedDisplayName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Elige y confirma tu nombre de usuario'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_selectedAvatar == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.translate('selectAvatar')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!mounted) return;

    final authProvider = context.read<AuthProvider>();

    await authProvider.setPlayerInfo(
      _confirmedDisplayName!,
      _selectedAvatar!,
    );

    // Recargar para reflejar el player_id y display_name guardados por el servicio
    await authProvider.loadPlayerInfo();

    if (!mounted) return;

    Navigator.pushReplacementNamed(context, '/tutorial');
  }

  String _currentLanguage() {
    try {
      final authProvider = context.read<AuthProvider>();
      return authProvider.language?.name ?? 'es';
    } catch (_) {
      return 'es';
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final canContinue = _confirmedDisplayName != null && _selectedAvatar != null;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradientFor(context),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),

                // Título
                Text(
                  localizations.appTitle,
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 4,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 8),

                Text(
                  localizations.appSubtitle,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 48),

                // Sección nombre con validación DB
                Container(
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localizations.whatsYourName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _UsernameField(
                        onConfirmed: (name) =>
                            setState(() => _confirmedDisplayName = name),
                        currentLanguage: _currentLanguage(),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Avatar
                Container(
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localizations.chooseAvatar,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),

                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1,
                        ),
                        itemCount: _avatars.length,
                        itemBuilder: (context, index) {
                          final avatar = _avatars[index];
                          final isSelected = _selectedAvatar == avatar;

                          return GestureDetector(
                            onTap: () =>
                                setState(() => _selectedAvatar = avatar),
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.3),
                                  width: isSelected ? 3 : 2,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: Colors.white
                                              .withValues(alpha: 0.5),
                                          blurRadius: 12,
                                          spreadRadius: 2,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: ClipOval(
                                child: AvatarWidget(
                                  avatar: avatar,
                                  size: 60,
                                  showBorder: false,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Botón continuar — solo activo cuando nombre confirmado + avatar seleccionado
                ElevatedButton(
                  onPressed: canContinue ? _continue : null,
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
                  ),
                  child: Text(
                    localizations.continueBtn,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
