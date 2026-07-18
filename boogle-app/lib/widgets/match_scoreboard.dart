// widgets/match_scoreboard.dart — Marcador de partida (humano vs humano o
// humano vs bot).
//
// Fuente ÚNICA para game_screen y bot_game_screen: tarjeta con los dos lados,
// chips de palabras/puntos y fondo teñido según la ventaja (verde por delante,
// rojo por detrás). Antes cada pantalla tenía su copia y divergían —justo lo
// que hacía que la partida contra bot "cantara" frente a la humana.
import 'package:flutter/material.dart';

import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import '../utils/reactions.dart';
import 'reaction_bar.dart';

/// Datos de un lado del marcador. [avatar] lo construye quien llama (AvatarWidget
/// del jugador, imagen del bot…): así cada pantalla usa el suyo sin que este
/// widget tenga que conocerlos. [reaction] es opcional (el modo bot no reacciona).
class ScoreboardSide {
  final Widget avatar;
  final String name;
  final Color accent;
  final int words;
  final int points;
  final ReactionKind? reaction;
  final int reactionStamp;

  const ScoreboardSide({
    required this.avatar,
    required this.name,
    required this.accent,
    required this.words,
    required this.points,
    this.reaction,
    this.reactionStamp = 0,
  });
}

class MatchScoreboard extends StatelessWidget {
  const MatchScoreboard({super.key, required this.left, required this.right});

  /// [left] es siempre el jugador local; la ventaja se calcula
  /// left.points - right.points (verde si va por delante).
  final ScoreboardSide left;
  final ScoreboardSide right;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color baseBg = isDark
        ? AppColors.surfaceFor(context)
        : Colors.white.withValues(alpha: 0.95);

    // Fondo teñido según la ventaja. Es un refuerzo visual; los números de los
    // chips siguen siendo la señal principal (accesible para daltónicos).
    final lead = left.points - right.points;
    final Color tint =
        lead > 0 ? AppColors.success : (lead < 0 ? AppColors.error : baseBg);
    // Intensidad proporcional a la diferencia, saturando a 30 puntos.
    final double strength = (lead.abs() / 30.0).clamp(0.0, 1.0);
    final Color cardColor =
        lead == 0 ? baseBg : Color.lerp(baseBg, tint, 0.10 + 0.20 * strength)!;
    final Color borderColor = lead == 0
        ? Colors.transparent
        : tint.withValues(alpha: 0.35 + 0.45 * strength);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(child: _side(context, left, alignRight: false)),
          Container(
            width: 2,
            height: 44,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            color: AppColors.textSecondaryFor(context).withValues(alpha: 0.25),
          ),
          Expanded(child: _side(context, right, alignRight: true)),
        ],
      ),
    );
  }

  /// Un lado del marcador. La reacción se dibuja sobre el avatar de quien la
  /// manda: así se ve DE QUIÉN es sin etiquetarla.
  Widget _side(BuildContext context, ScoreboardSide side,
      {required bool alignRight}) {
    final l10n = AppLocalizations.of(context);

    final header = [
      Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          side.avatar,
          Positioned(
            bottom: -6,
            child: ReactionBubble(
              reaction: side.reaction,
              stamp: side.reactionStamp,
              alignRight: alignRight,
            ),
          ),
        ],
      ),
      const SizedBox(width: 8),
      Flexible(
        child: Text(
          side.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: alignRight ? TextAlign.right : TextAlign.left,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimaryFor(context),
          ),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment:
          alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment:
              alignRight ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: alignRight ? header.reversed.toList() : header,
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment:
              alignRight ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            _chip(Icons.check_circle, '${side.words}', AppColors.success,
                l10n.translate('words')),
            const SizedBox(width: 10),
            _chip(Icons.emoji_events, '${side.points}', AppColors.accent,
                l10n.translate('points')),
          ],
        ),
      ],
    );
  }

  Widget _chip(IconData icon, String value, Color color, String tooltip) {
    return Tooltip(
      message: tooltip,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
