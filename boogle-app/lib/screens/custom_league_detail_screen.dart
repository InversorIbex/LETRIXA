// screens/custom_league_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/auth_provider.dart';
import '../services/custom_league_service.dart';
import '../utils/constants.dart';

class CustomLeagueDetailScreen extends StatefulWidget {
  final String leagueCode;

  const CustomLeagueDetailScreen({super.key, required this.leagueCode});

  @override
  State<CustomLeagueDetailScreen> createState() => _CustomLeagueDetailScreenState();
}

class _CustomLeagueDetailScreenState extends State<CustomLeagueDetailScreen> {
  CustomLeague? _league;
  List<CustomLeagueMember> _members = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final league = await CustomLeagueService.get(widget.leagueCode);
      if (league == null) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _error = 'Liga no encontrada';
          });
        }
        return;
      }
      final members = await CustomLeagueService.leaderboard(widget.leagueCode);
      if (mounted) {
        setState(() {
          _league = league;
          _members = members;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = e.toString();
        });
      }
    }
  }

  Future<void> _shareCode() async {
    if (_league == null) return;
    await Share.share(
      'Únete a mi liga "${_league!.name}" en LETRIXA con el código: '
      '${_league!.code}\n\n'
      'Disponible en Google Play.',
      subject: 'Liga LETRIXA',
    );
  }

  Future<void> _copyCode() async {
    if (_league == null) return;
    await Clipboard.setData(ClipboardData(text: _league!.code));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Código ${_league!.code} copiado'),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _leaveLeague() async {
    final auth = context.read<AuthProvider>();
    final playerId = auth.playerId;
    if (playerId == null || _league == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Salir de la liga?'),
        content: const Text('Perderás tu progreso en esta liga. Puedes volver a unirte si tienes el código.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Salir'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await CustomLeagueService.leave(
        code: _league!.code,
        playerId: playerId,
      );
      if (!mounted) return;
      Navigator.pop(context, 'left');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo salir: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_league?.name ?? 'Liga'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          if (_league != null && !_league!.isFinished)
            IconButton(
              icon: const Icon(Icons.exit_to_app),
              tooltip: 'Salir de la liga',
              onPressed: _leaveLeague,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!, style: const TextStyle(color: Colors.white)))
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    final auth = context.watch<AuthProvider>();
    final myPlayerId = auth.playerId;
    final league = _league!;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildLeagueHeader(league),
          const SizedBox(height: 20),
          _buildLeaderboard(myPlayerId),
        ],
      ),
    );
  }

  Widget _buildLeagueHeader(CustomLeague league) {
    final daysLeft = league.daysRemaining;
    final isActive = !league.isFinished && daysLeft >= 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isActive
              ? [AppColors.primary.withValues(alpha: 0.85), AppColors.accent.withValues(alpha: 0.7)]
              : [Colors.grey.shade700, Colors.grey.shade900],
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.groups_rounded, color: Colors.white, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  league.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (league.isFinished)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Finalizada',
                    style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _miniStat(
                  icon: Icons.timer_outlined,
                  label: isActive
                      ? (daysLeft == 0 ? 'Termina hoy' : '$daysLeft días restantes')
                      : 'Liga cerrada',
                ),
              ),
              Expanded(
                child: _miniStat(
                  icon: Icons.person,
                  label: '${_members.length}/${league.maxPlayers} jugadores',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.qr_code_2, color: Colors.white70, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Código: ${league.code}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy, color: Colors.white70, size: 18),
                  onPressed: _copyCode,
                  tooltip: 'Copiar',
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  icon: const Icon(Icons.share, color: Colors.white70, size: 18),
                  onPressed: _shareCode,
                  tooltip: 'Compartir',
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStat({required IconData icon, required String label}) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 16),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget _buildLeaderboard(String? myPlayerId) {
    if (_members.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        alignment: Alignment.center,
        child: const Text(
          'Aún no hay miembros con puntuación.\nJuega una partida multijugador para empezar.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70, fontSize: 13),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Text(
            'Clasificación',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        ..._members.asMap().entries.map((entry) {
          final pos = entry.key + 1;
          final member = entry.value;
          final isMe = member.playerId == myPlayerId;
          return _buildMemberRow(pos, member, isMe);
        }),
      ],
    );
  }

  Widget _buildMemberRow(int pos, CustomLeagueMember member, bool isMe) {
    Color positionColor;
    switch (pos) {
      case 1: positionColor = Colors.amber;            break;
      case 2: positionColor = Colors.grey.shade400;    break;
      case 3: positionColor = Colors.brown.shade400;   break;
      default: positionColor = Colors.blue.shade600;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: isMe
            ? AppColors.primary.withValues(alpha: 0.18)
            : Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isMe ? AppColors.primary : Colors.white.withValues(alpha: 0.1),
          width: isMe ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(color: positionColor, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(
              '$pos',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    member.displayName,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: isMe ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'TÚ',
                      style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Text(
            '${member.leagueScore} pts',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
