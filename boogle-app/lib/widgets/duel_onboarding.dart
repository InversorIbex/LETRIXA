// widgets/duel_onboarding.dart
// Onboarding del Modo Duelo: 3 tarjetas mostradas la primera vez que el
// usuario entra a la bandeja de duelos. El flag se persiste en
// SharedPreferences (`duel_onboarding_seen`) para no repetirlo.
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/app_localizations.dart';
import '../utils/constants.dart';

class DuelOnboarding extends StatefulWidget {
  const DuelOnboarding({super.key});

  static const String _seenKey = 'duel_onboarding_seen';

  /// Muestra el onboarding una sola vez. Devuelve cuando se cierra.
  static Future<void> maybeShow(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_seenKey) == true) return;
    if (!context.mounted) return;
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'duel-onboarding',
      barrierColor: Colors.black.withValues(alpha: 0.6),
      pageBuilder: (_, __, ___) => const DuelOnboarding(),
    );
    await prefs.setBool(_seenKey, true);
  }

  @override
  State<DuelOnboarding> createState() => _DuelOnboardingState();
}

class _DuelOnboardingState extends State<DuelOnboarding> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).pop();

  void _next() {
    if (_page >= 2) {
      _close();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final cards = [
      _OnbCard(
        icon: Icons.person_add_alt_1_rounded,
        accent: AppColors.primary,
        title: l10n.translate('duel_onb_1_title'),
        body: l10n.translate('duel_onb_1_body'),
      ),
      _OnbCard(
        icon: Icons.grid_view_rounded,
        accent: AppColors.accent,
        title: l10n.translate('duel_onb_2_title'),
        body: l10n.translate('duel_onb_2_body'),
      ),
      _OnbCard(
        icon: Icons.replay_circle_filled_rounded,
        accent: AppColors.pink,
        title: l10n.translate('duel_onb_3_title'),
        body: l10n.translate('duel_onb_3_body'),
      ),
    ];

    return Material(
      type: MaterialType.transparency,
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(28),
          padding: const EdgeInsets.symmetric(vertical: 24),
          constraints: const BoxConstraints(maxWidth: 420),
          decoration: BoxDecoration(
            color: AppColors.surfaceFor(context),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 320,
                child: PageView(
                  controller: _controller,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: cards,
                ),
              ),
              const SizedBox(height: 16),
              // Indicador de página.
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) {
                  final active = i == _page;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active
                          ? AppColors.primary
                          : AppColors.textSecondaryFor(context)
                              .withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: _close,
                      child: Text(l10n.translate('duel_onb_skip')),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: _next,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 28, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        _page >= 2
                            ? l10n.translate('duel_onb_done')
                            : l10n.translate('tutorialNext'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnbCard extends StatelessWidget {
  const _OnbCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 56, color: accent),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimaryFor(context),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            body,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: AppColors.textSecondaryFor(context),
            ),
          ),
        ],
      ),
    );
  }
}
