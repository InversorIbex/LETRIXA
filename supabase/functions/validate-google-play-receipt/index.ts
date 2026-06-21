import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { create, getNumericDate } from "https://deno.land/x/djwt@v2.9.1/mod.ts";

// ============================================================================
// validate-google-play-receipt
//
// Verifica un purchaseToken contra la API de Google Play Developer y, si
// es válido y ha sido pagado, marca al jugador como premium.
//
// Variables de entorno requeridas en Supabase:
//   GOOGLE_PLAY_PACKAGE_NAME       — "com.letrixa.app"
//   GOOGLE_PLAY_SA_CLIENT_EMAIL    — email del service account de Google Cloud
//   GOOGLE_PLAY_SA_PRIVATE_KEY     — clave privada en formato PEM (con \n)
//
// Para obtenerlas:
//   1. Google Cloud Console → APIs & Services → habilitar
//      "Google Play Android Developer API".
//   2. Crear Service Account, descargar JSON. Copiar `client_email` y
//      `private_key`.
//   3. Google Play Console → API access → enlazar el service account y
//      darle permisos sobre tu app (Ver datos financieros + Gestionar
//      productos in-app).
//   4. supabase secrets set GOOGLE_PLAY_SA_CLIENT_EMAIL=...
//      supabase secrets set GOOGLE_PLAY_SA_PRIVATE_KEY="..." (con \n)
//      supabase secrets set GOOGLE_PLAY_PACKAGE_NAME=com.letrixa.app
// ============================================================================

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

// Máximo de dispositivos distintos que pueden activar una misma compra.
// Permite multi-dispositivo legítimo (móvil + tablet + alguno más) pero
// bloquea repartir una sola compra entre mucha gente.
const MAX_DEVICES = 5;

function bad(error: string, status = 400) {
  return new Response(
    JSON.stringify({ ok: false, error }),
    { headers: { ...corsHeaders, "Content-Type": "application/json" }, status },
  );
}

/// Convierte la PEM en un CryptoKey importable para djwt
async function importPrivateKey(pem: string): Promise<CryptoKey> {
  // La env var llega con literales "\n". Pasamos a saltos reales.
  const cleaned = pem.replace(/\\n/g, "\n");
  const b64 = cleaned
    .replace("-----BEGIN PRIVATE KEY-----", "")
    .replace("-----END PRIVATE KEY-----", "")
    .replace(/\s+/g, "");
  const der = Uint8Array.from(atob(b64), (c) => c.charCodeAt(0));
  return await crypto.subtle.importKey(
    "pkcs8",
    der.buffer,
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
}

/// Genera un access token OAuth2 firmando un JWT con la cuenta de
/// servicio (https://developers.google.com/identity/protocols/oauth2/service-account).
async function getGoogleAccessToken(): Promise<string> {
  const clientEmail = Deno.env.get("GOOGLE_PLAY_SA_CLIENT_EMAIL");
  const privateKey  = Deno.env.get("GOOGLE_PLAY_SA_PRIVATE_KEY");
  if (!clientEmail || !privateKey) {
    throw new Error("missing_google_play_credentials");
  }

  const key = await importPrivateKey(privateKey);

  const jwt = await create(
    { alg: "RS256", typ: "JWT" },
    {
      iss:   clientEmail,
      scope: "https://www.googleapis.com/auth/androidpublisher",
      aud:   "https://oauth2.googleapis.com/token",
      iat:   getNumericDate(0),
      exp:   getNumericDate(60 * 60),
    },
    key,
  );

  const tokenResp = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion:  jwt,
    }),
  });

  const tokenData = await tokenResp.json();
  if (!tokenResp.ok || !tokenData.access_token) {
    throw new Error(`oauth_failed: ${JSON.stringify(tokenData)}`);
  }
  return tokenData.access_token as string;
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const body = await req.json().catch(() => ({}));
    const productId     = (body.product_id ?? "").toString();
    const purchaseToken = (body.purchase_token ?? "").toString();
    const playerId      = (body.player_id ?? "").toString().trim();
    const deviceId      = (body.device_id ?? "").toString().trim();

    if (!productId)     return bad("missing_product_id");
    if (!purchaseToken) return bad("missing_purchase_token");
    if (!playerId)      return bad("missing_player_id");

    const packageName = Deno.env.get("GOOGLE_PLAY_PACKAGE_NAME") ?? "com.letrixa.app";

    // 1. Pedir token OAuth para Google Play Developer API
    let accessToken: string;
    try {
      accessToken = await getGoogleAccessToken();
    } catch (e) {
      console.error("getGoogleAccessToken:", e);
      return bad("oauth_failed", 500);
    }

    // 2. Llamar a purchases.products.get
    const url = `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${packageName}/purchases/products/${productId}/tokens/${purchaseToken}`;
    const playResp = await fetch(url, {
      headers: { Authorization: `Bearer ${accessToken}` },
    });
    const playData = await playResp.json();

    if (!playResp.ok) {
      console.error("Google Play API error:", playData);
      return bad("play_api_error", playResp.status);
    }

    // playData tiene:
    //   purchaseState: 0 = comprado, 1 = cancelado, 2 = pendiente
    //   acknowledgementState: 0 = no acked, 1 = acked
    //   consumptionState: 0 = no consumido, 1 = consumido
    if (playData.purchaseState !== 0) {
      return bad("not_purchased", 402);
    }

    // 3. Marcar premium en BD
    const admin = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    // Verificar que el player + device coinciden (anti-spoofing básico)
    const { data: player, error: playerErr } = await admin
      .from("public_players")
      .select("id, account_type, device_id")
      .eq("id", playerId)
      .maybeSingle();

    if (playerErr) throw playerErr;
    if (!player)   return bad("player_not_found", 404);
    if (deviceId && player.device_id && player.device_id !== deviceId) {
      return bad("device_mismatch", 403);
    }

    // 3b. Límite de dispositivos por compra (anti reparto masivo).
    // Clave estable de la compra = orderId de Google (corto y único). Cada
    // dispositivo distinto ocupa un "slot"; al superar MAX_DEVICES se rechaza
    // la activación en el dispositivo nuevo (los ya activos no se tocan).
    const orderId = (playData.orderId ?? purchaseToken).toString();
    const devKey  = (deviceId || player.device_id || playerId).toString();

    const { data: deviceRows, error: devErr } = await admin
      .from("premium_devices")
      .select("device_id")
      .eq("order_id", orderId);
    if (devErr) throw devErr;

    const alreadyRegistered =
      (deviceRows ?? []).some((r) => r.device_id === devKey);

    if (!alreadyRegistered) {
      if ((deviceRows ?? []).length >= MAX_DEVICES) {
        return bad("device_limit_reached", 403);
      }
      const { error: insErr } = await admin.from("premium_devices").insert({
        order_id:  orderId,
        device_id: devKey,
        player_id: playerId,
      });
      if (insErr) throw insErr;
    }

    if (player.account_type !== "premium") {
      const { error: updErr } = await admin
        .from("public_players")
        .update({ account_type: "premium" })
        .eq("id", playerId);
      if (updErr) throw updErr;
    }

    // 4. Acknowledge la compra en Google Play (recomendado en 3 días, si no
    //    Google reembolsa automáticamente).
    if (playData.acknowledgementState === 0) {
      const ackUrl = `${url}:acknowledge`;
      await fetch(ackUrl, {
        method: "POST",
        headers: {
          Authorization:  `Bearer ${accessToken}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({}),
      });
    }

    return new Response(
      JSON.stringify({ ok: true, premium: true }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (e) {
    console.error("validate-google-play-receipt error:", e);
    return new Response(
      JSON.stringify({ ok: false, error: String(e) }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 500 },
    );
  }
});
