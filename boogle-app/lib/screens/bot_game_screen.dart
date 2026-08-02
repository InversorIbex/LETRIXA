// screens/bot_game_screen.dart
// Partida del modo "Multijugador vs BOT". Tablero NxN, rondas y tiempo según la
// config. El humano forma palabras (tap o arrastre); el bot las va "encontrando"
// en paralelo (BotEngine, en isolate). Al final: estrellas + logros.
//
// Fases: intro (bocadillo de reto) → playing → roundBreak → finished.

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/bot_player.dart';
import '../models/game_room.dart';
import '../providers/auth_provider.dart';
import '../services/achievement_service.dart';
import '../services/ad_service.dart';
import '../services/audio_service.dart';
import '../services/bot_engine.dart';
import '../services/bot_progress_service.dart';
import '../services/dictionary_service.dart';
import '../services/matchmaking_service.dart';
import '../services/score_service.dart';
import '../services/score_sync_service.dart';
import '../services/stats_service.dart';
import '../services/game_service.dart';
import '../services/haptic_service.dart';
import '../utils/app_localizations.dart';
import '../utils/bot_phrases.dart';
import '../utils/bot_taunts.dart';
import '../utils/constants.dart';
import '../utils/reactions.dart';
import '../widgets/avatar_widget.dart';
import '../widgets/confetti_animation.dart';
import '../widgets/match_scoreboard.dart';
import '../widgets/reaction_bar.dart';

enum _Phase { intro, playing, roundBreak, finished }

/// Datos de una partida contra bot que PUNTÚA para la Liga.
///
/// Solo la rellena el emparejamiento (multijugador contra desconocidos), cuando
/// no aparece ningún humano en 8 s. En el modo Bot de siempre (el de escalar el
/// roster a estrellas) es null: aquello no toca el ELO.
class RankedBotMatch {
  final String botId;
  final int botElo;
  final GameLanguage language;
  final int boardSize;

  const RankedBotMatch({
    required this.botId,
    required this.botElo,
    required this.language,
    required this.boardSize,
  });
}

class BotGameScreen extends StatefulWidget {
  const BotGameScreen({
    super.key,
    required this.bot,
    required this.boardSize,
    required this.rounds,
    required this.seconds,
    this.ranked,
  });

  final BotPlayer bot;
  final int boardSize;
  final int rounds;
  final int seconds;

  /// Si viene, la partida puntúa para la Liga y NO cuenta para la progresión
  /// del modo Bot (estrellas, puntos de combate, logros de bot): son dos
  /// sistemas distintos y mezclarlos ensuciaría ambos.
  final RankedBotMatch? ranked;

  @override
  State<BotGameScreen> createState() => _BotGameScreenState();
}

class _BotGameScreenState extends State<BotGameScreen> {
  final GlobalKey _boardKey = GlobalKey();

  _Phase _phase = _Phase.intro;
  SelectionMode _selectionMode = SelectionMode.tap;
  GameLanguage _language = GameLanguage.es;

  int _round = 1;
  List<List<String>> _board = [];
  List<Map<String, int>> _currentPath = [];
  Set<String> _visitedCells = {};
  String? _currentWord;
  final List<String> _foundWords = []; // de la ronda actual (lowercase)
  bool _isValidating = false;
  bool _isValidWord = false;
  bool _isDuplicate = false;
  bool _isDragging = false;

  int _humanRoundScore = 0;
  int _humanTotal = 0;
  int _botTotal = 0;

  // Palabras acumuladas de toda la partida (para mostrarlas al final).
  final List<String> _humanWords = [];
  final List<String> _botWords = [];
  bool _showConfetti = false;

  int _timeRemaining = 0;
  Timer? _timer;
  Timer? _autoTimer;
  BotEngine? _engine;

  // Resultado final
  // ELO tras una partida PUNTUABLE (solo en el modo emparejamiento).
  int? _rankedElo;
  int _rankedEloDelta = 0;
  int _earnedStars = 0;
  int _earnedBattlePoints = 0; // puntos de combate ganados en la partida
  bool _leveledUp = false; // ¿la partida ha hecho subir de nivel al bot?
  int _newBattleLevel = 0; // nivel alcanzado tras la partida
  String _taunt = '';
  String _roundPhrase = ''; // bocadillo entre rondas
  String _endPhrase = ''; // bocadillo al terminar
  String _humanAvatar = ''; // avatar del jugador (para los marcadores visuales)

  // ── Reacciones (solo en partida de emparejamiento) ────────────────────────
  // El rival se presenta como un jugador más, así que nada de bocadillos de
  // bot: se comunica con los mismos 5 emojis que tiene el humano.
  ReactionKind? _myReaction;
  int _myReactionStamp = 0;
  ReactionKind? _oppReaction;
  int _oppReactionStamp = 0;
  final Random _rng = Random();

  /// Partida del emparejamiento: el rival debe parecer una persona.
  bool get _isRanked => widget.ranked != null;

  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _init();
    }
  }

  Future<void> _init() async {
    final auth = context.read<AuthProvider>();
    _language = auth.language ?? auth.getLanguageOrDetect();
    final prefs = await SharedPreferences.getInstance();
    final modeIndex = prefs.getInt('selection_mode') ?? 0;
    if (!mounted) return;
    setState(() {
      _selectionMode = SelectionMode.values[modeIndex];
      if (!_isRanked) _taunt = BotTaunts.random(widget.bot, _language);
      _humanAvatar = auth.avatar ?? '';
    });
    // Cargar el diccionario durante la intro para que isValidWord (síncrono)
    // funcione desde el primer intento (si no, devuelve false mientras carga).
    await DictionaryService.initializeLanguage(_language);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _autoTimer?.cancel();
    _replyTimer?.cancel();
    _engine?.dispose();
    AudioService.stopBackground();
    AudioService.stopAll();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Reacciones
  // ---------------------------------------------------------------------------
  Timer? _replyTimer;

  void _sendReaction(ReactionKind kind) {
    setState(() {
      _myReaction = kind;
      _myReactionStamp++;
    });
    // El rival contesta a veces, no siempre: contestar SIEMPRE, y al instante,
    // es justo lo que delataría que no hay una persona al otro lado.
    if (_rng.nextDouble() < 0.65) {
      _replyTimer?.cancel();
      _replyTimer = Timer(
        Duration(milliseconds: 900 + _rng.nextInt(2600)),
        () => _receiveReaction(
          ReactionKind.values[_rng.nextInt(ReactionKind.values.length)],
        ),
      );
    }
  }

  void _receiveReaction(ReactionKind kind) {
    if (!mounted) return;
    setState(() {
      _oppReaction = kind;
      _oppReactionStamp++;
    });
  }

  /// Botonera + burbujas de las reacciones (intro y descanso entre rondas).
  Widget _reactionsPanel() {
    return Column(
      children: [
        SizedBox(
          height: 40,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ReactionBubble(
                reaction: _oppReaction,
                stamp: _oppReactionStamp,
              ),
              ReactionBubble(
                reaction: _myReaction,
                stamp: _myReactionStamp,
                alignRight: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Center(child: ReactionBar(onSend: _sendReaction)),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Ciclo de ronda
  // ---------------------------------------------------------------------------
  void _startRound(int n) {
    _engine?.dispose();
    final board = GameService.generateBoard(widget.boardSize, _language);
    final engine = BotEngine(widget.bot);

    setState(() {
      if (n == 1) {
        _humanTotal = 0;
        _botTotal = 0;
        _humanWords.clear();
        _botWords.clear();
        _showConfetti = false;
      }
      _round = n;
      _board = board;
      _currentPath = [];
      _visitedCells = {};
      _currentWord = null;
      _foundWords.clear();
      _humanRoundScore = 0;
      _isValidating = false;
      _isValidWord = false;
      _timeRemaining = widget.seconds;
      _engine = engine;
      _phase = _Phase.playing;
    });

    // El humano puede empezar al instante; el bot "piensa" en un isolate y
    // empieza a encontrar palabras en cuanto el pool está listo (~1-2s).
    engine.prepare(board, _language).then((_) {
      if (!mounted || _engine != engine) return;
      engine.start(roundSeconds: widget.seconds);
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_timeRemaining <= 1) {
        _endRound();
      } else {
        setState(() => _timeRemaining--);
        // Tic de aviso en los últimos 5 segundos (5, 4, 3, 2, 1).
        if (_timeRemaining >= 1 && _timeRemaining <= 5) {
          AudioService.playCountdown();
        }
      }
    });
  }

  void _endRound() {
    _timer?.cancel();
    _autoTimer?.cancel();
    final botScore = _engine?.score.value ?? 0;
    _engine?.stop();
    _humanTotal += _humanRoundScore;
    _botTotal += botScore;
    _humanWords.addAll(_foundWords.map((w) => w.toUpperCase()));
    _botWords.addAll(_engine?.foundWords.value ?? const <String>[]);

    if (_round < widget.rounds) {
      setState(() {
        if (!_isRanked) _roundPhrase = BotPhrases.round(widget.bot, _language);
        _phase = _Phase.roundBreak;
      });
      // El rival "humano" abre el descanso con una reacción de vez en cuando.
      if (_isRanked && _rng.nextDouble() < 0.5) {
        _replyTimer?.cancel();
        _replyTimer = Timer(
          Duration(milliseconds: 1200 + _rng.nextInt(2000)),
          () => _receiveReaction(
            ReactionKind.values[_rng.nextInt(ReactionKind.values.length)],
          ),
        );
      }
    } else {
      _endMatch();
    }
  }

  Future<void> _endMatch() async {
    final won = _humanTotal > _botTotal;
    final stars =
        BotPlayer.starsFor(humanScore: _humanTotal, botScore: _botTotal);
    _earnedStars = stars;
    // El bot gana cuando NO gana el humano y no hay empate.
    if (!_isRanked) {
      _endPhrase = BotPhrases.end(widget.bot, _language,
          botWon: _botTotal > _humanTotal);
    }

    // IMPORTANTE: mostrar la pantalla de resultado YA. La persistencia, los
    // logros y el audio van DESPUÉS y envueltos en try/catch para que un fallo
    // en cualquiera de ellos no impida nunca que se vea el resultado final.
    if (!mounted) return;
    setState(() {
      _phase = _Phase.finished;
      _showConfetti = won;
    });

    // ── Estadísticas del jugador ───────────────────────────────────────────
    // Va ANTES del reparto ranked/no-ranked porque cuenta en los dos: las
    // palabras que encuentras contra un bot son palabras que has encontrado, y
    // sin esto no sumaban en el perfil (ni en el nivel, ni en los logros de
    // palabras) — el modo Bot llevaba desde su estreno sin registrar nada.
    try {
      await StatsService.updateMultiplayerStats(
        wordsFound: _humanWords.length,
        totalScore: _humanTotal,
        won: won,
        boardSize: widget.boardSize,
      );
      for (final w in _humanWords) {
        await StatsService.saveWordToHistory(w);
      }
    } catch (e) {
      debugPrint('BotGame stats error: $e');
    }

    // ── Partida puntuable (emparejamiento) ────────────────────────────────
    // Registra el resultado y aplica el ELO. Sustituye por completo a la
    // progresión del modo Bot: esta partida no da estrellas ni puntos de
    // combate contra un bot del roster, porque el rival no es de ese roster.
    final ranked = widget.ranked;
    if (ranked != null) {
      try {
        final result = await MatchmakingService.reportBotMatch(
          botId: ranked.botId,
          botElo: ranked.botElo,
          myScore: _humanTotal,
          botScore: _botTotal,
          language: ranked.language,
          boardSize: ranked.boardSize,
        );
        if (mounted) {
          setState(() {
            _rankedElo = result.elo;
            _rankedEloDelta = result.eloDelta;
          });
        }
      } catch (e) {
        debugPrint('BotGame ranked report error: $e');
      }
      // También es una partida contra bot: cuenta para el mismo contador que
      // el modo Bot del roster (no para el de multijugador, que lo lleva la
      // pantalla de resultados y aquí no se pasa por ella).
      await _maybeShowInterstitial();
      return;
    }

    // ── Puntos de ranking global ───────────────────────────────────────────
    // El modo Bot del roster no registra partida en `matches` (no mueve ELO, a
    // propósito: dos amigos no pueden farmear liga contra bots), pero SÍ suma
    // puntos de temporada: hasta ahora una tarde entera contra bots no dejaba
    // ni rastro en el ranking, y el jugador nuevo no aparecía por ningún lado.
    // La ruta ranked (arriba) no pasa por aquí: esa ya cobra en servidor con el
    // trigger de la migración 038, y pagarla también aquí sería doble.
    try {
      final botScore = ScoreService.calculateBotScore(
        words: _humanWords,
        won: won,
      );
      final prefs = await SharedPreferences.getInstance();
      final playerId = prefs.getString('player_id') ?? '';
      // `.name` y no `.localeCode`: en `daily_scores` y en `public_players` el
      // idioma se guarda con el nombre del enum ('enUS', 'ptBR'), que es lo que
      // hay en `player_language` y lo que consulta el ranking. Mandar 'en_US'
      // crearía una fila que ningún ranking mira.
      final language = _language.name;
      if (playerId.isNotEmpty) {
        // multiWins queda a 0: las victorias que cuentan en el servidor son
        // contra personas; la victoria contra el bot ya se guarda en las stats
        // locales y en BotProgressService.
        unawaited(ScoreSyncService.syncImmediately(
          playerId: playerId,
          language: language,
          score: PendingScore(multiPts: botScore),
        ));
      } else {
        await ScoreService.addMultiScore(
            pts: botScore, won: false, language: language);
      }
    } catch (e) {
      debugPrint('BotGame score sync error: $e');
    }

    // Persistencia + logros (no debe romper la pantalla final).
    try {
      if (won) await BotProgressService.incrementWins();
      await BotProgressService.recordResult(widget.bot.id, stars, won: won);

      // Puntos de combate (sistema de nivel por bot). Comparamos el nivel antes
      // y después para detectar si la partida hizo subir de nivel.
      final beforePts = (await BotProgressService.getPoints())[widget.bot.id] ?? 0;
      final pts = BotBattleLevel.pointsForResult(
          won: won, draw: _humanTotal == _botTotal, stars: stars);
      final afterPts = await BotProgressService.addBattlePoints(widget.bot.id, pts);
      final beforeLevel = BotBattleLevel.fromPoints(beforePts).level;
      final afterLevel = BotBattleLevel.fromPoints(afterPts).level;
      if (mounted) {
        setState(() {
          _earnedBattlePoints = pts;
          _newBattleLevel = afterLevel;
          _leveledUp = afterLevel > beforeLevel;
          // Celebrar también la subida de nivel, aunque se pierda la partida.
          if (_leveledUp) _showConfetti = true;
        });
      }

      final all = await BotProgressService.getAll();
      final totalWins = await BotProgressService.totalWins();
      final distinctDefeated = all.values.where((s) => s > 0).length;
      final totalStars = all.values.fold(0, (a, b) => a + b);
      final expertIds =
          BotPlayer.byLevel(BotLevel.expert).map((b) => b.id).toSet();
      final beatExpert =
          all.entries.any((e) => expertIds.contains(e.key) && e.value > 0);
      final gotThreeStars = all.values.any((s) => s >= 3);

      await AchievementService.checkBotAchievements(
        totalBotWins: totalWins,
        distinctDefeated: distinctDefeated,
        totalStars: totalStars,
        beatExpertBot: beatExpert,
        gotThreeStars: gotThreeStars,
      );
    } catch (e) {
      debugPrint('BotGame _endMatch progress/achievements error: $e');
    }

    // Festejo si gana el humano; sonido de fin si pierde.
    try {
      if (won) {
        await HapticService.success();
        await AudioService.playBackground('victory');
      } else if (_humanTotal < _botTotal) {
        await AudioService.play('game_over');
      }
    } catch (e) {
      debugPrint('BotGame _endMatch audio error: $e');
    }

    await _maybeShowInterstitial();
  }

  /// Intersticial cada 5 partidas contra bot (solo FREE). El contador es
  /// persistente y ACUMULA entre sesiones y días: cinco partidas repartidas en
  /// una semana disparan el anuncio igual que cinco seguidas.
  ///
  /// Va después del sonido de fin para no pisar el festejo, y respeta el hueco
  /// mínimo global entre intersticiales que impone AdService.
  Future<void> _maybeShowInterstitial() async {
    if (!mounted) return;
    if (context.read<AuthProvider>().isPremium) return;
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    await AdService.maybeShowInterstitialEveryN(
      counterKey: 'ad_bot_since',
      everyN: 5,
    );
  }

  // ---------------------------------------------------------------------------
  // Selección de palabras (tap)
  // ---------------------------------------------------------------------------
  void _onCellTap(int row, int col) async {
    if (_phase != _Phase.playing || _isValidating) return;
    final cellKey = '$row,$col';

    if (_currentPath.isEmpty) {
      await HapticService.light();
      await AudioService.play('tap');
      setState(() {
        _currentPath = [{'row': row, 'col': col}];
        _visitedCells = {cellKey};
        _currentWord = _board[row][col];
      });
      _scheduleAutoValidate();
      return;
    }

    final last = _currentPath.last;
    if (row == last['row'] && col == last['col']) {
      _autoTimer?.cancel();
      setState(_clearSelection);
      return;
    }

    final adj = (row - last['row']!).abs() <= 1 && (col - last['col']!).abs() <= 1;
    if (!adj) return;

    if (!_visitedCells.contains(cellKey)) {
      await HapticService.light();
      await AudioService.play('tap');
      setState(() {
        _currentPath.add({'row': row, 'col': col});
        _visitedCells.add(cellKey);
        _currentWord = _pathWord();
      });
      _scheduleAutoValidate();
    } else {
      // retroceder un paso
      final idx = _currentPath.indexWhere((p) => p['row'] == row && p['col'] == col);
      if (idx == _currentPath.length - 2) {
        setState(() {
          final removed = _currentPath.removeLast();
          _visitedCells.remove('${removed['row']},${removed['col']}');
          _currentWord = _currentPath.isEmpty ? null : _pathWord();
        });
        _scheduleAutoValidate();
      }
    }
  }

  String _pathWord() => _currentPath
      .map((p) => _board[p['row']!][p['col']!])
      .join()
      .toUpperCase();

  void _clearSelection() {
    _currentPath = [];
    _visitedCells.clear();
    _currentWord = null;
  }

  void _scheduleAutoValidate() {
    _autoTimer?.cancel();
    final w = _currentWord;
    if (w != null && w.length >= GameConfig.minWordLength) {
      _autoTimer = Timer(const Duration(milliseconds: 800), () {
        if (_currentWord != null &&
            _currentWord!.length >= GameConfig.minWordLength) {
          _validateWord(_currentWord!);
        }
      });
    }
  }

  Future<void> _validateWord(String word) async {
    _autoTimer?.cancel();
    if (_isValidating) return;
    await HapticService.medium();

    final valid = DictionaryService.isValidWord(word, _language);
    final dup = _foundWords.contains(word.toLowerCase());
    final correct = valid && !dup && word.length >= GameConfig.minWordLength;

    setState(() {
      _isValidating = true;
      _isValidWord = correct;
      _isDuplicate = valid && dup; // palabra real pero ya encontrada
    });

    if (correct) {
      await AudioService.play('success');
      _foundWords.add(word.toLowerCase());
      _humanRoundScore += GameService.calculateScore(word);
    } else if (!_isDuplicate) {
      await AudioService.play('error');
    }

    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    setState(() {
      _isValidating = false;
      _isDuplicate = false;
      _clearSelection();
    });
  }

  // ---------------------------------------------------------------------------
  // Drag helpers
  // ---------------------------------------------------------------------------
  Map<String, int>? _cellFromPosition(Offset position) {
    final n = _board.length;
    final box = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return null;
    const spacing = 4.0;
    final cellSize = (box.size.width - spacing * (n - 1)) / n;
    int row = -1, col = -1;
    double acc = 0;
    for (int r = 0; r < n; r++) {
      if (position.dy >= acc && position.dy < acc + cellSize) { row = r; break; }
      acc += cellSize + spacing;
    }
    acc = 0;
    for (int c = 0; c < n; c++) {
      if (position.dx >= acc && position.dx < acc + cellSize) { col = c; break; }
      acc += cellSize + spacing;
    }
    if (row >= 0 && row < n && col >= 0 && col < n) return {'row': row, 'col': col};
    return null;
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      // Durante el juego, misma cabecera que la partida humana (game_screen):
      // AppBar con "Ronda N". Así una partida contra bot no "canta" frente a una
      // contra un humano de verdad. En el resto de fases (intro/descanso/final)
      // no hay AppBar, igual que antes.
      appBar: _phase == _Phase.playing
          ? AppBar(
              automaticallyImplyLeading: false,
              title: Text('${l10n.translate('roundNumber')} $_round'),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            )
          : null,
      body: Container(
        decoration:
            BoxDecoration(gradient: AppColors.primaryGradientFor(context)),
        child: SafeArea(
          child: ConfettiAnimation(
            shouldPlay: _showConfetti,
            child: switch (_phase) {
              _Phase.intro => _buildIntro(l10n),
              _Phase.playing => _buildPlaying(l10n),
              _Phase.roundBreak => _buildRoundBreak(l10n),
              _Phase.finished => _buildFinished(l10n),
            },
          ),
        ),
      ),
    );
  }

  Widget _botAvatar(double size) => ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.18),
        child: Image.asset(
          widget.bot.avatarAsset,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            width: size,
            height: size,
            color: Colors.white.withValues(alpha: 0.15),
            child: Icon(Icons.smart_toy_rounded,
                color: Colors.white, size: size * 0.5),
          ),
        ),
      );

  /// Avatar del jugador humano (cae a un icono si no hay avatar guardado).
  Widget _humanAvatarWidget(double size) {
    if (_humanAvatar.isEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(size * 0.18),
        ),
        child: Icon(Icons.person, color: Colors.white, size: size * 0.55),
      );
    }
    return AvatarWidget(avatar: _humanAvatar, size: size);
  }

  /// Bocadillo de cómic. Por defecto el "pico" va abajo-izquierda (apuntando a
  /// un avatar a la izquierda, como en roundBreak/final). Con [tailTop] el pico
  /// va arriba (apuntando a un avatar situado encima, como en la intro) y con
  /// [center] el bocadillo y el pico se centran.
  Widget _speechBubble(String text, {bool tailTop = false, bool center = false}) {
    final tail = Padding(
      padding: EdgeInsets.only(left: center ? 0 : 22),
      child: Transform.rotate(
        angle: tailTop ? 3.14159 : 0,
        child: ClipPath(
          clipper: _BubbleTailClipper(),
          child: Container(width: 18, height: 10, color: Colors.white),
        ),
      ),
    );
    final bubble = Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        text,
        textAlign: center ? TextAlign.center : TextAlign.start,
        style: const TextStyle(
          color: Color(0xFF0F172A),
          fontSize: 15,
          height: 1.3,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: tailTop ? [tail, bubble] : [bubble, tail],
    );
  }

  /// Banner dorado animado (pop elástico) que anuncia la subida de nivel.
  Widget _levelUpBadge(AppLocalizations l10n) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 650),
      curve: Curves.elasticOut,
      builder: (context, t, child) =>
          Transform.scale(scale: t.clamp(0.0, 1.2), child: child),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFE082), Color(0xFFFFB300)],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFD54F).withValues(alpha: 0.6),
              blurRadius: 16,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.arrow_upward_rounded,
                color: Color(0xFF0F172A), size: 20),
            const SizedBox(width: 6),
            Text(
              '${l10n.translate('botLevelUp')}  ${l10n.translate('botLevel')} $_newBattleLevel',
              style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 16,
                  fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntro(AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _botAvatar(130),
            const SizedBox(height: 16),
            Text(
              widget.bot.localizedName(_language),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            if (_isRanked)
              _reactionsPanel()
            else
              _speechBubble(_taunt.isEmpty ? '...' : _taunt,
                  tailTop: true, center: true),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: () => _startRound(1),
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(l10n.translate('botStart'),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: const Color(0xFF0F172A),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaying(AppLocalizations l10n) {
    final minutes = _timeRemaining ~/ 60;
    final secs = _timeRemaining % 60;
    return Column(
      children: [
        // Reloj — mismo bloque grande que la partida humana (game_screen): caja
        // rellena que pasa a rojo en los últimos 10 s. La ronda va en el AppBar.
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _timeRemaining <= 10 ? AppColors.error : AppColors.primary,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.timer, color: Colors.white, size: 28),
              const SizedBox(width: 12),
              Text(
                '$minutes:${secs.toString().padLeft(2, '0')}',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        // Marcador humano vs bot
        _buildScoreboard(l10n),
        // Palabra actual
        SizedBox(
          height: 32,
          child: Center(
            child: Text(
              _currentWord ?? '',
              style: TextStyle(
                color: _isValidating
                    ? (_isValidWord
                        ? AppColors.success
                        : (_isDuplicate ? Colors.orange.shade400 : AppColors.error))
                    : Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ),
        ),
        // Tablero
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: AspectRatio(aspectRatio: 1, child: _buildBoard()),
            ),
          ),
        ),
      ],
    );
  }

  /// Marcador humano vs bot. El aspecto vive en MatchScoreboard, compartido con
  /// la partida humana (game_screen), para que las dos pantallas no divergan. El
  /// lado del bot se actualiza en vivo (score + palabras del BotEngine).
  Widget _buildScoreboard(AppLocalizations l10n) {
    final engine = _engine;
    if (engine == null) {
      return _scoreboardCard(_humanRoundScore, _foundWords.length, 0, 0);
    }
    return AnimatedBuilder(
      animation: Listenable.merge([engine.score, engine.foundWords]),
      builder: (_, __) => _scoreboardCard(
        _humanRoundScore,
        _foundWords.length,
        engine.score.value,
        engine.foundWords.value.length,
      ),
    );
  }

  Widget _scoreboardCard(
    int humanPoints,
    int humanWords,
    int botPoints,
    int botWords,
  ) {
    final l10n = AppLocalizations.of(context);
    return MatchScoreboard(
      left: ScoreboardSide(
        avatar: _borderedAvatar(_humanAvatarWidget(34), AppColors.secondary),
        name: l10n.translate('botYou'),
        accent: AppColors.secondary,
        words: humanWords,
        points: humanPoints,
      ),
      right: ScoreboardSide(
        avatar: _borderedAvatar(_botAvatar(34), AppColors.pink),
        name: widget.bot.localizedName(_language),
        accent: AppColors.pink,
        words: botWords,
        points: botPoints,
      ),
    );
  }

  /// El avatar del bot es una imagen cuadrada y el del humano un AvatarWidget;
  /// aquí les ponemos el aro del color de su lado (el equivalente al showBorder
  /// que usa el AvatarWidget de la partida humana).
  Widget _borderedAvatar(Widget avatar, Color accent) => Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: accent, width: 2),
        ),
        child: avatar,
      );

  Widget _buildBoard() {
    final grid = GridView.builder(
      key: _selectionMode == SelectionMode.tap ? _boardKey : null,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _board.length,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemCount: _board.length * _board.length,
      itemBuilder: (context, index) {
        final row = index ~/ _board.length;
        final col = index % _board.length;
        return _buildCell(row, col);
      },
    );

    if (_selectionMode == SelectionMode.tap) return grid;

    // Modo arrastre
    return Listener(
      key: _boardKey,
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) {
        if (_phase != _Phase.playing) return;
        final box = _boardKey.currentContext?.findRenderObject() as RenderBox?;
        if (box == null) return;
        final cell = _cellFromPosition(box.globalToLocal(e.position));
        if (cell == null) return;
        setState(() {
          _isDragging = true;
          _currentPath = [cell];
          _visitedCells = {'${cell['row']},${cell['col']}'};
          _currentWord = _board[cell['row']!][cell['col']!];
        });
        HapticService.light();
        AudioService.play('tap');
      },
      onPointerMove: (e) {
        if (!_isDragging || _phase != _Phase.playing) return;
        final box = _boardKey.currentContext?.findRenderObject() as RenderBox?;
        if (box == null) return;
        final cell = _cellFromPosition(box.globalToLocal(e.position));
        if (cell == null) return;
        final key = '${cell['row']},${cell['col']}';
        if (_visitedCells.contains(key) || _currentPath.isEmpty) return;
        final last = _currentPath.last;
        final rd = (cell['row']! - last['row']!).abs();
        final cd = (cell['col']! - last['col']!).abs();
        if (rd <= 1 && cd <= 1 && !(rd == 0 && cd == 0)) {
          setState(() {
            _currentPath.add(cell);
            _visitedCells.add(key);
            _currentWord = _pathWord();
          });
          HapticService.light();
          AudioService.play('tap');
        }
      },
      onPointerUp: (_) {
        if (!_isDragging) return;
        setState(() => _isDragging = false);
        final w = _currentWord;
        if (w != null && w.length >= GameConfig.minWordLength) {
          _validateWord(w);
        } else {
          setState(_clearSelection);
        }
      },
      onPointerCancel: (_) => setState(() {
        _isDragging = false;
        _clearSelection();
      }),
      child: grid,
    );
  }

  Widget _buildCell(int row, int col) {
    final letter = _board[row][col];
    final inPath = _currentPath.any((p) => p['row'] == row && p['col'] == col);

    Color cellColor;
    Color borderColor;
    if (_isValidating && inPath) {
      cellColor = _isValidWord
          ? AppColors.success
          : (_isDuplicate ? Colors.orange.shade400 : AppColors.error);
      borderColor = cellColor;
    } else if (inPath) {
      cellColor = AppColors.primary;
      borderColor = AppColors.primary;
    } else {
      cellColor = AppColors.surface;
      borderColor = Colors.grey.shade700;
    }

    final fontSize = _board.length == 4 ? 32.0 : _board.length == 5 ? 26.0 : 22.0;

    final cell = Container(
      decoration: BoxDecoration(
        color: cellColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor, width: inPath ? 3 : 2),
        boxShadow: inPath
            ? [BoxShadow(color: borderColor.withValues(alpha: 0.5), blurRadius: 8)]
            : null,
      ),
      child: Center(
        child: Text(
          letter,
          style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: Colors.white),
        ),
      ),
    );

    if (_selectionMode == SelectionMode.tap) {
      return GestureDetector(onTap: () => _onCellTap(row, col), child: cell);
    }
    return cell;
  }

  Widget _buildRoundBreak(AppLocalizations l10n) {
    final humanLeads = _humanTotal > _botTotal;
    final tie = _humanTotal == _botTotal;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${l10n.translate('botRound')} $_round/${widget.rounds}',
            style: const TextStyle(
                color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 20),
          // Duelo visual: avatar + marcador de cada uno, con "VS" en medio.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _versusColumn(
                avatar: _humanAvatarWidget(76),
                name: l10n.translate('botYou'),
                score: _humanTotal,
                color: AppColors.primary,
                leading: !tie && humanLeads,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text('VS',
                    style: TextStyle(
                        color: Colors.white70,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
              ),
              _versusColumn(
                avatar: _botAvatar(76),
                name: widget.bot.localizedName(_language),
                score: _botTotal,
                color: AppColors.accent,
                leading: !tie && !humanLeads,
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Entre rondas: reacciones si el rival es "una persona", bocadillo del
          // bot si es el modo Bot de siempre.
          if (_isRanked)
            _reactionsPanel()
          else if (_roundPhrase.isNotEmpty)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _botAvatar(48),
                const SizedBox(width: 10),
                Expanded(child: _speechBubble(_roundPhrase)),
              ],
            ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: () => _startRound(_round + 1),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(l10n.translate('botNextRound'),
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: const Color(0xFF0F172A),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Columna avatar + nombre + puntuación, con halo si va por delante.
  Widget _versusColumn({
    required Widget avatar,
    required String name,
    required int score,
    required Color color,
    required bool leading,
  }) {
    return SizedBox(
      width: 110,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: leading ? const Color(0xFFFFD54F) : Colors.transparent,
                width: 3,
              ),
              boxShadow: leading
                  ? [
                      BoxShadow(
                          color: const Color(0xFFFFD54F).withValues(alpha: 0.5),
                          blurRadius: 12)
                    ]
                  : null,
            ),
            child: avatar,
          ),
          const SizedBox(height: 8),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            '$score',
            style: TextStyle(
                color: color == AppColors.primary
                    ? Colors.white
                    : const Color(0xFFE9D5FF),
                fontSize: 26,
                fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  /// ELO tras una partida puntuable. Mientras el servidor responde se muestra un
  /// hueco (la pantalla de resultado NO espera a la red).
  ///
  /// Un delta 0 con la partida ya registrada significa que no puntuó: tope
  /// diario alcanzado, o el ELO ya está en el techo a partir del cual los bots
  /// no suben (ahí las partidas contra máquina son amistosas).
  Widget _rankedEloBadge(AppLocalizations l10n) {
    if (_rankedElo == null) {
      return const SizedBox(
        height: 44,
        width: 44,
        child: Center(
          child: SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
          ),
        ),
      );
    }

    final delta = _rankedEloDelta;
    final color = delta > 0
        ? AppColors.secondary
        : delta < 0
            ? AppColors.error
            : Colors.white70;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.military_tech_rounded,
              color: Color(0xFFFFD54F), size: 24),
          const SizedBox(width: 8),
          Text(
            'ELO $_rankedElo',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (delta != 0) ...[
            const SizedBox(width: 8),
            Text(
              delta > 0 ? '+$delta' : '$delta',
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFinished(AppLocalizations l10n) {
    final won = _humanTotal > _botTotal;
    final draw = _humanTotal == _botTotal;
    final title = draw
        ? l10n.translate('botDraw')
        : won
            ? l10n.translate('botYouWin')
            : l10n.translate('botYouLose');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              won ? Icons.emoji_events_rounded : Icons.sentiment_satisfied_rounded,
              color: won ? const Color(0xFFFFD54F) : Colors.white,
              size: 72,
            ),
            const SizedBox(height: 12),
            Text(title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            // En una partida puntuable manda el ELO: las estrellas y los puntos
            // de combate son del modo Bot (escalar el roster) y aquí no aplican.
            if (widget.ranked != null)
              _rankedEloBadge(l10n)
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  3,
                  (i) => Icon(
                    i < _earnedStars
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: const Color(0xFFFFD54F),
                    size: 44,
                  ),
                ),
              ),
            if (_leveledUp) ...[
              const SizedBox(height: 14),
              _levelUpBadge(l10n),
            ],
            if (_earnedBattlePoints > 0) ...[
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: AppColors.secondary.withValues(alpha: 0.7)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bolt_rounded,
                        color: AppColors.secondary, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '+$_earnedBattlePoints pts',
                      style: const TextStyle(
                          color: AppColors.secondary,
                          fontSize: 14,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            // Duelo visual: avatares + marcadores, con halo dorado al ganador.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _versusColumn(
                  avatar: _humanAvatarWidget(76),
                  name: l10n.translate('botYou'),
                  score: _humanTotal,
                  color: AppColors.primary,
                  leading: won,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text('VS',
                      style: TextStyle(
                          color: Colors.white70,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                ),
                _versusColumn(
                  avatar: _botAvatar(76),
                  name: widget.bot.localizedName(_language),
                  score: _botTotal,
                  color: AppColors.accent,
                  leading: !won && !draw,
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Bocadillo de despedida del bot.
            if (_endPhrase.isNotEmpty)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _botAvatar(48),
                  const SizedBox(width: 10),
                  Expanded(child: _speechBubble(_endPhrase)),
                ],
              ),
            const SizedBox(height: 16),
            _buildWordsPanel(l10n),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        Navigator.of(context).popUntil((r) => r.isFirst || r.settings.name == '/bots'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white70),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(l10n.translate('botExit')),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _replay,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: const Color(0xFF0F172A),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(l10n.translate('botPlayAgain'),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
    );
  }

  /// Panel final con las palabras encontradas por el humano y por el bot.
  Widget _buildWordsPanel(AppLocalizations l10n) {
    Widget col(String title, List<String> words, Color color) {
      final unique = words.toSet().toList()..sort();
      return Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$title (${unique.length})',
              style: TextStyle(
                  color: color, fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: unique
                  .map((w) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          w,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 11),
                        ),
                      ))
                  .toList(),
            ),
          ],
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        col(l10n.translate('botYou'), _humanWords, AppColors.primary),
        const SizedBox(width: 16),
        col(widget.bot.localizedName(_language), _botWords, AppColors.accent),
      ],
    );
  }

  void _replay() {
    AudioService.stopBackground();
    setState(() {
      _humanTotal = 0;
      _botTotal = 0;
      _earnedStars = 0;
      _showConfetti = false;
      _humanWords.clear();
      _botWords.clear();
      _phase = _Phase.intro;
      _taunt = BotTaunts.random(widget.bot, _language);
      _roundPhrase = '';
      _endPhrase = '';
      _earnedBattlePoints = 0;
      _leveledUp = false;
      _newBattleLevel = 0;
    });
  }
}

/// Pico triangular del bocadillo de cómic (apunta hacia abajo).
class _BubbleTailClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(0, size.height)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
