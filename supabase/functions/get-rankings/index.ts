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
    const type     = url.searchParams.get("type");
    const language = url.searchParams.get("lang") ?? "es";
    const playerId = url.searchParams.get("player_id");
    const limit    = Math.min(parseInt(url.searchParams.get("limit") ?? "50"), 100);

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    // ── AUTO-CLOSE EXPIRED SEASON ───────────────────────────────────────────
    // Check if the active season has expired and close it automatically
    try {
      const { data: activeSeason } = await supabase
        .from("seasons")
        .select("id, ends_at")
        .eq("is_active", true)
        .maybeSingle();

      if (activeSeason) {
        const endsAt = new Date(activeSeason.ends_at);
        const today = new Date();
        today.setHours(0, 0, 0, 0);

        if (endsAt <= today) {
          await supabase.rpc("close_season_manually");
          console.log("Season auto-closed:", activeSeason.id);
        }
      }
    } catch (seasonErr) {
      // Non-blocking: if season check fails, continue with rankings
      console.warn("Season check failed:", seasonErr);
    }

    // ── GLOBAL ──────────────────────────────────────────────────────────────
    if (type === "global") {
      // El ranking va por ELO (migración 036). Se sigue devolviendo season_score
      // porque la app lo enseña como dato secundario ("actividad").
      const { data, error } = await supabase
        .from("ranking_global")
        .select("player_id, display_name, current_league, elo, elo_matches, season_score, rank_in_language")
        .eq("language", language)
        .lte("rank_in_language", limit)
        .order("rank_in_language");

      if (error) throw error;

      let myRank = null;
      if (playerId) {
        const { data: myData } = await supabase
          .from("ranking_global")
          .select("rank_in_language, elo, elo_matches, season_score, current_league")
          .eq("player_id", playerId)
          .eq("language", language)
          .maybeSingle();
        myRank = myData;
      }

      return new Response(
        JSON.stringify({ entries: data ?? [], my_rank: myRank }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // ── DAILY (últimos 7 días) ───────────────────────────────────────────────
    if (type === "daily") {
      const sevenDaysAgo = new Date();
      sevenDaysAgo.setDate(sevenDaysAgo.getDate() - 7);
      const sevenDaysAgoStr = sevenDaysAgo.toISOString().substring(0, 10);

      const { data: rawRows, error } = await supabase
        .from("daily_scores")
        .select("player_id, challenge_pts, challenge_attempt, challenge_time_s, date")
        .eq("language", language)
        .gte("date", sevenDaysAgoStr)
        .gt("challenge_pts", 0);

      if (error) throw error;

      // Agrupar por player_id sumando challenge_pts
      const grouped: Record<string, { player_id: string; total_pts: number; days_played: number }> = {};
      for (const row of rawRows ?? []) {
        if (!grouped[row.player_id]) {
          grouped[row.player_id] = { player_id: row.player_id, total_pts: 0, days_played: 0 };
        }
        grouped[row.player_id].total_pts += row.challenge_pts;
        grouped[row.player_id].days_played += 1;
      }

      const playerIds = Object.keys(grouped);

      if (playerIds.length === 0) {
        return new Response(
          JSON.stringify({ entries: [], my_rank: null }),
          { headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }

      const { data: players } = await supabase
        .from("public_players")
        .select("id, display_name, current_league")
        .in("id", playerIds);

      const entries = (players ?? [])
        .map((p) => ({
          display_name: p.display_name,
          current_league: p.current_league,
          challenge_pts: grouped[p.id]?.total_pts ?? 0,
          days_played: grouped[p.id]?.days_played ?? 0,
          challenge_attempt: null,
        }))
        .sort((a, b) => b.challenge_pts - a.challenge_pts)
        .slice(0, limit)
        .map((e, i) => ({ ...e, rank_today: i + 1 }));

      let myDailyRank = null;
      if (playerId && grouped[playerId]) {
        const myEntry = entries.find((e) =>
          playerIds.indexOf(playerId) >= 0 &&
          grouped[playerId] != null &&
          e.challenge_pts === grouped[playerId].total_pts
        );
        myDailyRank = {
          challenge_pts: grouped[playerId].total_pts,
          days_played: grouped[playerId].days_played,
          rank_today: myEntry?.rank_today ?? null,
        };
      }

      return new Response(
        JSON.stringify({ entries, my_rank: myDailyRank }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // ── LEAGUE ──────────────────────────────────────────────────────────────
    if (type === "league") {
      if (!playerId) {
        return new Response(
          JSON.stringify({ error: "player_id requerido para type=league" }),
          { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 400 },
        );
      }

      // OJO: `rank_in_language` NO es columna de public_players, vive en la vista
      // ranking_global. Pedirla aquí hacía fallar el select → player=null → 404
      // para TODOS los jugadores (regresión de "Mi Liga"). Se obtiene aparte.
      const { data: player } = await supabase
        .from("public_players")
        .select("current_league, language, season_score, elo, elo_matches")
        .eq("id", playerId)
        .maybeSingle();

      if (!player) {
        return new Response(
          JSON.stringify({ error: "jugador_no_encontrado" }),
          { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 404 },
        );
      }

      // Rango del jugador dentro de su idioma (mismo origen que el ranking global).
      const { data: myGlobal } = await supabase
        .from("ranking_global")
        .select("rank_in_language")
        .eq("player_id", playerId)
        .maybeSingle();
      const myRankInLanguage = myGlobal?.rank_in_language ?? null;

      // Dentro de la liga se ordena por ELO: la liga ES un tramo de ELO, así que
      // ordenarla por otra cosa sería contradictorio.
      const { data, error } = await supabase
        .from("public_players")
        .select("id, display_name, current_league, elo, elo_matches, season_score")
        .eq("current_league", player.current_league)
        .eq("language", player.language)
        .gt("elo_matches", 0)
        .order("elo", { ascending: false })
        .limit(limit);

      if (error) throw error;

      const myPos = (data ?? []).findIndex((p) => p.id === playerId) + 1;

      return new Response(
        JSON.stringify({
          entries: data ?? [],
          my_league: player.current_league,
          my_position: myPos > 0 ? myPos : null,
          my_rank: {
            elo: player.elo ?? 1000,
            elo_matches: player.elo_matches ?? 0,
            season_score: player.season_score ?? 0,
            current_league: player.current_league,
            rank_in_language: myRankInLanguage,
          },
        }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    return new Response(
      JSON.stringify({ error: "type debe ser global | daily | league" }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 400 },
    );
  } catch (e) {
    console.error("get-rankings error:", e);
    return new Response(
      JSON.stringify({ error: String(e) }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 500 },
    );
  }
});
