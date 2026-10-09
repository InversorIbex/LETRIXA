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
          // rpc() no lanza: devuelve { error }. Antes se ignoraba y el cierre
          // fallaba en silencio durante semanas (ver migración 049).
          const { data: msg, error: closeErr } = await supabase.rpc("close_season_manually");
          if (closeErr) {
            console.error("Season auto-close FAILED:", activeSeason.id, closeErr);
          } else {
            console.log("Season auto-close:", activeSeason.id, msg);
          }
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

    // ── DAILY — Reto diario ACUMULADO DE LA TEMPORADA (migración 045) ────────
    // Antes era una ventana móvil de 7 días sumando `daily_scores`: la
    // puntuación bajaba sola cada día que salía de la ventana, y no había forma
    // de leer el ranking. Ahora la lleva la vista `ranking_challenge_season`,
    // que acumula toda la temporada y se reinicia sola al empezar la siguiente
    // (filas nuevas por `season_id`).
    if (type === "daily") {
      const { data: season } = await supabase
        .from("seasons")
        .select("id")
        .eq("is_active", true)
        .maybeSingle();

      if (!season) {
        return new Response(
          JSON.stringify({ entries: [], my_rank: null }),
          { headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }

      const { data: rows, error } = await supabase
        .from("ranking_challenge_season")
        .select(
          "player_id, display_name, avatar, current_league, total_pts, days_played, best_pts, perfect_days, rank_in_language",
        )
        .eq("season_id", season.id)
        .eq("language", language)
        .lte("rank_in_language", limit)
        .order("rank_in_language");

      if (error) throw error;

      // `challenge_pts` / `rank_today` se mantienen como nombres de campo por
      // compatibilidad con las versiones de la app ya publicadas; lo que
      // contienen ahora es el acumulado y el puesto de la temporada.
      const entries = (rows ?? []).map((r) => ({
        player_id:      r.player_id,
        display_name:   r.display_name,
        avatar:         r.avatar,
        current_league: r.current_league,
        challenge_pts:  r.total_pts,
        days_played:    r.days_played,
        best_pts:       r.best_pts,
        perfect_days:   r.perfect_days,
        rank_today:     r.rank_in_language,
        challenge_attempt: null,
      }));

      let myDailyRank = null;
      if (playerId) {
        const { data: mine } = await supabase
          .from("ranking_challenge_season")
          .select(
            "total_pts, days_played, best_pts, perfect_days, rank_in_language, current_league",
          )
          .eq("season_id", season.id)
          .eq("language", language)
          .eq("player_id", playerId)
          .maybeSingle();

        if (mine) {
          myDailyRank = {
            challenge_pts:  mine.total_pts,
            days_played:    mine.days_played,
            best_pts:       mine.best_pts,
            perfect_days:   mine.perfect_days,
            current_league: mine.current_league,
            rank_today:     mine.rank_in_language,
          };
        }
      }

      return new Response(
        JSON.stringify({ entries, my_rank: myDailyRank, season_id: season.id }),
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
      //
      // NO se filtra por elo_matches > 0: ese filtro escondía a todo el que aún
      // no hubiera jugado una partida puntuable (emparejamiento o duelo), o sea
      // a los recién llegados — que abrían "Mi Liga" y no se veían ni a sí
      // mismos. Los que empatan a 1000 (ELO de salida) se desempatan por puntos
      // de temporada, para que arriba quede quien de verdad está jugando.
      const { data, error } = await supabase
        .from("public_players")
        .select("id, display_name, current_league, elo, elo_matches, season_score")
        .eq("current_league", player.current_league)
        .eq("language", player.language)
        .order("elo", { ascending: false })
        .order("season_score", { ascending: false })
        .order("display_name", { ascending: true })
        .limit(limit);

      if (error) throw error;

      // Mi puesto dentro de la liga. Buscarlo en `data` solo funcionaba si yo
      // estaba entre los `limit` primeros; ahora que la liga puede tener más
      // gente (sin el filtro de elo_matches) se cuenta a los que me superan.
      let myPos: number | null =
        (data ?? []).findIndex((p) => p.id === playerId) + 1 || null;
      if (myPos === null) {
        const { count } = await supabase
          .from("public_players")
          .select("id", { count: "exact", head: true })
          .eq("current_league", player.current_league)
          .eq("language", player.language)
          .gt("elo", player.elo ?? 1000);
        if (count !== null && count !== undefined) myPos = count + 1;
      }

      return new Response(
        JSON.stringify({
          entries: data ?? [],
          my_league: player.current_league,
          my_position: myPos,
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
