// screens/practice_screen.dart - VERSIÓN PERFECTA Y DEFINITIVA
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/auth_provider.dart';
import '../services/game_service.dart';
import '../services/dictionary_service.dart';
import '../services/stats_service.dart';
import '../services/score_service.dart';
import '../services/score_sync_service.dart';
import '../services/audio_service.dart';
import '../services/haptic_service.dart';
import '../services/achievement_service.dart';
import '../utils/constants.dart';
import '../utils/app_localizations.dart';
import '../models/game_room.dart';
import '../widgets/mascot_widget.dart';
import '../widgets/game_tips.dart';
import '../services/mascot_service.dart';
import '../mixins/achievement_checker_mixin.dart';

enum PracticeMode {
  classic,
  infinite,
  explorer,
}

class BonusWord {
  final String word;
  final List<Map<String, int>> path;
  final int basePoints;
  final Set<int> revealedPositions;
  bool found;
  
  BonusWord({
    required this.word,
    required this.path,
    required this.basePoints,
  }) : revealedPositions = {0, word.length - 1},
       found = false;
  
  String getDisplayWord() {
    if (found) return word;
    
    return List.generate(word.length, (i) {
      return revealedPositions.contains(i) ? word[i] : '_';
    }).join(' ');
  }
  
  int getCurrentPoints() {
    if (found) return 0;
    
    final totalRevealed = revealedPositions.length;
    double multiplier;
    
    if (totalRevealed == 2) {
      multiplier = 1.0;
    } else if (totalRevealed == 3) {
      multiplier = 0.7;
    } else if (totalRevealed == 4) {
      multiplier = 0.4;
    } else if (totalRevealed == 5) {
      multiplier = 0.2;
    } else {
      multiplier = 0.02;
    }
    
    return (basePoints * multiplier).round().clamp(1, basePoints);
  }
  
  void revealNextLetter() {
    if (found || revealedPositions.length >= word.length) return;
    
    List<int> available = [];
    for (int i = 1; i < word.length - 1; i++) {
      if (!revealedPositions.contains(i)) {
        available.add(i);
      }
    }
    
    if (available.isEmpty) return;
    
    final random = Random();
    final newPosition = available[random.nextInt(available.length)];
    revealedPositions.add(newPosition);
  }
}

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> 
    with AchievementCheckerMixin {
  
  final GlobalKey _boardKey = GlobalKey();
  
  PracticeMode _gameMode = PracticeMode.classic;
  
  int _boardSize = 4;
  List<List<String>> _board = [];
  final List<String> _foundWords = [];
  int _totalScore = 0;
  int _timeRemaining = 0;
  bool _isPaused = false;
  bool _isGameOver = false;
  bool _isGameFinished = false;  // ✅ NUEVO: Juego finalizado en explorador
  bool _isValidating = false;
  bool _isValidWord = false;
  bool _isDragging = false;
  bool _isExiting = false;
  
  SelectionMode _selectionMode = SelectionMode.tap;
  
  Timer? _timer;
  Timer? _autoValidationTimer;
  Timer? _shortWordHintTimer;
  
  List<Map<String, int>> _currentPath = [];
  Set<String> _visitedCells = {};
  String? _currentWord;
  
  // Hint system
  int _hintsRemaining = 1;
  List<Map<String, int>>? _hintPath;
  String? _hintWord;
  Timer? _hintTimer;
  bool _isShowingHint = false;
  String? _hintDisplayWord;
  
  // Bonus words (modo clásico)
  List<BonusWord>? _bonusWords;
  Timer? _bonusRevealTimer;
  
  // ✅ Contador de palabras (modo explorador)
  Map<int, int> _wordCountsByLength = {};      // TOTAL real de palabras por longitud
  Map<int, int> _wordsFoundByLength = {        // Encontradas por el jugador
    3: 0,
    4: 0,
    5: 0,
    6: 0,
    7: 0,
  };
  Map<int, List<String>> _allPossibleWords = {};

  // Objetivo MÍNIMO por longitud que el explorador pide encontrar (los tableros
  // suelen tener muchas más; el total real se enseña al terminar). 7 = "7+".
  static const Map<int, int> _minTargetByLength = {
    3: 25, 4: 18, 5: 12, 6: 7, 7: 4,
  };

  /// Objetivo efectivo para una longitud: el mínimo pedido, pero nunca más
  /// palabras de las que realmente hay en el tablero.
  int _targetFor(int length) {
    final total = _wordCountsByLength[length] ?? 0;
    final min = _minTargetByLength[length] ?? 0;
    return min < total ? min : total;
  }
  
  // ✅ Loading para modo explorador
  bool _isCalculatingWords = false;
  double _calculationProgress = 0.0;
  // Token incremental: si cambia mientras esperamos un compute(), descartamos
  // el resultado (el usuario canceló o re-arrancó la generación).
  int _generationToken = 0;

  bool _scoreAlreadySaved = false;
  bool _showBoardAfterFinish = false;

  @override
  void initState() {
    super.initState();
    _loadSelectionMode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      checkPendingAchievements();
      _showGameModeDialog();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _autoValidationTimer?.cancel();
    _shortWordHintTimer?.cancel();
    _hintTimer?.cancel();
    _bonusRevealTimer?.cancel();
    AudioService.stopAll();
    super.dispose();
  }

  Future<void> _loadSelectionMode() async {
    final prefs = await SharedPreferences.getInstance();
    final modeIndex = prefs.getInt('selection_mode') ?? 0; // Default: tap
    
    if (!mounted) return;
    
    setState(() {
      _selectionMode = SelectionMode.values[modeIndex];
    });
  }

  Future<void> _toggleSelectionMode() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _selectionMode = _selectionMode == SelectionMode.tap 
          ? SelectionMode.drag 
          : SelectionMode.tap;
    });
    await prefs.setInt('selection_mode', _selectionMode.index);
    
    setState(() {
      _currentPath.clear();
      _visitedCells.clear();
      _currentWord = null;
    });
    
    _autoValidationTimer?.cancel();
    
    await HapticService.light();
    
    if (!mounted) return;
    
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

void _showGameModeDialog() {
  final l10n = AppLocalizations.of(context);
  
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (context) => PopScope(
      canPop: true,
      child: AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Column(
          children: [
            const Icon(
              Icons.person,
              size: 48,
              color: AppColors.primary,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.translate('chooseSinglePlayerMode'),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildModeCard(
              icon: Icons.timer,
              iconColor: Colors.orange,
              title: l10n.translate('classicMode'),
              description: l10n.translate('classicModeDesc'),
              onTap: () {
                Navigator.pop(context, true); // ✅ pasar true
                setState(() => _gameMode = PracticeMode.classic);
                _showBoardSizeDialog();
              },
            ),
            
            const SizedBox(height: 12),
            
            _buildModeCard(
              icon: Icons.all_inclusive,
              iconColor: Colors.blue,
              title: l10n.translate('infiniteMode'),
              description: l10n.translate('infiniteModeDesc'),
              onTap: () {
                Navigator.pop(context, true); // ✅ pasar true
                setState(() => _gameMode = PracticeMode.infinite);
                _showBoardSizeDialog();
              },
            ),
            
            const SizedBox(height: 12),
            
            _buildModeCard(
              icon: Icons.search,
              iconColor: Colors.green,
              title: l10n.translate('explorerMode'),
              description: l10n.translate('explorerModeDesc'),
              onTap: () {
                Navigator.pop(context, true); // ✅ pasar true
                setState(() => _gameMode = PracticeMode.explorer);
                _showBoardSizeDialog();
              },
            ),
          ],
        ),
      ),
    ),
  ).then((result) {
    // ✅ Si cerró con back button (result == null), salir de PracticeScreen
    if (result == null && mounted) {
      Navigator.pop(context);
    }
  });
}


  Widget _buildModeCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkSurfaceElevated : Colors.grey.shade50;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.15)
        : Colors.grey.shade300;
    final titleColor = isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final descColor = isDark ? AppColors.darkTextSecondary : Colors.grey.shade700;
    final arrowColor = isDark ? Colors.white.withValues(alpha: 0.5) : Colors.grey.shade400;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: borderColor,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: isDark ? 0.22 : 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 32,
                color: iconColor,
              ),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 13,
                      color: descColor,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            Icon(
              Icons.arrow_forward_ios,
              size: 20,
              color: arrowColor,
            ),
          ],
        ),
      ),
    );
  }

void _showBoardSizeDialog() {
  final l10n = AppLocalizations.of(context);
  
  String timeDesc(int size) {
    if (_gameMode == PracticeMode.classic) {
      return size == 4 ? l10n.translate('easyOneMinute') : 
             size == 5 ? l10n.translate('mediumOneHalfMinutes') :
             l10n.translate('hardTwoMinutes');
    } else {
      return l10n.translate('noTimeLimit');
    }
  }
  
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (context) => PopScope(
      canPop: true,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n.translate('selectBoardSize'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildSizeOption(4, '4x4', timeDesc(4), Colors.green),
            const SizedBox(height: 12),
            _buildSizeOption(5, '5x5', timeDesc(5), Colors.orange),
            const SizedBox(height: 12),
            _buildSizeOption(6, '6x6', timeDesc(6), Colors.red),
          ],
        ),
      ),
    ),
  ).then((result) {
    // ✅ Si cerró con back button (result == null), volver a elegir modo
    if (result == null && mounted) {
      _showGameModeDialog();
    }
  });
}

Widget _buildSizeOption(int size, String label, String time, Color color) {
  return InkWell(
    onTap: () async {
      // ✅ Cerrar dialog pasando true como resultado
      Navigator.pop(context, true);
      
      // ✅ Esperar a que el diálogo se cierre completamente
      await Future.delayed(const Duration(milliseconds: 200));
      
      // ✅ Iniciar juego con mounted check
      if (mounted) {
        _startGame(size);
      }
    },
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 2),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  time,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

  void _startGame(int size) async {
    final authProvider = context.read<AuthProvider>();
    final userLanguage = authProvider.language ?? GameLanguage.enGB;
    
    // ✅ MODO EXPLORADOR: Mostrar overlay PRIMERO, generar tablero DESPUÉS
    if (_gameMode == PracticeMode.explorer) {
      // Token de esta generación: si el usuario cancela o re-arranca,
      // los awaits siguientes detectarán que ya no son válidos.
      final myToken = ++_generationToken;

      setState(() {
        _boardSize = size;
        _board = List.generate(size, (_) => List.generate(size, (_) => ''));
        _isCalculatingWords = true;
        _calculationProgress = 0.0;
        _foundWords.clear();
        _totalScore = 0;
        _timeRemaining = 999999;
        _isPaused = false;
        _isGameOver = false;
        _isGameFinished = false;
        _showBoardAfterFinish = false;
        _scoreAlreadySaved = false;
        _isExiting = false;
        _currentPath.clear();
        _visitedCells.clear();
        _currentWord = null;
        _hintsRemaining = 0;
        _bonusWords = null;
        _allPossibleWords = {};
        _wordCountsByLength = {3: 0, 4: 0, 5: 0, 6: 0, 7: 0};
        _wordsFoundByLength = {3: 0, 4: 0, 5: 0, 6: 0, 7: 0};
      });

      bool isStillValid() =>
          mounted && !_isExiting && _generationToken == myToken;

      // Esperar un frame para que el overlay se renderice
      await Future.delayed(const Duration(milliseconds: 50));
      if (!isStillValid()) return;

      // PASO 1: Generar tablero (rápido, no necesita isolate)
      setState(() => _calculationProgress = 0.15);
      final boardData = await _generateBoardWithHint(size, userLanguage);
      if (!isStillValid()) return;

      setState(() {
        _board = boardData['board'];
        _hintPath = boardData['hintPath'];
        _hintWord = boardData['hintWord'];
        _calculationProgress = 0.35;
      });

      // PASO 2: Buscar palabras posibles en un ISOLATE (no bloquea UI).
      // Mientras esto corre el usuario puede pulsar Cancelar y la pantalla
      // se cerrará al instante.
      try {
        setState(() => _calculationProgress = 0.5);
        final results = await GameService.findAllPossibleWords(
          _board,
          userLanguage,
        );
        if (!isStillValid()) return;

        setState(() {
          _allPossibleWords = results;
          _wordCountsByLength = {
            3: results[3]?.length ?? 0,
            4: results[4]?.length ?? 0,
            5: results[5]?.length ?? 0,
            6: results[6]?.length ?? 0,
            7: results[7]?.length ?? 0,
          };
          _calculationProgress = 1.0;
        });

        await Future.delayed(const Duration(milliseconds: 250));
        if (!isStillValid()) return;

        setState(() => _isCalculatingWords = false);
      } catch (e) {
        debugPrint('Error calculating words: $e');
        if (!isStillValid()) return;
        setState(() {
          _isCalculatingWords = false;
          _wordCountsByLength = {3: 0, 4: 0, 5: 0, 6: 0, 7: 0};
        });
      }

      return;
    }
    
    // ✅ MODOS CLÁSICO E INFINITO (sin overlay)
    Map<String, dynamic> boardData;
    
    if (_gameMode == PracticeMode.classic) {
      boardData = await GameService.generateBoardWithBonus(size, userLanguage);
    } else {
      boardData = await _generateBoardWithHint(size, userLanguage);
    }
    
    setState(() {
      _boardSize = size;
      _board = boardData['board'];
      _foundWords.clear();
      
      if (_gameMode != PracticeMode.infinite) {
        _totalScore = 0;
      }
      
      if (_gameMode == PracticeMode.classic) {
        _timeRemaining = GameConfig.boardSizes[size] ?? 60;
      } else {
        _timeRemaining = 999999;
      }
      
      _isPaused = false;
      _isGameOver = false;
      _isExiting = false;
      _currentPath.clear();
      _visitedCells.clear();
      _currentWord = null;

      // Hints (clásico e infinito)
      _hintPath = boardData['hintPath'];
      _hintWord = boardData['hintWord'];
      _isShowingHint = false;
      _hintDisplayWord = null;
      
      if (_gameMode != PracticeMode.explorer && _hintWord != null) {
        _hintsRemaining = 1;
      } else {
        _hintsRemaining = 0;
      }
      
      // Bonus words (solo clásico)
      final bonusData = boardData['bonus'] as List?;
      if (bonusData != null) {
        _bonusWords = bonusData.map((data) {
          final map = data as Map<String, dynamic>;
          return BonusWord(
            word: map['word'] as String,
            path: (map['path'] as List).cast<Map<String, int>>(),
            basePoints: map['basePoints'] as int,
          );
        }).toList();
      } else {
        _bonusWords = null;
      }
    });

    _timer?.cancel();
    if (_gameMode == PracticeMode.classic) {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!_isPaused && _timeRemaining > 0) {
          setState(() => _timeRemaining--);
          // Tic de aviso en los últimos 5 segundos (5, 4, 3, 2, 1).
          if (_timeRemaining >= 1 && _timeRemaining <= 5) {
            AudioService.playCountdown();
          }
        } else if (_timeRemaining == 0) {
          _endGame();
        }
      });
    }
    
    _bonusRevealTimer?.cancel();
    if (_gameMode == PracticeMode.classic && _bonusWords != null) {
      _bonusRevealTimer = Timer.periodic(
        const Duration(seconds: 20),
        (_) => _revealBonusLetters(),
      );
    }
  }
  
  /// ❌ ELIMINADO: Ya no se necesita con el nuevo approach
  // static Future<Map<int, List<String>>> _calculateWordsInIsolate(...) async { ... }

  void _revealBonusLetters() {
    if (_bonusWords == null) return;
    
    setState(() {
      for (var bonus in _bonusWords!) {
        if (!bonus.found) {
          bonus.revealNextLetter();
        }
      }
    });
    
    HapticService.light();
  }

  Future<void> _generateNewBoard() async {
    if (_gameMode == PracticeMode.classic) return;
    
    await HapticService.medium();
    await AudioService.play('success');
    
    // ✅ Resetear estado de juego finalizado
    setState(() {
      _isGameFinished = false;
      _showBoardAfterFinish = false;
    });

    _startGame(_boardSize);
  }

  /// Cancela la generación actual del tablero (modo explorador) y vuelve
  /// a la pantalla anterior. El isolate de fondo puede tardar un poco en
  /// terminar, pero su resultado se descarta gracias a `_generationToken`.
  void _cancelBoardGeneration() {
    // Invalidar el token: cualquier setState pendiente en _startGame quedará
    // descartado por isStillValid().
    _generationToken++;
    setState(() {
      _isCalculatingWords = false;
      _calculationProgress = 0.0;
      _board = [];
    });
    if (mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<Map<String, dynamic>> _generateBoardWithHint(int size, GameLanguage language) async {
    List<List<String>> board = GameService.generateBoard(size, language);
    
    final allWords = await DictionaryService.getAllWords(language);
    final validWords = allWords.where((word) => 
      word.length >= 5 && word.length <= 6
    ).toList();
    
    if (validWords.isEmpty) {
      return {
        'board': board,
        'hintPath': null,
        'hintWord': null,
        'bonus': null,
      };
    }
    
    final random = Random();
    int attempts = 0;
    const maxAttempts = 100;
    
    while (attempts < maxAttempts) {
      attempts++;
      
      final word = validWords[random.nextInt(validWords.length)].toUpperCase();
      
      final result = GameService.tryPlaceWord(board, word, size);
      
      if (result != null) {
        return {
          'board': result['board'],
          'hintPath': result['path'],
          'hintWord': word,
          'bonus': null,
        };
      }
    }
    
    return {
      'board': board,
      'hintPath': null,
      'hintWord': null,
      'bonus': null,
    };
  }

  Future<void> _showHint() async {
    if (_hintsRemaining <= 0 || _isPaused || _isGameOver) return;

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);

    if (_hintWord == null || _hintPath == null) {
      await AudioService.play('error');

      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.translate('noHintsAvailable')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    await HapticService.light();
    await AudioService.play('success');
    
    setState(() {
      _hintsRemaining--;
      _isShowingHint = true;
      _hintDisplayWord = _hintWord;
    });
    
    _hintTimer?.cancel();
    _hintTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isShowingHint = false;
          _hintDisplayWord = null;
        });
      }
    });
    
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${l10n.translate('hint')}: $_hintWord'),
        duration: const Duration(seconds: 3),
        backgroundColor: Colors.purple,
      ),
    );
  }
void _endGame() async {
  _timer?.cancel();
  _autoValidationTimer?.cancel();
  _hintTimer?.cancel();
  _bonusRevealTimer?.cancel();
  
  setState(() {
    _isGameOver = true;
    _isShowingHint = false;
    _hintDisplayWord = null;
  });

  if (!mounted) return;

  final l10n = AppLocalizations.of(context);
  final authProvider = context.read<AuthProvider>();

  final mascotData = MascotService.getPracticeData(
    context: context,
    wordsFound: _foundWords.length,
    totalScore: _totalScore,
    boardSize: _boardSize,
    language: authProvider.language,
  );

  // ✅ MODO EXPLORADOR (fallback; normalmente se finaliza desde _finishExplorerGame)
  if (_gameMode == PracticeMode.explorer) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.all(20),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedMascot(
                mood: mascotData.mood,
                phrase: mascotData.phrase,
                size: 120,
              ),
              const SizedBox(height: 20),
              Text(
                l10n.translate('gameOver'),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200, width: 2),
                ),
                child: Column(
                  children: [
                    _buildStatRow(
                      icon: Icons.emoji_events,
                      label: l10n.translate('points'),
                      value: '$_totalScore',
                      color: Colors.orange,
                    ),
                    const SizedBox(height: 12),
                    _buildStatRow(
                      icon: Icons.abc,
                      label: l10n.translate('wordsFound'),
                      value: '${_foundWords.length}',
                      color: Colors.blue,
                    ),
                    const SizedBox(height: 12),
                    _buildStatRow(
                      icon: Icons.grid_4x4,
                      label: l10n.translate('boardSize'),
                      value: '$_boardSize×$_boardSize',
                      color: Colors.green,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (_foundWords.isNotEmpty)
                ExpansionTile(
                  title: Text(
                    l10n.translate('yourFoundWords'),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  children: [
                    Container(
                      constraints: const BoxConstraints(maxHeight: 150),
                      child: SingleChildScrollView(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: _foundWords.map((word) => Chip(
                            label: Text(word, style: const TextStyle(fontSize: 12)),
                            backgroundColor: Colors.green.shade100,
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          )).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final nav = Navigator.of(context);
              await AudioService.stopBackground();
              if (!mounted) return;
              nav.pop();
              if (mounted) nav.pop();
            },
            child: Text(l10n.translate('exit')),
          ),
          IconButton(
            icon: const Icon(Icons.share_rounded),
            tooltip: l10n.translate('share'),
            onPressed: () async {
              final text = '🎮 LETRIXA\n'
                  '🧭 ${l10n.translate('explorerMode')} · $_boardSize×$_boardSize\n'
                  '📝 ${_foundWords.length} ${l10n.translate('wordsFound')}\n'
                  '⭐ $_totalScore ${l10n.translate('points')}\n'
                  '${l10n.translate('shareBeatScore')}\n${AppUrls.playStore}';
              await Share.share(text,
                  subject: l10n.translate('shareResultSubject'));
            },
          ),
          ElevatedButton(
            onPressed: () async {
              final nav = Navigator.of(context);
              await AudioService.stopBackground();
              if (!mounted) return;
              nav.pop();
              _resetGame();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.translate('playAgain')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showMissingWordsDialog();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purple,
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.translate('showWords')),
          ),
        ],
      ),
    );
    return;
  }

  // ✅ MODOS CLÁSICO E INFINITO
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      contentPadding: const EdgeInsets.all(20),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedMascot(
              mood: mascotData.mood,
              phrase: mascotData.phrase,
              size: 120,
            ),
            const SizedBox(height: 20),
            Text(
              l10n.translate('gameOver'),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200, width: 2),
              ),
              child: Column(
                children: [
                  _buildStatRow(
                    icon: Icons.emoji_events,
                    label: l10n.translate('points'),
                    value: '$_totalScore',
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 12),
                  _buildStatRow(
                    icon: Icons.abc,
                    label: l10n.translate('wordsFound'),
                    value: '${_foundWords.length}',
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 12),
                  _buildStatRow(
                    icon: Icons.grid_4x4,
                    label: l10n.translate('boardSize'),
                    value: '$_boardSize×$_boardSize',
                    color: Colors.green,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_foundWords.isNotEmpty)
              ExpansionTile(
                title: Text(
                  l10n.translate('yourFoundWords'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                children: [
                  Container(
                    constraints: const BoxConstraints(maxHeight: 150),
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: _foundWords.map((word) => Chip(
                          label: Text(word, style: const TextStyle(fontSize: 12)),
                          backgroundColor: Colors.green.shade100,
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        )).toList(),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            final nav = Navigator.of(context);
            await AudioService.stopBackground();
            if (!mounted) return;
            nav.pop();
            if (mounted) nav.pop();
          },
          child: Text(l10n.translate('exit')),
        ),
        IconButton(
          icon: const Icon(Icons.share_rounded),
          tooltip: l10n.translate('share'),
          onPressed: () async {
            final modeEmoji = _gameMode == PracticeMode.classic ? '⏱️' : (_gameMode == PracticeMode.infinite ? '♾️' : '🧭');
            final modeName = l10n.translate(_gameMode == PracticeMode.classic
                ? 'classicMode'
                : (_gameMode == PracticeMode.infinite ? 'infiniteMode' : 'explorerMode'));
            final text = '🎮 LETRIXA\n'
                '$modeEmoji $modeName · $_boardSize×$_boardSize\n'
                '📝 ${_foundWords.length} ${l10n.translate('wordsFound')}\n'
                '⭐ $_totalScore ${l10n.translate('points')}\n'
                '${l10n.translate('shareBeatScore')}\n${AppUrls.playStore}';
            await Share.share(text,
                subject: l10n.translate('shareResultSubject'));
          },
        ),
        ElevatedButton(
          onPressed: () async {
            final nav = Navigator.of(context);
            await AudioService.stopBackground();
            if (!mounted) return;
            nav.pop();
            _resetGame();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: Text(l10n.translate('playAgain')),
        ),
      ],
    ),
  );

  // ✅ Guardar stats y verificar logros DESPUÉS de mostrar el diálogo
  if (_gameMode == PracticeMode.classic) {
    debugPrint('📝 Guardando stats: ${_foundWords.length} palabras, $_totalScore pts');
    await StatsService.saveGame(
      won: _foundWords.length >= 10,
      words: _foundWords,
      totalScore: _totalScore,
      boardSize: _boardSize,
      timeSpent: (GameConfig.boardSizes[_boardSize] ?? 60) - _timeRemaining,
    );

    final totalTime = GameConfig.boardSizes[_boardSize] ?? 60;
    final timeRatio = totalTime > 0 ? _timeRemaining / totalTime : 0.0;
    final rankingScore = ScoreService.calculateSoloScore(
      words: _foundWords.toList(),
      mode: GameMode.classic,
      timeRemainingRatio: timeRatio,
    );
    // Premium: enviar inmediato (sin acumular local → evita duplicación).
    // Free: acumular local → sync al día siguiente.
    // Si syncImmediately falla, su catch acumula como fallback.
    final isPremium = await ScoreSyncService.isPremium();
    if (isPremium) {
      final prefs = await SharedPreferences.getInstance();
      final playerId = prefs.getString('player_id') ?? '';
      final language = prefs.getString('player_language') ?? 'es';
      if (playerId.isNotEmpty) {
        unawaited(ScoreSyncService.syncImmediately(
          playerId: playerId,
          language: language,
          score: PendingScore(soloPts: rankingScore),
        ));
      } else {
        await ScoreService.addSoloScore(rankingScore, language: language);
      }
    } else {
      final prefs = await SharedPreferences.getInstance();
      final language = prefs.getString('player_language') ?? 'es';
      await ScoreService.addSoloScore(rankingScore, language: language);
    }
    debugPrint('📊 Solo score: $rankingScore pts (premium=$isPremium)');
  }

  await AchievementService.checkAchievements();

  if (_foundWords.length >= 15) {
    await AudioService.playBackground('celebration');
    await HapticService.success();
  }

  if (mounted) await checkPendingAchievements();
}

  /// ✅ NUEVO: Dialog para mostrar palabras faltantes (solo modo explorador)
  void _showMissingWordsDialog() {
    final l10n = AppLocalizations.of(context);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.list_alt, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.translate('boardWordsTitle'),
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: Container(
          width: double.maxFinite,
          constraints: const BoxConstraints(maxHeight: 400),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _buildAvailableWordsByCategory(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.translate('close')),
          ),
        ],
      ),
    );
  }

Future<void> _finishExplorerGame() async {
  if (_gameMode != PracticeMode.explorer) return;
  if (_scoreAlreadySaved) return;
  _scoreAlreadySaved = true;

  // Audio y haptic no bloquean
  unawaited(HapticService.medium());
  unawaited(AudioService.play('success'));

  // Mostrar resultado inmediatamente
  if (mounted) {
    setState(() {
      _isGameFinished = true;
    });
  }

  // Guardar stats y logros en background
  final foundWordsCopy = List<String>.from(_foundWords);
  final score = _totalScore;
  final size = _boardSize;
  unawaited(Future(() async {
    await StatsService.saveGame(
      won: foundWordsCopy.length >= 10,
      words: foundWordsCopy,
      totalScore: score,
      boardSize: size,
      timeSpent: 0,
    );

    // Para el bonus de ">80% completado" usamos la suma de OBJETIVOS mínimos
    // (alcanzable), no el total real del tablero (que puede ser de cientos).
    final totalPossible = [3, 4, 5, 6, 7].fold(0, (s, l) => s + _targetFor(l));
    final rankingScore = ScoreService.calculateSoloScore(
      words: foundWordsCopy,
      mode: GameMode.explorer,
      totalPossibleWords: totalPossible,
    );

    final isPremium = await ScoreSyncService.isPremium();
    if (isPremium) {
      final prefs = await SharedPreferences.getInstance();
      final playerId = prefs.getString('player_id') ?? '';
      final language = prefs.getString('player_language') ?? 'es';
      if (playerId.isNotEmpty) {
        unawaited(ScoreSyncService.syncImmediately(
          playerId: playerId,
          language: language,
          score: PendingScore(soloPts: rankingScore),
        ));
      } else {
        await ScoreService.addSoloScore(rankingScore, language: language);
      }
    } else {
      final prefs = await SharedPreferences.getInstance();
      final language = prefs.getString('player_language') ?? 'es';
      await ScoreService.addSoloScore(rankingScore, language: language);
    }

    await AchievementService.checkAchievements();
    if (mounted) await checkPendingAchievements();
  }));
}

  /// ✅ NUEVO: Construir lista de palabras encontradas y faltantes
  List<Widget> _buildFinishedWordsList() {
    final l10n = AppLocalizations.of(context);
    final wf = l10n.translate('wordsFound');
    final wfTitle = wf.isEmpty ? wf : '${wf[0].toUpperCase()}${wf.substring(1)}';
    List<Widget> widgets = [];
    
    // Título
    widgets.add(
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradientFor(context),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.list_alt, color: Colors.white, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '$wfTitle / ${l10n.translate('minWordsAvailable')} / ${l10n.translate('totalBoardWords')}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    
    widgets.add(const SizedBox(height: 12));
    
    // Por cada categoría
    for (int length in [3, 4, 5, 6, 7]) {
      final allWords = List<String>.from(_allPossibleWords[length] ?? []);

      // El total se fija ANTES de añadir palabras del jugador, para que sea
      // consistente con el contador mostrado durante la partida.
      final total = allWords.length;

      // Asegurar que las palabras encontradas por el jugador aparezcan en la lista
      // aunque no estuvieran en el cálculo previo (no afecta el denominador).
      for (final fw in _foundWords) {
        final fwLower = fw.toLowerCase();
        final fwLen = fwLower.length <= 6 ? fwLower.length : 7;
        if (fwLen == length && !allWords.contains(fwLower)) {
          allWords.add(fwLower);
        }
      }
      if (total == 0) continue;

      // Palabras encontradas por el jugador en esta categoría
      final foundWords = allWords.where((w) =>
        _foundWords.contains(w.toLowerCase())
      ).toList();

      final found = foundWords.length;

      // Palabras faltantes
      final missingWords = allWords.where((w) =>
        !_foundWords.contains(w.toLowerCase())
      ).toList();
      
      final target = _targetFor(length);
      final needToMin = (target - found) > 0 ? (target - found) : 0;
      final missingToMin = missingWords.take(needToMin).toList();
      final extra = missingWords.skip(needToMin).toList();
      final categoryName = length == 7 ? '7+' : '$length';
      final isComplete = found >= target;
      
      widgets.add(
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isComplete ? Colors.green.shade50 : Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isComplete ? Colors.green.shade300 : Colors.blue.shade200,
              width: 2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: isComplete ? Colors.green : AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$categoryName ${l10n.translate('letters')}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$found/$target · ${l10n.translate('explorerTotal')} $total',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isComplete ? Colors.green.shade700 : AppColors.primary,
                    ),
                  ),
                  if (isComplete) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.check_circle, color: Colors.green, size: 20),
                  ],
                ],
              ),
              
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ...foundWords.map((w) => _wordChip(w, _revealFound)),
                  ...missingToMin.map((w) => _wordChip(w, _revealMissing)),
                  ...extra.map((w) => _wordChip(w, _revealExtra)),
                ],
              ),
            ],
          ),
        ),
      );
    }
    
    return widgets;
  }


  Widget _buildStatRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  void _resetGame() {
    _showGameModeDialog();
  }

  void _togglePause() {
    setState(() => _isPaused = !_isPaused);
  }

  void _onCellTap(int row, int col) async {
    if (_isPaused || _timeRemaining == 0 || _isValidating || _isGameOver || _isGameFinished) return;

    final cellKey = '$row,$col';

    if (_currentPath.isEmpty) {
      await HapticService.light();
      await AudioService.play('tap');
      
      setState(() {
        _currentPath = [{'row': row, 'col': col}];
        _visitedCells = {cellKey};
        _currentWord = _board[row][col];
      });
      
      if (_selectionMode == SelectionMode.tap) {
        _startAutoValidationTimer();
      }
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
                .map((p) => _board[p['row']!][p['col']!])
                .join()
                .toUpperCase();
          });
          
          if (_selectionMode == SelectionMode.tap) {
            _startAutoValidationTimer();
          }
        } else {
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
                      .map((p) => _board[p['row']!][p['col']!])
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

  Future<void> _validateWord(String word) async {
    _autoValidationTimer?.cancel();
    
    await HapticService.medium();

    if (!mounted) return;
    final authProvider = context.read<AuthProvider>();
    final l10n = AppLocalizations.of(context);
    final userLanguage = authProvider.language;
    
    final isHintWord = (_gameMode != PracticeMode.explorer) &&
                       _hintWord != null && 
                       word.toLowerCase() == _hintWord!.toLowerCase();
    
    final isValid = DictionaryService.isValidWord(word, userLanguage);
    final alreadyFound = _foundWords.contains(word.toLowerCase()) || 
                         _foundWords.contains(word.toUpperCase());
    final isCorrect = isValid && !alreadyFound && word.length >= GameConfig.minWordLength;
    
    // Verificar bonus (solo clásico)
    bool isBonusWord = false;
    int bonusPoints = 0;
    
    if (_gameMode == PracticeMode.classic && _bonusWords != null && isCorrect) {
      for (var bonus in _bonusWords!) {
        if (!bonus.found && word.toUpperCase() == bonus.word.toUpperCase()) {
          bonusPoints = bonus.getCurrentPoints();
          bonus.found = true;
          isBonusWord = true;
          break;
        }
      }
    }
    
    setState(() {
      _isValidating = true;
      _isValidWord = isCorrect && !isHintWord;
    });

    await Future.delayed(const Duration(milliseconds: 100));

    if (isHintWord) {
      await AudioService.play('error');
      await HapticService.light();

      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.translate('hintWordNoPoints')),
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.purple,
        ),
      );
    } else if (isCorrect) {
      await AudioService.play('success');
      await HapticService.success();
      
      final points = ScoreService.pointsForWord(word);
      final totalPoints = points + bonusPoints;
      
      setState(() {
        _foundWords.add(word.toLowerCase());
        _totalScore += totalPoints;
        
        // ✅ Incrementar contador por longitud (modo explorador)
        if (_gameMode == PracticeMode.explorer) {
          final wordLength = word.length >= 7 ? 7 : word.length;
          _wordsFoundByLength[wordLength] = (_wordsFoundByLength[wordLength] ?? 0) + 1;

          // Verificar si alcanzó el OBJETIVO mínimo de la categoría.
          final target = _targetFor(wordLength);
          final found = _wordsFoundByLength[wordLength] ?? 0;

          if (target > 0 && found == target) {
            HapticService.success();
            
            if (!mounted) return;
            
            final categoryName = wordLength == 7 ? '7+' : '$wordLength';
            
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('🎉 ${l10n.translate('categoryComplete')}: $categoryName!'),
                duration: const Duration(seconds: 2),
                backgroundColor: Colors.green,
              ),
            );
          }
        }
      });

      if (word.length >= 7) {
        AchievementService.updateProgress('long_word_8', 1);
      }
      
      if (isBonusWord) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🎁 ${l10n.translate('bonusWords')}! +$bonusPoints pts'),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.purple,
          ),
        );
      }

      await Future.delayed(const Duration(milliseconds: 500));
    } else {
      await AudioService.play('error');
      await HapticService.error();

      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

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

    setState(() {
      _currentPath.clear();
      _visitedCells.clear();
      _currentWord = null;
      _isValidating = false;
    });
  }

@override
Widget build(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final cardBg = AppColors.surfaceFor(context);
  final cardTextPrimary = AppColors.textPrimaryFor(context);
  final cardDivider = isDark ? Colors.white.withValues(alpha: 0.12) : Colors.grey.shade300;

  // ✅ Si está calculando, mostrar SOLO overlay (pantalla completa)
  if (_isCalculatingWords) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _cancelBoardGeneration();
      },
      child: Scaffold(
        body: _buildLoadingOverlay(),
      ),
    );
  }
  
  if (_board.isEmpty) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(l10n.translate('loading')),
          ],
        ),
      ),
    );
  }

Future<void> showExitDialog() async {
  if (_isExiting) return;
  if (_isGameOver) {
    if (mounted && Navigator.of(context).canPop()) Navigator.of(context).pop();
    return;
  }

  setState(() => _isExiting = true);

  final nav = Navigator.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.translate('exitQuestion')),
      content: Text(
        _gameMode == PracticeMode.classic
            ? l10n.translate('exitWarning')
            : l10n.translate('exitWarningWithSave'),
      ),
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
    ),
  );

  if (confirmed != true) {
    if (mounted) setState(() => _isExiting = false);
    return;
  }

  // Salir inmediatamente para mejor UX
  if (mounted && nav.canPop()) {
    nav.pop();
  }

  // Guardar stats y logros en background (no bloquea la salida)
  if (_gameMode != PracticeMode.classic) {
    unawaited(Future(() async {
      await StatsService.saveGame(
        won: _foundWords.length >= 10,
        words: _foundWords,
        totalScore: _totalScore,
        boardSize: _boardSize,
        timeSpent: 0,
      );

      if (_gameMode == PracticeMode.infinite && _foundWords.isNotEmpty) {
        final rankingScore = ScoreService.calculateSoloScore(
          words: _foundWords.toList(),
          mode: GameMode.infinite,
        );

        final isPremium = await ScoreSyncService.isPremium();
        if (isPremium) {
          final prefs = await SharedPreferences.getInstance();
          final playerId = prefs.getString('player_id') ?? '';
          final language = prefs.getString('player_language') ?? 'es';
          if (playerId.isNotEmpty) {
            unawaited(ScoreSyncService.syncImmediately(
              playerId: playerId,
              language: language,
              score: PendingScore(soloPts: rankingScore),
            ));
          } else {
            await ScoreService.addSoloScore(rankingScore, language: language);
          }
        } else {
          final prefs = await SharedPreferences.getInstance();
          final language = prefs.getString('player_language') ?? 'es';
          await ScoreService.addSoloScore(rankingScore, language: language);
        }
      }

      await AchievementService.checkAchievements();
    }));
  }
}

  // ✅ PopScope intercepta el botón físico de atrás del móvil
  return PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, result) async {
      if (didPop) return;
      await showExitDialog();
    },
    child: Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: showExitDialog, // ✅ Mismo método, sin duplicar código
        ),
        title: Text(l10n.translate('singlePlayerMode')),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          if (!_isGameOver && _gameMode == PracticeMode.classic)
            IconButton(
              icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause),
              onPressed: _togglePause,
            ),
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
        ],
      ),
      body: Stack(
        children: [
          GestureDetector(
        onVerticalDragStart: (_) {},
        onHorizontalDragStart: (_) {},
        child: Container(
          decoration: BoxDecoration(
          gradient: AppColors.primaryGradientFor(context),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Stats panel
                Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(12),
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
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      if (_gameMode == PracticeMode.classic) ...[
                        _buildStatItem(
                          icon: Icons.timer,
                          label: l10n.translate('time'),
                          value: '${_timeRemaining ~/ 60}:${(_timeRemaining % 60).toString().padLeft(2, '0')}',
                          color: _timeRemaining <= 10 ? AppColors.error : AppColors.primary,
                        ),
                        Container(width: 2, height: 35, color: cardDivider),
                      ],
                      _buildStatItem(
                        icon: Icons.emoji_events,
                        label: l10n.translate('points'),
                        value: '$_totalScore',
                        color: AppColors.accent,
                      ),
                      Container(width: 2, height: 35, color: cardDivider),
                      _buildStatItem(
                        icon: Icons.check_circle,
                        label: l10n.translate('words'),
                        value: '${_foundWords.length}',
                        color: AppColors.success,
                      ),
                    ],
                  ),
                ),

                // Bonus panel (clásico)
                if (_gameMode == PracticeMode.classic && _bonusWords != null && !_isGameOver)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [Colors.purple.shade900, Colors.indigo.shade900]
                            : [Colors.purple.shade100, Colors.blue.shade100],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark ? Colors.purple.shade300 : Colors.purple,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.card_giftcard,
                              color: isDark ? Colors.purple.shade200 : Colors.purple,
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              l10n.translate('bonusWords'),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: cardTextPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ..._bonusWords!.map((bonus) => _buildBonusRow(bonus)),
                      ],
                    ),
                  ),

                // Contador de palabras (explorador)
                if (_gameMode == PracticeMode.explorer && !_isGameOver)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark ? cardBg : Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green, width: 2),
                    ),
                    child: Column(
                      children: [
                        Text(
                          l10n.translate('wordsAvailable'),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: cardTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildWordCounter(3),
                            _buildWordCounter(4),
                            _buildWordCounter(5),
                            _buildWordCounter(6),
                            _buildWordCounter('7+'),
                          ],
                        ),
                      ],
                    ),
                  ),

                // Botones de acción
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Hint (clásico e infinito)
                      if (_gameMode != PracticeMode.explorer && !_isGameOver)
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _hintsRemaining > 0 && !_isPaused ? _showHint : null,
                            icon: const Icon(Icons.lightbulb, size: 18),
                            label: Text(
                              '${l10n.translate('hints')}: $_hintsRemaining',
                              style: const TextStyle(fontSize: 13),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _hintsRemaining > 0 ? Colors.purple : Colors.grey,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),

                      // Nuevo tablero (infinito/explorador)
                      if ((_gameMode == PracticeMode.infinite || _gameMode == PracticeMode.explorer) &&
                          !_isGameOver && !_isGameFinished)
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _generateNewBoard,
                            icon: const Icon(Icons.refresh, size: 18),
                            label: Text(
                              l10n.translate('newBoard'),
                              style: const TextStyle(fontSize: 13),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),

                      // Botón Finalizar (solo explorador)
                      if (_gameMode == PracticeMode.explorer && !_isGameOver && !_isGameFinished)
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _finishExplorerGame,
                            icon: const Icon(Icons.flag, size: 18),
                            label: Text(
                              l10n.translate('finish'),
                              style: const TextStyle(fontSize: 13),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Board o palabras finalizadas
                if (_gameMode == PracticeMode.explorer && _isGameFinished)
                  Expanded(
                    child: _showBoardAfterFinish
                      ? Center(
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: _buildBoard(),
                          ),
                        )
                      : Container(
                          margin: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: _buildFinishedWordsList(),
                            ),
                          ),
                        ),
                  )
                else
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: _buildBoard(),
                      ),
                    ),
                  ),

                // Current word display
                Container(
                  height: 70,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: (_hintDisplayWord != null || _currentWord != null)
                        ? Container(
                            key: ValueKey(_hintDisplayWord ?? _currentWord),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: isDark ? cardBg : Colors.white.withValues(alpha: 0.95),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _hintDisplayWord != null ? Colors.purple : AppColors.primary,
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (_hintDisplayWord != null ? Colors.purple : AppColors.primary)
                                      .withValues(alpha: 0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    _hintDisplayWord ?? _currentWord!,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 2,
                                      color: _hintDisplayWord != null
                                          ? Colors.purple
                                          : AppColors.primary,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (_hintDisplayWord != null) ...[
                                  const SizedBox(height: 2),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.lightbulb, size: 12, color: Colors.purple),
                                      const SizedBox(width: 4),
                                      Text(
                                        l10n.translate('hint'),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.purple,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ] else if (_selectionMode == SelectionMode.tap &&
                                    _currentWord != null &&
                                    _currentWord!.length >= GameConfig.minWordLength) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.translate('autoValidating'),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.textSecondary,
                                      fontStyle: FontStyle.italic,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                          )
                        : const SizedBox.shrink(key: ValueKey('empty')),
                  ),
                ),

                const SizedBox(height: 8),

                // Toggle tablero/palabras + compartir (solo explorador finalizado)
                if (_gameMode == PracticeMode.explorer && _isGameFinished)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => setState(() => _showBoardAfterFinish = !_showBoardAfterFinish),
                            icon: Icon(
                              _showBoardAfterFinish ? Icons.list_alt : Icons.grid_4x4,
                              size: 18,
                            ),
                            label: Text(
                              _showBoardAfterFinish
                                  ? l10n.translate('showWords')
                                  : l10n.translate('showBoard'),
                              style: const TextStyle(fontSize: 13),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: () {
                            final text = '🎮 LETRIXA\n'
                                '🧭 ${l10n.translate('explorerMode')} · $_boardSize×$_boardSize\n'
                                '📝 ${_foundWords.length} ${l10n.translate('wordsFound')}\n'
                                '⭐ $_totalScore ${l10n.translate('points')}\n\n'
                                '${AppUrls.playStore}';
                            Share.share(text, subject: l10n.translate('shareResults'));
                          },
                          icon: const Icon(Icons.share_rounded, size: 18),
                          label: Text(
                            l10n.translate('share'),
                            style: const TextStyle(fontSize: 13),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Pause overlay
                if (_isPaused && _gameMode == PracticeMode.classic)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.pause_circle, color: Colors.white, size: 24),
                        const SizedBox(width: 10),
                        Text(
                          l10n.translate('gamePaused'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  const SizedBox(height: 50),

                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),

          // Consejos de la primera partida (una sola vez, y sin bloquear el
          // tablero: el reloj está corriendo).
          GameTipsOverlay(
            set: GameTipSet.practice,
            messageKeys: const ['tipBoardLink', 'tipMinLetters', 'tipHint'],
            targetKeys: [_boardKey, null, null],
          ),
        ],
      ),
    ),
  );
}

  Widget _buildBonusRow(BonusWord bonus) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                bonus.found ? Icons.check_circle : Icons.radio_button_unchecked,
                size: 18,
                color: bonus.found ? Colors.green : Colors.grey,
              ),
              const SizedBox(width: 6),
              Text(
                bonus.getDisplayWord(),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                  color: AppColors.textPrimaryFor(context),
                  decoration: bonus.found
                    ? TextDecoration.lineThrough
                    : null,
                ),
              ),
            ],
          ),
          if (!bonus.found)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '+${bonus.getCurrentPoints()}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ✅ Contador "14/15" — el denominador es el OBJETIVO mínimo, no el total real.
  Widget _buildWordCounter(dynamic length) {
    final lengthKey = length is int ? length : 7;
    final found = _wordsFoundByLength[lengthKey] ?? 0;
    final total = _targetFor(lengthKey);

    final isComplete = total > 0 && found >= total;
    final hasFound = found > 0;
    
    return Column(
      children: [
        Text(
          '$length',
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          '${total > 0 && found > total ? total : found}/$total',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isComplete ? Colors.green : (hasFound ? Colors.orange : Colors.grey),
          ),
        ),
      ],
    );
  }

  // Colores del revelado del explorador.
  static const Color _revealFound = Color(0xFF16A34A);    // verde: encontradas
  static const Color _revealMissing = Color(0xFFEA580C);  // naranja: faltaban (mínimo)
  static const Color _revealExtra = Color(0xFF2563EB);    // azul: extra del tablero

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 11, height: 11,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label,
            style: const TextStyle(
                fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      ],
    );
  }

  Widget _wordChip(String word, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color),
      ),
      child: Text(
        word.toUpperCase(),
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }

  // ✅ Palabras por categoría con 3 colores: encontradas (verde), las que
  // faltaron para el mínimo (naranja) y las extra hasta el total real (azul).
  List<Widget> _buildAvailableWordsByCategory() {
    final l10n = AppLocalizations.of(context);
    final List<Widget> widgets = [];

    // Leyenda de colores.
    widgets.add(
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [
            _legendDot(_revealFound, l10n.translate('explorerFound')),
            _legendDot(_revealMissing, l10n.translate('explorerMissingTarget')),
            _legendDot(_revealExtra, l10n.translate('explorerExtra')),
          ],
        ),
      ),
    );

    for (final length in [3, 4, 5, 6, 7]) {
      final all = List<String>.from(_allPossibleWords[length] ?? [])..sort();
      if (all.isEmpty) continue;

      final found =
          all.where((w) => _foundWords.contains(w.toLowerCase())).toList();
      final missing =
          all.where((w) => !_foundWords.contains(w.toLowerCase())).toList();
      final target = _targetFor(length);
      final needToMin =
          (target - found.length) > 0 ? (target - found.length) : 0;
      final missingToMin = missing.take(needToMin).toList();
      final extra = missing.skip(needToMin).toList();

      final categoryName = length == 7 ? '7+' : '$length';

      widgets.add(
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blue.shade200, width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$categoryName ${l10n.translate('letters')}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Encontradas / mínimo · total real del tablero.
                  Text(
                    '${found.length}/$target · ${l10n.translate('explorerTotal')} ${all.length}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ...found.map((w) => _wordChip(w, _revealFound)),
                  ...missingToMin.map((w) => _wordChip(w, _revealMissing)),
                  ...extra.map((w) => _wordChip(w, _revealExtra)),
                ],
              ),
            ],
          ),
        ),
      );
    }

    if (widgets.length == 1) {
      // Solo la leyenda → no había palabras (caso raro).
      widgets.add(
        Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Icon(Icons.check_circle, size: 64, color: Colors.green),
              const SizedBox(height: 16),
              Text(
                l10n.translate('foundAllWords'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return widgets;
  }

  Widget _buildBoard() {
    if (_selectionMode == SelectionMode.tap) {
      return GridView.builder(
        key: _boardKey,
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
    } else {
      return Listener(
        key: _boardKey,
        behavior: HitTestBehavior.opaque,
        onPointerDown: (event) {
          if (_isPaused || _timeRemaining == 0 || _isGameOver || _isGameFinished) return;
          
          final RenderBox? renderBox = _boardKey.currentContext?.findRenderObject() as RenderBox?;
          if (renderBox == null) return;
          
          final localPosition = renderBox.globalToLocal(event.position);
          final cell = _getCellFromPosition(localPosition);
          
          if (cell != null) {
            setState(() {
              _isDragging = true;
              _currentPath = [cell];
              _visitedCells = {'${cell['row']},${cell['col']}'};
              _currentWord = _board[cell['row']!][cell['col']!];
            });
            HapticService.light();
            AudioService.play('tap');
          }
        },
        onPointerMove: (event) {
          if (!_isDragging || _isPaused || _timeRemaining == 0 || _isGameOver || _isGameFinished) return;
          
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
                    .map((p) => _board[p['row']!][p['col']!])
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
        ),
      );
    }
  }

  Map<String, int>? _getCellFromPosition(Offset position) {
    final boardSize = _board.length;
    final RenderBox? renderBox = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    
    if (renderBox == null) return null;
    
    final size = renderBox.size;
    const spacing = 4.0;
    final totalSpacing = spacing * (boardSize - 1);
    final cellSize = (size.width - totalSpacing) / boardSize;
    
    int row = -1;
    int col = -1;
    
    double accY = 0;
    for (int r = 0; r < boardSize; r++) {
      if (position.dy >= accY && position.dy < accY + cellSize) {
        row = r;
        break;
      }
      accY += cellSize + spacing;
    }
    
    double accX = 0;
    for (int c = 0; c < boardSize; c++) {
      if (position.dx >= accX && position.dx < accX + cellSize) {
        col = c;
        break;
      }
      accX += cellSize + spacing;
    }
    
    if (row >= 0 && row < boardSize && col >= 0 && col < boardSize) {
      return {'row': row, 'col': col};
    }
    
    return null;
  }

  Widget _buildCell(int row, int col) {
    final letter = _board[row][col];
    final isInPath = _currentPath.any(
      (p) => p['row'] == row && p['col'] == col,
    );
    
    final isInHint = _isShowingHint && (_hintPath?.any(
      (p) => p['row'] == row && p['col'] == col,
    ) ?? false);

    Color cellColor;
    Color borderColor;
    Color textColor;

    final currentWord = _currentPath
        .map((p) => _board[p['row']!][p['col']!])
        .join()
        .toUpperCase();
    final isAlreadyFound = _foundWords.contains(currentWord) || 
                          _foundWords.contains(currentWord.toLowerCase());
    
    final isSelectingHintWord = (_gameMode != PracticeMode.explorer) &&
                                _hintWord != null && 
                                currentWord == _hintWord!.toUpperCase();
    
    if (_isGameFinished) {
      cellColor = Colors.white.withValues(alpha: 0.9);
      borderColor = Colors.grey.shade400;
      textColor = AppColors.textPrimary;
    } else if (isInHint) {
      cellColor = Colors.purple.shade400;
      borderColor = Colors.purple.shade700;
      textColor = Colors.white;
    } else if (_isValidating) {
      if (isSelectingHintWord && isInPath) {
        cellColor = Colors.amber.shade300;
        borderColor = Colors.amber.shade600;
        textColor = Colors.white;
      } else if (_isValidWord && isInPath) {
        cellColor = AppColors.success;
        borderColor = AppColors.success;
        textColor = Colors.white;
      } else if (!_isValidWord && isInPath) {
        if (isAlreadyFound) {
          cellColor = Colors.orange.shade400;
          borderColor = Colors.orange.shade600;
          textColor = Colors.white;
        } else {
          cellColor = AppColors.error;
          borderColor = AppColors.error;
          textColor = Colors.white;
        }
      } else {
        cellColor = AppColors.surface;
        borderColor = Colors.grey.shade700;
        textColor = Colors.white;
      }
    } else if (isSelectingHintWord && isInPath) {
      cellColor = Colors.amber.shade200;
      borderColor = Colors.amber.shade500;
      textColor = Colors.white;
    } else if (isAlreadyFound && isInPath) {
      cellColor = Colors.orange.shade300;
      borderColor = Colors.orange.shade600;
      textColor = Colors.white;
    } else if (isInPath) {
      cellColor = AppColors.primary;
      borderColor = AppColors.primary;
      textColor = Colors.white;
    } else {
      cellColor = AppColors.surface;
      borderColor = Colors.grey.shade700;
      textColor = Colors.white;
    }

    final fontSize = _board.length == 4 ? 34.0 : 
                     _board.length == 5 ? 28.0 : 
                     24.0;

    final cellWidget = Container(
      decoration: BoxDecoration(
        color: cellColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: borderColor,
          width: (isInPath || isInHint) ? 3 : 2,
        ),
        boxShadow: (isInPath || isInHint) ? [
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
            fontSize: fontSize,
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
    final labelColor = AppColors.textSecondaryFor(context);
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: labelColor,
          ),
        ),
      ],
    );
  }
  
  /// ✅ Overlay de loading con diseño mejorado y buen contraste
  Widget _buildLoadingOverlay() {
    final l10n = AppLocalizations.of(context);
    final percentage = (_calculationProgress * 100).toInt();
    
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.primary.withValues(alpha: 0.8),
            AppColors.accent,
          ],
        ),
      ),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 32),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,  // ✅ Fondo blanco sólido para buen contraste
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 30,
                offset: const Offset(0, 15),
                spreadRadius: 5,
              ),
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.3),
              width: 2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ✅ Icono de búsqueda animado
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary,
                      AppColors.accent,
                    ],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.search,
                  size: 40,
                  color: Colors.white,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // ✅ LETRI con mensaje
              AnimatedMascot(
                mood: MascotMood.thinking,
                phrase: l10n.translate('preparingBoard'),
                size: 100,
              ),
              
              const SizedBox(height: 20),
              
              Text(
                l10n.translate('analyzingWords'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,  // ✅ Texto oscuro sobre blanco
                  letterSpacing: 0.5,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 8),
              
              const Text(
                'Buscando todas las palabras posibles...',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,  // ✅ Gris oscuro sobre blanco
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 24),
              
              // ✅ Barra de progreso con gradiente
              Stack(
                children: [
                  Container(
                    height: 16,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: _calculationProgress,
                      minHeight: 16,
                      backgroundColor: Colors.transparent,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _calculationProgress < 1.0 ? AppColors.primary : Colors.green,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // ✅ Porcentaje con emoji
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    percentage < 100 ? Icons.hourglass_empty : Icons.check_circle,
                    color: percentage < 100 ? AppColors.primary : Colors.green,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$percentage%',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: percentage < 100 ? AppColors.primary : Colors.green,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 8),
              
              // ✅ Mensaje de estado
              Text(
                percentage < 30 ? '🎲 ${l10n.translate('loadingGeneratingBoard')}' :
                percentage < 90 ? '🔍 ${l10n.translate('loadingAnalyzingWords')}' :
                percentage < 100 ? '✨ ${l10n.translate('loadingAlmostReady')}' :
                '🎉 ${l10n.translate('loadingCompleted')}',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 20),

              // Botón Cancelar — siempre visible para que el usuario no
              // sienta la app bloqueada y pueda volver atrás al instante.
              TextButton.icon(
                onPressed: _cancelBoardGeneration,
                icon: const Icon(Icons.close, size: 18),
                label: Text(l10n.translate('cancel')),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}