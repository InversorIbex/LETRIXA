// screens/upgrade_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/upgrade_service.dart';
import '../services/premium_auth_service.dart';
import '../services/mascot_service.dart';
import '../widgets/mascot_widget.dart';
import '../utils/constants.dart';

class UpgradeScreen extends StatefulWidget {
  const UpgradeScreen({super.key});

  @override
  State<UpgradeScreen> createState() => _UpgradeScreenState();
}

class _UpgradeScreenState extends State<UpgradeScreen> {
  // Fase: 'options' | 'email_input' | 'otp_input' | 'upgrading'
  String _phase = 'options';
  UpgradeStep? _currentStep;
  String? _errorMessage;

  // Controladores para email / OTP
  final _emailController = TextEditingController();
  final _otpController   = TextEditingController();
  String _email = '';
  bool _sendingOtp = false;
  bool _verifyingOtp = false;

  StreamSubscription<AuthState>? _authSub;

  // ── Labels para cada paso ──────────────────────────────────────────────
  static const _stepLabels = {
    UpgradeStep.linking:             'Vinculando tu cuenta...',
    UpgradeStep.syncingScore:        'Subiendo puntuación...',
    UpgradeStep.syncingStats:        'Subiendo estadísticas...',
    UpgradeStep.syncingAchievements: 'Subiendo logros...',
    UpgradeStep.done:                '¡Cuenta premium activada!',
  };

  static const _stepsInOrder = [
    UpgradeStep.linking,
    UpgradeStep.syncingScore,
    UpgradeStep.syncingStats,
    UpgradeStep.syncingAchievements,
    UpgradeStep.done,
  ];

  @override
  void dispose() {
    _authSub?.cancel();
    _emailController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  // ── Escucha el evento signedIn de Supabase Auth (flujo Google) ─────────
  void _listenForAuthSuccess() {
    _authSub?.cancel();
    _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.signedIn) {
        _authSub?.cancel();
        _startUpgrade();
      }
    });
  }

  // ── Inicia el proceso de upgrade (ya autenticado) ──────────────────────
  Future<void> _startUpgrade() async {
    if (!mounted) return;
    setState(() {
      _phase        = 'upgrading';
      _errorMessage = null;
      _currentStep  = UpgradeStep.linking;
    });

    final result = await UpgradeService.completePremiumUpgrade(
      onStep: (step) {
        if (mounted) setState(() => _currentStep = step);
      },
    );

    if (!mounted) return;

    if (result.success) {
      await Future.delayed(const Duration(milliseconds: 1200));
      if (mounted) {
        Navigator.of(context).popUntil((r) => r.isFirst);
        Navigator.pushReplacementNamed(context, '/home');
      }
    } else {
      setState(() {
        _phase        = 'options';
        _errorMessage = _friendlyError(result.error);
      });
    }
  }

  String _friendlyError(String? error) {
    switch (error) {
      case 'auth_already_linked':
        return 'Esta cuenta ya está vinculada a otro jugador.';
      case 'player_not_found_or_device_mismatch':
        return 'No se pudo verificar tu dispositivo. Intenta de nuevo.';
      case 'no_player_id_local':
        return 'Perfil local no encontrado. ¿Completaste el registro?';
      default:
        return 'Algo fue mal. Comprueba tu conexión e inténtalo de nuevo.';
    }
  }

  // ── Google ─────────────────────────────────────────────────────────────
  Future<void> _signInWithGoogle() async {
    _listenForAuthSuccess();
    await PremiumAuthService.signInWithGoogle();
  }

  // ── Email: paso 1 — enviar OTP ─────────────────────────────────────────
  Future<void> _sendOtp() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _errorMessage = 'Introduce un email válido.');
      return;
    }
    setState(() { _sendingOtp = true; _errorMessage = null; });
    try {
      await PremiumAuthService.sendEmailOTP(email);
      setState(() {
        _email      = email;
        _phase      = 'otp_input';
        _sendingOtp = false;
      });
    } catch (e) {
      setState(() {
        _sendingOtp   = false;
        _errorMessage = 'No se pudo enviar el código. Comprueba el email.';
      });
    }
  }

  // ── Email: paso 2 — verificar OTP ─────────────────────────────────────
  Future<void> _verifyOtp() async {
    final token = _otpController.text.trim();
    if (token.length != 6) {
      setState(() => _errorMessage = 'El código tiene 6 dígitos.');
      return;
    }
    setState(() { _verifyingOtp = true; _errorMessage = null; });
    try {
      await PremiumAuthService.verifyEmailOTP(email: _email, token: token);
      // verifyEmailOTP lanza si falla; si llega aquí el usuario está autenticado
      _startUpgrade();
    } catch (e) {
      setState(() {
        _verifyingOtp = false;
        _errorMessage = 'Código incorrecto o expirado. Inténtalo de nuevo.';
      });
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: _phase == 'upgrading'
            ? const SizedBox.shrink()
            : const BackButton(color: Colors.white),
        title: const Text(
          'Activar Premium',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
      body: switch (_phase) {
        'upgrading'   => _buildProgressView(),
        'email_input' => _buildEmailInput(),
        'otp_input'   => _buildOtpInput(),
        _             => _buildAuthOptions(),
      },
    );
  }

  // ── Vista de progreso ──────────────────────────────────────────────────
  Widget _buildProgressView() {
    final isDone  = _currentStep == UpgradeStep.done;
    final isError = _currentStep == UpgradeStep.error;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: isError
                ? const Icon(Icons.error_outline_rounded,
                    key: ValueKey('error'), color: Colors.redAccent, size: 72)
                : isDone
                    ? const Icon(Icons.check_circle_rounded,
                        key: ValueKey('done'), color: Colors.greenAccent, size: 72)
                    : const SizedBox(
                        key: ValueKey('loading'),
                        width: 72, height: 72,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                        ),
                      ),
          ),
          const SizedBox(height: 32),

          ..._stepsInOrder.map((step) {
            final stepIndex    = _stepsInOrder.indexOf(step);
            final currentIndex = _currentStep != null
                ? _stepsInOrder.indexOf(_currentStep!)
                : -1;
            final isCompleted = currentIndex > stepIndex ||
                _currentStep == UpgradeStep.done;
            final isCurrent   = _currentStep == step;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 24, height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCompleted
                          ? Colors.greenAccent.withValues(alpha: 0.2)
                          : isCurrent
                              ? AppColors.primary.withValues(alpha: 0.2)
                              : Colors.white.withValues(alpha: 0.05),
                      border: Border.all(
                        color: isCompleted
                            ? Colors.greenAccent
                            : isCurrent
                                ? AppColors.primary
                                : Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Center(
                      child: isCompleted
                          ? const Icon(Icons.check_rounded,
                              size: 14, color: Colors.greenAccent)
                          : isCurrent
                              ? const SizedBox(
                                  width: 12, height: 12,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.5,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.primary),
                                  ),
                                )
                              : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _stepLabels[step] ?? '',
                    style: TextStyle(
                      color: isCompleted
                          ? Colors.greenAccent
                          : isCurrent
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.35),
                      fontSize: 14,
                      fontWeight: isCurrent
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            );
          }),

          if (isError && _errorMessage != null) ...[
            const SizedBox(height: 24),
            _errorBox(_errorMessage!),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => setState(() {
                _phase        = 'options';
                _currentStep  = null;
                _errorMessage = null;
              }),
              child: const Text('Volver a intentarlo'),
            ),
          ],
        ],
      ),
    );
  }

  // ── Opciones de auth ───────────────────────────────────────────────────
  Widget _buildAuthOptions() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 16),
          MascotWidget(
            mood: MascotService.getUpgradeScreenMascot(),
            size: 100,
          ),
          const SizedBox(height: 24),
          const Text(
            '¡Hazte Premium!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Vincula una cuenta para guardar tu progreso\n'
            'y acceder desde cualquier dispositivo.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 28),
          _buildBenefitRow(Icons.cloud_done_rounded, 'Tu progreso seguro en la nube'),
          _buildBenefitRow(Icons.devices_rounded, 'Accede desde cualquier dispositivo'),
          _buildBenefitRow(Icons.leaderboard_rounded, 'Ranking actualizado en tiempo real'),
          _buildBenefitRow(Icons.block_rounded, 'Sin anuncios'),
          const SizedBox(height: 28),

          // Botón Google
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _signInWithGoogle,
              icon: const Icon(Icons.g_mobiledata, size: 26),
              label: const Text('Continuar con Google'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Botón Email OTP
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => setState(() {
                _phase        = 'email_input';
                _errorMessage = null;
              }),
              icon: const Icon(Icons.email_rounded),
              label: const Text('Continuar con Email'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          if (_errorMessage != null) ...[
            const SizedBox(height: 16),
            _errorBox(_errorMessage!),
          ],

          const SizedBox(height: 24),
          Text(
            'Pago único · 4,99 € · Válido 5 años',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.4),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 32),
          _buildSupportFooter(),
        ],
      ),
    );
  }

  // ── Footer de soporte ─────────────────────────────────────────────────
  // Damos un punto de contacto claro para problemas de pago o vinculación
  // de cuenta. Tap = copia el email al portapapeles.
  Widget _buildSupportFooter() {
    const supportEmail = 'letrixagame@gmail.com';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Text(
            '¿Necesitas ayuda?',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          InkWell(
            onTap: () {
              Clipboard.setData(const ClipboardData(text: supportEmail));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Email copiado al portapapeles'),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 6, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.mail_outline_rounded,
                      size: 14,
                      color: Colors.white.withValues(alpha: 0.85)),
                  const SizedBox(width: 6),
                  const Text(
                    supportEmail,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Input de email ─────────────────────────────────────────────────────
  Widget _buildEmailInput() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          const Text(
            'Introduce tu email',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Te enviaremos un código de 6 dígitos para verificar tu identidad.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            autofocus: true,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'tu@email.com',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.08),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
              prefixIcon: Icon(Icons.email_outlined,
                  color: Colors.white.withValues(alpha: 0.5)),
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            _errorBox(_errorMessage!),
          ],
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _sendingOtp ? null : _sendOtp,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _sendingOtp
                ? const SizedBox(
                    width: 20, height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white,
                    ),
                  )
                : const Text('Enviar código'),
          ),
        ],
      ),
    );
  }

  // ── Input de OTP ───────────────────────────────────────────────────────
  Widget _buildOtpInput() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          const Text(
            'Introduce el código',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Hemos enviado un código de 6 dígitos a $_email',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _otpController,
            keyboardType: TextInputType.number,
            autofocus: true,
            maxLength: 6,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              letterSpacing: 8,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              hintText: '000000',
              hintStyle: TextStyle(
                color: Colors.white.withValues(alpha: 0.3),
                fontSize: 24,
                letterSpacing: 8,
              ),
              counterText: '',
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.08),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            _errorBox(_errorMessage!),
          ],
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _verifyingOtp ? null : _verifyOtp,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _verifyingOtp
                ? const SizedBox(
                    width: 20, height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white,
                    ),
                  )
                : const Text('Verificar código'),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => setState(() {
              _phase        = 'email_input';
              _errorMessage = null;
              _otpController.clear();
            }),
            child: Text(
              'Reenviar o cambiar email',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────

  Widget _buildBenefitRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: Colors.greenAccent, size: 18),
          const SizedBox(width: 10),
          Text(
            text,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorBox(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.4)),
      ),
      child: Text(
        message,
        style: TextStyle(color: Colors.red.shade300, fontSize: 13),
        textAlign: TextAlign.center,
      ),
    );
  }
}
