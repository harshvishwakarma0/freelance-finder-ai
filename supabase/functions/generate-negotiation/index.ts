// generate-negotiation/index.ts
// Produces a rate negotiation strategy tailored to the freelancer and project budget.

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const OPENROUTER_API_KEY = Deno.env.get("OPENROUTER_API_KEY")!;
const SUPABASE_URL = Deno.env.get("SUPABASE_URL")!;
const SUPABASE_ANON_KEY = Deno.env.get("SUPABASE_ANON_KEY")!;
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });

  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) return new Response(JSON.stringify({ error: "Unauthorized" }), { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } });

      const token = authHeader.replace("Bearer ", "");
      const { data: { user }, error: authError } = await createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY).auth.getUser(token);
    if (authError || !user) return new Response(JSON.stringify({ error: "Unauthorized" }), { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } });

    const { freelancer_id, brief } = await req.json();

    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);
    const { data: freelancer } = await supabase.from("freelancers").select("*").eq("id", freelancer_id).single();
    if (!freelancer) return new Response(JSON.stringify({ error: "Freelancer not found" }), { status: 404, headers: { ...corsHeaders, "Content-Type": "application/json" } });

    const prompt = `You are a negotiation expert helping a client hire a freelancer at a fair rate.

FREELANCER:
- Name: ${freelancer.name}
- Current Rate: $${freelancer.hourly_rate ?? "unknown"}/hr
- Rating: ${freelancer.rating ?? "N/A"}/5 (${freelancer.reviews_count ?? 0} reviews)
- Success rate: ${freelancer.success_rate ?? "N/A"}%
- Platform: ${freelancer.platform}
- Skills: ${(freelancer.skills ?? []).join(", ")}

PROJECT BUDGET:
- Budget range: $${brief.budget?.min ?? 0}–$${brief.budget?.max ?? 999}/hr
- Timeline: ${brief.timeline ?? ""}
- Summary: ${brief.summary ?? ""}

Provide a negotiation strategy. Return JSON:
{
  "rate_analysis": {
    "freelancer_rate": <number>,
    "your_budget_max": <number>,
    "gap": <number>,
    "verdict": "<fair|slightly_high|overpriced|good_deal>"
  },
  "opening_offer": <number, suggested first offer>,
  "walk_away_rate": <number, maximum you should pay>,
  "leverage_points": ["<point1>", "<point2>", ...],
  "negotiation_script": "<2-3 sentence opening negotiation message>",
  "milestone_suggestion": {
    "structure": "<e.g. '30% upfront, 40% midpoint, 30% on completion'>",
    "rationale": "<why this structure>"
  },
  "tips": ["<tip1>", "<tip2>", "<tip3>"]
}
Return ONLY the JSON.`;

      const resp = await fetch(
        "https://openrouter.ai/api/v1/chat/completions",
        {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            "Authorization": `Bearer ${OPENROUTER_API_KEY}`,
          },
          body: JSON.stringify({
            model: "google/gemini-2.0-flash-001",
            messages: [{ role: "user", content: prompt }],
            temperature: 0.4,
            max_tokens: 1000,
          }),
        }
      );

      const data = await resp.json();
      const text = data.choices?.[0]?.message?.content ?? "{}";
    const jsonMatch = text.match(/\{[\s\S]*\}/);
    const result = jsonMatch ? JSON.parse(jsonMatch[0]) : {};

    return new Response(JSON.stringify(result), { headers: { ...corsHeaders, "Content-Type": "application/json" } });
  } catch (err) {
    console.error("generate-negotiation error:", err);
    return new Response(JSON.stringify({ error: String(err) }), { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } });
  }
});
