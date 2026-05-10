import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const { player_id, device_id, score_delta } = await req.json();

    if (!player_id || !device_id) {
      return new Response(
        JSON.stringify({ error: "player_id y device_id requeridos" }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 400 }
      );
    }

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );

    // Verificar que el device_id corresponde al player_id (seguridad)
    const { data: player, error: fetchError } = await supabase
      .from("public_players")
      .select("id, account_type, device_id, global_score, season_score")
      .eq("id", player_id)
      .maybeSingle();

    if (fetchError || !player) {
      return new Response(
        JSON.stringify({ error: "jugador_no_encontrado" }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 404 }
      );
    }

    // Solo verificar device_id para free users
    if (player.account_type === "free" && player.device_id !== device_id) {
      return new Response(
        JSON.stringify({ error: "device_id_no_coincide" }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 403 }
      );
    }

    const updates: Record<string, unknown> = {
      last_played_at: new Date().toISOString(),
    };

    if (typeof score_delta === "number" && score_delta > 0) {
      updates.global_score = (player.global_score ?? 0) + score_delta;
      updates.season_score = (player.season_score ?? 0) + score_delta;
    }

    const { error: updateError } = await supabase
      .from("public_players")
      .update(updates)
      .eq("id", player_id);

    if (updateError) throw updateError;

    return new Response(
      JSON.stringify({ ok: true }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (e) {
    return new Response(
      JSON.stringify({ error: String(e) }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 500 }
    );
  }
});
