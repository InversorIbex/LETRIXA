import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

// ============================================================================
// join-custom-league
// Cualquier jugador (free o premium) puede unirse con un código.
// Si el header Authorization viene → premium → resolvemos el player_id
// desde public_players.auth_user_id.
// Si no viene → free → exigimos `player_id` en el body.
// ============================================================================

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

function bad(error: string, status = 400) {
  return new Response(
    JSON.stringify({ ok: false, error }),
    { headers: { ...corsHeaders, "Content-Type": "application/json" }, status },
  );
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const body = await req.json().catch(() => ({}));
    const code = (body.code ?? "").toString().trim().toUpperCase();
    if (code.length !== 6) return bad("invalid_code");

    const admin = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    // Resolver el player_id que se va a unir
    let playerId: string | null = null;
    const authHeader = req.headers.get("Authorization");

    if (authHeader) {
      const userClient = createClient(
        Deno.env.get("SUPABASE_URL")!,
        Deno.env.get("SUPABASE_ANON_KEY")!,
        { global: { headers: { Authorization: authHeader } } },
      );
      const { data: { user } } = await userClient.auth.getUser();
      if (user) {
        const { data: player } = await admin
          .from("public_players")
          .select("id")
          .eq("auth_user_id", user.id)
          .maybeSingle();
        if (player) playerId = player.id as string;
      }
    }

    // Fallback para cuentas free — confiamos en el player_id local
    if (!playerId) {
      const bodyPlayerId = (body.player_id ?? "").toString().trim();
      if (!bodyPlayerId) return bad("missing_player_id", 401);
      // Verificar que el player existe
      const { data: player } = await admin
        .from("public_players")
        .select("id")
        .eq("id", bodyPlayerId)
        .maybeSingle();
      if (!player) return bad("player_not_found", 404);
      playerId = player.id as string;
    }

    // Cargar la liga y validar
    const { data: league, error: leagueErr } = await admin
      .from("custom_leagues")
      .select()
      .eq("code", code)
      .maybeSingle();

    if (leagueErr) throw leagueErr;
    if (!league) return bad("league_not_found", 404);
    if (league.is_finished) return bad("league_finished", 410);

    const today = new Date().toISOString().slice(0, 10);
    if ((league.ends_at as string) < today) {
      return bad("league_expired", 410);
    }

    // ¿Ya soy miembro?
    const { data: alreadyMember } = await admin
      .from("custom_league_members")
      .select("league_code")
      .eq("league_code", code)
      .eq("player_id", playerId)
      .maybeSingle();

    if (alreadyMember) {
      return new Response(
        JSON.stringify({ ok: true, league, already_member: true }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // Verificar capacidad
    const { count } = await admin
      .from("custom_league_members")
      .select("league_code", { count: "exact", head: true })
      .eq("league_code", code);

    if ((count ?? 0) >= (league.max_players as number)) {
      return bad("league_full", 409);
    }

    // Insertar miembro
    const { error: insertErr } = await admin
      .from("custom_league_members")
      .insert({
        league_code:  code,
        player_id:    playerId,
        league_score: 0,
      });

    if (insertErr) throw insertErr;

    return new Response(
      JSON.stringify({ ok: true, league, already_member: false }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (e) {
    console.error("join-custom-league error:", e);
    return new Response(
      JSON.stringify({ ok: false, error: String(e) }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 500 },
    );
  }
});
