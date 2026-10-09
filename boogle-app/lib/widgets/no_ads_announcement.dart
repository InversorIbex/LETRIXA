// widgets/no_ads_announcement.dart
// Anuncio de la "revolución": LETRIXA elimina la publicidad y quien entre antes
// del 31 de diciembre es Premium gratis para siempre. Se muestra UNA vez, la
// primera vez que se abre la versión que trae el cambio (también a las altas
// nuevas, antes del recorrido guiado).
//
// Coreografía (un único AnimationController, por intervalos):
//   1. Entra la tarjeta con un muelle.
//   2. Aparece el sello "AD" y una raya roja lo tacha.
//   3. El sello se encoge y estalla la corona premium, con confeti.
//   4. Título, tarjeta premium y ventajas entran en cascada.

import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';

import '../services/premium_promo.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';

class NoAdsAnnouncement extends StatefulWidget {
  const NoAdsAnnouncement({super.key});

  static const String _seenKey = 'announce_no_ads_premium_2026_seen';

  /// Muestra el anuncio si no se ha visto ya y la promoción sigue abierta.
  /// Devuelve cuando el jugador lo cierra (o al instante si no toca).
  static Future<void> maybeShow(BuildContext context) async {
    if (!PremiumPromo.isOpen) return;
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_seenKey) ?? false) return;
    // Se marca ANTES de mostrarlo: si la app se cierra con el diálogo abierto
    // no se lo volvemos a lanzar en cada arranque.
    await prefs.setBool(_seenKey, true);
    if (!context.mounted) return;

    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'no_ads_announcement',
      barrierColor: Colors.black.withValues(alpha: 0.75),
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (_, __, ___) => const NoAdsAnnouncement(),
      transitionBuilder: (_, anim, __, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
        return FadeTransition(
          opacity: anim,
          child: ScaleTransition(
            scale: Tween(begin: 0.85, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<NoAdsAnnouncement> createState() => _NoAdsAnnouncementState();
}

class _NoAdsAnnouncementState extends State<NoAdsAnnouncement>
    with TickerProviderStateMixin {
  static const _gold = Color(0xFFFFD54F);
  static const _goldDeep = Color(0xFFF59E0B);
  static const _strike = Color(0xFFEF4444);

  late final AnimationController _intro;
  late final AnimationController _aura;
  late final ConfettiController _confetti;
  bool _confettiFired = false;

  // Tramos del intro (0..1 sobre 2,6 s)
  late final Animation<double> _adIn;
  late final Animation<double> _strikeIn;
  late final Animation<double> _adOut;
  late final Animation<double> _crownIn;
  late final Animation<double> _titleIn;
  late final Animation<double> _cardIn;
  late final Animation<double> _perksIn;
  late final Animation<double> _buttonsIn;

  Animation<double> _interval(double a, double b, [Curve c = Curves.easeOut]) =>
      CurvedAnimation(parent: _intro, curve: Interval(a, b, curve: c));

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    _aura = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _confetti = ConfettiController(duration: const Duration(milliseconds: 1600));

    _adIn = _interval(0.00, 0.14, Curves.easeOutBack);
    _strikeIn = _interval(0.14, 0.30, Curves.easeInOut);
    _adOut = _interval(0.34, 0.44, Curves.easeIn);
    _crownIn = _interval(0.40, 0.58, Curves.elasticOut);
    _titleIn = _interval(0.30, 0.52);
    _cardIn = _interval(0.50, 0.70);
    _perksIn = _interval(0.62, 0.90);
    _buttonsIn = _interval(0.82, 1.00);

    _intro.addListener(() {
      if (!_confettiFired && _intro.value >= 0.42) {
        _confettiFired = true;
        _confetti.play();
      }
    });
    _intro.forward();
  }

  @override
  void dispose() {
    _intro.dispose();
    _aura.dispose();
    _confetti.dispose();
    super.dispose();
  }

  int get _daysLeft {
    final diff = PremiumPromo.cutoff.difference(DateTime.now().toUtc());
    return max(0, (diff.inHours / 24).ceil());
  }

  void _share(AppLocalizations l10n) {
    final box = context.findRenderObject() as RenderBox?;
    Share.share(
      '${l10n.translate('noAdsPromoShareMessage')}\n\n${AppUrls.playStore}',
      subject: l10n.translate('noAdsPromoShareSubject'),
      sharePositionOrigin:
          box != null ? box.localToGlobal(Offset.zero) & box.size : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = MediaQuery.of(context).size;

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 440,
                  maxHeight: size.height * 0.92,
                ),
                child: _buildCard(l10n),
              ),
            ),
          ),
          // Confeti desde arriba, por encima de la tarjeta.
          ConfettiWidget(
            confettiController: _confetti,
            blastDirectionality: BlastDirectionality.explosive,
            emissionFrequency: 0.04,
            numberOfParticles: 28,
            maxBlastForce: 26,
            minBlastForce: 10,
            gravity: 0.25,
            colors: const [
              _gold,
              AppColors.primary,
              AppColors.secondary,
              AppColors.accent,
              AppColors.pink,
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCard(AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E1B4B), Color(0xFF0F172A), Color(0xFF042F2E)],
        ),
        border: Border.all(color: _gold.withValues(alpha: 0.55), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.35),
            blurRadius: 40,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: _gold.withValues(alpha: 0.18),
            blurRadius: 60,
            spreadRadius: -6,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildEmblem(),
                  const SizedBox(height: 10),
                  _fadeUp(_titleIn, _buildTitle(l10n)),
                  const SizedBox(height: 14),
                  _fadeUp(_cardIn, _buildPremiumCard(l10n)),
                  const SizedBox(height: 16),
                  _buildPerks(l10n),
                ],
              ),
            ),
          ),
          _fadeUp(_buttonsIn, _buildButtons(l10n)),
        ],
      ),
    );
  }

  // ── Emblema: sello "AD" tachado que se convierte en corona ──────────────
  Widget _buildEmblem() {
    return SizedBox(
      width: 112,
      height: 112,
      child: AnimatedBuilder(
        animation: Listenable.merge([_intro, _aura]),
        builder: (context, _) {
          final crown = _crownIn.value;
          final adScale = _adIn.value * (1 - _adOut.value);
          return Stack(
            alignment: Alignment.center,
            children: [
              // Aura giratoria
              Transform.rotate(
                angle: _aura.value * 2 * pi,
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      colors: [
                        _gold.withValues(alpha: 0.0),
                        _gold.withValues(alpha: 0.55),
                        AppColors.accent.withValues(alpha: 0.45),
                        AppColors.primary.withValues(alpha: 0.5),
                        _gold.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                width: 92,
                height: 92,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF0F172A),
                ),
              ),
              // Sello AD + raya
              if (adScale > 0.01)
                Transform.scale(
                  scale: adScale,
                  child: SizedBox(
                    width: 72,
                    height: 72,
                    child: CustomPaint(
                      // foregroundPainter: la raya va POR ENCIMA del sello.
                      foregroundPainter: _StrikePainter(
                        progress: _strikeIn.value,
                        color: _strike,
                      ),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.white70, width: 3),
                          ),
                          child: const Text(
                            'AD',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              // Corona premium
              if (crown > 0.01)
                Transform.scale(
                  scale: crown,
                  child: Container(
                    width: 74,
                    height: 74,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [_gold, _goldDeep],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _gold.withValues(alpha: 0.6),
                          blurRadius: 26,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.workspace_premium_rounded,
                      size: 46,
                      color: Color(0xFF1E1B4B),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTitle(AppLocalizations l10n) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: _strike.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _strike.withValues(alpha: 0.6)),
          ),
          child: Text(
            l10n.translate('noAdsPromoTag'),
            style: const TextStyle(
              color: Color(0xFFFCA5A5),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
        ),
        const SizedBox(height: 10),
        ShaderMask(
          shaderCallback: (rect) => const LinearGradient(
            colors: [Colors.white, _gold, AppColors.primary],
          ).createShader(rect),
          child: Text(
            l10n.translate('noAdsPromoTitle'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              height: 1.1,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.translate('noAdsPromoSubtitle'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.8),
            fontSize: 14,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildPremiumCard(AppLocalizations l10n) {
    final days = _daysLeft;
    final countdown = days <= 1
        ? l10n.translate('noAdsPromoLastDay')
        : l10n.translate('noAdsPromoDaysLeft').replaceAll('{n}', '$days');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [_gold, AppColors.pink, AppColors.accent],
        ),
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: const Color(0xFF1E1B4B),
        ),
        child: Column(
          children: [
            Text(
              l10n.translate('noAdsPromoPremiumTitle'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _gold,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.translate('noAdsPromoPremiumDesc'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 13.5,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: _gold.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.timer_outlined, color: _gold, size: 16),
                  const SizedBox(width: 6),
                  // Flexible: en algunos idiomas la cuenta atrás no cabe en una
                  // línea de un móvil estrecho y debe partirse, no desbordar.
                  Flexible(
                    child: Text(
                      countdown,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: _gold,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerks(AppLocalizations l10n) {
    const perks = [
      (Icons.shield_rounded, 'noAdsPromoPerkLeagues', AppColors.primary),
      (Icons.groups_rounded, 'noAdsPromoPerkRooms', AppColors.secondary),
      (Icons.edit_rounded, 'noAdsPromoPerkName', AppColors.pink),
      (Icons.all_inclusive_rounded, 'noAdsPromoPerkUnlimited', _gold),
      (Icons.smart_toy_rounded, 'noAdsPromoPerkBots', AppColors.accent),
      (Icons.cloud_done_rounded, 'noAdsPromoPerkCloud', AppColors.primary),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final w = (c.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var i = 0; i < perks.length; i++)
              _fadeUp(
                // Cascada: cada ventaja entra un poco después que la anterior.
                CurvedAnimation(
                  parent: _perksIn,
                  curve: Interval(i / (perks.length + 2),
                      (i + 3) / (perks.length + 2),
                      curve: Curves.easeOut),
                ),
                _perkChip(w, perks[i].$1, l10n.translate(perks[i].$2),
                    perks[i].$3),
              ),
          ],
        );
      },
    );
  }

  Widget _perkChip(double width, IconData icon, String label, Color color) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 20),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(colors: [_gold, _goldDeep]),
                boxShadow: [
                  BoxShadow(
                    color: _gold.withValues(alpha: 0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: const Color(0xFF1E1B4B),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  l10n.translate('noAdsPromoPlay'),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () => _share(l10n),
              icon: const Icon(Icons.share_rounded, size: 20),
              label: Text(
                l10n.translate('noAdsPromoShare'),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.5)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fadeUp(Animation<double> anim, Widget child) {
    return AnimatedBuilder(
      animation: anim,
      child: child,
      builder: (context, child) => Opacity(
        opacity: anim.value.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - anim.value)),
          child: child,
        ),
      ),
    );
  }
}

/// Raya roja diagonal que tacha el sello "AD", dibujada de 0 a [progress].
class _StrikePainter extends CustomPainter {
  _StrikePainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final start = Offset(size.width * 0.08, size.height * 0.92);
    final end = Offset(size.width * 0.92, size.height * 0.08);
    final current = Offset.lerp(start, end, progress)!;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(start, current, paint);
  }

  @override
  bool shouldRepaint(_StrikePainter old) =>
      old.progress != progress || old.color != color;
}
