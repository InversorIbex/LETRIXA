// cancel-match
// ============================================================================
// El jugador abandona la búsqueda (botón cancelar o cierra la pantalla). Saca
// su fila de la cola para que nadie se empareje con un fantasma.
//
// No exige prueba de posesión: lo peor que puede hacer un tercero es sacar a
// alguien de la cola, y aun así find_match purga las filas de más de 2 minutos.
// ============================================================================

// deno-lint-ignore-file no-explicit-any
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { corsHeaders, jsonResponse } from "../_shared/cors.ts";

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const { playerId } = await req.json().catch(() => ({}));
    if (!playerId) return jsonResponse({ error: "playerId requerido" }, 400);

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    const { error } = await supabase.rpc("cancel_match", { p_player: playerId });
    if (error) {
      console.error("cancel_match error:", error);
      return jsonResponse({ error: "cancel_failed" }, 500);
    }

    return jsonResponse({ cancelled: true });
  } catch (e) {
    console.error("cancel-match error:", e);
    return jsonResponse({ error: String(e) }, 500);
  }
});
