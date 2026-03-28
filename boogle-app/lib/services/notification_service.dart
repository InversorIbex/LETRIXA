import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  
  static bool _isInitialized = false;

  /// Inicializar el servicio de notificaciones
  static Future<void> initialize() async {
    if (_isInitialized) return;

    // Configuración de Android
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    
    // Configuración de iOS
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    _isInitialized = true;
  }

  /// Callback cuando se toca una notificación
  static void _onNotificationTap(NotificationResponse response) {
    debugPrint('Notificación tocada: ${response.payload}');
  }

  /// Solicitar permisos (Android 13+)
  static Future<bool> requestPermissions() async {
    if (!_isInitialized) await initialize();
    
    // Solicitar permiso de notificaciones
    final status = await Permission.notification.request();
    
    if (status.isGranted) {
      debugPrint('✅ Permiso de notificaciones concedido');
      return true;
    } else if (status.isDenied) {
      debugPrint('❌ Permiso de notificaciones denegado');
      return false;
    } else if (status.isPermanentlyDenied) {
      debugPrint('⚠️ Permiso denegado permanentemente - abre ajustes');
      // Aquí podrías abrir los ajustes del sistema
      await openAppSettings();
      return false;
    }
    
    return false;
  }

  /// Verificar si las notificaciones están habilitadas
  static Future<bool> areNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('notifications_enabled') ?? true;
  }

  /// Habilitar/deshabilitar notificaciones
  static Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', enabled);
    
    if (enabled) {
      await scheduleDailyReminder();
    } else {
      await cancelAllNotifications();
    }
  }

  /// Obtener hora preferida para notificaciones (default: 9:00)
  static Future<Map<String, int>> getPreferredTime() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'hour': prefs.getInt('notification_hour') ?? 9,
      'minute': prefs.getInt('notification_minute') ?? 0,
    };
  }

  /// Configurar hora preferida
  static Future<void> setPreferredTime(int hour, int minute) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('notification_hour', hour);
    await prefs.setInt('notification_minute', minute);
    
    await scheduleDailyReminder();
  }

  /// Programar recordatorio diario
  static Future<void> scheduleDailyReminder() async {
    final enabled = await areNotificationsEnabled();
    if (!enabled) return;

    final time = await getPreferredTime();
    
    // Por ahora solo mostrar confirmación
    await showAchievementNotification(
      title: '🔔 Recordatorio configurado',
      message: 'Recibirás notificaciones a las ${time['hour']!.toString().padLeft(2, '0')}:${time['minute']!.toString().padLeft(2, '0')}',
    );
  }

  /// Mostrar notificación inmediata (para logros y pruebas)
  static Future<void> showAchievementNotification({
    required String title,
    required String message,
    String? payload,
  }) async {
    if (!_isInitialized) await initialize();
    
    // Verificar permisos primero
    final hasPermission = await Permission.notification.isGranted;
    if (!hasPermission) {
      debugPrint('⚠️ No hay permisos de notificación');
      await requestPermissions();
      return;
    }
    
    const androidDetails = AndroidNotificationDetails(
      'achievements',
      'Logros y Notificaciones',
      channelDescription: 'Notificaciones de logros y eventos importantes',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      playSound: true,
      enableVibration: true,
      showWhen: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      final id = DateTime.now().millisecondsSinceEpoch.remainder(100000);
      debugPrint('📢 Enviando notificación ID: $id');
      
      await _notifications.show(
        id,
        title,
        message,
        details,
        payload: payload,
      );
      
      debugPrint('✅ Notificación enviada correctamente');
    } catch (e) {
      debugPrint('❌ Error mostrando notificación: $e');
    }
  }

  /// Mostrar notificación de prueba
  static Future<bool> showTestNotification() async {
    try {
      // Verificar permisos
      final hasPermission = await Permission.notification.isGranted;
      
      if (!hasPermission) {
        debugPrint('🔒 Solicitando permisos...');
        final granted = await requestPermissions();
        if (!granted) {
          return false;
        }
      }
      
      // Enviar notificación
      await showAchievementNotification(
        title: '🎯 ¡Notificación de prueba!',
        message: 'Las notificaciones están funcionando correctamente ✅',
      );
      
      return true;
    } catch (e) {
      debugPrint('❌ Error en notificación de prueba: $e');
      return false;
    }
  }

  /// Cancelar recordatorio de inactividad
  static Future<void> cancelInactivityReminder() async {
    await _notifications.cancel(1);
  }

  /// Cancelar todas las notificaciones
  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }
}