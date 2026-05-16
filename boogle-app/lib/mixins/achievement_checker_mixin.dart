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
  // Flag estático: hay varias pantallas (MainScreen + Practice/Daily/Results)
  // que usan este mixin y pueden disparar checkPendingAchievements en
  // paralelo. Compartir el flag evita que dos instancias muestren el mismo
  // logro al mismo tiempo (race entre getPendingAchievements y
  // markAchievementShown).
  static bool _isCheckingAchievements = false;

  /// Verificar si hay logros pendientes de mostrar
  Future<void> checkPendingAchievements() async {
    // Evitar múltiples checks simultáneos en cualquier pantalla
    if (_isCheckingAchievements) return;
    if (!mounted) return;

    _isCheckingAchievements = true;

    try {
      // Pequeña pausa para que la pantalla se renderice primero
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (!mounted) return;

      // Obtener logros pendientes (NO los borra; se borran uno a uno
      // tras mostrarlos con éxito mediante markAchievementShown).
      final pendingAchievements = await AchievementService.getPendingAchievements();
      debugPrint('🏆 checkPendingAchievements: ${pendingAchievements.length} pendientes: ${pendingAchievements.map((a) => a.id).join(', ')}');

      if (!mounted) return;

      for (final achievement in pendingAchievements) {
        if (!mounted) break;
        debugPrint('🏆 Mostrando logro: ${achievement.id}');
        await AchievementUnlockDialog.show(context, achievement);
        // Solo marcar como mostrado tras cerrar el dialog con éxito
        await AchievementService.markAchievementShown(achievement.id);
        debugPrint('🏆 Logro marcado como mostrado: ${achievement.id}');
        await Future.delayed(const Duration(milliseconds: 300));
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