// The payment endpoints, written as plain functions so they can be tested
// with a pretend database and pretend networks.
//
//   GET  /payments/options                     -> {money, countries}
//   POST /payments/deposit   {country, provider, msisdn, amount, key} -> {id, status}
//   GET  /payments/status?id=...               -> {id, status}
//   POST /payments/withdraw  {amount, key}     -> {id, status}
//   PUT or POST /payments/callback/<provider>  (from the network) -> {ok}
//   POST /payments/reconcile                   (every 2 minutes)  -> {settled}
//
// Golden rule: a network's callback is only a hint. We always ask the
// network ourselves before any money is credited.

import { Db } from "./db.ts";
import { countries, networkOf, normalizeMsisdn } from "./networks.ts";
import { NotConnectedError, PaymentProvider } from "./providers.ts";

export const MIN_DEPOSIT = 500;
export const MAX_DEPOSIT = 5_000_000;
/** A payment the network still does not know after this time never arrived. */
const LOST_AFTER = 30 * 60 * 1000;

export interface Deps {
  db: Db;
  providers: Map<string, PaymentProvider>;
  /** The signed-in player for a token, or null. */
  userOf(token: string): Promise<string | null>;
  now?: () => number;
}

export class HttpError extends Error {
  constructor(readonly status: number, readonly code: string) { super(code); }
}

/** What the app shows: every country, its networks, and what works today. */
export async function options(d: Deps) {
  return {
    money: await d.db.money(),
    countries: countries.map((c) => ({
      ...c,
      networks: c.networks.map((n) => ({ ...n, connected: c.open && (d.providers.get(n.id)?.connected ?? false) })),
    })),
  };
}

function provider(d: Deps, id: unknown): PaymentProvider {
  const p = typeof id === "string" ? d.providers.get(id) : undefined;
  if (!p) throw new HttpError(400, "unknown_provider");
  if (!p.connected) throw new HttpError(503, "provider_not_connected");
  return p;
}

async function signedIn(d: Deps, token: string | null): Promise<string> {
  const user = token ? await d.userOf(token) : null;
  if (!user) throw new HttpError(401, "not_signed_in");
  return user;
}

/** The app makes one key per attempt, so a double tap is one payment. */
function requestKey(user: string, raw: unknown): string {
  const key = String(raw ?? "");
  if (key.length < 8 || key.length > 80) throw new HttpError(400, "bad_key");
  return `${user}:${key}`;
}

async function notTooMany(d: Deps, user: string) {
  if (await d.db.paymentsSince(user, 60 * 60 * 1000) >= 20) throw new HttpError(429, "too_many");
}

export async function deposit(d: Deps, token: string | null, body: Record<string, unknown>) {
  const user = await signedIn(d, token);
  const country = countries.find((c) => c.code === (body.country ?? "UG"));
  if (!country?.open) throw new HttpError(400, "country_not_open");
  if (!country.networks.some((n) => n.id === body.provider)) throw new HttpError(400, "unknown_provider");
  const p = provider(d, body.provider);
  const amount = Number(body.amount);
  if (!Number.isInteger(amount) || amount < MIN_DEPOSIT || amount > MAX_DEPOSIT) {
    throw new HttpError(400, "bad_amount");
  }
  const msisdn = normalizeMsisdn(String(body.msisdn ?? ""), country);
  if (!msisdn) throw new HttpError(400, "bad_number");
  if ((networkOf(msisdn, country) ?? p.id) !== p.id) throw new HttpError(400, "wrong_network");
  const key = requestKey(user, body.key);
  await notTooMany(d, user);

  const pay = await d.db.insertPayment({
    user_id: user, direction: "in", provider: p.id, msisdn, amount, country: country.code, idempotency_key: key,
  });
  return await send(d, p, pay.id, (id) =>
    p.collect({ id, msisdn, amount, currency: country.currency, note: "Licheckers wallet top-up" }));
}

/** Send one payment to its network, exactly once. */
async function send(d: Deps, p: PaymentProvider, id: string, go: (id: string) => ReturnType<PaymentProvider["collect"]>) {
  if (!await d.db.claimSend(id)) return { id, status: (await d.db.getPayment(id))!.status };
  let r;
  try {
    r = await go(id);
  } catch (e) {
    // The adapter only throws BEFORE anything was sent (no keys, no token),
    // so it is safe to close the payment and give the money back.
    await d.db.failPayment(id, e instanceof Error ? e.message : "error");
    if (e instanceof NotConnectedError) throw new HttpError(503, "provider_not_connected");
    console.error(p.id, e);
    throw new HttpError(502, "network_down");
  }
  if (r.providerRef) await d.db.setProviderRef(id, r.providerRef);
  if (r.status === "failed") await d.db.failPayment(id, r.message ?? "refused");
  return { id, status: r.status };
}

/** Ask the network and settle the payment if it is finished. */
export async function settle(d: Deps, paymentId: string) {
  const pay = await d.db.getPayment(paymentId);
  if (!pay) throw new HttpError(404, "no_such_payment");
  if (pay.status !== "pending") return { id: pay.id, status: pay.status };
  const p = d.providers.get(pay.provider);
  if (!p || !p.connected) return { id: pay.id, status: "pending" };
  const r = await p.status(pay.id, pay.direction);
  if (r.status === "success") {
    if (pay.direction === "in") await d.db.confirmDeposit(pay.id, r.providerRef);
    else await d.db.confirmWithdrawal(pay.id, r.providerRef);
  } else if (r.status === "failed") {
    await d.db.failPayment(pay.id, r.message ?? "refused");
  } else if (r.status === "unknown") {
    const age = (d.now ?? Date.now)() - Date.parse(pay.created_at);
    if (age < LOST_AFTER) return { id: pay.id, status: "pending" };
    await d.db.failPayment(pay.id, "never reached the network");
    return { id: pay.id, status: "failed" };
  }
  return { id: pay.id, status: r.status };
}

export async function status(d: Deps, token: string | null, id: string | null) {
  const user = await signedIn(d, token);
  if (!id) throw new HttpError(400, "bad_id");
  const pay = await d.db.getPayment(id);
  if (!pay || pay.user_id !== user) throw new HttpError(404, "no_such_payment");
  return await settle(d, id);
}

const refusals: [string, string][] = [
  ["not enough", "not_enough_money"], ["changed recently", "payout_hold"],
  ["wait 24 hours", "prize_hold"], ["paused", "account_paused"], ["payout details", "no_payout_details"],
];

export async function withdraw(d: Deps, token: string | null, body: Record<string, unknown>) {
  const user = await signedIn(d, token);
  const amount = Number(body.amount);
  if (!Number.isInteger(amount) || amount < 1000 || amount > MAX_DEPOSIT) throw new HttpError(400, "bad_amount");
  const key = requestKey(user, body.key);
  const to = await d.db.payoutDetails(user);
  if (!to) throw new HttpError(400, "no_payout_details");
  const p = provider(d, to.provider);
  await notTooMany(d, user);
  // The database takes the money off the balance (or refuses).
  let id: string;
  try {
    id = await d.db.requestWithdrawal(user, amount, key);
  } catch (e) {
    const msg = e instanceof Error ? e.message : "";
    const why = refusals.find(([text]) => msg.includes(text));
    if (why) throw new HttpError(400, why[1]);
    throw e;
  }
  const currency = countries.find((c) => c.code === to.country)!.currency;
  return await send(d, p, id, () =>
    p.disburse({ id, msisdn: to.msisdn, amount, currency, note: "Licheckers withdrawal" }));
}

/** A network tells us something changed. We find the payment and check
 * with the network ourselves (settle). Unknown payments are ignored. */
export async function callback(d: Deps, providerId: string, body: Record<string, unknown>) {
  // deno-lint-ignore no-explicit-any
  const b = body as any;
  const id = String(b?.transaction?.id ?? b?.externalId ?? "");
  if (!/^[0-9a-f-]{36}$/i.test(id)) return { ok: true };
  const pay = await d.db.getPayment(id);
  if (pay && pay.provider === providerId) await settle(d, pay.id);
  return { ok: true };
}

/** Settles payments whose callback never came. Anyone may call it: it only
 * asks the networks what is true, at most once a minute. */
export async function reconcile(d: Deps) {
  if (!await d.db.claimReconcile()) return { settled: 0 };
  let settled = 0;
  for (const p of await d.db.pendingPayments(60 * 1000)) {
    try {
      const r = await settle(d, p.id);
      if (r.status !== "pending") settled++;
    } catch (e) {
      console.error("reconcile", p.id, e);
    }
  }
  return { settled };
}
