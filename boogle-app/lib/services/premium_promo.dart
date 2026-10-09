// services/premium_promo.dart
// Promoción "Publicidad eliminada": hasta el 31 de diciembre de 2026 TODOS los
// jugadores (los que ya estaban y las altas nuevas) tienen las ventajas
// premium gratis, sin compra ni registro.
//
// No se escribe `is_premium` en SharedPreferences ni se toca account_type en
// el servidor: esos dos siguen significando "compra verificada de Google
// Play". La promo se suma encima vía `AuthProvider.isPremium`,
// `UpgradeService.isPremium()` y compañía, y caduca sola al pasar la fecha.
// Las Edge Functions aplican la misma fecha (supabase/functions/_shared/premium.ts).

class PremiumPromo {
  PremiumPromo._();

  /// Fin de la promo: 1-ene-2027 00:00 hora de España (23:00 UTC del 31-dic).
  static final DateTime endsAt = DateTime.utc(2026, 12, 31, 23);

  /// Último día con premium gratis, para los textos ("hasta el 31 de diciembre").
  static final DateTime lastDay = DateTime(2026, 12, 31);

  static bool get isActive => DateTime.now().toUtc().isBefore(endsAt);
}
