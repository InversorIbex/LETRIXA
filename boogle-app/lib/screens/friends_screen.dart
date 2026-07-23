// screens/friends_screen.dart — Amigos.
//
// Cuatro cosas, en una sola pantalla porque son la misma lista mirada de dos
// maneras:
//   • Lista de amigos: ELO, liga y si están jugando ahora.
//   • Ranking entre amigos: es la MISMA lista (ya viene ordenada por ELO), con
//     la posición delante. No hace falta otra pantalla.
//   • Retar a un duelo (asíncrono, reaprovecha el modo Duelo).
//   • Invitar a una partida en tiempo real (crea la sala y le manda el aviso).
//
// Se añade gente solo por enlace: pulsas "Invitar amigo", compartes el enlace y
// quien lo abre decide si acepta.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../providers/auth_provider.dart';
import '../providers/game_provider.dart';
import '../services/friend_service.dart';
import '../services/player_registration_service.dart';
import '../services/ranking_service.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import '../widgets/avatar_widget.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  List<Friend> _friends = const [];
  List<GameInvite> _invites = const [];
  bool _loading = true;
  bool _busy = false;
  String? _error;
  Timer? _invitePoller;

  @override
  void initState() {
    super.initState();
    _load();
    // No hay push todavía: las invitaciones a jugar "ahora" se sondean mientras
    // la pantalla está abierta (caducan a los 5 min, ver migración 037).
    _invitePoller = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _loadInvites(),
    );
  }

  @override
  void dispose() {
    _invitePoller?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    // Marcamos presencia al abrir la lista: así aparecemos "en línea" para
    // nuestros amigos mientras miramos la nuestra.
    unawaited(PlayerRegistrationService.touchPresence());
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final friends = await FriendService.list();
      if (!mounted) return;
      setState(() {
        _friends = friends;
        _loading = false;
      });
      _loadInvites();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _loadInvites() async {
    final invites = await FriendService.pendingGameInvites();
    if (mounted) setState(() => _invites = invites);
  }

  // ── Acciones ───────────────────────────────────────────────────────────────

  Future<void> _shareInviteLink() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final url = await FriendService.inviteLink();
      if (!mounted) return;
      await Share.share(
        '${l10n.translate('friendsShareText')}\n\n$url',
        subject: l10n.translate('friendsShareSubject'),
      );
    } catch (e) {
      _snack(l10n.translate('friendsError'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Duelo: el reto asíncrono de siempre. OJO: un duelo NO va dirigido a un
  /// jugador concreto — se crea y se comparte por enlace, y lo juega quien abra
  /// ese enlace. Así que aquí abrimos la creación del duelo y el jugador lo
  /// comparte con este amigo desde la pantalla de compartir de siempre.
  void _challengeToDuel(Friend friend) {
    Navigator.pushNamed(context, '/duel-create');
  }

  /// Partida en tiempo real: hay que CREAR la sala primero (la invitación lleva
  /// su código) y quedarse esperando en ella.
  Future<void> _inviteToGame(Friend friend) async {
    final l10n = AppLocalizations.of(context);
    final auth = context.read<AuthProvider>();
    final game = context.read<GameProvider>();
    final playerId = auth.playerId;
    if (playerId == null) return;

    setState(() => _busy = true);
    try {
      // Sala privada de 2: es un 1v1 con este amigo, no una sala abierta.
      final code = await game.createRoom(
        auth.displayName ?? auth.playerName ?? '—',
        auth.avatar ?? 'Avatar_1',
        4,
        playerId,
        language: auth.language ?? auth.getLanguageOrDetect(),
        isPremium: auth.isPremium,
        totalRounds: 3,
        maxPlayersOverride: 2,
      );

      await FriendService.inviteToGame(friendId: friend.id, roomCode: code);

      if (!mounted) return;
      _snack(l10n
          .translate('friendsInviteSent')
          .replaceAll('{name}', friend.displayName));
      // Lobby 1v1 dedicado (VS, sin código/QR), esperando a que el amigo acepte.
      Navigator.pushNamed(
        context,
        '/waiting_room',
        arguments: {'oneVsOne': true, 'opponentName': friend.displayName},
      );
    } catch (e) {
      _snack(l10n.translate('friendsError'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _answerInvite(GameInvite invite, bool accept) async {
    final auth = context.read<AuthProvider>();
    final game = context.read<GameProvider>();
    setState(() => _busy = true);
    try {
      final room = await FriendService.answerGameInvite(
        inviteId: invite.id,
        accept: accept,
      );
      if (!mounted) return;
      setState(() => _invites = _invites.where((i) => i.id != invite.id).toList());
      if (accept && room != null) {
        // Nos unimos a la sala del amigo y entramos al MISMO lobby 1v1 (VS),
        // no a la pantalla de unirse por código.
        final playerId = auth.playerId;
        if (playerId != null) {
          await game.joinRoom(
            room,
            auth.displayName ?? auth.playerName ?? '—',
            auth.avatar ?? 'Avatar_1',
            playerId,
          );
          if (!mounted) return;
          Navigator.pushNamed(
            context,
            '/waiting_room',
            arguments: {'oneVsOne': true, 'opponentName': invite.fromName},
          );
        }
      }
    } catch (e) {
      _snack(AppLocalizations.of(context).translate('friendsError'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmRemove(Friend friend) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.translate('friendsRemoveTitle')),
        content: Text(l10n
            .translate('friendsRemoveBody')
            .replaceAll('{name}', friend.displayName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.translate('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              l10n.translate('friendsRemove'),
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await FriendService.remove(friend.id);
      if (!mounted) return;
      setState(() =>
          _friends = _friends.where((f) => f.id != friend.id).toList());
    } catch (e) {
      _snack(l10n.translate('friendsError'));
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ── UI ─────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.translate('friendsTitle')),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _busy ? null : _shareInviteLink,
        backgroundColor: AppColors.secondary,
        foregroundColor: const Color(0xFF0F172A),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: Text(
          l10n.translate('friendsInvite'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradientFor(context),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _load,
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.white))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                    children: [
                      for (final invite in _invites) _inviteCard(invite, l10n),
                      if (_invites.isNotEmpty) const SizedBox(height: 12),

                      if (_error != null)
                        _message(l10n.translate('friendsError'))
                      else if (_friends.isEmpty)
                        _emptyState(l10n)
                      else ...[
                        Text(
                          l10n.translate('friendsRankingTitle'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.translate('rankingsEloHint'),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 12),
                        for (var i = 0; i < _friends.length; i++)
                          _friendCard(_friends[i], i + 1, l10n),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.only(top: 60),
      child: Column(
        children: [
          const Icon(Icons.group_outlined, color: Colors.white54, size: 64),
          const SizedBox(height: 16),
          Text(
            l10n.translate('friendsEmptyTitle'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.translate('friendsEmptyBody'),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _message(String text) => Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Text(
          text,
          style: const TextStyle(color: Colors.white70),
          textAlign: TextAlign.center,
        ),
      );

  /// Invitación a jugar YA: va arriba del todo y en color, porque caduca en 5
  /// minutos y una tarjeta discreta se la perdería.
  Widget _inviteCard(GameInvite invite, AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.sports_esports_rounded,
              color: Color(0xFF0F172A), size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n
                  .translate('friendsGameInvite')
                  .replaceAll('{name}', invite.fromName),
              style: const TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: _busy ? null : () => _answerInvite(invite, false),
            child: Text(
              l10n.translate('decline'),
              style: const TextStyle(color: Color(0xFF0F172A)),
            ),
          ),
          ElevatedButton(
            onPressed: _busy ? null : () => _answerInvite(invite, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F172A),
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.translate('accept')),
          ),
        ],
      ),
    );
  }

  Widget _friendCard(Friend friend, int position, AppLocalizations l10n) {
    final leagueColor = Color(
      RankingService.leagueColors[
          friend.league.clamp(1, RankingService.leagueCount)],
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 26,
            child: Text(
              '$position',
              style: const TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // Avatar del amigo, con anillo verde cuando está en línea.
          Stack(
            clipBehavior: Clip.none,
            children: [
              AvatarWidget(
                avatar: friend.avatarPath,
                size: 42,
                showBorder: true,
                borderColor: friend.isOnline
                    ? const Color(0xFF22C55E)
                    : Colors.white.withValues(alpha: 0.3),
                borderWidth: friend.isOnline ? 2.5 : 1.5,
              ),
              if (friend.isOnline)
                Positioned(
                  right: -1,
                  bottom: -1,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF22C55E),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.background, width: 2),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
          Text(
            RankingService.leagueEmojis[
                friend.league.clamp(1, RankingService.leagueCount)],
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        friend.displayName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (friend.isOnline) ...[
                      const SizedBox(width: 6),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF22C55E),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'ELO ${friend.elo} · ${l10n.translate(RankingService.leagueKey(friend.league))}',
                  style: TextStyle(color: leagueColor, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.translate('friendsDuel'),
            icon: const Icon(Icons.flash_on_rounded, color: Colors.white),
            onPressed: _busy ? null : () => _challengeToDuel(friend),
          ),
          IconButton(
            tooltip: l10n.translate('friendsPlayNow'),
            icon: const Icon(Icons.sports_esports_rounded, color: Colors.white),
            onPressed: _busy ? null : () => _inviteToGame(friend),
          ),
          IconButton(
            tooltip: l10n.translate('friendsRemove'),
            icon: const Icon(Icons.person_remove_alt_1_rounded,
                color: Colors.white54, size: 20),
            onPressed: _busy ? null : () => _confirmRemove(friend),
          ),
        ],
      ),
    );
  }
}
