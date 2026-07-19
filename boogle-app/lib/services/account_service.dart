// services/account_service.dart
//
// Borrado de cuenta y datos (RGPD art. 17 + requisito de Google Play). Llama a
// la Edge Function `delete-account`, que elimina en servidor el perfil y todos
// los datos asociados (partidas, ELO, amistades, ligas, premium…) y, si la
// cuenta era premium, también la identidad de auth.users.
//
// Tras el borrado en servidor se limpia TODO el estado local para que la app
// vuelva a un estado de primera instalación.

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'player_registration_service.dart';

enum DeleteAccountResult { success, notAuthorized, networkError, unknownError }

class AccountService {
  static final _supabase = Supabase.instance.client;

  /// Borra la cuenta del jugador en servidor y limpia el estado local.
  ///
  /// Devuelve [DeleteAccountResult.success] sólo si el servidor confirmó el
  /// borrado; en ese caso el almacenamiento local ya ha sido vaciado.
  static Future<DeleteAccountResult> deleteAccount() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final playerId = prefs.getString('player_id') ?? '';
      final deviceId = await PlayerRegistrationService.getDeviceId();

      if (playerId.isEmpty || deviceId.isEmpty) {
        // Sin identidad registrada en servidor: no hay nada que borrar allí,
        // pero limpiamos lo local igualmente para satisfacer la petición.
        await _wipeLocal();
        return DeleteAccountResult.success;
      }

      final response = await _supabase.functions.invoke(
        'delete-account',
        body: {
          'player_id': playerId,
          'device_id': deviceId,
        },
      );

      final data = response.data as Map?;
      final ok = data?['ok'] == true;

      if (response.status == 200 && ok) {
        await _wipeLocal();
        return DeleteAccountResult.success;
      }

      if (response.status == 403) {
        return DeleteAccountResult.notAuthorized;
      }

      debugPrint(
        'AccountService.deleteAccount fallo: status=${response.status} '
        'error=${data?['error']}',
      );
      return DeleteAccountResult.unknownError;
    } catch (e) {
      debugPrint('AccountService.deleteAccount excepción: $e');
      return DeleteAccountResult.networkError;
    }
  }

  /// Vacía por completo el almacenamiento local (identidad, estadísticas,
  /// logros, consentimiento, caché de diccionarios…). Deja la app como recién
  /// instalada; en el siguiente arranque se rehará el onboarding.
  static Future<void> _wipeLocal() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    // Cerrar la sesión de Supabase Auth por si era una cuenta premium vinculada.
    try {
      await _supabase.auth.signOut();
    } catch (_) {
      // Sin sesión activa: ignorar.
    }
  }
}
