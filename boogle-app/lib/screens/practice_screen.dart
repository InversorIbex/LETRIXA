// screens/practice_screen.dart - VERSIÓN CORREGIDA
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/auth_provider.dart';
import '../services/game_service.dart';
import '../services/dictionary_service.dart';
import '../services/stats_service.dart';
import '../services/audio_service.dart';
import '../services/haptic_service.dart';
import '../services/achievement_service.dart';
import '../utils/constants.dart';

enum SelectionMode {
  tap,  // Seleccionar letra por letra
  drag, // Arrastrar sobre las letras
}

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final GlobalKey _boardKey = GlobalKey();
  
  int _boardSize = 4;
  List<List<String>> _board = [];
  List<String> _foundWords = [];
  int _totalScore = 0;
  int _timeRemaining = 0;
  bool _isPaused = false;
  bool _isGameOver = false;
  bool _isValidating = false;
  bool _isValidWord = false;
  bool _isDragging = false;
  
  SelectionMode _selectionMode = SelectionMode.drag;
  
  Timer? _timer;
  Timer? _autoValidationTimer;
  
  List<Map<String, int>> _currentPath = [];
  Set<String> _visitedCells = {};
  String? _currentWord;

  @override
  void initState() {
    super.initState();
    _loadSelectionMode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showBoardSizeDialog();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _autoValidationTimer?.cancel();
    AudioService.stopAll();
    super.dispose();
  }

  Future<void> _loadSelectionMode() async {
    final prefs = await SharedPreferences.getInstance();
    final modeIndex = prefs.getInt('selection_mode') ?? 1; // Default: drag
    
    if (!mounted) return; // 🔧 VERIFICAR MOUNTED
    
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
    
    // Limpiar selección actual al cambiar de modo
    setState(() {
      _currentPath.clear();
      _visitedCells.clear();
      _currentWord = null;
    });
    
    _autoValidationTimer?.cancel();
    
    await HapticService.light();
    
    if (!mounted) return; // 🔧 VERIFICAR MOUNTED
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _selectionMode == SelectionMode.tap 
              ? 'Modo: Toca letra por letra (auto-valida)'
              : 'Modo: Arrastra sobre las letras',
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  void _showBoardSizeDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Selecciona el tamaño',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildSizeOption(4, '4x4', 'Fácil - 1 minuto', Colors.green),
            const SizedBox(height: 12),
            _buildSizeOption(5, '5x5', 'Medio - 1.5 minutos', Colors.orange),
            const SizedBox(height: 12),
            _buildSizeOption(6, '6x6', 'Difícil - 2 minutos', Colors.red),
          ],
        ),
      ),
    );
  }

  Widget _buildSizeOption(int size, String label, String time, Color color) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        _startGame(size);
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
            Column(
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
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _startGame(int size) {
    setState(() {
      _boardSize = size;
      _board = GameService.generateBoard(size);
      _foundWords.clear();
      _totalScore = 0;
      _timeRemaining = GameConfig.boardSizes[size] ?? 60;
      _isPaused = false;
      _isGameOver = false;
      _currentPath.clear();
      _visitedCells.clear();
      _currentWord = null;
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isPaused && _timeRemaining > 0) {
        setState(() => _timeRemaining--);
      } else if (_timeRemaining == 0) {
        _endGame();
      }
    });
  }

  void _endGame() async {
    _timer?.cancel();
    _autoValidationTimer?.cancel();
    setState(() => _isGameOver = true);

    // 🔧 CORREGIDO: Guardar estadísticas
    await StatsService.saveGame(
      won: _foundWords.length >= 10,
      words: _foundWords,
      totalScore: _totalScore,
      boardSize: _boardSize,
      timeSpent: (GameConfig.boardSizes[_boardSize] ?? 60) - _timeRemaining,
    );

    // 🏆 Verificar logros al finalizar el juego
    await AchievementService.checkAchievements();

    if (_foundWords.length >= 15) {
      await AudioService.playBackground('celebration');
      await HapticService.success();
    }

    if (!mounted) return; // 🔧 VERIFICAR MOUNTED

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _foundWords.length >= 10 ? Icons.emoji_events : Icons.check_circle,
              color: _foundWords.length >= 10 ? Colors.amber : AppColors.success,
              size: 28,
            ),
            const SizedBox(width: 8),
            const Flexible(
              child: Text(
                '¡Juego Terminado!',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Puntuación: $_totalScore',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text('Palabras encontradas: ${_foundWords.length}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Salir'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _resetGame();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Jugar de nuevo'),
          ),
        ],
      ),
    );
  }

  void _resetGame() {
    _showBoardSizeDialog();
  }

  void _togglePause() {
    setState(() => _isPaused = !_isPaused);
  }

  void _onCellTap(int row, int col) async {
    if (_isPaused || _timeRemaining == 0 || _isValidating || _isGameOver) return;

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
    
    if (_currentWord != null && _currentWord!.length >= GameConfig.minWordLength) {
      _autoValidationTimer = Timer(const Duration(milliseconds: 800), () {
        if (_currentWord != null && _currentWord!.length >= GameConfig.minWordLength) {
          _validateWord(_currentWord!);
        }
      });
    }
  }

  // 🔧 MÉTODO CORREGIDO - Sin errores de BuildContext
  Future<void> _validateWord(String word) async {
    _autoValidationTimer?.cancel();
    
    await HapticService.medium();
    
    setState(() {
      _isValidating = true;
      _isValidWord = false;
    });

    await Future.delayed(const Duration(milliseconds: 100));

    // 🔧 CORRECCIÓN: Capturar authProvider ANTES de más operaciones async
    if (!mounted) return;
    final authProvider = context.read<AuthProvider>();
    final userLanguage = authProvider.language;
    
    // Ahora podemos hacer validaciones sin problemas
    final isValid = DictionaryService.isValidWord(word, userLanguage);
    final alreadyFound = _foundWords.contains(word.toLowerCase()) || 
                         _foundWords.contains(word.toUpperCase());

    if (isValid && !alreadyFound && word.length >= GameConfig.minWordLength) {
      await AudioService.play('success');
      await HapticService.success();
      
      final points = word.length - 2;
      setState(() {
        _isValidWord = true;
        _foundWords.add(word.toLowerCase());
        _totalScore += points;
      });

      // 🏆 Verificar logros después de encontrar una palabra válida
      await AchievementService.checkAchievements();
      
      // 🏆 Verificar logro de palabra larga (7+ letras)
      if (word.length >= 7) {
        await AchievementService.updateProgress('long_word', 1);
      }

      await Future.delayed(const Duration(milliseconds: 500));
    } else {
      await AudioService.play('error');
      await HapticService.error();
      
      setState(() {
        _isValidWord = false;
      });

      await Future.delayed(const Duration(milliseconds: 500));

      // 🔧 VERIFICAR MOUNTED antes de usar context
      if (!mounted) return;

      String message;
      if (alreadyFound) {
        message = 'Palabra ya encontrada';
      } else if (!isValid) {
        message = 'Palabra no válida';
      } else {
        message = 'Palabra muy corta (mínimo 3 letras)';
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
    if (_board.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_isGameOver) {
              Navigator.pop(context);
            } else {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('¿Salir?'),
                  content: const Text('Si sales ahora, perderás tu progreso.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Salir'),
                    ),
                  ],
                ),
              );
            }
          },
        ),
        title: const Text('Modo Práctica'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          if (!_isGameOver)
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
                ? 'Modo: Tap (auto-valida)' 
                : 'Modo: Arrastrar',
          ),
        ],
      ),
      body: GestureDetector(
        onVerticalDragStart: (_) {},
        onHorizontalDragStart: (_) {},
        child: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient,
          ),
          child: SafeArea(
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.all(16),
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
                        icon: Icons.timer,
                        label: 'Tiempo',
                        value: '${_timeRemaining ~/ 60}:${(_timeRemaining % 60).toString().padLeft(2, '0')}',
                        color: _timeRemaining <= 10 ? AppColors.error : AppColors.primary,
                      ),
                      Container(
                        width: 2,
                        height: 40,
                        color: Colors.grey.shade300,
                      ),
                      _buildStatItem(
                        icon: Icons.emoji_events,
                        label: 'Puntos',
                        value: '$_totalScore',
                        color: AppColors.accent,
                      ),
                      Container(
                        width: 2,
                        height: 40,
                        color: Colors.grey.shade300,
                      ),
                      _buildStatItem(
                        icon: Icons.check_circle,
                        label: 'Palabras',
                        value: '${_foundWords.length}',
                        color: AppColors.success,
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: _buildBoard(),
                      ),
                    ),
                  ),
                ),

                Container(
                  height: 80,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: _currentWord != null
                        ? Container(
                            key: const ValueKey('word'),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    _currentWord!,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 2,
                                      color: AppColors.primary,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (_selectionMode == SelectionMode.tap && 
                                    _currentWord!.length >= GameConfig.minWordLength) ...[
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Validando automáticamente...',
                                    style: TextStyle(
                                      fontSize: 11,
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

                if (_isPaused)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.pause_circle, color: Colors.white, size: 28),
                        SizedBox(width: 12),
                        Text(
                          'JUEGO EN PAUSA',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  const SizedBox(height: 60),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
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
          if (_isPaused || _timeRemaining == 0 || _isGameOver) return;
          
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
          if (!_isDragging || _isPaused || _timeRemaining == 0 || _isGameOver) return;
          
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

    Color cellColor;
    Color borderColor;
    Color textColor;

    final currentWord = _currentPath
        .map((p) => _board[p['row']!][p['col']!])
        .join()
        .toUpperCase();
    final isAlreadyFound = _foundWords.contains(currentWord) || 
                          _foundWords.contains(currentWord.toLowerCase());
    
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
            fontSize: _board.length == 4 ? 24 : _board.length == 5 ? 20 : 16,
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