// get-my-badges
// Devuelve las insignias de fin de temporada de un jugador, leídas de
// `league_history` (poblada por `close_season_manually`). Cada temporada que
// cierra otorga una insignia gold/silver/bronze a los top 1 / top 3 / top 10
// por idioma. La app las muestra en la pantalla de Logros.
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
    const url = new URL(req.url);
    const playerId = url.searchParams.get("player_id");

    if (!playerId) {
      return new Response(
        JSON.stringify({ error: "player_id requerido" }),
        {
          headers: { ...corsHeaders, "Content-Type": "application/json" },
          status: 400,
        },
      );
    }

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    // Insignias del jugador (solo filas con badge asignada: top 1/3/10).
    // Se une con `seasons` para mostrar el nombre y la fecha de la temporada.
    const { data, error } = await supabase
      .from("league_history")
      .select(
        "season_id, final_league, final_rank, badge, season_score, seasons(name, ends_at)",
      )
      .eq("player_id", playerId)
      .not("badge", "is", null)
      .order("season_id", { ascending: false });

    if (error) throw error;

    const badges = (data ?? []).map((row) => {
      // `seasons` puede venir como objeto o array según la relación.
      const season = Array.isArray(row.seasons) ? row.seasons[0] : row.seasons;
      return {
        season_id: row.season_id,
        season_name: season?.name ?? `Temporada ${row.season_id}`,
        season_ends_at: season?.ends_at ?? null,
        final_league: row.final_league,
        final_rank: row.final_rank,
        badge: row.badge,
        season_score: row.season_score,
      };
    });

    return new Response(
      JSON.stringify({ badges }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (e) {
    console.error("get-my-badges error:", e);
    return new Response(
      JSON.stringify({ error: String(e) }),
      {
        headers: { ...corsHeaders, "Content-Type": "application/json" },
        status: 500,
      },
    );
  }
});
