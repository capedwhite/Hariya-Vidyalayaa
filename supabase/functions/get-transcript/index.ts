import { serve } from "https://deno.land/std@0.208.0/http/server.ts";
import { YoutubeTranscript } from "npm:youtube-transcript@1.2.1";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const body = await req.json().catch(() => ({}));
    const url = body?.url;

    if (!url || typeof url !== "string") {
      return json({ error: "Missing 'url' field in request body" }, 400);
    }

    const videoId = extractVideoId(url);
    if (!videoId) {
      return json({ error: "Could not parse a YouTube video ID from the URL" }, 400);
    }

    let items: Array<{ text: string }>;
    try {
      items = await YoutubeTranscript.fetchTranscript(videoId, { lang: "en" });
    } catch (err) {
      const msg = err instanceof Error ? err.message : String(err);
      const hint = /disabled/i.test(msg)
        ? "The video owner has disabled captions."
        : "Please choose a video that has captions or subtitles enabled.";
      return json({ error: `No transcript available for this video. ${hint}` }, 404);
    }

    if (!items || items.length === 0) {
      return json(
        { error: "Transcript came back empty. Try a video with more spoken content." },
        404,
      );
    }

    const transcript = items.map((i) => i.text).join(" ");
    return json({ transcript, videoId }, 200);
  } catch (err) {
    const message = err instanceof Error ? err.message : "Internal server error";
    return json({ error: message }, 500);
  }
});

function json(body: unknown, status: number): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function extractVideoId(url: string): string | null {
  try {
    const short = url.match(/youtu\.be\/([a-zA-Z0-9_-]+)/);
    if (short) return short[1];
    const parsed = new URL(url);
    const v = parsed.searchParams.get("v");
    if (v) return v;
    const path = parsed.pathname.match(/\/(?:embed|v)\/([a-zA-Z0-9_-]+)/);
    if (path) return path[1];
    return null;
  } catch {
    return null;
  }
}
