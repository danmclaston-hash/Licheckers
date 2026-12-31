// Deletes picture files that nobody uses any more: one Edge Function.
//   POST /tidy   (called by the database while public.file_trash has rows)
// Deploy: supabase functions deploy tidy --no-verify-jwt
// Anyone may call it: it only deletes what the database put in the trash.
import { tidy } from "../_shared/tidy.ts";

const url = Deno.env.get("SUPABASE_URL")!;
const service = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

Deno.serve(async (req) => {
  if (req.method !== "POST") return new Response(null, { status: 405 });
  try {
    return Response.json({ deleted: await tidy(url, service) });
  } catch (e) {
    console.error(e);
    return Response.json({ error: "server_error" }, { status: 500 });
  }
});
