// main.dart - CON i18n COMPLETO Y GDPR + TRANSICIONES + .env
import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:page_transition/page_transition.dart';
import 'providers/auth_provider.dart';
import 'providers/game_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/main_screen.dart';
import 'screens/create_room_screen.dart';
import 'screens/join_room_screen.dart';
import 'screens/waiting_room_screen.dart';
import 'screens/multiplayer_menu_screen.dart';
import 'screens/results_screen.dart';
import 'screens/custom_league_detail_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/info_screen.dart';
import 'screens/daily_challenge_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/tutorial_screen.dart';
import 'screens/game_screen.dart';
import 'screens/home_screen.dart';
import 'screens/language_selection_screen.dart';
import 'screens/gdpr_consent_screen.dart';
import 'utils/constants.dart';
import 'utils/app_localizations.dart';
import 'app_config.dart';
import 'services/consent_service.dart';
import 'services/analytics_consent_service.dart';
import 'services/matchmaking_service.dart';
import 'services/reconnection_service.dart';
import 'screens/premium_screen.dart';
import 'screens/upgrade_screen.dart';
import 'screens/round_break_screen.dart';
import 'screens/multiplayer_hub_screen.dart';
import 'screens/bot_select_screen.dart';
import 'screens/bot_config_screen.dart';
import 'screens/bot_game_screen.dart';
import 'models/bot_player.dart';
import 'screens/duel_inbox_screen.dart';
import 'screens/friends_screen.dart';
import 'screens/matchmaking_config_screen.dart';
import 'screens/matchmaking_screen.dart';
import 'screens/create_duel_screen.dart';
import 'screens/duel_share_screen.dart';
import 'screens/play_duel_screen.dart';
import 'services/deep_link_service.dart';
import 'services/player_registration_service.dart';
import 'firebase_options.dart';

/// Observer global usado por MainScreen (RouteAware) para detectar cuándo
/// vuelve a estar visible al hacerse pop de la pantalla superior, y así
/// disparar la comprobación de logros pendientes.
final RouteObserver<ModalRoute<void>> appRouteObserver =
    RouteObserver<ModalRoute<void>>();


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Bloquear orientación a vertical: el tablero es cuadrado y la UI no se
  // adapta a horizontal (no merece la complejidad de un layout doble).
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Dibujar de borde a borde y hacer transparentes las barras del sistema.
  // Sin esto, la barra de navegación inferior aparece como una franja blanca
  // bajo el gradiente (no se veía el fondo cubriendo toda la pantalla).
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarContrastEnforced: false,
  ));

  // Firebase (Analytics + Crashlytics).
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // RGPD/KVKK/UU-PDP: Analytics y Crashlytics arrancan DESACTIVADOS y solo se
  // activan si el usuario aceptó la analítica en el consentimiento. En el
  // primer arranque (sin consentimiento aún) quedan apagados. Se vuelve a
  // aplicar al aceptar el consentimiento (ver GdprConsentDialog/Screen).
  await AnalyticsConsentService.apply();
  // Errores del framework Flutter (excepciones en build/layout/gestos).
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  // Errores asíncronos que escapan al framework (zonas, isolates raíz).
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  // Validar configuración al inicio
  AppConfig.validateConfig();

  // ✅ Inicializar Supabase con variables de entorno
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );

  // Monitor de conectividad: dispara los callbacks de reenganche del multijugador
  // al recuperar la conexión. Sin esta llamada el servicio no escuchaba nada.
  ReconnectionService.initialize();

  // Reportes de ELO que no se pudieron enviar sin conexión: reintentar al abrir
  // la app y cada vez que vuelva la conexión (idempotente por sala).
  unawaited(MatchmakingService.retryPendingReports());
  ReconnectionService.addReconnectionCallback(
    () => MatchmakingService.retryPendingReports(),
  );

  // AdMob se inicializa MÁS TARDE, dentro del flujo de consentimiento (UMP):
  // no se puede solicitar ningún anuncio hasta que ConsentInformation
  // confirme canRequestAds() (RGPD/EEE+UK y regulaciones de EEUU). Ver
  // ConsentService.gatherConsentAndInitAds(), disparado tras el primer frame.

  // Cargar la preferencia de tema antes del primer frame para evitar
  // un parpadeo claro→oscuro al arrancar.
  final themeProvider = ThemeProvider();
  await themeProvider.load();

  // Idioma de la interfaz ANTES del primer frame.
  //
  // Sin esto el splash ("Preparando todo para ti… ¡Listo!") salía en el idioma
  // del SISTEMA: quien tuviera el móvil en español lo veía en español aunque
  // hubiera elegido otro idioma en la app, porque el idioma elegido no se leía
  // hasta que AuthProvider terminaba de cargar — bastante después del primer
  // frame, cuando el splash ya había pintado sus textos.
  //
  // En la primera instalación todavía no hay idioma elegido: se arranca en
  // inglés, que es el idioma franco hasta que el jugador elige el suyo en la
  // pantalla de selección (lo primero que ve).
  final prefs = await SharedPreferences.getInstance();
  final storedLanguage = prefs.getString('player_language');
  final initialLocale = (storedLanguage == null || storedLanguage.isEmpty)
      ? const Locale('en', 'GB')
      : AuthProvider.parseStoredLanguage(storedLanguage)?.toLocale() ??
          const Locale('en', 'GB');

  runApp(LetrixaApp(
    themeProvider: themeProvider,
    initialLocale: initialLocale,
  ));
}

class LetrixaApp extends StatefulWidget {
  const LetrixaApp({
    super.key,
    required this.themeProvider,
    required this.initialLocale,
  });

  final ThemeProvider themeProvider;

  /// Idioma con el que se pinta el PRIMER frame (splash incluido): el elegido
  /// por el jugador, o inglés si aún no ha elegido ninguno.
  final Locale initialLocale;

  @override
  State<LetrixaApp> createState() => _LetrixaAppState();
}

class _LetrixaAppState extends State<LetrixaApp> with WidgetsBindingObserver {
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    _locale = widget.initialLocale;
    WidgetsBinding.instance.addObserver(this);
    // Diferir la inicialización del deep link hasta DESPUÉS del primer frame:
    // así Flutter ya está renderizando antes de tocar el plugin app_links.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(DeepLinkService.init());
      // Consentimiento de privacidad de Google (UMP): muestra el formulario de
      // AdMob a usuarios del EEE/UK y EEUU cuando corresponde, y solo entonces
      // inicializa el SDK de anuncios. Debe ir tras el primer frame porque el
      // formulario es una superposición nativa sobre la app ya renderizada.
      unawaited(ConsentService.gatherConsentAndInitAds());
      // Latido de presencia: al arrancar la app marcamos "en línea" para que los
      // amigos lo vean (throttled dentro del servicio).
      unawaited(PlayerRegistrationService.touchPresence());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Al volver del background renovamos la presencia (el throttle interno evita
    // llamadas seguidas si el usuario alterna rápido).
    if (state == AppLifecycleState.resumed) {
      unawaited(PlayerRegistrationService.touchPresence());
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) {
            final ap = AuthProvider();
            // Excepciones en este Future no se propagan al árbol (cascade
            // `..` lo desconectaba). Las capturamos explícitamente para que
            // un fallo aquí no deje el provider en estado inconsistente y
            // bloquee el primer build del Consumer2 que pinta SplashScreen.
            ap.loadPlayerInfo().catchError((Object e, StackTrace st) {
              debugPrint('❌ AuthProvider.loadPlayerInfo boot error: $e');
              debugPrint('Stack: $st');
            });
            return ap;
          },
        ),
        ChangeNotifierProvider(create: (_) => GameProvider()),
        ChangeNotifierProvider.value(value: widget.themeProvider),
      ],
      child: Consumer2<AuthProvider, ThemeProvider>(
        builder: (context, authProvider, themeProvider, _) {
          // Actualizar locale cuando cambia el idioma en AuthProvider
          if (authProvider.language != null) {
            final newLocale = authProvider.language!.toLocale();
            if (_locale != newLocale) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                setState(() {
                  _locale = newLocale;
                });
              });
            }
          }

          return MaterialApp(
            title: 'LETRIXA',
            debugShowCheckedModeBanner: false,
            navigatorKey: DeepLinkService.navigatorKey,
            navigatorObservers: [appRouteObserver],

            // Tope al tamaño de fuente del sistema.
            //
            // Android permite pedir hasta 2.0×, y en tablets es habitual dejarlo
            // subido para ver mejor. La partida tiene cajas de alto fijo (la
            // palabra en formación, los emojis de reacción, los chips del
            // marcador) que a partir de ~1.7× se recortan: el jugador veía la
            // palabra a medias. 1.3× sigue siendo una ayuda real para quien lo
            // necesita y no rompe ninguna de esas cajas.
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: child ?? const SizedBox.shrink(),
            ),

            // 🌍 CONFIGURACIÓN DE LOCALIZACIÓN
            locale: _locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('es'),           // Español
              Locale('en', 'US'),     // English (US)
              Locale('en', 'GB'),     // English (UK)
              Locale('fr'),           // Français
              Locale('de'),           // Deutsch
              Locale('it'),           // Italiano
              Locale('pt', 'BR'),     // Português (BR)
              Locale('pt', 'PT'),     // Português (PT)
              Locale('nl'),           // Nederlands
              Locale('id'),           // Bahasa Indonesia
              Locale('tr'),           // Türkçe
              Locale('pl'),           // Polski
            ],
            localeResolutionCallback: (locale, supportedLocales) {
              if (locale == null) {
                return const Locale('en', 'GB'); // Fallback
              }

              // Buscar coincidencia exacta (idioma + país)
              for (var supportedLocale in supportedLocales) {
                if (supportedLocale.languageCode == locale.languageCode &&
                    supportedLocale.countryCode == locale.countryCode) {
                  return supportedLocale;
                }
              }

              // Buscar coincidencia por idioma solamente
              for (var supportedLocale in supportedLocales) {
                if (supportedLocale.languageCode == locale.languageCode) {
                  // Para inglés, preferir UK si no especifica país
                  if (locale.languageCode == 'en') {
                    return const Locale('en', 'GB');
                  }
                  return supportedLocale;
                }
              }

              // Fallback final a inglés británico
              return const Locale('en', 'GB');
            },
            
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.primary,
                brightness: Brightness.light,
              ),
              textTheme: GoogleFonts.poppinsTextTheme(),
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.primary,
                brightness: Brightness.dark,
                // Anclamos surface/background a nuestros tonos navy
                // para que cards y diálogos respeten la paleta.
                surface: AppColors.darkSurface,
              ),
              scaffoldBackgroundColor: AppColors.darkBackground,
              dialogTheme: const DialogThemeData(
                backgroundColor: AppColors.darkSurface,
              ),
              cardTheme: const CardThemeData(
                color: AppColors.darkSurface,
              ),
              textTheme: GoogleFonts.poppinsTextTheme(
                ThemeData(brightness: Brightness.dark).textTheme,
              ),
              useMaterial3: true,
            ),
            themeMode: themeProvider.mode,
            
            initialRoute: '/',
            
            // ✅ SISTEMA DE RUTAS CON TRANSICIONES
            onGenerateRoute: (settings) {
              switch (settings.name) {
                // ═══════════════════════════════════════════════
                // PANTALLAS SIN TRANSICIÓN (Splash, Language)
                // ═══════════════════════════════════════════════
                case '/':
                  return MaterialPageRoute(
                    builder: (context) => const SplashScreen(),
                    settings: settings,
                  );
                
                case '/language-selection':
                  return MaterialPageRoute(
                    builder: (context) => const LanguageSelectionScreen(),
                    settings: settings,
                  );
                
                // ═══════════════════════════════════════════════
                // PANTALLAS IMPORTANTES - Scale
                // ═══════════════════════════════════════════════
                case '/gdpr':
                  return PageTransition(
                    type: PageTransitionType.scale,
                    alignment: Alignment.center,
                    duration: const Duration(milliseconds: 300),
                    child: const GdprConsentScreen(),
                    settings: settings,
                  );
                
                case '/tutorial':
                  return PageTransition(
                    type: PageTransitionType.scale,
                    alignment: Alignment.center,
                    duration: const Duration(milliseconds: 400),
                    child: const TutorialScreen(),
                    settings: settings,
                  );
                
                // ═══════════════════════════════════════════════
                // PANTALLAS PRINCIPALES - Fade
                // ═══════════════════════════════════════════════
                case '/welcome':
                  return PageTransition(
                    type: PageTransitionType.fade,
                    duration: const Duration(milliseconds: 300),
                    child: const WelcomeScreen(),
                    settings: settings,
                  );
                
                case '/home':
                  final homeArgs = settings.arguments as Map<String, dynamic>?;
                  final initialIndex = homeArgs?['initialIndex'] as int? ?? 0;
                  return PageTransition(
                    type: PageTransitionType.fade,
                    duration: const Duration(milliseconds: 300),
                    child: MainScreen(initialIndex: initialIndex),
                    settings: settings,
                  );
                
                case '/practice':
                  return PageTransition(
                    type: PageTransitionType.fade,
                    duration: const Duration(milliseconds: 300),
                    child: const PracticeScreen(),
                    settings: settings,
                  );
                
                case '/multiplayer-menu':
                  return PageTransition(
                    type: PageTransitionType.fade,
                    duration: const Duration(milliseconds: 300),
                    child: const MultiplayerMenuScreen(),
                    settings: settings,
                  );

                case '/friends':
                  return PageTransition(
                    type: PageTransitionType.rightToLeft,
                    duration: const Duration(milliseconds: 300),
                    child: const FriendsScreen(),
                    settings: settings,
                  );

                // Configuración de la partida (tablero + rondas) antes de buscar.
                case '/matchmaking-config':
                  return PageTransition(
                    type: PageTransitionType.fade,
                    duration: const Duration(milliseconds: 300),
                    child: const MatchmakingConfigScreen(),
                    settings: settings,
                  );

                // Emparejamiento contra desconocidos. Argumento:
                // {'boardSize': 4|5|6, 'rounds': 1..5}.
                case '/matchmaking':
                  final args = settings.arguments;
                  final boardSize = args is Map ? (args['boardSize'] as int? ?? 4) : 4;
                  final rounds = args is Map ? (args['rounds'] as int? ?? 5) : 5;
                  return PageTransition(
                    type: PageTransitionType.fade,
                    duration: const Duration(milliseconds: 300),
                    child: MatchmakingScreen(
                      boardSize: boardSize,
                      rounds: rounds,
                    ),
                    settings: settings,
                  );

                case '/bots':
                  return PageTransition(
                    type: PageTransitionType.fade,
                    duration: const Duration(milliseconds: 300),
                    child: const BotSelectScreen(),
                    settings: settings,
                  );

                case '/bot-config':
                  return PageTransition(
                    type: PageTransitionType.fade,
                    duration: const Duration(milliseconds: 300),
                    child: BotConfigScreen(bot: settings.arguments as BotPlayer),
                    settings: settings,
                  );

                case '/bot-game':
                  final a = settings.arguments as Map<String, dynamic>;
                  return PageTransition(
                    type: PageTransitionType.fade,
                    duration: const Duration(milliseconds: 300),
                    child: BotGameScreen(
                      bot: a['bot'] as BotPlayer,
                      boardSize: a['boardSize'] as int,
                      rounds: a['rounds'] as int,
                      seconds: a['seconds'] as int,
                    ),
                    settings: settings,
                  );

                // ═══════════════════════════════════════════════
                // MODO DUELO
                // ═══════════════════════════════════════════════
                case '/multiplayer-hub':
                  final hubWt = settings.arguments is Map &&
                      (settings.arguments as Map)['walkthrough'] == true;
                  return PageTransition(
                    type: PageTransitionType.fade,
                    duration: const Duration(milliseconds: 300),
                    child: MultiplayerHubScreen(walkthrough: hubWt),
                    settings: settings,
                  );

                case '/duel-inbox':
                  return PageTransition(
                    type: PageTransitionType.rightToLeft,
                    duration: const Duration(milliseconds: 300),
                    child: const DuelInboxScreen(),
                    settings: settings,
                  );

                case '/duel-create':
                  final duelArgs = settings.arguments is CreateDuelArgs
                      ? settings.arguments as CreateDuelArgs
                      : null;
                  return PageTransition(
                    type: PageTransitionType.rightToLeft,
                    duration: const Duration(milliseconds: 300),
                    child: CreateDuelScreen(args: duelArgs),
                    settings: settings,
                  );

                case '/duel-share':
                  return PageTransition(
                    type: PageTransitionType.scale,
                    alignment: Alignment.center,
                    duration: const Duration(milliseconds: 300),
                    child: DuelShareScreen(
                      shareUrl: (settings.arguments as String?) ?? '',
                    ),
                    settings: settings,
                  );

                case '/duel-play':
                  return PageTransition(
                    type: PageTransitionType.fade,
                    duration: const Duration(milliseconds: 300),
                    child: PlayDuelScreen(
                      duelId: (settings.arguments as String?) ?? '',
                    ),
                    settings: settings,
                  );
                
                case '/daily-challenge':
                  return PageTransition(
                    type: PageTransitionType.fade,
                    duration: const Duration(milliseconds: 300),
                    child: const DailyChallengeScreen(),
                    settings: settings,
                  );
                
                case '/waiting_room':
                  // Args opcionales para el 1v1 con un amigo (sin código/QR):
                  // {oneVsOne: true, opponentName: '...'}.
                  final wrArgs =
                      settings.arguments is Map ? settings.arguments as Map : null;
                  return PageTransition(
                    type: PageTransitionType.fade,
                    duration: const Duration(milliseconds: 300),
                    child: WaitingRoomScreen(
                      oneVsOne: wrArgs?['oneVsOne'] == true,
                      opponentName: wrArgs?['opponentName'] as String?,
                    ),
                    settings: settings,
                  );
                
                // ═══════════════════════════════════════════════
                // PANTALLAS SECUNDARIAS - Slide
                // ═══════════════════════════════════════════════
                case '/create':
                  return PageTransition(
                    type: PageTransitionType.rightToLeft,
                    duration: const Duration(milliseconds: 300),
                    child: const CreateRoomScreen(),
                    settings: settings,
                  );
                
                case '/join':
                  // arguments: código de sala (String) desde un enlace
                  // /join/<código>; null al navegar desde el menú.
                  return PageTransition(
                    type: PageTransitionType.rightToLeft,
                    duration: const Duration(milliseconds: 300),
                    child: JoinRoomScreen(
                      initialCode: settings.arguments as String?,
                    ),
                    settings: settings,
                  );
                
                case '/settings':
                  return PageTransition(
                    type: PageTransitionType.rightToLeft,
                    duration: const Duration(milliseconds: 300),
                    child: const SettingsScreen(),
                    settings: settings,
                  );
                
                case '/info':
                  return PageTransition(
                    type: PageTransitionType.rightToLeft,
                    duration: const Duration(milliseconds: 300),
                    child: const InfoScreen(),
                    settings: settings,
                  );
                
                // ═══════════════════════════════════════════════
                // PANTALLAS ESPECIALES - Slide desde abajo
                // ═══════════════════════════════════════════════
                case '/results':
                  return PageTransition(
                    type: PageTransitionType.bottomToTop,
                    duration: const Duration(milliseconds: 300),
                    child: const ResultsScreen(),
                    settings: settings,
                  );
                
                // ═══════════════════════════════════════════════
                // RUTA ESPECIAL /game (con lógica de argumentos)
                // ═══════════════════════════════════════════════
                case '/game':
                  final args = settings.arguments;
                  String? roomId;
                  
                  if (args is Map<String, dynamic>) {
                    roomId = args['roomId'] as String?;
                  } else if (args is String) {
                    roomId = args;
                  }
                  
                  if (roomId != null) {
                    return PageTransition(
                      type: PageTransitionType.fade,
                      duration: const Duration(milliseconds: 300),
                      child: GameScreen(roomId: roomId),
                      settings: settings,
                    );
                  }
                  
                  // Fallback si no hay roomId
                  return MaterialPageRoute(
                    builder: (context) => const HomeScreen(),
                  );
                
                case '/premium':
                  return PageTransition(
                    type: PageTransitionType.bottomToTop,
                    duration: const Duration(milliseconds: 350),
                    child: const PremiumScreen(),
                    settings: settings,
                  );

                case '/upgrade':
                  return PageTransition(
                    type: PageTransitionType.bottomToTop,
                    duration: const Duration(milliseconds: 350),
                    child: const UpgradeScreen(),
                    settings: settings,
                  );

                case '/round-break':
                  return PageTransition(
                    type: PageTransitionType.bottomToTop,
                    duration: const Duration(milliseconds: 300),
                    child: const RoundBreakScreen(),
                    settings: settings,
                  );

                case '/custom-league':
                  // Argumento: el código de la liga (String)
                  final code = (settings.arguments as String?) ?? '';
                  return MaterialPageRoute(
                    builder: (_) => CustomLeagueDetailScreen(leagueCode: code),
                    settings: settings,
                  );

                // ═══════════════════════════════════════════════
                // DEFAULT - Ruta no encontrada
                // ═══════════════════════════════════════════════
                default:
                  return MaterialPageRoute(
                    builder: (context) => const HomeScreen(),
                    settings: settings,
                  );
              }
            },
          );
        },
      ),
    );
  }
}