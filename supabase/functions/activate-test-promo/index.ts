import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

// ============================================================================
// activate-test-promo
// Endpoint sólo para QA / desarrollo. Cambia public_players.account_type a
// 'premium' del jugador que envía un código promocional válido. Sin esto el
// flujo de promo en `PremiumAuthService.activateTestPremium` sólo cambia el
// flag local y la edge function `create-custom-league` rechaza al jugador
// con `invalid_token` / `not_premium`.
//
// Para revocar el modo dev en producción basta con cambiar TEST_PROMO_CODE
// a una cadena imposible o eliminar este deploy.
// ============================================================================

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

const TEST_PROMO_CODE = "LETRIXA-DEV-2024";

function bad(error: string, status = 400) {
  return new Response(
    JSON.stringify({ ok: false, error }),
    { headers: { ...corsHeaders, "Content-Type": "application/json" }, status },
  );
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    // ⚠️ Backdoor de QA: deshabilitado salvo que el entorno tenga
    // ALLOW_TEST_PROMO=true. En producción NO se debe definir esa variable,
    // así esta función nunca concede premium sin compra verificada.
    if (Deno.env.get("ALLOW_TEST_PROMO") !== "true") {
      return bad("disabled", 403);
    }

    const body = await req.json().catch(() => ({}));
    const promoCode = (body.promo_code ?? "").toString().trim().toUpperCase();
    const playerId  = (body.player_id ?? "").toString().trim();
    const deviceId  = (body.device_id ?? "").toString().trim();

    if (promoCode !== TEST_PROMO_CODE) return bad("invalid_promo");
    if (!playerId)                     return bad("missing_player_id");
    if (!deviceId)                     return bad("missing_device_id");

    const admin = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    // Verificar player + device para evitar que cualquiera "active" premium
    // a un player_id ajeno.
    const { data: player } = await admin
      .from("public_players")
      .select("id, account_type, device_id")
      .eq("id", playerId)
      .maybeSingle();

    if (!player) return bad("player_not_found", 404);
    if (player.device_id !== deviceId) return bad("device_mismatch", 403);

    // Si ya es premium devolvemos OK sin tocar nada
    if (player.account_type === "premium") {
      return new Response(
        JSON.stringify({ ok: true, already_premium: true }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const { error: updErr } = await admin
      .from("public_players")
      .update({ account_type: "premium" })
      .eq("id", playerId);

    if (updErr) throw updErr;

    return new Response(
      JSON.stringify({ ok: true, already_premium: false }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (e) {
    console.error("activate-test-promo error:", e);
    return new Response(
      JSON.stringify({ ok: false, error: String(e) }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 500 },
    );
  }
});
