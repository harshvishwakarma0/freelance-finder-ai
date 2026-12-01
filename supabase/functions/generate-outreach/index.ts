// generate-outreach/index.ts
// Generates a personalised outreach email for a specific freelancer and saves it.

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

    const { freelancer_id, search_id, brief } = await req.json();

    // Fetch freelancer details
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);
    const { data: freelancer } = await supabase.from("freelancers").select("*").eq("id", freelancer_id).single();
    if (!freelancer) return new Response(JSON.stringify({ error: "Freelancer not found" }), { status: 404, headers: { ...corsHeaders, "Content-Type": "application/json" } });

    const prompt = `Write a professional, concise outreach message to hire a freelancer.

FREELANCER PROFILE:
- Name: ${freelancer.name}
- Title: ${freelancer.title ?? "Freelancer"}
- Platform: ${freelancer.platform}
- Rating: ${freelancer.rating ?? "N/A"}/5 (${freelancer.reviews_count ?? 0} reviews)
- Skills: ${(freelancer.skills ?? []).join(", ")}
- Rate: $${freelancer.hourly_rate ?? "N/A"}/hr

PROJECT BRIEF:
- Title: ${brief.title ?? ""}
- Summary: ${brief.summary ?? ""}
- Required skills: ${(brief.skills ?? []).join(", ")}
- Budget: $${brief.budget?.min ?? 0}–$${brief.budget?.max ?? 999}/hr
- Timeline: ${brief.timeline ?? "flexible"}

Write a friendly, professional outreach message. Keep it under 150 words.
Address the freelancer by first name. Reference 1-2 specific things from their profile.
End with a clear call to action.

Return JSON with exactly:
{
  "subject": "<email subject line>",
  "message": "<the full message body>"
}
Return ONLY the JSON, no markdown.`;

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
            temperature: 0.7,
            max_tokens: 600,
          }),
        }
      );

      const data = await resp.json();
      const text = data.choices?.[0]?.message?.content ?? "{}";
    const jsonMatch = text.match(/\{[\s\S]*\}/);
    const result = jsonMatch ? JSON.parse(jsonMatch[0]) : { subject: "Project Inquiry", message: text };

    // Save to outreach_messages table
    await supabase.from("outreach_messages").insert({
      user_id: user.id,
      freelancer_id,
      search_id: search_id ?? null,
      subject: result.subject,
      message: result.message,
    });

    return new Response(JSON.stringify(result), { headers: { ...corsHeaders, "Content-Type": "application/json" } });
  } catch (err) {
    console.error("generate-outreach error:", err);
    return new Response(JSON.stringify({ error: String(err) }), { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } });
  }
});
