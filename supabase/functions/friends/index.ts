// friends
// ============================================================================
// Todo lo de amigos en una sola función, con `action` en el cuerpo. Son
// operaciones pequeñas que comparten la misma comprobación de identidad; siete
// Edge Functions casi vacías serían siete despliegues que mantener.
//
// Acciones:
//   inviteLink   → { code, url }            enlace de invitación del jugador
//   accept       → { friend }               aceptar un enlace recibido
//   list         → { friends }              lista (ya ordenada por ELO)
//   remove       → { ok }                   deshacer la amistad
//   inviteToGame → { inviteId }             invitar a un amigo a una sala
//   gameInvites  → { invites }              invitaciones a partida pendientes
//   answerInvite → { roomCode }             aceptar/rechazar una invitación
//
// La amistad vive en UNA fila ordenada (ver migración 037), así que los dos
// lados ven siempre lo mismo: no hay dos estados que puedan divergir.
// ============================================================================

// deno-lint-ignore-file no-explicit-any
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { corsHeaders, jsonResponse } from "../_shared/cors.ts";

// Mismo host verificado del App Link que usa el Duelo (ver create-duel).
const WEB_BASE_URL = Deno.env.get("DUEL_WEB_BASE_URL") ?? "https://www.letrixa.app";

interface Body {
  action?: string;
  playerId?: string;
  deviceId?: string;
  code?: string;
  friendId?: string;
  roomCode?: string;
  inviteId?: string;
  accept?: boolean;
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const body: Body = await req.json().catch(() => ({}));
    const { action, playerId, deviceId } = body;

    if (!action || !playerId) {
      return jsonResponse({ error: "action y playerId son requeridos" }, 400);
    }

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    // ---- Prueba de posesión de la cuenta -----------------------------------
    // Añadir amigos y mandar invitaciones son acciones que tocan a OTRA persona:
    // exigimos lo mismo que en el emparejamiento (find-match).
    const { data: player } = await supabase
      .from("public_players")
      .select("id, account_type, device_id")
      .eq("id", playerId)
      .maybeSingle();

    if (!player) return jsonResponse({ error: "player_not_found" }, 404);
    if (player.account_type === "free" && player.device_id !== deviceId) {
      return jsonResponse({ error: "device_id_invalido" }, 403);
    }

    switch (action) {
      // ── Mi enlace de invitación ─────────────────────────────────────────
      case "inviteLink": {
        const { data, error } = await supabase.rpc("friend_invite_code", {
          p_player: playerId,
        });
        if (error) throw error;
        const code = String(data);
        return jsonResponse({ code, url: `${WEB_BASE_URL}/friend/${code}` });
      }

      // ── Aceptar un enlace ────────────────────────────────────────────────
      case "accept": {
        if (!body.code) return jsonResponse({ error: "code requerido" }, 400);

        const { data, error } = await supabase.rpc("accept_friend_invite", {
          p_player: playerId,
          p_code: body.code.toUpperCase(),
        });
        if (error) {
          // Errores esperables: enlace caducado/inexistente, o tu propio enlace.
          const msg = error.message ?? "";
          if (msg.includes("invite_not_found")) {
            return jsonResponse({ error: "invite_not_found" }, 404);
          }
          if (msg.includes("invite_self")) {
            return jsonResponse({ error: "invite_self" }, 400);
          }
          throw error;
        }

        const friend = Array.isArray(data) ? data[0] : data;
        return jsonResponse({ friend: friend ?? null });
      }

      // ── Lista de amigos (ordenada por ELO = ranking de amigos) ───────────
      case "list": {
        const { data, error } = await supabase.rpc("list_friends", {
          p_player: playerId,
        });
        if (error) throw error;
        return jsonResponse({ friends: data ?? [] });
      }

      // ── Dejar de ser amigos ──────────────────────────────────────────────
      case "remove": {
        if (!body.friendId) {
          return jsonResponse({ error: "friendId requerido" }, 400);
        }
        const { error } = await supabase.rpc("remove_friend", {
          p_player: playerId,
          p_friend: body.friendId,
        });
        if (error) throw error;
        return jsonResponse({ ok: true });
      }

      // ── Invitar a una sala en tiempo real ────────────────────────────────
      case "inviteToGame": {
        if (!body.friendId || !body.roomCode) {
          return jsonResponse({ error: "friendId y roomCode requeridos" }, 400);
        }
        const { data, error } = await supabase.rpc("invite_friend_to_game", {
          p_player: playerId,
          p_friend: body.friendId,
          p_room: body.roomCode,
        });
        if (error) {
          if ((error.message ?? "").includes("not_friends")) {
            return jsonResponse({ error: "not_friends" }, 403);
          }
          throw error;
        }
        return jsonResponse({ inviteId: data });
      }

      // ── Invitaciones a partida pendientes ────────────────────────────────
      case "gameInvites": {
        const { data, error } = await supabase.rpc("pending_game_invites", {
          p_player: playerId,
        });
        if (error) throw error;
        return jsonResponse({ invites: data ?? [] });
      }

      // ── Responder a una invitación ───────────────────────────────────────
      case "answerInvite": {
        if (!body.inviteId) {
          return jsonResponse({ error: "inviteId requerido" }, 400);
        }
        const { data, error } = await supabase.rpc("answer_game_invite", {
          p_player: playerId,
          p_invite: body.inviteId,
          p_accept: body.accept === true,
        });
        if (error) {
          if ((error.message ?? "").includes("invite_not_found")) {
            return jsonResponse({ error: "invite_not_found" }, 404);
          }
          throw error;
        }
        return jsonResponse({ roomCode: data ?? null });
      }

      default:
        return jsonResponse({ error: "action_desconocida" }, 400);
    }
  } catch (e) {
    console.error("friends error:", e);
    return jsonResponse({ error: String(e) }, 500);
  }
});
