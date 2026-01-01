import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/auth_provider.dart';
import '../models/game_room.dart';
import '../services/daily_challenge_service.dart';
import '../services/dictionary_service.dart';
import '../services/audio_service.dart';
import '../services/haptic_service.dart';
import '../services/achievement_service.dart';  // 🏆 NUEVO
import '../widgets/confetti_animation.dart';
import '../utils/constants.dart';


class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({super.key});

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  final GlobalKey _screenshotKey = GlobalKey();
  final GlobalKey _boardKey = GlobalKey();
  
  String? _dailyWord;
  List<List<String>> _board = [];
  List<List<LetterState>> _attemptStates = [];
  List<String> _attemptWords = [];
  int _currentAttempt = 0;
  bool _isCompleted = false;
  bool _isWon = false;
  bool _isLoading = true;
  int _challengeNumber = 0;
  GameLanguage _language = GameLanguage.es;
  bool _showConfetti = false;
  
  List<Map<String, int>> _currentPath = [];
  Set<String> _visitedCells = {};
  String? _currentWord;

  @override
  void initState() {
    super.initState();
    _initializeChallenge();
  }

  @override
  void dispose() {
    AudioService.stopAll();
    super.dispose();
  }

  Future<void> _initializeChallenge() async {
    final authProvider = context.read<AuthProvider>();
    _language = authProvider.language;
    
    // Obtener palabra del día y número del reto
    final word = await DailyChallengeService.getDailyWord(_language);
    _challengeNumber = DailyChallengeService.getChallengeNumber();
    
    // Generar tablero SIEMPRE (incluso si ya está completado)
    _board = await _generateBoardWithWord(word);
    
    // Inicializar intentos vacíos
    _attemptStates = List.generate(5, (_) => List.filled(7, LetterState.empty));
    _attemptWords = List.generate(5, (_) => '');
    
    setState(() {
      _dailyWord = word.toUpperCase();
    });
    
    // Verificar si ya se completó hoy
    final isCompleted = await DailyChallengeService.isTodayCompleted(_language);
    if (isCompleted) {
      final result = await DailyChallengeService.getTodayResult(_language);
      if (result != null) {
        // Reconstruir los intentos desde el resultado guardado
        final attempts = result['attempts'] as int;
        final won = result['won'] as bool;
        
        setState(() {
          _isCompleted = true;
          _isWon = won;
          _currentAttempt = attempts;
          _challengeNumber = result['challengeNumber'] as int;
          _isLoading = false;
        });
        
        // Mostrar diálogo de ya completado
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _showAlreadyCompletedDialog();
          }
        });
        return;
      }
    }
    
    setState(() {
      _isLoading = false;
    });
  }

  void _showAlreadyCompletedDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Icon(
              _isWon ? Icons.emoji_events : Icons.info_outline,
              color: _isWon ? Colors.amber.shade600 : Colors.blue.shade600,
              size: 32,
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Reto completado',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _isWon
                      ? [Colors.green.shade400, Colors.green.shade600]
                      : [Colors.blue.shade400, Colors.blue.shade600],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: (_isWon ? Colors.green : Colors.blue)
                        .withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Icon(
                    _isWon ? Icons.check_circle : Icons.cancel,
                    color: Colors.white,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _isWon
                        ? '¡Acertaste al intento $_currentAttempt!'
                        : 'No acertaste (5/5 intentos)',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _dailyWord!,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 4,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '¡Vuelve mañana para un nuevo reto!',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Cierra el diálogo
              Navigator.pop(context); // Vuelve a home
            },
            child: const Text('Cerrar'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _shareResult();
            },
            icon: const Icon(Icons.share),
            label: const Text('Compartir'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Future<List<List<String>>> _generateBoardWithWord(String word) async {
    final letters = word.toUpperCase().split('');
    final board = List.generate(6, (_) => List.generate(6, (_) => ''));
    
    final now = DateTime.now();
    final seed = now.year * 10000 + now.month * 100 + now.day + _language.index * 1000;
    final random = Random(seed);
    
    List<Map<String, int>> wordPath = [];
    bool placed = false;
    int attempts = 0;
    
    while (!placed && attempts < 200) {
      wordPath = [];
      
      int startRow = random.nextInt(4) + 1;
      int startCol = random.nextInt(4) + 1;
      
      wordPath.add({'row': startRow, 'col': startCol});
      
      bool pathValid = true;
      for (int i = 1; i < letters.length; i++) {
        final lastPos = wordPath.last;
        final lastRow = lastPos['row']!;
        final lastCol = lastPos['col']!;
        
        final adjacentPositions = <Map<String, int>>[];
        for (int dr = -1; dr <= 1; dr++) {
          for (int dc = -1; dc <= 1; dc++) {
            if (dr == 0 && dc == 0) continue;
            
            final newRow = lastRow + dr;
            final newCol = lastCol + dc;
            
            if (newRow >= 0 && newRow < 6 && newCol >= 0 && newCol < 6) {
              final cellKey = '$newRow,$newCol';
              final isUsed = wordPath.any((p) => '${p['row']},${p['col']}' == cellKey);
              if (!isUsed) {
                adjacentPositions.add({'row': newRow, 'col': newCol});
              }
            }
          }
        }
        
        if (adjacentPositions.isEmpty) {
          pathValid = false;
          break;
        }
        
        wordPath.add(adjacentPositions[random.nextInt(adjacentPositions.length)]);
      }
      
      if (pathValid && wordPath.length == letters.length) {
        placed = true;
      }
      attempts++;
    }
    
    if (!placed || wordPath.length != letters.length) {
      wordPath = [];
      final startRow = 2;
      final startCol = 0;
      for (int i = 0; i < letters.length; i++) {
        if (startCol + i < 6) {
          wordPath.add({'row': startRow, 'col': startCol + i});
        }
      }
    }
    
    for (int i = 0; i < wordPath.length && i < letters.length; i++) {
      final pos = wordPath[i];
      board[pos['row']!][pos['col']!] = letters[i];
    }
    
    final allLetters = <String>[];
    LetterDistribution.letters.forEach((letter, count) {
      for (int i = 0; i < count; i++) {
        allLetters.add(letter);
      }
    });
    
    for (int i = 0; i < 6; i++) {
      for (int j = 0; j < 6; j++) {
        if (board[i][j].isEmpty) {
          board[i][j] = allLetters[random.nextInt(allLetters.length)];
        }
      }
    }
    
    return board;
  }

  void _onCellTap(int row, int col) async {
    if (_isCompleted || _currentAttempt >= 5) return;
    
    final cellKey = '$row,$col';
    
    if (_currentPath.isEmpty) {
      await HapticService.light();
      await AudioService.play('tap');
      
      setState(() {
        _currentPath = [{'row': row, 'col': col}];
        _visitedCells = {cellKey};
        _currentWord = _board[row][col];
      });
    } else {
      final lastCell = _currentPath.last;
      final lastRow = lastCell['row']!;
      final lastCol = lastCell['col']!;
      
      if (row == lastRow && col == lastCol) {
        await HapticService.light();
        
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
          }
        }
      }
    }
  }

  Future<void> _submitAttempt() async {
    if (_currentPath.length != 7 || _currentWord == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes formar una palabra de 7 letras'),
          backgroundColor: AppColors.error,
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }
    
    if (_isCompleted || _currentAttempt >= 5) return;
    
    await HapticService.medium();
    
    final word = _currentWord!.toUpperCase();
    
    final states = _evaluateAttempt(word, _dailyWord!);
    
    final isWinner = word == _dailyWord;
    
    setState(() {
      _attemptWords[_currentAttempt] = word;
      _attemptStates[_currentAttempt] = states;
      
      _currentPath.clear();
      _visitedCells.clear();
      _currentWord = null;
      
      _currentAttempt++;
    });
    
    if (isWinner) {
      setState(() {
        _isWon = true;
        _isCompleted = true;
      });
      await _saveResult(true, _currentAttempt);
      
      // 🏆 NUEVO: Actualizar logros al ganar
      await AchievementService.updateProgress('daily_first', 1);
      
      // 🏆 NUEVO: Si fue primer intento
      if (_currentAttempt == 1) {
        await AchievementService.updateProgress('daily_first_try', 1);
      }
      
      // 🏆 NUEVO: Verificar todos los logros
      await AchievementService.checkAchievements();
      
      _celebrateWin();
    } else if (_currentAttempt >= 5) {
      setState(() {
        _isCompleted = true;
      });
      await _saveResult(false, 5);
      
      // 🏆 NUEVO: Verificar logros incluso si no se ganó
      await AchievementService.checkAchievements();
      
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        _showFailureDialog();
      }
    } else {
      await AudioService.play('error');
      await HapticService.medium();
    }
  }

  Future<void> _celebrateWin() async {
    await AudioService.playBackground('celebration');
    await HapticService.success();
    
    setState(() => _showConfetti = true);
    
    await Future.delayed(const Duration(seconds: 2));
    
    if (mounted) {
      _showSuccessDialog();
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Icon(Icons.emoji_events, color: Colors.amber.shade600, size: 32),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                '¡Felicidades!',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade400, Colors.green.shade600],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    'Acertado en $_currentAttempt ${_currentAttempt == 1 ? "intento" : "intentos"}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _dailyWord!,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 4,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '¡Vuelve mañana para un nuevo reto!',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Cerrar'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _shareResult();
            },
            icon: const Icon(Icons.share),
            label: const Text('Compartir'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  void _showFailureDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Icon(Icons.cancel, color: Colors.red.shade600, size: 32),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Intentos agotados',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'La palabra correcta era:',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.accent],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                _dailyWord!,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '¡Vuelve mañana para un nuevo reto!',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Cerrar'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _shareResult();
            },
            icon: const Icon(Icons.share),
            label: const Text('Compartir'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  List<LetterState> _evaluateAttempt(String attempt, String target) {
    attempt = attempt.toUpperCase();
    target = target.toUpperCase();
    
    final states = List<LetterState>.filled(7, LetterState.wrong);
    final targetLetters = target.split('');
    final attemptLetters = attempt.split('');
    final used = List.filled(7, false);
    
    for (int i = 0; i < 7; i++) {
      if (attemptLetters[i] == targetLetters[i]) {
        states[i] = LetterState.correct;
        used[i] = true;
      }
    }
    
    for (int i = 0; i < 7; i++) {
      if (states[i] == LetterState.correct) continue;
      
      for (int j = 0; j < 7; j++) {
        if (!used[j] && attemptLetters[i] == targetLetters[j]) {
          states[i] = LetterState.present;
          used[j] = true;
          break;
        }
      }
    }
    
    return states;
  }

  Future<void> _saveResult(bool won, int attempts) async {
    await DailyChallengeService.saveChallengeResult(
      challengeNumber: _challengeNumber,
      won: won,
      attempts: attempts,
      language: _language,
      word: _dailyWord!,
    );
  }

  Future<void> _shareResult() async {
    try {
      String attemptText;
      if (_isWon) {
        attemptText = 'Acertado en $_currentAttempt ${_currentAttempt == 1 ? "intento" : "intentos"}';
      } else {
        attemptText = 'No acertado (5/5 intentos)';
      }
      
      String emojiGrid = '';
      final attemptsToShow = _isWon ? _currentAttempt : 5;
      for (int i = 0; i < attemptsToShow; i++) {
        for (int j = 0; j < 7; j++) {
          final state = _attemptStates[i][j];
          switch (state) {
            case LetterState.correct:
              emojiGrid += '🟩';
              break;
            case LetterState.present:
              emojiGrid += '🟨';
              break;
            case LetterState.wrong:
              emojiGrid += '🟥';
              break;
            case LetterState.empty:
              emojiGrid += '⬜';
              break;
          }
        }
        emojiGrid += '\n';
      }
      
      final resultText = '''
🎯 LETRIXA - Reto Diario #$_challengeNumber

${_isWon ? '✅' : '❌'} $attemptText

$emojiGrid
¿Puedes hacerlo mejor? ¡Descarga LETRIXA!
''';
      
      await Share.share(
        resultText,
        subject: 'Mi resultado en LETRIXA - Reto Diario #$_challengeNumber',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al compartir: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Color _getLetterColor(LetterState state) {
    switch (state) {
      case LetterState.correct:
        return Colors.green.shade600;
      case LetterState.present:
        return Colors.orange.shade400;
      case LetterState.wrong:
        return Colors.red.shade600;
      case LetterState.empty:
        return Colors.transparent;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Reto Diario'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    
    return ConfettiAnimation(
      shouldPlay: _showConfetti,
      child: RepaintBoundary(
        key: _screenshotKey,
        child: Scaffold(
          appBar: AppBar(
            
            title: const Text('Reto Diario'),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            actions: _isCompleted
                ? [
                    IconButton(
                      icon: const Icon(Icons.share),
                      onPressed: _shareResult,
                    ),
                  ]
                : null,
          ),
          body: Container(
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
            ),
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.orange.shade400, Colors.deepOrange.shade600],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.orange.withValues(alpha: 0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.emoji_events, color: Colors.white, size: 28),
                                  SizedBox(width: 12),
                                  Flexible(
                                    child: Text(
                                      'RETO DIARIO',
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                      textAlign: TextAlign.center,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Reto #$_challengeNumber',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _isCompleted
                                    ? (_isWon
                                        ? '✅ ¡Acertado al intento nº $_currentAttempt!'
                                        : '❌ No acertado - Era: $_dailyWord')
                                    : 'Encuentra la palabra de 7 letras',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        if (!_isCompleted)
                          Container(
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
                            child: Column(
                              children: [
                                const Text(
                                  'Toca las letras para formar una palabra de 7 letras',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                AspectRatio(
                                  aspectRatio: 1,
                                  child: GridView.builder(
                                    key: _boardKey,
                                    physics: const NeverScrollableScrollPhysics(),
                                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 6,
                                      crossAxisSpacing: 4,
                                      mainAxisSpacing: 4,
                                    ),
                                    itemCount: 36,
                                    itemBuilder: (context, index) {
                                      final row = index ~/ 6;
                                      final col = index % 6;
                                      final letter = _board[row][col];
                                      final isInPath = _currentPath.any(
                                        (p) => p['row'] == row && p['col'] == col,
                                      );
                                      
                                      Color cellColor;
                                      Color borderColor;
                                      Color textColor;
                                      
                                      if (isInPath) {
                                        cellColor = AppColors.primary;
                                        borderColor = AppColors.primary;
                                        textColor = Colors.white;
                                      } else {
                                        cellColor = AppColors.surface;
                                        borderColor = Colors.grey.shade300;
                                        textColor = AppColors.textPrimary;
                                      }
                                      
                                      return GestureDetector(
                                        onTap: () => _onCellTap(row, col),
                                        behavior: HitTestBehavior.opaque,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: cellColor,
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(
                                              color: borderColor,
                                              width: isInPath ? 3 : 2,
                                            ),
                                          ),
                                          child: Center(
                                            child: Text(
                                              letter,
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: textColor,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 16),
                                
                                if (_currentWord != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: AppColors.primary,
                                        width: 2,
                                      ),
                                    ),
                                    child: Text(
                                      _currentWord!,
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 2,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                
                                const SizedBox(height: 16),
                                
                                if (_currentWord != null && _currentWord!.length == 7)
                                  ElevatedButton(
                                    onPressed: _submitAttempt,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.success,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 48,
                                        vertical: 16,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text(
                                      'ENVIAR',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        
                        const SizedBox(height: 24),
                        
                        Container(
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
                          child: Column(
                            children: [
                              Text(
                                'Intentos ($_currentAttempt/5)',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              ...List.generate(5, (attemptIndex) {
                                final states = _attemptStates[attemptIndex];
                                final word = _attemptWords[attemptIndex];
                                
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: List.generate(7, (letterIndex) {
                                      final letter = letterIndex < word.length 
                                          ? word[letterIndex] 
                                          : '';
                                      final state = states[letterIndex];
                                      
                                      final availableWidth = constraints.maxWidth - 32 - 48;
                                      final cellSize = (availableWidth / 7) - 8;
                                      
                                      return Container(
                                        width: cellSize.clamp(30.0, 44.0),
                                        height: cellSize.clamp(30.0, 44.0),
                                        margin: const EdgeInsets.all(2),
                                        decoration: BoxDecoration(
                                          color: state != LetterState.empty
                                              ? _getLetterColor(state)
                                              : Colors.grey.shade200,
                                          border: Border.all(
                                            color: state != LetterState.empty
                                                ? _getLetterColor(state)
                                                : Colors.grey.shade400,
                                            width: state != LetterState.empty ? 0 : 2,
                                          ),
                                          borderRadius: BorderRadius.circular(8),
                                          boxShadow: state != LetterState.empty
                                              ? [
                                                  BoxShadow(
                                                    color: _getLetterColor(state).withValues(alpha: 0.3),
                                                    blurRadius: 4,
                                                    offset: const Offset(0, 2),
                                                  ),
                                                ]
                                              : null,
                                        ),
                                        child: Center(
                                          child: Text(
                                            letter,
                                            style: TextStyle(
                                              fontSize: (cellSize * 0.45).clamp(14.0, 20.0),
                                              fontWeight: FontWeight.bold,
                                              color: state != LetterState.empty
                                                  ? Colors.white
                                                  : AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum LetterState {
  empty,
  correct,
  present,
  wrong,
}