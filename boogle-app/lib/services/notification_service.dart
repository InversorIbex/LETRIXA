// services/notification_service.dart
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'daily_challenge_service.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static bool _isInitialized = false;

  /// Payload recibido al tocar una notificación (para deep-link en SplashScreen)
  static String? pendingNavigation;

  static const int _dailyReminderId = 1;
  static const String _channelId = 'daily_reminder';
  static const String _channelName = 'Reto Diario';
  static const String _channelDesc = 'Recordatorio diario para el reto de palabras';

  // ── Inicialización ─────────────────────────────────────────────────────────

  static Future<void> initialize() async {
    if (_isInitialized) return;

    // Configurar timezone
    tz.initializeTimeZones();
    try {
      final timezoneName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezoneName));
    } catch (e) {
      debugPrint('⚠️ No se pudo obtener el timezone local: $e');
    }

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onTap,
    );

    _isInitialized = true;
    debugPrint('✅ NotificationService inicializado');
  }

  static void _onTap(NotificationResponse response) {
    if (response.payload == 'daily_challenge') {
      pendingNavigation = 'daily_challenge';
      debugPrint('📲 Notificación tocada — navegación pendiente: daily_challenge');
    }
  }

  // ── Permisos ───────────────────────────────────────────────────────────────

  /// Solicita permisos de notificación. Devuelve true si concedidos.
  static Future<bool> requestPermissions() async {
    if (!_isInitialized) await initialize();
    final androidPlugin =
        _notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    final granted = await androidPlugin?.requestNotificationsPermission();
    return granted ?? false;
  }

  /// Comprueba si el usuario ya concedió el permiso de notificaciones.
  /// En Android <13 siempre es true.
  static Future<bool> areSystemNotificationsEnabled() async {
    if (!_isInitialized) await initialize();
    final androidPlugin =
        _notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    final enabled = await androidPlugin?.areNotificationsEnabled();
    return enabled ?? false;
  }

  // ── Preferencias ──────────────────────────────────────────────────────────

  static Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('notifications_enabled') ?? true;
  }

  static Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', enabled);
    if (enabled) {
      await scheduleDailyReminder();
    } else {
      await cancelDailyReminder();
    }
  }

  static Future<Map<String, int>> getPreferredTime() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'hour': prefs.getInt('notification_hour') ?? 9,
      'minute': prefs.getInt('notification_minute') ?? 0,
    };
  }

  static Future<void> setPreferredTime(int hour, int minute) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('notification_hour', hour);
    await prefs.setInt('notification_minute', minute);
    await scheduleDailyReminder();
  }

  // ── Programación ──────────────────────────────────────────────────────────

  /// Programa el recordatorio diario.
  /// Si el reto de hoy ya está completado, programa para mañana.
  static Future<void> scheduleDailyReminder() async {
    if (!_isInitialized) await initialize();
    if (!await isEnabled()) return;

    await cancelDailyReminder();

    final time = await getPreferredTime();
    final hour = time['hour']!;
    final minute = time['minute']!;

    // Verificar si el reto de hoy ya está completado
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString('player_language') ?? 'es';
    final todayDone = await DailyChallengeService.isCompletedToday(languageCode);

    final now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // Si la hora ya pasó hoy, o si el reto está completado, programar para mañana
    if (scheduled.isBefore(now) || todayDone) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      playSound: true,
      enableVibration: true,
    );

    await _notifications.zonedSchedule(
      _dailyReminderId,
      '🎯 ¡Nuevo Reto Diario disponible!',
      'Pon a prueba tu vocabulario hoy. ¿Puedes encontrar la palabra?',
      scheduled,
      const NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: 'daily_challenge',
    );

    debugPrint('🔔 Recordatorio programado para ${scheduled.toIso8601String()}');
  }

  /// Cancela el recordatorio diario programado.
  static Future<void> cancelDailyReminder() async {
    await _notifications.cancel(_dailyReminderId);
  }

  /// Reprograma la notificación para mañana (llamar al completar el reto).
  static Future<void> rescheduleForTomorrow() async {
    if (!_isInitialized) await initialize();
    if (!await isEnabled()) return;

    await cancelDailyReminder();

    final time = await getPreferredTime();
    final hour = time['hour']!;
    final minute = time['minute']!;

    final now = tz.TZDateTime.now(tz.local);
    final tomorrow = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day + 1,
      hour,
      minute,
    );

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      playSound: true,
      enableVibration: true,
    );

    await _notifications.zonedSchedule(
      _dailyReminderId,
      '🎯 ¡Nuevo Reto Diario disponible!',
      'Pon a prueba tu vocabulario hoy. ¿Puedes encontrar la palabra?',
      tomorrow,
      const NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: 'daily_challenge',
    );

    debugPrint('🔔 Recordatorio reprogramado para mañana ${tomorrow.toIso8601String()}');
  }

  // ── Notificaciones inmediatas (logros, etc.) ───────────────────────────────

  static Future<void> showAchievementNotification({
    required String title,
    required String message,
    String? payload,
  }) async {
    if (!_isInitialized) await initialize();

    const androidDetails = AndroidNotificationDetails(
      'achievements',
      'Logros y Notificaciones',
      channelDescription: 'Notificaciones de logros y eventos importantes',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      playSound: true,
      enableVibration: true,
    );

    try {
      final id = DateTime.now().millisecondsSinceEpoch.remainder(100000);
      await _notifications.show(
        id,
        title,
        message,
        const NotificationDetails(android: androidDetails),
        payload: payload,
      );
    } catch (e) {
      debugPrint('❌ Error mostrando notificación: $e');
    }
  }

  /// Cancela todas las notificaciones.
  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// Lanza una notificación inmediata de prueba. Útil para verificar
  /// permisos/canal/icono desde Ajustes en producción y debug.
  static Future<void> showTestNotification() async {
    if (!_isInitialized) await initialize();
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      playSound: true,
      enableVibration: true,
    );
    await _notifications.show(
      9999,
      '🔔 Notificación de prueba',
      'Si ves esto, las notificaciones funcionan correctamente.',
      const NotificationDetails(android: androidDetails),
      payload: 'test',
    );
  }
}
