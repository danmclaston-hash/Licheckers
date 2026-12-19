// Licheckers on Cloudflare: the web app (static files) and the game
// server (one Durable Object holding every live game) at /ws.
//
// hub.js is the Dart game server compiled to JavaScript (see
// ../bin/cloudflare.dart). This file only moves WebSocket messages
// between the players and that code.
import "./hub.js";

export class GameHub {
  constructor(state, env) {
    this.sockets = new Map();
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
    );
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

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (url.pathname === "/ws") {
      // One hub for everyone, so any two players can be paired.
      const hub = env.HUB.get(env.HUB.idFromName("main"));
      return hub.fetch(request);
    }
    if (url.pathname === "/health") return new Response("ok");
    return env.ASSETS.fetch(request);
  },
};
