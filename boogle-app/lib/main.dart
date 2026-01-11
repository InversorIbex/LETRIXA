// main.dart - CON i18n COMPLETO Y GDPR
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'providers/auth_provider.dart';
import 'providers/game_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/main_screen.dart';
import 'screens/create_room_screen.dart';
import 'screens/join_room_screen.dart';
import 'screens/waiting_room_screen.dart';
import 'screens/multiplayer_menu_screen.dart';
import 'screens/results_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/info_screen.dart';
import 'screens/daily_challenge_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/tutorial_screen.dart';
import 'screens/game_screen.dart';
import 'screens/home_screen.dart';
import 'screens/language_selection_screen.dart';
import 'screens/gdpr_consent_screen.dart';  // 🔧 AGREGADO
import 'utils/constants.dart';
import 'utils/app_localizations.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Supabase.initialize(
    url: 'TU_SUPABASE_URL',
    anonKey: 'TU_SUPABASE_ANON_KEY',
  );
  
  runApp(const LetrixaApp());
}

class LetrixaApp extends StatefulWidget {
  const LetrixaApp({super.key});

  @override
  State<LetrixaApp> createState() => _LetrixaAppState();
}

class _LetrixaAppState extends State<LetrixaApp> {
  Locale? _locale;



  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider()..loadPlayerInfo(),
        ),
        ChangeNotifierProvider(create: (_) => GameProvider()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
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
              Locale('pt', 'BR'),     // Português (BR)
              Locale('pt', 'PT'),     // Português (PT)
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
            
            initialRoute: '/',
            routes: {
              '/': (context) => const SplashScreen(),
              '/language-selection': (context) => const LanguageSelectionScreen(),
              '/gdpr': (context) => const GdprConsentScreen(),  // 🔧 AGREGADO
              '/welcome': (context) => const WelcomeScreen(),
              '/home': (context) => const MainScreen(),
              '/create': (context) => const CreateRoomScreen(),
              '/join': (context) => const JoinRoomScreen(),
              '/waiting_room': (context) => const WaitingRoomScreen(),
              '/multiplayer-menu': (context) => const MultiplayerMenuScreen(),
              '/results': (context) => const ResultsScreen(),
              '/practice': (context) => const PracticeScreen(),
              '/info': (context) => const InfoScreen(),
              '/daily-challenge': (context) => const DailyChallengeScreen(),
              '/settings': (context) => const SettingsScreen(),
              '/tutorial': (context) => const TutorialScreen(),
            },
            
            onGenerateRoute: (settings) {
              if (settings.name == '/game') {
                final args = settings.arguments;
                
                String? roomId;
                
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
                
                return MaterialPageRoute(
                  builder: (context) => const HomeScreen(),
                );
              }
              
              return null;
            },
          );
        },
      ),
    );
  }
}