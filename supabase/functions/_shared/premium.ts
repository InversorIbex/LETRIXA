// Promoción "Publicidad eliminada": hasta el 31-dic-2026 (fin del día en
// España, 23:00 UTC) TODOS los jugadores tienen las ventajas premium gratis.
//
// Ojo: esto NO toca `public_players.account_type`. Ese campo sigue siendo
// "compra verificada de Google Play" y de él cuelgan la prueba de posesión del
// dispositivo (los premium no la necesitan), la limpieza de inactivos y la
// restauración de la compra. Marcar a todos como 'premium' en BD habría
// quitado a todos la comprobación de device_id. Por eso las funciones que
// GATEAN una ventaja usan `hasPremiumBenefits`, y las que comprueban identidad
// siguen mirando `account_type` tal cual.
//
// Debe coincidir con `PremiumPromo.endsAt` de la app (lib/services/premium_promo.dart).
export const PREMIUM_PROMO_ENDS_AT = Date.UTC(2026, 11, 31, 23, 0, 0);

export function isPremiumPromoActive(now: number = Date.now()): boolean {
  return now < PREMIUM_PROMO_ENDS_AT;
}

/** ¿Tiene este jugador las ventajas premium (pago o promoción)? */
export function hasPremiumBenefits(accountType: string | null | undefined): boolean {
  return accountType === "premium" || isPremiumPromoActive();
}
