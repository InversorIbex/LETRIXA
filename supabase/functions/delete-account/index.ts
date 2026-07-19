// Edge Function: delete-account
//
// Borra la cuenta del jugador y TODOS sus datos personales (RGPD art. 17 +
// requisito obligatorio de Google Play: la app debe ofrecer borrado de cuenta
// in-app y por URL web).
//
// Credencial: device_id, igual que el resto de Edge Functions. La verificación
// de propiedad se hace dentro de la función SQL delete_account() (migración
// 042): sólo borra si el device_id coincide con el del jugador (free) o está en
// premium_devices (premium).
//
// Pasos:
//   1. delete_account(player_id, device_id) → borra public_players (cascada) y
//      las tablas sin FK. Devuelve el auth_user_id si la cuenta era premium.
//   2. Si hay auth_user_id, se elimina también la identidad de auth.users con
//      la API de administración (service role).

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { corsHeaders, jsonResponse } from "../_shared/cors.ts";

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return jsonResponse({ ok: false, error: "method_not_allowed" }, 405);
  }

  try {
    const { player_id, device_id } = await req.json();

    if (!player_id || !device_id) {
      return jsonResponse(
        { ok: false, error: "player_id y device_id requeridos" },
        400,
      );
    }

    const admin = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    // 1. Borrado de datos en la base (transaccional dentro de la función).
    const { data, error } = await admin.rpc("delete_account", {
      p_player_id: player_id,
      p_device_id: device_id,
    });

    if (error) throw error;

    if (!data?.ok) {
      // player_not_found_or_device_mismatch → 403 (no autorizado a borrar esa cuenta)
      const status = data?.error === "missing_params" ? 400 : 403;
      return jsonResponse({ ok: false, error: data?.error ?? "delete_failed" }, status);
    }

    // 2. Si era premium, borrar la identidad de auth.users.
    const authUserId: string | null = data.auth_user_id ?? null;
    if (authUserId) {
      const { error: authErr } = await admin.auth.admin.deleteUser(authUserId);
      // Si el usuario de auth ya no existía, no es un fallo real del borrado.
      if (authErr && !`${authErr.message}`.toLowerCase().includes("not found")) {
        console.error("delete-account: fallo al borrar auth user:", authErr.message);
        return jsonResponse(
          { ok: true, warning: "data_deleted_auth_user_pending" },
          200,
        );
      }
    }

    return jsonResponse({ ok: true });
  } catch (e) {
    console.error("delete-account error:", e);
    return jsonResponse({ ok: false, error: "internal_error" }, 500);
  }
});
