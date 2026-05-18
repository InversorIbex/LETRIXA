// screens/main_screen.dart - PANTALLA PRINCIPAL CON NAVEGACIÓN
import 'package:flutter/material.dart';
import '../main.dart' show appRouteObserver;
import '../widgets/app_bottom_bar.dart';
import '../widgets/banner_ad_widget.dart';
import '../mixins/achievement_checker_mixin.dart';
import 'home_screen.dart';
import 'daily_challenge_screen.dart';
import 'ranking_screen.dart';
import 'achievements_screen.dart';
import 'profile_screen.dart';

/// Pantalla principal que contiene la navegación por pestañas
///
/// Usa IndexedStack para gestionar las 5 pantallas del bottom bar:
/// - Índice 0: HomeScreen           (Inicio)
/// - Índice 1: DailyChallengeScreen (Reto Diario)
/// - Índice 2: RankingScreen        (Rankings)
/// - Índice 3: AchievementsScreen   (Logros)
/// - Índice 4: ProfileScreen        (Perfil)
///
/// NOTA: MainScreenState es público para que otras pantallas puedan
/// usar findAncestorStateOfType<MainScreenState>() y llamar onItemTapped().
class MainScreen extends StatefulWidget {
  final int initialIndex;

  const MainScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainScreen> createState() => MainScreenState();
}

class MainScreenState extends State<MainScreen>
    with WidgetsBindingObserver, RouteAware, AchievementCheckerMixin {
  late int _currentIndex;
  final _profileKey = GlobalKey<ProfileScreenState>();
  final _rankingKey = GlobalKey<RankingScreenState>();
  final _achievementsKey = GlobalKey<AchievementsScreenState>();

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    WidgetsBinding.instance.addObserver(this);
    // Mostrar pendientes acumulados (p. ej. logros desbloqueados al salir
    // de una pantalla anterior antes de que pudieran mostrarse).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      checkPendingAchievements();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      appRouteObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    // Una pantalla por encima (Practice/Game/Results/...) ha hecho pop:
    // volvemos a estar visibles, así que mostramos pendientes acumulados.
    checkPendingAchievements();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Al volver del background mostrar logros pendientes (p. ej. desbloqueados
    // por sync en la nube o cerrados antes de poder mostrarse).
    if (state == AppLifecycleState.resumed) {
      checkPendingAchievements();
    }
  }

  /// Índice de la pestaña actualmente visible (0-4).
  int get currentTab => _currentIndex;

  /// Navega programáticamente a una página.
  /// Índices: 0=Inicio 1=RetoDiario 2=Rankings 3=Logros 4=Perfil
  void onItemTapped(int index) {
    setState(() => _currentIndex = index);
    if (index == 2) {
      _rankingKey.currentState?.refresh();
    } else if (index == 3) {
      _achievementsKey.currentState?.refreshAchievements();
    } else if (index == 4) {
      _profileKey.currentState?.refreshStats();
    }
    // Al cambiar de tab también barrer pendientes.
    checkPendingAchievements();
  }

  @override
  Widget build(BuildContext context) {
    // Si estamos en un tab distinto de Home, el back físico debe llevar
    // al usuario al tab Home en vez de salir de la app.
    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_currentIndex != 0) {
          onItemTapped(0);
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: [
            const HomeScreen(),              // Índice 0
            const DailyChallengeScreen(),    // Índice 1
            RankingScreen(key: _rankingKey),  // Índice 2
            AchievementsScreen(key: _achievementsKey), // Índice 3
            ProfileScreen(key: _profileKey), // Índice 4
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
      ),
    );
  }
}
