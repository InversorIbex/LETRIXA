// get-my-duels
// ============================================================================
// Devuelve la bandeja de duelos del jugador en tres listas:
//   received → retos que otros le lanzaron y no ha terminado
//   sent     → retos que él lanzó y siguen abiertos (o caducados)
//   history  → duelos terminados
// ============================================================================

// deno-lint-ignore-file no-explicit-any
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { corsHeaders, jsonResponse } from "../_shared/cors.ts";

// Mismo dominio que create-duel: la ruta web del reto es /duel/<id>.
// Se reutiliza para devolver shareUrl en los duelos enviados que aún no
// tienen rival, para que el creador pueda volver a compartir desde la bandeja.
// www.letrixa.app: host verificado del App Link (ver create-duel/index.ts).
const WEB_BASE_URL = Deno.env.get("DUEL_WEB_BASE_URL") ?? "https://www.letrixa.app";

interface MyDuelsBody {
  playerId?: string;
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const body: MyDuelsBody = await req.json().catch(() => ({}));
    const { playerId } = body;

    if (!playerId) {
      return jsonResponse({ error: "playerId es requerido" }, 400);
    }

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    // ---- Duelos en los que participa el jugador -----------------------------
    const { data: myParts } = await supabase
      .from("duel_participants")
      .select("duel_id, is_creator, status, score")
      .eq("player_id", playerId);

    const duelIds = (myParts ?? []).map((p: any) => p.duel_id);
    if (duelIds.length === 0) {
      return jsonResponse({ received: [], sent: [], history: [] });
    }

    const { data: duels } = await supabase
      .from("duels")
      .select("id, language, status, created_at, expires_at, creator_id, rematch_of")
      .in("id", duelIds);

    const { data: allParts } = await supabase
      .from("duel_participants")
      .select("duel_id, player_id, is_creator, status, score, words_found")
      .in("duel_id", duelIds);

    // Nombres de todos los jugadores implicados.
    const playerIds = [...new Set((allParts ?? []).map((p: any) => p.player_id))];
    const { data: players } = await supabase
      .from("public_players")
      .select("id, display_name")
      .in("id", playerIds);
    const names = new Map<string, string>();
    for (const p of players ?? []) names.set(p.id, p.display_name);

    const partsByDuel = new Map<string, any[]>();
    for (const p of allParts ?? []) {
      const arr = partsByDuel.get(p.duel_id) ?? [];
      arr.push(p);
      partsByDuel.set(p.duel_id, arr);
    }

    const now = Date.now();
    const received: any[] = [];
    const sent: any[] = [];
    const history: any[] = [];

    for (const d of duels ?? []) {
      const parts = partsByDuel.get(d.id) ?? [];
      const creatorPart = parts.find((p: any) => p.is_creator);
      const rivalPart = parts.find((p: any) => !p.is_creator);
      const myPart = parts.find((p: any) => p.player_id === playerId);
      if (!myPart) continue;

      const viewerIsCreator = !!myPart.is_creator;
      const expired = d.status === "expired" ||
        new Date(d.expires_at).getTime() < now;
      const status = (d.status === "active" && expired) ? "expired" : d.status;

      const creatorScore = creatorPart?.score ?? null;
      const opponentScore = rivalPart?.score ?? null;
      const creatorUsername = creatorPart ? (names.get(creatorPart.player_id) ?? "—") : "—";
      const opponentUsername = rivalPart ? (names.get(rivalPart.player_id) ?? "—") : null;

      // Resultado desde la perspectiva del jugador (solo historial).
      let result: string | null = null;
      if (d.status === "completed") {
        const myScore = viewerIsCreator ? (creatorScore ?? 0) : (opponentScore ?? 0);
        const otherScore = viewerIsCreator ? (opponentScore ?? 0) : (creatorScore ?? 0);
        result = myScore > otherScore ? "win" : myScore < otherScore ? "lose" : "draw";
      }

      const item: any = {
        id: d.id,
        language: d.language,
        status,
        createdAt: d.created_at,
        expiresAt: d.expires_at,
        creatorUsername,
        creatorScore,
        opponentUsername,
        opponentScore,
        viewerIsCreator,
        result,
        rematchOf: d.rematch_of,
      };

      // En el historial se incluyen las palabras de ambos jugadores para
      // poder mostrar "palabras que se te escaparon" en la vista de detalle.
      if (d.status === "completed") {
        item.creatorWords = creatorPart?.words_found ?? {};
        item.opponentWords = rivalPart?.words_found ?? {};
      }

      if (d.status === "completed") {
        history.push(item);
      } else if (viewerIsCreator) {
        // Reto que yo lancé y el rival aún no ha terminado (o caducado).
        // Si el rival aún no se ha unido y no ha caducado, exponemos shareUrl
        // para permitir volver a compartirlo desde la bandeja.
        if (!rivalPart && !expired) {
          item.shareUrl = `${WEB_BASE_URL}/duel/${d.id}`;
        }
        sent.push(item);
      } else if (myPart.status === "invited" || myPart.status === "playing") {
        received.push(item);
      }
    }

    // Orden: más recientes primero.
    const byCreated = (a: any, b: any) =>
      new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime();
    received.sort(byCreated);
    sent.sort(byCreated);
    history.sort(byCreated);

    // Stats agregadas del jugador (para evaluar logros de duelo en cliente).
    const { data: me } = await supabase
      .from("public_players")
      .select(
        "duel_wins, duel_losses, duel_draws, duel_win_streak, duel_best_streak, duels_created",
      )
      .eq("id", playerId)
      .maybeSingle();

    const stats = {
      duelWins: me?.duel_wins ?? 0,
      duelLosses: me?.duel_losses ?? 0,
      duelDraws: me?.duel_draws ?? 0,
      duelWinStreak: me?.duel_win_streak ?? 0,
      duelBestStreak: me?.duel_best_streak ?? 0,
      duelsCreated: me?.duels_created ?? 0,
    };

    return jsonResponse({ received, sent, history, stats });
  } catch (e) {
    console.error("get-my-duels error:", e);
    return jsonResponse({ error: String(e) }, 500);
  }
});
