// Promoción "Publicidad eliminada": quien se da de alta ANTES del 1-ene-2027
// (00:00 hora de España = 23:00 UTC del 31-dic-2026) es Premium gratis PARA
// SIEMPRE. Los que lleguen después tendrán que comprarlo.
//
// La prueba es `public_players.created_at`, que pone el servidor (no se puede
// falsear desde el cliente). Así cuentan también los jugadores que ya estaban
// aunque no abran la versión nueva hasta después del corte.
//
// Ojo: esto NO toca `public_players.account_type`. Ese campo sigue siendo
// "compra verificada de Google Play" y de él cuelgan la prueba de posesión del
// dispositivo (los premium no la necesitan), la limpieza de inactivos y la
// restauración de la compra. Marcar a todos como 'premium' en BD habría
// quitado a todos la comprobación de device_id. Por eso las funciones que
// GATEAN una ventaja usan `hasPremiumBenefits`, y las que comprueban identidad
// siguen mirando `account_type` tal cual.
//
// Debe coincidir con `PremiumPromo.cutoff` de la app (lib/services/premium_promo.dart).
export const PREMIUM_PROMO_CUTOFF = Date.UTC(2026, 11, 31, 23, 0, 0);

/** ¿Se dio de alta antes del corte (o aún no ha llegado el corte)? */
export function joinedBeforeCutoff(createdAt: string | null | undefined): boolean {
  if (Date.now() < PREMIUM_PROMO_CUTOFF) return true;
  if (!createdAt) return false;
  const t = Date.parse(createdAt);
  return Number.isFinite(t) && t < PREMIUM_PROMO_CUTOFF;
}

/** ¿Tiene este jugador las ventajas premium (compra o promoción de por vida)? */
export function hasPremiumBenefits(
  accountType: string | null | undefined,
  createdAt: string | null | undefined,
): boolean {
  return accountType === "premium" || joinedBeforeCutoff(createdAt);
}
