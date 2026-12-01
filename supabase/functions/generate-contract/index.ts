// generate-contract/index.ts
// Generates a full freelance contract with milestone payment breakdown and saves it.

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

    const { freelancer_id, brief, total_amount, search_id } = await req.json();

    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);
    const { data: freelancer } = await supabase.from("freelancers").select("*").eq("id", freelancer_id).single();
    if (!freelancer) return new Response(JSON.stringify({ error: "Freelancer not found" }), { status: 404, headers: { ...corsHeaders, "Content-Type": "application/json" } });

    const estimatedTotal = total_amount ?? ((brief.budget?.max ?? 50) * 40); // default 40hr estimate

    const prompt = `Draft a professional freelance service contract.

CLIENT hires FREELANCER:
- Freelancer name: ${freelancer.name}
- Platform: ${freelancer.platform}
- Rate: $${freelancer.hourly_rate ?? (brief.budget?.max ?? 50)}/hr

PROJECT:
- Title: ${brief.title ?? "Freelance Project"}
- Description: ${brief.summary ?? ""}
- Required deliverables: ${(brief.deliverables ?? brief.skills ?? []).join(", ")}
- Timeline: ${brief.timeline ?? "To be agreed"}
- Total estimated value: $${estimatedTotal}

Generate a complete contract. Return JSON:
{
  "title": "<contract title>",
  "content": "<full contract text, use \\n for newlines, professional legal language, include: scope of work, deliverables, payment terms, IP ownership, confidentiality, revisions policy, termination clause>",
  "milestones": [
    {
      "name": "<milestone name>",
      "description": "<what gets delivered>",
      "percentage": <percentage of total, must sum to 100>,
      "amount": <dollar amount>,
      "due": "<e.g. 'Project start', 'Week 2', 'Completion'>"
    }
  ],
  "total_amount": ${estimatedTotal},
  "payment_terms": "<e.g. 'Net 7 days per milestone'>",
  "ip_clause": "<who owns the work product>"
}
Milestones: typically 3 (start/mid/end). Must sum to 100%.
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
            temperature: 0.3,
            max_tokens: 2000,
          }),
        }
      );

      const data = await resp.json();
      const text = data.choices?.[0]?.message?.content ?? "{}";
    const jsonMatch = text.match(/\{[\s\S]*\}/);
    const result = jsonMatch ? JSON.parse(jsonMatch[0]) : {};

    // Save to contracts table
    const { data: contract } = await supabase.from("contracts").insert({
      user_id: user.id,
      freelancer_id,
      search_id: search_id ?? null,
      title: result.title ?? `Contract with ${freelancer.name}`,
      content: result.content ?? "",
      milestones: result.milestones ?? [],
      total_amount: result.total_amount ?? estimatedTotal,
      status: "draft",
    }).select().single();

    return new Response(JSON.stringify({ ...result, contract_id: contract?.id }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (err) {
    console.error("generate-contract error:", err);
    return new Response(JSON.stringify({ error: String(err) }), { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } });
  }
});
