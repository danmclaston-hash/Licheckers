import { assertEquals, assertRejects } from "./assert.ts";
import { Db, Payment } from "../_shared/db.ts";
import { callback, deposit, Deps, HttpError, reconcile, status, withdraw } from "../_shared/handlers.ts";
import { normalizeMsisdn, ugandaNetwork } from "../_shared/msisdn.ts";
import { AirtelProvider, providersFromEnv } from "../_shared/providers.ts";

/** A pretend database that behaves like the real functions. */
class FakeDb implements Db {
  payments = new Map<string, Payment & { idempotency_key: string }>();
  balances = new Map<string, number>();
  payout = new Map<string, { provider: string; msisdn: string }>();
  n = 0;
  bal(u: string) { return this.balances.get(u) ?? 0; }
  insertPayment(p: Parameters<Db["insertPayment"]>[0]) {
    for (const x of this.payments.values()) {
      if (x.idempotency_key === p.idempotency_key) return Promise.reject(new Error("duplicate key"));
    }
    const id = crypto.randomUUID();
    const row = { ...p, id, status: "pending" as const, provider_ref: null, created_at: new Date(0).toISOString() };
    this.payments.set(id, row);
    return Promise.resolve(row);
  }
  getPayment(id: string) { return Promise.resolve(this.payments.get(id) ?? null); }
  findByProviderRef(provider: string, ref: string) {
    return Promise.resolve([...this.payments.values()].find((p) => p.provider === provider && p.provider_ref === ref) ?? null);
  }
  setProviderRef(id: string, ref: string) { this.payments.get(id)!.provider_ref = ref; return Promise.resolve(); }
  confirmDeposit(id: string) {
    const p = this.payments.get(id)!;
    if (p.status === "pending") { p.status = "success"; this.balances.set(p.user_id, this.bal(p.user_id) + p.amount); }
    return Promise.resolve();
  }
  confirmWithdrawal(id: string) { const p = this.payments.get(id)!; if (p.status === "pending") p.status = "success"; return Promise.resolve(); }
  failPayment(id: string) {
    const p = this.payments.get(id)!;
    if (p.status !== "pending") return Promise.resolve();
    p.status = "failed";
    if (p.direction === "out") this.balances.set(p.user_id, this.bal(p.user_id) + p.amount);
    return Promise.resolve();
  }
  held = new Set<string>();
  async requestWithdrawal(token: string, amount: number, key: string) {
    const user = token.replace("tok-", "");
    if (this.held.has(user)) throw new Error("payout details changed recently");
    if (this.bal(user) < amount) throw new Error("not enough money in the wallet");
    const d = this.payout.get(user)!;
    const p = await this.insertPayment({ user_id: user, direction: "out", provider: d.provider, msisdn: d.msisdn, amount, idempotency_key: key });
    this.balances.set(user, this.bal(user) - amount);
    return p.id;
  }
  payoutDetails(u: string) { return Promise.resolve(this.payout.get(u) ?? null); }
  pendingPayments() { return Promise.resolve([...this.payments.values()].filter((p) => p.status === "pending")); }
}

function deps(db = new FakeDb(), env: Record<string, string> = { PAYMENTS_SANDBOX: "true" }): Deps & { db: FakeDb } {
  return {
    db,
    providers: providersFromEnv(env),
    userOf: (t) => Promise.resolve(t.startsWith("tok-") ? t.slice(4) : null),
  };
}

Deno.test("phone numbers are written the way networks want them", () => {
  assertEquals(normalizeMsisdn("0772 123 456"), "256772123456");
  assertEquals(normalizeMsisdn("+256-750-123456"), "256750123456");
  assertEquals(normalizeMsisdn("750123456"), "256750123456");
  assertEquals(normalizeMsisdn("0712 345 678", "KE"), "254712345678");
  assertEquals(normalizeMsisdn("12345"), null);
  assertEquals(normalizeMsisdn("07721234567"), null);
  assertEquals(ugandaNetwork("256772123456"), "mtn");
  assertEquals(ugandaNetwork("256750123456"), "airtel");
});

Deno.test("networks without keys say 'not connected'", async () => {
  const d = deps(new FakeDb(), {});
  const e = await assertRejects(
    () => deposit(d, "tok-u1", { provider: "airtel", msisdn: "0750123456", amount: 5000, key: "abcdefgh1" }),
    HttpError,
  );
  assertEquals(e.code, "provider_not_connected");
  for (const id of ["mtn", "orange", "mpesa"]) assertEquals(d.providers.get(id)!.connected, false);
});

Deno.test("deposit: pending, then credited once after the network confirms", async () => {
  const d = deps();
  const r = await deposit(d, "tok-u1", { provider: "sandbox", msisdn: "0750123456", amount: 5000, key: "abcdefgh1" });
  assertEquals(r.status, "pending");
  assertEquals(d.db.bal("u1"), 0); // nothing until confirmed
  assertEquals((await status(d, "tok-u1", r.id)).status, "success");
  await status(d, "tok-u1", r.id);
  assertEquals(d.db.bal("u1"), 5000);
});

Deno.test("deposit checks: sign-in, amount, number, own payments only", async () => {
  const d = deps();
  const body = { provider: "sandbox", msisdn: "0750123456", amount: 5000, key: "abcdefgh2" };
  assertEquals((await assertRejects(() => deposit(d, null, body), HttpError)).code, "not_signed_in");
  assertEquals((await assertRejects(() => deposit(d, "tok-u1", { ...body, amount: 100 }), HttpError)).code, "bad_amount");
  assertEquals((await assertRejects(() => deposit(d, "tok-u1", { ...body, msisdn: "12" }), HttpError)).code, "bad_number");
  const r = await deposit(d, "tok-u1", body);
  assertEquals((await assertRejects(() => status(d, "tok-u2", r.id), HttpError)).code, "no_such_payment");
});

Deno.test("a callback is only a hint: we ask the network ourselves", async () => {
  const d = deps();
  // Number ending in 0: the sandbox network says it FAILED.
  const r = await deposit(d, "tok-u1", { provider: "sandbox", msisdn: "0750123450", amount: 5000, key: "abcdefgh3" });
  // A fake "success" callback must not credit anything.
  await callback(d, "sandbox", { transaction: { id: r.id, status: "TS" } });
  assertEquals(d.db.bal("u1"), 0);
  assertEquals(d.db.payments.get(r.id)!.status, "failed");
  // Unknown payments are ignored quietly.
  assertEquals((await callback(d, "sandbox", { transaction: { id: "nope" } })).ok, true);
});

Deno.test("withdraw: needs details and balance; a failed payout is refunded", async () => {
  const d = deps();
  assertEquals((await assertRejects(() => withdraw(d, "tok-u1", { amount: 2000, key: "abcdefgh4" }), HttpError)).code, "no_payout_details");
  d.db.payout.set("u1", { provider: "sandbox", msisdn: "256750123450" }); // ends in 0: fails
  d.db.balances.set("u1", 5000);
  assertEquals((await assertRejects(() => withdraw(d, "tok-u1", { amount: 9000, key: "abcdefgh5" }), HttpError)).code, "not_enough_money");
  const r = await withdraw(d, "tok-u1", { amount: 2000, key: "abcdefgh6" });
  assertEquals(r.status, "failed");
  assertEquals(d.db.bal("u1"), 5000);
  d.db.payout.set("u1", { provider: "sandbox", msisdn: "256750123451" });
  assertEquals((await withdraw(d, "tok-u1", { amount: 2000, key: "abcdefgh7" })).status, "success");
  assertEquals(d.db.bal("u1"), 3000);
});

Deno.test("withdrawals wait after the payout number changed", async () => {
  const d = deps();
  d.db.payout.set("u1", { provider: "sandbox", msisdn: "256750123451" });
  d.db.balances.set("u1", 5000);
  d.db.held.add("u1");
  const e = await assertRejects(() => withdraw(d, "tok-u1", { amount: 2000, key: "abcdefgh9" }), HttpError);
  assertEquals(e.code, "payout_hold");
  assertEquals(d.db.bal("u1"), 5000);
});

Deno.test("reconcile settles payments whose callback never came", async () => {
  const d = deps();
  await deposit(d, "tok-u1", { provider: "sandbox", msisdn: "0750123456", amount: 7000, key: "abcdefgh8" });
  assertEquals((await reconcile(d)).settled, 1);
  assertEquals(d.db.bal("u1"), 7000);
});

Deno.test("Airtel adapter sends the documented requests", async () => {
  const calls: { url: string; body?: unknown; headers?: HeadersInit }[] = [];
  const fakeFetch = (url: string | URL | Request, init?: RequestInit) => {
    const u = String(url);
    calls.push({ url: u, body: init?.body ? JSON.parse(String(init.body)) : undefined, headers: init?.headers });
    if (u.endsWith("/auth/oauth2/token")) return Promise.resolve(Response.json({ access_token: "T", expires_in: 180 }));
    if (u.includes("/merchant/v2/payments/")) {
      return Promise.resolve(Response.json({ data: { transaction: { id: "p1", status: "Success." } }, status: { success: true } }));
    }
    if (u.includes("/standard/v1/payments/p1")) {
      return Promise.resolve(Response.json({ data: { transaction: { id: "p1", status: "TS", airtel_money_id: "MP123" } } }));
    }
    return Promise.resolve(new Response("", { status: 404 }));
  };
  const a = new AirtelProvider({ AIRTEL_CLIENT_ID: "id", AIRTEL_CLIENT_SECRET: "s" }, fakeFetch as typeof fetch);
  const r = await a.collect({ id: "p1", msisdn: "256750123456", amount: 5000, currency: "UGX", note: "top-up" });
  assertEquals(r.status, "pending");
  const pay = calls.find((c) => c.url.includes("/merchant/v2/payments/"))!;
  // deno-lint-ignore no-explicit-any
  const b = pay.body as any;
  assertEquals(b.subscriber.msisdn, "750123456"); // without 256
  assertEquals(b.transaction.id, "p1");
  assertEquals((pay.headers as Record<string, string>)["X-Country"], "UG");
  const s = await a.status("p1", "in");
  assertEquals(s.status, "success");
  assertEquals(s.providerRef, "MP123");
  // The token is reused, not fetched for every call.
  assertEquals(calls.filter((c) => c.url.endsWith("/auth/oauth2/token")).length, 1);
});
