// widgets/duel_board.dart — Tablero jugable autocontenido del Modo Duelo.
//
// Se reutiliza en CreateDuelScreen (el creador juega y genera el reto) y en
// PlayDuelScreen (el rival juega el mismo tablero). La validación y la
// puntuación se inyectan: en creación van contra el diccionario; en juego
// van contra `board_words` del duelo → puntuación idéntica garantizada.
import 'dart:async';
import 'package:flutter/material.dart';

import '../services/audio_service.dart';
import '../services/haptic_service.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';

class DuelGameWidget extends StatefulWidget {
  const DuelGameWidget({
    super.key,
    required this.board,
    required this.timeLimitSeconds,
    required this.isValidWord,
    required this.pointsFor,
    required this.onFinished,
    this.headerLabel,
  });

  /// Rejilla de letras (mayúsculas).
  final List<List<String>> board;

  /// Límite de tiempo en segundos.
  final int timeLimitSeconds;

  /// Devuelve `true` si la palabra es válida (en diccionario o en board_words).
  final bool Function(String word) isValidWord;

  /// Puntos de una palabra válida.
  final int Function(String word) pointsFor;

  /// Se invoca una sola vez al agotarse el tiempo, con el resultado.
  final void Function(int score, Map<String, int> wordsFound) onFinished;

  /// Texto opcional bajo el marcador (objetivo a batir, etc.).
  final String? headerLabel;

  @override
  State<DuelGameWidget> createState() => _DuelGameWidgetState();
}

class _DuelGameWidgetState extends State<DuelGameWidget> {
  static const int _minWordLength = 3;

  late int _timeRemaining;
  Timer? _timer;
  Timer? _autoValidationTimer;
  bool _finished = false;

  int _score = 0;
  final Map<String, int> _wordsFound = {}; // PALABRA → puntos
  List<List<int>> _path = []; // [row, col]
  String _currentWord = '';

  // Estado de feedback visual tras validar.
  bool _isValidating = false;
  bool _lastWordWasValid = false;

  @override
  void initState() {
    super.initState();
    _timeRemaining = widget.timeLimitSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_timeRemaining > 0) {
        setState(() => _timeRemaining--);
      } else {
        _finish();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _autoValidationTimer?.cancel();
    super.dispose();
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    _timer?.cancel();
    _autoValidationTimer?.cancel();
    widget.onFinished(_score, Map<String, int>.from(_wordsFound));
  }

  bool _inPath(int row, int col) =>
      _path.any((p) => p[0] == row && p[1] == col);

  void _onCellTap(int row, int col) async {
    if (_finished || _isValidating) return;

    if (_path.isEmpty) {
      await HapticService.light();
      await AudioService.play('tap');
      setState(() {
        _path = [[row, col]];
        _currentWord = widget.board[row][col];
      });
      _scheduleAutoValidation();
      return;
    }

    final last = _path.last;
    // Tap sobre la última celda → limpiar selección.
    if (last[0] == row && last[1] == col) {
      _autoValidationTimer?.cancel();
      await HapticService.light();
      setState(() {
        _path = [];
        _currentWord = '';
      });
      return;
    }

    final rowDiff = (row - last[0]).abs();
    final colDiff = (col - last[1]).abs();
    final isAdjacent = rowDiff <= 1 && colDiff <= 1;
    if (!isAdjacent) return;

    if (_inPath(row, col)) {
      // Permitir deshacer la penúltima celda.
      if (_path.length >= 2 &&
          _path[_path.length - 2][0] == row &&
          _path[_path.length - 2][1] == col) {
        await HapticService.light();
        setState(() {
          _path.removeLast();
          _currentWord = _wordFromPath();
        });
        _scheduleAutoValidation();
      }
      return;
    }

    await HapticService.light();
    await AudioService.play('tap');
    setState(() {
      _path.add([row, col]);
      _currentWord = _wordFromPath();
    });
    _scheduleAutoValidation();
  }

  String _wordFromPath() => _path
      .map((p) => widget.board[p[0]][p[1]])
      .join()
      .toUpperCase();

  void _scheduleAutoValidation() {
    _autoValidationTimer?.cancel();
    if (_currentWord.length < _minWordLength) return;
    _autoValidationTimer = Timer(const Duration(milliseconds: 800), () {
      if (_currentWord.length >= _minWordLength) _validate();
    });
  }

  Future<void> _validate() async {
    if (_finished || _isValidating) return;
    _autoValidationTimer?.cancel();

    final word = _currentWord.toUpperCase();
    final alreadyFound = _wordsFound.containsKey(word);
    final valid = !alreadyFound &&
        word.length >= _minWordLength &&
        widget.isValidWord(word);

    setState(() {
      _isValidating = true;
      _lastWordWasValid = valid;
    });

    if (valid) {
      final pts = widget.pointsFor(word);
      await HapticService.success();
      await AudioService.play('success');
      setState(() {
        _wordsFound[word] = pts;
        _score += pts;
      });
    } else {
      await HapticService.error();
      await AudioService.play('error');
    }

    await Future.delayed(const Duration(milliseconds: 420));
    if (!mounted) return;
    setState(() {
      _isValidating = false;
      _path = [];
      _currentWord = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = widget.board.length;
    final isLowTime = _timeRemaining <= 10;

    return Column(
      children: [
        _buildHeader(context, l10n, isLowTime),
        const SizedBox(height: 16),
        AspectRatio(
          aspectRatio: 1,
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: size,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
            ),
            itemCount: size * size,
            itemBuilder: (context, index) =>
                _buildCell(context, index ~/ size, index % size),
          ),
        ),
        const SizedBox(height: 16),
        _buildCurrentWord(context),
      ],
    );
  }

  Widget _buildHeader(
      BuildContext context, AppLocalizations l10n, bool isLowTime) {
    final timeColor = isLowTime ? AppColors.error : Colors.white;
    final mm = (_timeRemaining ~/ 60).toString().padLeft(2, '0');
    final ss = (_timeRemaining % 60).toString().padLeft(2, '0');

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _chip(Icons.timer_rounded, '$mm:$ss', timeColor),
            _chip(Icons.star_rounded, '$_score', AppColors.secondary),
            _chip(Icons.abc_rounded, '${_wordsFound.length}', Colors.white),
          ],
        ),
        if (widget.headerLabel != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
            ),
            child: Text(
              widget.headerLabel!,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _chip(IconData icon, String value, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 6),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ],
    );
  }

  Widget _buildCell(BuildContext context, int row, int col) {
    final letter = widget.board[row][col];
    final inPath = _inPath(row, col);

    Color cellColor;
    Color borderColor;
    Color textColor;

    if (_isValidating && inPath) {
      cellColor = _lastWordWasValid ? AppColors.success : AppColors.error;
      borderColor = cellColor;
      textColor = Colors.white;
    } else if (inPath) {
      cellColor = AppColors.primary;
      borderColor = AppColors.primary;
      textColor = Colors.white;
    } else {
      // Mismo esquema que el tablero de práctica/multijugador: el scaffold
      // siempre va sobre el degradado oscuro, así que las celdas usan colores
      // fijos en lugar de responder al theme (evita celdas blancas).
      cellColor = AppColors.surface;
      borderColor = Colors.grey.shade700;
      textColor = Colors.white;
    }

    final fontSize = widget.board.length == 4
        ? 32.0
        : widget.board.length == 5
            ? 26.0
            : 22.0;

    return GestureDetector(
      onTap: () => _onCellTap(row, col),
      child: Container(
        decoration: BoxDecoration(
          color: cellColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor, width: inPath ? 3 : 2),
          boxShadow: inPath
              ? [
                  BoxShadow(
                    color: borderColor.withValues(alpha: 0.5),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ]
              : null,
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
      ),
    );
  }

  Widget _buildCurrentWord(BuildContext context) {
    return Container(
      height: 52,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        _currentWord.isEmpty ? '· · ·' : _currentWord,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
          letterSpacing: 3,
        ),
      ),
    );
  }
}
