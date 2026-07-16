// widgets/game_tips.dart — Consejos guiados DENTRO de una partida.
//
// Hermano pequeño de CoachMark, con dos diferencias que importan:
//
//   1. NO bloquea la pantalla. En el Home da igual retener al jugador un
//      segundo; dentro de una partida el reloj corre y hay que poder jugar
//      mientras se lee. Solo la burbuja captura toques.
//   2. La burbuja va ANCLADA ABAJO, no flotando junto al objetivo. La primera
//      versión la colocaba respecto al objetivo y, cuando el objetivo estaba
//      dentro de un scroll (el reto diario), la burbuja se iba fuera de la
//      pantalla y solo quedaba a la vista el marco: un recuadro verde suelto
//      que no explicaba nada. Abajo siempre se ve, pase lo que pase.
//
// El objetivo (tablero, botón de enviar…) se resalta con un marco y se trae a
// la vista si está fuera del scroll.
//
// Cada serie se muestra UNA vez por instalación (GameTipsService).
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/walkthrough_service.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';

/// Qué serie de consejos es. El valor es la clave de SharedPreferences.
enum GameTipSet {
  practice('tips_seen_practice'),
  daily('tips_seen_daily');

  const GameTipSet(this.prefsKey);

  final String prefsKey;
}

class GameTipsService {
  static Future<bool> shouldShow(GameTipSet set) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(set.prefsKey) ?? false) return false;
    // No solapar con el recorrido guiado de bienvenida. Su paso de PESTAÑA de
    // reto diario ya entra en esa pantalla dentro del MainScreen, y encadenar
    // encima sus consejos amontona dos burbujas abajo. Se aguardan a una visita
    // posterior. Los de práctica salen en una pantalla empujada ENCIMA del
    // recorrido, sin solaparse: esos no se tocan.
    if (set == GameTipSet.daily && await WalkthroughService.shouldShow()) {
      return false;
    }
    return true;
  }

  static Future<void> markSeen(GameTipSet set) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(set.prefsKey, true);
  }

  /// Para pruebas: vuelve a mostrarlos todos.
  static Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    for (final set in GameTipSet.values) {
      await prefs.remove(set.prefsKey);
    }
  }
}

/// Burbuja de consejo anclada abajo, con marco opcional sobre el objetivo.
///
/// El padre decide QUÉ consejo se ve y CUÁNDO cambia, porque en una partida el
/// avance depende del juego (has completado la palabra, has enviado el intento…)
/// y no de un botón "siguiente".
class GameTipBubble extends StatefulWidget {
  const GameTipBubble({
    super.key,
    required this.message,
    this.targetKey,
    this.stepLabel,
    this.onNext,
    this.onDismiss,
    this.nextLabelKey = 'wtNext',
  });

  /// Texto ya traducido.
  final String message;

  /// Widget a resaltar (y a traer a la vista si está fuera del scroll).
  final GlobalKey? targetKey;

  /// "2/3". Null para no mostrarlo.
  final String? stepLabel;

  /// Si es null, el consejo NO tiene botón de avanzar: avanza solo cuando el
  /// jugador hace lo que se le pide (lo decide el padre).
  final VoidCallback? onNext;

  /// Cerrar la serie entera.
  final VoidCallback? onDismiss;

  final String nextLabelKey;

  @override
  State<GameTipBubble> createState() => _GameTipBubbleState();
}

class _GameTipBubbleState extends State<GameTipBubble> {
  Rect? _target;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusTarget());
  }

  @override
  void didUpdateWidget(covariant GameTipBubble old) {
    super.didUpdateWidget(old);
    if (old.targetKey != widget.targetKey || old.message != widget.message) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _focusTarget());
    }
  }

  /// Trae el objetivo a la vista (si vive dentro de un scroll) y lo mide.
  Future<void> _focusTarget() async {
    final ctx = widget.targetKey?.currentContext;
    if (ctx == null) {
      if (mounted && _target != null) setState(() => _target = null);
      return;
    }

    // El botón de enviar del reto diario está más abajo del pliegue: sin esto,
    // le decimos "pulsa aquí" señalando algo que no se ve.
    await Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 400),
      alignment: 0.4,
    );

    if (!mounted) return;

    // Releer el contexto del objetivo tras el scroll: el widget pudo cambiar (o
    // desaparecer) durante la animación, y medir el de antes daría un marco
    // colocado sobre nada.
    final after = widget.targetKey?.currentContext;
    final box = after?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    setState(() => _target = box.localToGlobal(Offset.zero) & box.size);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final target = _target;

    return Stack(
      children: [
        // Marco del objetivo. IgnorePointer: el jugador tiene que poder tocar
        // las letras que hay debajo.
        if (target != null)
          Positioned(
            left: target.left - 5,
            top: target.top - 5,
            width: target.width + 10,
            height: target.height + 10,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.secondary, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.secondary.withValues(alpha: 0.35),
                      blurRadius: 14,
                    ),
                  ],
                ),
              ),
            ),
          ),

        Positioned(
          left: 12,
          right: 12,
          bottom: 12,
          child: SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceFor(context),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.secondary, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('💡', style: TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.message,
                          style: TextStyle(
                            color: AppColors.textPrimaryFor(context),
                            fontSize: 14,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.stepLabel ?? '',
                        style: TextStyle(
                          color: AppColors.textSecondaryFor(context),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Row(
                        children: [
                          if (widget.onDismiss != null)
                            TextButton(
                              onPressed: widget.onDismiss,
                              child: Text(
                                l10n.translate('wtSkip'),
                                style: TextStyle(
                                  color: AppColors.textSecondaryFor(context),
                                ),
                              ),
                            ),
                          if (widget.onNext != null)
                            TextButton(
                              onPressed: widget.onNext,
                              child: Text(
                                l10n.translate(widget.nextLabelKey),
                                style: const TextStyle(
                                  color: AppColors.secondary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Serie de consejos que avanza SOLA con el botón "Siguiente" (práctica y
/// multijugador: ahí no hay un momento concreto que esperar, basta con leer).
class GameTipsOverlay extends StatefulWidget {
  const GameTipsOverlay({
    super.key,
    required this.set,
    required this.messageKeys,
    required this.targetKeys,
  });

  final GameTipSet set;
  final List<String> messageKeys;

  /// Un objetivo por consejo (null = ese consejo no señala nada). Misma longitud
  /// que [messageKeys].
  final List<GlobalKey?> targetKeys;

  @override
  State<GameTipsOverlay> createState() => _GameTipsOverlayState();
}

class _GameTipsOverlayState extends State<GameTipsOverlay> {
  int _index = 0;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _maybeShow();
  }

  Future<void> _maybeShow() async {
    final show = await GameTipsService.shouldShow(widget.set);
    if (mounted && show) setState(() => _visible = true);
  }

  Future<void> _finish() async {
    await GameTipsService.markSeen(widget.set);
    if (mounted) setState(() => _visible = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final total = widget.messageKeys.length;
    final isLast = _index == total - 1;

    return GameTipBubble(
      targetKey: _index < widget.targetKeys.length
          ? widget.targetKeys[_index]
          : null,
      message: l10n.translate(widget.messageKeys[_index]),
      stepLabel: '${_index + 1}/$total',
      nextLabelKey: isLast ? 'tipGotIt' : 'wtNext',
      onNext: () {
        if (isLast) {
          _finish();
        } else {
          setState(() => _index++);
        }
      },
      onDismiss: isLast ? null : _finish,
    );
  }
}
