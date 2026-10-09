import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { hasPremiumBenefits } from "../_shared/premium.ts";

// ============================================================================
// create-custom-league
// Sólo cuentas premium pueden crear ligas. La auth viene en el header
// Authorization (JWT de Supabase Auth — sólo premium tienen sesión).
// Se genera un código único de 6 caracteres y se inserta tanto en
// `custom_leagues` como una fila en `custom_league_members` con el creator.
// ============================================================================

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

const ALPHABET = "ABCDEFGHIJKLMNPQRSTUVWXYZ23456789"; // sin O/0/I/1
const CODE_LEN = 6;

function generateCode(): string {
  let out = "";
  for (let i = 0; i < CODE_LEN; i++) {
    out += ALPHABET[Math.floor(Math.random() * ALPHABET.length)];
  }
  return out;
}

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
    const name = (body.name ?? "").toString().trim();
    const language = (body.language ?? "es").toString();
    const durationDays = Number(body.duration_days ?? 14);
    const maxPlayers = Number(body.max_players ?? 20);
    const fallbackPlayerId = (body.player_id ?? "").toString().trim();
    const fallbackDeviceId = (body.device_id ?? "").toString().trim();

    if (name.length < 3 || name.length > 40) return bad("invalid_name");
    if (![7, 14, 30].includes(durationDays))   return bad("invalid_duration");
    if (maxPlayers < 2 || maxPlayers > 50)     return bad("invalid_max_players");

    const admin = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    // ── Resolver el creador ────────────────────────────────────────────────
    // 1) Si hay JWT (premium real con Google/Email OTP), usar getUser y
    //    buscar el player por auth_user_id.
    // 2) Si no hay JWT pero sí player_id+device_id en body (modo promo dev,
    //    o cuando el cliente premium aún no ha completado el OAuth flow),
    //    autenticamos por device_id y exigimos account_type='premium'.
    let player: { id: string; account_type: string; created_at: string | null } | null = null;

    const authHeader = req.headers.get("Authorization");
    // Distinguir un Bearer real de auth-user del anon key fijo. Heurística
    // simple: el Authorization "Bearer eyJ..." con anon key se ignora.
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
    const hasUserAuth = !!authHeader &&
      !authHeader.includes(anonKey);

    if (hasUserAuth) {
      const userClient = createClient(
        Deno.env.get("SUPABASE_URL")!,
        anonKey,
        { global: { headers: { Authorization: authHeader! } } },
      );
      const { data: { user } } = await userClient.auth.getUser();
      if (user) {
        const { data: row } = await admin
          .from("public_players")
          .select("id, account_type, created_at")
          .eq("auth_user_id", user.id)
          .maybeSingle();
        if (row) player = row as typeof player;
      }
    }

    // Fallback player_id + device_id (modo dev/promo)
    if (!player && fallbackPlayerId && fallbackDeviceId) {
      const { data: row } = await admin
        .from("public_players")
        .select("id, account_type, device_id, created_at")
        .eq("id", fallbackPlayerId)
        .maybeSingle();
      if (row && row.device_id === fallbackDeviceId) {
        player = {
          id: row.id as string,
          account_type: row.account_type as string,
          created_at: row.created_at as string | null,
        };
      }
    }

    if (!player) return bad("invalid_token", 401);
    // Premium de pago o promoción (alta antes del 1-ene-2027 = de por vida).
    if (!hasPremiumBenefits(player.account_type, player.created_at)) return bad("not_premium", 403);

    // Generar código único (reintentos por si colisiona)
    let code = "";
    for (let attempt = 0; attempt < 6; attempt++) {
      code = generateCode();
      const { data: existing } = await admin
        .from("custom_leagues")
        .select("code")
        .eq("code", code)
        .maybeSingle();
      if (!existing) break;
      code = "";
    }
    if (!code) return bad("code_generation_failed", 500);

    const startsAt = new Date();
    const endsAt = new Date(Date.now() + durationDays * 24 * 60 * 60 * 1000);
    const isoDate = (d: Date) => d.toISOString().slice(0, 10);

    // Insertar la liga
    const { data: league, error: leagueErr } = await admin
      .from("custom_leagues")
      .insert({
        code,
        creator_id:  player.id,
        name,
        language,
        starts_at:   isoDate(startsAt),
        ends_at:     isoDate(endsAt),
        max_players: maxPlayers,
      })
      .select()
      .single();

    if (leagueErr) throw leagueErr;

    // Insertar al creador como primer miembro
    const { error: memberErr } = await admin
      .from("custom_league_members")
      .insert({
        league_code:  code,
        player_id:    player.id,
        league_score: 0,
      });

    if (memberErr) {
      // Rollback manual de la liga si el insert del miembro falla
      await admin.from("custom_leagues").delete().eq("code", code);
      throw memberErr;
    }

    return new Response(
      JSON.stringify({ ok: true, code, league }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (e) {
    console.error("create-custom-league error:", e);
    return new Response(
      JSON.stringify({ ok: false, error: String(e) }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 500 },
    );
  }
});
