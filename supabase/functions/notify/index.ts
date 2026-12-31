// Notifications: one Edge Function.
//   GET  /notify/key    the public key a browser needs to say yes
//   POST /notify/send   sends what is due (called by the database)
// Deploy: supabase functions deploy notify --no-verify-jwt
// Anyone may call /send: it only sends what the database says is due, once.
import { Notice, noticeMessage } from "../_shared/notice_texts.ts";
import { Device, makeVapidKeys, push, VapidKeys } from "../_shared/webpush.ts";

const url = Deno.env.get("SUPABASE_URL")!;
const service = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const contact = "https://licheckers.danmclaston.workers.dev";
const headers = { apikey: service, Authorization: `Bearer ${service}`, "Content-Type": "application/json" };

async function db(path: string, init: RequestInit = {}) {
  const res = await fetch(`${url}/rest/v1/${path}`, { ...init, headers: { ...headers, ...init.headers } });
  const text = await res.text();
  if (!res.ok) throw new Error(`db ${path}: ${res.status} ${text}`);
  return text ? JSON.parse(text) : null;
}

let kept: VapidKeys | undefined;
/** The key pair is made once, kept in the database, and never shown. */
async function keys(): Promise<VapidKeys> {
  if (kept) return kept;
  const read = async () => (await db("push_keys?select=public_key,private_jwk"))[0];
  let row = await read();
  if (!row) {
    const k = await makeVapidKeys();
    // Two calls at the same moment: the first one wins, both read it.
    await db("push_keys?on_conflict=one", {
      method: "POST",
      headers: { Prefer: "resolution=ignore-duplicates" },
      body: JSON.stringify({ public_key: k.publicKey, private_jwk: k.privateJwk }),
    });
    row = await read();
  }
  return kept = { publicKey: row.public_key, privateJwk: row.private_jwk };
}

async function send() {
  const due: (Notice & Device)[] = await db("rpc/claim_notices", { method: "POST", body: "{}" });
  if (due.length === 0) return { sent: 0 };
  const k = await keys();
  const results = await Promise.all(due.map(async (n) => {
    const r = await push(n, noticeMessage(n), k, contact);
    if (r === "gone") await db(`push_devices?endpoint=eq.${encodeURIComponent(n.endpoint)}`, { method: "DELETE" });
    return r;
  }));
  return { sent: results.filter((r) => r === "sent").length };
}

const cors = { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Headers": "authorization, apikey, content-type" };
const json = (status: number, body: unknown, extra = {}) =>
  new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json", ...extra } });

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response(null, { headers: cors });
  const route = new URL(req.url).pathname.split("/").filter(Boolean).at(-1);
  try {
    if (route === "key") return json(200, { key: (await keys()).publicKey }, { "Cache-Control": "public, max-age=3600" });
    if (route === "send" && req.method === "POST") return json(200, await send());
    return json(404, { error: "not_found" });
  } catch (e) {
    console.error(e);
    return json(500, { error: "server_error" });
  }
});
