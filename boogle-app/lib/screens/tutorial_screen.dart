import 'package:flutter/material.dart';
import '../models/tutorial_step.dart';
import '../services/ranking_service.dart';
import '../services/tutorial_service.dart';
import '../widgets/mascot_widget.dart';     // ✅ NUEVO IMPORT
import '../utils/constants.dart';
import '../utils/app_localizations.dart';

class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _getSteps(AppLocalizations.of(context)).length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeTutorial();
    }
  }

  void _skipTutorial() {
    _completeTutorial();
  }

  Future<void> _completeTutorial() async {
    await TutorialService.completeTutorial();
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  List<TutorialStep> _getSteps(AppLocalizations l10n) {
    return [
      TutorialStep(
        title: l10n.tutorialStep1Title,
        description: l10n.tutorialStep1Desc,
        icon: Icons.emoji_events,
        color: Colors.amber,
        customWidget: _buildWelcomeAnimation(),  // ✅ Ahora con LETRI_HAPPY
      ),
      TutorialStep(
        title: l10n.tutorialStep2Title,
        description: l10n.tutorialStep2Desc,
        icon: Icons.touch_app,
        color: AppColors.primary,
        customWidget: _buildDragAnimation(),
      ),
      TutorialStep(
        title: l10n.tutorialStep3Title,
        description: l10n.tutorialStep3Desc,
        icon: Icons.check_circle,
        color: AppColors.success,
        customWidget: _buildValidationAnimation(l10n),
      ),
      TutorialStep(
        title: l10n.tutorialStep4Title,
        description: l10n.tutorialStep4Desc,
        icon: Icons.gamepad,
        color: Colors.orange,
        customWidget: _buildModesAnimation(l10n),
      ),
      TutorialStep(
        title: l10n.translate('tutorialRealtimeTitle'),
        description: l10n.translate('tutorialRealtimeDesc'),
        icon: Icons.wifi_tethering_rounded,
        color: AppColors.secondary,
      ),
      TutorialStep(
        title: l10n.translate('tutorialDuelTitle'),
        description: l10n.translate('tutorialDuelDesc'),
        icon: Icons.bolt,
        color: AppColors.accent,
      ),
      TutorialStep(
        title: l10n.translate('tutorialBotTitle'),
        description: l10n.translate('tutorialBotDesc'),
        icon: Icons.smart_toy_rounded,
        color: Colors.purple,
      ),
      TutorialStep(
        title: l10n.translate('tutorialFriendsTitle'),
        description: l10n.translate('tutorialFriendsDesc'),
        icon: Icons.group_rounded,
        color: AppColors.pink,
      ),
      TutorialStep(
        title: l10n.tutorialScoringTitle,
        description: l10n.tutorialScoringDesc,
        icon: Icons.stars_rounded,
        color: Colors.amber,
        customWidget: _buildScoringWidget(l10n),
      ),
      TutorialStep(
        title: l10n.tutorialRankingsTitle,
        description: l10n.tutorialRankingsDesc,
        icon: Icons.leaderboard_rounded,
        color: Colors.purple,
        customWidget: _buildRankingsWidget(l10n),
      ),
      TutorialStep(
        title: l10n.translate('tutorialLeaguesTitle'),
        description: l10n.translate('tutorialLeaguesDesc'),
        icon: Icons.groups_rounded,
        color: AppColors.primary,
      ),
      TutorialStep(
        title: l10n.translate('tutorialPremiumTitle'),
        description: l10n.translate('tutorialPremiumDesc'),
        icon: Icons.workspace_premium_rounded,
        color: const Color(0xFFFFD54F),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final steps = _getSteps(l10n);
    
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary,
              AppColors.secondary,
              AppColors.accent,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Botón Skip
              Align(
                alignment: Alignment.topRight,
                child: TextButton(
                  onPressed: _skipTutorial,
                  child: Text(
                    l10n.tutorialSkip,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              // Contenido del tutorial
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  itemCount: steps.length,
                  itemBuilder: (context, index) {
                    return _buildTutorialPage(steps[index]);
                  },
                ),
              ),

              // Indicadores de página
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    steps.length,
                    (index) => _buildPageIndicator(index),
                  ),
                ),
              ),

              // Botón de navegación
              Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 8,
                    ),
                    child: Text(
                      _currentPage == steps.length - 1
                          ? l10n.tutorialStart
                          : l10n.tutorialNext,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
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

  Widget _buildTutorialPage(TutorialStep step) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icono o widget personalizado
          if (step.customWidget != null)
            step.customWidget!
          else
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                step.icon,
                size: 60,
                color: Colors.white,
              ),
            ),

          const SizedBox(height: 24),

          // Título
          Text(
            step.title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 16),

          // Descripción
          Text(
            step.description,
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPageIndicator(int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: _currentPage == index ? 24 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: _currentPage == index
            ? Colors.white
            : Colors.white.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  // ✅ MODIFICADO: LETRI_HAPPY en lugar de copa
  static Widget _buildWelcomeAnimation() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 1500),
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.5 + (value * 0.5),
          child: Opacity(
            opacity: value,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.2),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.amber.withValues(alpha: 0.4 * value),
                    blurRadius: 30,
                    spreadRadius: 10,
                  ),
                ],
              ),
              child: const Center(
                child: MascotWidget(
                  mood: MascotMood.happy,
                  size: 80,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static Widget _buildDragAnimation() {
    return SizedBox(
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Tablero simplificado 3x3
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: 9,
            itemBuilder: (context, index) {
              final letters = ['L', 'E', 'T', 'R', 'I', 'X', 'A', 'S', 'O'];
              final isHighlighted = index == 0 || index == 1 || index == 4;
              
              return Container(
                decoration: BoxDecoration(
                  color: isHighlighted
                      ? AppColors.primary
                      : Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    letters[index],
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              );
            },
          ),
          
          // Flecha animada
          Positioned(
            top: 20,
            left: 20,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(seconds: 2),
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Icon(
                    Icons.touch_app,
                    size: 40,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildValidationAnimation(AppLocalizations l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Flexible(child: _buildColorBox(AppColors.success, '✓', l10n.tutorialValidCorrect)),
        const SizedBox(width: 8),
        Flexible(child: _buildColorBox(Colors.orange, '!', l10n.tutorialValidRepeated)),
        const SizedBox(width: 8),
        Flexible(child: _buildColorBox(AppColors.error, '✗', l10n.tutorialValidInvalid)),
      ],
    );
  }

  static Widget _buildColorBox(Color color, String symbol, String label) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.5),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Text(
              symbol,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  static Widget _buildModesAnimation(AppLocalizations l10n) {
    return Column(
      children: [
        _buildModeCard(Icons.people, l10n.tutorialModeMultiplayer, AppColors.primary),
        const SizedBox(height: 10),
        _buildModeCard(Icons.school, l10n.translate('tutorialModeIndividual'), AppColors.success),
        const SizedBox(height: 10),
        _buildModeCard(Icons.emoji_events, l10n.tutorialModeDailyChallenge, Colors.orange),
        const SizedBox(height: 10),
        _buildModeCard(Icons.bolt, l10n.translate('tutorialModeDuel'), AppColors.accent),
        const SizedBox(height: 10),
        _buildModeCard(Icons.smart_toy_rounded, l10n.translate('tutorialModeBot'), Colors.purple),
      ],
    );
  }

  static Widget _buildModeCard(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // PASO 5 — Tabla de puntuación
  // -------------------------------------------------------------------------

  // TODO(i18n): extraer cadenas de scoring widget a AppLocalizations
  static Widget _buildScoringWidget(AppLocalizations l10n) {
    // Para mejorar contraste sobre el gradiente claro del tutorial:
    //  - Tarjetas con fondo NEGRO semi-transparente (no white-alpha que se
    //    confunde con el verde lima de fondo).
    //  - Texto SIEMPRE blanco (alpha 0.95) para legibilidad máxima.
    //  - Los chips de puntos llevan fill colorido sólido + texto negro
    //    (las pastel de antes daban "amarillo sobre amarillo" ilegible).
    // Valores reales de la tabla oficial (ScoreService.pointsForWord).
    final letters = l10n.translate('lettersLower');
    final rows = [
      ('3 $letters',  1,  const Color(0xFFBDBDBD)),
      ('4 $letters',  3,  const Color(0xFFBDBDBD)),
      ('5 $letters',  5,  const Color(0xFF90CAF9)),
      ('6 $letters',  7,  const Color(0xFF90CAF9)),
      ('7 $letters',  10, const Color(0xFFFFD54F)),
      ('8+ $letters', 15, const Color(0xFFFFB74D)),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.30),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
          ),
          child: Column(
            children: rows.asMap().entries.map((entry) {
              final i = entry.key;
              final row = entry.value;
              final isLast = i == rows.length - 1;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  border: isLast
                      ? null
                      : Border(
                          bottom: BorderSide(
                              color: Colors.white.withValues(alpha: 0.10)),
                        ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        row.$1,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: row.$3,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '+${row.$2} pts',
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _bonusPill(
                icon: Icons.emoji_events_rounded,
                label: l10n.translate('dailyChallenge'),
                sub: l10n.translate('tutBonusDailySub'),
                color: const Color(0xFFFFD54F),
              ),
              const SizedBox(width: 8),
              _bonusPill(
                icon: Icons.people_rounded,
                label: l10n.translate('tutBonusWinLabel'),
                sub: l10n.translate('tutBonusWinSub'),
                color: const Color(0xFFE1BEE7),
              ),
              const SizedBox(width: 8),
              _bonusPill(
                icon: Icons.bolt_rounded,
                label: l10n.translate('tutBonusSpeedLabel'),
                sub: l10n.translate('tutBonusSpeedSub'),
                color: const Color(0xFFBBDEFB),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static Widget _bonusPill({
    required IconData icon,
    required String label,
    required String sub,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          // Fondo negro semi-transparente para que los iconos y texto
          // resalten frente al gradiente lima/morado del tutorial.
          color: Colors.black.withValues(alpha: 0.30),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.7), width: 1.5),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              sub,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.92),
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // PASO 6 — Rankings y Ligas
  // -------------------------------------------------------------------------

  static Widget _buildRankingsWidget(AppLocalizations l10n) {
    final lg = l10n.translate('leagueLabel'); // ahora "Nivel"
    // Niveles por ELO reales (mismos umbrales que elo_to_league, migración 036).
    // Un jugador nuevo empieza en 1000 = Bronce y sube desde ahí. (nombre, color,
    // ELO mínimo).
    Color c(int tier) => Color(RankingService.leagueColors[tier]);
    final leagues = [
      ('$lg ${l10n.translate('leagueTier9')}', c(9), '2700'),
      ('$lg ${l10n.translate('leagueTier8')}', c(8), '2200'),
      ('$lg ${l10n.translate('leagueTier6')}', c(6), '1500'),
      ('$lg ${l10n.translate('leagueTier5')}', c(5), '1300'),
      ('$lg ${l10n.translate('leagueTier4')}', c(4), '1150'),
      ('$lg ${l10n.translate('leagueTier3')}', c(3), '1000'),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Pirámide de ligas: cada barra usa el color de la liga como fill
        // sólido y texto NEGRO sobre fondo claro (mejor contraste que el
        // texto coloreado original sobre fondo translúcido similar).
        ...leagues.reversed.toList().asMap().entries.map((entry) {
          final i = entry.key;
          final league = entry.value;
          final fraction = (0.4 + i * 0.1).clamp(0.4, 1.0);
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: FractionallySizedBox(
              widthFactor: fraction,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 7, horizontal: 8),
                decoration: BoxDecoration(
                  color: league.$2,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${league.$1} · ${league.$3}+ ELO',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
        Row(
          children: [
            _infoChip(
              icon: Icons.public_rounded,
              text: l10n.translate('tutRankGlobal'),
              color: const Color(0xFFCE93D8),
            ),
            const SizedBox(width: 10),
            _infoChip(
              icon: Icons.today_rounded,
              text: l10n.translate('tutRankDaily'),
              color: const Color(0xFFFFD54F),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.30),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
          ),
          child: Row(
            children: [
              const Icon(Icons.calendar_month_rounded,
                  color: Colors.white, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.translate('tutSeasonInfo'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static Widget _infoChip({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.30),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.85), width: 1.5),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}