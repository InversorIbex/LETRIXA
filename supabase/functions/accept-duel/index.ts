// accept-duel
// ============================================================================
// El rival abre el enlace de un duelo. Valida caducidad y plazas libres,
// ocupa la plaza de rival (o devuelve el reto si es el propio creador) y
// entrega el tablero + objetivo para jugar.
// ============================================================================

// deno-lint-ignore-file no-explicit-any
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { corsHeaders, jsonResponse } from "../_shared/cors.ts";

interface AcceptBody {
  duelId?: string;
  playerId?: string;
  username?: string;
}

/**
 * Garantiza que el jugador exista en public_players. En el flujo normal el
 * jugador ya está registrado (register-free-player le asignó el UUID). Esto
 * es una red de seguridad para enlaces abiertos en frío.
 */
async function ensurePlayer(
  supabase: any,
  playerId: string,
  username: string,
): Promise<boolean> {
  const { data: existing } = await supabase
    .from("public_players")
    .select("id")
    .eq("id", playerId)
    .maybeSingle();
  if (existing) return true;

  // No existe: intento de alta mínima. display_name es UNIQUE → si choca,
  // reintento con un sufijo aleatorio corto.
  const base = (username && username.trim()) ? username.trim().slice(0, 20) : "Player";
  for (let attempt = 0; attempt < 3; attempt++) {
    const name = attempt === 0 ? base : `${base}-${Math.random().toString(36).slice(2, 6)}`;
    const { error } = await supabase.from("public_players").insert({
      id: playerId,
      display_name: name,
      account_type: "free",
    });
    if (!error) return true;
    if ((error as any).code !== "23505") {
      console.error("ensurePlayer insert error:", error);
      return false;
    }
  }
  return false;
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const body: AcceptBody = await req.json().catch(() => ({}));
    const { duelId, playerId, username } = body;

    if (!duelId || !playerId) {
      return jsonResponse({ error: "duelId y playerId son requeridos" }, 400);
    }

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    // ---- 1. Leer el duelo ---------------------------------------------------
    // board_words ya no se usa en duelos nuevos (rival valida con dict local).
    // Lo seguimos seleccionando para retrocompatibilidad con duelos antiguos.
    const { data: duel, error: duelErr } = await supabase
      .from("duels")
      .select("id, creator_id, language, board_letters, board_words, time_limit_seconds, status, expires_at")
      .eq("id", duelId)
      .maybeSingle();

    if (duelErr || !duel) {
      return jsonResponse({ error: "not_found" }, 404);
    }

    const isExpired = duel.status === "expired" ||
      new Date(duel.expires_at).getTime() < Date.now();
    if (isExpired && duel.status === "active") {
      await supabase.from("duels").update({ status: "expired" }).eq("id", duelId);
    }
    if (isExpired || duel.status === "expired") {
      return jsonResponse({ error: "expired" }, 200);
    }

    // ---- Cargar la fila del creador (para creatorScore/creatorUsername) -----
    const { data: creatorPart } = await supabase
      .from("duel_participants")
      .select("score")
      .eq("duel_id", duelId)
      .eq("player_id", duel.creator_id)
      .maybeSingle();

    const { data: creatorPlayer } = await supabase
      .from("public_players")
      .select("display_name")
      .eq("id", duel.creator_id)
      .maybeSingle();

    const duelPayload = {
      id: duel.id,
      language: duel.language,
      boardLetters: duel.board_letters,
      // boardWords solo va en duelos antiguos (legacy). Los nuevos llegan
      // null y el cliente cae a su dict local.
      boardWords: duel.board_words,
      timeLimitSeconds: duel.time_limit_seconds,
    };
    const creatorScore = (creatorPart?.score as number) ?? 0;
    const creatorUsername = (creatorPlayer?.display_name as string) ?? "—";

    // ---- 2. ¿Es el propio creador? Puede ver su reto ------------------------
    if (playerId === duel.creator_id) {
      return jsonResponse({
        duel: duelPayload,
        creatorScore,
        creatorUsername,
        isCreator: true,
      });
    }

    // ---- Leer todos los participantes ---------------------------------------
    const { data: participants } = await supabase
      .from("duel_participants")
      .select("player_id, is_creator, status")
      .eq("duel_id", duelId);

    const myRow = (participants ?? []).find((p: any) => p.player_id === playerId);
    const otherRival = (participants ?? []).find(
      (p: any) => !p.is_creator && p.player_id !== playerId,
    );

    // ---- 3. Plaza de rival ya ocupada por OTRO jugador (duelo 1v1) ----------
    if (otherRival && !myRow) {
      return jsonResponse({
        error: "full",
        creatorId: duel.creator_id,
        creatorUsername,
        language: duel.language,
      }, 200);
    }

    // ---- 4. ¿Ya jugué este duelo? ------------------------------------------
    if (myRow && myRow.status === "completed") {
      return jsonResponse({ error: "already_played" }, 200);
    }

    // ---- 5. Asegurar que el jugador existe y crear/actualizar su plaza ------
    if (!myRow) {
      const ok = await ensurePlayer(supabase, playerId, username ?? "");
      if (!ok) {
        return jsonResponse({ error: "player_registration_failed" }, 500);
      }
      const { error: insErr } = await supabase.from("duel_participants").insert({
        duel_id: duelId,
        player_id: playerId,
        is_creator: false,
        status: "playing",
      });
      if (insErr) {
        // Posible carrera: otro jugador ocupó la plaza entre el check y el insert.
        if ((insErr as any).code === "23505") {
          return jsonResponse({
            error: "full",
            creatorId: duel.creator_id,
            creatorUsername,
            language: duel.language,
          }, 200);
        }
        console.error("accept-duel participant insert error:", insErr);
        return jsonResponse({ error: "persist_failed", detail: insErr.message }, 500);
      }
    } else if (myRow.status === "invited") {
      await supabase
        .from("duel_participants")
        .update({ status: "playing" })
        .eq("duel_id", duelId)
        .eq("player_id", playerId);
    }

    // ---- 6. Entregar tablero + objetivo -------------------------------------
    return jsonResponse({
      duel: duelPayload,
      creatorScore,
      creatorUsername,
      isCreator: false,
    });
  } catch (e) {
    console.error("accept-duel error:", e);
    return jsonResponse({ error: String(e) }, 500);
  }
});
