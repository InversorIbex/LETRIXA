// screens/main_screen.dart - PANTALLA PRINCIPAL CON NAVEGACIÓN
import 'package:flutter/material.dart';
import '../widgets/app_bottom_bar.dart';
import '../widgets/banner_ad_widget.dart';
import 'home_screen.dart';
import 'daily_challenge_screen.dart';
import 'achievements_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';

/// Pantalla principal que contiene la navegación por pestañas
/// 
/// Usa PageView para gestionar las 5 pantallas principales:
/// - Índice 0: HomeScreen (pantalla de inicio)
/// - Índice 1: AchievementsScreen (logros)
/// - Índice 2: ProfileScreen (perfil del usuario)
/// - Índice 3: SettingsScreen (ajustes)
/// - Índice 4: DailyChallengeScreen (reto diario)
/// 
/// NOTA IMPORTANTE: MainScreenState es una clase PÚBLICA (sin guión bajo)
/// para permitir que HomeScreen la encuentre con findAncestorStateOfType
class MainScreen extends StatefulWidget {
  final int initialIndex;
  
  const MainScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainScreen> createState() => MainScreenState();  // ✅ Sin guión bajo
}

/// Estado público de MainScreen
/// 
/// Esta clase NO tiene guión bajo (_) para que sea accesible desde otros widgets.
/// HomeScreen la usa para navegar programáticamente al Daily Challenge:
/// 
/// ```dart
/// final mainScreenState = context.findAncestorStateOfType<MainScreenState>();
/// if (mainScreenState != null) {
///   mainScreenState.onItemTapped(4); // Navegar a Daily Challenge
/// }
/// ```
class MainScreenState extends State<MainScreen> {
  late int _currentIndex;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Callback llamado cuando el PageView cambia de página
  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  /// Navega programáticamente a una página específica
  /// 
  /// Este método es PÚBLICO para permitir navegación desde otras pantallas.
  /// 
  /// Parámetros:
  /// - [index]: Índice de la página destino (0-4)
  /// 
  /// Ejemplo de uso:
  /// ```dart
  /// mainScreenState.onItemTapped(4); // Ir a Daily Challenge
  /// ```
  void onItemTapped(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        physics: const NeverScrollableScrollPhysics(), // Desactiva swipe - solo navegación por botones
        children: const [
          HomeScreen(),              // Índice 0
          AchievementsScreen(),      // Índice 1
          ProfileScreen(),           // Índice 2
          SettingsScreen(),          // Índice 3
          DailyChallengeScreen(),    // Índice 4
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BannerAdWidget(),
          AppBottomBar(
            currentIndex: _currentIndex,
            onTap: onItemTapped,
          ),
        ],
      ),
    );
  }
}