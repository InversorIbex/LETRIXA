// screens/multiplayer_hub_screen.dart
// Hub de multijugador: cuatro modos.
//   1. Contra otros jugadores  → emparejamiento automático por ELO (puntúa Liga)
//   2. En tiempo real con amigos → salas por código/QR (no puntúa: es privado)
//   3. Duelo → reto asíncrono sobre el mismo tablero
//   4. Amigos → tu lista y retos entre vosotros
//
// Recorrido guiado: si se abre con `walkthrough: true` (lo hace MainScreen en el
// paso "Multijugador" del tour de bienvenida), corre un mini-recorrido de 4 pasos
// que señala cada tarjeta, entra en su pantalla y la explica. Al terminar cierra
// el hub (result null → MainScreen avanza) o, si el usuario pulsa "Saltar",
// cierra con 'wt_abort' para que MainScreen dé por terminado todo el tour.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/game_provider.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import '../widgets/coach_mark.dart';

/// Descripción de una tarjeta del hub (y de su paso en el recorrido guiado).
class _HubOption {
  const _HubOption({
    required this.icon,
    required this.accent,
    required this.titleKey,
    required this.descKey,
    required this.route,
  });

  final IconData icon;
  final Color accent;
  final String titleKey;
  final String descKey;
  final String route;
}

class MultiplayerHubScreen extends StatefulWidget {
  const MultiplayerHubScreen({super.key, this.walkthrough = false});

  /// Arranca el mini-recorrido guiado sobre las 4 tarjetas.
  final bool walkthrough;

  @override
  State<MultiplayerHubScreen> createState() => _MultiplayerHubScreenState();
}

class _MultiplayerHubScreenState extends State<MultiplayerHubScreen> {
  // Contra desconocidos primero: es el modo competitivo (mueve ELO).
  static const List<_HubOption> _options = [
    _HubOption(
      icon: Icons.public_rounded,
      accent: AppColors.secondary,
      titleKey: 'mmHubTitle',
      descKey: 'mmHubDesc',
      route: '/matchmaking-config',
    ),
    _HubOption(
      icon: Icons.wifi_tethering_rounded,
      accent: AppColors.primary,
      titleKey: 'duel_hub_realtime_title',
      descKey: 'duel_hub_realtime_desc',
      route: '/multiplayer-menu',
    ),
    _HubOption(
      icon: Icons.sports_kabaddi_rounded,
      accent: AppColors.accent,
      titleKey: 'duel_hub_duel_title',
      descKey: 'duel_hub_duel_desc',
      route: '/duel-inbox',
    ),
    _HubOption(
      icon: Icons.group_rounded,
      accent: AppColors.pink,
      titleKey: 'friendsTitle',
      descKey: 'friendsHubDesc',
      route: '/friends',
    ),
  ];

  // Una clave por tarjeta: es donde el CoachMark planta el foco verde.
  final List<GlobalKey> _cardKeys =
      List.generate(_options.length, (_) => GlobalKey());

  /// Recorrido guiado activo (solo si se abrió con walkthrough:true).
  late final bool _wtActive = widget.walkthrough;

  /// Tarjeta señalada ahora mismo (0..3).
  int _wtCard = 0;

  /// Sala de una partida puntuable en curso que dejamos a medias: se ofrece
  /// reconectar. null = no hay ninguna.
  String? _rejoinable;

  @override
  void initState() {
    super.initState();
    // No estorbamos al recorrido guiado: solo miramos el reenganche fuera de él.
    if (!_wtActive) _checkRejoinable();
  }

  Future<void> _checkRejoinable() async {
    final code = await GameProvider.getRejoinableRoom();
    if (mounted) setState(() => _rejoinable = code);
  }

  Future<void> _rejoin(String roomCode) async {
    final auth = context.read<AuthProvider>();
    final game = context.read<GameProvider>();
    final playerId = auth.playerId;
    if (playerId == null) return;
    try {
      await game.attachToMatchedRoom(roomCode, playerId);
      if (!mounted) return;
      Navigator.pushNamed(context, '/game', arguments: roomCode);
    } catch (e) {
      // La sala ya no existe: limpiamos y quitamos el banner.
      await GameProvider.clearRejoinable();
      if (mounted) setState(() => _rejoinable = null);
    }
  }

  /// El usuario entró en la pantalla destino: la burbuja del hub se aparta.
  bool _wtEntering = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradientFor(context),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // ── Cabecera ──────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back,
                              color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Expanded(
                          child: Text(
                            l10n.translate('multiplayerButton'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Banner de reconexión: hay una partida puntuable a medias.
                  if (_rejoinable != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _rejoin(_rejoinable!),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: AppColors.secondary.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: AppColors.secondary, width: 1.5),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.wifi_tethering_rounded,
                                    color: AppColors.secondary),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    l10n.translate('mmReconnectBanner'),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Text(
                                  l10n.translate('mmReconnectAction'),
                                  style: const TextStyle(
                                    color: AppColors.secondary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded,
                                    color: AppColors.secondary),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (int i = 0; i < _options.length; i++) ...[
                            if (i > 0) const SizedBox(height: 20),
                            _HubCard(
                              key: _cardKeys[i],
                              icon: _options[i].icon,
                              accent: _options[i].accent,
                              title: l10n.translate(_options[i].titleKey),
                              subtitle: l10n.translate(_options[i].descKey),
                              onTap: () =>
                                  Navigator.pushNamed(context, _options[i].route),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Recorrido guiado: foco verde + burbuja sobre la tarjeta actual.
          if (_wtActive && !_wtEntering)
            CoachMark(
              key: ValueKey('wt_hub_$_wtCard'),
              targetKey: _cardKeys[_wtCard],
              title: l10n.translate(_options[_wtCard].titleKey),
              message: l10n.translate(_options[_wtCard].descKey),
              stepNumber: _wtCard + 1,
              totalSteps: _options.length,
              onTargetTap: () => _wtEnterCard(_wtCard),
              onNext: _wtNextCard,
              onSkip: _wtAbort,
            ),
        ],
      ),
    );
  }

  /// Entra en la pantalla destino de la tarjeta i, muestra encima una capa que
  /// la explica y, al cerrarla, vuelve al hub y pasa a la siguiente tarjeta.
  Future<void> _wtEnterCard(int i) async {
    setState(() => _wtEntering = true);
    final nav = Navigator.of(context);
    final l10n = AppLocalizations.of(context);

    // Empujamos la pantalla destino (la cerramos nosotros al volver).
    unawaited(nav.pushNamed(_options[i].route));

    // Y encima, la capa translúcida que la explica.
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      barrierLabel: 'wt',
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (ctx, _, __) => _WtDestOverlay(
        title: l10n.translate(_options[i].titleKey),
        message: l10n.translate(_options[i].descKey),
        hint: l10n.translate('wtHubDestHint'),
        nextLabel: l10n.translate('wtNext'),
        onNext: () => Navigator.of(ctx).pop(),
      ),
    );

    if (!mounted) return;
    // Cerrar la pantalla destino que dejamos abajo.
    if (nav.canPop()) nav.pop();
    setState(() => _wtEntering = false);
    _wtNextCard();
  }

  void _wtNextCard() {
    if (_wtCard >= _options.length - 1) {
      // Terminado el sub-recorrido: cerrar el hub. MainScreen avanzará a Logros.
      Navigator.of(context).pop();
    } else {
      setState(() => _wtCard += 1);
    }
  }

  /// "Saltar": abandona el recorrido entero (lo cierra también MainScreen).
  void _wtAbort() => Navigator.of(context).pop('wt_abort');
}

class _HubCard extends StatelessWidget {
  const _HubCard({
    super.key,
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, size: 40, color: Colors.white),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
          ],
        ),
      ),
    );
  }
}

/// Capa que se dibuja sobre la pantalla destino durante el recorrido para
/// explicarla. Deja ver la pantalla por detrás (barrera translúcida) y ancla
/// una tarjeta al pie con la explicación y el botón de "Siguiente".
class _WtDestOverlay extends StatelessWidget {
  const _WtDestOverlay({
    required this.title,
    required this.message,
    required this.hint,
    required this.nextLabel,
    required this.onNext,
  });

  final String title;
  final String message;
  final String hint;
  final String nextLabel;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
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
                      const Icon(Icons.visibility_rounded,
                          color: AppColors.secondary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          title,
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
                    message,
                    style: TextStyle(
                      color: AppColors.textSecondaryFor(context),
                      fontSize: 14,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    hint,
                    style: const TextStyle(
                      color: AppColors.secondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: onNext,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        foregroundColor: const Color(0xFF0F172A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        nextLabel,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
