// get-my-badges
// Devuelve las insignias de fin de temporada de un jugador. Son dos
// competiciones distintas y se devuelven en dos listas:
//   • `badges`            → ranking global, de `league_history`: gold/silver/
//                           bronze a los top 1 / top 3 / top 10 por idioma.
//   • `challenge_badges`  → reto diario, de `challenge_season_scores` (045):
//                           solo el PODIO (top 3) de cada idioma.
// Ambas las puebla `close_season_manually`. La app las muestra en Logros.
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
        kind: "league",
        season_id: row.season_id,
        season_name: season?.name ?? `Temporada ${row.season_id}`,
        season_ends_at: season?.ends_at ?? null,
        final_league: row.final_league,
        final_rank: row.final_rank,
        badge: row.badge,
        season_score: row.season_score,
      };
    });

    // Insignias del RETO DIARIO (migración 045): podio por idioma al cerrar la
    // temporada. Van en la misma lista con `kind: "challenge"` para que la app
    // las pinte distinto sin necesitar otra llamada.
    const { data: chData, error: chError } = await supabase
      .from("challenge_season_scores")
      .select(
        "season_id, language, final_rank, badge, total_pts, days_played, best_pts, perfect_days, seasons(name, ends_at)",
      )
      .eq("player_id", playerId)
      .not("badge", "is", null)
      .order("season_id", { ascending: false });

    if (chError) throw chError;

    const challengeBadges = (chData ?? []).map((row) => {
      const season = Array.isArray(row.seasons) ? row.seasons[0] : row.seasons;
      return {
        kind: "challenge",
        season_id: row.season_id,
        season_name: season?.name ?? `Temporada ${row.season_id}`,
        season_ends_at: season?.ends_at ?? null,
        language: row.language,
        final_rank: row.final_rank,
        badge: row.badge,
        season_score: row.total_pts,
        days_played: row.days_played,
        best_pts: row.best_pts,
        perfect_days: row.perfect_days,
      };
    });

    return new Response(
      JSON.stringify({ badges, challenge_badges: challengeBadges }),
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
