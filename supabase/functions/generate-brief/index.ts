import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const { query, country_code, region } = await req.json();

    if (!query) {
      return new Response(JSON.stringify({ error: "query is required" }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

      const OPENROUTER_API_KEY = Deno.env.get("OPENROUTER_API_KEY");
      if (!OPENROUTER_API_KEY) throw new Error("OPENROUTER_API_KEY not set");

    const locationContext = country_code
      ? `\nUser location: ${region ? region + ", " : ""}${country_code}. Suggest hourly budget rates appropriate for hiring FROM this region.`
      : "";

    const prompt = `You are a freelance project manager. Analyze the following project description and generate a structured project brief in JSON format.${locationContext}

Project description: "${query}"

Return ONLY valid JSON with this exact structure:
{
  "title": "short project title",
  "summary": "2-3 sentence project summary",
  "skills": ["skill1", "skill2", "skill3"],
  "budget": { "min": 15, "max": 50 },
  "timeline": "2-3 weeks",
  "experience_level": "intermediate",
  "deliverables": ["deliverable1", "deliverable2"]
}

- budget values are hourly rates in USD
- experience_level: junior, intermediate, or senior
- skills: 3-8 most relevant technical skills`;

      const openrouterRes = await fetch(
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
            max_tokens: 1024,
          }),
        }
      );

      if (!openrouterRes.ok) {
        const err = await openrouterRes.text();
        throw new Error(`OpenRouter API error: ${err}`);
      }

      const openrouterData = await openrouterRes.json();
      const rawText = openrouterData.choices?.[0]?.message?.content ?? "";

    // Extract JSON from response (strip markdown code blocks if present)
    const jsonMatch = rawText.match(/```(?:json)?\s*([\s\S]*?)```/) ||
      rawText.match(/(\{[\s\S]*\})/);
    const jsonStr = jsonMatch ? jsonMatch[1] : rawText;
    const brief = JSON.parse(jsonStr.trim());

    return new Response(JSON.stringify({ brief }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (err) {
    console.error("generate-brief error:", err);
    return new Response(JSON.stringify({ error: String(err) }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
