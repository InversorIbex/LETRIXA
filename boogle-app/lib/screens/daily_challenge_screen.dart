// screens/daily_challenge_screen.dart - VERSIÓN CON LETRI
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/auth_provider.dart';
import '../models/game_room.dart';
import '../services/daily_challenge_service.dart';
import '../services/audio_service.dart';
import '../services/haptic_service.dart';
import '../services/achievement_service.dart';
import '../widgets/confetti_animation.dart';
import '../utils/constants.dart';
import '../utils/app_localizations.dart';
import 'main_screen.dart';
import '../widgets/mascot_widget.dart';
import '../services/mascot_service.dart';
import '../mixins/achievement_checker_mixin.dart';

class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({super.key});

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen>
    with AchievementCheckerMixin {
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
  GameLanguage _language = GameLanguage.enGB;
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

  // Verifica logros y muestra los pendientes sin bloquear UI
  void _checkAchievementsInBackground() async {
    if (!mounted) return;
    await AchievementService.checkAchievements();
    if (!mounted) return;
    await checkPendingAchievements();
  }

  Future<void> _initializeChallenge() async {
    final authProvider = context.read<AuthProvider>();
    
    final userLanguage = authProvider.language ?? authProvider.getLanguageOrDetect();
    _language = userLanguage;
    
    debugPrint('🎯 Inicializando desafío diario para idioma: ${_language.displayName}');
    
    final word = await DailyChallengeService.getDailyWord(_language);
    _challengeNumber = DailyChallengeService.getChallengeNumber();
    
    debugPrint('🎯 Palabra del día: $word (Desafío #$_challengeNumber)');
    
    _board = await _generateBoardWithWord(word);
    
    _attemptStates = List.generate(5, (_) => List.filled(7, LetterState.empty));
    _attemptWords = List.generate(5, (_) => '');
    
    setState(() {
      _dailyWord = word.toUpperCase();
    });
    
    final isCompleted = await DailyChallengeService.isTodayCompleted(_language);
    debugPrint('🔍 ¿Ya completado hoy en ${_language.displayName}? $isCompleted');
    
    if (isCompleted) {
      final result = await DailyChallengeService.getTodayResult(_language);
      if (result != null) {
        final attempts = result['attempts'] as int;
        final won = result['won'] as bool;
        
        setState(() {
          _isCompleted = true;
          _isWon = won;
          _currentAttempt = attempts;
          _challengeNumber = result['challengeNumber'] as int;
          _isLoading = false;
        });
        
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

  void _returnToHome() {
    if (!mounted) return;
    
    final mainScreenState = context.findAncestorStateOfType<MainScreenState>();
    if (mainScreenState != null) {
      mainScreenState.onItemTapped(0);
    }
  }

  void _showAlreadyCompletedDialog() {
    final localizations = AppLocalizations.of(context);
    
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) => AlertDialog(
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
            Expanded(
              child: Text(
                localizations.translate('challengeCompleted'),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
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
                          ? '${localizations.translate('correctIn')} $_currentAttempt ${_currentAttempt == 1 ? localizations.translate('attempt') : localizations.translate('attempts')}'
                          : localizations.translate('notCorrect'),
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
              
              // ✅ CORREGIDO: Overflow fix con Flexible
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Text(
                      _language.flag,
                      style: const TextStyle(fontSize: 24),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '${localizations.translate('completedIn')} ${_language.displayName}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.blue.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              Text(
                localizations.translate('comeTomorrow'),
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 8),
              Text(
                localizations.translate('tryOtherLanguage'),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await AudioService.stopBackground();
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
              _returnToHome();
            },
            child: Text(localizations.translate('close')),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              await AudioService.stopBackground();
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
              _shareResult();
            },
            icon: const Icon(Icons.share),
            label: Text(localizations.translate('share')),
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
    final seed = now.year * 10000 + 
                 now.month * 100 + 
                 now.day + 
                 _language.index * 1000;
    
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
      const startRow = 2;
      const startCol = 0;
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
      
      // ✅ Si tocas la última letra, DESHACER solo esa letra
      if (row == lastRow && col == lastCol) {
        await HapticService.light();
        
        setState(() {
          _currentPath.removeLast();
          _visitedCells.remove(cellKey);
          _currentWord = _currentPath.isEmpty
              ? null
              : _currentPath
                  .map((p) => _board[p['row']!][p['col']!])
                  .join()
                  .toUpperCase();
        });
        return;
      }
      
      // ✅ Permitir deshacer paso por paso (tocar penúltima letra)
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
    final localizations = AppLocalizations.of(context);
    
    if (_currentPath.length != 7 || _currentWord == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.translate('must7Letters')),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 1),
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
      
      // ✅ MOSTRAR DIÁLOGO INMEDIATAMENTE
      if (mounted) {
        _showSuccessDialog();
      }
      
      // ✅ Todo lo demás en background (música, confetti, guardado, logros)
      _celebrateWinInBackground();
      
      // Guardar resultado en background
      _saveResult(true, _currentAttempt);
      
      // Logros en background (no bloquean)
      AchievementService.updateProgress('daily_first', 1).then((_) {
        if (_currentAttempt == 1) {
          AchievementService.updateProgress('daily_first_try', 1).then((_) {
            _checkAchievementsInBackground();
          });
        } else {
          _checkAchievementsInBackground();
        }
      });
    } else if (_currentAttempt >= 5) {
      setState(() {
        _isCompleted = true;
      });
      await _saveResult(false, 5);
      
      // ✅ Logros en background
      _checkAchievementsInBackground();
      
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        _showFailureDialog();
      }
    } else {
      await AudioService.play('error');
      await HapticService.medium();
    }
  }

  // ✅ NUEVO: Celebración en background (música, confetti) sin bloquear
  void _celebrateWinInBackground() async {
    // Música en loop continuo (no esperamos)
    AudioService.playBackground('celebration', loop: true);
    HapticService.success();
    
    // Confetti (sin esperar)
    if (mounted) {
      setState(() => _showConfetti = true);
    }
  }

  // ✅ DIÁLOGO DE ÉXITO CON LETRI
  void _showSuccessDialog() {
    final localizations = AppLocalizations.of(context);
    
    // ✅ OBTENER MASCOTA Y FRASE
    final mascotData = MascotService.getDailyChallengeData(
      context: context,
      isSuccess: true,
      attempts: _currentAttempt,
    );
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        contentPadding: const EdgeInsets.all(20),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 🎨 LETRI ANIMADO CON FRASE
              AnimatedMascot(
                mood: mascotData.mood,
                phrase: mascotData.phrase,
                size: 140,
              ),
              
              const SizedBox(height: 16),
              
              // ✅ Título
              Text(
                localizations.translate('congratulations'),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 12),
              
              // ℹ️ Info
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.green.shade400, Colors.green.shade600],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.white, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      '${localizations.translate('correctIn')} $_currentAttempt ${_currentAttempt == 1 ? localizations.translate('attempt') : localizations.translate('attempts')}',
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
                localizations.translate('comeTomorrow'),
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await AudioService.stopBackground();
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
              _returnToHome();
            },
            child: Text(localizations.translate('close')),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              await AudioService.stopBackground();
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
              _shareResult();
            },
            icon: const Icon(Icons.share),
            label: Text(localizations.translate('share')),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // ✅ DIÁLOGO DE FALLO CON LETRI
  void _showFailureDialog() {
    final localizations = AppLocalizations.of(context);
    
    // ✅ OBTENER MASCOTA Y FRASE
    final mascotData = MascotService.getDailyChallengeData(
      context: context,
      isSuccess: false,
      attempts: 5,
    );
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        contentPadding: const EdgeInsets.all(20),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 🎨 LETRI TRISTE CON FRASE MOTIVADORA
              AnimatedMascot(
                mood: mascotData.mood,
                phrase: mascotData.phrase,
                size: 140,
              ),
              
              const SizedBox(height: 16),
              
              // ✅ Título
              Text(
                localizations.translate('gameOver'),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 12),
              
              // ℹ️ Mostrar palabra correcta
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.orange.shade300,
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      localizations.translate('wordWas'),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _dailyWord!,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange.shade700,
                        letterSpacing: 4,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              Text(
                localizations.translate('keepTrying'),
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _returnToHome();
            },
            child: Text(
              localizations.translate('close'),
              style: const TextStyle(fontSize: 16),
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
    
    debugPrint('💾 Resultado guardado para ${_language.displayName}: ${won ? "GANADO" : "PERDIDO"} en $attempts intentos');
  }

  Future<void> _shareResult() async {
    final localizations = AppLocalizations.of(context);
    
    try {
      String attemptText;
      if (_isWon) {
        attemptText = '${localizations.translate('correctIn')} $_currentAttempt ${_currentAttempt == 1 ? localizations.translate('attempt') : localizations.translate('attempts')}';
      } else {
        attemptText = localizations.translate('notCorrect');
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
🎯 LETRIXA - ${localizations.translate('dailyChallenge')} #$_challengeNumber
${_language.flag} ${_language.displayName}

${_isWon ? '✅' : '❌'} $attemptText

$emojiGrid
${localizations.translate('canYouDoBetter')}
''';
      
      await Share.share(
        resultText,
        subject: 'LETRIXA - ${localizations.translate('dailyChallenge')} #$_challengeNumber',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${localizations.translate('errorSharing')}: $e'),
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
    final localizations = AppLocalizations.of(context);
    
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(localizations.translate('dailyChallenge')),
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
            automaticallyImplyLeading: false,
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(localizations.translate('dailyChallenge')),
                const SizedBox(width: 8),
                Text(
                  _language.flag,
                  style: const TextStyle(fontSize: 20),
                ),
              ],
            ),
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
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.emoji_events, color: Colors.white, size: 28),
                                  const SizedBox(width: 12),
                                  Flexible(
                                    child: Text(
                                      localizations.translate('dailyChallenge').toUpperCase(),
                                      style: const TextStyle(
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
                                '${localizations.translate('challenge')} #$_challengeNumber',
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
                                        ? '✅ ${localizations.translate('correctIn')} $_currentAttempt!'
                                        : '❌ ${localizations.translate('notCorrect')} - ${localizations.translate('wordWas')}: $_dailyWord')
                                    : localizations.translate('find7Letters'),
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
                                Text(
                                  localizations.translate('tapLetters'),
                                  style: const TextStyle(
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
                                        borderColor = Colors.grey.shade700;
                                        textColor = Colors.white;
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
                                    child: Text(
                                      localizations.translate('submit').toUpperCase(),
                                      style: const TextStyle(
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
                                '${localizations.translate('attempts')} ($_currentAttempt/5)',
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