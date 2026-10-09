// services/premium_promo.dart
// Promoción "Publicidad eliminada": quien entra en LETRIXA ANTES del 1-ene-2027
// (00:00 hora de España) es Premium gratis PARA SIEMPRE, sin compra ni
// registro. Los que lleguen después tendrán que comprarlo.
//
// Dos fuentes, cualquiera basta:
//   · Local: si la app se abre antes del corte, se guarda la marca en
//     SharedPreferences y ya no se pierde (init()).
//   · Servidor: `public_players.created_at` anterior al corte (la pone el
//     servidor, no se puede falsear). Cubre a quien ya jugaba pero abre la
//     versión nueva después del corte, o restaura su cuenta en otro móvil
//     (markIfJoinedBefore()). Las Edge Functions aplican la misma regla
//     (supabase/functions/_shared/premium.ts).
//
// No se escribe `is_premium` ni se toca account_type: esos dos siguen
// significando "compra verificada de Google Play".

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PremiumPromo {
  PremiumPromo._();

  /// Corte: 1-ene-2027 00:00 hora de España (23:00 UTC del 31-dic-2026).
  static final DateTime cutoff = DateTime.utc(2026, 12, 31, 23);

  static const String _lifetimeKey = 'promo_lifetime_premium';
  static bool _lifetime = false;

  /// ¿Sigue abierta la promoción? (anuncio, textos, cuenta atrás).
  static bool get isOpen => DateTime.now().toUtc().isBefore(cutoff);

  /// ¿Este jugador tiene Premium gratis de por vida?
  static bool get grantsPremium => isOpen || _lifetime;

  @visibleForTesting
  static void resetForTest() => _lifetime = false;

  /// Llamar en main() antes de runApp: carga la marca y, si la promo sigue
  /// abierta, la deja guardada para siempre.
  static Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _lifetime = prefs.getBool(_lifetimeKey) ?? false;
      if (isOpen && !_lifetime) {
        _lifetime = true;
        await prefs.setBool(_lifetimeKey, true);
      }
    } catch (_) {
      // Sin prefs no hay marca local; el servidor puede restaurarla después.
    }
  }

  /// Con el `created_at` del jugador en el servidor: si se dio de alta antes
  /// del corte, marca el Premium de por vida. Devuelve si cambió algo.
  static Future<bool> markIfJoinedBefore(String? createdAtIso) async {
    if (_lifetime || createdAtIso == null) return false;
    final created = DateTime.tryParse(createdAtIso);
    if (created == null || !created.toUtc().isBefore(cutoff)) return false;
    _lifetime = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_lifetimeKey, true);
    } catch (_) {}
    return true;
  }
}
