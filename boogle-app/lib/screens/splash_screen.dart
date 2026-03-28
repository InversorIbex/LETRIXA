// screens/splash_screen.dart - VERSIÓN COMPLETA CON SELECCIÓN DE IDIOMA
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/constants.dart';
import '../services/initialization_service.dart';
import '../services/tutorial_service.dart';
import '../services/gdpr_service.dart';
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
      
      if (mounted) {
        setState(() => _statusText = localizations.ready);
      }
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (!mounted) return;
      
      // Capturar AuthProvider ANTES de operaciones async
      debugPrint('🔍 Capturando AuthProvider...');
      final authProvider = context.read<AuthProvider>();
      
      // Cargar información del usuario
      debugPrint('🔍 Cargando información del jugador...');
      await authProvider.loadPlayerInfo();
      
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
      
      if (shouldShowTutorial) {
        debugPrint('➡️ Navegando a TutorialScreen (/tutorial)');
        Navigator.pushReplacementNamed(context, '/tutorial');
      } else {
        debugPrint('➡️ Navegando a HomeScreen (/home)');
        Navigator.pushReplacementNamed(context, '/home');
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