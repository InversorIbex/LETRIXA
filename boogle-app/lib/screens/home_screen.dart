import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/auth_provider.dart';
import '../services/ranking_service.dart';
import '../services/tutorial_service.dart';
import '../services/version_check_service.dart';
import '../utils/constants.dart';
import '../utils/daily_phrases.dart';
import '../utils/walkthrough_keys.dart';
import '../widgets/avatar_widget.dart';
import '../utils/app_localizations.dart';
import 'main_screen.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.walkthroughKeys});

  /// Anclas del recorrido guiado que reparte MainScreen. Null cuando el Home se
  /// muestra fuera de un tour: los botones simplemente no llevan GlobalKey.
  final WalkthroughKeys? walkthroughKeys;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _localVersion = '';
  String? _remoteVersionPendingBanner;
  ActiveSeason? _endingSeason; // temporada activa si quedan ≤10 días
  bool _seasonBannerDismissed = false;

  @override
  void initState() {
    super.initState();
    _loadVersionAndCheckUpdate();
    _checkSeasonEnding();
  }

  /// Carga la temporada activa y muestra un aviso si quedan 10 días o menos
  /// para que termine, animando al jugador a puntuar antes del cierre.
  Future<void> _checkSeasonEnding() async {
    final season = await RankingService.fetchActiveSeason();
    if (!mounted || season == null) return;
    final days = season.daysRemaining;
    if (days >= 0 && days <= 10) {
      setState(() => _endingSeason = season);
    }
  }

  void _dismissSeasonBanner() {
    setState(() => _seasonBannerDismissed = true);
  }

  Future<void> _loadVersionAndCheckUpdate() async {
    final local = await VersionCheckService.getLocalVersion();
    if (!mounted) return;
    setState(() => _localVersion = local);

    final result = await VersionCheckService.check();
    if (!mounted || result == null || !result.updateAvailable) return;

    final dismissed = await VersionCheckService.isDismissed(result.remoteVersion);
    if (!mounted || dismissed) return;

    setState(() => _remoteVersionPendingBanner = result.remoteVersion);
  }

  Future<void> _dismissUpdateBanner() async {
    final version = _remoteVersionPendingBanner;
    if (version == null) return;
    await VersionCheckService.dismiss(version);
    if (!mounted) return;
    setState(() => _remoteVersionPendingBanner = null);
  }

  Future<void> _openPlayStore() async {
    final uri = Uri.parse(VersionCheckService.playStoreUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _showTutorial() async {
    await TutorialService.resetTutorial();
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        '/tutorial',
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final l10n = AppLocalizations.of(context);

    final displayName = authProvider.playerName ?? l10n.player;
    final greetingName = displayName.contains('-')
        ? displayName.substring(0, displayName.indexOf('-'))
        : displayName;
    final greetingFontSize = greetingName.length <= 4
        ? 20.0
        : greetingName.length <= 6
            ? 17.0
            : 14.0;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradientFor(context),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_remoteVersionPendingBanner != null) ...[
                  _buildUpdateBanner(l10n),
                  const SizedBox(height: 12),
                ],

                if (_endingSeason != null && !_seasonBannerDismissed) ...[
                  _buildSeasonEndingBanner(_endingSeason!),
                  const SizedBox(height: 12),
                ],

                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${l10n.hello}, $greetingName!',
                            style: TextStyle(
                              fontSize: greetingFontSize,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.selectGameMode,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        // Botón premium
                        IconButton(
                          onPressed: () => Navigator.pushNamed(context, '/premium'),
                          tooltip: 'Premium',
                          icon: Icon(
                            Icons.workspace_premium,
                            color: authProvider.isPremium ? Colors.amber : Colors.white70,
                            size: 28,
                          ),
                        ),
                        // Botón de tutorial
                        IconButton(
                          onPressed: _showTutorial,
                          icon: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.3),
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.help_outline,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
                              width: 2,
                            ),
                          ),
                          child: AvatarWidget(
                            avatar: authProvider.avatar ?? 'assets/images/avatars/Avatar_1.webp',
                            size: 50,
                            showBorder: false,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Logo con frase motivacional
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        l10n.appTitle,
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        authProvider.language != null
                            ? DailyPhrases.getDailyPhrase(authProvider.language!)
                            : l10n.motivationalPhrase,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Botones de juego
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // ✅ CAMBIO: Modo Individual (antes Práctica)
                        _buildGameModeButton(
                          key: widget.walkthroughKeys?.singlePlayer,
                          context: context,
                          title: l10n.translate('singlePlayerMode'),  // ✅ CAMBIO
                          subtitle: l10n.translate('singlePlayerDesc'),  // ✅ CAMBIO
                          icon: Icons.person,  // ✅ CAMBIO: person en lugar de sports_esports
                          gradient: _modeGradient(
                            context,
                            light: const [AppColors.primary, AppColors.accent],
                            dark: const [Color(0xFF0E7490), Color(0xFF6B21A8)],
                          ),
                          onTap: () => Navigator.pushNamed(context, '/practice'),
                        ),

                        const SizedBox(height: 8),

                        // Multijugador
                        _buildGameModeButton(
                          key: widget.walkthroughKeys?.multiplayer,
                          context: context,
                          title: l10n.multiplayerButton,
                          subtitle: l10n.multiplayerDesc,
                          icon: Icons.people,
                          gradient: _modeGradient(
                            context,
                            light: [Colors.green.shade400, Colors.teal.shade500],
                            dark: [Colors.green.shade800, Colors.teal.shade900],
                          ),
                          onTap: () => Navigator.pushNamed(context, '/multiplayer-hub'),
                        ),

                        const SizedBox(height: 8),

                        // Jugar contra BOT
                        _buildGameModeButton(
                          key: widget.walkthroughKeys?.botMatch,
                          context: context,
                          title: l10n.translate('botSelectTitle'),
                          subtitle: l10n.translate('botSelectSubtitle'),
                          icon: Icons.smart_toy_rounded,
                          gradient: _modeGradient(
                            context,
                            light: [Colors.purple.shade400, Colors.pink.shade400],
                            dark: [Colors.purple.shade800, Colors.pink.shade900],
                          ),
                          onTap: () => Navigator.pushNamed(context, '/bots'),
                        ),

                        const SizedBox(height: 8),

                        // Reto Diario
                        _buildGameModeButton(
                          key: widget.walkthroughKeys?.dailyChallenge,
                          context: context,
                          title: l10n.dailyChallengeButton,
                          subtitle: l10n.dailyChallengeDesc,
                          icon: Icons.emoji_events,
                          gradient: _modeGradient(
                            context,
                            light: [Colors.orange.shade400, Colors.deepOrange.shade600],
                            dark: [Colors.orange.shade800, Colors.deepOrange.shade900],
                          ),
                          onTap: () {
                            final mainState = context
                                .findAncestorStateOfType<MainScreenState>();
                            if (mainState != null) {
                              mainState.onItemTapped(1);
                            } else {
                              Navigator.pushNamed(context, '/daily-challenge');
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Footer
                Text(
                  // Solo el nombre de versión (sin el +build interno).
                  _localVersion.isEmpty ? '' : 'v${_localVersion.split('+').first}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  LinearGradient _modeGradient(
    BuildContext context, {
    required List<Color> light,
    required List<Color> dark,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return LinearGradient(colors: isDark ? dark : light);
  }

  Widget _buildUpdateBanner(AppLocalizations l10n) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _openPlayStore,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.orange.shade600, Colors.deepOrange.shade700],
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(
                Icons.system_update_alt,
                color: Colors.white,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.updateAvailable,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      l10n.tapToUpdate,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: _dismissUpdateBanner,
                icon: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Aviso de fin de temporada (≤10 días). Anima a puntuar antes del cierre.
  /// El descenso es suave: solo el 5% inferior baja de liga.
  Widget _buildSeasonEndingBanner(ActiveSeason season) {
    final l10n = AppLocalizations.of(context);
    final days = season.daysRemaining;
    final daysText = days <= 0
        ? l10n.translate('seasonEndsToday')
        : days == 1
            ? l10n.translate('seasonEndsOneDay')
            : l10n.translate('seasonEndsDays').replaceAll('{days}', '$days');

    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.accent, AppColors.primary],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.emoji_events, color: Colors.white, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    daysText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    l10n.translate('seasonScoreNow'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: _dismissSeasonBanner,
              icon: const Icon(Icons.close, color: Colors.white, size: 20),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameModeButton({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Gradient gradient,
    required VoidCallback onTap,
    Key? key,
  }) {
    return Container(
      key: key,
      width: double.infinity,
      height: 80,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white.withValues(alpha: 0.8),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}