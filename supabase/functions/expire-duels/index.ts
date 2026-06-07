// expire-duels
// ============================================================================
// Función programada (sin input). Dos pasos:
//   1. expire_old_duels()        → marca 'active' caducados como 'expired'.
//   2. purge_old_expired_duels() → borra físicamente los 'expired' con más
//                                  de 90 días desde expires_at (mig. 021).
//
// pg_cron no está disponible en este tier de Supabase, así que se invoca
// desde un workflow de GitHub Actions (.github/workflows/expire-duels.yml),
// mismo patrón que close-expired-custom-leagues.
// ============================================================================

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { corsHeaders, jsonResponse } from "../_shared/cors.ts";

// Días desde expires_at que se conservan los duelos en estado 'expired'
// antes de borrarse físicamente. Configurable por env para poder ajustar
// sin redeployar la función.
const PURGE_GRACE_DAYS = parseInt(
  Deno.env.get("DUEL_PURGE_GRACE_DAYS") ?? "90",
  10,
);

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    // 1. Marcar como expired los activos vencidos.
    const expireRes = await supabase.rpc("expire_old_duels");
    if (expireRes.error) {
      console.error("expire-duels rpc error:", expireRes.error);
      return jsonResponse(
        { error: "expire_failed", detail: expireRes.error.message },
        500,
      );
    }
    const expired = typeof expireRes.data === "number" ? expireRes.data : 0;

    // 2. Borrado físico de expired antiguos. Si la migración 021 aún no se
    //    aplicó en este entorno, lo registramos pero no fallamos: el paso 1
    //    sigue siendo la garantía operativa.
    let purged = 0;
    const purgeRes = await supabase.rpc("purge_old_expired_duels", {
      p_grace_days: PURGE_GRACE_DAYS,
    });
    if (purgeRes.error) {
      console.warn("purge_old_expired_duels not available:", purgeRes.error.message);
    } else {
      purged = typeof purgeRes.data === "number" ? purgeRes.data : 0;
    }

    console.log(
      `expire-duels: ${expired} caducado(s), ${purged} borrado(s) ` +
        `(grace=${PURGE_GRACE_DAYS}d)`,
    );
    return jsonResponse({ ok: true, expired, purged });
  } catch (e) {
    console.error("expire-duels error:", e);
    return jsonResponse({ error: String(e) }, 500);
  }
});
