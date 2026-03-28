// screens/premium_screen.dart
// Pantalla de activación del plan PREMIUM de LETRIXA.
//
// Flujo:
//   home        → muestra beneficios + botones de compra
//   email_input → campo de email + enviar OTP
//   otp_input   → campo 6 dígitos + verificar
//   active      → premium activo con fecha de expiración

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/constants.dart';
import '../providers/auth_provider.dart';
import '../services/premium_auth_service.dart';

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  // Estados: 'home' | 'email_input' | 'otp_input' | 'active'
  String _step = 'home';
  String _email = '';
  bool _isLoading = false;
  String? _error;

  final _emailController = TextEditingController();
  final _otpController = TextEditingController();

  static const _beneficios = [
    _Beneficio(
      icono: Icons.cloud_sync,
      titulo: 'Sincronización en la nube',
      descripcion: 'Tu progreso, logros y estadísticas se guardan en la nube. '
          'Nunca perderás tu historial aunque cambies de móvil.',
    ),
    _Beneficio(
      icono: Icons.all_inclusive,
      titulo: 'Partidas multijugador ilimitadas',
      descripcion:
          'Sin límite diario. Juega todas las partidas que quieras cada día.',
    ),
    _Beneficio(
      icono: Icons.block,
      titulo: 'Sin anuncios',
      descripcion:
          'Disfruta del juego sin interrupciones. Sin banners, sin intersticiales.',
    ),
    _Beneficio(
      icono: Icons.devices,
      titulo: 'Restauración entre dispositivos',
      descripcion:
          'Al reinstalar la app o cambiar de teléfono, recupera todo '
          'tu progreso con un solo toque.',
    ),
    _Beneficio(
      icono: Icons.emoji_events,
      titulo: 'Pago único — 5 años de validez',
      descripcion:
          'Sin suscripciones. Pagas una sola vez y disfrutas del '
          'servicio durante 5 años completos.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.read<AuthProvider>().isPremium) {
        setState(() => _step = 'active');
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  // ============================================================================
  // BUILD PRINCIPAL
  // ============================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(context),
              Expanded(
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _buildCurrentStep(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_step) {
      case 'email_input':
        return _buildEmailInputView();
      case 'otp_input':
        return _buildOTPInputView();
      case 'active':
        return _buildActiveView();
      default:
        return _buildHomeView();
    }
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              _step == 'home' ? Icons.close : Icons.arrow_back_ios,
              color: Colors.white,
            ),
            onPressed: () {
              if (_step == 'home' || _step == 'active') {
                Navigator.of(context).pop();
              } else if (_step == 'otp_input') {
                setState(() {
                  _step = 'email_input';
                  _error = null;
                  _otpController.clear();
                });
              } else {
                setState(() {
                  _step = 'home';
                  _error = null;
                  _emailController.clear();
                });
              }
            },
          ),
          const Expanded(
            child: Text(
              'LETRIXA Premium',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  // ============================================================================
  // PASO: HOME (beneficios + botones)
  // ============================================================================

  Widget _buildHomeView() {
    return Column(
      key: const ValueKey('home'),
      children: [
        _buildHero(false),
        const SizedBox(height: 32),
        _buildBeneficios(),
        const SizedBox(height: 32),
        _buildPrecio(),
        const SizedBox(height: 20),
        _buildBotonGoogle(),
        const SizedBox(height: 12),
        _buildBotonEmail(),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _showPromoDialog,
          child: const Text(
            '¿Tienes un código promocional?',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 13,
              decoration: TextDecoration.underline,
              decorationColor: Colors.white54,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'El pago se procesa de forma segura a través de Google Play.',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.45),
            fontSize: 11,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  // ============================================================================
  // PASO: EMAIL INPUT
  // ============================================================================

  Widget _buildEmailInputView() {
    return Column(
      key: const ValueKey('email_input'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        const Icon(Icons.email_outlined, color: Colors.white, size: 64),
        const SizedBox(height: 16),
        const Text(
          'Introduce tu email',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Te enviaremos un código de 6 dígitos para verificar tu identidad.',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.8),
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        _buildTextField(
          controller: _emailController,
          hint: 'tu@email.com',
          keyboardType: TextInputType.emailAddress,
          icon: Icons.alternate_email,
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          _buildError(_error!),
        ],
        const SizedBox(height: 20),
        _buildBotonPrimario(
          texto: 'Enviar código',
          icono: Icons.send_rounded,
          onPressed: _isLoading ? null : _sendEmailOTP,
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  // ============================================================================
  // PASO: OTP INPUT (6 dígitos)
  // ============================================================================

  Widget _buildOTPInputView() {
    return Column(
      key: const ValueKey('otp_input'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        const Icon(Icons.lock_open_rounded, color: Colors.white, size: 64),
        const SizedBox(height: 16),
        const Text(
          'Código de verificación',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Introduce el código de 6 dígitos que enviamos a $_email.',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.8),
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        _buildTextField(
          controller: _otpController,
          hint: '000000',
          keyboardType: TextInputType.number,
          icon: Icons.pin,
          maxLength: 6,
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          _buildError(_error!),
        ],
        const SizedBox(height: 20),
        _buildBotonPrimario(
          texto: 'Verificar código',
          icono: Icons.check_circle_outline,
          onPressed: _isLoading ? null : _verifyOTP,
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _isLoading ? null : _sendEmailOTP,
          child: const Text(
            'Reenviar código',
            style: TextStyle(color: Colors.white70),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  // ============================================================================
  // PASO: PREMIUM ACTIVO
  // ============================================================================

  Widget _buildActiveView() {
    return Column(
      key: const ValueKey('active'),
      children: [
        _buildHero(true),
        const SizedBox(height: 32),
        _buildActivoBadge(),
        const SizedBox(height: 32),
        _buildBeneficios(),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.secondary,
            foregroundColor: AppColors.background,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
          child: const Text('¡A jugar!',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  // ============================================================================
  // SUB-WIDGETS COMPARTIDOS
  // ============================================================================

  Widget _buildHero(bool yaEsPremium) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.secondary.withValues(alpha: 0.6),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.secondary, AppColors.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.secondary.withValues(alpha: 0.4),
                  blurRadius: 20,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: Icon(
              yaEsPremium ? Icons.workspace_premium : Icons.star_rounded,
              size: 52,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            yaEsPremium
                ? '¡Ya eres Premium!'
                : 'Lleva tu progreso a todas partes',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            yaEsPremium
                ? 'Tu progreso está sincronizado y protegido en la nube. Sin anuncios. Sin límites.'
                : 'Con LETRIXA Premium, tu progreso, logros y estadísticas '
                    'nunca se pierden aunque cambies de móvil o reinstales la app.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 14,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBeneficios() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 16),
          child: Text(
            '¿Qué incluye Premium?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ..._beneficios.map((b) => _BeneficioCard(beneficio: b)),
      ],
    );
  }

  Widget _buildPrecio() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.secondary.withValues(alpha: 0.3),
            AppColors.primary.withValues(alpha: 0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.secondary.withValues(alpha: 0.7),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          const Text(
            'Pago único',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          const Text(
            '€4,99',
            style: TextStyle(
              color: Colors.white,
              fontSize: 48,
              fontWeight: FontWeight.bold,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Validez de 5 años · Sin suscripción',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivoBadge() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.secondary, width: 2),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_rounded, color: AppColors.secondary, size: 28),
          SizedBox(width: 12),
          Text(
            'Premium activo',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBotonGoogle() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : _signInWithGoogle,
        icon: const Icon(Icons.g_mobiledata_rounded, size: 28),
        label: const Text(
          'Activar con Google',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 4,
        ),
      ),
    );
  }

  Widget _buildBotonEmail() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _isLoading
            ? null
            : () => setState(() {
                  _step = 'email_input';
                  _error = null;
                }),
        icon: const Icon(Icons.email_outlined),
        label: const Text(
          'Activar con Email',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondary,
          foregroundColor: AppColors.background,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 4,
          shadowColor: AppColors.secondary.withValues(alpha: 0.5),
        ),
      ),
    );
  }

  Widget _buildBotonPrimario({
    required String texto,
    required IconData icono,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2),
              )
            : Icon(icono),
        label: Text(
          texto,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondary,
          foregroundColor: AppColors.background,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 4,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required TextInputType keyboardType,
    required IconData icon,
    int? maxLength,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLength: maxLength,
      style: const TextStyle(color: Colors.white, fontSize: 18),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
        prefixIcon: Icon(icon, color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.4)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              BorderSide(color: AppColors.secondary.withValues(alpha: 0.8)),
        ),
        counterStyle: const TextStyle(color: Colors.white54),
      ),
    );
  }

  Widget _buildError(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.red.withValues(alpha: 0.5)),
      ),
      child: Text(
        message,
        style: const TextStyle(color: Colors.white, fontSize: 13),
        textAlign: TextAlign.center,
      ),
    );
  }

  // ============================================================================
  // ACCIONES
  // ============================================================================

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final success = await PremiumAuthService.signInWithGoogle();
      if (success && mounted) {
        await _onAuthSuccess();
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Error con Google: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _sendEmailOTP() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      _email = email;
      await PremiumAuthService.sendEmailOTP(_email);
      if (mounted) {
        setState(() {
          _step = 'otp_input';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error enviando código. Comprueba el email e inténtalo de nuevo.';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _verifyOTP() async {
    final token = _otpController.text.trim();
    if (token.length != 6) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await PremiumAuthService.verifyEmailOTP(email: _email, token: token);
      await _onAuthSuccess();
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Código incorrecto o expirado. Inténtalo de nuevo.';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _onAuthSuccess() async {
    final authProvider = context.read<AuthProvider>();
    await PremiumAuthService.onAuthSuccess(
      localPlayerId: authProvider.playerId ?? '',
      displayName: authProvider.playerName ?? 'Usuario',
      avatar: authProvider.avatar ?? '🎮',
      language: authProvider.language?.name ?? 'es',
      transactionId: 'AUTH-${DateTime.now().millisecondsSinceEpoch}',
    );
    await authProvider.reloadPremiumStatus();
    if (mounted) {
      setState(() {
        _step = 'active';
        _isLoading = false;
      });
    }
  }

  void _showPromoDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1a1a2e),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Código promocional',
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Introduce tu código',
            hintStyle: const TextStyle(color: Colors.white38),
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.white24),
              borderRadius: BorderRadius.circular(8),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Color(0xFF63c8ff)),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          textCapitalization: TextCapitalization.characters,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar',
                style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () async {
              final code = controller.text;
              final messenger = ScaffoldMessenger.of(context);
              final authProvider = context.read<AuthProvider>();
              final success =
                  await PremiumAuthService.activateTestPremium(code);
              if (ctx.mounted) Navigator.pop(ctx);
              if (success && mounted) {
                await authProvider.reloadPremiumStatus();
                if (!mounted) return;
                setState(() => _step = 'active');
                messenger.showSnackBar(
                  SnackBar(
                    content: const Text('¡Premium activado! 🎉'),
                    backgroundColor: const Color(0xFF2ec4b6),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                );
              } else if (mounted) {
                messenger.showSnackBar(
                  SnackBar(
                    content: const Text('Código incorrecto'),
                    backgroundColor: AppColors.error,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF63c8ff),
              foregroundColor: Colors.black,
            ),
            child: const Text('Activar'),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// Widgets internos
// ============================================================================

class _Beneficio {
  final IconData icono;
  final String titulo;
  final String descripcion;

  const _Beneficio({
    required this.icono,
    required this.titulo,
    required this.descripcion,
  });
}

class _BeneficioCard extends StatelessWidget {
  final _Beneficio beneficio;

  const _BeneficioCard({required this.beneficio});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(beneficio.icono, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  beneficio.titulo,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  beneficio.descripcion,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
