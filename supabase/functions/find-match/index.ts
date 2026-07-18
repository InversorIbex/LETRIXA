// find-match
// ============================================================================
// Emparejamiento en tiempo real contra desconocidos. El cliente llama en bucle
// (~1,5 s) mientras muestra la pantalla de "buscando rival".
//
// Respuestas:
//   { status: 'waiting', waitedSeconds }            → sigue buscando
//   { status: 'matched', roomCode, isHost, opponent } → sala ya creada con los
//                                                       dos jugadores dentro
//   { status: 'offer', opponent, offer }            → no hay nadie en tu formato,
//                                                       pero sí en otro: el cliente
//                                                       pregunta (migración 039)
//   { status: 'bot', bot }                          → nadie en 8 s: rival bot
//
// El emparejado (cola + creación de sala) es atómico en la BD: ver find_match()
// en la migración 033.
// ============================================================================

// deno-lint-ignore-file no-explicit-any
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { corsHeaders, jsonResponse } from "../_shared/cors.ts";

/** Segundos de espera tras los cuales se deja de buscar humano y entra un bot. */
const BOT_FALLBACK_SECONDS = 8;

interface Body {
  playerId?: string;
  deviceId?: string;
  language?: string;
  boardSize?: number;
  /** Rondas de la partida (1..5). Forma parte de la clave de emparejamiento. */
  rounds?: number;
  displayName?: string;
  avatar?: string;
  /** El cliente pide explícitamente rendirse y jugar contra un bot. */
  forceBot?: boolean;
  /**
   * El jugador ha ACEPTADO la oferta de formato cruzado de este rival. Se
   * empareja con él directamente, en el formato del rival (migración 039).
   */
  acceptRivalId?: string;
  /**
   * Ofertas que el jugador ya ha rechazado en esta búsqueda. Sin esto le
   * repetiríamos la misma propuesta en cada sondeo.
   */
  excludeIds?: string[];
}

/** Sólo se aceptan UUIDs en las listas que van a la BD. */
const UUID_RE =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const body: Body = await req.json().catch(() => ({}));
    const { playerId, deviceId, language, displayName, avatar, forceBot } = body;
    const boardSize = Number.isFinite(body.boardSize) ? Math.floor(body.boardSize as number) : 4;
    const rounds = Number.isFinite(body.rounds) ? Math.floor(body.rounds as number) : 5;

    if (!playerId || !language) {
      return jsonResponse({ error: "playerId y language son requeridos" }, 400);
    }
    if (![4, 5, 6].includes(boardSize)) {
      return jsonResponse({ error: "board_size_invalido" }, 400);
    }
    if (rounds < 1 || rounds > 5) {
      return jsonResponse({ error: "rounds_invalido" }, 400);
    }

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    // ---- Prueba de posesión de la cuenta ------------------------------------
    // La partida mueve ELO, y aquí sí se puede exigir sin romper nada: es una
    // función NUEVA, solo la llaman clientes nuevos.
    const { data: player } = await supabase
      .from("public_players")
      .select("id, account_type, device_id, display_name")
      .eq("id", playerId)
      .maybeSingle();
    if (!player) return jsonResponse({ error: "player_not_found" }, 404);
    if (player.account_type === "free" && player.device_id !== deviceId) {
      return jsonResponse({ error: "device_id_invalido" }, 403);
    }

    const name = displayName || player.display_name || "—";
    const av = avatar || "Avatar_1";

    // ---- Rendirse y jugar contra un bot -------------------------------------
    if (forceBot) {
      return await assignBot(supabase, playerId, language);
    }

    // ---- Aceptar una oferta de formato cruzado ------------------------------
    // Va antes que la búsqueda normal: el jugador ya ha elegido rival, no hay
    // nada que buscar. Si el rival ya no está, `gone` y el cliente sigue.
    const acceptRivalId = body.acceptRivalId;
    if (acceptRivalId) {
      // El propio id emparejaría al jugador consigo mismo: su fila de la cola
      // existe y está sin emparejar, así que accept_cross_format la daría por
      // buena y montaría una sala de uno.
      if (!UUID_RE.test(acceptRivalId) || acceptRivalId === playerId) {
        return jsonResponse({ error: "rival_id_invalido" }, 400);
      }
      return await acceptCrossFormat(supabase, playerId, acceptRivalId, name, av);
    }

    // ---- Buscar rival humano -------------------------------------------------
    const excludeIds = Array.isArray(body.excludeIds)
      ? body.excludeIds.filter((id) => typeof id === "string" && UUID_RE.test(id))
      : [];

    const { data: rows, error } = await supabase.rpc("find_match", {
      p_player: playerId,
      p_language: language,
      p_board_size: boardSize,
      p_rounds: rounds,
      p_display_name: name,
      p_avatar: av,
      p_exclude: excludeIds,
    });
    if (error) {
      console.error("find_match error:", error);
      return jsonResponse({ error: "matchmaking_failed", detail: error.message }, 500);
    }

    const r = Array.isArray(rows) ? rows[0] : rows;
    if (!r) return jsonResponse({ status: "waiting", waitedSeconds: 0 });

    if (r.status === "matched") {
      return jsonResponse({
        status: "matched",
        roomCode: r.room_code,
        isHost: r.is_host,
        boardSize,
        rounds,
        opponent: {
          playerId: r.opponent_id,
          username: r.opponent_name,
          avatar: r.opponent_avatar,
          elo: r.opponent_elo,
        },
      });
    }

    const waited = Number(r.waited_seconds ?? 0);

    // Nadie en su formato, pero hay un humano esperando en otro. Se propone y
    // decide el jugador. Va ANTES del relevo del bot a propósito: teniendo a
    // alguien de carne y hueso al lado, meter una máquina sin preguntar es lo
    // último que queremos.
    if (r.status === "offer") {
      return jsonResponse({
        status: "offer",
        waitedSeconds: waited,
        opponent: {
          playerId: r.opponent_id,
          username: r.opponent_name,
          avatar: r.opponent_avatar,
          elo: r.opponent_elo,
        },
        offer: {
          boardSize: r.offer_board_size,
          rounds: r.offer_rounds,
        },
      });
    }

    // Nadie todavía. A los 8 s, bot... salvo que haya una oferta viva sobre este
    // jugador (on_hold): alguien está decidiendo si se pasa a su partida y no
    // podemos arrancárselo con un bot. El hold caduca solo en el servidor
    // (mm_offer_hold_seconds), así que este jugador retomará su curso —bot
    // incluido— en cuanto la decisión se resuelva o expire.
    if (waited >= BOT_FALLBACK_SECONDS && !r.on_hold) {
      return await assignBot(supabase, playerId, language);
    }

    // onHold viaja al cliente: mientras estemos reservados, su propio relevo de
    // bot (a los 12 s, y el de tras un error) tampoco debe dispararse — ese va
    // por pick_bot directo y se saltaría esta protección del servidor.
    return jsonResponse({
      status: "waiting",
      waitedSeconds: waited,
      onHold: !!r.on_hold,
    });
  } catch (e) {
    console.error("find-match error:", e);
    return jsonResponse({ error: String(e) }, 500);
  }
});

/**
 * El jugador acepta jugar el formato de un rival que ya estaba esperando. La
 * sala sale en EL FORMATO DEL RIVAL — es lo que se le ha enseñado y lo que ha
 * aceptado. El que esperaba juega lo que pidió y no se entera de nada.
 */
async function acceptCrossFormat(
  supabase: any,
  playerId: string,
  rivalId: string,
  name: string,
  avatar: string,
): Promise<Response> {
  const { data: rows, error } = await supabase.rpc("accept_cross_format", {
    p_player: playerId,
    p_rival: rivalId,
    p_display_name: name,
    p_avatar: avatar,
  });
  if (error) {
    console.error("accept_cross_format error:", error);
    return jsonResponse({ error: "matchmaking_failed", detail: error.message }, 500);
  }

  const r = Array.isArray(rows) ? rows[0] : rows;

  // El rival voló entre que se le enseñó la oferta y que se aceptó. No es un
  // error: el cliente vuelve a buscar.
  if (!r || r.status !== "matched") {
    return jsonResponse({ status: "gone" });
  }

  return jsonResponse({
    status: "matched",
    roomCode: r.room_code,
    isHost: r.is_host,
    boardSize: r.board_size,
    rounds: r.total_rounds,
    opponent: {
      playerId: r.opponent_id,
      username: r.opponent_name,
      avatar: r.opponent_avatar,
      elo: r.opponent_elo,
    },
  });
}

/** Saca al jugador de la cola y le asigna un bot cercano a su ELO. */
async function assignBot(supabase: any, playerId: string, language: string): Promise<Response> {
  await supabase.rpc("cancel_match", { p_player: playerId });

  const { data: rows, error } = await supabase.rpc("pick_bot", {
    p_player: playerId,
    p_language: language,
  });
  if (error) {
    console.error("pick_bot error:", error);
    return jsonResponse({ error: "bot_unavailable", detail: error.message }, 500);
  }

  const b = Array.isArray(rows) ? rows[0] : rows;
  if (!b) return jsonResponse({ error: "bot_unavailable" }, 500);

  return jsonResponse({
    status: "bot",
    bot: {
      botId: b.bot_id,
      username: b.display_name,
      avatar: b.avatar,
      level: b.level,
      elo: b.bot_elo,
      isForeign: b.is_foreign,
    },
  });
}
