// refresh-profile/index.ts
// Re-scrapes a freelancer's live profile page and updates stale fields.

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const FIRECRAWL_API_KEY = Deno.env.get("FIRECRAWL_API_KEY")!;
const SUPABASE_URL = Deno.env.get("SUPABASE_URL")!;
const SUPABASE_ANON_KEY = Deno.env.get("SUPABASE_ANON_KEY")!;
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

function extractNumber(text: string, patterns: RegExp[]): number | null {
  for (const p of patterns) {
    const m = text.match(p);
    if (m) return parseFloat(m[1]);
  }
  return null;
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });

  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) return new Response(JSON.stringify({ error: "Unauthorized" }), { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } });

      const token = authHeader.replace("Bearer ", "");
      const { data: { user }, error: authError } = await createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY).auth.getUser(token);
    if (authError || !user) return new Response(JSON.stringify({ error: "Unauthorized" }), { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } });

    const { freelancer_id } = await req.json();
    if (!freelancer_id) return new Response(JSON.stringify({ error: "freelancer_id required" }), { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } });

    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);
    const { data: freelancer } = await supabase.from("freelancers").select("*").eq("id", freelancer_id).single();
    if (!freelancer?.profile_url) return new Response(JSON.stringify({ error: "No profile URL" }), { status: 404, headers: { ...corsHeaders, "Content-Type": "application/json" } });

    // Scrape
    const scrapeResp = await fetch("https://api.firecrawl.dev/v1/scrape", {
      method: "POST",
      headers: { "Content-Type": "application/json", Authorization: `Bearer ${FIRECRAWL_API_KEY}` },
      body: JSON.stringify({ url: freelancer.profile_url, formats: ["markdown"], onlyMainContent: true }),
    });

    if (!scrapeResp.ok) return new Response(JSON.stringify({ error: "Scrape failed" }), { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } });

    const scrapeData = await scrapeResp.json();
    const markdown = scrapeData.data?.markdown ?? "";
    if (!markdown) return new Response(JSON.stringify({ error: "Empty scrape" }), { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } });

    // Extract updated fields
    const hourly_rate = extractNumber(markdown, [/\$(\d+(?:\.\d+)?)\s*\/\s*hr/i, /\$(\d+(?:\.\d+)?)\s*per\s*hour/i]);
    const rating = extractNumber(markdown, [/(\d+(?:\.\d+)?)\s*\/\s*5/, /rating[^\d]*(\d+(?:\.\d+)?)/i]);
    const reviewsMatch = markdown.match(/(\d+[\d,]*)\s*review/i);
    const reviews_count = reviewsMatch ? parseInt(reviewsMatch[1].replace(/,/g, "")) : null;
    const avatarMatch = markdown.match(/!\[.*?\]\((https?:\/\/[^\s)]+)\)/);

    const updates: Record<string, unknown> = { updated_at: new Date().toISOString() };
    if (hourly_rate !== null) updates.hourly_rate = hourly_rate;
    if (rating !== null) updates.rating = rating;
    if (reviews_count !== null && reviews_count > 0) updates.reviews_count = reviews_count;
    if (avatarMatch) updates.avatar_url = avatarMatch[1];

    const { error: updateError } = await supabase.from("freelancers").update(updates).eq("id", freelancer_id);
    if (updateError) return new Response(JSON.stringify({ error: updateError.message }), { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } });

    return new Response(JSON.stringify({ success: true, updated: updates }), { headers: { ...corsHeaders, "Content-Type": "application/json" } });
  } catch (err) {
    console.error("refresh-profile error:", err);
    return new Response(JSON.stringify({ error: String(err) }), { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } });
  }
});
