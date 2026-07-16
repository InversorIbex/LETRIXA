// widgets/coach_mark.dart — Burbuja flotante que señala dónde pulsar.
//
// Oscurece la pantalla salvo un "agujero" alrededor del botón del paso actual,
// y planta al lado una burbuja con la explicación y los botones de Siguiente /
// Saltar. El agujero es pulsable: el toque va al callback del paso (no al widget
// de debajo), porque durante el tour el único camino posible es el del tour.
//
// Se dibuja dentro del Stack de MainScreen —no en un Overlay global— para que
// desaparezca solo en cuanto el usuario navega a otra pantalla.
import 'package:flutter/material.dart';

import '../utils/app_localizations.dart';
import '../utils/constants.dart';

class CoachMark extends StatefulWidget {
  const CoachMark({
    super.key,
    required this.targetKey,
    required this.title,
    required this.message,
    required this.stepNumber,
    required this.totalSteps,
    required this.onTargetTap,
    required this.onNext,
    required this.onSkip,
  });

  /// Botón que hay que señalar. Si aún no está pintado (o quedó fuera de
  /// pantalla), la burbuja se centra y el foco no se dibuja.
  final GlobalKey targetKey;

  final String title;
  final String message;
  final int stepNumber; // 1-based, para el "2/5"
  final int totalSteps;

  /// Pulsó donde se le decía: hay que llevarle a esa pantalla.
  final VoidCallback onTargetTap;

  /// "Siguiente": se salta esta actividad y pasa al siguiente paso.
  final VoidCallback onNext;

  /// "Saltar": abandona el recorrido entero.
  final VoidCallback onSkip;

  @override
  State<CoachMark> createState() => _CoachMarkState();
}

class _CoachMarkState extends State<CoachMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  Rect? _target;

  @override
  void initState() {
    super.initState();
    // El botón puede no estar aún medido en el primer frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    // El objetivo puede moverse mientras la burbuja está viva (el Home es
    // scrollable): remedimos en cada tick del pulso —que ya corre a ~60fps—
    // para que el foco verde persiga al botón en vez de quedarse clavado.
    _pulse.addListener(_measure);
  }

  @override
  void didUpdateWidget(covariant CoachMark old) {
    super.didUpdateWidget(old);
    if (old.targetKey != widget.targetKey) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    }
  }

  void _measure() {
    final ctx = widget.targetKey.currentContext;
    final box = ctx?.findRenderObject();
    if (!mounted || box is! RenderBox || !box.hasSize) return;
    final origin = box.localToGlobal(Offset.zero);
    final rect = origin & box.size;
    // Solo repintar cuando el botón se ha movido de verdad: así el listener del
    // pulso no dispara un setState en cada frame.
    if (rect != _target) {
      setState(() => _target = rect);
    }
  }

  @override
  void dispose() {
    _pulse.removeListener(_measure);
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final screen = MediaQuery.of(context).size;
    final target = _target;

    // Hueco con un poco de aire alrededor del botón.
    final hole = target == null
        ? null
        : Rect.fromLTRB(
            target.left - 8,
            target.top - 8,
            target.right + 8,
            target.bottom + 8,
          );

    // La burbuja va debajo del botón salvo que no quepa; entonces, encima.
    final belowSpace = hole == null ? 0.0 : screen.height - hole.bottom;
    final showBelow = hole == null || belowSpace > 230;

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          // Scrim con agujero. Absorbe los toques de fuera del hueco.
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {}, // tragarse el toque: nada fuera del tour responde
              child: CustomPaint(
                painter: _SpotlightPainter(hole: hole),
                size: Size.infinite,
              ),
            ),
          ),

          // Foco pulsante sobre el botón + zona pulsable.
          if (hole != null)
            Positioned(
              left: hole.left,
              top: hole.top,
              width: hole.width,
              height: hole.height,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onTargetTap,
                child: AnimatedBuilder(
                  animation: _pulse,
                  builder: (context, _) => Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.secondary.withValues(
                          alpha: 0.55 + 0.45 * _pulse.value,
                        ),
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.secondary.withValues(
                            alpha: 0.35 * _pulse.value,
                          ),
                          blurRadius: 18 * _pulse.value,
                          spreadRadius: 2 * _pulse.value,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // Burbuja.
          Positioned(
            left: 20,
            right: 20,
            top: showBelow
                ? (hole == null ? screen.height * 0.32 : hole.bottom + 16)
                : null,
            bottom: showBelow ? null : screen.height - (hole.top - 16),
            child: _bubble(l10n),
          ),
        ],
      ),
    );
  }

  Widget _bubble(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceFor(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.secondary, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${widget.stepNumber}/${widget.totalSteps}',
                  style: const TextStyle(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.title,
                  style: TextStyle(
                    color: AppColors.textPrimaryFor(context),
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            widget.message,
            style: TextStyle(
              color: AppColors.textSecondaryFor(context),
              fontSize: 14,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.touch_app_rounded,
                  size: 16, color: AppColors.secondary),
              const SizedBox(width: 6),
              Text(
                l10n.translate('wtTapHere'),
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: widget.onSkip,
                child: Text(
                  l10n.translate('wtSkip'),
                  style: TextStyle(color: AppColors.textSecondaryFor(context)),
                ),
              ),
              ElevatedButton(
                onPressed: widget.onNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: const Color(0xFF0F172A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  l10n.translate('wtNext'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Pinta el velo oscuro con un recorte transparente sobre el botón señalado.
class _SpotlightPainter extends CustomPainter {
  const _SpotlightPainter({this.hole});

  final Rect? hole;

  @override
  void paint(Canvas canvas, Size size) {
    final scrim = Paint()..color = Colors.black.withValues(alpha: 0.85);
    final full = Rect.fromLTWH(0, 0, size.width, size.height);

    if (hole == null) {
      canvas.drawRect(full, scrim);
      return;
    }

    // Velo = pantalla completa MENOS el hueco (regla par-impar sobre dos paths).
    final path = Path()
      ..addRect(full)
      ..addRRect(RRect.fromRectAndRadius(hole!, const Radius.circular(18)))
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(path, scrim);
  }

  @override
  bool shouldRepaint(_SpotlightPainter old) => old.hole != hole;
}
