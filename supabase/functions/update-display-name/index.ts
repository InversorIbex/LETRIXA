import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { hasPremiumBenefits } from "../_shared/premium.ts";

// ============================================================================
// update-display-name
//
// Cambia public_players.display_name del jugador. Validación distinta según
// account_type:
//
//  - free    → solo se puede cambiar la parte ANTES del guion. El sufijo
//              "-XYZ" original se preserva. Validación: 4-8 chars, empieza
//              por letra, A-Z y 0-9.
//
//  - premium → puede establecer un display_name completo (sin sufijo).
//              Validación: 6-12 chars, empieza por letra, A-Z y 0-9.
//
// Auth:
//  - JWT real (premium auth flow) → identifica vía auth_user_id.
//  - Fallback player_id + device_id (modo dev/promo).
//
// Hardening (018):
//  - Rate limit: máximo 1 cambio de nombre al día por (player_id, device_id).
// ============================================================================

// deno-lint-ignore-file no-explicit-any

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

const FREE_BASE_REGEX    = /^[A-Z][A-Z0-9]{3,7}$/;       // 4-8 chars
const PREMIUM_NAME_REGEX = /^[A-Z][A-Z0-9]{5,11}$/;       // 6-12 chars

function bad(error: string, status = 400, extra?: Record<string, unknown>) {
  return new Response(
    JSON.stringify({ ok: false, error, ...(extra ?? {}) }),
    { headers: { ...corsHeaders, "Content-Type": "application/json" }, status },
  );
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const body = await req.json().catch(() => ({}));
    const newNameRaw = (body.new_name ?? "").toString().trim();
    const fallbackPlayerId = (body.player_id ?? "").toString().trim();
    const fallbackDeviceId = (body.device_id ?? "").toString().trim();

    if (!newNameRaw) return bad("missing_new_name");

    const newName = newNameRaw.toUpperCase();

    const admin = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    // Resolver player
    let player: {
      id: string;
      account_type: string;
      display_name: string;
      device_id: string | null;
      created_at: string | null;
    } | null = null;

    const authHeader = req.headers.get("Authorization");
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
    const hasUserAuth = !!authHeader && !authHeader.includes(anonKey);

    if (hasUserAuth) {
      const userClient = createClient(
        Deno.env.get("SUPABASE_URL")!,
        anonKey,
        { global: { headers: { Authorization: authHeader! } } },
      );
      const { data: { user } } = await userClient.auth.getUser();
      if (user) {
        const { data: row } = await admin
          .from("public_players")
          .select("id, account_type, display_name, device_id, created_at")
          .eq("auth_user_id", user.id)
          .maybeSingle();
        if (row) player = row as typeof player;
      }
    }

    if (!player && fallbackPlayerId) {
      const { data: row } = await admin
        .from("public_players")
        .select("id, account_type, display_name, device_id, created_at")
        .eq("id", fallbackPlayerId)
        .maybeSingle();
      if (row) {
        // Premium: accept by player_id alone (no device registered in DB).
        // Free: require device_id match (prevents changing another user's name).
        // null device_id in DB (legacy): accept if any device_id provided.
        const deviceOk =
          row.account_type === 'premium' ||
          row.device_id === null ||
          row.device_id === fallbackDeviceId;
        if (deviceOk) {
          player = row as typeof player;
        } else {
          console.warn(`update-display-name: device_id mismatch for ${fallbackPlayerId} (db=${row.device_id}, sent=${fallbackDeviceId})`);
        }
      }
    }

    if (!player) return bad("invalid_token", 401);

    let finalName: string;

    // Ventaja premium (pago o promoción: alta antes del 1-ene-2027). La comprobación
    // de dispositivo de arriba sigue mirando account_type: la promo no exime
    // de demostrar que el jugador es tuyo.
    if (hasPremiumBenefits(player.account_type, player.created_at)) {
      // Premium puede definir el nombre completo sin sufijo
      if (!PREMIUM_NAME_REGEX.test(newName)) {
        return bad("invalid_name_format");
      }
      finalName = newName;
    } else {
      // Free: solo cambiamos la parte base, mantenemos el sufijo "-XYZ"
      if (!FREE_BASE_REGEX.test(newName)) {
        return bad("invalid_base_format");
      }
      const dashIdx = (player.display_name ?? "").indexOf("-");
      if (dashIdx <= 0) {
        // No tiene sufijo (caso raro) — generamos uno nuevo no-aleatorio
        return bad("missing_suffix");
      }
      const suffix = player.display_name.substring(dashIdx); // "-XYZ"
      finalName = `${newName}${suffix}`;
    }

    // ── Rate limit: máximo 1 cambio de nombre al día por (player, device) ──
    // Si el cliente no manda device_id (premium con JWT), usamos "" como
    // sentinel — el rate-limit sigue funcionando porque la PK es
    // (player_id, device_id, submission_key).
    if (finalName !== player.display_name) {
      const day = new Date().toISOString().slice(0, 10);
      const submission_key = `display_name:${day}`;
      const rateDeviceId = fallbackDeviceId || "";

      const { error: rateError } = await admin
        .from("submission_rate_limits")
        .insert({
          player_id: player.id,
          device_id: rateDeviceId,
          submission_key,
        });

      if (rateError) {
        if ((rateError as any).code === "23505") {
          return bad("rate_limited", 429, { reason: "rename_already_used_today" });
        }
        console.error("update-display-name rate_limit_check_failed:", rateError);
        return bad("rate_limit_check_failed", 500);
      }
    }

    // Comprobar disponibilidad si cambia
    if (finalName !== player.display_name) {
      const { data: conflict } = await admin
        .from("public_players")
        .select("id")
        .eq("display_name", finalName)
        .maybeSingle();
      if (conflict && conflict.id !== player.id) {
        // Roll back the rate-limit row so the user can pick another name.
        const day = new Date().toISOString().slice(0, 10);
        await admin
          .from("submission_rate_limits")
          .delete()
          .match({
            player_id: player.id,
            device_id: fallbackDeviceId || "",
            submission_key: `display_name:${day}`,
          });
        return bad("name_taken", 409);
      }
    }

    const { error: updErr } = await admin
      .from("public_players")
      .update({ display_name: finalName })
      .eq("id", player.id);

    if (updErr) throw updErr;

    return new Response(
      JSON.stringify({ ok: true, display_name: finalName }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (e) {
    console.error("update-display-name error:", e);
    return new Response(
      JSON.stringify({ ok: false, error: String(e) }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 500 },
    );
  }
});
