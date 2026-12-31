// Licheckers payments: one Edge Function (routes: see handlers.ts).
// Deploy: supabase functions deploy payments --no-verify-jwt
// (the callback route is called by the networks, which have no Supabase
// token; every other route checks the player's token itself).
import { RestDb, userFromToken } from "../_shared/db.ts";
import { callback, deposit, Deps, HttpError, options, reconcile, status, withdraw } from "../_shared/handlers.ts";
import { Money, PaymentProvider, providersFor } from "../_shared/providers.ts";

const env = Deno.env.toObject();
const url = env.SUPABASE_URL!;
const db = new RestDb(url, env.SUPABASE_SERVICE_ROLE_KEY!);
const networks = new Map<Money, Map<string, PaymentProvider>>(); // kept, with their sign-in tokens

async function deps(): Promise<Deps> {
  const money = await db.money();
  let providers = networks.get(money);
  if (!providers) networks.set(money, providers = providersFor(money, env, (id) => db.getPayment(id)));
  return { db, providers, userOf: (t) => userFromToken(url, env.SUPABASE_ANON_KEY!, t) };
}

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, apikey, content-type",
  "Access-Control-Allow-Methods": "GET, POST, PUT, OPTIONS",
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
    const body = req.method === "POST" || req.method === "PUT" ? await req.json().catch(() => ({})) : {};
    const d = await deps();
    switch (route) {
      case "deposit": return json(200, await deposit(d, token, body));
      case "withdraw": return json(200, await withdraw(d, token, body));
      case "status": return json(200, await status(d, token, u.searchParams.get("id")));
      case "callback": return json(200, await callback(d, parts[at + 2] ?? "", body));
      case "reconcile": return json(200, await reconcile(d));
      case "options": return json(200, await options(d));
    }
    return json(404, { error: "not_found" });
  } catch (e) {
    if (e instanceof HttpError) return json(e.status, { error: e.code });
    console.error(e);
    return json(500, { error: "server_error" });
  }
});
