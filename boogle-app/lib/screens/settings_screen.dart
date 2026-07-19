import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/audio_service.dart';
import '../services/notification_service.dart';
import '../services/rate_service.dart';
import '../utils/constants.dart';
import '../utils/app_localizations.dart';
import 'about_screen.dart';  // 🆕 NUEVO
import '../services/upgrade_service.dart';
import '../services/account_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Audio settings
  bool _masterVolume = true;
  bool _tapSound = true;
  bool _successSound = true;
  bool _errorSound = true;
  bool _celebrationSound = true;
  bool _countdownSound = true;

  // Notification settings
  bool _notificationsEnabled = true;
  int _notificationHour = 9;
  int _notificationMinute = 0;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    // Cargar configuración de audio
    final audioSettings = await AudioService.getSettings();
    
    // Cargar configuración de notificaciones
    final notificationsEnabled = await NotificationService.isEnabled();
    final time = await NotificationService.getPreferredTime();
    
    setState(() {
      _masterVolume = audioSettings['master'] ?? true;
      _tapSound = audioSettings['tap'] ?? true;
      _successSound = audioSettings['success'] ?? true;
      _errorSound = audioSettings['error'] ?? true;
      _celebrationSound = audioSettings['celebration'] ?? true;
      _countdownSound = audioSettings['countdown'] ?? true;
      
      _notificationsEnabled = notificationsEnabled;
      _notificationHour = time['hour']!;
      _notificationMinute = time['minute']!;
    });
  }

  Future<void> _selectNotificationTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _notificationHour, minute: _notificationMinute),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null) {
      setState(() {
        _notificationHour = picked.hour;
        _notificationMinute = picked.minute;
      });
      await NotificationService.setPreferredTime(picked.hour, picked.minute);
      
      if (mounted) {
        final time =
            '${_notificationHour.toString().padLeft(2, '0')}:${_notificationMinute.toString().padLeft(2, '0')}';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).translate('reminderSetAt').replaceAll('{time}', time),
            ),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardGradientColors = isDark
        ? [AppColors.darkSurface, AppColors.darkSurfaceElevated]
        : [Colors.white.withValues(alpha: 0.98), Colors.white.withValues(alpha: 0.92)];
    final headerColor = isDark ? AppColors.darkTextPrimary : const Color(0xFF2D3748);
    final subHeaderColor = isDark ? AppColors.darkTextSecondary : Colors.grey;
    final cardShadowAlpha = isDark ? 0.4 : 0.15;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          l10n.translate('settings'),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradientFor(context),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // PREMIUM
                FutureBuilder<bool>(
                  future: UpgradeService.isPremium(),
                  builder: (context, snapshot) {
                    if (snapshot.data == true) {
                      // Premium: badge + opción de vincular cuenta para guardar
                      // los datos en la nube (copia para reinstalar/otro móvil).
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.amber.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                    color: Colors.amber.withValues(alpha: 0.4)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.stars_rounded,
                                      color: Colors.amber, size: 18),
                                  const SizedBox(width: 8),
                                  Text(
                                    l10n.translate('premActiveBadge'),
                                    style: const TextStyle(
                                        color: Colors.amber,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: () =>
                                  Navigator.pushNamed(context, '/upgrade'),
                              icon: const Icon(Icons.cloud_sync_rounded,
                                  size: 18),
                              label: Text(l10n.translate('linkAccountSave')),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.amber,
                                side: BorderSide(
                                    color: Colors.amber.withValues(alpha: 0.5)),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          // Comprar premium = pantalla de Google Play Billing.
                          onPressed: () =>
                              Navigator.pushNamed(context, '/premium'),
                          icon: const Icon(Icons.stars_rounded),
                          label: Text(l10n.translate('activatePremiumPrice')),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber.shade700,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    );
                  },
                ),

                // SONIDOS
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: cardGradientColors),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: cardShadowAlpha),
                        blurRadius: 25,
                        offset: const Offset(0, 12),
                        spreadRadius: -5,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.blue.shade400,
                                  Colors.cyan.shade500,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blue.withValues(alpha: 0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.volume_up_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            l10n.translate('sounds'),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: headerColor,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      _buildAudioToggle(
                        l10n.translate('masterVolume'),
                        Icons.volume_up,
                        _masterVolume,
                        (value) async {
                          setState(() => _masterVolume = value);
                          await AudioService.setMasterVolume(value);
                        },
                        AppColors.primary,
                      ),
                      const SizedBox(height: 12),
                      _buildAudioToggle(
                        l10n.translate('tapSound'),
                        Icons.touch_app,
                        _tapSound,
                        (value) async {
                          setState(() => _tapSound = value);
                          await AudioService.setTapSound(value);
                        },
                        Colors.blue.shade400,
                      ),
                      const SizedBox(height: 12),
                      _buildAudioToggle(
                        l10n.translate('successSound'),
                        Icons.check_circle,
                        _successSound,
                        (value) async {
                          setState(() => _successSound = value);
                          await AudioService.setSuccessSound(value);
                        },
                        Colors.green.shade500,
                      ),
                      const SizedBox(height: 12),
                      _buildAudioToggle(
                        l10n.translate('errorSound'),
                        Icons.error,
                        _errorSound,
                        (value) async {
                          setState(() => _errorSound = value);
                          await AudioService.setErrorSound(value);
                        },
                        Colors.red.shade500,
                      ),
                      const SizedBox(height: 12),
                      _buildAudioToggle(
                        l10n.translate('celebrationMusic'),
                        Icons.celebration,
                        _celebrationSound,
                        (value) async {
                          setState(() => _celebrationSound = value);
                          await AudioService.setCelebrationSound(value);
                        },
                        Colors.amber.shade600,
                      ),
                      const SizedBox(height: 12),
                      _buildAudioToggle(
                        l10n.translate('countdownSound'),
                        Icons.timer,
                        _countdownSound,
                        (value) async {
                          setState(() => _countdownSound = value);
                          await AudioService.setCountdownSound(value);
                          if (value) await AudioService.playCountdown();
                        },
                        Colors.orange.shade700,
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),

                // APARIENCIA (selector de tema)
                _buildThemeSection(),

                const SizedBox(height: 24),

                // NOTIFICACIONES
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: cardGradientColors),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: cardShadowAlpha),
                        blurRadius: 25,
                        offset: const Offset(0, 12),
                        spreadRadius: -5,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.purple.shade400,
                                  Colors.deepPurple.shade600,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.purple.withValues(alpha: 0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.notifications_active_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.translate('notifications'),
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: headerColor,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  l10n.translate('dailyReminders'),
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: subHeaderColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      
                      _buildNotificationToggle(
                        l10n.translate('dailyReminder'),
                        Icons.calendar_today,
                        _notificationsEnabled,
                        (value) async {
                          final messenger = ScaffoldMessenger.of(context);
                          // Solicitar permisos antes de habilitar
                          if (value) {
                            final granted = await NotificationService.requestPermissions();
                            if (!granted) {
                              return;
                            }
                          }
                          setState(() => _notificationsEnabled = value);
                          await NotificationService.setEnabled(value);

                          if (mounted) {
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  value
                                      ? l10n.translate('notificationsEnabled')
                                      : l10n.translate('notificationsDisabled'),
                                ),
                                backgroundColor: value ? AppColors.success : AppColors.error,
                              ),
                            );
                          }
                        },
                        Colors.purple.shade400,
                      ),
                      
                      if (_notificationsEnabled) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.purple.withValues(alpha: 0.18)
                                : Colors.purple.shade50,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isDark ? Colors.purple.shade400 : Colors.purple.shade200,
                              width: 1.5,
                            ),
                          ),
                          child: InkWell(
                            onTap: _selectNotificationTime,
                            borderRadius: BorderRadius.circular(12),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? Colors.purple.withValues(alpha: 0.3)
                                        : Colors.purple.shade100,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.access_time,
                                    color: isDark ? Colors.purple.shade200 : Colors.purple.shade700,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.translate('reminderTime'),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: headerColor,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        l10n.translate('tapToChange'),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isDark
                                              ? AppColors.darkTextSecondary
                                              : Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.purple.shade400,
                                        Colors.purple.shade600,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.purple.withValues(alpha: 0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    '${_notificationHour.toString().padLeft(2, '0')}:${_notificationMinute.toString().padLeft(2, '0')}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final messenger = ScaffoldMessenger.of(context);
                              final granted =
                                  await NotificationService.areSystemNotificationsEnabled();
                              if (!granted) {
                                final ok = await NotificationService.requestPermissions();
                                if (!ok && mounted) {
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        l10n.translate('notifPermissionDenied'),
                                      ),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                  return;
                                }
                              }
                              await NotificationService.showTestNotification();
                              if (mounted) {
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.translate('testNotificationSent')),
                                    backgroundColor: AppColors.success,
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.notifications_active),
                            label: Text(l10n.translate('testNotification')),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.purple.shade400,
                              side: BorderSide(color: Colors.purple.shade400, width: 1.5),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // 🆕 ACERCA DE - NUEVO
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: cardGradientColors),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: cardShadowAlpha),
                        blurRadius: 25,
                        offset: const Offset(0, 12),
                        spreadRadius: -5,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.orange.shade400,
                                  Colors.deepOrange.shade600,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.orange.withValues(alpha: 0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.info_outline_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            l10n.translate('information'),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: headerColor,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      _buildInfoLink(
                        l10n.translate('aboutLetrixa'),
                        Icons.apps_rounded,
                        l10n.translate('versionLegalInfo'),
                        Colors.orange.shade400,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AboutScreen(),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 12),

                      _buildInfoLink(
                        l10n.translate('rateApp'),
                        Icons.star_rounded,
                        l10n.translate('rateAppDesc'),
                        const Color(0xFFFFC107),
                        _rateApp,
                      ),

                      const SizedBox(height: 12),

                      // Borrado de cuenta (RGPD + política obligatoria de Google
                      // Play): elimina en servidor el perfil y TODOS los datos.
                      _buildInfoLink(
                        l10n.translate('deleteAccount'),
                        Icons.delete_forever_rounded,
                        l10n.translate('deleteAccountDesc'),
                        AppColors.error,
                        _confirmDeleteAccount,
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// El diálogo nativo de Play puede no llegar a mostrarse (cuota de Google) y
  /// la API no lo dice. Si no está disponible caemos a la ficha de la tienda, y
  /// solo en ese caso avisamos al usuario de que se abre Play Store.
  Future<void> _rateApp() async {
    final l10n = AppLocalizations.of(context);
    final shown = await RateService.requestReview();
    if (!shown && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.translate('rateAppOpeningStore'))),
      );
    }
  }

  /// Confirma y ejecuta el borrado de cuenta. Doble confirmación por ser
  /// irreversible. Al terminar, reinicia la app al arranque (onboarding).
  Future<void> _confirmDeleteAccount() async {
    final l10n = AppLocalizations.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.translate('deleteAccountTitle')),
        content: Text(l10n.translate('deleteAccountWarning')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.translate('cancel')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.translate('deleteAccountConfirm')),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    // Indicador de progreso bloqueante mientras borra en servidor.
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    final result = await AccountService.deleteAccount();

    if (!mounted) return;
    Navigator.of(context).pop(); // cerrar el spinner

    if (result == DeleteAccountResult.success) {
      // Estado local ya vaciado: reiniciar al splash (rehará el onboarding).
      Navigator.of(context).pushNamedAndRemoveUntil('/', (r) => false);
      return;
    }

    final msg = result == DeleteAccountResult.notAuthorized
        ? l10n.translate('deleteAccountNotAuthorized')
        : l10n.translate('deleteAccountError');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Widget _buildThemeSection() {
    final l10n = AppLocalizations.of(context);
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;
    final headerColor = isDark
        ? AppColors.darkTextPrimary
        : const Color(0xFF2D3748);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardBg.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 25,
            offset: const Offset(0, 12),
            spreadRadius: -5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.indigo.shade400,
                      AppColors.accent,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.palette_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.translate('appearance'),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: headerColor,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.translate('themeModeDesc'),
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildThemeOption(
            mode: ThemeMode.light,
            current: themeProvider.mode,
            icon: Icons.light_mode_rounded,
            label: l10n.translate('themeLight'),
            color: Colors.amber.shade600,
            onTap: () => themeProvider.setMode(ThemeMode.light),
          ),
          const SizedBox(height: 10),
          _buildThemeOption(
            mode: ThemeMode.dark,
            current: themeProvider.mode,
            icon: Icons.dark_mode_rounded,
            label: l10n.translate('themeDark'),
            color: Colors.indigo.shade400,
            onTap: () => themeProvider.setMode(ThemeMode.dark),
          ),
          const SizedBox(height: 10),
          _buildThemeOption(
            mode: ThemeMode.system,
            current: themeProvider.mode,
            icon: Icons.brightness_auto_rounded,
            label: l10n.translate('themeSystem'),
            color: AppColors.primary,
            onTap: () => themeProvider.setMode(ThemeMode.system),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeOption({
    required ThemeMode mode,
    required ThemeMode current,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    final selected = mode == current;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark
        ? AppColors.darkTextPrimary
        : const Color(0xFF2D3748);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.15)
              : color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? color
                : color.withValues(alpha: 0.2),
            width: selected ? 2 : 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: labelColor,
                ),
              ),
            ),
            if (selected)
              Icon(Icons.check_circle_rounded, color: color, size: 22)
            else
              Icon(Icons.radio_button_unchecked_rounded,
                  color: color.withValues(alpha: 0.4), size: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildAudioToggle(
    String label,
    IconData icon,
    bool value,
    Function(bool) onChanged,
    Color color,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark ? AppColors.darkTextPrimary : const Color(0xFF2D3748);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.18 : 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: isDark ? 0.35 : 0.2),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.28 : 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: labelColor,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: color,
            activeTrackColor: color.withValues(alpha: 0.5),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationToggle(
    String label,
    IconData icon,
    bool value,
    Function(bool) onChanged,
    Color color,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark ? AppColors.darkTextPrimary : const Color(0xFF2D3748);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.18 : 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: isDark ? 0.35 : 0.2),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.28 : 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: labelColor,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: color,
            activeTrackColor: color.withValues(alpha: 0.5),
          ),
        ],
      ),
    );
  }

  // 🆕 NUEVO: Widget para el enlace a "Acerca de"
  Widget _buildInfoLink(
    String label,
    IconData icon,
    String subtitle,
    Color color,
    VoidCallback onTap,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark ? AppColors.darkTextPrimary : const Color(0xFF2D3748);
    final subtitleColor = isDark ? AppColors.darkTextSecondary : Colors.grey.shade600;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.18 : 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withValues(alpha: isDark ? 0.35 : 0.2),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: isDark ? 0.28 : 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: labelColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: subtitleColor,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: color,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}