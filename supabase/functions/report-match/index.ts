// report-match
// ============================================================================
// Cierra una partida del multijugador y aplica el ELO. Dos modos:
//
//   • TIEMPO REAL (roomCode): el servidor NO se fía del marcador del cliente.
//     Suma él mismo las palabras que ya están en `player_words` con la fórmula
//     oficial (record_realtime_match, migración 033). Los dos clientes llaman al
//     terminar; solo el primero registra (idempotente por sala).
//
//   • BOT (botId): la partida se juega en local, así que el marcador es lo único
//     que hay. Por eso pesa la mitad (K=16) y no sube del techo de Oro — ver
//     elo_bot_ceiling en la 032.
// ============================================================================

// deno-lint-ignore-file no-explicit-any
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { corsHeaders, jsonResponse } from "../_shared/cors.ts";

interface Body {
  playerId?: string;
  deviceId?: string;
  /** Modo tiempo real. */
  roomCode?: string;
  /** Modo bot. */
  botId?: string;
  botElo?: number;
  language?: string;
  boardSize?: number;
  myScore?: number;
  botScore?: number;
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const body: Body = await req.json().catch(() => ({}));
    const { playerId, deviceId, roomCode, botId, language } = body;

    if (!playerId) return jsonResponse({ error: "playerId requerido" }, 400);
    if (!roomCode && !botId) {
      return jsonResponse({ error: "roomCode o botId son requeridos" }, 400);
    }

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    const { data: player } = await supabase
      .from("public_players")
      .select("id, account_type, device_id")
      .eq("id", playerId)
      .maybeSingle();
    if (!player) return jsonResponse({ error: "player_not_found" }, 404);
    if (player.account_type === "free" && player.device_id !== deviceId) {
      return jsonResponse({ error: "device_id_invalido" }, 403);
    }

    // ---- Tiempo real: el servidor calcula el marcador ------------------------
    if (roomCode) {
      const { data: rows, error } = await supabase.rpc("record_realtime_match", {
        p_room_code: roomCode,
      });
      if (error) {
        console.error("record_realtime_match error:", error);
        return jsonResponse({ error: "record_failed", detail: error.message }, 500);
      }

      const m = Array.isArray(rows) ? rows[0] : rows;
      // Sala ya limpiada o sin dos jugadores públicos: no hay partida que puntuar.
      if (!m) return jsonResponse({ recorded: false, elo: null, eloDelta: 0 });

      // El lado A es SIEMPRE el anfitrión (así lo fija record_realtime_match).
      const { data: hostRow } = await supabase
        .from("room_players")
        .select("player_id")
        .eq("room_code", roomCode)
        .eq("is_host", true)
        .maybeSingle();
      const iAmHost = hostRow?.player_id === playerId;

      return jsonResponse({
        recorded: true,
        elo: Number(iAmHost ? m.elo_a_after : m.elo_b_after),
        eloDelta: Number(iAmHost ? m.elo_a_delta : m.elo_b_delta) || 0,
        rated: Boolean(m.elo_applied),
      });
    }

    // ---- Bot: partida local, el marcador viene del cliente --------------------
    const myScore = Math.max(0, Math.floor(Number(body.myScore ?? 0)));
    const botScore = Math.max(0, Math.floor(Number(body.botScore ?? 0)));
    const botElo = Math.max(100, Math.floor(Number(body.botElo ?? 1000)));
    const boardSize = Number.isFinite(body.boardSize) ? Math.floor(body.boardSize as number) : 4;

    const { data: bot } = await supabase
      .from("bot_profiles")
      .select("id")
      .eq("id", botId!)
      .maybeSingle();
    if (!bot) return jsonResponse({ error: "bot_not_found" }, 404);

    const { data: rows, error } = await supabase.rpc("record_match", {
      p_kind: "bot",
      p_language: language ?? "es",
      p_player_a: playerId,
      p_score_a: myScore,
      p_score_b: botScore,
      p_bot_id: botId,
      p_bot_elo: botElo,
      p_board_size: boardSize,
    });
    if (error) {
      console.error("record_match (bot) error:", error);
      return jsonResponse({ error: "record_failed", detail: error.message }, 500);
    }

    const m = Array.isArray(rows) ? rows[0] : rows;
    return jsonResponse({
      recorded: true,
      elo: Number(m?.elo_a_after ?? 1000),
      eloDelta: Number(m?.elo_a_delta ?? 0),
      rated: Boolean(m?.elo_applied),
    });
  } catch (e) {
    console.error("report-match error:", e);
    return jsonResponse({ error: String(e) }, 500);
  }
});
