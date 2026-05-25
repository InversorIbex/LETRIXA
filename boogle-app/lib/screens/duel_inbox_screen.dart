// screens/duel_inbox_screen.dart
// Bandeja de duelos: pestañas Recibidos / Enviados / Historial.
import 'package:flutter/material.dart';

import '../models/duel.dart';
import '../models/game_room.dart';
import '../mixins/achievement_checker_mixin.dart';
import '../services/achievement_service.dart';
import '../services/duel_service.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import '../widgets/duel_onboarding.dart';
import 'duel_results_screen.dart';

class DuelInboxScreen extends StatefulWidget {
  const DuelInboxScreen({super.key});

  @override
  State<DuelInboxScreen> createState() => _DuelInboxScreenState();
}

class _DuelInboxScreenState extends State<DuelInboxScreen>
    with AchievementCheckerMixin {
  int _tab = 0;
  bool _loading = true;
  String? _error;
  MyDuels _duels =
      (received: [], sent: [], history: [], stats: const DuelStats());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await DuelOnboarding.maybeShow(context);
      _load();
    });
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final duels = await DuelService.getMyDuels();
      if (!mounted) return;
      setState(() {
        _duels = duels;
        _loading = false;
      });
      // Evaluar logros de duelo con las stats agregadas y mostrar pendientes.
      await AchievementService.checkDuelAchievements(
        duelsPlayed: duels.stats.duelsPlayed,
        duelWins: duels.stats.duelWins,
        duelWinStreak: duels.stats.duelWinStreak,
        duelsCreated: duels.stats.duelsCreated,
      );
      if (mounted) await checkPendingAchievements();
    } on DuelException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.code;
        _loading = false;
      });
    }
  }

  /// Head-to-head con un rival, contado sobre el historial ya cargado.
  ({int wins, int losses}) _headToHead(String? rivalName) {
    if (rivalName == null) return (wins: 0, losses: 0);
    var w = 0, l = 0;
    for (final d in _duels.history) {
      if (d.rivalUsername == rivalName) {
        if (d.result == DuelResult.win) w++;
        if (d.result == DuelResult.lose) l++;
      }
    }
    return (wins: w, losses: l);
  }

  void _openNewDuel() {
    Navigator.pushNamed(context, '/duel-create').then((_) => _load());
  }

  void _openReceived(Duel duel) {
    Navigator.pushNamed(context, '/duel-play', arguments: duel.id)
        .then((_) => _load());
  }

  /// Reabre la pantalla de compartir para un reto enviado que aún no
  /// tiene rival, por si el usuario cerró la share sheet sin enviarlo.
  void _openSentToShare(Duel duel) {
    final url = duel.shareUrl;
    if (url == null || url.isEmpty) return;
    Navigator.pushNamed(context, '/duel-share', arguments: url)
        .then((_) => _load());
  }

  void _openHistory(Duel duel) {
    final h2h = _headToHead(duel.rivalUsername);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DuelResultsScreen(
          args: DuelResultsArgs(
            duelId: duel.id,
            result: duel.result ?? DuelResult.draw,
            yourScore: duel.yourScore ?? 0,
            opponentScore: duel.rivalScore ?? 0,
            opponentName: duel.rivalUsername ?? '—',
            yourWords: (duel.viewerIsCreator
                    ? duel.creatorWords
                    : duel.opponentWords) ??
                const {},
            opponentWords: (duel.viewerIsCreator
                    ? duel.opponentWords
                    : duel.creatorWords) ??
                const {},
            h2hWins: h2h.wins,
            h2hLosses: h2h.losses,
            language: duel.gameLanguage,
            readOnly: true,
            canRematch: !duel.isExpired,
          ),
        ),
      ),
    ).then((_) => _load());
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
          child: Column(
            children: [
              _buildHeader(l10n),
              _buildTabs(l10n),
              Expanded(child: _buildBody(l10n)),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openNewDuel,
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(l10n.translate('duel_new_button')),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Text(
              l10n.translate('duel_inbox_title'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _load,
          ),
        ],
      ),
    );
  }

  Widget _buildTabs(AppLocalizations l10n) {
    final labels = [
      l10n.translate('duel_tab_received'),
      l10n.translate('duel_tab_sent'),
      l10n.translate('duel_tab_history'),
    ];
    final counts = [
      _duels.received.length,
      _duels.sent.length,
      _duels.history.length,
    ];
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: List.generate(3, (i) {
          final selected = i == _tab;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _tab = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  counts[i] > 0 ? '${labels[i]} (${counts[i]})' : labels[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: selected ? AppColors.accent : Colors.white,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, color: Colors.white70, size: 48),
              const SizedBox(height: 12),
              Text(
                l10n.translate('errorSharing'),
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _load,
                child: Text(l10n.translate('playAgain')),
              ),
            ],
          ),
        ),
      );
    }

    // IndexedStack mantiene el estado de scroll de cada pestaña.
    return IndexedStack(
      index: _tab,
      children: [
        _buildList(_duels.received, l10n.translate('duel_empty_received'),
            _DuelListKind.received, l10n),
        _buildList(_duels.sent, l10n.translate('duel_empty_sent'),
            _DuelListKind.sent, l10n),
        _buildList(_duels.history, l10n.translate('duel_empty_history'),
            _DuelListKind.history, l10n),
      ],
    );
  }

  Widget _buildList(List<Duel> duels, String emptyMsg, _DuelListKind kind,
      AppLocalizations l10n) {
    if (duels.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.inbox_rounded,
                  color: Colors.white54, size: 56),
              const SizedBox(height: 12),
              Text(
                emptyMsg,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 15),
              ),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        itemCount: duels.length,
        itemBuilder: (_, i) => _DuelTile(
          duel: duels[i],
          kind: kind,
          l10n: l10n,
          onTap: () {
            switch (kind) {
              case _DuelListKind.received:
                _openReceived(duels[i]);
                break;
              case _DuelListKind.history:
                _openHistory(duels[i]);
                break;
              case _DuelListKind.sent:
                // Enviado y aún sin rival → reabrir share. Si ya hay rival
                // jugando o el reto caducó, sigue sin ser accionable.
                _openSentToShare(duels[i]);
                break;
            }
          },
        ),
      ),
    );
  }
}

enum _DuelListKind { received, sent, history }

class _DuelTile extends StatelessWidget {
  const _DuelTile({
    required this.duel,
    required this.kind,
    required this.l10n,
    required this.onTap,
  });

  final Duel duel;
  final _DuelListKind kind;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  /// Formatea el tiempo restante hasta la caducidad.
  String _expiresIn() {
    final exp = duel.expiresAt;
    if (exp == null) return '';
    final diff = exp.difference(DateTime.now());
    if (diff.isNegative) return l10n.translate('duel_expired');
    String time;
    if (diff.inDays >= 1) {
      time = '${diff.inDays} d';
    } else if (diff.inHours >= 1) {
      time = '${diff.inHours} h';
    } else {
      time = '${diff.inMinutes} min';
    }
    return l10n.translate('duel_expires_in').replaceAll('{time}', time);
  }

  @override
  Widget build(BuildContext context) {
    final expired = duel.isExpired;
    final lang = duel.gameLanguage;
    // Un reto enviado se puede volver a compartir si el rival aún no se unió
    // (en ese caso el backend incluye shareUrl) y no ha caducado.
    final canReshare = kind == _DuelListKind.sent &&
        !expired &&
        duel.shareUrl != null &&
        duel.shareUrl!.isNotEmpty;

    // Subtítulo según pestaña.
    String subtitle;
    Color? resultColor;
    if (kind == _DuelListKind.history) {
      switch (duel.result) {
        case DuelResult.win:
          subtitle = l10n.translate('duel_results_win');
          resultColor = AppColors.success;
          break;
        case DuelResult.lose:
          subtitle = l10n.translate('duel_results_lose');
          resultColor = AppColors.error;
          break;
        default:
          subtitle = l10n.translate('duel_results_draw');
          resultColor = AppColors.warning;
      }
      subtitle = '$subtitle  ·  ${duel.yourScore ?? 0} - ${duel.rivalScore ?? 0}';
    } else if (kind == _DuelListKind.sent) {
      if (duel.opponentUsername != null) {
        subtitle = duel.opponentUsername!;
      } else if (canReshare) {
        subtitle = l10n.translate('duel_share_button');
      } else {
        subtitle = l10n.translate('duel_waiting_opponent');
      }
    } else {
      subtitle = l10n.translate('duel_your_move');
    }

    final rival = duel.rivalUsername;
    final title = (rival != null && rival.isNotEmpty)
        ? rival
        : (kind == _DuelListKind.sent
            ? l10n.translate('duel_waiting_opponent')
            : '—');

    return Opacity(
      opacity: expired ? 0.5 : 1,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceFor(context),
          borderRadius: BorderRadius.circular(16),
        ),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          // Sent es tappable sólo cuando se puede recompartir; el resto sigue
          // sin acción hasta que el rival juega.
          onTap: expired
              ? null
              : (kind == _DuelListKind.sent && !canReshare)
                  ? null
                  : onTap,
          leading: CircleAvatar(
            backgroundColor: AppColors.accent.withValues(alpha: 0.15),
            child: Text(lang.flag, style: const TextStyle(fontSize: 20)),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimaryFor(context),
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                subtitle,
                style: TextStyle(
                  color: resultColor ?? AppColors.textSecondaryFor(context),
                  fontWeight: resultColor != null
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
              ),
              if (kind != _DuelListKind.history)
                Text(
                  expired
                      ? l10n.translate('duel_expired')
                      : _expiresIn(),
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondaryFor(context),
                  ),
                ),
            ],
          ),
          trailing: kind == _DuelListKind.received
              ? const Icon(Icons.play_circle_fill, color: AppColors.primary)
              : kind == _DuelListKind.history
                  ? Icon(Icons.chevron_right,
                      color: AppColors.textSecondaryFor(context))
                  : canReshare
                      ? const Icon(Icons.share, color: AppColors.accent)
                      : Icon(Icons.hourglass_top,
                          color: AppColors.textSecondaryFor(context)),
        ),
      ),
    );
  }
}
