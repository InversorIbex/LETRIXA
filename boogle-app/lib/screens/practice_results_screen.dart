// screens/practice_results_screen.dart - VERSIÓN CORREGIDA CON withValues()
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/game_room.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import '../services/game_service.dart';
import '../services/dictionary_service.dart';
import '../services/ad_service.dart';
import '../utils/word_counter.dart';

class PracticeResultsScreen extends StatefulWidget {
  final List<List<String>> board;
  final List<String> foundWords;
  final Set<String> hintWords;
  final int boardSize;
  final int totalScore;

  const PracticeResultsScreen({
    super.key,
    required this.board,
    required this.foundWords,
    required this.hintWords,
    required this.boardSize,
    required this.totalScore,
  });

  @override
  State<PracticeResultsScreen> createState() => _PracticeResultsScreenState();
}

class _PracticeResultsScreenState extends State<PracticeResultsScreen> {
  List<String>? _allPossibleWords;
  bool _isLoadingWords = false;
  bool _showAllWords = false;

  @override
  void initState() {
    super.initState();
    _loadAllPossibleWords();
    _maybeShowInterstitial();
  }

  /// Cada 10 partidas individuales muestra un intersticial (solo usuarios FREE).
  Future<void> _maybeShowInterstitial() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.isPremium) return;
    // Pequeña espera para no solapar el anuncio con la animación de entrada.
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    await AdService.maybeShowInterstitialEveryN(
      counterKey: 'ad_solo_game_count',
      everyN: 10,
    );
  }

  Future<void> _loadAllPossibleWords() async {
    if (!mounted) return;
    
    // Permitir que la UI se renderice primero
    await Future.delayed(const Duration(milliseconds: 100));
    
    if (!mounted) return;
    
    // 🔧 Obtener el idioma del usuario con fallback
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final language = authProvider.language ?? authProvider.getLanguageOrDetect();
    
    setState(() {
      _isLoadingWords = true;
    });

    try {
      // Usar Future.microtask para ejecutar en segundo plano sin bloquear
      List<String> allWords = await Future.microtask(() {
        if (widget.boardSize >= 6) {
          // Para tableros grandes, usar método optimizado
          return _findWordsEfficiently(widget.board, language, maxWords: 200);
        } else {
          // Para tableros pequeños, buscar todas
          return GameService.findAllWords(widget.board, language);
        }
      });
      
      if (!mounted) return;
      
      // Filtrar palabras válidas (mínimo 3 letras)
      final validWords = allWords
          .where((word) => word.length >= GameConfig.minWordLength)
          .toList();
      
      validWords.sort((a, b) => b.length.compareTo(a.length));
      
      if (mounted) {
        setState(() {
          _allPossibleWords = validWords;
          _isLoadingWords = false;
        });
      }
    } catch (e) {
      debugPrint('Error al cargar palabras posibles: $e');
      if (mounted) {
        setState(() {
          _isLoadingWords = false;
          _allPossibleWords = [];
        });
      }
    }
  }
  
  // Método optimizado para tableros grandes
  List<String> _findWordsEfficiently(List<List<String>> board, GameLanguage language, {int maxWords = 200}) {
    final found = <String>{};
    final visited = List.generate(
      board.length,
      (_) => List.generate(board.length, (_) => false),
    );
    
    const maxDepth = 10;
    
    void dfs(int row, int col, String currentWord, int depth) {
      if (found.length >= maxWords) return;
      
      if (row < 0 ||
          row >= board.length ||
          col < 0 ||
          col >= board.length ||
          visited[row][col] ||
          depth > maxDepth) {
        return;
      }

      currentWord += board[row][col];
      
      if (currentWord.length >= GameConfig.minWordLength &&
          DictionaryService.isValidWord(currentWord, language)) {
        found.add(currentWord);
      }

      if (currentWord.length >= 12 || depth >= maxDepth) return;

      visited[row][col] = true;

      for (int dr = -1; dr <= 1; dr++) {
        for (int dc = -1; dc <= 1; dc++) {
          if (dr == 0 && dc == 0) continue;
          dfs(row + dr, col + dc, currentWord, depth + 1);
          if (found.length >= maxWords) return;
        }
      }

      visited[row][col] = false;
    }

    final positions = <List<int>>[];
    for (int i = 0; i < board.length; i++) {
      for (int j = 0; j < board.length; j++) {
        positions.add([i, j]);
      }
    }
    positions.shuffle();
    
    for (final pos in positions) {
      if (found.length >= maxWords) break;
      dfs(pos[0], pos[1], '', 0);
    }

    return found.toList()..sort((a, b) => b.length.compareTo(a.length));
  }

  Color _getWordColor(int length) {
    if (length == 3) return AppColors.warning;
    if (length == 4) return AppColors.primary;
    if (length == 5) return AppColors.secondary;
    return AppColors.accent; // 6+
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    // Filtrar palabras encontradas que no son de pista
    final validFoundWords = widget.foundWords
        .where((w) => !widget.hintWords.contains(w.toUpperCase()))
        .toList();
    
    final foundWordsCount = WordCounter.countByLength(validFoundWords);
    final totalFound = validFoundWords.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('practiceResults')),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradientFor(context),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Título y estadísticas
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: AppColors.neonShadow,
                    ),
                    child: Column(
                      children: [
                        Text(
                          l10n.translate('timeUp'),
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Column(
                              children: [
                                Text(
                                  '$totalFound',
                                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                Text(
                                  l10n.translate('words'),
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                ),
                              ],
                            ),
                            Column(
                              children: [
                                Text(
                                  '${widget.totalScore}',
                                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                        color: AppColors.accent,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                Text(
                                  l10n.translate('points'),
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Contadores de palabras encontradas
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildCountChip('3', foundWordsCount['3'] ?? 0, AppColors.warning, l10n),
                            _buildCountChip('4', foundWordsCount['4'] ?? 0, AppColors.primary, l10n),
                            _buildCountChip('5', foundWordsCount['5'] ?? 0, AppColors.secondary, l10n),
                            _buildCountChip('6+', foundWordsCount['6+'] ?? 0, AppColors.accent, l10n),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Tablero
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: AppColors.neonShadow,
                    ),
                    child: Column(
                      children: [
                        Text(
                          l10n.translate('board'),
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 16),
                        AspectRatio(
                          aspectRatio: 1,
                          child: GridView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: widget.boardSize,
                              crossAxisSpacing: 4,
                              mainAxisSpacing: 4,
                            ),
                            itemCount: widget.boardSize * widget.boardSize,
                            itemBuilder: (context, index) {
                              final row = index ~/ widget.boardSize;
                              final col = index % widget.boardSize;
                              final letter = widget.board[row][col];
                              
                              return Container(
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppColors.primary,
                                    width: 2,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    letter,
                                    style: TextStyle(
                                      fontSize: widget.boardSize == 4 ? 24 : widget.boardSize == 5 ? 20 : 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Palabras encontradas
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${l10n.translate('yourFoundWords')} (${validFoundWords.length})',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 12),
                        if (validFoundWords.isEmpty)
                          Text(
                            l10n.translate('noWordsFound'),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                          )
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: validFoundWords.map((word) {
                              final wordScore = GameService.calculateScore(word);
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  // ✅ CORREGIDO: withValues en lugar de withOpacity
                                  color: _getWordColor(word.length).withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: _getWordColor(word.length),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      word.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: _getWordColor(word.length),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '+$wordScore',
                                      style: TextStyle(
                                        fontSize: 10,
                                        // ✅ CORREGIDO: withValues en lugar de withOpacity
                                        color: _getWordColor(word.length).withValues(alpha: 0.8),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Palabras posibles del tablero
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                l10n.translate('possibleWords'),
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (_allPossibleWords != null) ...[
                              const SizedBox(width: 8),
                              Text(
                                '${_allPossibleWords!.length}',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (_isLoadingWords)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: CircularProgressIndicator(),
                            ),
                          )
                        else if (_allPossibleWords == null || _allPossibleWords!.isEmpty)
                          Text(
                            l10n.translate('noWordsFound'),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                          )
                        else ...[
                          TextButton.icon(
                            onPressed: () {
                              setState(() {
                                _showAllWords = !_showAllWords;
                              });
                            },
                            icon: Icon(
                              _showAllWords ? Icons.expand_less : Icons.expand_more,
                              color: AppColors.primary,
                            ),
                            label: Text(
                              _showAllWords 
                                  ? l10n.translate('hideWords') 
                                  : l10n.translate('showAllWords'),
                              style: const TextStyle(color: AppColors.primary),
                            ),
                          ),
                          if (_showAllWords)
                            Container(
                              constraints: const BoxConstraints(maxHeight: 300),
                              child: SingleChildScrollView(
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: _allPossibleWords!.map((word) {
                                    final isFound = validFoundWords.contains(word);
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        // ✅ CORREGIDO: withValues en lugar de withOpacity
                                        color: isFound
                                            ? _getWordColor(word.length).withValues(alpha: 0.3)
                                            : _getWordColor(word.length).withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: _getWordColor(word.length),
                                          width: isFound ? 2 : 1,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (isFound)
                                            const Icon(
                                              Icons.check_circle,
                                              size: 14,
                                              color: AppColors.success,
                                            ),
                                          if (isFound) const SizedBox(width: 4),
                                          Text(
                                            word.toUpperCase(),
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: isFound ? FontWeight.bold : FontWeight.normal,
                                              color: _getWordColor(word.length),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Botones de acción
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            // Volver al inicio (eliminar todas las rutas y volver a home)
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              '/',
                              (route) => false,
                            );
                          },
                          icon: const Icon(Icons.home, color: Colors.white),
                          label: Text(
                            l10n.translate('home'),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.white, width: 2),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            // Volver a práctica para jugar de nuevo (nueva partida)
                            Navigator.pushReplacementNamed(context, '/practice');
                          },
                          icon: const Icon(Icons.refresh, color: Colors.white),
                          label: Text(
                            l10n.translate('playAgain'),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 8,
                            // ✅ CORREGIDO: withValues en lugar de withOpacity
                            shadowColor: AppColors.primary.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCountChip(String label, int count, Color color, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        // ✅ CORREGIDO: withValues en lugar de withOpacity
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            '$label ${l10n.translate('letters')}',
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}