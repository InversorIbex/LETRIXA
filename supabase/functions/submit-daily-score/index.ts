// submit-daily-score
// ============================================================================
// Hardened version. Anti-cheat strategy:
//   - Per-submission CAPS: a single call can never exceed maxPoints/maxWords
//     for its mode.
//   - DAILY_CUMULATIVE_CAPS: solo/multi totals per day per language are
//     bounded so slow-grind cheating across many calls stays bounded.
//   - Rate-limit on `challenge` only (1 attempt/day/language) — solo/multi
//     stay unrestricted in frequency so premium can sync after every game.
//   - Coherence checks on optional metadata (word_count, longest_word_length,
//     duration_seconds, multi_wins, challenge_attempt, challenge_time_s).
//
// Preserves the original accumulation behaviour:
//   - solo_pts and multi_pts are SUMMED into the day's row.
//   - multi_wins is SUMMED.
//   - challenge_pts keeps the BEST attempt of the day.
// ============================================================================

// deno-lint-ignore-file no-explicit-any
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

// Per-submission caps per mode (sanity check on a single API call).
const CAPS = {
  solo:      { maxPoints: 5000, maxWords: 250 },
  multi:     { maxPoints: 5000, maxWords: 250 },
  challenge: { maxPoints: 135,  maxWords: 60  },
} as const;

// Cumulative daily caps per mode (applies after the upsert math).
// Premium players submit after every game, so we must allow many calls per
// day. The per-submission cap prevents single-shot inflation; this cumulative
// cap prevents slow-grind cheating across many submissions.
const DAILY_CUMULATIVE_CAPS = {
  solo:      100_000,
  multi:     100_000,
  challenge: 135,      // == per-submission cap (1 attempt/day already enforced)
} as const;

type Mode = keyof typeof CAPS;

interface SubmitBody {
  // Original required fields
  player_id?: string;
  device_id?: string;
  date?: string;
  language?: string;

  // Original per-mode score fields (existing client)
  solo_pts?: number;
  multi_pts?: number;
  multi_wins?: number;
  multi_losses?: number; // nº de partidas multi RT terminadas en último lugar
  challenge_pts?: number;
  challenge_attempt?: number;
  challenge_time_s?: number;

  // New optional metadata for coherence validation
  mode?: Mode;
  word_count?: number;
  longest_word_length?: number;
  duration_seconds?: number;
}

function jsonResponse(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function inferMode(body: SubmitBody): Mode {
  if (body.mode && body.mode in CAPS) return body.mode;
  // Priority: challenge wins over multi wins over solo. A submission should
  // really only carry one mode's data, but legacy clients may batch.
  if ((body.challenge_pts ?? 0) > 0) return "challenge";
  if ((body.multi_pts     ?? 0) > 0) return "multi";
  if ((body.multi_losses  ?? 0) > 0) return "multi";
  return "solo";
}

function pickPoints(mode: Mode, body: SubmitBody): number {
  switch (mode) {
    case "solo":      return body.solo_pts      ?? 0;
    case "multi":     return body.multi_pts     ?? 0;
    case "challenge": return body.challenge_pts ?? 0;
  }
}

function validateCoherence(mode: Mode, pts: number, body: SubmitBody): string | null {
  const cap = CAPS[mode];

  if (!Number.isFinite(pts) || pts < 0) return "points_negative";
  if (pts > cap.maxPoints) return `points_above_cap_${cap.maxPoints}`;

  if (typeof body.word_count === "number") {
    if (body.word_count < 0 || body.word_count > cap.maxWords) {
      return "word_count_out_of_range";
    }
    // Max value per word is 15 (8+ letters). Anything above word_count * 15
    // is impossible.
    if (pts > body.word_count * 15) return "points_exceed_word_potential";
  }

  if (typeof body.longest_word_length === "number") {
    if (body.longest_word_length < 0 || body.longest_word_length > 30) {
      return "longest_word_out_of_range";
    }
  }

  if (typeof body.duration_seconds === "number") {
    if (body.duration_seconds < 0 || body.duration_seconds > 3600) {
      return "duration_out_of_range";
    }
  }

  if (mode === "multi") {
    const wins = body.multi_wins ?? 0;
    if (wins < 0 || wins > 1) return "multi_wins_out_of_range";
    const losses = body.multi_losses ?? 0;
    if (losses < 0 || losses > 20) return "multi_losses_out_of_range";
  }

  if (mode === "challenge") {
    const attempt = body.challenge_attempt;
    if (typeof attempt === "number" && (attempt < 1 || attempt > 5)) {
      return "challenge_attempt_out_of_range";
    }
    const timeS = body.challenge_time_s;
    if (typeof timeS === "number" && (timeS < 0 || timeS > 3600)) {
      return "challenge_time_out_of_range";
    }
  }

  return null;
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const body: SubmitBody = await req.json().catch(() => ({}));

    const { player_id, device_id, date, language } = body;

    if (!player_id || !date || !language) {
      return jsonResponse(
        { error: "player_id, date y language son requeridos" },
        400,
      );
    }

    const mode = inferMode(body);
    const points = pickPoints(mode, body);

    const coherenceError = validateCoherence(mode, points, body);
    if (coherenceError) {
      return jsonResponse(
        { error: "coherence_failed", reason: coherenceError },
        400,
      );
    }

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    // Verify player exists + device match for free accounts.
    const { data: player, error: playerErr } = await supabase
      .from("public_players")
      .select("id, account_type, device_id")
      .eq("id", player_id)
      .maybeSingle();

    if (playerErr || !player) {
      return jsonResponse({ error: "jugador_no_encontrado" }, 404);
    }

    if (player.account_type === "free" && player.device_id !== device_id) {
      return jsonResponse({ error: "device_id_invalido" }, 403);
    }

    // ---- Rate limit (challenge only): one attempt per day per language ----
    // Solo and multi are NOT rate-limited here — premium players submit after
    // every game and need their score to land immediately. Anti-cheat for
    // those modes is enforced by per-submission CAPS + DAILY_CUMULATIVE_CAPS
    // below.
    let challengeRateKey: string | null = null;
    if (mode === "challenge") {
      challengeRateKey = `${mode}:${date}:${language}`;
      const { error: rateError } = await supabase
        .from("submission_rate_limits")
        .insert({
          player_id,
          device_id: device_id ?? "",
          submission_key: challengeRateKey,
        });

      if (rateError) {
        if ((rateError as any).code === "23505") {
          return jsonResponse(
            { error: "rate_limited", reason: "already_submitted_challenge_today" },
            429,
          );
        }
        console.error("rate_limit_check_failed:", rateError);
        return jsonResponse({ error: "rate_limit_check_failed" }, 500);
      }
    }

    // ---- Persist score with original per-mode accumulation behaviour -----
    const { data: existing } = await supabase
      .from("daily_scores")
      .select("*")
      .eq("player_id", player_id)
      .eq("date", date)
      .eq("language", language)
      .maybeSingle();

    const upsertData: Record<string, unknown> = {
      player_id,
      date,
      language,
    };
    if (existing) upsertData.id = existing.id;

    if (mode === "solo") {
      const newTotal = (existing?.solo_pts ?? 0) + points;
      if (newTotal > DAILY_CUMULATIVE_CAPS.solo) {
        return jsonResponse(
          { error: "daily_cumulative_cap_exceeded", reason: `solo_daily_max_${DAILY_CUMULATIVE_CAPS.solo}` },
          429,
        );
      }
      upsertData.solo_pts = newTotal;
    } else if (mode === "multi") {
      const newTotal = (existing?.multi_pts ?? 0) + points;
      if (newTotal > DAILY_CUMULATIVE_CAPS.multi) {
        return jsonResponse(
          { error: "daily_cumulative_cap_exceeded", reason: `multi_daily_max_${DAILY_CUMULATIVE_CAPS.multi}` },
          429,
        );
      }
      upsertData.multi_pts  = newTotal;
      upsertData.multi_wins = (existing?.multi_wins ?? 0) + (body.multi_wins ?? 0);
    } else {
      // challenge: keep the best attempt of the day
      const betterChallenge = points > (existing?.challenge_pts ?? 0);
      if (betterChallenge) {
        upsertData.challenge_pts     = points;
        upsertData.challenge_attempt = body.challenge_attempt;
        upsertData.challenge_time_s  = body.challenge_time_s;
      }
    }

    const { error: upsertErr } = await supabase
      .from("daily_scores")
      .upsert(upsertData);

    if (upsertErr) {
      // Roll back the challenge rate-limit row so the user can retry.
      if (challengeRateKey) {
        await supabase
          .from("submission_rate_limits")
          .delete()
          .match({ player_id, device_id: device_id ?? "", submission_key: challengeRateKey });
      }
      console.error("upsert error:", upsertErr);
      return jsonResponse(
        { error: "persist_failed", detail: upsertErr.message },
        500,
      );
    }

    // Update global_score and season_score in public_players (and custom leagues).
    if (points > 0) {
      await supabase.rpc("increment_player_scores", {
        p_player_id: player_id,
        p_delta:     points,
      });

      try {
        await supabase.rpc("add_score_to_active_custom_leagues", {
          p_player_id: player_id,
          p_points:    points,
        });
      } catch (e) {
        // Not fatal — the global league has already been updated.
        console.error("add_score_to_active_custom_leagues error:", e);
      }
    }

    // Acumulado del RETO DIARIO por temporada (migración 045). El ranking del
    // reto ya no es una ventana móvil de 7 días —que hacía BAJAR la puntuación
    // al pasar los días—, sino la suma de toda la temporada. Vive en su propia
    // tabla porque `daily_scores` se purga a los 30 días y la temporada dura 90.
    let challengeSeasonTotal: number | null = null;
    if (mode === "challenge" && points > 0) {
      try {
        const { data: total, error: seasonErr } = await supabase.rpc(
          "add_challenge_season_points",
          {
            p_player_id: player_id,
            p_language:  language,
            p_pts:       points,
            p_date:      date,
            p_attempt:   body.challenge_attempt ?? null,
          },
        );
        if (seasonErr) throw seasonErr;
        challengeSeasonTotal = typeof total === "number" ? total : null;
      } catch (e) {
        // No es fatal: el reto ya está guardado en daily_scores y los puntos
        // globales ya se han sumado. Solo se pierde el acumulado del ranking.
        console.error("add_challenge_season_points error:", e);
      }
    }

    // Penalización competitiva por terminar ÚLTIMO en multijugador RT (-10 por
    // partida), con SUELO de liga (perder nunca baja de liga). Se aplica aunque
    // los puntos del envío sean 0. Solo afecta a season_score (no a leagues
    // personalizadas ni al histórico global, que solo crece).
    if (mode === "multi") {
      const losses = body.multi_losses ?? 0;
      if (losses > 0) {
        try {
          await supabase.rpc("apply_competitive_delta", {
            p_player_id: player_id,
            p_delta:     -10 * losses,
          });
        } catch (e) {
          console.error("apply_competitive_delta (multi penalty) error:", e);
        }
      }
    }

    // Refresh last_played_at.
    await supabase
      .from("public_players")
      .update({ last_played_at: new Date().toISOString() })
      .eq("id", player_id);

    return jsonResponse({
      ok: true,
      mode,
      points,
      ...(challengeSeasonTotal !== null
        ? { challenge_season_pts: challengeSeasonTotal }
        : {}),
    });
  } catch (e) {
    console.error("submit-daily-score error:", e);
    return jsonResponse({ error: String(e) }, 500);
  }
});
