// Licheckers payments: one Edge Function, four routes (see handlers.ts).
// Deploy: supabase functions deploy payments --no-verify-jwt
// (the callback route is called by the networks, which have no Supabase
// token; every other route checks the player's token itself).
import { RestDb, userFromToken } from "../_shared/db.ts";
import { callback, deposit, Deps, HttpError, reconcile, status, withdraw } from "../_shared/handlers.ts";
import { providersFromEnv } from "../_shared/providers.ts";

const env = Deno.env.toObject();
const url = env.SUPABASE_URL!;
const deps: Deps = {
  db: new RestDb(url, env.SUPABASE_SERVICE_ROLE_KEY!, env.SUPABASE_ANON_KEY!),
  providers: providersFromEnv(env),
  userOf: (t) => userFromToken(url, env.SUPABASE_ANON_KEY!, t),
};

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, apikey, content-type",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
};

function json(status: number, body: unknown) {
  return new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response(null, { headers: cors });
  const u = new URL(req.url);
  const parts = u.pathname.split("/").filter(Boolean); // [..., "payments", route, provider?]
  const at = parts.indexOf("payments");
  const route = parts[at + 1] ?? "";
  const token = req.headers.get("Authorization")?.replace(/^Bearer /, "") ?? null;
  try {
    const body = req.method === "POST" ? await req.json().catch(() => ({})) : {};
    switch (route) {
      case "deposit": return json(200, await deposit(deps, token, body));
      case "withdraw": return json(200, await withdraw(deps, token, body));
      case "status": return json(200, await status(deps, token, u.searchParams.get("id")));
      case "callback": return json(200, await callback(deps, parts[at + 2] ?? "", body));
      case "reconcile":
        if (!env.CRON_SECRET || req.headers.get("x-cron-secret") !== env.CRON_SECRET) {
          return json(401, { error: "not_allowed" });
        }
        return json(200, await reconcile(deps));
      case "providers":
        return json(200, [...deps.providers.values()].map((p) => ({ id: p.id, connected: p.connected })));
    }
    return json(404, { error: "not_found" });
  } catch (e) {
    if (e instanceof HttpError) return json(e.status, { error: e.code });
    console.error(e);
    return json(500, { error: "server_error" });
  }
});
