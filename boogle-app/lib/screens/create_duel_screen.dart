// screens/create_duel_screen.dart
// Crear un duelo: el creador elige idioma + tamaño + tiempo, juega un tablero
// y al terminar se genera el reto + enlace para compartir.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/game_room.dart';
import '../providers/auth_provider.dart';
import '../services/dictionary_service.dart';
import '../services/duel_service.dart';
import '../services/game_service.dart';
import '../services/motivational_quotes_service.dart';
import '../services/score_service.dart';
import '../services/upgrade_service.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import '../widgets/duel_board.dart';
import '../widgets/mascot_widget.dart';

/// Argumentos de ruta para CreateDuelScreen (todos opcionales).
class CreateDuelArgs {
  final String? rematchOf;
  final GameLanguage? language;
  const CreateDuelArgs({this.rematchOf, this.language});
}

enum _Phase { pickConfig, loading, playing, creating }

/// Opción de tiempo: (label, segundos, premium).
typedef _TimeOption = ({String label, int seconds, bool premium});

class CreateDuelScreen extends StatefulWidget {
  const CreateDuelScreen({super.key, this.args});

  final CreateDuelArgs? args;

  @override
  State<CreateDuelScreen> createState() => _CreateDuelScreenState();
}

class _CreateDuelScreenState extends State<CreateDuelScreen> {
  static const List<int> _sizeOptions = [5, 6];
  static const List<_TimeOption> _timeOptions = [
    (label: '1 min', seconds: 60, premium: false),
    (label: '1m 30s', seconds: 90, premium: false),
    (label: '2 min', seconds: 120, premium: false),
    (label: '3 min', seconds: 180, premium: true),
    (label: '5 min', seconds: 300, premium: true),
  ];

  _Phase _phase = _Phase.pickConfig;
  GameLanguage? _language;
  int _boardSize = 5;
  int _timeLimit = 90;
  bool _isPremium = false;
  List<List<String>> _board = const [];
  String? _error;

  // Una frase por sesión para evitar parpadeos en rebuilds.
  late final String _quote = MotivationalQuotesService.getRandomQuote();

  // Progreso de la fase _Phase.creating.
  // step: 0 = calculando palabras, 1 = creando enlace, 2 = listo.
  int _creatingStep = 0;
  double _progressPct = 0.0;
  Timer? _creepTimer;

  @override
  void initState() {
    super.initState();
    UpgradeService.isPremium().then((p) {
      if (mounted) setState(() => _isPremium = p);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appLang =
          widget.args?.language ?? context.read<AuthProvider>().language;
      if (mounted) setState(() => _language = appLang ?? GameLanguage.enGB);
    });
  }

  @override
  void dispose() {
    _creepTimer?.cancel();
    super.dispose();
  }

  // ── Helpers de premium gating ────────────────────────────────────────────
  _TimeOption get _currentTimeOption =>
      _timeOptions.firstWhere((o) => o.seconds == _timeLimit);

  void _onPickTime(_TimeOption option) {
    if (option.premium && !_isPremium) {
      _showPremiumDialog();
      return;
    }
    setState(() => _timeLimit = option.seconds);
  }

  void _showPremiumDialog() {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.translate('duel_premium_dialog_title')),
        content: Text(l10n.translate('duel_premium_dialog_body')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.translate('close')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushNamed(context, '/premium');
            },
            child: Text(l10n.translate('duel_premium_dialog_cta')),
          ),
        ],
      ),
    );
  }

  // ── Flujo ────────────────────────────────────────────────────────────────
  Future<void> _startGame() async {
    // Premium check defensivo por si llegó por un atajo.
    if (_currentTimeOption.premium && !_isPremium) {
      _showPremiumDialog();
      return;
    }

    setState(() => _phase = _Phase.loading);
    try {
      await DictionaryService.getAllWords(_language!);
      final board = GameService.generateBoard(_boardSize, _language!);
      if (!mounted) return;
      setState(() {
        _board = board;
        _phase = _Phase.playing;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _phase = _Phase.pickConfig;
      });
    }
  }

  Future<void> _onFinished(int score, Map<String, int> wordsFound) async {
    setState(() {
      _phase = _Phase.creating;
      _creatingStep = 0;
      _progressPct = 0.0;
    });
    // Kick-off visible: que la barra arranque a moverse al instante.
    await Future.delayed(const Duration(milliseconds: 80));
    if (!mounted) return;
    setState(() => _progressPct = 0.08);

    final totalSw = Stopwatch()..start();
    try {
      // Único paso real: subir el reto. Sin precomputo de palabras (el rival
      // las valida con su dict local), basta con el tablero. Aun así dejamos
      // el creep porque la Edge Function puede tardar 1-3s (cold start).
      setState(() {
        _creatingStep = 0;
        _progressPct = 0.15;
      });
      _startCreepTo(target: 0.92, duration: const Duration(seconds: 6));

      final apiSw = Stopwatch()..start();
      final result = await DuelService.createDuel(
        language: _language!,
        boardLetters: _board,
        timeLimitSeconds: _timeLimit,
        creatorScore: score,
        creatorWords: wordsFound,
        rematchOf: widget.args?.rematchOf,
      );
      apiSw.stop();
      debugPrint('[duel] createDuel API: ${apiSw.elapsedMilliseconds}ms');

      _creepTimer?.cancel();
      if (!mounted) return;
      setState(() {
        _creatingStep = 1;
        _progressPct = 1.0;
      });
      // Pequeña pausa para que se vea el 100% y "¡Listo!".
      await Future.delayed(const Duration(milliseconds: 350));

      totalSw.stop();
      debugPrint('[duel] TOTAL create_duel flow: ${totalSw.elapsedMilliseconds}ms');

      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        '/duel-share',
        arguments: result.shareUrl,
      );
    } on DuelException catch (e) {
      _creepTimer?.cancel();
      totalSw.stop();
      debugPrint('[duel] create_duel FAILED at ${totalSw.elapsedMilliseconds}ms: ${e.code}');
      if (!mounted) return;
      setState(() {
        _error = e.code;
        _phase = _Phase.playing; // permite reintentar el envío
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).translate('errorSharing'),
          ),
        ),
      );
    }
  }

  void _startCreepTo({required double target, required Duration duration}) {
    _creepTimer?.cancel();
    final start = DateTime.now();
    final from = _progressPct;
    _creepTimer = Timer.periodic(const Duration(milliseconds: 200), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      final elapsed = DateTime.now().difference(start);
      if (elapsed >= duration) {
        setState(() => _progressPct = target);
        t.cancel();
        return;
      }
      final pct = elapsed.inMilliseconds / duration.inMilliseconds;
      setState(() => _progressPct = from + (target - from) * pct);
    });
  }

  // ── UI ───────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration:
            BoxDecoration(gradient: AppColors.primaryGradientFor(context)),
        child: SafeArea(
          child: switch (_phase) {
            _Phase.pickConfig => _buildConfig(l10n),
            _Phase.loading => _buildSimpleLoading(l10n.translate('loading')),
            _Phase.playing => _buildGame(l10n),
            _Phase.creating => _buildCreating(l10n),
          },
        ),
      ),
    );
  }

  // Loading simple (sólo preparando el tablero, antes de jugar).
  Widget _buildSimpleLoading(String label) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MascotWidget(mood: MascotMood.thinking, size: 110),
            const SizedBox(height: 16),
            const CircularProgressIndicator(color: Colors.white),
            const SizedBox(height: 16),
            Text(label, style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }

  // Fase _Phase.creating: barra de progreso + texto del paso actual.
  Widget _buildCreating(AppLocalizations l10n) {
    final stepLabels = [
      l10n.translate('duel_creating_link'),
      l10n.translate('duel_creating_done'),
    ];
    final mood = _creatingStep >= 1 ? MascotMood.excited : MascotMood.thinking;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MascotWidget(mood: mood, size: 120),
            const SizedBox(height: 18),
            Text(
              stepLabels[_creatingStep],
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 18),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: _progressPct),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOut,
              builder: (context, value, _) => ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 10,
                  backgroundColor: Colors.white.withValues(alpha: 0.18),
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppColors.accent),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${(_progressPct * 100).toInt()}%',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.75),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _quote,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Selector de idioma + tamaño + tiempo.
  Widget _buildConfig(AppLocalizations l10n) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              Expanded(
                child: Text(
                  l10n.translate('duel_new_button'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        // Banner info + aviso TTL.
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.translate('duel_create_instruction'),
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
          child: Row(
            children: [
              Icon(Icons.schedule,
                  size: 14, color: Colors.white.withValues(alpha: 0.7)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.translate('duel_expiry_notice'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            children: [
              _sectionTitle(l10n.translate('duel_config_language')),
              const SizedBox(height: 8),
              ...GameLanguage.values.map((lang) {
                final selected = lang == _language;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceFor(context),
                    borderRadius: BorderRadius.circular(14),
                    border: selected
                        ? Border.all(color: AppColors.accent, width: 2)
                        : null,
                  ),
                  child: ListTile(
                    dense: true,
                    leading: Text(lang.flag,
                        style: const TextStyle(fontSize: 24)),
                    title: Text(
                      lang.displayName,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimaryFor(context),
                      ),
                    ),
                    trailing: selected
                        ? const Icon(Icons.check_circle,
                            color: AppColors.accent)
                        : null,
                    onTap: () => setState(() => _language = lang),
                  ),
                );
              }),
              const SizedBox(height: 14),
              _sectionTitle(l10n.translate('duel_config_size')),
              const SizedBox(height: 8),
              _sizeRow(),
              const SizedBox(height: 14),
              _sectionTitle(l10n.translate('duel_config_time')),
              const SizedBox(height: 8),
              _timeWrap(l10n),
              const SizedBox(height: 8),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _language == null ? null : _startGame,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(l10n.translate('continueButton')),
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  Widget _sizeRow() {
    return Row(
      children: _sizeOptions.map((size) {
        final selected = size == _boardSize;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _boardSize = size),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.accent
                      : Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: selected
                      ? null
                      : Border.all(
                          color: Colors.white.withValues(alpha: 0.18),
                          width: 1.2,
                        ),
                ),
                child: Center(
                  child: Text(
                    '${size}×$size',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _timeWrap(AppLocalizations l10n) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _timeOptions.map((opt) {
        final selected = opt.seconds == _timeLimit;
        final locked = opt.premium && !_isPremium;
        return GestureDetector(
          onTap: () => _onPickTime(opt),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.accent
                  : Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: selected
                  ? null
                  : Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                      width: 1.2,
                    ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  opt.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (locked) ...[
                  const SizedBox(width: 6),
                  const Icon(Icons.lock_outline,
                      size: 14, color: Colors.white),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildGame(AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            l10n.translate('duel_create_instruction'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
          const SizedBox(height: 16),
          DuelGameWidget(
            board: _board,
            timeLimitSeconds: _timeLimit,
            isValidWord: (w) =>
                DictionaryService.isValidWord(w, _language),
            pointsFor: ScoreService.pointsForWord,
            onFinished: _onFinished,
          ),
        ],
      ),
    );
  }
}
