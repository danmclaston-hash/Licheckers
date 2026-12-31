// Licheckers on Cloudflare: the web app (static files) and the game
// server (one Durable Object holding every live game) at /ws.
//
// hub.js is the Dart game server compiled to JavaScript (see
// ../bin/cloudflare.dart). This file only moves WebSocket messages
// between the players and that code.
import "./hub.js";

export class GameHub {
  constructor(state, env) {
    this.storage = state.storage;
    this.sockets = new Map();
    // First bring back the games and tournaments of before a restart, then open.
    state.blockConcurrencyWhile(async () => {
      const saved = {};
      for (const [key, json] of await this.storage.list()) saved[key] = JSON.parse(json);
      this.start(env, saved);
    });
  }

  start(env, saved) {
    globalThis.licheckers.start(
      env,
      (id, text) => {
        try {
          this.sockets.get(id)?.send(text);
        } catch {
          // The socket closed meanwhile; its close event cleans up.
        }
      },
      (id) => {
        try {
          this.sockets.get(id)?.close(1000, "bye");
        } catch {
          // Already closed.
        }
      },
      JSON.stringify(saved),
      (key, json) => {
        // A game must go on even when saving fails (for example at a limit).
        const failed = (e) => console.error("keep", key, e);
        if (json == null) return void this.storage.delete(key).catch(failed);
        this.storage.put(key, json).catch(failed);
        // Wake up even if every player leaves, so the prizes are paid.
        if (key.startsWith("tour:")) this.storage.setAlarm(Date.now() + 60_000).catch(failed);
      },
    );
  }

  // The game code runs by itself once this object is awake; while a
  // tournament is kept, come back every minute until it is finished.
  async alarm() {
    const open = await this.storage.list({ prefix: "tour:", limit: 1 });
    if (open.size > 0) await this.storage.setAlarm(Date.now() + 60_000);
  }

  async fetch(request) {
    if (request.headers.get("Upgrade") !== "websocket") {
      return new Response("This address is for the game's WebSocket.", { status: 426 });
    }
    const pair = new WebSocketPair();
    const [client, server] = Object.values(pair);
    server.accept();
    const id = crypto.randomUUID();
    this.sockets.set(id, server);
    globalThis.licheckers.open(id);
    server.addEventListener("message", (e) => {
      if (typeof e.data === "string") globalThis.licheckers.message(id, e.data);
    });
    const gone = () => {
      if (this.sockets.delete(id)) globalThis.licheckers.close(id);
    };
    server.addEventListener("close", gone);
    server.addEventListener("error", gone);
    return new Response(null, { status: 101, webSocket: client });
  }
}

// Can the game server save games and ratings? Asks for a table that visitors
// (the public key) may not read, so a missing, wrong or public key shows up here
// and not as lost games. The answer holds no data and is kept for a minute.
let saving = { state: "", until: 0 };
async function savingState(env) {
  if (!env.SUPABASE_SERVICE_KEY) return "no key";
  if (Date.now() < saving.until) return saving.state;
  const key = env.SUPABASE_SERVICE_KEY;
  let state;
  try {
    const res = await fetch(
      `${env.SUPABASE_URL}/rest/v1/player_data?select=key&limit=1`,
      { headers: { apikey: key, Authorization: `Bearer ${key}` } },
    );
    state = res.ok ? "on" : res.status < 500 ? "key refused" : "database not answering";
  } catch {
    state = "database not answering";
  }
  saving = { state, until: Date.now() + 60_000 };
  return state;
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (url.pathname === "/ws") {
      // One hub for everyone, so any two players can be paired.
      const hub = env.HUB.get(env.HUB.idFromName("main"));
      return hub.fetch(request);
    }
    if (url.pathname === "/health") {
      return Response.json({ ok: true, saving: await savingState(env) });
    }
    return env.ASSETS.fetch(request);
  },
};
