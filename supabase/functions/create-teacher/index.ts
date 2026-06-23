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
    const { display_name, username, pin, school_id, class_id } = body;

    if (!display_name || !username || !pin || !school_id) {
      return json(
        { error: "Missing required fields: display_name, username, pin, school_id" },
        400,
      );
    }

    const supabaseAdmin = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
      { auth: { autoRefreshToken: false, persistSession: false } },
    );

    // Reject duplicate usernames before creating the auth user
    const { data: existing } = await supabaseAdmin
      .from("user_profiles")
      .select("id")
      .eq("username", username)
      .maybeSingle();

    if (existing) {
      return json({ error: `Username '${username}' is already taken` }, 409);
    }

    const email = `${username}@hariyavidyalaya.edu.np`;

    const { data: authData, error: authError } = await supabaseAdmin.auth.admin.createUser({
      email,
      password: pin,
      email_confirm: true,
    });

    if (authError || !authData.user) {
      return json({ error: authError?.message ?? "Failed to create auth user" }, 400);
    }

    const userId = authData.user.id;

    const { error: profileError } = await supabaseAdmin.from("user_profiles").insert({
      id: userId,
      username,
      display_name,
      role: "teacher",
      school_id,
      class_id: class_id ?? null,
      onboarding_complete: true,
      climate_level: "New Warrior",
    });

    if (profileError) {
      // Roll back the auth user so we don't leave orphaned records
      await supabaseAdmin.auth.admin.deleteUser(userId);
      return json({ error: profileError.message }, 400);
    }

    // Link class if provided — update classes.teacher_id via service role
    if (class_id) {
      await supabaseAdmin
        .from("classes")
        .update({ teacher_id: userId })
        .eq("id", class_id);
    }

    return json({ id: userId, username }, 200);
  } catch (err) {
    const message = err instanceof Error ? err.message : "Internal server error";
    return json({ error: message }, 500);
  }
});
