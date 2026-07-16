// screens/match_intro_screen.dart
// Presentación de los dos rivales antes de una partida emparejada.
//
// Se cuela entre la búsqueda y la partida: sin ella, encontrar rival te tiraba
// directo al tablero y nunca llegabas a ver contra quién juegas.
//
// El ANFITRIÓN es quien arranca la partida, y lo hace al acabar la cuenta atrás,
// no antes: `startMultiplayerGame` escribe `started_at` en la BD y ese sello es
// el origen del cronómetro de los dos jugadores. Arrancarla al entrar aquí les
// comería del reloj los segundos de la cuenta atrás.
//
// El invitado no espera a nada: cuenta los mismos segundos y entra. Si llega
// antes de que la ronda exista, GameScreen ya enseña su propio "cargando" y la
// recoge por Realtime — el mismo camino que ya usaba.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/game_provider.dart';
import '../services/audio_service.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import '../widgets/avatar_widget.dart';

class MatchIntroScreen extends StatefulWidget {
  const MatchIntroScreen({
    super.key,
    required this.roomCode,
    required this.isHost,
    required this.opponentName,
    required this.opponentAvatar,
    required this.opponentElo,
  });

  final String roomCode;

  /// Sólo el anfitrión arranca la partida al terminar la cuenta atrás.
  final bool isHost;

  final String opponentName;
  final String opponentAvatar;
  final int opponentElo;

  @override
  State<MatchIntroScreen> createState() => _MatchIntroScreenState();
}

class _MatchIntroScreenState extends State<MatchIntroScreen>
    with TickerProviderStateMixin {
  static const int _countdownFrom = 5;

  Timer? _ticker;
  int _remaining = _countdownFrom;
  bool _launched = false;

  /// Entrada de las dos tarjetas: cada rival llega desde su lado.
  late final AnimationController _entry = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  /// Late al ritmo de la cuenta atrás: un pulso por segundo.
  late final AnimationController _beat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );

  @override
  void initState() {
    super.initState();
    _entry.forward();
    _beat.forward(from: 0);
    AudioService.playCountdown();

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _remaining--);
      if (_remaining > 0) {
        _beat.forward(from: 0);
        AudioService.playCountdown();
      } else {
        _ticker?.cancel();
        _launch();
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _entry.dispose();
    _beat.dispose();
    super.dispose();
  }

  Future<void> _launch() async {
    if (_launched) return;
    _launched = true;

    final game = context.read<GameProvider>();
    try {
      if (widget.isHost) await game.startMultiplayerGame();
    } catch (e) {
      debugPrint('MatchIntroScreen: startMultiplayerGame: $e');
      // Aun así entramos: la partida puede llegar por Realtime, y quedarse
      // clavado en la cuenta atrás sería peor que un "cargando" en el tablero.
    }
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/game', arguments: widget.roomCode);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();

    // Atrás no vale: la sala ya existe con los dos dentro y el rival está
    // esperando. Quien quiera irse, que salga desde la propia partida (ahí
    // `leaveRoom` avisa al otro en lugar de dejarlo colgado).
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradientFor(context),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Spacer(),

                  Text(
                    l10n.translate('mmIntroFound'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),

                  Row(
                    children: [
                      Expanded(
                        child: _PlayerCard(
                          animation: _entry,
                          fromLeft: true,
                          name: auth.displayName ?? auth.playerName ?? '—',
                          avatar: auth.avatar ?? 'Avatar_1',
                          accent: AppColors.secondary,
                          label: l10n.translate('mmIntroYou'),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: ScaleTransition(
                          scale: CurvedAnimation(
                            parent: _entry,
                            curve: const Interval(0.55, 1, curve: Curves.elasticOut),
                          ),
                          child: const Text(
                            'VS',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: _PlayerCard(
                          animation: _entry,
                          fromLeft: false,
                          name: widget.opponentName,
                          avatar: widget.opponentAvatar,
                          accent: AppColors.pink,
                          label: 'ELO ${widget.opponentElo}',
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),

                  Text(
                    l10n.translate('mmIntroStartsIn'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 15,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),

                  ScaleTransition(
                    scale: Tween<double>(begin: 1.35, end: 1.0).animate(
                      CurvedAnimation(parent: _beat, curve: Curves.easeOutBack),
                    ),
                    child: Container(
                      width: 96,
                      height: 96,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.12),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.4),
                          width: 3,
                        ),
                      ),
                      child: Text(
                        '${_remaining > 0 ? _remaining : 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 46,
                          fontWeight: FontWeight.w900,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),

                  const Spacer(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tarjeta de un rival: avatar, nombre y una línea de apoyo (tú / ELO).
class _PlayerCard extends StatelessWidget {
  const _PlayerCard({
    required this.animation,
    required this.fromLeft,
    required this.name,
    required this.avatar,
    required this.accent,
    required this.label,
  });

  final Animation<double> animation;
  final bool fromLeft;
  final String name;
  final String avatar;
  final Color accent;
  final String label;

  @override
  Widget build(BuildContext context) {
    final slide = Tween<Offset>(
      begin: Offset(fromLeft ? -1.2 : 1.2, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));

    return SlideTransition(
      position: slide,
      child: FadeTransition(
        opacity: animation,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: accent, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.45),
                    blurRadius: 18,
                  ),
                ],
              ),
              child: AvatarWidget(avatar: avatar, size: 80),
            ),
            const SizedBox(height: 12),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
