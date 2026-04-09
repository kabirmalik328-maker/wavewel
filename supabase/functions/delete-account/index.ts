import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const SUPABASE_URL = Deno.env.get("SUPABASE_URL") ?? "";
const SUPABASE_ANON_KEY = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

serve(async (req: Request) => {
  // Handle CORS preflight
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return new Response(
      JSON.stringify({ error: "Method not allowed" }),
      {
        status: 405,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  }

  if (!SUPABASE_URL || !SUPABASE_ANON_KEY || !SUPABASE_SERVICE_ROLE_KEY) {
    return new Response(
      JSON.stringify({ error: "Server misconfigured" }),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  }

  try {
    // Get the authorization header
    const authHeader = req.headers.get("Authorization");
    if (!authHeader || !authHeader.startsWith("Bearer ")) {
      console.error("Missing or invalid Authorization header");
      return new Response(
        JSON.stringify({ error: "Missing authorization" }),
        {
          status: 401,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    // STEP 1: Verify user identity with their JWT using ANON KEY
    const userClient = createClient(SUPABASE_URL, SUPABASE_ANON_KEY, {
      global: { headers: { Authorization: authHeader } },
      auth: { autoRefreshToken: false, persistSession: false },
    });

    const { data: authData, error: authError } = await userClient.auth.getUser();
    
    if (authError || !authData.user) {
      console.error("Auth verification failed:", authError);
      return new Response(
        JSON.stringify({ error: "Unauthorized", details: authError?.message }),
        {
          status: 401,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const user = authData.user;
    console.log(`Authenticated user: ${user.id} (${user.email})`);

    // Parse request body
    let requestedUserId: string | null = null;
    try {
      const body = await req.json();
      if (body && typeof body.user_id === "string") {
        requestedUserId = body.user_id;
      }
    } catch (e) {
      console.error("Failed to parse request body:", e);
      requestedUserId = null;
    }

    // Verify user is deleting their own account
    if (requestedUserId != null && requestedUserId !== user.id) {
      console.error(`User ${user.id} tried to delete account ${requestedUserId}`);
      return new Response(
        JSON.stringify({ error: "Forbidden - can only delete your own account" }),
        {
          status: 403,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    // STEP 2: Use SERVICE ROLE to delete user data and auth account
    const adminClient = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
      auth: { autoRefreshToken: false, persistSession: false },
    });

    console.log(`Starting deletion for user: ${user.id}`);

    // Best-effort cleanup of app tables
    const cleanupTargets = [
      { table: "profiles", keys: ["id"] },
      { table: "notifications", keys: ["user_id"] },
      { table: "user_agreements", keys: ["user_id", "requester_id"] },
      { table: "family_members", keys: ["user_id", "member_user_id"] },
      { table: "asu_watch_devices", keys: ["user_id"] },
      { table: "asu_watch_health_data", keys: ["user_id"] },
      { table: "sahha_profiles", keys: ["user_id"] },
      { table: "sahha_responses", keys: ["user_id"] },
      { table: "sahha_score", keys: ["user_id"] },
      { table: "sahha_biomarkers", keys: ["user_id"] },
      { table: "sahha_archetypes", keys: ["user_id"] },
      { table: "sahha_insight_trend", keys: ["user_id"] },
      { table: "sahha_insight_comparison", keys: ["user_id"] },
      { table: "sahha_fetch_logs", keys: ["user_id"] },
    ];

    for (const target of cleanupTargets) {
      for (const key of target.keys) {
        try {
          const { error: deleteError } = await adminClient
            .from(target.table)
            .delete()
            .eq(key, user.id);

          if (deleteError) {
            console.warn(
              `Failed to delete from ${target.table} using ${key}:`,
              deleteError.message,
            );
          } else {
            console.log(`Successfully deleted from ${target.table} using ${key}`);
          }
        } catch (e) {
          console.warn(
            `Table ${target.table} cleanup failed for ${key} (table may not exist):`,
            e,
          );
        }
      }
    }

    // Delete the auth user (critical step)
    console.log(`Deleting auth user: ${user.id}`);
    const { error: deleteError } = await adminClient.auth.admin.deleteUser(user.id);
    
    if (deleteError) {
      console.error("Failed to delete auth user:", deleteError);
      return new Response(
        JSON.stringify({ 
          error: "Failed to delete auth user", 
          details: deleteError.message 
        }),
        {
          status: 500,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    console.log(`Successfully deleted user: ${user.id}`);

    return new Response(
      JSON.stringify({ 
        success: true, 
        user_id: user.id,
        message: "Account deleted successfully"
      }),
      {
        status: 200,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  } catch (error) {
    console.error("Unexpected error:", error);
    return new Response(
      JSON.stringify({ 
        error: "Internal server error", 
        details: String(error) 
      }),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  }
});
