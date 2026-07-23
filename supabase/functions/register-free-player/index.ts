import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

// Genera sufijo de 3 caracteres: 2 dígitos + 1 letra en orden aleatorio
// Ejemplos: "3K7", "K37", "73K", "7K3", "37K", "K73"
function generateSuffix(): string {
  const digits = () => Math.floor(Math.random() * 10).toString();
  const letter = () => "ABCDEFGHJKLMNPQRSTUVWXYZ"[Math.floor(Math.random() * 23)];
  // Excluimos I, O para evitar confusión con 1, 0

  const d1 = digits();
  const d2 = digits();
  const l = letter();
  const parts = [d1, d2, l];

  // Orden aleatorio
  for (let i = parts.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [parts[i], parts[j]] = [parts[j], parts[i]];
  }

  return parts.join("");
}

// Máximo de CREACIONES de cuenta nuevas por IP y hora (anti-spam). La
// recuperación de un registro existente por device_id no cuenta. Generoso para
// no bloquear NAT de operadora.
const MAX_REGISTRATIONS_PER_HOUR = 20;

async function sha256Hex(input: string): Promise<string> {
  const buf = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(input));
  return Array.from(new Uint8Array(buf))
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const { base_name, device_id, language, force_new, avatar } = await req.json();

    // Validación server-side del base_name
    if (!base_name || typeof base_name !== "string") {
      return new Response(
        JSON.stringify({ error: "base_name requerido" }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 400 }
      );
    }

    const clean = base_name.toUpperCase().trim();

    // 4-8 chars, empieza por letra, solo A-Z y 0-9
    if (!/^[A-Z][A-Z0-9]{3,7}$/.test(clean)) {
      return new Response(
        JSON.stringify({ error: "nombre_invalido" }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 400 }
      );
    }

    if (!device_id || typeof device_id !== "string") {
      return new Response(
        JSON.stringify({ error: "device_id requerido" }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 400 }
      );
    }

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );

    // Buscar si ya existe un registro con este device_id (re-registro mismo dispositivo)
    const { data: existing } = await supabase
      .from("public_players")
      .select("id, display_name")
      .eq("device_id", device_id)
      .eq("account_type", "free")
      .maybeSingle();

    if (existing && !force_new) {
      // Ya registrado en este dispositivo → devolver datos existentes
      return new Response(
        JSON.stringify({
          player_id: existing.id,
          display_name: existing.display_name,
          already_existed: true,
        }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Si force_new=true y había un registro previo, eliminarlo para crear uno nuevo
    if (existing && force_new) {
      await supabase
        .from("public_players")
        .delete()
        .eq("id", existing.id);
    }

    // ---- Rate-limit por IP: solo creaciones nuevas (la recuperación ya salió
    //      antes con un return). Cuenta los intentos de la última hora. ----
    const fwd = req.headers.get("x-forwarded-for") ?? "";
    const clientIp = fwd.split(",")[0].trim() || "unknown";
    const ipHash = await sha256Hex(clientIp);
    const sinceIso = new Date(Date.now() - 60 * 60 * 1000).toISOString();

    const { count: recentCount } = await supabase
      .from("registration_attempts")
      .select("id", { count: "exact", head: true })
      .eq("ip_hash", ipHash)
      .gte("created_at", sinceIso);

    if ((recentCount ?? 0) >= MAX_REGISTRATIONS_PER_HOUR) {
      return new Response(
        JSON.stringify({ error: "rate_limited", reason: "too_many_registrations" }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 429 }
      );
    }

    await supabase.from("registration_attempts").insert({ ip_hash: ipHash });

    // Generar display_name único con sufijo (hasta 10 intentos)
    let display_name = "";
    let inserted = false;

    for (let attempt = 0; attempt < 10; attempt++) {
      const suffix = generateSuffix();
      const candidate = `${clean}-${suffix}`;

      const { data: conflict } = await supabase
        .from("public_players")
        .select("id")
        .eq("display_name", candidate)
        .maybeSingle();

      if (!conflict) {
        display_name = candidate;
        inserted = true;
        break;
      }
    }

    if (!inserted) {
      return new Response(
        JSON.stringify({ error: "no_se_pudo_generar_nombre_unico" }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 409 }
      );
    }

    // Insertar en public_players
    const { data: newPlayer, error: insertError } = await supabase
      .from("public_players")
      .insert({
        display_name,
        account_type: "free",
        device_id,
        language: language ?? "es",
        // Avatar para la lista de amigos (ver migración 043). Si el cliente no
        // lo manda, la columna cae al DEFAULT 'Avatar_1'.
        ...(typeof avatar === "string" && avatar.length > 0 ? { avatar } : {}),
        last_played_at: new Date().toISOString(),
      })
      .select("id, display_name")
      .single();

    if (insertError) throw insertError;

    return new Response(
      JSON.stringify({
        player_id: newPlayer.id,
        display_name: newPlayer.display_name,
        already_existed: false,
      }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (e) {
    return new Response(
      JSON.stringify({ error: String(e) }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 500 }
    );
  }
});
