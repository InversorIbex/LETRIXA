import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    // Esta función requiere que el usuario esté autenticado
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return new Response(
        JSON.stringify({ ok: false, error: "no_auth_header" }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 401 }
      );
    }

    // Crear cliente con el JWT del usuario (para verificar identidad)
    const userClient = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_ANON_KEY")!,
      { global: { headers: { Authorization: authHeader } } }
    );

    const { data: { user }, error: userError } = await userClient.auth.getUser();
    if (userError || !user) {
      return new Response(
        JSON.stringify({ ok: false, error: "invalid_token" }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 401 }
      );
    }

    const body = await req.json();
    const { player_id, device_id, display_name, avatar, language } = body;

    if (!player_id || !device_id) {
      return new Response(
        JSON.stringify({ ok: false, error: "player_id y device_id requeridos" }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 400 }
      );
    }

    // Usar service_role para las operaciones de DB
    const adminClient = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );

    // 1. Vincular public_player con auth_user_id
    const { data: linkResult, error: linkError } = await adminClient.rpc(
      "link_player_to_auth",
      {
        p_player_id:    player_id,
        p_auth_user_id: user.id,
        p_device_id:    device_id,
      }
    );

    if (linkError) throw linkError;
    if (!linkResult?.ok) {
      return new Response(
        JSON.stringify({ ok: false, error: linkResult?.error }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 409 }
      );
    }

    // 2. Upsert en profiles SOLO con identidad (contenedor de backup de datos).
    //    ⚠️ NO se marca premium aquí: vincular cuenta NO concede premium. El
    //    premium se concede únicamente con la compra verificada de Google Play
    //    (validate-google-play-receipt → public_players.account_type).
    //    Si solo se re-ató el jugador a un móvil nuevo (cuenta ya vinculada,
    //    migración 050) el perfil ya existe y el cliente no manda identidad:
    //    no lo pisamos con valores por defecto.
    if (!linkResult.relinked) {
      const { error: profileError } = await adminClient
        .from("profiles")
        .upsert({
          id:         user.id,
          name:       display_name,
          avatar:     avatar ?? "avatar_1",
          language:   language ?? "es",
          updated_at: new Date().toISOString(),
        });

      if (profileError) {
        console.error("profiles upsert error:", profileError);
        // No es fatal — public_players ya está actualizado
      }
    }

    return new Response(
      JSON.stringify({
        ok:           true,
        auth_user_id: user.id,
        player_id,             // el player_id NO cambia
      }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );

  } catch (e) {
    console.error("link-premium-account error:", e);
    return new Response(
      JSON.stringify({ ok: false, error: String(e) }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 500 }
    );
  }
});
