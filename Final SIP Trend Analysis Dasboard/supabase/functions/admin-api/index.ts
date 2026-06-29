import { withSupabase } from "@supabase/server"

export default {
  fetch: withSupabase({ auth: "secret" }, async (_req, ctx) => {
    // Accessing compliance_alerts using the admin client (ctx.supabaseAdmin) which bypasses RLS
    const { data, error } = await ctx.supabaseAdmin.from("compliance_alerts").select("*");
    
    if (error) {
      return Response.json({ error: error.message }, { status: 500 });
    }
    
    return Response.json({
      success: true,
      message: "Fetched critical compliance alerts with admin bypass permissions.",
      data
    });
  }),
}
