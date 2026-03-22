import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/auth_provider.dart';
import '../providers/game_provider.dart';
import '../models/game_room.dart';
import '../services/dictionary_service.dart';
import '../services/audio_service.dart';
import '../services/haptic_service.dart';
import '../widgets/confetti_animation.dart';
import '../utils/constants.dart';
import '../utils/app_localizations.dart';

class GameScreen extends StatefulWidget {
  final String roomId;
  
  const GameScreen({
    super.key,
    required this.roomId,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final GlobalKey _boardKey = GlobalKey();
  
  List<Map<String, int>> _currentPath = [];
  Set<String> _visitedCells = {};
  String? _currentWord;
  final Set<String> _hintWords = {};
  
  bool _isValidating = false;
  bool _isValidWord = false;
  bool _isDragging = false;
  bool _showConfetti = false;
  
  SelectionMode _selectionMode = SelectionMode.drag;
  
  Timer? _autoValidationTimer;

  @override
  void initState() {
    super.initState();
    _loadSelectionMode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final gameProvider = context.read<GameProvider>();
      final authProvider = context.read<AuthProvider>();
      
      gameProvider.joinRoom(
        widget.roomId,
        authProvider.playerName ?? 'Jugador',
        authProvider.avatar ?? 'assets/images/avatars/Avatar_1.webp',
         authProvider.playerId ?? '', 
      );
    });
  }

  @override
  void dispose() {
    _autoValidationTimer?.cancel();
    AudioService.stopAll();
    super.dispose();
  }

  Future<bool> _showExitDialog() async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final l10n = AppLocalizations.of(dialogContext);
        return AlertDialog(
          title: Text(l10n.translate('exitGame')),
          content: Text(l10n.translate('exitGameWarning')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.translate('cancel')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              child: Text(l10n.translate('exit')),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  Future<void> _loadSelectionMode() async {
    final prefs = await SharedPreferences.getInstance();
    final modeIndex = prefs.getInt('selection_mode') ?? 1; // Default: drag
    if (!mounted) return;
    setState(() {
      _selectionMode = SelectionMode.values[modeIndex];
    });
  }

  Future<void> _toggleSelectionMode() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _selectionMode = _selectionMode == SelectionMode.tap
          ? SelectionMode.drag
          : SelectionMode.tap;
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _selectionMode == SelectionMode.tap
                ? l10n.translate('modeTapAutoValidate')
                : l10n.translate('modeDragLetters'),
          ),
          duration: const Duration(seconds: 2),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  void _onCellTap(int row, int col) async {
    final gameProvider = context.read<GameProvider>();
    
    if (!gameProvider.isGameActive ||
        gameProvider.isRoundBreak ||
        gameProvider.isGameFinished ||
        _isValidating) {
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
      
      // Iniciar timer de auto-validación solo en modo TAP
      if (_selectionMode == SelectionMode.tap) {
        _startAutoValidationTimer();
      }
    } else {
      final lastCell = _currentPath.last;
      final lastRow = lastCell['row']!;
      final lastCol = lastCell['col']!;

      if (row == lastRow && col == lastCol) {
        // Doble tap: limpiar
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
                .join()
                .toUpperCase();
          });
          
          // Reiniciar timer de auto-validación en modo TAP
          if (_selectionMode == SelectionMode.tap) {
            _startAutoValidationTimer();
          }
        } else {
          // Retroceder: tap en celda penúltima
          final index = _currentPath.indexWhere(
            (p) => p['row'] == row && p['col'] == col,
          );
          if (index != -1 && index == _currentPath.length - 2) {
            await HapticService.light();
            
            setState(() {
              final removed = _currentPath.removeLast();
              _visitedCells.remove('${removed['row']},${removed['col']}');
              _currentWord = _currentPath.isEmpty
                  ? null
                  : _currentPath
                      .map((p) => gameProvider.currentBoard![p['row']!][p['col']!])
                      .join()
                      .toUpperCase();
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
    
    if (_currentWord != null && _currentWord!.length >= GameConfig.minWordLength) {
      _autoValidationTimer = Timer(const Duration(milliseconds: 800), () {
        if (_currentWord != null && _currentWord!.length >= GameConfig.minWordLength) {
          _validateWord(_currentWord!);
        }
      });
    }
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

    int row = -1;
    int col = -1;
    
    // Encontrar fila
    double accumulatedHeight = 0;
    for (int r = 0; r < boardSize; r++) {
      final cellTop = accumulatedHeight;
      final cellBottom = cellTop + cellSize;
      
      if (position.dy >= cellTop && position.dy < cellBottom) {
        row = r;
        break;
      }
      accumulatedHeight = cellBottom + spacing;
    }
    
    // Encontrar columna
    double accumulatedWidth = 0;
    for (int c = 0; c < boardSize; c++) {
      final cellLeft = accumulatedWidth;
      final cellRight = cellLeft + cellSize;
      
      if (position.dx >= cellLeft && position.dx < cellRight) {
        col = c;
        break;
      }
      accumulatedWidth = cellRight + spacing;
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.translate('playerIdError')),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }
    
    await HapticService.medium();
    if (!mounted) return;

    setState(() {
      _isValidating = true;
      _isValidWord = false;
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

      setState(() {
        _isValidWord = true;
      });

      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;

      if (!_hintWords.contains(word.toLowerCase())) {
        await gameProvider.addPlayerWord(playerId, word.toLowerCase());
      }

      if (mounted) _checkIfRoundWinner(gameProvider, playerId);
    } else {
      await AudioService.play('error');
      await HapticService.error();
      if (!mounted) return;

      setState(() {
        _isValidWord = false;
      });

      await Future.delayed(const Duration(milliseconds: 500));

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

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 1),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }

    if (!mounted) return;
    setState(() {
      _currentPath.clear();
      _visitedCells.clear();
      _currentWord = null;
      _isValidating = false;
    });
  }

  void _checkIfRoundWinner(GameProvider gameProvider, String playerId) {
    final myScore = gameProvider.playerScores[playerId] ?? 0;
    final maxScore = gameProvider.playerScores.values.isEmpty 
        ? 0 
        : gameProvider.playerScores.values.reduce((a, b) => a > b ? a : b);
    
    if (myScore == maxScore && myScore > 0) {
      _celebrateWin();
    }
  }

  Future<void> _celebrateWin() async {
    await AudioService.playBackground('celebration');
    await HapticService.success();

    if (!mounted) return;
    setState(() => _showConfetti = true);

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;
    setState(() => _showConfetti = false);
  }

  void _showHint() async {
    final gameProvider = context.read<GameProvider>();
    final board = gameProvider.currentBoard;
    if (board == null) return;

    final authProvider = context.read<AuthProvider>();
    final language = gameProvider.currentRoom?.language ?? GameLanguage.es;
    
    final playerId = authProvider.playerId;
    if (playerId == null) return;
    
    final playerWords = gameProvider.playerWords[playerId] ?? [];

    final foundWords = _findAllValidWords(board, language);
    final unfoundWords = foundWords.where((w) => 
      !playerWords.contains(w.toLowerCase()) && 
      !playerWords.contains(w.toUpperCase())
    ).toList();

    if (unfoundWords.isEmpty) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.translate('allWordsFound')),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 2),
          ),
        );
      }
      return;
    }

    unfoundWords.sort((a, b) => a.length.compareTo(b.length));
    final middleIndex = unfoundWords.length ~/ 2;
    final hintWord = unfoundWords[middleIndex];

    _hintWords.add(hintWord.toLowerCase());

    await HapticService.medium();
    await AudioService.play('tap');

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                hintWord.toUpperCase(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 4),
              Builder(
                builder: (ctx) => Text(
                  AppLocalizations.of(ctx).translate('hintNoStats'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.amber.shade700,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  List<String> _findAllValidWords(List<List<String>> board, GameLanguage language) {
    final words = <String>{};
    final boardSize = board.length;

    for (int row = 0; row < boardSize; row++) {
      for (int col = 0; col < boardSize; col++) {
        _dfsSearch(board, row, col, '', <String>{}, words, language);
      }
    }

    return words.toList();
  }

  void _dfsSearch(
    List<List<String>> board,
    int row,
    int col,
    String currentWord,
    Set<String> visited,
    Set<String> foundWords,
    GameLanguage language,
  ) {
    final boardSize = board.length;
    
    if (row < 0 || row >= boardSize || col < 0 || col >= boardSize) return;
    
    final cellKey = '$row,$col';
    if (visited.contains(cellKey)) return;

    final newWord = currentWord + board[row][col];
    
    if (newWord.length >= 3 && DictionaryService.isValidWord(newWord, language)) {
      foundWords.add(newWord.toUpperCase());
    }

    if (newWord.length >= 10) return;

    visited.add(cellKey);

    for (int dr = -1; dr <= 1; dr++) {
      for (int dc = -1; dc <= 1; dc++) {
        if (dr == 0 && dc == 0) continue;
        _dfsSearch(board, row + dr, col + dc, newWord, visited, foundWords, language);
      }
    }

    visited.remove(cellKey);
  }

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.watch<GameProvider>();
    final authProvider = context.watch<AuthProvider>();

    final l10n = AppLocalizations.of(context);

    if (gameProvider.currentBoard == null) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;
          final gp = context.read<GameProvider>();
          final nav = Navigator.of(context);
          final shouldExit = await _showExitDialog();
          if (shouldExit && mounted) {
            await gp.leaveRoom();
            nav.pop();
          }
        },
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () async {
                final gp = context.read<GameProvider>();
                final nav = Navigator.of(context);
                final shouldExit = await _showExitDialog();
                if (shouldExit && mounted) {
                  await gp.leaveRoom();
                  nav.pop();
                }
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
        if (shouldExit && mounted) {
          await gp.leaveRoom();
          nav.pop();
        }
      },
      child: ConfettiAnimation(
        shouldPlay: _showConfetti,
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () async {
                final gp = context.read<GameProvider>();
                final nav = Navigator.of(context);
                final shouldExit = await _showExitDialog();
                if (shouldExit && mounted) {
                  await gp.leaveRoom();
                  nav.pop();
                }
              },
            ),
            title: Text('${l10n.translate('roundNumber')} ${gameProvider.currentRound}'),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                icon: Icon(
                  _selectionMode == SelectionMode.tap
                      ? Icons.touch_app
                      : Icons.swipe,
                ),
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
            ],
          ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient,
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Timer
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: gameProvider.timeRemaining <= 10
                        ? AppColors.error
                        : AppColors.primary,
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
                        '${gameProvider.timeRemaining ~/ 60}:${(gameProvider.timeRemaining % 60).toString().padLeft(2, '0')}',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                // Tablero
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: _buildBoard(gameProvider),
                      ),
                    ),
                  ),
                ),

                // Palabra actual
                if (_currentWord != null)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          _currentWord!,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                            color: AppColors.primary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (_selectionMode == SelectionMode.tap &&
                            _currentWord!.length >= GameConfig.minWordLength)
                          const SizedBox(height: 4),
                        if (_selectionMode == SelectionMode.tap &&
                            _currentWord!.length >= GameConfig.minWordLength)
                          Text(
                            l10n.translate('autoValidating'),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                      ],
                    ),
                  ),

                const SizedBox(height: 16),

                // Stats
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.95),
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
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(
                        icon: Icons.emoji_events,
                        label: l10n.translate('points'),
                        value: '${gameProvider.playerScores[authProvider.playerId ?? ''] ?? 0}',
                        color: AppColors.accent,
                      ),
                      Container(
                        width: 2,
                        height: 40,
                        color: Colors.grey.shade300,
                      ),
                      _buildStatItem(
                        icon: Icons.check_circle,
                        label: l10n.translate('words'),
                        value: '${(gameProvider.playerWords[authProvider.playerId ?? ''] ?? []).length}',
                        color: AppColors.success,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Descanso entre rondas
                if (gameProvider.isRoundBreak)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.pause_circle, color: Colors.white, size: 48),
                        const SizedBox(height: 12),
                        Text(
                          l10n.translate('roundBreak'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.translate('nextRoundSoon'),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  }

  Widget _buildBoard(GameProvider gameProvider) {
  final board = gameProvider.currentBoard!;
  
  if (_selectionMode == SelectionMode.tap) {
    // Modo TAP
    return GridView.builder(
      key: _boardKey,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: board.length,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemCount: board.length * board.length,
      itemBuilder: (context, index) {
        final row = index ~/ board.length;
        final col = index % board.length;
        return _buildCell(board, row, col);
      },
    );
  } else {
    // Modo DRAG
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
              _currentWord = _currentPath
                  .map((p) => board[p['row']!][p['col']!])
                  .join()
                  .toUpperCase();
            });
            HapticService.light();
            AudioService.play('tap');
          }
        }
      },
      onPointerUp: (event) {
        if (!_isDragging) return;
        
        setState(() {
          _isDragging = false;
        });
        
        if (_currentPath.length >= GameConfig.minWordLength && _currentWord != null) {
          _validateWord(_currentWord!);
        } else {
          setState(() {
            _currentPath.clear();
            _visitedCells.clear();
            _currentWord = null;
          });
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
          crossAxisCount: board.length,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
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
    final isInPath = _currentPath.any(
      (p) => p['row'] == row && p['col'] == col,
    );

    Color cellColor;
    Color borderColor;
    Color textColor;

    if (_isValidating) {
      if (_isValidWord && isInPath) {
        cellColor = AppColors.success;
        borderColor = AppColors.success;
        textColor = Colors.white;
      } else if (!_isValidWord && isInPath) {
        cellColor = AppColors.error;
        borderColor = AppColors.error;
        textColor = Colors.white;
      } else {
        cellColor = AppColors.surface;
        borderColor = Colors.grey.shade300;
        textColor = AppColors.textPrimary;
      }
    } else if (isInPath) {
      cellColor = AppColors.primary;
      borderColor = AppColors.primary;
      textColor = Colors.white;
    } else {
      cellColor = AppColors.surface;
      borderColor = Colors.grey.shade300;
      textColor = AppColors.textPrimary;
    }

    final cellWidget = Container(
      decoration: BoxDecoration(
        color: cellColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: borderColor,
          width: isInPath ? 3 : 2,
        ),
        boxShadow: isInPath ? [
          BoxShadow(
            color: borderColor.withValues(alpha: 0.5),
            blurRadius: 8,
            spreadRadius: 1,
          ),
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
      return GestureDetector(
        onTap: () => _onCellTap(row, col),
        child: cellWidget,
      );
    } else {
      return cellWidget;
    }
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}