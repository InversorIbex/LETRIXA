// screens/matchmaking_config_screen.dart
// Configuración de la partida antes de buscar rival (contra desconocidos).
//
// El jugador elige TABLERO y RONDAS. El TIEMPO no se elige: sale del tamaño del
// tablero (GameConfig.boardSizes) — un 6x6 necesita más minutos que un 4x4 y
// dejarlo suelto solo serviría para configurar partidas rotas.
//
// Ojo: tablero y rondas forman parte de la clave de emparejamiento (migración
// 035). Cuanto más raro sea el formato elegido, menos gente habrá pidiendo lo
// mismo y más probable es acabar contra un bot; por eso el formato por defecto
// es el más común (4x4, 3 rondas).
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../services/game_limit_service.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';

class MatchmakingConfigScreen extends StatefulWidget {
  const MatchmakingConfigScreen({super.key});

  @override
  State<MatchmakingConfigScreen> createState() =>
      _MatchmakingConfigScreenState();
}

class _MatchmakingConfigScreenState extends State<MatchmakingConfigScreen> {
  int _boardSize = 4;
  int _rounds = 3;

  /// Cupo del día cacheado: sin esto el FutureBuilder relanzaría la consulta en
  /// cada toque de tablero/rondas (cada setState).
  Future<Map<String, int>>? _quotaFuture;

  int get _seconds => GameConfig.boardSizes[_boardSize] ?? 60;

  String _timeLabel() {
    final s = _seconds;
    final m = s ~/ 60;
    final rem = s % 60;
    if (rem == 0) return '$m:00';
    return '$m:${rem.toString().padLeft(2, '0')}';
  }

  /// Contador de partidas del día para cuentas FREE + gancho a premium
  /// ("1 vs 1 ilimitado"). Premium ve solo un sello de "ilimitadas".
  Widget _buildQuotaHook(BuildContext context, AppLocalizations l10n) {
    final auth = context.read<AuthProvider>();
    final playerId = auth.playerId;
    if (playerId == null) return const SizedBox.shrink();

    if (auth.isPremium) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.all_inclusive_rounded,
                color: AppColors.secondary, size: 18),
            const SizedBox(width: 8),
            Text(
              l10n.translate('mmQuotaUnlimited'),
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
      );
    }

    _quotaFuture ??= GameLimitService.getTodayStatus(playerId, false);
    return FutureBuilder<Map<String, int>>(
      future: _quotaFuture,
      builder: (context, snap) {
        final remaining = snap.data?['remaining'] ?? GameLimitService.freeLimit;
        final limit = snap.data?['limit'] ?? GameLimitService.freeLimit;
        final low = remaining <= 3;
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n
                    .translate('mmQuotaLeft')
                    .replaceAll('{remaining}', '$remaining')
                    .replaceAll('{limit}', '$limit'),
                style: TextStyle(
                  color: low ? Colors.orange.shade300 : Colors.white70,
                  fontSize: 13,
                  fontWeight: low ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              const SizedBox(height: 4),
              // Gancho: 1 vs 1 ilimitado con premium. Discreto pero visible.
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/premium'),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.workspace_premium_rounded,
                        color: Color(0xFFFFD54F), size: 16),
                    const SizedBox(width: 6),
                    Text(
                      l10n.translate('mmQuotaPremiumHook'),
                      style: const TextStyle(
                        color: Color(0xFFFFD54F),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradientFor(context),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ── Cabecera ─────────────────────────────────────────────────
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
                        l10n.translate('mmConfigTitle'),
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

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.translate('mmConfigSubtitle'),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ── Tamaño de tablero ─────────────────────────────────
                      _sectionTitle(l10n.translate('boardSize')),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          for (final size in GameConfig.boardSizes.keys)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: _optionCard(
                                  selected: _boardSize == size,
                                  onTap: () =>
                                      setState(() => _boardSize = size),
                                  title: '${size}x$size',
                                  subtitle: _durationOf(size),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 28),

                      // ── Rondas ────────────────────────────────────────────
                      _sectionTitle(l10n.translate('mmRounds')),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          for (var r = 1; r <= 5; r++)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: _optionCard(
                                  selected: _rounds == r,
                                  onTap: () => setState(() => _rounds = r),
                                  title: '$r',
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 28),

                      // ── Resumen: el tiempo es consecuencia, no una opción ──
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.timer_rounded,
                                color: Colors.white, size: 26),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n
                                        .translate('mmTimePerRound')
                                        .replaceAll('{time}', _timeLabel()),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.translate('mmTimeAutoHint'),
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.75),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Buscar rival ────────────────────────────────────────────
              // Contador de partidas del día + gancho a premium (1v1 ilimitado).
              _buildQuotaHook(context, l10n),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pushReplacementNamed(
                      context,
                      '/matchmaking',
                      arguments: {
                        'boardSize': _boardSize,
                        'rounds': _rounds,
                      },
                    ),
                    icon: const Icon(Icons.search_rounded),
                    label: Text(
                      l10n.translate('mmFindOpponent'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: const Color(0xFF0F172A),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _durationOf(int size) {
    final s = GameConfig.boardSizes[size] ?? 60;
    final m = s ~/ 60;
    final rem = s % 60;
    return rem == 0 ? '$m:00' : '$m:${rem.toString().padLeft(2, '0')}';
  }

  Widget _sectionTitle(String text) => Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      );

  Widget _optionCard({
    required bool selected,
    required VoidCallback onTap,
    required String title,
    String? subtitle,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.secondary
              : Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? AppColors.secondary
                : Colors.white.withValues(alpha: 0.25),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: selected ? const Color(0xFF0F172A) : Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: selected
                      ? const Color(0xFF0F172A).withValues(alpha: 0.7)
                      : Colors.white.withValues(alpha: 0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
