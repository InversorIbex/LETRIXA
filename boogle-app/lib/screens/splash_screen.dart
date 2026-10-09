// screens/splash_screen.dart - VERSIÓN COMPLETA CON SELECCIÓN DE IDIOMA
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';
import '../services/initialization_service.dart';
import '../services/notification_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/upgrade_service.dart';
import '../services/premium_promo.dart';
import '../services/sync_service.dart';
import '../services/score_sync_service.dart';
import '../services/tutorial_service.dart';
import '../services/gdpr_service.dart';
import '../services/player_registration_service.dart';
import '../services/deep_link_service.dart';
import '../widgets/gdpr_consent_dialog.dart';
import '../providers/auth_provider.dart';
import '../utils/app_localizations.dart';
import '../utils/locale_helper.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  String _statusText = '';

  @override
  void initState() {
    super.initState();

    // Animaciones
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _controller.forward();

    // Inicializar app después de que se cargue el contexto
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeApp();
    });
  }

  Future<void> _initializeApp() async {
    try {
      final localizations = AppLocalizations.of(context);

      // Detectar idioma del dispositivo
      final deviceLanguage = LocaleHelper.detectDeviceLanguage();
      debugPrint('🌍 Idioma detectado del dispositivo: ${deviceLanguage.displayName}');
      
      // Actualizar estado del texto
      if (mounted) {
        setState(() => _statusText = localizations.loadingDictionaries);
      }
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (mounted) {
        setState(() => _statusText = localizations.preparingEverything);
      }
      
      // Inicializar servicios
      await InitializationService.initialize();
      await NotificationService.initialize();
      
      if (mounted) {
        setState(() => _statusText = localizations.ready);
      }
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (!mounted) return;
      
      // Capturar AuthProvider ANTES de operaciones async
      debugPrint('🔍 Capturando AuthProvider...');
      final authProvider = context.read<AuthProvider>();
      
      // Validar que los datos locales pertenecen a este dispositivo
      // (protección contra Android Auto Backup que restaura datos de otro móvil)
      await PlayerRegistrationService.validateLocalDataBelongsToDevice();

      // Cargar información del usuario
      debugPrint('🔍 Cargando información del jugador...');
      await authProvider.loadPlayerInfo();

      // Verificar que el player_id local existe en Supabase
      // Si no existe, recuperar o re-registrar por device_id
      final recovered = await PlayerRegistrationService.verifyOrRecoverPlayer();
      if (recovered) {
        await authProvider.loadPlayerInfo();
      }

      // Sincronización diaria de puntuación (free) y actividad (todos)
      final prefs = await SharedPreferences.getInstance();

      // Detectar si es usuario premium que reinstala o cambia de móvil
      final supabaseUser = Supabase.instance.client.auth.currentUser;
      final isLocallyPremium = prefs.getBool('is_premium') ?? false;
      final localPlayerId = prefs.getString('player_id');

      if (supabaseUser != null && !isLocallyPremium) {
        debugPrint('🔄 Restaurando cuenta premium desde la nube...');
        final restored = await UpgradeService.restoreFromCloud();
        if (restored) {
          await authProvider.loadPlayerInfo();
        }
      } else if (supabaseUser != null && isLocallyPremium && localPlayerId == null) {
        await UpgradeService.restoreFromCloud();
        await authProvider.loadPlayerInfo();
      }

      // Restaurar PREMIUM por device_id (mismo dispositivo, sin login).
      // account_type es la verdad del servidor y solo lo concede la compra
      // verificada de Google Play, así que esto NO es un agujero: sobrevive a
      // reinstalar la app sin tener que iniciar sesión ni restaurar la compra.
      //
      // En la misma consulta, el Premium de por vida de la promoción: si el
      // jugador se dio de alta antes del corte (created_at del servidor), lo
      // conserva aunque abra esta versión después del 31-dic o reinstale.
      final recoveredPlayerId = prefs.getString('player_id');
      if (recoveredPlayerId != null &&
          recoveredPlayerId.isNotEmpty &&
          ((prefs.getBool('is_premium') ?? false) == false ||
              !PremiumPromo.grantsPremium)) {
        try {
          final row = await Supabase.instance.client
              .from('public_players')
              .select('account_type, created_at')
              .eq('id', recoveredPlayerId)
              .maybeSingle();
          if (row != null && row['account_type'] == 'premium') {
            await prefs.setBool('is_premium', true);
            await authProvider.reloadPremiumStatus();
            debugPrint('✅ Premium restaurado por device_id (account_type=premium)');
          }
          if (row != null &&
              await PremiumPromo.markIfJoinedBefore(row['created_at'] as String?)) {
            await authProvider.reloadPremiumStatus();
            debugPrint('✅ Premium de por vida (alta anterior al corte)');
          }
        } catch (e) {
          debugPrint('⚠️ restore premium by device error: $e');
        }
      }

      // Si hay sesión iniciada, restaurar datos (stats + logros) de la nube.
      // Keyed por la cuenta; merge "gana el más alto" (idempotente).
      if (Supabase.instance.client.auth.currentUser != null) {
        await SyncService.downloadFromCloud();
        await authProvider.loadPlayerInfo();
      }

      final playerId = prefs.getString('player_id');
      final deviceId = prefs.getString('player_device_id');
      final displayName = prefs.getString('player_display_name');
      final language = prefs.getString('player_language') ?? 'es';
      debugPrint('🔑 player_id=$playerId');
      debugPrint('🔑 device_id=$deviceId');
      debugPrint('🔑 display_name=$displayName');
      if (playerId != null && playerId.isNotEmpty) {
        unawaited(ScoreSyncService.syncDailyIfNeeded(
          playerId: playerId,
          language: language,
        ));
      }

      debugPrint('🔍 PlayerName: ${authProvider.playerName}');
      debugPrint('🔍 Avatar: ${authProvider.avatar}');
      debugPrint('🔍 Language guardado: ${authProvider.language}');
      
      // ✨ NUEVA LÓGICA: Verificar si tiene idioma guardado
      final hasLanguage = authProvider.language != null;
      
      if (!hasLanguage) {
        // 🌍 PRIMERA VEZ - No tiene idioma guardado
        // No verificar GDPR aquí, se hará después de elegir idioma
        debugPrint('🌍 No hay idioma guardado - Primera instalación detectada');
        debugPrint('➡️ Navegando a LanguageSelectionScreen (/language-selection)');
        
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/language-selection');
        }
        return;
      }
      
      // Si tiene idioma, asegurarse de que esté establecido
      debugPrint('🔍 Idioma ya guardado: ${authProvider.language!.displayName}');
      
      if (!mounted) return;
      
      // Verificar consentimiento GDPR (SOLO si ya tiene idioma)
      debugPrint('🔍 Verificando consentimiento GDPR...');
      final hasConsent = await GdprService.hasGivenConsent();
      debugPrint('🔍 Has consent: $hasConsent');
      
      if (!hasConsent && mounted) {
        debugPrint('🔍 Mostrando diálogo GDPR...');
        
        final accepted = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) => PopScope(
            canPop: false,
            child: GdprConsentDialog(
              onAccepted: () {
                debugPrint('✅ Callback onAccepted ejecutado');
              },
            ),
          ),
        );
        
        debugPrint('🔍 Resultado del diálogo: $accepted');
        
        if (accepted != true) {
          debugPrint('❌ Usuario rechazó GDPR');
          if (mounted) {
            await _showExitDialog();
          }
          return;
        }
        
        debugPrint('✅ Usuario aceptó GDPR, continuando...');
      }
      
      if (!mounted) return;
      
      // Verificar si tiene nombre/avatar
      final hasPlayerInfo = authProvider.playerName != null && 
                            authProvider.playerName!.isNotEmpty;
      
      debugPrint('🔍 Has player info: $hasPlayerInfo');
      
      if (!hasPlayerInfo) {
        debugPrint('➡️ Navegando a WelcomeScreen (/welcome)');
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/welcome');
        }
        return;
      }
      
      // Verificar tutorial
      debugPrint('🔍 Verificando si debe mostrar tutorial...');
      final shouldShowTutorial = await TutorialService.shouldShowTutorial();
      debugPrint('🔍 Should show tutorial: $shouldShowTutorial');
      
      if (!mounted) return;
      
      // Reprogramar recordatorio diario al arrancar.
      // En Android 13+ es necesario solicitar POST_NOTIFICATIONS la primera vez:
      // si el usuario tiene la preferencia activada pero el sistema todavía
      // no concedió el permiso, lo pedimos aquí. Sin esto, las notificaciones
      // quedan agendadas pero el sistema las descarta silenciosamente.
      unawaited(() async {
        final enabledInPrefs = await NotificationService.isEnabled();
        if (enabledInPrefs) {
          final granted = await NotificationService.areSystemNotificationsEnabled();
          if (!granted) {
            await NotificationService.requestPermissions();
          }
          await NotificationService.scheduleDailyReminder();
        }
      }());

      if (shouldShowTutorial) {
        debugPrint('➡️ Navegando a TutorialScreen (/tutorial)');
        Navigator.pushReplacementNamed(context, '/tutorial');
      } else if (NotificationService.pendingNavigation == 'daily_challenge') {
        // Usuario abrió la app desde la notificación del reto diario
        NotificationService.pendingNavigation = null;
        debugPrint('➡️ Deep-link notificación — Navegando a MainScreen índice 1');
        Navigator.pushReplacementNamed(
          context,
          '/home',
          arguments: {'initialIndex': 1},
        );
        // Resolver enlaces de Duelo encolados durante el arranque.
        DeepLinkService.markReady();
      } else {
        debugPrint('➡️ Navegando a HomeScreen (/home)');
        Navigator.pushReplacementNamed(context, '/home');
        // Resolver enlaces de Duelo encolados durante el arranque.
        DeepLinkService.markReady();
      }
      
    } catch (e, stackTrace) {
      debugPrint('❌ ERROR en _initializeApp: $e');
      debugPrint('Stack trace: $stackTrace');
      
      if (mounted) {
        debugPrint('➡️ Error - Navegando a WelcomeScreen como fallback');
        Navigator.pushReplacementNamed(context, '/welcome');
      }
    }
  }

  Future<void> _showExitDialog() async {
    debugPrint('🔍 Mostrando diálogo de salida...');
    final localizations = AppLocalizations.of(context);
    
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              const Icon(Icons.info_outline, color: AppColors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  localizations.consentRequired,
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                localizations.consentRequiredDesc,
                style: const TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 12),
              Text(
                localizations.essentialDataOnly,
                style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                debugPrint('❌ Usuario eligió Salir');
                Navigator.of(context).pop();
              },
              child: Text(localizations.exit),
            ),
            ElevatedButton(
              onPressed: () {
                debugPrint('🔄 Usuario eligió Revisar de nuevo');
                Navigator.of(context).pop();
                if (mounted) {
                  _initializeApp();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: Text(localizations.reviewAgain),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Obtener traducciones solo si ya están cargadas
    String statusText = _statusText;
    if (_statusText.isEmpty) {
      try {
        final localizations = AppLocalizations.of(context);
        statusText = localizations.loading;
      } catch (e) {
        statusText = 'Loading...';
      }
    }
    
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary,
              AppColors.secondary,
              AppColors.accent,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 2),
                
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withValues(alpha: 0.3),
                                blurRadius: 30,
                                spreadRadius: 10,
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/images/letrixa_logo.png',
                            width: 120,
                            height: 120,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.3),
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: Text(
                                    'L',
                                    style: TextStyle(
                                      fontSize: 80,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 30),
                        
                        const Text(
                          'LETRIXA',
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 4,
                            shadows: [
                              Shadow(
                                color: Colors.black26,
                                offset: Offset(0, 4),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        
                        Text(
                          statusText.isEmpty ? 'Loading...' : statusText,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white.withValues(alpha: 0.9),
                            fontWeight: FontWeight.w500,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const Spacer(flex: 2),
                
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    children: [
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withValues(alpha: 0.8),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 50),
              ],
            ),
          ),
        ),
      ),
    );
  }
}