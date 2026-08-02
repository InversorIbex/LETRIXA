// screens/daily_challenge_screen.dart - VERSIÓN CON LETRI
import 'dart:async';
import 'dart:math';
import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/auth_provider.dart';
import '../models/game_room.dart';
import '../services/daily_challenge_service.dart';
import '../services/score_service.dart';
import '../services/score_sync_service.dart';
import '../services/audio_service.dart';
import '../services/haptic_service.dart';
import '../services/achievement_service.dart';
import '../widgets/confetti_animation.dart';
import '../widgets/game_tips.dart';
import '../utils/constants.dart';
import '../utils/app_localizations.dart';
import '../utils/daily_result_messages.dart';
import 'main_screen.dart';
import '../widgets/mascot_widget.dart';
import '../services/mascot_service.dart';
import '../services/notification_service.dart';
import '../mixins/achievement_checker_mixin.dart';

class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({super.key});

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen>
    with AchievementCheckerMixin, WidgetsBindingObserver {
  static bool _completionShownThisSession = false;
  bool _hasInitialized = false;

  /// Puntuación máxima posible del reto: acierto al 1.er intento e instante 0
  /// (base 100 + bonus de tiempo 35). Ver [ScoreService.calculateChallengeScore].
  static const int _maxChallengePoints = 135;

  final GlobalKey _screenshotKey = GlobalKey();
  final GlobalKey _boardKey = GlobalKey();

  // ── Guiado del primer reto ─────────────────────────────────────────────────
  // Los pasos NO avanzan con un botón: avanzan cuando el jugador HACE lo que se
  // le pide (completa las 7 letras, envía el intento). Un carrusel de textos se
  // lee y se olvida; esto se aprende jugando.
  //   0 → toca letras hasta formar 7    (objetivo: tablero)
  //   1 → pulsa ENVIAR                  (objetivo: botón, que está más abajo)
  //   2 → qué significan los colores    (objetivo: los intentos)
  final GlobalKey _submitKey = GlobalKey();
  final GlobalKey _attemptsKey = GlobalKey();
  int? _tipStep;
  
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
  Set<String> _eliminatedLetters = {};

  // Timer interno para desempate en ranking (no se muestra al usuario)
  DateTime? _startTime;

  // Cabecera de progreso del reto: contador de tiempo + barra de puntos.
  Timer? _scoreTimer;
  int _elapsedSeconds = 0;
  // Puntos AÚN alcanzables si se acierta en el próximo intento ahora mismo.
  // Empieza en el máximo y baja con el tiempo y con cada intento fallido.
  int _potentialPoints = _maxChallengePoints;
  // Puntos REALMENTE obtenidos al terminar (0 si no se supera el reto).
  int _earnedPoints = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (!_hasInitialized) {
      _hasInitialized = true;
      _initializeChallenge();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scoreTimer?.cancel();
    AudioService.stopAll();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    // Si la app pasó tiempo en segundo plano (p. ej. toda la noche) y ya ha
    // cambiado el día, el reto cargado es el de AYER y la pantalla mostraría
    // "ya completado" sin dejar jugar el de hoy. Reinicializamos para que el
    // usuario no tenga que cerrar y reabrir la app manualmente.
    final todayChallenge = DailyChallengeService.getChallengeNumber();
    if (!_isLoading && todayChallenge != _challengeNumber) {
      debugPrint('🔄 Cambio de día detectado al volver del background: '
          'reto $_challengeNumber → $todayChallenge. Reinicializando.');
      _completionShownThisSession = false;
      _scoreTimer?.cancel();
      setState(() => _isLoading = true);
      _initializeChallenge();
    }
  }

  Future<void> _initializeChallenge() async {
    final authProvider = context.read<AuthProvider>();

    final userLanguage = authProvider.language ?? authProvider.getLanguageOrDetect();
    _language = userLanguage;

    // Resetear estado de finalización ANTES de cargar el reto del idioma
    // actual. Si no, al cambiar de idioma tras haber completado el reto en
    // otro, el nuevo reto aparecería como "ya completado" y no dejaría jugar.
    _isCompleted = false;
    _isWon = false;
    _currentAttempt = 0;
    _showConfetti = false;
    _currentPath = [];
    _visitedCells = {};
    _currentWord = null;

    debugPrint('🎯 Inicializando desafío diario para idioma: ${_language.displayName}');
    
    final word = await DailyChallengeService.getDailyWord(_language);
    _challengeNumber = DailyChallengeService.getChallengeNumber();
    
    debugPrint('🎯 Palabra del día: $word (Desafío #$_challengeNumber)');
    
    _board = await _generateBoardWithWord(word);
    
    _attemptStates = List.generate(5, (_) => List.filled(7, LetterState.empty));
    _attemptWords = List.generate(5, (_) => '');
    _eliminatedLetters = {};
    
    if (!mounted) return;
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
        final statesEncoded = result['statesEncoded'] as String?;
        final attemptsEncoded = result['attemptsEncoded'] as String?;
        final savedWord = result['word'] as String?;

        // Restaurar grid de colores y palabras (necesarios para que el
        // tablero y el share muestren los intentos previos correctamente).
        if (statesEncoded != null) {
          _attemptStates = _decodeAttemptStates(statesEncoded);
        }
        if (attemptsEncoded != null) {
          _attemptWords = _decodeAttemptWords(attemptsEncoded);
        }

        // NO se restaura `result['challengeNumber']`: el detector de cambio de
        // día del build() compara _challengeNumber con getChallengeNumber(), y
        // un número guardado distinto (p. ej. resultados escritos por versiones
        // antiguas con el contador desfasado) dispararía una reinicialización en
        // bucle infinito. El resultado está indexado por fecha, así que el reto
        // de hoy es siempre el de hoy.
        if (!mounted) return;
        setState(() {
          _isCompleted = true;
          _isWon = won;
          _currentAttempt = attempts;
          // La palabra jugada manda sobre la calculada: en dispositivos con
          // resultados antiguos desfasados, la vista de "completado" y el share
          // deben mostrar la palabra que el usuario realmente jugó.
          if (savedWord != null && savedWord.isNotEmpty) {
            _dailyWord = savedWord.toUpperCase();
          }
          _isLoading = false;
        });
        
        // Solo mostrar el dialog "ya completado" si NO se ha mostrado
        // todavía para este número de desafío (persiste entre reinicios).
        final prefs = await SharedPreferences.getInstance();
        final shownKey = 'completed_dialog_shown_${_challengeNumber}_${_language.name}';
        final alreadyShown = prefs.getBool(shownKey) ?? false;
        if (!alreadyShown && !_completionShownThisSession) {
          _completionShownThisSession = true;
          await prefs.setBool(shownKey, true);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _showAlreadyCompletedDialog();
            }
          });
        }
        return;
      }
    }
    
    // Restaurar progreso EN CURSO si el usuario cerró la app a mitad de reto.
    // Esto impide que se reinicien los intentos cerrando y reabriendo la app.
    final progress = await DailyChallengeService.getProgress(_language);
    if (progress != null && progress['challengeNumber'] == _challengeNumber) {
      final statesEncoded = progress['statesEncoded'] as String?;
      final attemptsEncoded = progress['attemptsEncoded'] as String?;
      if (statesEncoded != null && statesEncoded.isNotEmpty) {
        _attemptStates = _decodeAttemptStates(statesEncoded);
      }
      if (attemptsEncoded != null) {
        _attemptWords = _decodeAttemptWords(attemptsEncoded);
      }
      _currentAttempt = (progress['currentAttempt'] as int).clamp(0, 5);
      _updateEliminatedLetters();
    }

    if (!mounted) return;
    setState(() {
      _isLoading = false;
    });

    // El cronómetro NO arranca por abrir la pantalla: sólo se REANUDA si el
    // jugador ya había empezado el reto de hoy (cerró y reabrió a mitad). Si
    // aún no ha jugado, `_startTime` queda null y el crono no corre hasta el
    // primer toque en el tablero (ver _ensureChallengeStarted). Así, mirar el
    // reto o llegar desde la notificación sin jugar no consume el bono de
    // tiempo.
    _startTime = await DailyChallengeService.getStartTimeIfExists(_language);
    if (_startTime != null) {
      _startScoreTimer();
    } else {
      // Estado inicial en reposo: mostrar el máximo alcanzable (elapsed = 0).
      _updatePotentialPoints();
    }

    // El guiado arranca con el reto ya cargado (antes no habría tablero que
    // señalar).
    await _maybeStartTips();
  }

  /// Marca el inicio real del reto en el PRIMER toque del jugador: persiste el
  /// instante de arranque y pone en marcha el cronómetro. Idempotente: si el
  /// crono ya corría (reto reanudado o segundo toque), no hace nada.
  Future<void> _ensureChallengeStarted() async {
    if (_startTime != null || _isCompleted) return;
    _startTime = await DailyChallengeService.getOrCreateStartTime(_language);
    _startScoreTimer();
  }

  /// Arranca el cronómetro de 1 s que actualiza el tiempo transcurrido y los
  /// puntos aún alcanzables (la barra de la cabecera). Se detiene solo al
  /// terminar el reto.
  void _startScoreTimer() {
    _scoreTimer?.cancel();
    // _elapsedSeconds se calcula a partir de _startTime (persistido), no se
    // reinicia a 0.
    _updatePotentialPoints();
    _scoreTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _isCompleted) {
        _scoreTimer?.cancel();
        return;
      }
      _updatePotentialPoints();
    });
  }

  /// Recalcula el tiempo transcurrido y los puntos que se obtendrían si se
  /// acierta en el PRÓXIMO intento en este preciso instante.
  void _updatePotentialPoints() {
    // Antes del primer toque el crono no ha arrancado (`_startTime == null`):
    // se muestra el máximo alcanzable (elapsed = 0) sin descontar tiempo.
    final elapsed =
        _startTime == null ? 0 : DateTime.now().difference(_startTime!).inSeconds;
    final nextAttempt = _currentAttempt + 1; // 1-based
    final score = ScoreService.calculateChallengeScore(
      attempt: nextAttempt <= 5 ? nextAttempt : null,
      elapsedSeconds: elapsed,
    );
    if (!mounted) return;
    setState(() {
      _elapsedSeconds = elapsed;
      _potentialPoints = score.total;
    });
  }

  String _formatElapsed(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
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
    LetterDistribution.getLettersForLanguage(_language).forEach((letter, count) {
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
    // El guiado mira el estado DESPUÉS del toque (ver _syncTips): así el paso 1
    // ("pulsa ENVIAR") aparece justo cuando la palabra llega a 7 letras. El
    // retardo no es cosmético: este método hace `await` (háptica, audio) antes
    // de su setState, así que un microtask leería la palabra ANTERIOR.
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) _syncTips();
    });

    if (_isCompleted || _currentAttempt >= 5) return;

    // Primer contacto real con el tablero: aquí (y no al abrir la pantalla)
    // arranca el cronómetro y empieza a descontar el bono de tiempo.
    await _ensureChallengeStarted();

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

  /// Enciende el guiado si es el primer reto que juega esta instalación.
  Future<void> _maybeStartTips() async {
    if (!await GameTipsService.shouldShow(GameTipSet.daily)) return;
    if (mounted && !_isCompleted) setState(() => _tipStep = 0);
  }

  Future<void> _endTips() async {
    await GameTipsService.markSeen(GameTipSet.daily);
    if (mounted) setState(() => _tipStep = null);
  }

  /// El guiado sigue al juego: en cuanto el jugador hace lo que se le pide, el
  /// consejo pasa al siguiente por su cuenta.
  void _syncTips() {
    final step = _tipStep;
    if (step == null) return;
    if (step == 0 && (_currentWord?.length ?? 0) == 7) {
      setState(() => _tipStep = 1);
    } else if (step == 1 && _currentAttempt > 0) {
      setState(() => _tipStep = 2);
    }
  }

  /// La burbuja del paso actual (o nada).
  Widget _tipsOverlay(AppLocalizations l10n) {
    final step = _tipStep;
    if (step == null || _isCompleted) return const SizedBox.shrink();

    const messages = [
      'tipDailySevenLetters',
      'tipDailySubmit',
      'tipDailyColors',
    ];
    // El primer paso NO resalta el tablero: el marco verde de GameTipBubble
    // encajaba mal sobre la cuadrícula y daba mala imagen. La burbuja de texto
    // basta. Los pasos de "enviar" y "colores" sí conservan su marco (ahí encaja).
    final targets = [null, _submitKey, _attemptsKey];
    final isLast = step == messages.length - 1;

    return GameTipBubble(
      message: l10n.translate(messages[step]),
      targetKey: targets[step],
      stepLabel: '${step + 1}/${messages.length}',
      // Los dos primeros pasos no tienen "Siguiente": se avanza jugando. El
      // último sí, porque no hay nada más que hacer que entenderlo.
      onNext: isLast ? _endTips : null,
      nextLabelKey: 'tipGotIt',
      onDismiss: _endTips,
    );
  }

  Future<void> _submitAttempt() async {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _syncTips();
    });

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

    _updateEliminatedLetters();

    if (isWinner) {
      // Puntos obtenidos: se calculan AQUÍ (mismo instante que ve el usuario)
      // para mostrarlos en el bocadillo de Letri. _currentAttempt ya está
      // incrementado, así que coincide con el intento en que se acertó.
      final elapsed = _startTime != null
          ? DateTime.now().difference(_startTime!).inSeconds
          : 0;
      _earnedPoints = ScoreService.calculateChallengeScore(
        attempt: _currentAttempt,
        elapsedSeconds: elapsed,
      ).total;
      _scoreTimer?.cancel();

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

      // Procesar guardado y logros en background:
      // 1. Guardar resultado y añadir logros concretos a la cola.
      // 2. Evaluar rachas/totales con checkAchievements() para que TODOS los
      //    logros (concretos + racha) queden en SharedPreferences juntos.
      // 3. Mostrar todos a la vez si el usuario sigue en esta pestaña; si ha
      //    navegado, main_screen los muestra en el siguiente cambio de pestaña.
      unawaited(() async {
        try {
          await _saveResult(true, _currentAttempt);
          await AchievementService.updateProgress('daily_first', 1);
          if (_currentAttempt == 1) {
            await AchievementService.updateProgress('daily_first_try', 1);
          }
          // Evaluar rachas/totales PRIMERO para que todos los logros
          // (específicos + racha) queden en la cola antes de mostrar.
          // Así se muestran juntos y se borran de SharedPreferences en
          // esta misma sesión, evitando que reaparezcan al reiniciar la app.
          await AchievementService.checkAchievements();
          // Mostrar siempre: si el usuario ya cambió de pestaña el dialog
          // aparece sobre la pantalla actual (comportamiento idéntico al que
          // usa onItemTapped), pero es mejor que dejarlos en SharedPreferences
          // donde sobrevivirían un cierre de app y reaparecerían en el reinicio.
          if (!mounted) return;
          await checkPendingAchievements();
        } catch (e) {
          debugPrint('Error procesando logros tras victoria: $e');
        }
      }());
    } else if (_currentAttempt >= 5) {
      // No superó el reto: 0 puntos.
      _earnedPoints = 0;
      _scoreTimer?.cancel();
      setState(() {
        _isCompleted = true;
      });
      await _saveResult(false, 5);

      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        _showFailureDialog();
      }

      // Logros en background tras mostrar el resultado
      // (checkAndShowAchievements evalúa rachas/totales y muestra pendientes).
      unawaited(() async {
        try {
          if (!mounted) return;
          await checkAndShowAchievements();
        } catch (e) {
          debugPrint('Error procesando logros tras derrota: $e');
        }
      }());
    } else {
      // Intento fallido pero quedan intentos: persistir el progreso para que
      // no se reinicien los intentos si el usuario cierra la app.
      unawaited(DailyChallengeService.saveProgress(
        language: _language,
        challengeNumber: _challengeNumber,
        currentAttempt: _currentAttempt,
        statesEncoded: _encodeAttemptStates(_attemptStates),
        attemptsEncoded: _encodeAttemptWords(_attemptWords),
      ));
      await AudioService.play('error');
      await HapticService.medium();
      // Tras fallar, los puntos base alcanzables bajan: refrescar la barra.
      _updatePotentialPoints();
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
      builder: (BuildContext dialogContext) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (!didPop) {
            await AudioService.stopBackground();
            if (dialogContext.mounted) Navigator.of(dialogContext).pop();
            _returnToHome();
          }
        },
        child: AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        contentPadding: const EdgeInsets.all(20),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 🎨 LETRI ANIMADO CON FRASE + PUNTOS OBTENIDOS
              AnimatedMascot(
                mood: mascotData.mood,
                phrase:
                    '${mascotData.phrase}\n\n🏆 +$_earnedPoints ${localizations.translate('points')}',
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
        ),  // AlertDialog
      ),    // PopScope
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
              // 🎨 LETRI TRISTE CON FRASE MOTIVADORA + 0 PUNTOS
              AnimatedMascot(
                mood: mascotData.mood,
                phrase:
                    '${mascotData.phrase}\n\n🏆 $_earnedPoints ${localizations.translate('points')}',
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

  void _updateEliminatedLetters() {
    final goodLetters = <String>{};
    for (int i = 0; i < _currentAttempt; i++) {
      final word = _attemptWords[i];
      final states = _attemptStates[i];
      for (int j = 0; j < states.length; j++) {
        if (states[j] == LetterState.correct || states[j] == LetterState.present) {
          if (j < word.length) goodLetters.add(word[j]);
        }
      }
    }

    final newEliminated = <String>{};
    for (int i = 0; i < _currentAttempt; i++) {
      final word = _attemptWords[i];
      final states = _attemptStates[i];
      for (int j = 0; j < states.length; j++) {
        if (states[j] == LetterState.wrong && j < word.length) {
          if (!goodLetters.contains(word[j])) {
            newEliminated.add(word[j]);
          }
        }
      }
    }

    setState(() {
      _eliminatedLetters = newEliminated;
    });
  }

  /// Cabecera compacta del reto en curso: cronómetro a la izquierda y puntos
  /// "en juego" a la derecha, con una barra que va de 0 al máximo (135) y baja
  /// progresivamente con el tiempo y con cada intento fallido.
  Widget _buildScoreHeader(
    bool isDark,
    AppLocalizations localizations,
    Color cardTextPrimary,
  ) {
    final fraction =
        (_potentialPoints / _maxChallengePoints).clamp(0.0, 1.0).toDouble();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.timer_outlined,
                      size: 18, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text(
                    _formatElapsed(_elapsedSeconds),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: cardTextPrimary,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  const Icon(Icons.emoji_events,
                      size: 18, color: Colors.amber),
                  const SizedBox(width: 6),
                  Text(
                    '$_potentialPoints',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: cardTextPrimary,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Text(
                    localizations.translate('rankingsPtsShort'),
                    style: TextStyle(
                      fontSize: 12,
                      color: cardTextPrimary.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              children: [
                Container(
                  height: 8,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.12)
                      : Colors.grey.shade300,
                ),
                LayoutBuilder(
                  builder: (context, constraints) => AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOut,
                    height: 8,
                    width: constraints.maxWidth * fraction,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.secondary, AppColors.primary],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlreadyCompletedView(bool wasSuccessful) {
    final localizations = AppLocalizations.of(context);
    // Idioma de la INTERFAZ (no el del juego): así toda esta tarjeta queda en
    // el mismo idioma que el resto de la pantalla.
    final uiLanguage = GameLanguage.fromLocale(localizations.locale);
    final now = DateTime.now();
    final dayIndex = now.day + now.month * 31;

    final mainMsg = wasSuccessful
        ? DailyResultMessages.wonMessage(uiLanguage, dayIndex)
        : DailyResultMessages.lostMessage(uiLanguage, dayIndex);
    final encourageMsg = DailyResultMessages.encourageMessage(uiLanguage, dayIndex);

    final midnight = DateTime(now.year, now.month, now.day + 1);
    final diff = midnight.difference(now);
    final hoursLeft = diff.inHours;
    final minutesLeft = diff.inMinutes % 60;
    final timeText = hoursLeft > 0
        ? localizations
            .translate('nextChallengeInHM')
            .replaceAll('{h}', '$hoursLeft')
            .replaceAll('{m}', '$minutesLeft')
        : localizations
            .translate('nextChallengeInM')
            .replaceAll('{m}', '$minutesLeft');

    return Container(
      padding: const EdgeInsets.all(24),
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
        mainAxisSize: MainAxisSize.min,
        children: [
          Builder(builder: (_) {
            final assetPath = wasSuccessful
                ? 'assets/images/letri/LETRI_HAPPY.webp'
                : 'assets/images/letri/LETRI_SAD.webp';
            try {
              return Image.asset(assetPath, height: 140);
            } catch (_) {
              return Text(
                wasSuccessful ? '🎉' : '😔',
                style: const TextStyle(fontSize: 72),
              );
            }
          }),
          const SizedBox(height: 16),
          Text(
            mainMsg,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            encourageMsg,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Divider(color: Colors.grey.shade300),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.access_time, size: 16, color: Colors.grey.shade500),
              const SizedBox(width: 6),
              Text(
                timeText,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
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
      statesEncoded: _encodeAttemptStates(_attemptStates),
      attemptsEncoded: _encodeAttemptWords(_attemptWords),
    );

    // Reto terminado: borrar el progreso parcial.
    await DailyChallengeService.clearProgress(_language);

    debugPrint('💾 Resultado guardado para ${_language.displayName}: ${won ? "GANADO" : "PERDIDO"} en $attempts intentos');

    // Marcar dialog "ya completado" como ya mostrado para este desafío,
    // de modo que no reaparezca si el usuario reinicia la app hoy.
    _completionShownThisSession = true;
    final dialogPrefs = await SharedPreferences.getInstance();
    final shownKey = 'completed_dialog_shown_${_challengeNumber}_${_language.name}';
    await dialogPrefs.setBool(shownKey, true);

    // Reprogramar notificación para mañana (reto de hoy completado)
    unawaited(NotificationService.rescheduleForTomorrow());

    // Calcular y acumular puntuación de ranking
    final elapsed = _startTime != null
        ? DateTime.now().difference(_startTime!).inSeconds
        : 0;
    final scoreResult = ScoreService.calculateChallengeScore(
      attempt: won ? attempts : null,
      elapsedSeconds: elapsed,
    );

    // El reto diario siempre sincroniza al instante (free y premium).
    // NO acumular localmente si se envía inmediato (evita duplicación).
    // Si syncImmediately falla, su catch acumula como fallback.
    final prefs = await SharedPreferences.getInstance();
    final playerId = prefs.getString('player_id') ?? '';
    final language = prefs.getString('player_language') ?? 'es';
    if (playerId.isNotEmpty) {
      unawaited(ScoreSyncService.syncImmediately(
        playerId: playerId,
        language: language,
        score: PendingScore(
          challengePts: scoreResult.total,
          challengeAttempt: won ? attempts : null,
          challengeTimeSec: elapsed,
        ),
      ));
    } else {
      // Sin player_id: acumular localmente para sync posterior
      await ScoreService.addChallengeScore(
        pts: scoreResult.total,
        attempt: won ? attempts : 0,
        timeSec: elapsed,
        language: language,
      );
    }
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
${AppUrls.playStore}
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = AppColors.surfaceFor(context);
    final cardTextPrimary = AppColors.textPrimaryFor(context);

    // Detectar cambio de idioma y reinicializar
    final authProvider = context.watch<AuthProvider>();
    final currentLanguage = authProvider.language ?? authProvider.getLanguageOrDetect();
    if (_hasInitialized && currentLanguage != _language && !_isLoading) {
      _language = currentLanguage;
      _isLoading = true;
      _completionShownThisSession = false;
      Future.microtask(() => _initializeChallenge());
    }

    // Detectar cambio de DÍA y reinicializar. Si la app cruzó la medianoche en
    // primer plano o el usuario vuelve al día siguiente sin que se disparara el
    // ciclo background→`resumed` (p. ej. navegando entre pestañas, ya que esta
    // pantalla se mantiene montada), el reto en memoria sería el de AYER y el
    // cronómetro seguiría contando desde el inicio de ayer. Reinicializamos para
    // que el tiempo y los puntos arranquen de CERO con el reto de hoy.
    else if (_hasInitialized &&
        !_isLoading &&
        _challengeNumber != 0 &&
        DailyChallengeService.getChallengeNumber() != _challengeNumber) {
      _isLoading = true;
      _completionShownThisSession = false;
      _scoreTimer?.cancel();
      Future.microtask(() => _initializeChallenge());
    }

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
          body: Stack(
            children: [
              Container(
            decoration: BoxDecoration(
          gradient: AppColors.primaryGradientFor(context),
            ),
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isDark
                                  ? [Colors.orange.shade800, Colors.deepOrange.shade900]
                                  : [Colors.orange.shade400, Colors.deepOrange.shade600],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.orange.withValues(alpha: isDark ? 0.15 : 0.3),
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
                                  const Icon(Icons.emoji_events, color: Colors.white, size: 20),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      '${localizations.translate('dailyChallenge').toUpperCase()} #$_challengeNumber',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                      textAlign: TextAlign.center,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _isCompleted
                                    ? (_isWon
                                        ? '✅ ${localizations.translate('correctIn')} $_currentAttempt!'
                                        : '❌ ${localizations.translate('notCorrect')} - ${localizations.translate('wordWas')}: $_dailyWord')
                                    : localizations.translate('find7Letters'),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Cabecera de progreso: cronómetro + barra de puntos
                        // en juego (solo mientras el reto está en curso).
                        if (!_isCompleted) ...[
                          _buildScoreHeader(isDark, localizations, cardTextPrimary),
                          const SizedBox(height: 12),
                        ],

                        if (!_isCompleted)
                          Container(
                            padding: const EdgeInsets.all(16),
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
                            child: Column(
                              children: [
                                Text(
                                  localizations.translate('tapLetters'),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: cardTextPrimary,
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
                                      
                                      final isEliminated = _eliminatedLetters.contains(letter);

                                      Color cellColor;
                                      Color borderColor;
                                      Color textColor;
                                      TextDecoration textDecoration = TextDecoration.none;
                                      Color? decorationColor;

                                      if (isInPath) {
                                        cellColor = AppColors.primary;
                                        borderColor = AppColors.primary;
                                        textColor = Colors.white;
                                      } else if (isEliminated) {
                                        cellColor = Colors.red.withValues(alpha: 0.15);
                                        borderColor = Colors.red.withValues(alpha: 0.4);
                                        textColor = Colors.white;
                                        textDecoration = TextDecoration.lineThrough;
                                        decorationColor = Colors.red.shade300;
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
                                                decoration: textDecoration,
                                                decorationColor: decorationColor,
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
                                    key: _submitKey,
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

                        if (_isCompleted)
                          _buildAlreadyCompletedView(_isWon)
                        else
                          Container(
                          key: _attemptsKey,
                          padding: const EdgeInsets.all(16),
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
                          child: Column(
                            children: [
                              Text(
                                '${localizations.translate('attempts')} ($_currentAttempt/5)',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: cardTextPrimary,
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
                                              : (isDark ? Colors.white.withValues(alpha: 0.06) : Colors.grey.shade200),
                                          border: Border.all(
                                            color: state != LetterState.empty
                                                ? _getLetterColor(state)
                                                : (isDark ? Colors.white.withValues(alpha: 0.2) : Colors.grey.shade400),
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
                                                  : cardTextPrimary,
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

              // Consejos del primer reto: se guía letra a letra hasta enviar la
              // primera palabra, y ahí se explican los colores — que es lo único
              // que no se deduce jugando.
              _tipsOverlay(localizations),
            ],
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

/// Codifica una matriz 5x7 de [LetterState] como cadena "0123000,...".
/// 5 filas de 7 dígitos separadas por coma. Usado para persistir el grid
/// de colores del reto diario y poder restaurarlo al compartir.
String _encodeAttemptStates(List<List<LetterState>> states) {
  return states
      .map((row) => row.map((s) => s.index.toString()).join())
      .join(',');
}

List<List<LetterState>> _decodeAttemptStates(String encoded) {
  final result = List.generate(5, (_) => List.filled(7, LetterState.empty));
  if (encoded.isEmpty) return result;
  final rows = encoded.split(',');
  for (int i = 0; i < rows.length && i < 5; i++) {
    final row = rows[i];
    for (int j = 0; j < row.length && j < 7; j++) {
      final code = int.tryParse(row[j]);
      if (code != null && code >= 0 && code < LetterState.values.length) {
        result[i][j] = LetterState.values[code];
      }
    }
  }
  return result;
}

String _encodeAttemptWords(List<String> words) {
  // Reemplazamos comas por nada (no esperables en palabras) y unimos con coma.
  return words.map((w) => w.replaceAll(',', '')).join(',');
}

List<String> _decodeAttemptWords(String encoded) {
  final parts = encoded.split(',');
  final result = List.generate(5, (_) => '');
  for (int i = 0; i < parts.length && i < 5; i++) {
    result[i] = parts[i];
  }
  return result;
}