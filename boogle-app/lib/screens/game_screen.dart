import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../providers/auth_provider.dart';
import '../providers/game_provider.dart';
import '../models/game_room.dart';
import '../services/dictionary_service.dart';
import '../services/audio_service.dart';
import '../services/game_service.dart';
import '../services/haptic_service.dart';
import '../services/reaction_service.dart';
import '../utils/constants.dart';
import '../utils/app_localizations.dart';
import '../utils/reactions.dart';
import '../widgets/avatar_widget.dart';
import '../widgets/reaction_bar.dart';

class GameScreen extends StatefulWidget {
  final String roomId;

  const GameScreen({super.key, required this.roomId});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  final GlobalKey _boardKey = GlobalKey();

  List<Map<String, int>> _currentPath = [];
  Set<String> _visitedCells = {};
  String? _currentWord;
  final Set<String> _hintWords = {};

  bool _isValidating = false;
  bool _isValidWord = false;
  bool _isAlreadyFound = false;
  bool _isDragging = false;

  // Flags de navegación (evitan navegación doble)
  bool _hasNavigatedToBreak = false;
  bool _hasNavigatedToResults = false;

  SelectionMode _selectionMode = SelectionMode.tap;
  Timer? _autoValidationTimer;
  Timer? _shortWordHintTimer;
  GameProvider? _gameProvider;

  // Resincronizar timer al recuperar conexión (modo avión, túneles, etc.)
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  bool _wasOffline = false;

  // ── Reacciones ─────────────────────────────────────────────────────────────
  ReactionService? _reactions;
  ReactionKind? _myReaction;
  int _myReactionStamp = 0;
  ReactionKind? _oppReaction;
  int _oppReactionStamp = 0;
  bool _reactionBarOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSelectionMode();
    _listenToConnectivity();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _gameProvider = context.read<GameProvider>();
      _gameProvider!.addListener(_onGameStateChanged);

      if (_gameProvider!.currentBoard == null && _gameProvider!.currentRoom != null) {
        _gameProvider!.loadCurrentRoundForClient(widget.roomId);
      }

      final playerId = context.read<AuthProvider>().playerId;
      if (playerId != null) {
        _reactions = ReactionService(
          roomCode: widget.roomId,
          playerId: playerId,
        )..connect((kind) {
            if (!mounted) return;
            setState(() {
              _oppReaction = kind;
              _oppReactionStamp++;
            });
          });
      }
    });
  }

  void _sendReaction(ReactionKind kind) {
    setState(() {
      _myReaction = kind;
      _myReactionStamp++;
      _reactionBarOpen = false;
    });
    _reactions?.send(kind);
  }

  /// Cuando la red vuelve tras una caída (modo avión, túnel, wifi inestable)
  /// llamamos a `resyncTimer` para que el cronómetro local cuadre con el
  /// `started_at` de la BD. El Timer local sigue corriendo durante el corte
  /// pero su valor puede haber divergido respecto a otros jugadores.
  void _listenToConnectivity() {
    _connectivitySub = Connectivity()
        .onConnectivityChanged
        .listen((List<ConnectivityResult> results) {
      final isOffline = results.isEmpty || results.every((r) => r == ConnectivityResult.none);
      if (isOffline) {
        _wasOffline = true;
        return;
      }
      // Sólo actuamos cuando salimos de un estado offline previo.
      if (_wasOffline) {
        _wasOffline = false;
        final gp = _gameProvider;
        if (!mounted || gp == null) return;
        if (gp.isGameActive && !gp.isRoundBreak && !gp.isGameFinished && gp.roomCode != null) {
          debugPrint('🌐 Red restaurada → resync timer');
          gp.resyncTimer(gp.roomCode!);
        }
      }
    });
  }

  /// Escucha cambios en el estado del juego para navegar automáticamente
  void _onGameStateChanged() {
    if (!mounted) return;
    final gp = context.read<GameProvider>();

    if (gp.isGameFinished && !_hasNavigatedToResults) {
      _hasNavigatedToResults = true;
      _autoValidationTimer?.cancel();
      AudioService.stopAll();
      Navigator.pushReplacementNamed(context, '/results');
    } else if (gp.isRoundBreak && !_hasNavigatedToBreak) {
      _hasNavigatedToBreak = true;
      _autoValidationTimer?.cancel();
      AudioService.stopAll();
      Navigator.pushReplacementNamed(context, '/round-break');
    }
  }

  /// Maneja el ciclo de vida de la app (bloqueo de pantalla, etc.)
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
        AudioService.stopAll();
        _autoValidationTimer?.cancel();
        break;
      case AppLifecycleState.resumed:
        final gp = context.read<GameProvider>();
        if (gp.isGameActive && !gp.isRoundBreak && !gp.isGameFinished && gp.roomCode != null) {
          gp.resyncTimer(gp.roomCode!);
        }
        break;
      default:
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _gameProvider?.removeListener(_onGameStateChanged);
    _autoValidationTimer?.cancel();
    _shortWordHintTimer?.cancel();
    _connectivitySub?.cancel();
    _reactions?.dispose();
    AudioService.stopAll();
    super.dispose();
  }

  Future<bool> _showExitDialog() async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final l10n = AppLocalizations.of(dialogContext);
        // Acción primaria = QUEDARSE. Si el usuario pulsa el botón
        // destacado por accidente, sigue en la partida en vez de
        // abandonarla. El "Salir" queda como acción secundaria.
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          icon: const Icon(Icons.warning_amber_rounded,
              color: Colors.orange, size: 36),
          title: Text(
            l10n.translate('exitGame'),
            textAlign: TextAlign.center,
          ),
          content: Text(
            l10n.translate('exitGameWarning'),
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.spaceBetween,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.error,
              ),
              child: Text(l10n.translate('exit')),
            ),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(dialogContext, false),
              icon: const Icon(Icons.sports_esports_rounded, size: 20),
              label: Text(l10n.translate('cancel')),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 18, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  Future<void> _loadSelectionMode() async {
    final prefs = await SharedPreferences.getInstance();
    final modeIndex = prefs.getInt('selection_mode') ?? 0;
    if (!mounted) return;
    setState(() => _selectionMode = SelectionMode.values[modeIndex]);
  }

  Future<void> _toggleSelectionMode() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _selectionMode = _selectionMode == SelectionMode.tap ? SelectionMode.drag : SelectionMode.tap;
    });
    await prefs.setInt('selection_mode', _selectionMode.index);
    if (!mounted) return;
    setState(() {
      _currentPath.clear();
      _visitedCells.clear();
      _currentWord = null;
    });
    _autoValidationTimer?.cancel();
    await HapticService.light();
    if (mounted) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_selectionMode == SelectionMode.tap
            ? l10n.translate('modeTapAutoValidate')
            : l10n.translate('modeDragLetters')),
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.primary,
      ));
    }
  }

  void _onCellTap(int row, int col) async {
    final gameProvider = context.read<GameProvider>();

    if (!gameProvider.isGameActive || gameProvider.isRoundBreak ||
        gameProvider.isGameFinished || _isValidating) {
      return;
    }

    final cellKey = '$row,$col';

    if (_currentPath.isEmpty) {
      await HapticService.light();
      await AudioService.play('tap');
      setState(() {
        _currentPath = [{'row': row, 'col': col}];
        _visitedCells = {cellKey};
        _currentWord = gameProvider.currentBoard![row][col];
      });
      if (_selectionMode == SelectionMode.tap) _startAutoValidationTimer();
    } else {
      final lastCell = _currentPath.last;
      final lastRow = lastCell['row']!;
      final lastCol = lastCell['col']!;

      if (row == lastRow && col == lastCol) {
        await HapticService.light();
        _autoValidationTimer?.cancel();
        setState(() {
          _currentPath.clear();
          _visitedCells.clear();
          _currentWord = null;
        });
        return;
      }

      final rowDiff = (row - lastRow).abs();
      final colDiff = (col - lastCol).abs();
      final isAdjacent = (rowDiff <= 1 && colDiff <= 1);

      if (isAdjacent) {
        if (!_visitedCells.contains(cellKey)) {
          await HapticService.light();
          await AudioService.play('tap');
          setState(() {
            _currentPath.add({'row': row, 'col': col});
            _visitedCells.add(cellKey);
            _currentWord = _currentPath
                .map((p) => gameProvider.currentBoard![p['row']!][p['col']!])
                .join().toUpperCase();
          });
          if (_selectionMode == SelectionMode.tap) _startAutoValidationTimer();
        } else {
          final index = _currentPath.indexWhere((p) => p['row'] == row && p['col'] == col);
          if (index != -1 && index == _currentPath.length - 2) {
            await HapticService.light();
            setState(() {
              final removed = _currentPath.removeLast();
              _visitedCells.remove('${removed['row']},${removed['col']}');
              _currentWord = _currentPath.isEmpty
                  ? null
                  : _currentPath.map((p) => gameProvider.currentBoard![p['row']!][p['col']!]).join().toUpperCase();
            });
            if (_selectionMode == SelectionMode.tap && _currentWord != null) {
              _startAutoValidationTimer();
            } else {
              _autoValidationTimer?.cancel();
            }
          }
        }
      }
    }
  }

  void _startAutoValidationTimer() {
    _autoValidationTimer?.cancel();
    _shortWordHintTimer?.cancel();
    if (_currentWord != null && _currentWord!.length >= GameConfig.minWordLength) {
      _autoValidationTimer = Timer(const Duration(milliseconds: 800), () {
        if (_currentWord != null && _currentWord!.length >= GameConfig.minWordLength) {
          _validateWord(_currentWord!);
        }
      });
    } else if (_currentWord != null && _currentWord!.isNotEmpty) {
      _shortWordHintTimer = Timer(const Duration(seconds: 4), () {
        if (!mounted) return;
        if (_currentWord != null && _currentWord!.length < GameConfig.minWordLength) {
          _showShortWordHint();
        }
      });
    }
  }

  void _showShortWordHint() {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(l10n.translate('minLettersHint')),
      duration: const Duration(seconds: 2),
      behavior: SnackBarBehavior.floating,
    ));
  }

  Map<String, int>? _getCellFromPosition(Offset position) {
    final gameProvider = context.read<GameProvider>();
    final board = gameProvider.currentBoard;
    if (board == null) return null;

    final RenderBox? renderBox = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return null;

    final size = renderBox.size;
    final boardSize = board.length;
    const spacing = 4.0;
    final totalSpacing = spacing * (boardSize - 1);
    final cellSize = (size.width - totalSpacing) / boardSize;

    int row = -1, col = -1;

    double accumulatedHeight = 0;
    for (int r = 0; r < boardSize; r++) {
      if (position.dy >= accumulatedHeight && position.dy < accumulatedHeight + cellSize) {
        row = r;
        break;
      }
      accumulatedHeight += cellSize + spacing;
    }

    double accumulatedWidth = 0;
    for (int c = 0; c < boardSize; c++) {
      if (position.dx >= accumulatedWidth && position.dx < accumulatedWidth + cellSize) {
        col = c;
        break;
      }
      accumulatedWidth += cellSize + spacing;
    }

    if (row >= 0 && row < boardSize && col >= 0 && col < boardSize) {
      return {'row': row, 'col': col};
    }
    return null;
  }

  Future<void> _validateWord(String word) async {
    final gameProvider = context.read<GameProvider>();
    final authProvider = context.read<AuthProvider>();

    _autoValidationTimer?.cancel();

    final playerId = authProvider.playerId;
    if (playerId == null) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(l10n.translate('playerIdError')),
          backgroundColor: AppColors.error,
        ));
      }
      return;
    }

    await HapticService.medium();
    if (!mounted) return;

    setState(() {
      _isValidating = true;
      _isValidWord = false;
      _isAlreadyFound = false;
    });

    await Future.delayed(const Duration(milliseconds: 100));
    if (!mounted) return;

    final language = gameProvider.currentRoom?.language ?? GameLanguage.es;
    final isValid = DictionaryService.isValidWord(word, language);

    final playerWords = gameProvider.playerWords[playerId] ?? [];
    final alreadyFound = playerWords.contains(word.toLowerCase()) ||
        playerWords.contains(word.toUpperCase());

    if (isValid && !alreadyFound && word.length >= GameConfig.minWordLength) {
      await AudioService.play('success');
      await HapticService.success();
      if (!mounted) return;

      setState(() => _isValidWord = true);

      // Mostrar células en verde durante 600ms antes de limpiar
      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;

      if (!_hintWords.contains(word.toLowerCase())) {
        await gameProvider.addPlayerWord(playerId, word.toLowerCase());
      }
    } else {
      await AudioService.play('error');
      await HapticService.error();
      if (!mounted) return;

      setState(() {
        _isValidWord = false;
        _isAlreadyFound = alreadyFound;
      });

      // Mostrar células en amarillo (ya encontrada) o rojo (inválida) durante 400ms
      await Future.delayed(const Duration(milliseconds: 400));

      if (mounted) {
        final l10n = AppLocalizations.of(context);
        String message;
        if (alreadyFound) {
          message = l10n.translate('wordAlreadyFound');
        } else if (!isValid) {
          message = l10n.translate('wordInvalid');
        } else {
          message = l10n.translate('wordTooShort');
        }
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 1),
          backgroundColor: AppColors.error,
        ));
      }
    }

    if (!mounted) return;
    setState(() {
      _currentPath.clear();
      _visitedCells.clear();
      _currentWord = null;
      _isValidating = false;
      _isValidWord = false;
      _isAlreadyFound = false;
    });
  }

  void _showHint() async {
    final gameProvider = context.read<GameProvider>();
    final board = gameProvider.currentBoard;
    if (board == null) return;

    final authProvider = context.read<AuthProvider>();
    final language = gameProvider.currentRoom?.language ?? GameLanguage.es;
    final playerId = authProvider.playerId;
    if (playerId == null) return;

    // Usamos GameService.findAllPossibleWords que aplica topes por longitud
    // y corte temprano cuando se llenan las categorías. Antes había un DFS
    // exhaustivo en este fichero que en tableros 5x5/6x6 bloqueaba el hilo
    // principal varios segundos (Skipped frames).
    final wordsByLength = await GameService.findAllPossibleWords(board, language);
    if (!mounted) return;

    final playerWords = gameProvider.playerWords[playerId] ?? [];
    final allWords = <String>[
      for (final list in wordsByLength.values) ...list,
    ];
    final unfoundWords = allWords
        .where((w) =>
            !playerWords.contains(w.toLowerCase()) &&
            !playerWords.contains(w.toUpperCase()))
        .toList();

    if (unfoundWords.isEmpty) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(l10n.translate('allWordsFound')),
          backgroundColor: AppColors.success,
          duration: const Duration(seconds: 2),
        ));
      }
      return;
    }

    unfoundWords.sort((a, b) => a.length.compareTo(b.length));
    final hintWord = unfoundWords[unfoundWords.length ~/ 2];
    _hintWords.add(hintWord.toLowerCase());

    await HapticService.medium();
    await AudioService.play('tap');

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(hintWord.toUpperCase(),
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 2)),
            const SizedBox(height: 4),
            Builder(builder: (ctx) => Text(AppLocalizations.of(ctx).translate('hintNoStats'),
                style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic))),
          ],
        ),
        backgroundColor: Colors.amber.shade700,
        duration: const Duration(seconds: 5),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.watch<GameProvider>();
    final authProvider = context.watch<AuthProvider>();
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = AppColors.surfaceFor(context);

    if (gameProvider.currentBoard == null) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;
          final gp = context.read<GameProvider>();
          final nav = Navigator.of(context);
          final shouldExit = await _showExitDialog();
          if (shouldExit && mounted) { await gp.leaveRoom(); nav.pop(); }
        },
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () async {
                final gp = context.read<GameProvider>();
                final nav = Navigator.of(context);
                final shouldExit = await _showExitDialog();
                if (shouldExit && mounted) { await gp.leaveRoom(); nav.pop(); }
              },
            ),
            title: Text(l10n.translate('loading')),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          body: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final gp = context.read<GameProvider>();
        final nav = Navigator.of(context);
        final shouldExit = await _showExitDialog();
        if (shouldExit && mounted) { await gp.leaveRoom(); nav.pop(); }
      },
      child: Scaffold(
        appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () async {
                final gp = context.read<GameProvider>();
                final nav = Navigator.of(context);
                final shouldExit = await _showExitDialog();
                if (shouldExit && mounted) { await gp.leaveRoom(); nav.pop(); }
              },
            ),
            title: Text('${l10n.translate('roundNumber')} ${gameProvider.currentRound}'),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                icon: Icon(_selectionMode == SelectionMode.tap ? Icons.touch_app : Icons.swipe),
                onPressed: _toggleSelectionMode,
                tooltip: _selectionMode == SelectionMode.tap
                    ? l10n.translate('modeTapTooltip')
                    : l10n.translate('modeDragTooltip'),
              ),
              IconButton(
                icon: const Icon(Icons.lightbulb_outline),
                onPressed: _showHint,
                tooltip: l10n.translate('hint'),
              ),
              IconButton(
                icon: Icon(_reactionBarOpen
                    ? Icons.emoji_emotions
                    : Icons.emoji_emotions_outlined),
                onPressed: () =>
                    setState(() => _reactionBarOpen = !_reactionBarOpen),
                tooltip: l10n.translate('reactions'),
              ),
            ],
          ),
          body: Stack(
            children: [
              Container(
            decoration: BoxDecoration(
          gradient: AppColors.primaryGradientFor(context)),
            child: SafeArea(
              child: Column(
                children: [
                  // Timer
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: gameProvider.timeRemaining <= 10 ? AppColors.error : AppColors.primary,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10, offset: const Offset(0, 4),
                      )],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.timer, color: Colors.white, size: 28),
                        const SizedBox(width: 12),
                        Text(
                          '${gameProvider.timeRemaining ~/ 60}:${(gameProvider.timeRemaining % 60).toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Marcador de los dos rivales: quién juega, cuántas palabras
                  // lleva cada uno y cuántos puntos. Va ARRIBA, pegado al
                  // reloj, porque durante la ronda se mira de reojo entre
                  // palabra y palabra: al pie de la pantalla obligaba a apartar
                  // la vista del tablero.
                  _buildScoreboard(gameProvider, authProvider, isDark, cardBg),

                  // Tablero — Expanded para ocupar espacio central
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: _buildBoard(gameProvider),
                        ),
                      ),
                    ),
                  ),

                  // Zona de palabra actual — altura FIJA para que el tablero no se mueva
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      height: 84,
                      child: AnimatedOpacity(
                        opacity: _currentWord != null ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                          decoration: BoxDecoration(
                            color: isDark ? cardBg : Colors.white.withValues(alpha: 0.95),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.primary, width: 2),
                            boxShadow: [BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.2),
                              blurRadius: 8, offset: const Offset(0, 4),
                            )],
                          ),
                          // Children envueltos en Flexible: si en algún dispositivo
                          // (escala de fuente del sistema, idiomas con tildes
                          // altas, etc.) la altura intrínseca supera al SizedBox,
                          // los hijos se contraen en lugar de provocar
                          // "RenderFlex overflowed by N pixels on the bottom".
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: SizedBox(
                                  width: double.infinity,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.center,
                                    child: Text(
                                      _currentWord ?? '',
                                      maxLines: 1,
                                      softWrap: false,
                                      overflow: TextOverflow.fade,
                                      style: const TextStyle(
                                        fontSize: 24, fontWeight: FontWeight.bold,
                                        letterSpacing: 2, color: AppColors.primary,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ),
                              if (_selectionMode == SelectionMode.tap &&
                                  (_currentWord?.length ?? 0) >= GameConfig.minWordLength)
                                Flexible(
                                  child: Text(
                                    l10n.translate('autoValidating'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondaryFor(context),
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

              // El SELECTOR de reacción flota sobre la partida para no robarle
              // sitio al tablero, que es lo único que el jugador está mirando.
              // Cae justo bajo su botón de la barra, de donde sale.
              // Las burbujas ya no van aquí: viven en el marcador, sobre el
              // avatar de quien reacciona (ver _buildScoreboardSide).
              if (_reactionBarOpen)
                Positioned(
                  left: 20,
                  right: 20,
                  top: 8,
                  child: ReactionBar(onSend: _sendReaction, compact: true),
                ),
            ],
          ),
        ),
    );
  }

  /// Marcador de los dos jugadores, lado a lado.
  ///
  /// El rival se saca de `players` descartándome a mí, no por `isHost`: en una
  /// sala emparejada el anfitrión lo decide el servidor y aquí puedo ser
  /// cualquiera de los dos. Mientras `players` no haya llegado por Realtime,
  /// el hueco del rival se dibuja igual con un marcador a cero — así el
  /// marcador no cambia de altura al aparecer el otro y el tablero no salta.
  Widget _buildScoreboard(
    GameProvider gameProvider,
    AuthProvider authProvider,
    bool isDark,
    Color cardBg,
  ) {
    final myId = authProvider.playerId ?? '';
    final rivals = gameProvider.players.where((p) => p.id != myId);
    final opponent = rivals.isEmpty ? null : rivals.first;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? cardBg : Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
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
          Expanded(
            child: _buildScoreboardSide(
              name: authProvider.displayName ?? authProvider.playerName ?? '—',
              avatar: authProvider.avatar ?? 'Avatar_1',
              accent: AppColors.secondary,
              words: (gameProvider.playerWords[myId] ?? const []).length,
              points: gameProvider.playerScores[myId] ?? 0,
              reaction: _myReaction,
              reactionStamp: _myReactionStamp,
            ),
          ),
          Container(
            width: 2,
            height: 44,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            color: AppColors.textSecondaryFor(context).withValues(alpha: 0.25),
          ),
          Expanded(
            child: _buildScoreboardSide(
              name: opponent?.name ?? '—',
              avatar: opponent?.avatar ?? 'Avatar_1',
              accent: AppColors.pink,
              words: (gameProvider.playerWords[opponent?.id ?? ''] ?? const []).length,
              points: gameProvider.playerScores[opponent?.id ?? ''] ?? 0,
              reaction: _oppReaction,
              reactionStamp: _oppReactionStamp,
              alignRight: true,
            ),
          ),
        ],
      ),
    );
  }

  /// Un lado del marcador. La reacción se dibuja sobre el avatar de quien la
  /// manda: así se ve DE QUIÉN es sin necesidad de etiquetarla.
  Widget _buildScoreboardSide({
    required String name,
    required String avatar,
    required Color accent,
    required int words,
    required int points,
    required ReactionKind? reaction,
    required int reactionStamp,
    bool alignRight = false,
  }) {
    final l10n = AppLocalizations.of(context);

    final header = [
      Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          AvatarWidget(
            avatar: avatar,
            size: 34,
            showBorder: true,
            borderColor: accent,
          ),
          Positioned(
            bottom: -6,
            child: ReactionBubble(
              reaction: reaction,
              stamp: reactionStamp,
              alignRight: alignRight,
            ),
          ),
        ],
      ),
      const SizedBox(width: 8),
      Flexible(
        child: Text(
          name,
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
            _scoreChip(
              icon: Icons.check_circle,
              value: '$words',
              color: AppColors.success,
              tooltip: l10n.translate('words'),
            ),
            const SizedBox(width: 10),
            _scoreChip(
              icon: Icons.emoji_events,
              value: '$points',
              color: AppColors.accent,
              tooltip: l10n.translate('points'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _scoreChip({
    required IconData icon,
    required String value,
    required Color color,
    required String tooltip,
  }) {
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

  Widget _buildBoard(GameProvider gameProvider) {
    final board = gameProvider.currentBoard!;

    if (_selectionMode == SelectionMode.tap) {
      return GridView.builder(
        key: _boardKey,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: board.length, crossAxisSpacing: 4, mainAxisSpacing: 4,
        ),
        itemCount: board.length * board.length,
        itemBuilder: (context, index) {
          final row = index ~/ board.length;
          final col = index % board.length;
          return _buildCell(board, row, col);
        },
      );
    } else {
      return Listener(
        key: _boardKey,
        behavior: HitTestBehavior.opaque,
        onPointerDown: (event) {
          if (!gameProvider.isGameActive || gameProvider.isRoundBreak || gameProvider.isGameFinished) return;
          final RenderBox? renderBox = _boardKey.currentContext?.findRenderObject() as RenderBox?;
          if (renderBox == null) return;
          final localPosition = renderBox.globalToLocal(event.position);
          final cell = _getCellFromPosition(localPosition);
          if (cell != null) {
            setState(() {
              _isDragging = true;
              _currentPath = [cell];
              _visitedCells = {'${cell['row']},${cell['col']}'};
              _currentWord = board[cell['row']!][cell['col']!];
            });
            HapticService.light();
            AudioService.play('tap');
          }
        },
        onPointerMove: (event) {
          if (!_isDragging || !gameProvider.isGameActive || gameProvider.isRoundBreak) return;
          final RenderBox? renderBox = _boardKey.currentContext?.findRenderObject() as RenderBox?;
          if (renderBox == null) return;
          final localPosition = renderBox.globalToLocal(event.position);
          final cell = _getCellFromPosition(localPosition);
          if (cell == null) return;
          final cellKey = '${cell['row']},${cell['col']}';
          if (!_visitedCells.contains(cellKey) && _currentPath.isNotEmpty) {
            final lastCell = _currentPath.last;
            final rowDiff = (cell['row']! - lastCell['row']!).abs();
            final colDiff = (cell['col']! - lastCell['col']!).abs();
            if (rowDiff <= 1 && colDiff <= 1 && !(rowDiff == 0 && colDiff == 0)) {
              setState(() {
                _currentPath.add(cell);
                _visitedCells.add(cellKey);
                _currentWord = _currentPath.map((p) => board[p['row']!][p['col']!]).join().toUpperCase();
              });
              HapticService.light();
              AudioService.play('tap');
            }
          }
        },
        onPointerUp: (event) {
          if (!_isDragging) return;
          setState(() => _isDragging = false);
          if (_currentPath.length >= GameConfig.minWordLength && _currentWord != null) {
            _validateWord(_currentWord!);
          } else {
            final hadSelection = _currentPath.isNotEmpty;
            setState(() {
              _currentPath.clear();
              _visitedCells.clear();
              _currentWord = null;
            });
            if (hadSelection) _showShortWordHint();
          }
        },
        onPointerCancel: (event) {
          setState(() {
            _isDragging = false;
            _currentPath.clear();
            _visitedCells.clear();
            _currentWord = null;
          });
        },
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: board.length, crossAxisSpacing: 4, mainAxisSpacing: 4,
          ),
          itemCount: board.length * board.length,
          itemBuilder: (context, index) {
            final row = index ~/ board.length;
            final col = index % board.length;
            return _buildCell(board, row, col);
          },
        ),
      );
    }
  }

  Widget _buildCell(List<List<String>> board, int row, int col) {
    final letter = board[row][col];
    final isInPath = _currentPath.any((p) => p['row'] == row && p['col'] == col);

    Color cellColor;
    Color borderColor;
    Color textColor;

    if (_isValidating) {
      if (_isValidWord && isInPath) {
        cellColor = AppColors.success;
        borderColor = AppColors.success;
        textColor = Colors.white;
      } else if (!_isValidWord && _isAlreadyFound && isInPath) {
        // Palabra ya encontrada → amarillo
        cellColor = Colors.amber.shade600;
        borderColor = Colors.amber.shade600;
        textColor = Colors.white;
      } else if (!_isValidWord && isInPath) {
        cellColor = AppColors.error;
        borderColor = AppColors.error;
        textColor = Colors.white;
      } else {
        // Celdas no implicadas en la validación: mantener apariencia normal
        cellColor = AppColors.surface;
        borderColor = Colors.grey.shade600;
        textColor = Colors.white;
      }
    } else if (isInPath) {
      cellColor = AppColors.primary;
      borderColor = AppColors.primary;
      textColor = Colors.white;
    } else {
      cellColor = AppColors.surface;
      borderColor = Colors.grey.shade600;
      textColor = Colors.white;
    }

    // AnimatedContainer para transiciones suaves de color
    final cellWidget = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: cellColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor, width: isInPath ? 3 : 2),
        boxShadow: isInPath ? [
          BoxShadow(color: borderColor.withValues(alpha: 0.5), blurRadius: 8, spreadRadius: 1),
        ] : null,
      ),
      child: Center(
        child: Text(
          letter,
          style: TextStyle(
            fontSize: board.length == 4 ? 24 : board.length == 5 ? 20 : 16,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ),
    );

    if (_selectionMode == SelectionMode.tap) {
      return GestureDetector(onTap: () => _onCellTap(row, col), child: cellWidget);
    } else {
      return cellWidget;
    }
  }
}
