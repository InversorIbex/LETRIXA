// screens/play_duel_screen.dart
// El rival juega el tablero del duelo: mismo tablero, mismo tiempo. La
// puntuación se calcula con `board_words` del duelo (idéntica para ambos).
import 'package:flutter/material.dart';

import '../models/duel.dart';
import '../models/game_room.dart';
import '../services/dictionary_service.dart';
import '../services/duel_service.dart';
import '../services/motivational_quotes_service.dart';
import '../services/score_service.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import '../widgets/duel_board.dart';
import '../widgets/mascot_widget.dart';
import 'create_duel_screen.dart';
import 'duel_results_screen.dart';

enum _Phase { loading, error, creatorView, playing, submitting }

class PlayDuelScreen extends StatefulWidget {
  const PlayDuelScreen({super.key, required this.duelId});

  final String duelId;

  @override
  State<PlayDuelScreen> createState() => _PlayDuelScreenState();
}

class _PlayDuelScreenState extends State<PlayDuelScreen> {
  _Phase _phase = _Phase.loading;
  String? _errorCode;
  // Si el error es 'full', llevamos el creador del duelo para ofrecer
  // "retar de vuelta" en su lugar.
  String? _blockedByCreator;
  GameLanguage? _blockedLanguage;
  DuelAcceptResult? _accept;
  // Frase fija para esta sesión: evita parpadeos en cada rebuild.
  late final String _quote = MotivationalQuotesService.getRandomQuote();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _accept0());
  }

  Future<void> _accept0() async {
    try {
      final result = await DuelService.acceptDuel(widget.duelId);
      if (!mounted) return;
      setState(() {
        _accept = result;
        _phase = result.isCreator ? _Phase.creatorView : _Phase.playing;
      });
    } on DuelException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorCode = e.code;
        _blockedByCreator = e.extra?['creatorUsername'] as String?;
        final langCode = e.extra?['language'] as String?;
        _blockedLanguage = langCode != null
            ? gameLanguageFromCode(langCode)
            : null;
        _phase = _Phase.error;
      });
    }
  }

  void _challengeBack() {
    Navigator.pushReplacementNamed(
      context,
      '/duel-create',
      arguments: CreateDuelArgs(language: _blockedLanguage),
    );
  }

  Future<void> _onFinished(int score, Map<String, int> wordsFound) async {
    setState(() => _phase = _Phase.submitting);
    try {
      final result = await DuelService.submitScore(
        duelId: widget.duelId,
        score: score,
        wordsFound: wordsFound,
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => DuelResultsScreen(
            args: DuelResultsArgs(
              duelId: widget.duelId,
              result: result.result ?? DuelResult.draw,
              yourScore: result.yourScore ?? score,
              opponentScore: result.opponentScore ?? 0,
              opponentName: result.opponentUsername ?? '—',
              yourWords: wordsFound,
              opponentWords: result.opponentWords,
              h2hWins: result.headToHeadWins,
              h2hLosses: result.headToHeadLosses,
              elo: result.elo,
              eloDelta: result.eloDelta,
              language: _accept!.language,
              readOnly: false,
              canRematch: true,
            ),
          ),
        ),
      );
    } on DuelException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorCode = e.code;
        _phase = _Phase.error;
      });
    }
  }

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
            _Phase.loading => _loading(l10n.translate('loading')),
            _Phase.submitting => _loading(l10n.translate('loading')),
            _Phase.error => _buildError(l10n),
            _Phase.creatorView => _buildCreatorView(l10n),
            _Phase.playing => _buildGame(l10n),
          },
        ),
      ),
    );
  }

  Widget _loading(String label) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Letri pensando mientras carga el tablero.
            const MascotWidget(mood: MascotMood.thinking, size: 110),
            const SizedBox(height: 16),
            const CircularProgressIndicator(color: Colors.white),
            const SizedBox(height: 16),
            Text(label, style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 12),
            Text(
              _quote,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.75),
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(AppLocalizations l10n) {
    String title;
    String? body;
    MascotMood mood;
    bool showChallengeBack = false;
    switch (_errorCode) {
      case 'expired':
        title = l10n.translate('duel_expired');
        mood = MascotMood.sleepy;
        break;
      case 'full':
        final who = _blockedByCreator ?? '—';
        title = l10n.translate('duel_full_title');
        body = l10n
            .translate('duel_full_body')
            .replaceAll('{name}', who);
        mood = MascotMood.confused;
        showChallengeBack = _blockedLanguage != null;
        break;
      case 'already_played':
        title = l10n.translate('duel_empty_history');
        mood = MascotMood.good;
        break;
      default:
        title = l10n.translate('errorSharing');
        mood = MascotMood.sad;
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MascotWidget(mood: mood, size: 110),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (body != null) ...[
              const SizedBox(height: 10),
              Text(
                body,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 14,
                ),
              ),
            ],
            const SizedBox(height: 22),
            if (showChallengeBack) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _challengeBack,
                  icon: const Icon(Icons.sports_kabaddi_rounded),
                  label: Text(
                    l10n
                        .translate('duel_full_challenge_back')
                        .replaceAll('{name}', _blockedByCreator ?? '—'),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(
                    color: Colors.white.withValues(alpha: 0.4),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(l10n.translate('close')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreatorView(AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Letri en plan campeón: el creador ya jugó y ahora espera rival.
            const MascotWidget(mood: MascotMood.champion, size: 130),
            const SizedBox(height: 16),
            Text(
              l10n.translate('duel_waiting_opponent'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _quote,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.translate('close')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGame(AppLocalizations l10n) {
    final accept = _accept!;
    final hasTarget = accept.creatorScore > 0;
    final header = hasTarget
        ? l10n
            .translate('duel_target_score')
            .replaceAll('{score}', '${accept.creatorScore}')
        : l10n.translate('duel_no_target');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Rival al que te enfrentas (el creador del reto).
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.sports_kabaddi_rounded,
                  color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                '${l10n.translate('duel_vs')}  ${accept.creatorUsername}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DuelGameWidget(
            board: accept.boardLetters,
            timeLimitSeconds: accept.timeLimitSeconds,
            headerLabel: header,
            // Duelos antiguos traían el mapa precomputado; los nuevos usan
            // el dict local del rival. Ambos casos producen la misma
            // puntuación porque la fórmula y el dict son los mismos.
            isValidWord: accept.isLegacy
                ? (w) => accept.legacyBoardWords.containsKey(w.toUpperCase())
                : (w) => DictionaryService.isValidWord(w, accept.language),
            pointsFor: accept.isLegacy
                ? (w) => accept.legacyBoardWords[w.toUpperCase()] ?? 0
                : ScoreService.pointsForWord,
            onFinished: _onFinished,
          ),
        ],
      ),
    );
  }
}
