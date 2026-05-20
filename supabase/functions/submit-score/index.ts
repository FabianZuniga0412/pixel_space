import { createClient } from "jsr:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Content-Type": "application/json",
};

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (request.method !== "POST") {
    return Response.json({ error: "Method not allowed" }, { status: 405, headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";

    if (!supabaseUrl || !serviceRoleKey) {
      return Response.json(
        { error: "Missing Supabase function secrets" },
        { status: 500, headers: corsHeaders },
      );
    }

    const supabase = createClient(supabaseUrl, serviceRoleKey);
    const payload = await request.json();
    const nickname = String(payload.nickname ?? "").trim().toUpperCase();
    const score = Number(payload.score);

    if (!/^[A-Z]{3,5}$/.test(nickname)) {
      return Response.json(
        { error: "Nickname must be 3-5 letters" },
        { status: 400, headers: corsHeaders },
      );
    }

    if (!Number.isInteger(score) || score < 0) {
      return Response.json(
        { error: "Score must be a non-negative integer" },
        { status: 400, headers: corsHeaders },
      );
    }

    const { data: existingPlayer, error: selectError } = await supabase
      .from("players")
      .select("id, nickname")
      .eq("nickname", nickname)
      .maybeSingle();

    if (selectError) {
      throw selectError;
    }

    let playerId = existingPlayer?.id ?? null;

    if (!playerId) {
      const { data: insertedPlayer, error: insertPlayerError } = await supabase
        .from("players")
        .insert({ nickname })
        .select("id, nickname")
        .single();

      if (insertPlayerError) {
        throw insertPlayerError;
      }

      playerId = insertedPlayer.id;
    }

    const { error: scoreError } = await supabase
      .from("scores")
      .insert({ player_id: playerId, score });

    if (scoreError) {
      throw scoreError;
    }

    return Response.json(
      {
        success: true,
        player_id: playerId,
        nickname,
        score,
      },
      { status: 200, headers: corsHeaders },
    );
  } catch (error) {
    console.error(error);
    return Response.json(
      { error: "Unexpected server error" },
      { status: 500, headers: corsHeaders },
    );
  }
});
