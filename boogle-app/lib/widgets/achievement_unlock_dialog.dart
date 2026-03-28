// widgets/achievement_unlock_dialog.dart - DIALOG CON LETRI
import 'package:flutter/material.dart';
import '../models/achievement.dart';
import '../widgets/mascot_widget.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import '../services/audio_service.dart';
import '../services/haptic_service.dart';

class AchievementUnlockDialog {
  /// Mostrar dialog de logro desbloqueado con LETRI
  static Future<void> show(
    BuildContext context,
    Achievement achievement,
  ) async {
    final l10n = AppLocalizations.of(context);
    
    // Efectos de celebración
    await AudioService.playBackground('celebration');
    await HapticService.success();
    
    if (!context.mounted) return;
    
    await showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (BuildContext dialogContext) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF667eea),
                Color(0xFF764ba2),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.purple.withValues(alpha: 0.5),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Título
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.emoji_events,
                          color: Colors.amber,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            l10n.translate('achievementUnlocked'),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // LETRI celebrando
                    AnimatedMascot(
                      mood: MascotMood.champion,
                      phrase: _getCelebrationPhrase(l10n),
                      size: 100,
                    ),
                  ],
                ),
              ),
              
              // Contenido del logro
              Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Emoji grande del logro
                    Text(
                      achievement.icon,
                      style: const TextStyle(fontSize: 64),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Título del logro
                    Text(
                      l10n.translate(achievement.title),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Descripción
                    Text(
                      l10n.translate(achievement.description),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Puntos ganados
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.accent],
                        ),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.stars,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '+${achievement.points} ${l10n.translate('points')}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Botón de cerrar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: ElevatedButton(
                  onPressed: () async {
                    await AudioService.stopBackground();
                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF667eea),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 5,
                  ),
                  child: Text(
                    l10n.translate('awesome'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    
    // Limpiar audio al cerrar
    await AudioService.stopBackground();
  }

  /// Obtener frase de celebración aleatoria
  static String _getCelebrationPhrase(AppLocalizations l10n) {
    // Usar frases de éxito del sistema de motivación
    final phrases = [
      l10n.translate('motivationSuccess1'),  // ¡Increíble! ¡Eres un genio!
      l10n.translate('motivationSuccess2'),  // ¡Fantástico! ¡Sigue así!
      l10n.translate('motivationSuccess6'),  // ¡Impresionante! ¡Eres imparable!
      l10n.translate('motivationSuccess31'), // BOOM! ¡Eso es palabra de oro!
      l10n.translate('motivationSuccess39'), // BOOM SHAKALAKA! ¡Imparable!
    ];
    return phrases[(DateTime.now().millisecond % phrases.length)];
  }

  /// Mostrar múltiples logros desbloqueados
  static Future<void> showMultiple(
    BuildContext context,
    List<Achievement> achievements,
  ) async {
    for (var achievement in achievements) {
      if (!context.mounted) break;
      await show(context, achievement);
      // Pequeña pausa entre logros
      await Future.delayed(const Duration(milliseconds: 300));
    }
  }
}