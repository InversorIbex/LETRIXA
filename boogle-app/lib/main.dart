import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/home_screen.dart';
import 'screens/game_screen.dart';
import 'screens/create_room_screen.dart';
import 'screens/join_room_screen.dart';
import 'screens/waiting_room_screen.dart';
import 'screens/results_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/info_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/daily_challenge_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/tutorial_screen.dart';
import 'screens/achievements_screen.dart';
import 'screens/main_screen.dart';
import 'providers/game_provider.dart';
import 'providers/auth_provider.dart';
import 'models/game_room.dart';
import 'services/dictionary_service.dart';
import 'l10n/app_localizations.dart';
import 'utils/constants.dart';
import 'config.dart';
import 'services/notification_service.dart';
import 'services/achievement_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar Supabase (configurar con tus credenciales)
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );
  
  // Inicializar diccionario
  await DictionaryService.initialize();

    
  // NUEVO: Inicializar notificaciones
  await NotificationService.initialize();
  await NotificationService.requestPermissions();
  await NotificationService.scheduleDailyReminder();

    // NUEVO: Verificar logros al iniciar
  await AchievementService.checkAchievements();
  
  runApp(const LetrixaApp());
}

class LetrixaApp extends StatefulWidget {
  const LetrixaApp({super.key});

  @override
  State<LetrixaApp> createState() => _LetrixaAppState();
}

class _LetrixaAppState extends State<LetrixaApp> {
  Locale _locale = const Locale('es');

  Locale _getLocaleFromLanguage(GameLanguage language) {
    switch (language) {
      case GameLanguage.en:
        return const Locale('en');
      case GameLanguage.fr:
        return const Locale('fr');
      case GameLanguage.es:
      default:
        return const Locale('es');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => GameProvider()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          // Cargar idioma inicial en el primer build
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            if (_locale == const Locale('es')) {
              await authProvider.loadPlayerInfo();
              final currentLocale = _getLocaleFromLanguage(authProvider.language);
              if (mounted && _locale != currentLocale) {
                setState(() {
                  _locale = currentLocale;
                });
              }
            }
          });
          
          // Actualizar locale cuando cambie el idioma (incluso si no hay nombre de jugador)
          final currentLocale = _getLocaleFromLanguage(authProvider.language);
          if (_locale != currentLocale) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  _locale = currentLocale;
                });
              }
            });
          }
          
          return MaterialApp(
            title: 'LETRIXA',
            debugShowCheckedModeBanner: false,
            locale: _locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('es'),
              Locale('en'),
              Locale('fr'),
            ],
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.primary,
                brightness: Brightness.light,
              ),
              textTheme: GoogleFonts.poppinsTextTheme(),
              useMaterial3: true,
            ),
            initialRoute: '/',
            routes: {
              '/': (context) => const SplashScreen(), 
              '/home': (context) => const MainScreen(),
              '/create': (context) => const CreateRoomScreen(),
              '/join': (context) => const JoinRoomScreen(),
              '/waiting': (context) => const WaitingRoomScreen(),
              '/waiting_room': (context) => const WaitingRoomScreen(),
              '/results': (context) => const ResultsScreen(),
              '/practice': (context) => const PracticeScreen(),
              //'/profile': (context) => const ProfileScreen(),
              '/info': (context) => const InfoScreen(),
              '/daily-challenge': (context) => const DailyChallengeScreen(),
              //'/achievements': (context) => const AchievementsScreen(),
              '/settings': (context) => const SettingsScreen(),
              '/tutorial': (context) => const TutorialScreen(),
              // NO incluir '/game' aquí porque requiere argumentos
            },
            onGenerateRoute: (settings) {
              // Manejar la ruta /game que requiere roomId
              if (settings.name == '/game') {
                final args = settings.arguments;
                
                String? roomId;
                
                // Soportar tanto Map como String directo
                if (args is Map<String, dynamic>) {
                  roomId = args['roomId'] as String?;
                } else if (args is String) {
                  roomId = args;
                }
                
                if (roomId != null) {
                  return MaterialPageRoute(
                    builder: (context) => GameScreen(roomId: roomId!),
                    settings: settings,
                  );
                }
                
                // Si no hay roomId, redirigir al home
                return MaterialPageRoute(
                  builder: (context) => const HomeScreen(),
                );
              }
              
              // Para otras rutas no definidas, retornar null
              return null;
            },
          );
        },
      ),
    );
  }
}