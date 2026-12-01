// generate-interview/index.ts
// Generates targeted interview questions for a freelancer based on the project brief.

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

    const prompt = `You are a hiring expert. Generate 7 targeted interview questions to vet this freelancer for the project.

FREELANCER:
- Name: ${freelancer.name}
- Title: ${freelancer.title ?? ""}
- Skills: ${(freelancer.skills ?? []).join(", ")}
- Rating: ${freelancer.rating ?? "N/A"}/5 (${freelancer.reviews_count ?? 0} reviews)
- Platform: ${freelancer.platform}

PROJECT:
- Summary: ${brief.summary ?? ""}
- Required skills: ${(brief.skills ?? []).join(", ")}
- Timeline: ${brief.timeline ?? ""}
- Budget: $${brief.budget?.min ?? 0}–$${brief.budget?.max ?? 999}/hr

Generate 7 questions covering:
1. Technical depth on the most critical skill
2. Relevant past project experience
3. Approach/methodology for this type of work
4. Timeline and availability
5. Communication and collaboration style
6. Handling challenges or revisions
7. One question specific to any potential concern from their profile

Return JSON:
{
  "questions": [
    { "number": 1, "category": "<category>", "question": "<question text>" },
    ...
  ]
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
            temperature: 0.5,
            max_tokens: 1200,
          }),
        }
      );

      const data = await resp.json();
      const text = data.choices?.[0]?.message?.content ?? "{}";
    const jsonMatch = text.match(/\{[\s\S]*\}/);
    const result = jsonMatch ? JSON.parse(jsonMatch[0]) : { questions: [] };

    return new Response(JSON.stringify(result), { headers: { ...corsHeaders, "Content-Type": "application/json" } });
  } catch (err) {
    console.error("generate-interview error:", err);
    return new Response(JSON.stringify({ error: String(err) }), { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } });
  }
});
