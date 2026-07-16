// submit-duel-score
// ============================================================================
// Un participante termina de jugar el duelo. Guarda su puntuación; si TODOS
// los participantes han terminado, resuelve el duelo en servidor: marca el
// ganador, actualiza wins/losses/draws + rachas y devuelve el resultado.
// ============================================================================

// deno-lint-ignore-file no-explicit-any
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { corsHeaders, jsonResponse } from "../_shared/cors.ts";

interface SubmitBody {
  duelId?: string;
  playerId?: string;
  /** Prueba de posesión de la cuenta free (mismo control que submit-daily-score). */
  deviceId?: string;
  score?: number;
  wordsFound?: unknown;
}

/** Cuenta el head-to-head entre dos jugadores sobre duelos ya completados. */
async function headToHead(
  supabase: any,
  playerId: string,
  opponentId: string,
): Promise<{ wins: number; losses: number; draws: number }> {
  const { data: mine } = await supabase
    .from("duel_participants")
    .select("duel_id, score")
    .eq("player_id", playerId)
    .eq("status", "completed");
  const { data: theirs } = await supabase
    .from("duel_participants")
    .select("duel_id, score")
    .eq("player_id", opponentId)
    .eq("status", "completed");

  const theirsByDuel = new Map<string, number>();
  for (const r of theirs ?? []) theirsByDuel.set(r.duel_id, r.score ?? 0);

  let wins = 0, losses = 0, draws = 0;
  for (const r of mine ?? []) {
    if (!theirsByDuel.has(r.duel_id)) continue;
    const myScore = r.score ?? 0;
    const oppScore = theirsByDuel.get(r.duel_id)!;
    if (myScore > oppScore) wins++;
    else if (myScore < oppScore) losses++;
    else draws++;
  }
  return { wins, losses, draws };
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const body: SubmitBody = await req.json().catch(() => ({}));
    const { duelId, playerId, deviceId, wordsFound } = body;
    const score = Number.isFinite(body.score) && (body.score as number) >= 0
      ? Math.floor(body.score as number)
      : 0;

    if (!duelId || !playerId) {
      return jsonResponse({ error: "duelId y playerId son requeridos" }, 400);
    }

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    // ---- Prueba de posesión de la cuenta ------------------------------------
    // El duelo ahora mueve ELO (Liga), así que no basta con conocer un
    // player_id: hay que probar posesión del dispositivo, igual que en
    // submit-daily-score.
    //
    // COMPATIBILIDAD: los clientes ya publicados NO envían deviceId. Si se
    // exigiera sin más, sus duelos dejarían de resolverse en cuanto se
    // despliegue esta función (el deploy es inmediato; la actualización en Play
    // tarda días). Por eso:
    //   • deviceId ausente  → el duelo se resuelve como siempre, pero NO puntúa
    //                         para el ELO (sin prueba de posesión, no hay Liga).
    //   • deviceId presente pero incorrecto → 403 (es un intento de suplantar).
    // Omitir el deviceId, por tanto, no sirve para saltarse nada: solo renuncia
    // al ELO. Cuando el parque de clientes esté actualizado, puede pasarse a
    // exigirlo siempre.
    const { data: player } = await supabase
      .from("public_players")
      .select("id, account_type, device_id")
      .eq("id", playerId)
      .maybeSingle();
    if (!player) return jsonResponse({ error: "player_not_found" }, 404);

    const ownershipProven = player.account_type !== "free" ||
      (typeof deviceId === "string" && deviceId.length > 0 &&
        player.device_id === deviceId);

    if (
      player.account_type === "free" &&
      typeof deviceId === "string" && deviceId.length > 0 &&
      player.device_id !== deviceId
    ) {
      return jsonResponse({ error: "device_id_invalido" }, 403);
    }

    // ---- Validar que el duelo existe y la plaza del jugador -----------------
    const { data: duel } = await supabase
      .from("duels")
      .select("id, status, language")
      .eq("id", duelId)
      .maybeSingle();
    if (!duel) return jsonResponse({ error: "not_found" }, 404);

    const { data: myRow } = await supabase
      .from("duel_participants")
      .select("id, status")
      .eq("duel_id", duelId)
      .eq("player_id", playerId)
      .maybeSingle();
    if (!myRow) return jsonResponse({ error: "not_a_participant" }, 403);

    // ---- 1. Guardar la puntuación del jugador -------------------------------
    if (myRow.status !== "completed") {
      const { error: updErr } = await supabase
        .from("duel_participants")
        .update({
          status: "completed",
          score,
          words_found: wordsFound ?? {},
          finished_at: new Date().toISOString(),
        })
        .eq("id", myRow.id);
      if (updErr) {
        console.error("submit-duel-score update error:", updErr);
        return jsonResponse({ error: "persist_failed", detail: updErr.message }, 500);
      }
    }

    // ---- 2. ¿Han terminado todos los participantes? -------------------------
    const { data: participants } = await supabase
      .from("duel_participants")
      .select("player_id, is_creator, status, score, words_found")
      .eq("duel_id", duelId);

    const all = participants ?? [];
    const allCompleted = all.length >= 2 && all.every((p: any) => p.status === "completed");

    if (!allCompleted) {
      // Aún falta el rival. El jugador ya tiene su puntuación guardada.
      return jsonResponse({ resolved: false, result: null });
    }

    // ---- Resolver el duelo (1v1: creador vs rival) --------------------------
    const me = all.find((p: any) => p.player_id === playerId)!;
    const opponent = all.find((p: any) => p.player_id !== playerId)!;
    const myScore = me.score ?? 0;
    const oppScore = opponent.score ?? 0;

    let myResult: "win" | "lose" | "draw";
    let oppResult: "win" | "lose" | "draw";
    if (myScore > oppScore) { myResult = "win"; oppResult = "lose"; }
    else if (myScore < oppScore) { myResult = "lose"; oppResult = "win"; }
    else { myResult = "draw"; oppResult = "draw"; }

    // Delta de puntos de temporada del jugador que pide (para mostrar "+40/-15").
    let mySeasonDelta = 0;
    // Delta de ELO (Liga) del jugador que pide y su ELO resultante.
    let myEloDelta = 0;
    let myElo: number | null = null;

    // Marcar el duelo como completado solo la primera vez (idempotente).
    if (duel.status !== "completed") {
      await supabase.from("duels").update({ status: "completed" }).eq("id", duelId);

      // Aplicar stats a ambos jugadores — solo en la transición a completed.
      await supabase.rpc("apply_duel_result", {
        p_player_id: me.player_id,
        p_result: myResult,
      });
      await supabase.rpc("apply_duel_result", {
        p_player_id: opponent.player_id,
        p_result: oppResult,
      });

      // ---- Puntuación competitiva (Elo light + suelo de liga) --------------
      // Ganar suma, perder resta; ganar a liga superior vale más, perder
      // contra liga inferior resta más; perder nunca te baja de liga.
      const { data: leagues } = await supabase
        .from("public_players")
        .select("id, current_league")
        .in("id", [me.player_id, opponent.player_id]);

      const leagueOf = (id: string): number =>
        (leagues ?? []).find((p: any) => p.id === id)?.current_league ?? 1;
      const myLeague = leagueOf(me.player_id);
      const oppLeague = leagueOf(opponent.player_id);

      const { data: myDelta } = await supabase.rpc("competitive_match_delta", {
        p_my_league: myLeague,
        p_opp_league: oppLeague,
        p_result: myResult,
      });
      const { data: oppDelta } = await supabase.rpc("competitive_match_delta", {
        p_my_league: oppLeague,
        p_opp_league: myLeague,
        p_result: oppResult,
      });

      const { data: appliedMine } = await supabase.rpc("apply_competitive_delta", {
        p_player_id: me.player_id,
        p_delta: myDelta ?? 0,
      });
      await supabase.rpc("apply_competitive_delta", {
        p_player_id: opponent.player_id,
        p_delta: oppDelta ?? 0,
      });

      mySeasonDelta = Number(appliedMine ?? myDelta ?? 0);

      // ---- Registro de la partida + ELO (Liga) ------------------------------
      // `record_match` es idempotente por duel_id y aplica el ELO a los dos
      // jugadores en una sola transacción. El creador es siempre el lado A, para
      // que la fila de `matches` no dependa de quién terminó el último.
      // p_rated=false → la partida queda registrada (historial) pero no mueve la
      // Liga: es el caso del cliente antiguo que no envía deviceId.
      const creator = all.find((p: any) => p.is_creator) ?? me;
      const rival = all.find((p: any) => p.player_id !== creator.player_id)!;
      const { data: matchRows, error: matchErr } = await supabase.rpc("record_match", {
        p_kind: "duel",
        p_language: duel.language,
        p_player_a: creator.player_id,
        p_score_a: creator.score ?? 0,
        p_score_b: rival.score ?? 0,
        p_player_b: rival.player_id,
        p_duel_id: duelId,
        p_rated: ownershipProven,
      });
      if (matchErr) {
        // No romper el duelo por un fallo de ELO: el resultado ya está resuelto.
        console.error("record_match error:", matchErr);
      } else {
        const m = Array.isArray(matchRows) ? matchRows[0] : matchRows;
        if (m) {
          const iAmCreator = creator.player_id === playerId;
          myEloDelta = Number(iAmCreator ? m.elo_a_delta : m.elo_b_delta) || 0;
          myElo = Number(iAmCreator ? m.elo_a_after : m.elo_b_after);
        }
      }
    }

    // Si el duelo ya estaba resuelto (reintento), devolvemos el ELO actual.
    if (myElo === null) {
      const { data: meNow } = await supabase
        .from("public_players")
        .select("elo")
        .eq("id", playerId)
        .maybeSingle();
      myElo = (meNow?.elo as number) ?? 1000;
    }

    // ---- Nombre del oponente + head-to-head ---------------------------------
    const { data: oppPlayer } = await supabase
      .from("public_players")
      .select("display_name")
      .eq("id", opponent.player_id)
      .maybeSingle();

    const h2h = await headToHead(supabase, playerId, opponent.player_id);

    return jsonResponse({
      resolved: true,
      result: myResult,
      yourScore: myScore,
      opponentScore: oppScore,
      seasonDelta: mySeasonDelta,
      elo: myElo,
      eloDelta: myEloDelta,
      opponent: {
        playerId: opponent.player_id,
        username: (oppPlayer?.display_name as string) ?? "—",
        isCreator: opponent.is_creator,
        wordsFound: opponent.words_found ?? {},
      },
      headToHead: { wins: h2h.wins, losses: h2h.losses, draws: h2h.draws },
    });
  } catch (e) {
    console.error("submit-duel-score error:", e);
    return jsonResponse({ error: String(e) }, 500);
  }
});
