import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const body = await req.json();
    const {
      player_id,
      device_id,
      date,
      language,
      solo_pts,
      multi_pts,
      multi_wins,
      challenge_pts,
      challenge_attempt,
      challenge_time_s,
    } = body;

    if (!player_id || !date || !language) {
      return new Response(
        JSON.stringify({ error: "player_id, date y language son requeridos" }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 400 }
      );
    }

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );

    // Verificar que el player existe y que el device_id coincide (free)
    const { data: player, error: playerErr } = await supabase
      .from("public_players")
      .select("id, account_type, device_id")
      .eq("id", player_id)
      .maybeSingle();

    if (playerErr || !player) {
      return new Response(
        JSON.stringify({ error: "jugador_no_encontrado" }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 404 }
      );
    }

    if (player.account_type === "free" && player.device_id !== device_id) {
      return new Response(
        JSON.stringify({ error: "device_id_invalido" }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 403 }
      );
    }

    // Buscar registro existente para ese día
    const { data: existing } = await supabase
      .from("daily_scores")
      .select("*")
      .eq("player_id", player_id)
      .eq("date", date)
      .eq("language", language)
      .maybeSingle();

    let upsertData: Record<string, unknown>;

    if (existing) {
      // Acumular puntos de partidas individuales y multi
      // Para el reto diario, conservar la mejor puntuación
      const betterChallenge =
        (challenge_pts ?? 0) > (existing.challenge_pts ?? 0);

      upsertData = {
        id: existing.id,
        player_id,
        date,
        language,
        solo_pts: (existing.solo_pts ?? 0) + (solo_pts ?? 0),
        multi_pts: (existing.multi_pts ?? 0) + (multi_pts ?? 0),
        multi_wins: (existing.multi_wins ?? 0) + (multi_wins ?? 0),
        challenge_pts: betterChallenge ? challenge_pts : existing.challenge_pts,
        challenge_attempt: betterChallenge ? challenge_attempt : existing.challenge_attempt,
        challenge_time_s: betterChallenge ? challenge_time_s : existing.challenge_time_s,
      };
    } else {
      upsertData = {
        player_id,
        date,
        language,
        solo_pts: solo_pts ?? 0,
        multi_pts: multi_pts ?? 0,
        multi_wins: multi_wins ?? 0,
        challenge_pts: challenge_pts ?? 0,
        challenge_attempt,
        challenge_time_s,
      };
    }

    const { error: upsertErr } = await supabase
      .from("daily_scores")
      .upsert(upsertData);

    if (upsertErr) throw upsertErr;

    // Actualizar global_score y season_score en public_players
    const newPts =
      (solo_pts ?? 0) + (multi_pts ?? 0) + (challenge_pts ?? 0);

    if (newPts > 0) {
      await supabase.rpc("increment_player_scores", {
        p_player_id: player_id,
        p_delta: newPts,
      });
    }

    // Acumular SOLO los puntos de multijugador en las ligas personalizadas
    // activas del jugador (las custom leagues son sociales/competitivas
    // entre jugadores). Si en el futuro quieres incluir solo/challenge,
    // cambia el delta a `newPts`.
    const multiDelta = multi_pts ?? 0;
    if (multiDelta > 0) {
      try {
        await supabase.rpc("add_score_to_active_custom_leagues", {
          p_player_id: player_id,
          p_points:    multiDelta,
        });
      } catch (e) {
        // No fatal: la liga global se ha actualizado correctamente.
        console.error("add_score_to_active_custom_leagues error:", e);
      }
    }

    // Actualizar last_played_at
    await supabase
      .from("public_players")
      .update({ last_played_at: new Date().toISOString() })
      .eq("id", player_id);

    return new Response(
      JSON.stringify({ ok: true }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (e) {
    console.error("submit-daily-score error:", e);
    return new Response(
      JSON.stringify({ error: String(e) }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 500 }
    );
  }
});
