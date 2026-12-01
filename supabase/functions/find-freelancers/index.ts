import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

async function generateFreelancers(
  skills: string[],
  platforms: string[],
  budget_min: number,
  budget_max: number,
  summary: string
): Promise<Array<{
  name: string; title: string; description: string;
  hourly_rate: number | null; rating: number | null; reviews_count: number;
  skills: string[]; location: string; avatar_url: string; availability: string;
  platform: string; profile_url: string;
  match_score: number; portfolio_score: number; sentiment_score: number;
  strengths: string[]; concerns: string[]; recommendation: string;
}>> {
  const OPENROUTER_API_KEY = Deno.env.get("OPENROUTER_API_KEY");
  if (!OPENROUTER_API_KEY) throw new Error("OPENROUTER_API_KEY not set");

  const count = 10;
  const platformList = platforms.join(", ");

  const prompt = `You are a freelancing platform database. Generate ${count} realistic freelancer profiles for the following project.

PROJECT:
- Required skills: ${skills.join(", ")}
- Budget: $${budget_min}–$${budget_max}/hr
- Summary: ${summary || "N/A"}
- Platforms: ${platformList}

Generate ${count} diverse, realistic freelancers spread across: ${platformList}.
Use realistic usernames (e.g. "john_dev", "sarah_ui", "alex.codes"), realistic ratings (4.3–5.0), reviews (10–800), hourly rates within or near the budget range.

Return ONLY a valid JSON array of exactly ${count} objects, no markdown, no code blocks:
[
  {
    "name": "username_here",
    "title": "Professional title",
    "description": "2-3 sentence bio relevant to the project skills",
    "hourly_rate": 35,
    "rating": 4.8,
    "reviews_count": 127,
    "skills": ["skill1", "skill2", "skill3"],
    "location": "United States",
    "availability": "available",
    "platform": "fiverr",
    "profile_url": "https://www.fiverr.com/username_here",
    "match_score": 88,
    "portfolio_score": 82,
    "sentiment_score": 91,
    "strengths": ["Strong technical skills", "Fast delivery"],
    "concerns": ["Limited reviews"],
    "recommendation": "Great fit for this project."
  }
]

Rules:
- Distribute evenly across platforms: ${platformList}
- profile_url must match platform (fiverr.com/USERNAME, freelancer.com/u/USERNAME)
- match_score: 65–97
- portfolio_score: 55–95
- sentiment_score: 60–98
- hourly_rate: mostly within $${budget_min}–$${budget_max}
- rating: 4.1–5.0
- reviews_count: 8–600`;

  const resp = await fetch("https://openrouter.ai/api/v1/chat/completions", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "Authorization": `Bearer ${OPENROUTER_API_KEY}`,
      "HTTP-Referer": "https://freelancefinder.app",
    },
    body: JSON.stringify({
      model: "google/gemini-2.0-flash-001",
      messages: [{ role: "user", content: prompt }],
      temperature: 0.7,
      max_tokens: 4000,
    }),
  });

  if (!resp.ok) {
    const err = await resp.text();
    throw new Error(`OpenRouter error: ${resp.status} ${err}`);
  }

  const data = await resp.json();
  const raw = data.choices?.[0]?.message?.content ?? "";
  console.log(`OpenRouter raw response length: ${raw.length}`);
  console.log(`OpenRouter raw (first 300): ${raw.slice(0, 300)}`);

  // Strip markdown code blocks if present
  const cleaned = raw
    .replace(/```json\s*/gi, "")
    .replace(/```\s*/g, "")
    .trim();

  // Find JSON array
  const match = cleaned.match(/\[[\s\S]*\]/);
  if (!match) {
    console.error("No JSON array found. cleaned:", cleaned.slice(0, 300));
    throw new Error("AI returned no valid JSON array");
  }

  const parsed = JSON.parse(match[0]) as Record<string, unknown>[];
  console.log(`Parsed ${parsed.length} freelancers from AI`);

  return parsed.map((p) => {
    const platform = ((p.platform as string) ?? "fiverr").toLowerCase();
    const name = ((p.name as string) ?? "freelancer").trim();
    const urlMap: Record<string, string> = {
      fiverr: `https://www.fiverr.com/${name}`,
      freelancer: `https://www.freelancer.com/u/${name}`,
      upwork: `https://www.upwork.com/freelancers/~${name}`,
    };
    const profileUrl = (p.profile_url as string) || urlMap[platform] || urlMap.fiverr;

    return {
      name,
      title: ((p.title as string) ?? "").slice(0, 80),
      description: ((p.description as string) ?? "").slice(0, 300),
      hourly_rate: typeof p.hourly_rate === "number" ? p.hourly_rate : null,
      rating: typeof p.rating === "number" ? Math.min(5, Math.max(0, p.rating)) : null,
      reviews_count: typeof p.reviews_count === "number" ? Math.round(p.reviews_count) : 0,
      skills: Array.isArray(p.skills) ? (p.skills as string[]).slice(0, 8) : skills.slice(0, 4),
      location: ((p.location as string) ?? "").slice(0, 50),
      avatar_url: `https://api.dicebear.com/9.x/pixel-art/png?seed=${encodeURIComponent(name)}&size=128`,
      availability: (p.availability as string) ?? "available",
      platform,
      profile_url: profileUrl,
      match_score: Math.max(60, Math.min(99, Math.round(Number(p.match_score) || 75))),
      portfolio_score: Math.max(0, Math.min(100, Math.round(Number(p.portfolio_score) || 60))),
      sentiment_score: Math.max(0, Math.min(100, Math.round(Number(p.sentiment_score) || 70))),
      strengths: Array.isArray(p.strengths) ? (p.strengths as string[]).slice(0, 3) : [],
      concerns: Array.isArray(p.concerns) ? (p.concerns as string[]).slice(0, 2) : [],
      recommendation: (p.recommendation as string) ?? "",
    };
  });
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const SUPABASE_URL = Deno.env.get("SUPABASE_URL")!;
    const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

    // Auth
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), {
        status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const token = authHeader.replace("Bearer ", "");
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);
    const { data: { user }, error: authError } = await supabase.auth.getUser(token);

    if (authError || !user) {
      console.error("Auth error:", authError?.message);
      return new Response(JSON.stringify({ error: "Unauthorized" }), {
        status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const body = await req.json();
    const {
      searchId,
      skills = [],
      budget_min = 0,
      budget_max = 9999,
      platforms = ["fiverr", "freelancer"],
      summary = "",
    } = body;

    console.log(`Request body: ${JSON.stringify({ searchId, skills, budget_min, budget_max, platforms, summary: summary?.slice(0, 50) })}`);

    if (!searchId) {
      return new Response(JSON.stringify({ error: "searchId required" }), {
        status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // Verify search belongs to user
    const { data: search, error: searchError } = await supabase
      .from("searches")
      .select("id, user_id")
      .eq("id", searchId)
      .eq("user_id", user.id)
      .single();

    if (searchError || !search) {
      console.error("Search not found:", searchError?.message);
      return new Response(JSON.stringify({ error: "Search not found" }), {
        status: 404, headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    console.log(`Generating freelancers for search ${searchId}`);

    // Generate freelancers via OpenRouter
    const freelancers = await generateFreelancers(skills, platforms, budget_min, budget_max, summary);

    if (freelancers.length === 0) {
      return new Response(
        JSON.stringify({ count: 0, message: "No freelancers generated" }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Upsert freelancers (conflict on profile_url which is UNIQUE)
    const freelancerRows = freelancers.map((p) => ({
      name: p.name,
      platform: p.platform,
      title: p.title,
      description: p.description,
      hourly_rate: p.hourly_rate,
      rating: p.rating,
      reviews_count: p.reviews_count,
      skills: p.skills,
      profile_url: p.profile_url,
      avatar_url: p.avatar_url,
      location: p.location,
      availability: p.availability,
    }));

    const { data: upsertedFreelancers, error: upsertError } = await supabase
      .from("freelancers")
      .upsert(freelancerRows, { onConflict: "profile_url" })
      .select("id, profile_url");

    if (upsertError) {
      console.error("Upsert error:", upsertError.message);
      return new Response(JSON.stringify({ error: upsertError.message }), {
        status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const idMap = new Map<string, string>();
    for (const f of upsertedFreelancers ?? []) idMap.set(f.profile_url, f.id);

    // Clear old results for this search
    await supabase.from("search_results").delete().eq("search_id", searchId);

    const searchResultRows = freelancers
      .map((p) => ({
        search_id: searchId,
        freelancer_id: idMap.get(p.profile_url) ?? null,
        match_score: p.match_score,
        portfolio_score: p.portfolio_score,
        sentiment_score: p.sentiment_score,
        ai_analysis: {
          strengths: p.strengths,
          concerns: p.concerns,
          recommendation: p.recommendation,
        },
      }))
      .filter((r) => r.freelancer_id != null);

    if (searchResultRows.length > 0) {
      const { error: resultsError } = await supabase
        .from("search_results")
        .insert(searchResultRows);
      if (resultsError) {
        console.error("search_results insert error:", resultsError.message);
      }
    }

    console.log(`Done: inserted ${searchResultRows.length} search_results`);

    return new Response(
      JSON.stringify({ count: searchResultRows.length, message: `Found ${searchResultRows.length} freelancers` }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (err) {
    console.error("find-freelancers unhandled error:", String(err));
    return new Response(JSON.stringify({ error: String(err) }), {
      status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
