import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:android_id/android_id.dart';
import 'package:uuid/uuid.dart';

/// Estado del proceso de registro
enum RegistrationStatus {
  idle,
  validating,    // comprobando formato local
  checking,      // comprobando en base de datos
  available,     // nombre disponible ✓
  registering,   // insertando en DB
  done,          // registro completado
  error,
}

/// Resultado del registro
class RegistrationResult {
  final String playerId;
  final String displayName;
  final bool alreadyExisted;

  const RegistrationResult({
    required this.playerId,
    required this.displayName,
    required this.alreadyExisted,
  });
}

class PlayerRegistrationService {
  static const _keyPlayerId = 'player_id';
  static const _keyDisplayName = 'player_display_name';
  static const _keyDeviceId = 'player_device_id';
  static const _keyLastActivityDate = 'last_activity_date';

  static final _supabase = Supabase.instance.client;

  // -------------------------------------------------------------------------
  // Validación local del nombre base (sin sufijo)
  // Reglas: 4-8 chars, empieza por letra, solo a-z A-Z 0-9
  // Devuelve una CLAVE de localización (no el texto) o null si es válido. La UI
  // la resuelve con AppLocalizations.translate() para respetar el idioma.
  // -------------------------------------------------------------------------
  static String? validateBaseName(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null; // vacío, no error aún

    if (trimmed.length < 4) return 'nameMin4Chars';
    if (trimmed.length > 8) return 'nameMax8Chars';
    if (!RegExp(r'^[a-zA-Z]').hasMatch(trimmed)) {
      return 'nameMustStartLetter';
    }
    if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9]*$').hasMatch(trimmed)) {
      return 'editNameOnlyAlnum';
    }
    return null; // válido
  }

  static bool isBaseNameValid(String input) {
    return validateBaseName(input) == null && input.trim().length >= 4;
  }

  // -------------------------------------------------------------------------
  // Obtener device ID persistente y único por dispositivo.
  //
  // En Android se prefiere Settings.Secure.ANDROID_ID, que persiste entre
  // reinstalaciones de la misma app firmada por la misma clave (clave
  // requerida para que el servidor pueda detectar reinstalaciones y borrar
  // el registro anterior del jugador free).
  // En iOS se usa identifierForVendor.
  // Como último recurso, UUID v4 generado y persistido localmente.
  // -------------------------------------------------------------------------
  static Future<String> getDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_keyDeviceId);

    // Si ya hay un ID estable de plataforma guardado, reutilizarlo.
    if (stored != null && stored.isNotEmpty && _isStableDeviceId(stored)) {
      return stored;
    }

    String? deviceId;
    try {
      if (Platform.isAndroid) {
        // ANDROID_ID: 16 chars hex, persiste entre reinstalaciones de la
        // misma app firmada con la misma clave en el mismo usuario+device.
        final androidId = await const AndroidId().getId();
        if (androidId != null && androidId.isNotEmpty) {
          deviceId = 'aid_$androidId';
        }
      } else if (Platform.isIOS) {
        final ios = await DeviceInfoPlugin().iosInfo;
        final ifv = ios.identifierForVendor;
        if (ifv != null && ifv.isNotEmpty) {
          deviceId = 'ifv_$ifv';
        }
      }
    } catch (e) {
      debugPrint('getDeviceId: fallo obteniendo ID de plataforma: $e');
    }

    // Fallback: UUID local (no sobrevive a desinstalación, pero es válido).
    deviceId ??= Platform.isIOS ? 'ios_${const Uuid().v4()}'
        : Platform.isAndroid ? 'and_${const Uuid().v4()}'
        : 'dev_${const Uuid().v4()}';

    if (stored != null && stored != deviceId) {
      debugPrint('🔄 device_id actualizado: $stored → $deviceId');
    }
    await prefs.setString(_keyDeviceId, deviceId);
    return deviceId;
  }

  /// Un device_id se considera estable si tiene un prefijo conocido
  /// (`aid_`, `ifv_`, `and_`, `ios_`, `dev_`) o si es un UUID puro
  /// (compatibilidad con identifierForVendor antiguo guardado sin prefijo).
  /// Los Build.ID de Android (ej: "UP1A.231005.007") NO son estables.
  static bool _isStableDeviceId(String id) {
    if (id.startsWith('aid_') ||
        id.startsWith('ifv_') ||
        id.startsWith('and_') ||
        id.startsWith('ios_') ||
        id.startsWith('dev_')) {
      return true;
    }
    if (RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-').hasMatch(id)) {
      return true;
    }
    return false;
  }

  // -------------------------------------------------------------------------
  // Comprobar disponibilidad del display_name completo (con sufijo)
  // Llama a la Edge Function check-username
  // -------------------------------------------------------------------------
  static Future<bool> checkDisplayNameAvailable(String displayName) async {
    try {
      final response = await _supabase.functions.invoke(
        'check-username',
        body: {'display_name': displayName.toUpperCase()},
      );

      if (response.status != 200) return false;
      final data = response.data as Map<String, dynamic>;
      return data['available'] == true;
    } catch (e) {
      debugPrint('check-username error: $e');
      return false;
    }
  }

  // -------------------------------------------------------------------------
  // Registro completo: llama a register-free-player
  // Retorna null si hay error, RegistrationResult si éxito
  // -------------------------------------------------------------------------
  static Future<RegistrationResult?> registerFreePlayer({
    required String baseName,
    required String language,
    bool forceNew = false,
  }) async {
    try {
      final deviceId = await getDeviceId();

      final prefsForAvatar = await SharedPreferences.getInstance();
      final avatar = prefsForAvatar.getString('player_avatar');

      final response = await _supabase.functions.invoke(
        'register-free-player',
        body: {
          'base_name': baseName.trim(),
          'device_id': deviceId,
          'language': language,
          if (forceNew) 'force_new': true,
          if (avatar != null && avatar.isNotEmpty) 'avatar': avatar,
        },
      );

      if (response.status != 200) {
        debugPrint('register-free-player error status: ${response.status}');
        return null;
      }

      final data = response.data as Map<String, dynamic>;
      if (data['error'] != null) {
        debugPrint('register-free-player error: ${data['error']}');
        return null;
      }

      final result = RegistrationResult(
        playerId: data['player_id'] as String,
        displayName: data['display_name'] as String,
        alreadyExisted: data['already_existed'] == true,
      );

      // Persistir localmente
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyPlayerId, result.playerId);
      await prefs.setString(_keyDisplayName, result.displayName);
      // Mantener compatibilidad: guardar también como player_name
      await prefs.setString('player_name', result.displayName);

      return result;
    } catch (e) {
      debugPrint('registerFreePlayer error: $e');
      return null;
    }
  }

  // -------------------------------------------------------------------------
  // Verificar que el player_id local existe en Supabase.
  // Si no existe, re-registrar usando device_id (sin force_new → recupera
  // el registro existente por device_id, o crea uno nuevo).
  // Retorna true si se corrigió el player_id.
  // -------------------------------------------------------------------------
  static Future<bool> verifyOrRecoverPlayer() async {
    final prefs = await SharedPreferences.getInstance();
    final localId = prefs.getString(_keyPlayerId);
    if (localId == null || localId.isEmpty) return false;

    try {
      // Verificar si el player_id existe en la DB
      final response = await _supabase.functions.invoke(
        'get-rankings',
        method: HttpMethod.get,
        queryParameters: {
          'type': 'league',
          'player_id': localId,
          'lang': prefs.getString('player_language') ?? 'es',
          'limit': '1',
        },
      );

      // Si responde 200, el player existe → todo OK
      if (response.status == 200) return false;
    } on FunctionException catch (e) {
      if (e.status != 404) return false; // Error no relacionado
    } catch (_) {
      return false; // Error de red, no actuar
    }

    // player_id local no existe en la DB → re-registrar
    debugPrint('⚠️ player_id=$localId no existe en DB — re-registrando jugador');

    final localDisplayName = prefs.getString(_keyDisplayName) ??
        prefs.getString('player_name');
    if (localDisplayName == null) return false;

    // Extraer baseName del display_name (quitar sufijo "-XXX")
    final dashIdx = localDisplayName.lastIndexOf('-');
    final baseName = dashIdx > 0 ? localDisplayName.substring(0, dashIdx) : localDisplayName;

    // Asegurar que el device_id sea único antes de re-registrar
    // (esto regenera el device_id si era un Build.ID compartido)
    await getDeviceId();

    // Crear nuevo jugador con el device_id único de este dispositivo
    final result = await registerFreePlayer(
      baseName: baseName,
      language: prefs.getString('player_language') ?? 'es',
      forceNew: false,
    );

    if (result != null && result.playerId != localId) {
      debugPrint('✅ player_id corregido: $localId → ${result.playerId} (${result.displayName})');
      return true;
    }

    return false;
  }

  // -------------------------------------------------------------------------
  // Cargar datos guardados del jugador free
  // -------------------------------------------------------------------------
  static Future<Map<String, String?>> loadLocalPlayerData() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'player_id': prefs.getString(_keyPlayerId),
      'display_name': prefs.getString(_keyDisplayName) ??
          prefs.getString('player_name'), // compatibilidad
      'device_id': prefs.getString(_keyDeviceId),
    };
  }

  // -------------------------------------------------------------------------
  // Validar que los datos locales pertenecen a este dispositivo.
  // Detecta Android Auto Backup que restaura SharedPreferences de otro móvil.
  //
  // Lógica: si hay un player_id guardado pero NO hay device_id (fue limpiado
  // o nunca se generó en este dispositivo), los datos son de un backup externo.
  // Con el nuevo formato de device_id (and_<uuid>), el ID se genera localmente
  // y nunca se restaura por backup (es único por instalación).
  // -------------------------------------------------------------------------
  static Future<void> validateLocalDataBelongsToDevice() async {
    final prefs = await SharedPreferences.getInstance();
    final storedPlayerId = prefs.getString(_keyPlayerId);

    // Si no hay player guardado, no hay nada que validar
    if (storedPlayerId == null || storedPlayerId.isEmpty) return;

    final storedDeviceId = prefs.getString(_keyDeviceId);

    // Si hay device_id con nuestro formato (and_/ios_/dev_), este dispositivo
    // es el que lo generó → datos locales son correctos.
    if (storedDeviceId != null && _isStableDeviceId(storedDeviceId)) return;

    // Si hay device_id con formato antiguo (Build.ID) pero también hay player_id,
    // no limpiar — el flujo de verifyOrRecoverPlayer() se encargará de corregir.
    if (storedDeviceId != null && storedDeviceId.isNotEmpty) return;

    // Si NO hay device_id pero SÍ hay player_id → datos de Auto Backup
    debugPrint('⚠️ validateLocalDataBelongsToDevice: datos sin device_id — posible backup externo');
    await _clearLocalPlayerData();
  }

  static Future<void> _clearLocalPlayerData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyPlayerId);
    await prefs.remove(_keyDisplayName);
    await prefs.remove('player_name');
    await prefs.remove('player_language');
    await prefs.remove('player_avatar');
    await prefs.remove('pending_score_today');
    await prefs.remove('pending_score_date');
    debugPrint('🗑️ Datos locales del jugador eliminados (dispositivo diferente)');
  }

  // -------------------------------------------------------------------------
  // Notificar actividad diaria al servidor
  // Envía puntuación acumulada del día anterior y actualiza last_played_at
  // Se debe llamar una vez al día al abrir la app (primera sesión del día)
  // -------------------------------------------------------------------------
  static Future<void> reportDailyActivity({
    required String playerId,
    int scoreDelta = 0,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final today = DateTime.now().toIso8601String().substring(0, 10); // "2026-03-29"
      final lastDate = prefs.getString(_keyLastActivityDate);

      // Solo enviar una vez por día
      if (lastDate == today) return;

      final deviceId = await getDeviceId();

      await _supabase.functions.invoke(
        'update-player-activity',
        body: {
          'player_id': playerId,
          'device_id': deviceId,
          'score_delta': scoreDelta,
        },
      );

      await prefs.setString(_keyLastActivityDate, today);
    } catch (e) {
      debugPrint('reportDailyActivity error: $e');
      // No crítico — no interrumpir la sesión del usuario
    }
  }

  // Latido de presencia: throttled a este intervalo en el cliente para no
  // martillear la Edge Function. Basta con estar por debajo de la ventana de
  // "en línea" (5 min) para que el estado del amigo se mantenga fresco.
  static const _presenceThrottle = Duration(minutes: 2);
  static DateTime? _lastPresenceTouch;

  // -------------------------------------------------------------------------
  // Marcar presencia ("en línea"): actualiza last_played_at y, de paso, el
  // avatar en el perfil público. A diferencia de reportDailyActivity NO tiene
  // guarda de una-vez-al-día: se puede llamar al abrir la app y al volver del
  // background. El throttle de 2 min evita el abuso.
  // -------------------------------------------------------------------------
  static Future<void> touchPresence({bool force = false}) async {
    try {
      final now = DateTime.now();
      if (!force &&
          _lastPresenceTouch != null &&
          now.difference(_lastPresenceTouch!) < _presenceThrottle) {
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      final playerId = prefs.getString(_keyPlayerId);
      if (playerId == null || playerId.isEmpty) return; // aún sin registrar

      _lastPresenceTouch = now;

      final deviceId = await getDeviceId();
      final avatar = prefs.getString('player_avatar');

      await _supabase.functions.invoke(
        'update-player-activity',
        body: {
          'player_id': playerId,
          'device_id': deviceId,
          'score_delta': 0,
          if (avatar != null && avatar.isNotEmpty) 'avatar': avatar,
        },
      );
    } catch (e) {
      debugPrint('touchPresence error: $e');
      // No crítico: la presencia es best-effort.
    }
  }
}
