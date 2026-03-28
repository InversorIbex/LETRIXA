import 'package:flutter/material.dart';
import '../models/tutorial_step.dart';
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
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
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
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildColorBox(AppColors.success, '✓', l10n.tutorialValidCorrect),
        const SizedBox(width: 20),
        _buildColorBox(Colors.orange, '!', l10n.tutorialValidRepeated),
        const SizedBox(width: 20),
        _buildColorBox(AppColors.error, '✗', l10n.tutorialValidInvalid),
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
        const SizedBox(height: 12),
        _buildModeCard(Icons.school, l10n.translate('tutorialModeIndividual'), AppColors.success),
        const SizedBox(height: 12),
        _buildModeCard(Icons.emoji_events, l10n.tutorialModeDailyChallenge, Colors.orange),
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
}