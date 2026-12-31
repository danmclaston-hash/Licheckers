// A pretend MTN and Airtel for testing with no real money and no keys.
//
// It answers the same web requests as the real networks, so the adapters in
// providers.ts run exactly the code they will run with real keys. Only the
// other end is pretend. The number decides what the "player" does:
//
//   ends in 0   refuses to pay
//   ends in 9   never answers
//   ends in 8   answers slowly (30 seconds)
//   any other   approves after 5 seconds

type Fetch = typeof fetch;

/** The payment behind an id (the simulator remembers nothing itself). */
export type Lookup = (id: string) => Promise<{ msisdn: string; created_at: string } | null>;

export const simulatedEnv = {
  MTN_BASE_URL: "https://mtn.simulator",
  MTN_COLLECTION_KEY: "sim", MTN_COLLECTION_USER: "sim", MTN_COLLECTION_SECRET: "sim",
  MTN_DISBURSE_KEY: "sim", MTN_DISBURSE_USER: "sim", MTN_DISBURSE_SECRET: "sim",
  AIRTEL_BASE_URL: "https://airtel.simulator",
  AIRTEL_CLIENT_ID: "sim", AIRTEL_CLIENT_SECRET: "sim", AIRTEL_DISBURSE_PIN: "sim",
};

function outcome(p: { msisdn: string; created_at: string }, now: number): "wait" | "paid" | "refused" {
  const seconds = (now - Date.parse(p.created_at)) / 1000;
  const last = p.msisdn.at(-1);
  if (last === "9") return "wait";
  if (seconds < (last === "8" ? 30 : 5)) return "wait";
  return last === "0" ? "refused" : "paid";
}

export function simulator(lookup: Lookup, now: () => number = Date.now): Fetch {
  return async (input, init) => {
    const u = new URL(String(input));
    const method = init?.method ?? "GET";
    const id = u.pathname.split("/").filter(Boolean).at(-1)!;

    if (u.hostname === "mtn.simulator") {
      if (u.pathname.endsWith("/token/")) return Response.json({ access_token: "sim", expires_in: 3600 });
      if (method === "POST") return new Response(null, { status: 202 });
      const p = await lookup(id);
      if (!p) return Response.json({ code: "RESOURCE_NOT_FOUND" }, { status: 404 });
      const o = outcome(p, now());
      return Response.json({
        status: o === "paid" ? "SUCCESSFUL" : o === "refused" ? "FAILED" : "PENDING",
        reason: o === "refused" ? "APPROVAL_REJECTED" : undefined,
        financialTransactionId: o === "paid" ? `sim-${id}` : undefined,
      });
    }

    if (u.pathname === "/auth/oauth2/token") return Response.json({ access_token: "sim", expires_in: 180 });
    if (method === "POST") {
      const t = JSON.parse(String(init?.body)).transaction;
      return Response.json({ data: { transaction: { id: t.id, status: "TIP" } }, status: { success: true } });
    }
    const p = await lookup(id);
    if (!p) return Response.json({ status: { success: false } }, { status: 404 });
    const o = outcome(p, now());
    return Response.json({
      data: { transaction: {
        id, status: o === "paid" ? "TS" : o === "refused" ? "TF" : "TIP",
        airtel_money_id: o === "paid" ? `sim-${id}` : undefined,
      } },
      status: { success: true },
    });
  };
}
