const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Content-Type": "application/json",
};

function getServiceHeaders(serviceRoleKey: string, extraHeaders: Record<string, string> = {}) {
  return {
    apikey: serviceRoleKey,
    Authorization: `Bearer ${serviceRoleKey}`,
    "Content-Type": "application/json",
    ...extraHeaders,
  };
}

function getAnonHeaders(anonKey: string, extraHeaders: Record<string, string> = {}) {
  return {
    apikey: anonKey,
    Authorization: `Bearer ${anonKey}`,
    "Content-Type": "application/json",
    ...extraHeaders,
  };
}

async function parseJsonSafe(response: Response) {
  const text = await response.text();
  return text ? JSON.parse(text) : null;
}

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
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";

    if (!supabaseUrl || !serviceRoleKey || !anonKey) {
      return Response.json(
        { error: "Missing Supabase function secrets" },
        { status: 500, headers: corsHeaders },
      );
    }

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

    const scoreResponse = await fetch(`${supabaseUrl}/rest/v1/rpc/submit_score`, {
      method: "POST",
      headers: getAnonHeaders(anonKey),
      body: JSON.stringify({
        p_nickname: nickname,
        p_score: score,
      }),
    });

    if (!scoreResponse.ok) {
      const errorData = await parseJsonSafe(scoreResponse);
      throw new Error(errorData?.message ?? "Failed to save score");
    }

    const scoreData = await parseJsonSafe(scoreResponse) as Array<{ player_id: string; nickname: string; score: number }> | null;
    const savedScore = scoreData?.[0];

    if (!savedScore?.player_id) {
      throw new Error("submit_score RPC returned no player id");
    }

    return Response.json(
      {
        success: true,
        player_id: savedScore.player_id,
        nickname: savedScore.nickname,
        score: savedScore.score,
      },
      { status: 200, headers: corsHeaders },
    );
  } catch (error) {
    console.error(error);
    const message = error instanceof Error ? error.message : String(error);
    return Response.json(
      { error: message },
      { status: 500, headers: corsHeaders },
    );
  }
});
