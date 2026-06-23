import { serve } from "https://deno.land/std@0.208.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function json(body: unknown, status: number): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const body = await req.json().catch(() => ({}));
    const { teacher_id, display_name } = body;

    // Explicit presence check: new_class_id: null means "unassign", absent means "don't touch"
    const hasClassUpdate = "new_class_id" in body;
    const new_class_id: string | null = hasClassUpdate ? (body.new_class_id ?? null) : null;

    if (!teacher_id) {
      return json({ error: "Missing required field: teacher_id" }, 400);
    }

    const supabaseAdmin = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
      { auth: { autoRefreshToken: false, persistSession: false } },
    );

    // Update display name if provided
    if (display_name) {
      const { error } = await supabaseAdmin
        .from("user_profiles")
        .update({ display_name })
        .eq("id", teacher_id);
      if (error) return json({ error: error.message }, 400);
    }

    // Update class assignment — service role bypasses RLS on user_profiles
    if (hasClassUpdate) {
      // Get current class_id
      const { data: profile } = await supabaseAdmin
        .from("user_profiles")
        .select("class_id")
        .eq("id", teacher_id)
        .maybeSingle();

      const old_class_id: string | null = profile?.class_id ?? null;

      // Unlink from old class
      if (old_class_id) {
        await supabaseAdmin
          .from("classes")
          .update({ teacher_id: null })
          .eq("id", old_class_id);
      }

      if (new_class_id) {
        // If new class already has a different teacher, unlink them first
        const { data: newClassData } = await supabaseAdmin
          .from("classes")
          .select("teacher_id")
          .eq("id", new_class_id)
          .maybeSingle();

        const displaced: string | null = newClassData?.teacher_id ?? null;
        if (displaced && displaced !== teacher_id) {
          await supabaseAdmin
            .from("user_profiles")
            .update({ class_id: null })
            .eq("id", displaced);
        }

        // Assign new class
        await supabaseAdmin
          .from("classes")
          .update({ teacher_id })
          .eq("id", new_class_id);
      }

      // Always update the teacher's own class_id (even if null = unassign)
      const { error: profileError } = await supabaseAdmin
        .from("user_profiles")
        .update({ class_id: new_class_id })
        .eq("id", teacher_id);

      if (profileError) return json({ error: profileError.message }, 400);
    }

    return json({ success: true }, 200);
  } catch (err) {
    const message = err instanceof Error ? err.message : "Internal server error";
    return json({ error: message }, 500);
  }
});
