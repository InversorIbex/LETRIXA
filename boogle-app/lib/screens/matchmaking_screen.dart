// screens/matchmaking_screen.dart
// Búsqueda de rival para el multijugador en tiempo real contra desconocidos.
//
// Sondea al servidor cada 1,5 s. Tres desenlaces:
//   • Rival humano  → la sala ya existe: nos enganchamos y a jugar.
//   • Bot (8 s sin nadie) → partida local contra BotEngine, puntuable igual.
//   • Cancelar → fuera de la cola.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/game_room.dart';
import '../providers/auth_provider.dart';
import '../providers/game_provider.dart';
import '../services/game_limit_service.dart';
import '../services/matchmaking_service.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import '../widgets/avatar_widget.dart';
import 'bot_game_screen.dart';
import 'match_intro_screen.dart';

class MatchmakingScreen extends StatefulWidget {
  const MatchmakingScreen({
    super.key,
    this.boardSize = 4,
    this.rounds = 5,
  });

  final int boardSize;

  /// Rondas de la partida. Solo empareja con quien haya pedido las mismas: la
  /// sala tiene un único `total_rounds` (ver migración 035).
  final int rounds;

  @override
  State<MatchmakingScreen> createState() => _MatchmakingScreenState();
}

class _MatchmakingScreenState extends State<MatchmakingScreen>
    with SingleTickerProviderStateMixin {
  Timer? _poller;
  Timer? _ticker;
  late final AnimationController _pulse;

  int _elapsed = 0;
  bool _busy = false;      // hay un sondeo en vuelo
  bool _resolved = false;  // ya hay rival: no seguir sondeando
  String? _error;
  bool _limitReached = false;

  /// Hay una oferta de formato cruzado en pantalla. Mientras se decide NO se
  /// sondea: el servidor mete bot a los 8 s y no vamos a arrancarle la partida
  /// de las manos a alguien que está leyendo si quiere jugarla.
  bool _deciding = false;

  /// Ofertas ya rechazadas. Van al servidor en cada sondeo para que no repita
  /// la misma propuesta cada segundo y medio.
  final Set<String> _declined = {};

  /// El servidor nos ha RESERVADO: hay un humano decidiendo si se pasa a nuestra
  /// partida (on_hold del status 'waiting'). Mientras dure, el cliente NO se
  /// rinde a un bot —ni por el fallback de 12 s ni tras un error—, porque el
  /// force-bot no pasa por find_match y se saltaría la reserva del servidor.
  bool _onHold = false;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _start();
  }

  Future<void> _start() async {
    // El emparejamiento crea la sala EN SERVIDOR, así que no pasa por
    // GameProvider.createRoom y se saltaría el límite diario de partidas de las
    // cuentas free. Hay que comprobarlo aquí explícitamente.
    final auth = context.read<AuthProvider>();
    final playerId = auth.playerId;
    if (playerId != null &&
        !await GameLimitService.canCreateGame(playerId, auth.isPremium)) {
      if (mounted) setState(() => _limitReached = true);
      return;
    }

    if (!mounted) return;

    // Un contador visible hace la espera mucho más llevadera que un spinner mudo.
    // No corre mientras se está DECIDIENDO una oferta: el tiempo de leer el
    // diálogo no debe empujar al jugador hacia el bot (fallback de cliente a los
    // 12 s); si rechaza, sigue buscando desde donde estaba.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !_deciding) setState(() => _elapsed++);
    });

    _poll();
    _poller = Timer.periodic(MatchmakingService.pollInterval, (_) => _poll());
  }

  /// Una partida emparejada (contra humano o contra bot) consume cupo diario,
  /// igual que crear una sala.
  Future<void> _consumeQuota() async {
    final auth = context.read<AuthProvider>();
    final playerId = auth.playerId;
    if (playerId == null) return;
    await GameLimitService.incrementCount(playerId, auth.isPremium);
  }

  @override
  void dispose() {
    _poller?.cancel();
    _ticker?.cancel();
    _pulse.dispose();
    // Si el usuario se va (atrás, cerrar app), salir de la cola: si no, otro
    // jugador se emparejaría con un fantasma y esperaría en una sala vacía.
    if (!_resolved) MatchmakingService.cancel();
    super.dispose();
  }

  /// Segundos tras los cuales el CLIENTE deja de esperar y pide bot él mismo.
  ///
  /// El servidor ya asigna bot a los 8 s por su cuenta, pero eso solo funciona
  /// si sus sondeos van bien. Si find-match está devolviendo errores (un
  /// despliegue a medias, la red del móvil), sin esto el jugador se queda mirando
  /// el contador para siempre: exactamente lo que pasó en pruebas. Aquí hay
  /// decenas de rivales de relleno esperando; nadie debe quedarse sin partida.
  static const int _clientBotFallbackSeconds = 12;

  Future<void> _poll({bool forceBot = false, String? acceptRivalId}) async {
    if (_busy || _resolved || _deciding || !mounted) return;
    _busy = true;

    // La oferta NO se pregunta aquí dentro: preguntar es esperar a que el
    // usuario conteste, y aceptar dispara otro sondeo — que se encontraría
    // `_busy` todavía en alto (este `finally` no ha corrido aún), se saldría
    // por el guardia de arriba y el "sí" no haría absolutamente nada.
    CrossFormatOffer? offer;

    try {
      final auth = context.read<AuthProvider>();
      final language = auth.language ?? auth.getLanguageOrDetect();

      // Aceptar una oferta nunca se rinde a un bot: el jugador acaba de decir
      // que sí a un humano concreto. Tampoco nos rendimos si el servidor nos
      // tiene reservados (_onHold): alguien está a punto de emparejarse con
      // nosotros y el force-bot lo arruinaría.
      final giveUp = acceptRivalId == null &&
          !_onHold &&
          (forceBot || _elapsed >= _clientBotFallbackSeconds);

      final poll = await MatchmakingService.poll(
        language: language,
        boardSize: widget.boardSize,
        rounds: widget.rounds,
        displayName: auth.displayName ?? auth.playerName ?? '—',
        avatar: auth.avatar ?? 'Avatar_1',
        forceBot: giveUp,
        acceptRivalId: acceptRivalId,
        excludeIds: _declined,
      );

      if (!mounted) return;

      // Reserva del servidor: solo llega con status 'waiting' (false en el
      // resto). Gobierna el force-bot del siguiente sondeo.
      _onHold = poll.onHold;

      if (poll.match != null) {
        _resolved = true;
        await _startHumanMatch(poll.match!);
      } else if (poll.bot != null) {
        _resolved = true;
        await _startBotMatch(poll.bot!, language);
      } else if (poll.offer != null) {
        offer = poll.offer;
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());

      // Si la búsqueda de humano está rota, al menos que el rival de relleno
      // llegue: forceBot no pasa por find_match, solo por pick_bot. Pero no si
      // estamos reservados: un humano está a punto de emparejarse con nosotros.
      if (!forceBot && !_onHold && _elapsed >= _clientBotFallbackSeconds) {
        _busy = false;
        await _poll(forceBot: true);
        return;
      }
    } finally {
      _busy = false;
    }

    if (offer != null && mounted && !_resolved) {
      await _askCrossFormat(offer);
    }
  }

  /// Hay un humano esperando, pero con otro formato. Se pregunta: cambiarle la
  /// partida a alguien sin avisar es peor que emparejarle con un bot.
  ///
  /// El que espera no ve nada de esto — la oferta solo se le hace a quien entró
  /// en la cola más tarde (ver migración 039), así que él juega lo que pidió.
  Future<void> _askCrossFormat(CrossFormatOffer offer) async {
    if (_deciding || _resolved || !mounted) return;
    setState(() => _deciding = true);
    _poller?.cancel();

    final l10n = AppLocalizations.of(context);
    final seconds = GameConfig.boardSizes[offer.boardSize] ?? 60;
    final format = l10n
        .translate('mmOfferFormat')
        .replaceAll('{board}', '${offer.boardSize}x${offer.boardSize}')
        .replaceAll('{rounds}', '${offer.rounds}')
        .replaceAll('{time}', _timeLabel(seconds));

    // Ventana de decisión acotada a 5 s. En el servidor el rival queda RESERVADO
    // (no cae a bot ni se le ofrece a otro) durante un poco más —7 s, ver
    // mm_offer_hold_seconds— para que un "sí" en el último segundo, con la
    // latencia de red, siga cayendo dentro de la reserva. Si no se contesta,
    // auto-rechazo y los dos siguen buscando.
    const decideSeconds = 5;
    Timer? autoDecline;

    final accept = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        int remaining = decideSeconds;
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            autoDecline ??= Timer.periodic(const Duration(seconds: 1), (t) {
              remaining--;
              if (remaining <= 0) {
                t.cancel();
                if (Navigator.of(ctx).canPop()) Navigator.pop(ctx, false);
              } else {
                setLocal(() {});
              }
            });
            return AlertDialog(
              title: Text(l10n.translate('mmOfferTitle')),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AvatarWidget(avatar: offer.rivalAvatar, size: 64),
                  const SizedBox(height: 12),
                  Text(
                    l10n
                        .translate('mmOfferBody')
                        .replaceAll('{name}', offer.rivalName)
                        .replaceAll('{elo}', '${offer.rivalElo}'),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      format,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    autoDecline?.cancel();
                    Navigator.pop(ctx, false);
                  },
                  // La cuenta atrás avisa de que la oferta caduca sola.
                  child: Text(
                      '${l10n.translate('mmOfferDecline')} ($remaining)'),
                ),
                ElevatedButton(
                  onPressed: () {
                    autoDecline?.cancel();
                    Navigator.pop(ctx, true);
                  },
                  child: Text(l10n.translate('mmOfferAccept')),
                ),
              ],
            );
          },
        );
      },
    );

    autoDecline?.cancel();

    if (!mounted) return;
    setState(() => _deciding = false);
    if (_resolved) return;

    if (accept == true) {
      await _poll(acceptRivalId: offer.rivalId);
      // Si el rival voló entre la oferta y el sí, `_poll` no resuelve nada: hay
      // que volver a poner el sondeo en marcha o la búsqueda se queda muerta.
      if (!mounted || _resolved) return;
      _resumePolling();
      return;
    }

    // Rechazada (o caducada): el jugador SIGUE BUSCANDO. Reiniciamos la espera
    // en el servidor sacándolo de la cola (el próximo sondeo le da alta con un
    // enqueued_at nuevo) y en el cliente poniendo el contador a cero. Sin esto,
    // como el servidor mide la espera desde el alta, el rechazante llevaría ya
    // >8 s acumulados leyendo la oferta y caería a un bot en el acto. El rival
    // rechazado queda excluido (_declined), así que la búsqueda no se eterniza:
    // los offerentes distintos se agotan y al final llega el bot igual.
    _declined.add(offer.rivalId);
    await MatchmakingService.cancel();
    if (!mounted || _resolved) return;
    setState(() => _elapsed = 0);
    _resumePolling();
  }

  void _resumePolling() {
    _poller?.cancel();
    _poller = Timer.periodic(MatchmakingService.pollInterval, (_) => _poll());
  }

  String _timeLabel(int seconds) {
    final m = seconds ~/ 60;
    final rem = seconds % 60;
    return rem == 0 ? '$m:00' : '$m:${rem.toString().padLeft(2, '0')}';
  }

  /// Rival humano: la sala YA existe con los dos dentro (la creó el servidor).
  ///
  /// Nos enganchamos a la sala y pasamos a la presentación de los dos rivales;
  /// es ELLA quien arranca la partida al acabar su cuenta atrás (si somos el
  /// anfitrión), para no gastar reloj de la primera ronda mientras se enseña.
  Future<void> _startHumanMatch(MatchFound m) async {
    _poller?.cancel();
    final game = context.read<GameProvider>();
    final auth = context.read<AuthProvider>();
    final playerId = auth.playerId;
    if (playerId == null) return;

    try {
      await _consumeQuota();
      await game.attachToMatchedRoom(m.roomCode, playerId,
          opponentElo: m.opponentElo);

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => MatchIntroScreen(
            roomCode: m.roomCode,
            isHost: m.isHost,
            opponentName: m.opponentName,
            opponentAvatar: m.opponentAvatar,
            opponentElo: m.opponentElo,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _resolved = false;
        });
      }
    }
  }

  /// Bot: partida local contra BotEngine, pero puntuable (con la mitad de peso
  /// en el ELO y sin pasar del techo de Oro; ver migración 032).
  Future<void> _startBotMatch(BotOpponent bot, GameLanguage language) async {
    _poller?.cancel();
    await _consumeQuota();
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => BotGameScreen(
          bot: bot.toBotPlayer(),
          boardSize: widget.boardSize,
          rounds: widget.rounds,
          seconds: GameConfig.boardSizes[widget.boardSize] ?? 60,
          ranked: RankedBotMatch(
            botId: bot.botId,
            botElo: bot.elo,
            language: language,
            boardSize: widget.boardSize,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();

    if (_limitReached) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(l10n.translate('mmHubTitle')),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.hourglass_empty_rounded,
                    color: Colors.white70, size: 64),
                const SizedBox(height: 16),
                Text(
                  l10n.translate('dailyLimitReached'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n
                      .translate('dailyLimitBody')
                      .replaceAll('{limit}', '${GameLimitService.freeLimit}'),
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.translate('dailyLimitHint'),
                  style: const TextStyle(color: Colors.white60, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    l10n.translate('close'),
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        // Sin tamaño explícito, el Container se encoge al ancho de su hijo (la
        // Column) y deja el fondo del Scaffold a la vista por los lados.
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradientFor(context),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),

                // Radar: el pulso comunica "estamos buscando" mejor que un texto.
                ScaleTransition(
                  scale: Tween<double>(begin: 0.85, end: 1.15).animate(
                    CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
                  ),
                  child: Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: AvatarWidget(
                        avatar: auth.avatar ?? 'Avatar_1',
                        size: 96,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                Text(
                  l10n.translate('mmSearching'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.translate('mmSearchingHint'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),

                Text(
                  '${_elapsed}s',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),

                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    l10n.translate('mmError'),
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                ],

                const Spacer(),

                TextButton(
                  onPressed: () {
                    MatchmakingService.cancel();
                    Navigator.pop(context);
                  },
                  child: Text(
                    l10n.translate('cancel'),
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
