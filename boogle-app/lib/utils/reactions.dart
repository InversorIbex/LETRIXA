// utils/reactions.dart — Las 5 reacciones del multijugador.
//
// En el emparejamiento contra desconocidos NO hay chat: un chat libre en un
// juego global (12 idiomas, sin moderación) es una fuente de abuso y de trabajo
// de moderación que no podemos asumir. Las reacciones son el sustituto: cinco
// emojis fijos, universales, imposibles de usar para insultar.
//
// El emoji viaja por la red tal cual (`ReactionKind.emoji`), así que un rival
// con otro idioma ve exactamente lo mismo que tú.

enum ReactionKind {
  hello('👋', 'reactionHello'),
  fire('🔥', 'reactionFire'),
  clap('👏', 'reactionClap'),
  wow('😮', 'reactionWow'),
  sweat('😅', 'reactionSweat');

  const ReactionKind(this.emoji, this.labelKey);

  final String emoji;

  /// Clave de l10n del texto de accesibilidad (tooltip). El emoji no se traduce.
  final String labelKey;

  static ReactionKind? fromEmoji(String emoji) {
    for (final r in ReactionKind.values) {
      if (r.emoji == emoji) return r;
    }
    return null;
  }
}
