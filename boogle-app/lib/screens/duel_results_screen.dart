// screens/duel_results_screen.dart
// Resultado de un duelo: veredicto, marcador, palabras más largas, palabras
// que se te escaparon, head-to-head y botón de revancha.
import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/duel.dart';
import '../models/game_room.dart';
import '../providers/auth_provider.dart';
import '../services/ad_service.dart';
import '../services/audio_service.dart';
import '../services/motivational_quotes_service.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import '../widgets/mascot_widget.dart';
import 'create_duel_screen.dart';

/// Datos necesarios para pintar la pantalla de resultados.
class DuelResultsArgs {
  final String duelId;
  final DuelResult result;
  final int yourScore;
  final int opponentScore;
  final String opponentName;
  final Map<String, int> yourWords;
  final Map<String, int> opponentWords;
  final int h2hWins;
  final int h2hLosses;
  final GameLanguage language;
  final bool readOnly;
  final bool canRematch;

  /// ELO tras el duelo y variación. Nulos al revisar un duelo antiguo desde la
  /// bandeja (solo se conocen en el momento de resolverlo).
  final int? elo;
  final int eloDelta;

  const DuelResultsArgs({
    required this.duelId,
    required this.result,
    required this.yourScore,
    required this.opponentScore,
    required this.opponentName,
    required this.yourWords,
    required this.opponentWords,
    required this.h2hWins,
    required this.h2hLosses,
    required this.language,
    required this.readOnly,
    required this.canRematch,
    this.elo,
    this.eloDelta = 0,
  });
}

class DuelResultsScreen extends StatefulWidget {
  const DuelResultsScreen({super.key, required this.args});

  final DuelResultsArgs args;

  @override
  State<DuelResultsScreen> createState() => _DuelResultsScreenState();
}

class _DuelResultsScreenState extends State<DuelResultsScreen> {
  // Confetti sólo se dispara en victoria — driver del paquete `confetti`.
  late final ConfettiController _confetti;
  // Frase motivadora fija para esta pantalla (no parpadea entre rebuilds).
  late final String _quote;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 3));
    _quote = MotivationalQuotesService.getRandomQuote();
    // En el primer frame: si es victoria, sonido + confetti.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.args.result == DuelResult.win) {
        AudioService.play('victory');
        _confetti.play();
      } else if (widget.args.result == DuelResult.draw) {
        AudioService.play('success');
      }
      // Para `lose` no hacemos nada — el silencio + Letri triste ya
      // transmiten el resultado sin ser hirientes.
    });
    _maybeShowInterstitial();
  }

  /// Cada 3 duelos jugados muestra un intersticial (solo usuarios FREE).
  /// No cuenta las visualizaciones en modo solo lectura (revisar un duelo ya
  /// terminado), solo cuando el jugador acaba de completar su partida.
  Future<void> _maybeShowInterstitial() async {
    if (widget.args.readOnly) return;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.isPremium) return;
    // Esperamos a que pase el confeti/sonido de victoria antes del anuncio.
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    await AdService.maybeShowInterstitialEveryN(
      counterKey: 'ad_duel_game_count',
      everyN: 3,
    );
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  DuelResultsArgs get args => widget.args;

  String _longestWord(Map<String, int> words) {
    if (words.isEmpty) return '—';
    var longest = '';
    for (final w in words.keys) {
      if (w.length > longest.length) longest = w;
    }
    return longest.toUpperCase();
  }

  /// Mascota Letri según el resultado del duelo. `champion` para victoria,
  /// `sad` para derrota, `good` (neutral positivo) para empate.
  MascotMood _moodForResult(DuelResult result) {
    switch (result) {
      case DuelResult.win:
        return MascotMood.champion;
      case DuelResult.lose:
        return MascotMood.sad;
      case DuelResult.draw:
        return MascotMood.good;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    // Palabras que el rival encontró y tú no — el gancho de la revancha.
    final missed = args.opponentWords.keys
        .where((w) => !args.yourWords.containsKey(w))
        .toList()
      ..sort((a, b) => b.length.compareTo(a.length));

    final (verdict, verdictColor) = switch (args.result) {
      DuelResult.win => (
          l10n.translate('duel_results_win'),
          AppColors.success,
        ),
      DuelResult.lose => (
          l10n.translate('duel_results_lose'),
          AppColors.error,
        ),
      DuelResult.draw => (
          l10n.translate('duel_results_draw'),
          AppColors.warning,
        ),
    };

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration:
                BoxDecoration(gradient: AppColors.primaryGradientFor(context)),
            child: SafeArea(
              child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.popUntil(
                        context,
                        (r) =>
                            r.settings.name == '/duel-inbox' || r.isFirst,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        l10n.translate('duel_results_title'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // ── Veredicto: Letri según resultado + frase ────────
                    MascotWidget(
                      mood: _moodForResult(args.result),
                      size: 140,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      verdict,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: verdictColor,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _quote,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.78),
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildScoreboard(context, l10n),
                    if (args.elo != null) ...[
                      const SizedBox(height: 12),
                      _buildElo(context),
                    ],
                    const SizedBox(height: 16),
                    _buildLongestWords(context, l10n),
                    const SizedBox(height: 16),
                    _buildMissedWords(context, l10n, missed),
                    const SizedBox(height: 16),
                    _buildRecord(context, l10n),
                    const SizedBox(height: 24),
                    if (args.canRematch) _buildRematch(context, l10n),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
          // Confetti overlay (solo dispara si result == win, ver initState).
          // Va por encima del contenido para "llover" sobre la pantalla.
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirection: pi / 2, // hacia abajo
              emissionFrequency: 0.05,
              numberOfParticles: 25,
              maxBlastForce: 30,
              minBlastForce: 10,
              gravity: 0.2,
              shouldLoop: false,
              colors: const [
                AppColors.primary,
                AppColors.secondary,
                AppColors.accent,
                AppColors.pink,
                Colors.amber,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _glass(BuildContext context, Widget child) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceFor(context),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }

  /// ELO resultante y su variación. Un delta 0 tras un duelo resuelto significa
  /// que la partida no puntuó (tope diario o demasiados duelos hoy contra el
  /// mismo rival): se muestra el ELO sin variación, sin dar explicaciones.
  Widget _buildElo(BuildContext context) {
    final delta = args.eloDelta;
    final color = delta > 0
        ? AppColors.success
        : delta < 0
            ? AppColors.error
            : AppColors.textSecondaryFor(context);

    return _glass(
      context,
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.military_tech, color: Colors.amber, size: 22),
          const SizedBox(width: 8),
          Text(
            'ELO ${args.elo}',
            style: TextStyle(
              color: AppColors.textPrimaryFor(context),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (delta != 0) ...[
            const SizedBox(width: 8),
            Text(
              delta > 0 ? '+$delta' : '$delta',
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScoreboard(BuildContext context, AppLocalizations l10n) {
    return _glass(
      context,
      Row(
        children: [
          _scoreCol(context, l10n.translate('duel_results_your_score'),
              args.yourScore, AppColors.primary),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              l10n.translate('duel_vs'),
              style: TextStyle(
                color: AppColors.textSecondaryFor(context),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          _scoreCol(
              context,
              l10n
                  .translate('duel_results_opponent_score')
                  .replaceAll('{name}', args.opponentName),
              args.opponentScore,
              AppColors.accent),
        ],
      ),
    );
  }

  Widget _scoreCol(
      BuildContext context, String label, int score, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textSecondaryFor(context),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$score',
            style: TextStyle(
              color: color,
              fontSize: 34,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLongestWords(BuildContext context, AppLocalizations l10n) {
    return _glass(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.translate('duel_results_longest_word'),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimaryFor(context),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _wordPill(context, l10n.translate('duel_results_your_score'),
                    _longestWord(args.yourWords), AppColors.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _wordPill(context, args.opponentName,
                    _longestWord(args.opponentWords), AppColors.accent),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _wordPill(
      BuildContext context, String label, String word, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondaryFor(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            word,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMissedWords(
      BuildContext context, AppLocalizations l10n, List<String> missed) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb_rounded,
                  color: AppColors.accent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.translate('duel_results_missed_words'),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimaryFor(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (missed.isEmpty)
            Text(
              '—',
              style: TextStyle(color: AppColors.textSecondaryFor(context)),
            )
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: missed.take(40).map((w) {
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceFor(context),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    w.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textPrimaryFor(context),
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildRecord(BuildContext context, AppLocalizations l10n) {
    final text = l10n
        .translate('duel_results_record')
        .replaceAll('{wins}', '${args.h2hWins}')
        .replaceAll('{losses}', '${args.h2hLosses}')
        .replaceAll('{name}', args.opponentName);
    return Center(
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildRematch(BuildContext context, AppLocalizations l10n) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.pushReplacementNamed(
            context,
            '/duel-create',
            arguments: CreateDuelArgs(
              rematchOf: args.duelId,
              language: args.language,
            ),
          );
        },
        icon: const Icon(Icons.replay_rounded),
        label: Text(l10n.translate('duel_results_rematch')),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.pink,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
