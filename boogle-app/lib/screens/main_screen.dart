// screens/main_screen.dart - PANTALLA PRINCIPAL CON NAVEGACIÓN
import 'package:flutter/material.dart';
import '../main.dart' show appRouteObserver;
import '../services/walkthrough_service.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import '../utils/walkthrough_keys.dart';
import '../widgets/app_bottom_bar.dart';
import '../widgets/coach_mark.dart';
import '../widgets/confetti_animation.dart';
import '../widgets/no_ads_announcement.dart';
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

  // El reto diario NO se construye hasta que el usuario entra en su tab:
  // su initState persiste el instante de inicio del crono, así que montarlo
  // de forma anticipada (IndexedStack construye todos los hijos) haría que
  // el tiempo del reto empezara a contar nada más abrir la app.
  late bool _dailyChallengeVisited;

  final _profileKey = GlobalKey<ProfileScreenState>();
  final _rankingKey = GlobalKey<RankingScreenState>();
  final _achievementsKey = GlobalKey<AchievementsScreenState>();

  // ── Recorrido guiado (solo primera instalación) ───────────────────────────
  // MainScreen es quien lo lleva porque es el único que ve a la vez el Home,
  // la barra de pestañas y las vueltas de las pantallas que se abren encima.
  WalkthroughStep? _wtStep;

  // Anclas de las burbujas del tour, propias de ESTE MainScreen (no estáticas):
  // se reparten a HomeScreen y AppBottomBar. Ser de instancia evita colisiones
  // de GlobalKey si llega a coexistir un segundo árbol (ver walkthrough_keys.dart).
  final WalkthroughKeys _wtKeys = WalkthroughKeys();

  /// El jugador ya pulsó donde se le decía y está "dentro" de esa pantalla:
  /// la burbuja se aparta hasta que vuelva.
  bool _wtInActivity = false;

  /// El paso de Multijugador se resuelve por su cuenta (espera el resultado del
  /// sub-recorrido del hub), así que didPopNext no debe avanzar cuando esa
  /// pantalla haga pop: lo haría dos veces.
  bool _wtSuppressPopAdvance = false;

  bool _wtCelebrating = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _dailyChallengeVisited = widget.initialIndex == 1;
    WidgetsBinding.instance.addObserver(this);
    // Mostrar pendientes acumulados (p. ej. logros desbloqueados al salir
    // de una pantalla anterior antes de que pudieran mostrarse).
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Anuncio de "Publicidad eliminada + Premium gratis" (una sola vez).
      // Va primero y se espera a que lo cierre: si no, el recorrido guiado de
      // las altas nuevas o un logro pendiente saldrían encima.
      await NoAdsAnnouncement.maybeShow(context);
      if (!mounted) return;
      checkPendingAchievements();
      _maybeStartWalkthrough();
    });
  }

  Future<void> _maybeStartWalkthrough() async {
    if (!await WalkthroughService.shouldShow()) return;
    final step = await WalkthroughService.currentStep();
    if (!mounted) return;
    setState(() => _wtStep = step);
  }

  /// Pulsó el botón señalado: le dejamos hacer la actividad de verdad. La
  /// burbuja vuelve cuando regrese al Home (didPopNext o cambio de pestaña).
  void _wtEnterActivity(VoidCallback action) {
    setState(() => _wtInActivity = true);
    action();
  }

  /// Paso de Multijugador: abre el hub en modo recorrido, que corre su propio
  /// mini-tour por las 4 tarjetas. Al volver, avanzamos aquí (o cerramos el tour
  /// entero si el usuario pulsó "Saltar" dentro del hub). Se resuelve con el
  /// resultado del pushNamed, no con didPopNext, así que lo silenciamos.
  Future<void> _wtEnterMultiplayer() async {
    _wtSuppressPopAdvance = true;
    setState(() => _wtInActivity = true);
    final result = await Navigator.pushNamed(
      context,
      '/multiplayer-hub',
      arguments: {'walkthrough': true},
    );
    _wtSuppressPopAdvance = false;
    if (!mounted) return;
    if (result == 'wt_abort') {
      await WalkthroughService.complete();
      if (!mounted) return;
      setState(() {
        _wtStep = null;
        _wtInActivity = false;
      });
    } else {
      await _wtAdvance();
    }
  }

  /// Siguiente paso (por haber hecho la actividad o por haberla saltado).
  Future<void> _wtAdvance() async {
    final current = _wtStep;
    if (current == null) return;

    final next = current.next;
    if (next == null) {
      await WalkthroughService.complete();
      if (!mounted) return;
      setState(() {
        _wtStep = null;
        _wtInActivity = false;
        _wtCelebrating = true;
      });
      _wtShowReward();
      return;
    }

    await WalkthroughService.saveStep(next);
    if (!mounted) return;
    setState(() {
      _wtStep = next;
      _wtInActivity = false;
    });
    // Los dos últimos pasos señalan pestañas: hay que estar en el Home para
    // verlas bien (y para que el jugador no pierda el hilo).
    if (_currentIndex != 0) onItemTapped(0);
  }

  Future<void> _wtSkipAll() async {
    await WalkthroughService.complete();
    if (!mounted) return;
    setState(() {
      _wtStep = null;
      _wtInActivity = false;
    });
  }

  void _wtShowReward() {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceFor(ctx),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            const Text('🎉', style: TextStyle(fontSize: 26)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.translate('wtDoneTitle'),
                style: TextStyle(
                  color: AppColors.textPrimaryFor(ctx),
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          l10n.translate('wtDoneBody'),
          style: TextStyle(color: AppColors.textSecondaryFor(ctx), height: 1.35),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              if (mounted) setState(() => _wtCelebrating = false);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary,
              foregroundColor: const Color(0xFF0F172A),
            ),
            child: Text(
              l10n.translate('wtDoneCta'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  /// La burbuja del paso actual, o nada si el tour no está activo / el jugador
  /// está haciendo la actividad / no estamos en la pestaña de Inicio.
  Widget? _walkthroughOverlay() {
    final step = _wtStep;
    if (step == null || _wtInActivity || _currentIndex != 0) return null;

    final l10n = AppLocalizations.of(context);

    final (GlobalKey target, VoidCallback action) = switch (step) {
      WalkthroughStep.singlePlayer => (
          _wtKeys.singlePlayer,
          () => Navigator.pushNamed(context, '/practice'),
        ),
      WalkthroughStep.dailyChallenge => (
          _wtKeys.dailyChallenge,
          () => onItemTapped(1),
        ),
      WalkthroughStep.botMatch => (
          _wtKeys.botMatch,
          () => Navigator.pushNamed(context, '/bots'),
        ),
      WalkthroughStep.multiplayer => (
          _wtKeys.multiplayer,
          () => Navigator.pushNamed(context, '/multiplayer-hub'),
        ),
      WalkthroughStep.achievements => (
          _wtKeys.achievementsTab,
          () => onItemTapped(3),
        ),
      WalkthroughStep.profile => (
          _wtKeys.profileTab,
          () => onItemTapped(4),
        ),
    };

    return CoachMark(
      key: ValueKey(step),
      targetKey: target,
      title: l10n.translate('wtStep${step.index + 1}Title'),
      message: l10n.translate('wtStep${step.index + 1}Body'),
      stepNumber: step.index + 1,
      totalSteps: WalkthroughService.totalSteps,
      // El paso de Multijugador abre un sub-recorrido dentro del hub.
      onTargetTap: step == WalkthroughStep.multiplayer
          ? _wtEnterMultiplayer
          : () => _wtEnterActivity(action),
      onNext: _wtAdvance,
      onSkip: _wtSkipAll,
    );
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

    // Y si esa pantalla era la actividad del paso actual del recorrido, ya está
    // hecha: al siguiente. (El paso de Multijugador se resuelve por su cuenta.)
    if (_wtSuppressPopAdvance) return;
    if (_wtStep != null && _wtInActivity) _wtAdvance();
  }

  /// Barra del recorrido en las pestañas (reto diario / logros / perfil): ahí no
  /// hay "volver atrás" que nos avise, así que el jugador necesita un botón
  /// explícito para seguir.
  Widget? _walkthroughTourBar() {
    if (_wtStep == null || !_wtInActivity || _currentIndex == 0) return null;

    final l10n = AppLocalizations.of(context);
    return Container(
      color: AppColors.secondary,
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      child: Row(
        children: [
          const Icon(Icons.explore_rounded, color: Color(0xFF0F172A), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.translate('wtTourBarHint'),
              style: const TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: _wtSkipAll,
            child: Text(
              l10n.translate('wtSkip'),
              style: const TextStyle(color: Color(0xFF0F172A)),
            ),
          ),
          ElevatedButton(
            onPressed: _wtAdvance,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F172A),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              l10n.translate('wtNext'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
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
    setState(() {
      _currentIndex = index;
      if (index == 1) _dailyChallengeVisited = true;
    });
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
    final coachMark = _walkthroughOverlay();
    final tourBar = _walkthroughTourBar();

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
      // El recorrido va FUERA del Scaffold, no dentro de su `body`: dos de sus
      // pasos (Logros y Perfil) señalan pestañas de la barra inferior, que vive
      // en `bottomNavigationBar` y por tanto queda fuera del body. Metido en el
      // body, el foco de esos pasos caía fuera de sus límites y no se veía nada.
      child: Stack(
        children: [
          Scaffold(
            body: IndexedStack(
              index: _currentIndex,
              children: [
                HomeScreen(walkthroughKeys: _wtKeys), // Índice 0
                // Índice 1: placeholder hasta la primera visita; una vez visitado
                // queda montado para conservar el progreso al cambiar de tab.
                _dailyChallengeVisited
                    ? const DailyChallengeScreen()
                    : const SizedBox.shrink(),
                RankingScreen(key: _rankingKey),  // Índice 2
                AchievementsScreen(key: _achievementsKey), // Índice 3
                ProfileScreen(key: _profileKey), // Índice 4
              ],
            ),
            bottomNavigationBar: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (tourBar != null) tourBar,
                AppBottomBar(
                  walkthroughKeys: _wtKeys,
                  currentIndex: _currentIndex,
                  // Durante el "échale un vistazo" de un paso de pestaña, el
                  // bottom bar no navega: si no, el jugador se va a Inicio y deja
                  // el recorrido colgado. El único camino es el del tour
                  // (Siguiente / Saltar). En la fase de burbuja el propio scrim
                  // del CoachMark ya tapa la barra, así que basta con este caso.
                  onTap: (_wtStep != null && _wtInActivity)
                      ? (_) {}
                      : onItemTapped,
                ),
              ],
            ),
          ),

          if (coachMark != null) coachMark,

          if (_wtCelebrating)
            const Positioned.fill(
              child: IgnorePointer(
                child: ConfettiAnimation(
                  shouldPlay: true,
                  child: SizedBox.expand(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
