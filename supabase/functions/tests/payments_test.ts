import { assertEquals, assertRejects } from "./assert.ts";
import { Db, NewPayment, Payment } from "../_shared/db.ts";
import { callback, deposit, Deps, HttpError, options, reconcile, status, withdraw } from "../_shared/handlers.ts";
import { countries, networkOf, normalizeMsisdn } from "../_shared/networks.ts";
import { AirtelProvider, Money, MtnProvider, providersFor } from "../_shared/providers.ts";
import { simulatedEnv } from "../_shared/simulator.ts";

const [UG, KE] = countries;
let clock = Date.parse("2027-01-01T12:00:00Z");
const later = (seconds: number) => { clock += seconds * 1000; };

/** A pretend database that behaves like the real functions. */
class FakeDb implements Db {
  payments = new Map<string, Payment & { idempotency_key: string }>();
  balances = new Map<string, number>();
  payout = new Map<string, { provider: string; msisdn: string; country: string }>();
  mode: Money = "test";
  refuse = "";
  reconciles = true;
  bal(u: string) { return this.balances.get(u) ?? 0; }
  money() { return Promise.resolve(this.mode); }
  claimReconcile() { const ok = this.reconciles; this.reconciles = false; return Promise.resolve(ok); }
  insertPayment(p: NewPayment) {
    for (const x of this.payments.values()) if (x.idempotency_key === p.idempotency_key) return Promise.resolve(x);
    const row = { ...p, id: crypto.randomUUID(), status: "pending" as const, provider_ref: null, sent_at: null,
      created_at: new Date(clock).toISOString() };
    this.payments.set(row.id, row);
    return Promise.resolve(row);
  }
  claimSend(id: string) {
    const p = this.payments.get(id)!;
    if (p.sent_at || p.status !== "pending") return Promise.resolve(false);
    p.sent_at = "now";
    return Promise.resolve(true);
  }
  paymentsSince(u: string) { return Promise.resolve([...this.payments.values()].filter((p) => p.user_id === u).length); }
  getPayment(id: string) { return Promise.resolve(this.payments.get(id) ?? null); }
  setProviderRef(id: string, ref: string) { this.payments.get(id)!.provider_ref = ref; return Promise.resolve(); }
  confirmDeposit(id: string) {
    const p = this.payments.get(id)!;
    if (p.status !== "success") { p.status = "success"; this.balances.set(p.user_id, this.bal(p.user_id) + p.amount); }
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
  async requestWithdrawal(user: string, amount: number, key: string) {
    for (const x of this.payments.values()) if (x.idempotency_key === key) return x.id;
    if (this.refuse) throw new Error(this.refuse);
    if (this.bal(user) < amount) throw new Error("not enough money in the wallet");
    const d = this.payout.get(user)!;
    const p = await this.insertPayment({ ...d, user_id: user, direction: "out", amount, idempotency_key: key });
    this.balances.set(user, this.bal(user) - amount);
    return p.id;
  }
  payoutDetails(u: string) { return Promise.resolve(this.payout.get(u) ?? null); }
  pendingPayments() { return Promise.resolve([...this.payments.values()].filter((p) => p.status === "pending")); }
}

/** Everything simulated; the simulator uses the test clock. */
function deps(db = new FakeDb(), env: Record<string, string> = {}): Deps & { db: FakeDb } {
  Date.now = () => clock; // the simulator and the sign-in tokens read this
  return {
    db,
    providers: providersFor(db.mode, env, (id) => db.getPayment(id)),
    userOf: (t) => Promise.resolve(t.startsWith("tok-") ? t.slice(4) : null),
    now: () => clock,
  };
}
const code = async (f: () => Promise<unknown>) => (await assertRejects(f, HttpError)).code;
let n = 0;
const ask = (msisdn = "0750123456", provider = "airtel", amount = 5000) =>
  ({ country: "UG", provider, msisdn, amount, key: `attempt-${++n}` });
const payout = (msisdn: string, provider = "airtel") => ({ provider, msisdn, country: "UG" });

Deno.test("phone numbers are written the way networks want them", () => {
  for (const raw of ["0772 123 456", "772123456", "+256 772-123456", "00256772123456", "256772123456"]) {
    assertEquals(normalizeMsisdn(raw, UG), "256772123456");
  }
  assertEquals(normalizeMsisdn("0712 345 678", KE), "254712345678");
  for (const bad of ["12345", "07721234567", "abc", "", "+254712345678"]) assertEquals(normalizeMsisdn(bad, UG), null);
  assertEquals(networkOf("256772123456", UG), "mtn");
  assertEquals(networkOf("256750123456", UG), "airtel");
  assertEquals(networkOf("256720123456", UG), null);
});

Deno.test("the app is told every country, and which networks work", async () => {
  const o = await options(deps());
  assertEquals(o.money, "test");
  assertEquals(o.countries.map((c) => [c.code, c.open]), [["UG", true], ["KE", false], ["TZ", false], ["RW", false]]);
  assertEquals(o.countries[0].networks.map((x) => x.connected), [true, true]);
  assertEquals(o.countries[1].networks.some((x) => x.connected), false);
});

for (const [net, num] of [["mtn", "0772123456"], ["airtel", "0750123456"]]) {
  Deno.test(`${net}: deposit waits, then is credited once`, async () => {
    const d = deps();
    const r = await deposit(d, "tok-u1", ask(num, net));
    assertEquals(r.status, "pending");
    assertEquals((await status(d, "tok-u1", r.id)).status, "pending"); // still on the phone
    assertEquals(d.db.bal("u1"), 0);
    later(6);
    assertEquals((await status(d, "tok-u1", r.id)).status, "success");
    await status(d, "tok-u1", r.id);
    assertEquals(d.db.bal("u1"), 5000);
  });
  Deno.test(`${net}: withdrawal leaves at once; a refused one comes back`, async () => {
    const d = deps();
    d.db.balances.set("u1", 9000);
    const full = "256" + num.slice(1);
    d.db.payout.set("u1", payout(full, net));
    const ok = await withdraw(d, "tok-u1", { amount: 4000, key: "wwwwwwww1" });
    assertEquals([ok.status, d.db.bal("u1")], ["pending", 5000]);
    later(6);
    assertEquals((await status(d, "tok-u1", ok.id)).status, "success");
    d.db.payout.set("u1", payout(full.slice(0, -1) + "0", net));
    const no = await withdraw(d, "tok-u1", { amount: 4000, key: "wwwwwwww2" });
    assertEquals(d.db.bal("u1"), 1000);
    later(6);
    assertEquals((await status(d, "tok-u1", no.id)).status, "failed");
    assertEquals(d.db.bal("u1"), 5000);
  });
}

Deno.test("deposit checks", async () => {
  const d = deps();
  assertEquals(await code(() => deposit(d, null, ask())), "not_signed_in");
  assertEquals(await code(() => deposit(d, "tok-u1", { ...ask(), amount: 100 })), "bad_amount");
  assertEquals(await code(() => deposit(d, "tok-u1", { ...ask(), amount: 1000.5 })), "bad_amount");
  assertEquals(await code(() => deposit(d, "tok-u1", { ...ask(), msisdn: "12" })), "bad_number");
  assertEquals(await code(() => deposit(d, "tok-u1", ask("0772123456", "airtel"))), "wrong_network");
  assertEquals(await code(() => deposit(d, "tok-u1", { ...ask(), country: "KE" })), "country_not_open");
  assertEquals(await code(() => deposit(d, "tok-u1", ask("0750123456", "mpesa"))), "unknown_provider");
  const r = await deposit(d, "tok-u1", ask());
  assertEquals(await code(() => status(d, "tok-u2", r.id)), "no_such_payment");
  for (let i = 0; i < 19; i++) await deposit(d, "tok-u1", ask());
  assertEquals(await code(() => deposit(d, "tok-u1", ask())), "too_many");
});

Deno.test("a double tap is one payment", async () => {
  const d = deps();
  const one = ask();
  const [a, b] = [await deposit(d, "tok-u1", one), await deposit(d, "tok-u1", one)];
  assertEquals(a.id, b.id);
  d.db.balances.set("u1", 5000);
  d.db.payout.set("u1", payout("256750123456"));
  const w = { amount: 2000, key: "same-key-1" };
  await withdraw(d, "tok-u1", w); await withdraw(d, "tok-u1", w);
  assertEquals(d.db.bal("u1"), 3000);
});

Deno.test("a callback is only a hint: we ask the network ourselves", async () => {
  const d = deps();
  const r = await deposit(d, "tok-u1", ask("0750123450")); // ends in 0: the player refuses
  later(6);
  await callback(d, "airtel", { transaction: { id: r.id, status_code: "TS" } }); // a lie
  assertEquals([d.db.bal("u1"), d.db.payments.get(r.id)!.status], [0, "failed"]);
  const m = await deposit(d, "tok-u1", ask("0772123456", "mtn"));
  later(6);
  await callback(d, "airtel", { transaction: { id: m.id } }); // wrong network: ignored
  assertEquals(d.db.bal("u1"), 0);
  await callback(d, "mtn", { externalId: m.id, status: "SUCCESSFUL" });
  assertEquals(d.db.bal("u1"), 5000);
  for (const junk of [{}, { transaction: { id: "x' or 1=1" } }, { externalId: 5 }]) {
    assertEquals((await callback(d, "mtn", junk)).ok, true);
  }
});

Deno.test("why a withdrawal is refused reaches the player", async () => {
  const d = deps();
  const go = () => withdraw(d, "tok-u1", { amount: 2000, key: `refused-${++n}` });
  assertEquals(await code(go), "no_payout_details");
  d.db.payout.set("u1", payout("256750123451"));
  assertEquals(await code(go), "not_enough_money");
  d.db.balances.set("u1", 5000);
  for (const [text, want] of [["payout details changed recently", "payout_hold"],
    ["new prizes wait 24 hours", "prize_hold"], ["this account is paused", "account_paused"]]) {
    d.db.refuse = text;
    assertEquals(await code(go), want);
  }
  assertEquals(d.db.bal("u1"), 5000);
});

Deno.test("reconcile settles payments nobody asked about, at most once a minute", async () => {
  const d = deps();
  await deposit(d, "tok-u1", ask());
  later(6);
  assertEquals((await reconcile(d)).settled, 1);
  assertEquals(d.db.bal("u1"), 5000);
  await deposit(d, "tok-u1", ask());
  later(6);
  assertEquals((await reconcile(d)).settled, 0);
});

// The mistake that costs real money: a withdrawal goes out, the answer gets
// lost, we call it failed, give the money back, and the player has it twice.
for (const net of ["mtn", "airtel"] as const) {
  for (const trouble of ["timeout", "500", "lost"] as const) {
    Deno.test(`${net}: ${trouble} during a withdrawal never pays twice`, async () => {
      const db = new FakeDb();
      const d = deps(db);
      let reached = trouble !== "lost";
      const http = ((url: string, init?: RequestInit) => {
        if (/token/.test(url)) return Promise.resolve(Response.json({ access_token: "T", expires_in: 3600 }));
        if (init?.method === "POST") {
          return trouble === "500" ? Promise.resolve(new Response("oops", { status: 500 })) : Promise.reject(new Error("timeout"));
        }
        if (!reached) return Promise.resolve(new Response("{}", { status: 404 }));
        return Promise.resolve(Response.json(net === "mtn"
          ? { status: "SUCCESSFUL", financialTransactionId: "F1" }
          : { data: { transaction: { status: "TS", airtel_money_id: "A1" } } }));
      }) as typeof fetch;
      d.providers.set(net, net === "mtn" ? new MtnProvider(simulatedEnv, http) : new AirtelProvider(simulatedEnv, http));
      db.balances.set("u1", 5000);
      db.payout.set("u1", payout(net === "mtn" ? "256772123456" : "256750123456", net));
      const r = await withdraw(d, "tok-u1", { amount: 5000, key: "trouble-1" });
      assertEquals([r.status, db.bal("u1")], ["pending", 0]);
      const now = await status(d, "tok-u1", r.id);
      if (trouble !== "lost") {
        assertEquals([now.status, db.bal("u1")], ["success", 0]);
      } else {
        // The network does not know it yet: wait, then give the money back.
        assertEquals([now.status, db.bal("u1")], ["pending", 0]);
        later(31 * 60);
        assertEquals((await status(d, "tok-u1", r.id)).status, "failed");
        assertEquals(db.bal("u1"), 5000);
      }
      reached = true;
    });
  }
}

Deno.test("no token from the network: nothing was sent, the money comes back", async () => {
  const db = new FakeDb();
  const d = deps(db);
  d.providers.set("mtn", new MtnProvider(simulatedEnv, (() => Promise.resolve(new Response("", { status: 401 }))) as typeof fetch));
  db.balances.set("u1", 5000);
  db.payout.set("u1", payout("256772123456", "mtn"));
  assertEquals(await code(() => withdraw(d, "tok-u1", { amount: 5000, key: "notoken-1" })), "network_down");
  assertEquals(db.bal("u1"), 5000);
});

Deno.test("test money and real money never mix", () => {
  const keys = { MTN_COLLECTION_KEY: "k", MTN_COLLECTION_USER: "u", MTN_COLLECTION_SECRET: "s",
    AIRTEL_CLIENT_ID: "i", AIRTEL_CLIENT_SECRET: "s" };
  const real = { ...keys, MTN_TARGET_ENV: "mtnuganda", AIRTEL_BASE_URL: "https://openapi.airtel.africa" };
  const on = (money: Money, env: Record<string, string>) =>
    ["mtn", "airtel"].map((x) => providersFor(money, env, () => Promise.resolve(null)).get(x)!.connected);
  assertEquals(on("test", {}), [true, true]); // the simulator
  assertEquals(on("test", keys), [true, true]); // the networks' sandboxes
  assertEquals(on("test", real), [false, false]); // real keys refused while testing
  assertEquals(on("live", {}), [false, false]); // no simulator with real money
  assertEquals(on("live", keys), [false, false]); // no sandbox with real money
  assertEquals(on("live", real), [true, true]);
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
