import 'package:flutter/material.dart';
import '../utils/constants.dart';

class AppBottomBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const AppBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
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
              _buildNavItem(
                icon: Icons.home_rounded,
                label: 'Inicio',
                index: 0,
              ),
              _buildNavItem(
                icon: Icons.workspace_premium_rounded,
                label: 'Logros',
                index: 1,
              ),
              _buildNavItem(
                icon: Icons.person_rounded,
                label: 'Perfil',
                index: 2,
              ),
              _buildNavItem(
                icon: Icons.settings_rounded,
                label: 'Ajustes',
                index: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isSelected = currentIndex == index;
    
    Color iconColor;
    Color backgroundColor;
    
    switch (index) {
      case 0: // Inicio
        iconColor = isSelected ? AppColors.primary : Colors.grey.shade600;
        backgroundColor = isSelected 
            ? AppColors.primary.withValues(alpha: 0.15) 
            : Colors.transparent;
        break;
      case 1: // Logros
        iconColor = isSelected ? Colors.amber.shade700 : Colors.grey.shade600;
        backgroundColor = isSelected 
            ? Colors.amber.withValues(alpha: 0.15) 
            : Colors.transparent;
        break;
      case 2: // Perfil
        iconColor = isSelected ? AppColors.accent : Colors.grey.shade600;
        backgroundColor = isSelected 
            ? AppColors.accent.withValues(alpha: 0.15) 
            : Colors.transparent;
        break;
      case 3: // Ajustes
        iconColor = isSelected ? Colors.indigo.shade600 : Colors.grey.shade600;
        backgroundColor = isSelected 
            ? Colors.indigo.withValues(alpha: 0.15) 
            : Colors.transparent;
        break;
      default:
        iconColor = Colors.grey.shade600;
        backgroundColor = Colors.transparent;
    }

    return Expanded(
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
                Icon(
                  icon,
                  color: iconColor,
                  size: isSelected ? 26 : 22,
                ),
                const SizedBox(height: 2),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 300),
                  style: TextStyle(
                    fontSize: isSelected ? 10 : 9,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    color: iconColor,
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}