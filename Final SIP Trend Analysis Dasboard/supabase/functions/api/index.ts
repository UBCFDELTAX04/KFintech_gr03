import { withSupabase } from "@supabase/server"

export default {
  fetch: withSupabase({ auth: "user" }, async (_req, ctx) => {
    // Accessing the funds table using the RLS-scoped user client (ctx.supabase)
    const { data, error } = await ctx.supabase.from("funds").select("*");
    
    if (error) {
      return Response.json({ error: error.message }, { status: 500 });
    }
    
    return Response.json({
      success: true,
      message: "Fetched active mutual funds with RLS-scoped user permissions.",
      data
    });
  }),
}
