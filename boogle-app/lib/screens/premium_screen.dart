// screens/premium_screen.dart
// Pantalla de activación del plan PREMIUM de LETRIXA.
//
// Flujo:
//   home        → muestra beneficios + botones de compra
//   email_input → campo de email + enviar OTP
//   otp_input   → campo 6 dígitos + verificar
//   active      → premium activo con fecha de expiración

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/constants.dart';
import '../utils/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../services/billing_service.dart';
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

  // ── In-App Purchase (Google Play Billing) ────────────────────────────────
  final _billing = BillingService();
  StreamSubscription<BillingStatus>? _billingSub;
  bool _isPurchasing = false;

  // Beneficios: se guardan las CLAVES de localización; el texto se resuelve en
  // _BeneficioCard con AppLocalizations según el idioma elegido.
  static const _beneficios = [
    _Beneficio(
      icono: Icons.shield,
      tituloKey: 'premBenefitLeaguesTitle',
      descKey: 'premBenefitLeaguesDesc',
    ),
    _Beneficio(
      icono: Icons.groups_rounded,
      tituloKey: 'premBenefitMultiTitle',
      descKey: 'premBenefitMultiDesc',
    ),
    _Beneficio(
      icono: Icons.edit_rounded,
      tituloKey: 'premBenefitNameTitle',
      descKey: 'premBenefitNameDesc',
    ),
    _Beneficio(
      icono: Icons.all_inclusive,
      tituloKey: 'premBenefitUnlimitedTitle',
      descKey: 'premBenefitUnlimitedDesc',
    ),
    _Beneficio(
      icono: Icons.cloud_sync,
      tituloKey: 'premBenefitCloudTitle',
      descKey: 'premBenefitCloudDesc',
    ),
    _Beneficio(
      icono: Icons.devices,
      tituloKey: 'premBenefitRestoreTitle',
      descKey: 'premBenefitRestoreDesc',
    ),
    _Beneficio(
      icono: Icons.emoji_events,
      tituloKey: 'premBenefitOneTimeTitle',
      descKey: 'premBenefitOneTimeDesc',
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (context.read<AuthProvider>().isPremium) {
        setState(() => _step = 'active');
      }
      // Inicializar IAP — carga el catálogo de productos desde Play.
      await _billing.init();
      if (!mounted) return;
      setState(() {}); // refresca para mostrar el precio real
      _billingSub = _billing.statusStream.listen(_onBillingStatus);
    });
  }

  void _onBillingStatus(BillingStatus s) {
    if (!mounted) return;
    switch (s.state) {
      case BillingState.purchasing:
      case BillingState.restoring:
      case BillingState.pending:
        setState(() => _isPurchasing = true);
        break;
      case BillingState.cancelled:
        setState(() => _isPurchasing = false);
        break;
      case BillingState.error:
        setState(() => _isPurchasing = false);
        final l10n = AppLocalizations.of(context);
        final msg = s.errorCode == 'device_limit_reached'
            ? l10n.translate('premErrDeviceLimit')
            : l10n
                .translate('premErrPurchaseFailed')
                .replaceAll('{code}', s.errorCode ?? '?');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: AppColors.error,
          ),
        );
        break;
      case BillingState.success:
        setState(() => _isPurchasing = false);
        // Recargar premium en AuthProvider y mostrar dialog de bienvenida.
        () async {
          await context.read<AuthProvider>().reloadPremiumStatus();
          if (!mounted) return;
          setState(() => _step = 'active');
          await _showPremiumWelcomeDialog();
        }();
        break;
    }
  }

  Future<void> _onBuyPressed() async {
    if (_isPurchasing) return;
    if (!_billing.isAvailable || _billing.premiumProduct == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Compra no disponible. Comprueba tu cuenta de Google Play.',
          ),
        ),
      );
      return;
    }
    await _billing.buyPremium();
  }

  Future<void> _onRestorePressed() async {
    if (_isPurchasing) return;
    await _billing.restorePurchases();
  }

  @override
  void dispose() {
    _billingSub?.cancel();
    _emailController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  /// Diálogo de bienvenida que se muestra inmediatamente después de
  /// activar premium. Lista las ventajas y deja claro que ahora pueden
  /// cambiar su nombre completo desde el perfil.
  Future<void> _showPremiumWelcomeDialog() async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final screenH = MediaQuery.of(context).size.height;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          // Limitamos la altura al 88% de la pantalla — si las cards no
          // caben, el contenido scrollea internamente en lugar de provocar
          // "BOTTOM OVERFLOWED BY N PIXELS" en pantallas pequeñas.
          constraints: BoxConstraints(maxHeight: screenH * 0.88),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF2ec4b6),
                  Color(0xFF63c8ff),
                  Color(0xFFA855F7),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 30, spreadRadius: 4,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Cabecera fija (no scrollea)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                  child: Column(
                    children: [
                      const Icon(Icons.workspace_premium,
                          color: Colors.amber, size: 56),
                      const SizedBox(height: 12),
                      Text(
                        l10n.translate('premWelcomeTitle'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.translate('premWelcomeSubtitle'),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),

                // Cards: scrollable si no caben
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 10, 24, 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _premiumPerk(
                          icon: Icons.groups_rounded,
                          title: l10n.translate('premBenefitMultiTitle'),
                          desc: l10n.translate('premWelcomeMultiDesc'),
                        ),
                        const SizedBox(height: 10),
                        _premiumPerk(
                          icon: Icons.shield,
                          title: l10n.translate('premBenefitLeaguesTitle'),
                          desc: l10n.translate('premWelcomeLeaguesDesc'),
                        ),
                        const SizedBox(height: 10),
                        _premiumPerk(
                          icon: Icons.edit_rounded,
                          title: l10n.translate('premBenefitNameTitle'),
                          desc: l10n.translate('premWelcomeNameDesc'),
                          highlight: true,
                        ),
                        const SizedBox(height: 10),
                        _premiumPerk(
                          icon: Icons.cloud_sync,
                          title: l10n.translate('premWelcomeSyncTitle'),
                          desc: l10n.translate('premWelcomeSyncDesc'),
                        ),
                      ],
                    ),
                  ),
                ),

                // Botón fijo abajo
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        l10n.translate('premPlayNow'),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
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

  Widget _premiumPerk({
    required IconData icon,
    required String title,
    required String desc,
    bool highlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: highlight
            ? Colors.white.withValues(alpha: 0.22)
            : Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlight
              ? Colors.amber.withValues(alpha: 0.7)
              : Colors.white.withValues(alpha: 0.18),
          width: highlight ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: highlight ? Colors.amber : Colors.white.withValues(alpha: 0.25),
              shape: BoxShape.circle,
            ),
            child: Icon(icon,
                color: highlight ? Colors.brown.shade900 : Colors.white,
                size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    )),
                const SizedBox(height: 2),
                Text(desc,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 11.5,
                      height: 1.3,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // BUILD PRINCIPAL
  // ============================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradientFor(context)),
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
    final l10n = AppLocalizations.of(context);
    return Column(
      key: const ValueKey('home'),
      children: [
        _buildHero(false),
        const SizedBox(height: 32),
        _buildBeneficios(),
        const SizedBox(height: 32),
        _buildPrecio(),
        const SizedBox(height: 20),
        // Botón principal: compra real vía Google Play Billing.
        _buildBotonComprar(),
        const SizedBox(height: 10),
        TextButton.icon(
          onPressed: _isPurchasing ? null : _onRestorePressed,
          icon: const Icon(Icons.restore, color: Colors.white70, size: 18),
          label: Text(
            l10n.translate('premRestore'),
            style: TextStyle(
              color: Colors.white.withValues(alpha: _isPurchasing ? 0.4 : 0.85),
              fontSize: 13,
            ),
          ),
        ),
        // Pantalla Premium: pago SOLO por Google Play (Comprar / Restaurar).
        // El vincular cuenta para copia de datos vive en Ajustes (solo premium).
        const SizedBox(height: 4),
        Text(
          l10n.translate('premSecurePayment'),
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

  Widget _buildBotonComprar() {
    final l10n = AppLocalizations.of(context);
    final product = _billing.premiumProduct;
    final priceLabel = product?.price ?? '€4,99';
    final available = _billing.isAvailable && product != null;

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: (_isPurchasing || !available) ? null : _onBuyPressed,
        icon: _isPurchasing
            ? const SizedBox(
                width: 22, height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Color(0xFF0F172A),
                ),
              )
            : const Icon(Icons.shopping_bag_rounded, size: 22),
        label: Text(
          _isPurchasing
              ? l10n.translate('premProcessing')
              : (available
                  ? l10n
                      .translate('premBuyCta')
                      .replaceAll('{price}', priceLabel)
                  : l10n.translate('premUnavailable')),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFFD54F),
          foregroundColor: const Color(0xFF0F172A),
          disabledBackgroundColor: Colors.white.withValues(alpha: 0.18),
          disabledForegroundColor: Colors.white.withValues(alpha: 0.55),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 8,
        ),
      ),
    );
  }

  // ============================================================================
  // PASO: EMAIL INPUT
  // ============================================================================

  Widget _buildEmailInputView() {
    final l10n = AppLocalizations.of(context);
    return Column(
      key: const ValueKey('email_input'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        const Icon(Icons.email_outlined, color: Colors.white, size: 64),
        const SizedBox(height: 16),
        Text(
          l10n.translate('premEmailTitle'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.translate('premEmailSubtitle'),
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
          texto: l10n.translate('premSendCode'),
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
    final l10n = AppLocalizations.of(context);
    return Column(
      key: const ValueKey('otp_input'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        const Icon(Icons.lock_open_rounded, color: Colors.white, size: 64),
        const SizedBox(height: 16),
        Text(
          l10n.translate('premOtpTitle'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.translate('premOtpSubtitle').replaceAll('{email}', _email),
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
          texto: l10n.translate('premVerifyCode'),
          icono: Icons.check_circle_outline,
          onPressed: _isLoading ? null : _verifyOTP,
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _isLoading ? null : _sendEmailOTP,
          child: Text(
            l10n.translate('premResendCode'),
            style: const TextStyle(color: Colors.white70),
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
    final l10n = AppLocalizations.of(context);
    // Premium por la promoción (hasta el 31-dic) y no por compra: seguimos
    // ofreciendo la compra para conservar las ventajas después.
    final soloPromo = !context.watch<AuthProvider>().isPaidPremium;
    return Column(
      key: const ValueKey('active'),
      children: [
        _buildHero(true),
        const SizedBox(height: 32),
        _buildActivoBadge(soloPromo: soloPromo),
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
          child: Text(l10n.translate('premPlayNow'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
        if (soloPromo) ...[
          const SizedBox(height: 32),
          _buildMantenerPremium(),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  /// Bajo la promoción gratuita: invitación (sin presión) a comprar para
  /// seguir siendo Premium después del 31-dic.
  Widget _buildMantenerPremium() {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        children: [
          Text(
            l10n.translate('premPromoKeepTitle'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.translate('premPromoKeepDesc'),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 13,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          _buildBotonComprar(),
          TextButton.icon(
            onPressed: _isPurchasing ? null : _onRestorePressed,
            icon: const Icon(Icons.restore, color: Colors.white70, size: 18),
            label: Text(
              l10n.translate('premRestore'),
              style: TextStyle(
                color: Colors.white.withValues(alpha: _isPurchasing ? 0.4 : 0.85),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // SUB-WIDGETS COMPARTIDOS
  // ============================================================================

  Widget _buildHero(bool yaEsPremium) {
    final l10n = AppLocalizations.of(context);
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
                ? l10n.translate('premAlreadyTitle')
                : l10n.translate('premHeroTitle'),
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
                ? l10n.translate('premAlreadySubtitle')
                : l10n.translate('premHeroSubtitle'),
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
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 16),
          child: Text(
            l10n.translate('premWhatsIncluded'),
            style: const TextStyle(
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
          Text(
            AppLocalizations.of(context).translate('premOneTimePayment'),
            style: const TextStyle(color: Colors.white70, fontSize: 14),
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
            AppLocalizations.of(context).translate('premValidityNote'),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivoBadge({bool soloPromo = false}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.secondary, width: 2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle_rounded, color: AppColors.secondary, size: 28),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
            AppLocalizations.of(context)
                .translate(soloPromo ? 'premPromoBadge' : 'premActiveBadge'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          ),
        ],
      ),
    );
  }

  // Conservado para una posible reactivación futura del flujo OAuth/Email
  // como segunda vía para restaurar premium en otro dispositivo. La compra
  // principal va por `_buildBotonComprar` (in_app_purchase).
  // ignore: unused_element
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

  // Conservado para una posible reactivación futura (vincular cuenta para
  // datos). El pago va siempre por Google Play (_buildBotonComprar).
  // ignore: unused_element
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
          _error = AppLocalizations.of(context).translate('premErrSendCode');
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
          _error = AppLocalizations.of(context).translate('premErrInvalidCode');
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
      // El login solo vincula la cuenta + sincroniza datos; NO concede premium.
      // Si el usuario ya es premium (compra verificada), mostramos 'active';
      // si no, informamos de que la cuenta quedó vinculada.
      final isPremium = authProvider.isPremium;
      setState(() {
        _step = isPremium ? 'active' : 'home';
        _isLoading = false;
      });
      if (!isPremium) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).translate('premAccountLinked'),
            ),
          ),
        );
      }
    }
  }

  // ignore: unused_element
  void _showPromoDialog() {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1a1a2e),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n.translate('promoCode'),
          style: const TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: l10n.translate('enterYourCode'),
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
            child: Text(l10n.translate('cancel'),
                style: const TextStyle(color: Colors.white54)),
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
                // Mostrar la carta de bienvenida con las ventajas premium
                await _showPremiumWelcomeDialog();
              } else if (mounted) {
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(l10n.translate('codeIncorrect')),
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
            child: Text(l10n.translate('activate')),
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
  final String tituloKey;
  final String descKey;

  const _Beneficio({
    required this.icono,
    required this.tituloKey,
    required this.descKey,
  });
}

class _BeneficioCard extends StatelessWidget {
  final _Beneficio beneficio;

  const _BeneficioCard({required this.beneficio});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                  l10n.translate(beneficio.tituloKey),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.translate(beneficio.descKey),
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
