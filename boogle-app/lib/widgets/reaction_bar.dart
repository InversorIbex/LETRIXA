// widgets/reaction_bar.dart — Botonera de reacciones + burbuja que las muestra.
//
// Los usa tanto la partida contra humanos (game_screen / round_break_screen)
// como la partida contra bot del emparejamiento (bot_game_screen): para el
// jugador son la misma cosa y deben verse igual.
import 'package:flutter/material.dart';

import '../services/haptic_service.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import '../utils/reactions.dart';

/// Fila con las 5 reacciones. Tiene enfriamiento propio: sin él, un jugador
/// puede tapar la pantalla del rival a base de emojis.
class ReactionBar extends StatefulWidget {
  const ReactionBar({
    super.key,
    required this.onSend,
    this.compact = false,
  });

  final ValueChanged<ReactionKind> onSend;

  /// Versión reducida (para la barra superior de la partida en curso).
  final bool compact;

  @override
  State<ReactionBar> createState() => _ReactionBarState();
}

class _ReactionBarState extends State<ReactionBar> {
  static const Duration _cooldown = Duration(seconds: 3);

  DateTime? _lastSent;

  bool get _onCooldown {
    final last = _lastSent;
    return last != null && DateTime.now().difference(last) < _cooldown;
  }

  void _send(ReactionKind kind) {
    if (_onCooldown) return;
    HapticService.light();
    setState(() => _lastSent = DateTime.now());
    widget.onSend(kind);
    // Reactivar la botonera al expirar el enfriamiento.
    Future.delayed(_cooldown, () {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = widget.compact ? 38.0 : 52.0;
    final disabled = _onCooldown;

    return AnimatedOpacity(
      opacity: disabled ? 0.45 : 1,
      duration: const Duration(milliseconds: 200),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: widget.compact ? 6 : 10,
          vertical: widget.compact ? 4 : 8,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final kind in ReactionKind.values)
              Tooltip(
                message: l10n.translate(kind.labelKey),
                child: InkWell(
                  onTap: disabled ? null : () => _send(kind),
                  borderRadius: BorderRadius.circular(size),
                  child: SizedBox(
                    width: size,
                    height: size,
                    child: Center(
                      child: Text(
                        kind.emoji,
                        // Sin escalado: el emoji aquí es un ICONO dentro de una
                        // caja de tamaño fijo, no texto que haya que agrandar.
                        // Con la fuente del sistema al máximo (tablets) el
                        // glifo no cabía y se veía cortado por arriba y abajo.
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(fontSize: widget.compact ? 20 : 26),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Burbuja que muestra la última reacción recibida (o enviada) y se desvanece
/// sola. [stamp] cambia con cada reacción nueva: es lo que dispara la animación
/// aunque el emoji sea el mismo dos veces seguidas.
class ReactionBubble extends StatefulWidget {
  const ReactionBubble({
    super.key,
    required this.reaction,
    required this.stamp,
    this.alignRight = false,
  });

  final ReactionKind? reaction;
  final int stamp;

  /// La burbuja del rival mira a la izquierda; la propia, a la derecha.
  final bool alignRight;

  @override
  State<ReactionBubble> createState() => _ReactionBubbleState();
}

class _ReactionBubbleState extends State<ReactionBubble>
    with SingleTickerProviderStateMixin {
  static const Duration _visible = Duration(seconds: 3);

  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );

  bool _shown = false;

  @override
  void initState() {
    super.initState();
    if (widget.reaction != null) _show();
  }

  @override
  void didUpdateWidget(covariant ReactionBubble old) {
    super.didUpdateWidget(old);
    if (widget.stamp != old.stamp && widget.reaction != null) _show();
  }

  void _show() {
    setState(() => _shown = true);
    _anim.forward(from: 0);
    final stamp = widget.stamp;
    Future.delayed(_visible, () {
      // Si llegó otra reacción mientras esperábamos, es ella quien manda ahora.
      if (mounted && widget.stamp == stamp) {
        _anim.reverse().then((_) {
          if (mounted && widget.stamp == stamp) setState(() => _shown = false);
        });
      }
    });
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reaction = widget.reaction;
    if (!_shown || reaction == null) return const SizedBox.shrink();

    return ScaleTransition(
      scale: CurvedAnimation(parent: _anim, curve: Curves.elasticOut),
      alignment: widget.alignRight ? Alignment.centerRight : Alignment.centerLeft,
      child: FadeTransition(
        opacity: _anim,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: 10,
              ),
            ],
          ),
          child: Text(
            reaction.emoji,
            // Mismo motivo que en la botonera: es un icono, no texto.
            textScaler: TextScaler.noScaling,
            style: const TextStyle(fontSize: 24),
          ),
        ),
      ),
    );
  }
}
