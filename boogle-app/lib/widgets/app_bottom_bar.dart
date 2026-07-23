import 'package:flutter/material.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import '../utils/walkthrough_keys.dart';

class AppBottomBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  /// Anclas del recorrido guiado que reparte MainScreen. Null fuera del tour:
  /// las pestañas no llevan GlobalKey.
  final WalkthroughKeys? walkthroughKeys;

  const AppBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.walkthroughKeys,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceFor(context),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Container(
          height: 65,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(context: context, icon: Icons.home_rounded,          label: l10n.translate('home'),           index: 0),
              _buildNavItem(context: context, icon: Icons.calendar_month_rounded, label: l10n.translate('dailyChallenge'), index: 1),
              _buildNavItem(context: context, icon: Icons.leaderboard_rounded,   label: l10n.translate('rankingsTitle'),  index: 2),
              _buildNavItem(context: context, icon: Icons.workspace_premium_rounded, label: l10n.translate('achievements'), index: 3, key: walkthroughKeys?.achievementsTab),
              _buildNavItem(context: context, icon: Icons.person_rounded,        label: l10n.translate('profile'),        index: 4, key: walkthroughKeys?.profileTab),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required int index,
    Key? key,
  }) {
    final isSelected = currentIndex == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inactive = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    Color iconColor;
    Color backgroundColor;

    switch (index) {
      case 0: // Inicio
        iconColor       = isSelected ? AppColors.primary : inactive;
        backgroundColor = isSelected ? AppColors.primary.withValues(alpha: 0.15) : Colors.transparent;
        break;
      case 1: // Reto Diario
        iconColor       = isSelected ? Colors.orange.shade600 : inactive;
        backgroundColor = isSelected ? Colors.orange.withValues(alpha: 0.15) : Colors.transparent;
        break;
      case 2: // Rankings
        iconColor       = isSelected ? Colors.purple.shade400 : inactive;
        backgroundColor = isSelected ? Colors.purple.withValues(alpha: 0.15) : Colors.transparent;
        break;
      case 3: // Logros
        iconColor       = isSelected ? Colors.amber.shade700 : inactive;
        backgroundColor = isSelected ? Colors.amber.withValues(alpha: 0.15) : Colors.transparent;
        break;
      case 4: // Perfil
        iconColor       = isSelected ? AppColors.accent : inactive;
        backgroundColor = isSelected ? AppColors.accent.withValues(alpha: 0.15) : Colors.transparent;
        break;
      default:
        iconColor       = inactive;
        backgroundColor = Colors.transparent;
    }

    return Expanded(
      key: key,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onTap(index),
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: iconColor, size: isSelected ? 26 : 22),
                const SizedBox(height: 2),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 300),
                  style: TextStyle(
                    fontSize: isSelected ? 10 : 9,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    color: iconColor,
                  ),
                  child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
