// screens/bot_select_screen.dart
// "Pantalla bots": elige tu rival en el modo Multijugador vs BOT.
// Muestra los 12 bots agrupados por nivel, con avatar, nombre localizado,
// estrellas conseguidas (0-3) y candado en los premium si el usuario es free.
//
// Al tocar un bot desbloqueado se irá (fase siguiente) a la pantalla de
// configuración de partida; por ahora muestra un aviso "próximamente".

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../main.dart' show appRouteObserver;
import '../models/bot_player.dart';
import '../models/game_room.dart';
import '../providers/auth_provider.dart';
import '../services/bot_progress_service.dart';
import '../services/score_sync_service.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';

class BotSelectScreen extends StatefulWidget {
  const BotSelectScreen({super.key});

  @override
  State<BotSelectScreen> createState() => _BotSelectScreenState();
}

class _BotSelectScreenState extends State<BotSelectScreen> with RouteAware {
  bool _isPremium = false;
  Map<String, int> _stars = {};
  Map<String, int> _played = {};
  Map<String, int> _points = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      appRouteObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    super.dispose();
  }

  /// Al volver desde la partida (la pantalla de juego hace pop hasta aquí),
  /// recargamos para reflejar el nuevo nivel / puntos / estrellas.
  @override
  void didPopNext() {
    _load();
  }

  Future<void> _load() async {
    final premium = await ScoreSyncService.isPremium();
    final stars = await BotProgressService.getAll();
    final played = await BotProgressService.getPlayed();
    final points = await BotProgressService.getPoints();
    if (!mounted) return;
    setState(() {
      _isPremium = premium;
      _stars = stars;
      _played = played;
      _points = points;
      _loading = false;
    });
  }

  String _levelLabel(BotLevel level, AppLocalizations l10n) {
    switch (level) {
      case BotLevel.easy:
        return l10n.translate('botLevelEasy');
      case BotLevel.medium:
        return l10n.translate('botLevelMedium');
      case BotLevel.hard:
        return l10n.translate('botLevelHard');
      case BotLevel.expert:
        return l10n.translate('botLevelExpert');
    }
  }

  Future<void> _onTapBot(BotPlayer bot, bool locked) async {
    if (locked) {
      Navigator.pushNamed(context, '/premium');
      return;
    }
    await Navigator.pushNamed(context, '/bot-config', arguments: bot);
    // Al volver, refrescar estrellas (pueden haber cambiado tras una partida).
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final language = auth.language ?? auth.getLanguageOrDetect();

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradientFor(context),
        ),
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : Column(
                  children: [
                    _buildHeader(l10n),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        children: [
                          for (final level in BotLevel.values) ...[
                            _buildLevelHeader(level, l10n),
                            const SizedBox(height: 8),
                            for (final bot in BotPlayer.byLevel(level))
                              _buildBotCard(bot, language, l10n),
                            const SizedBox(height: 16),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.translate('botSelectTitle'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  l10n.translate('botSelectSubtitle'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.smart_toy_rounded, color: Colors.white, size: 28),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  Widget _buildLevelHeader(BotLevel level, AppLocalizations l10n) {
    final color = _levelColor(level);
    return Row(
      children: [
        Container(
          width: 6,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          _levelLabel(level, l10n).toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  /// Barra de NIVEL de combate contra el bot: píldora "Nivel L" + nº de
  /// partidas, barra 0-100 del progreso dentro del nivel con el % dentro, y los
  /// puntos que faltan para el siguiente nivel al final (o "NIVEL MÁX"). El
  /// color sube de teal → lima → oro con el nivel, para que se note la progresión.
  Widget _botLevelBar(BotBattleLevel battle, int played, AppLocalizations l10n) {
    final Color barColor = battle.level >= 67
        ? const Color(0xFFFFD54F) // oro (niveles altos)
        : battle.level >= 34
            ? AppColors.secondary // lima (niveles medios)
            : AppColors.primary; // teal (niveles bajos)
    final pctInt = (battle.progress * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Píldora del nivel: fondo del color del tier + texto oscuro, para
            // que contraste sobre cualquier fondo (también en modo claro).
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: barColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.military_tech_rounded,
                      color: Color(0xFF0F172A), size: 13),
                  const SizedBox(width: 3),
                  Text(
                    '${l10n.translate('botLevel')} ${battle.level}',
                    style: const TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$played ${l10n.translate('botGamesPlayed')}',
              style: const TextStyle(color: Colors.white, fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: 16,
                  child: Stack(
                    children: [
                      // Pista (siempre visible).
                      Positioned.fill(
                        child:
                            Container(color: Colors.white.withValues(alpha: 0.18)),
                      ),
                      // Relleno del % alcanzado.
                      FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: battle.progress.clamp(0.0, 1.0),
                        child: Container(color: barColor),
                      ),
                      // % en número, centrado en la barra.
                      Center(
                        child: Text(
                          battle.isMax ? l10n.translate('botMaxLevel') : '$pctInt%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(color: Colors.black54, blurRadius: 2),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Puntos para el siguiente nivel, al final de la barra.
            if (!battle.isMax) ...[
              const SizedBox(width: 8),
              Text(
                '${battle.pointsToNext} pts',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Color _levelColor(BotLevel level) {
    switch (level) {
      case BotLevel.easy:
        return AppColors.secondary;
      case BotLevel.medium:
        return AppColors.primary;
      case BotLevel.hard:
        return AppColors.accent;
      case BotLevel.expert:
        return const Color(0xFFFFD54F);
    }
  }

  Widget _buildBotCard(
      BotPlayer bot, GameLanguage language, AppLocalizations l10n) {
    final locked = bot.premiumLocked && !_isPremium;
    final stars = _stars[bot.id] ?? 0;
    final played = _played[bot.id] ?? 0;
    final battle = BotBattleLevel.fromPoints(_points[bot.id] ?? 0);
    final color = _levelColor(bot.level);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _onTapBot(bot, locked),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: locked ? 0.06 : 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: locked
                    ? Colors.white.withValues(alpha: 0.18)
                    : color.withValues(alpha: 0.6),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                // Avatar (con candado superpuesto si está bloqueado)
                Stack(
                  alignment: Alignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: _AvatarImage(
                        asset: bot.avatarAsset,
                        desaturate: locked,
                        fallbackColor: color,
                      ),
                    ),
                    if (locked)
                      const Icon(Icons.lock_rounded,
                          color: Colors.white, size: 26),
                  ],
                ),
                const SizedBox(width: 12),

                // Nombre + estrellas / estado
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bot.localizedName(language),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (locked)
                        Row(
                          children: [
                            const Icon(Icons.workspace_premium_rounded,
                                color: Color(0xFFFFD54F), size: 15),
                            const SizedBox(width: 4),
                            Text(
                              l10n.translate('botLockedMsg'),
                              style: const TextStyle(
                                color: Color(0xFFFFD54F),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        )
                      else ...[
                        Row(
                          children: List.generate(
                            3,
                            (i) => Icon(
                              i < stars ? Icons.star_rounded : Icons.star_border_rounded,
                              color: const Color(0xFFFFD54F),
                              size: 20,
                            ),
                          ),
                        ),
                        if (played > 0) ...[
                          const SizedBox(height: 6),
                          _botLevelBar(battle, played, l10n),
                        ],
                      ],
                    ],
                  ),
                ),

                Icon(
                  locked ? Icons.lock_rounded : Icons.chevron_right_rounded,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Imagen de avatar del bot, en gris si está bloqueado, con fallback a icono.
class _AvatarImage extends StatelessWidget {
  const _AvatarImage({
    required this.asset,
    required this.desaturate,
    required this.fallbackColor,
  });

  final String asset;
  final bool desaturate;
  final Color fallbackColor;

  @override
  Widget build(BuildContext context) {
    Widget img = Image.asset(
      asset,
      width: 64,
      height: 64,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        width: 64,
        height: 64,
        color: fallbackColor.withValues(alpha: 0.3),
        child: const Icon(Icons.smart_toy_rounded, color: Colors.white, size: 30),
      ),
    );
    if (desaturate) {
      img = ColorFiltered(
        colorFilter: const ColorFilter.matrix(<double>[
          0.2126, 0.7152, 0.0722, 0, 0,
          0.2126, 0.7152, 0.0722, 0, 0,
          0.2126, 0.7152, 0.0722, 0, 0,
          0, 0, 0, 1, 0,
        ]),
        child: img,
      );
    }
    return img;
  }
}
