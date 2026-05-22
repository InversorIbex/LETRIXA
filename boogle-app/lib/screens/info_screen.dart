import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
//import '../l10n/app_localizations.dart';
import '../utils/constants.dart';
import '../utils/app_localizations.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
 
    // Debug: verificar que las traducciones se carguen
    if (kDebugMode) {
      debugPrint('Objective: ${l10n.objective}');
      debugPrint('Objective Description: ${l10n.objectiveDescription}');
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.howToPlay),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradientFor(context),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Título
                Center(
                  child: Text(
                    l10n.gameRules,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                const SizedBox(height: 32),

                // Objetivo
                _buildSection(
                  context,
                  l10n.objective,
                  l10n.objectiveDescription,
                  Icons.flag,
                  AppColors.primary,
                ),
                const SizedBox(height: 24),

                // Cómo seleccionar
                _buildSection(
                  context,
                  l10n.howToSelect,
                  l10n.howToSelectDescription,
                  Icons.touch_app,
                  AppColors.secondary,
                ),
                const SizedBox(height: 24),

                // Reglas de palabras
                _buildSection(
                  context,
                  l10n.wordRules,
                  l10n.wordRulesDescription,
                  Icons.rule,
                  AppColors.accent,
                ),
                const SizedBox(height: 24),

                // Puntuación
                _buildSection(
                  context,
                  l10n.scoring,
                  l10n.scoringDescription,
                  Icons.star,
                  Colors.amber,
                ),
                const SizedBox(height: 24),

                // Consejos
                _buildSection(
                  context,
                  l10n.tips,
                  l10n.tipsDescription,
                  Icons.lightbulb,
                  Colors.orange,
                ),
                const SizedBox(height: 32),

                // Botón de cierre
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      l10n.gotIt,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    Color iconColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha:0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 36,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha:0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.grey.shade200,
                width: 1,
              ),
            ),
            child: Text(
              description,
              style: const TextStyle(
                color: AppColors.textPrimary,
                height: 1.7,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

