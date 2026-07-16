// create-duel
// ============================================================================
// Crea un duelo: guarda el tablero, registra al creador como participante
// (ya completado, con su puntuación) y devuelve el enlace para compartir.
//
// El rival juega con su diccionario local y la fórmula estándar de puntos:
// no se precomputa board_words server-side (el DFS sobre 600k palabras del
// dict español tardaba 10-25s en el cliente y bloqueaba la creación).
// ============================================================================

// deno-lint-ignore-file no-explicit-any
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { corsHeaders, jsonResponse } from "../_shared/cors.ts";

// Dominio web donde vive la ruta /duel/<id>. Sobreescribible por env.
// www.letrixa.app: host verificado del App Link (el apex redirige 308 y no
// dispararía la apertura de la app). letrixa.vercel.app sigue en el manifest
// para enlaces antiguos.
const WEB_BASE_URL = Deno.env.get("DUEL_WEB_BASE_URL") ?? "https://www.letrixa.app";

interface CreateBody {
  creatorId?: string;
  creatorUsername?: string;
  language?: string;
  boardLetters?: unknown;
  timeLimitSeconds?: number;
  creatorScore?: number;
  creatorWords?: unknown;
  rematchOf?: string | null;
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const body: CreateBody = await req.json().catch(() => ({}));
    const {
      creatorId,
      creatorUsername,
      language,
      boardLetters,
      timeLimitSeconds,
      creatorScore,
      creatorWords,
      rematchOf,
    } = body;

    // ---- Validación de input -------------------------------------------------
    if (!creatorId || !language || !boardLetters) {
      return jsonResponse(
        { error: "creatorId, language y boardLetters son requeridos" },
        400,
      );
    }
    const timeLimit = Number.isFinite(timeLimitSeconds) && (timeLimitSeconds as number) > 0
      ? Math.min(Math.floor(timeLimitSeconds as number), 600)
      : 90;
    const score = Number.isFinite(creatorScore) && (creatorScore as number) >= 0
      ? Math.floor(creatorScore as number)
      : 0;

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    // ---- Verificar que el creador existe ------------------------------------
    const { data: creator, error: creatorErr } = await supabase
      .from("public_players")
      .select("id")
      .eq("id", creatorId)
      .maybeSingle();

    if (creatorErr || !creator) {
      return jsonResponse({ error: "creator_not_found" }, 404);
    }

    // ---- Si es revancha, validar que el duelo padre existe ------------------
    let rematchOfId: string | null = null;
    if (rematchOf) {
      const { data: parent } = await supabase
        .from("duels")
        .select("id")
        .eq("id", rematchOf)
        .maybeSingle();
      rematchOfId = parent ? parent.id : null;
    }

    // ---- 1. Insertar el duelo -----------------------------------------------
    // board_words se mantiene en NULL: el rival valida con su dict local.
    const { data: duel, error: duelErr } = await supabase
      .from("duels")
      .insert({
        creator_id: creatorId,
        language,
        board_letters: boardLetters,
        time_limit_seconds: timeLimit,
        status: "active",
        rematch_of: rematchOfId,
      })
      .select("id")
      .single();

    if (duelErr || !duel) {
      console.error("create-duel insert error:", duelErr);
      return jsonResponse({ error: "persist_failed", detail: duelErr?.message }, 500);
    }

    // ---- 2. Registrar al creador como participante (ya completado) ----------
    const { error: partErr } = await supabase
      .from("duel_participants")
      .insert({
        duel_id: duel.id,
        player_id: creatorId,
        is_creator: true,
        status: "completed",
        score,
        words_found: creatorWords ?? {},
        finished_at: new Date().toISOString(),
      });

    if (partErr) {
      // Rollback del duelo para no dejar filas huérfanas.
      await supabase.from("duels").delete().eq("id", duel.id);
      console.error("create-duel participant error:", partErr);
      return jsonResponse({ error: "persist_failed", detail: partErr.message }, 500);
    }

    // ---- 3. Incrementar duels_created del creador ---------------------------
    const { error: rpcErr } = await supabase.rpc("increment_duels_created", {
      p_player_id: creatorId,
    });
    if (rpcErr) {
      // No es fatal: el duelo ya está creado. Solo se loggea.
      console.error("increment_duels_created error:", rpcErr);
    }

    // ---- 4. Devolver enlace para compartir ----------------------------------
    const shareUrl = `${WEB_BASE_URL}/duel/${duel.id}`;
    return jsonResponse({ duelId: duel.id, shareUrl });
  } catch (e) {
    console.error("create-duel error:", e);
    return jsonResponse({ error: String(e) }, 500);
  }
});
