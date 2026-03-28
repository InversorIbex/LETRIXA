// mixins/achievement_checker_mixin.dart - VERIFICAR LOGROS AUTOMÁTICAMENTE
import 'package:flutter/material.dart';
import '../services/achievement_service.dart';
import '../widgets/achievement_unlock_dialog.dart';

/// Mixin para verificar y mostrar logros desbloqueados automáticamente
/// 
/// Uso:
/// ```dart
/// class MyScreenState extends State<MyScreen> with AchievementCheckerMixin {
///   @override
///   void initState() {
///     super.initState();
///     checkPendingAchievements(); // Llamar al iniciar
///   }
/// }
/// ```
mixin AchievementCheckerMixin<T extends StatefulWidget> on State<T> {
  bool _isCheckingAchievements = false;

  /// Verificar si hay logros pendientes de mostrar
  Future<void> checkPendingAchievements() async {
    // Evitar múltiples checks simultáneos
    if (_isCheckingAchievements) return;
    if (!mounted) return;

    _isCheckingAchievements = true;

    try {
      // Pequeña pausa para que la pantalla se renderice primero
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (!mounted) return;

      // Obtener logros pendientes
      final pendingAchievements = await AchievementService.getPendingAchievements();
      
      if (!mounted) return;
      
      // Mostrar dialogs si hay logros pendientes
      if (pendingAchievements.isNotEmpty) {
        await AchievementUnlockDialog.showMultiple(context, pendingAchievements);
      }
    } catch (e) {
      debugPrint('Error checking pending achievements: $e');
    } finally {
      _isCheckingAchievements = false;
    }
  }

  /// Verificar logros y luego mostrar pendientes
  /// (útil para cuando termina una partida)
  Future<void> checkAndShowAchievements() async {
    if (!mounted) return;

    try {
      // Verificar progreso de logros
      await AchievementService.checkAchievements();
      
      if (!mounted) return;

      // Mostrar logros pendientes
      await checkPendingAchievements();
    } catch (e) {
      debugPrint('Error checking achievements: $e');
    }
  }
}