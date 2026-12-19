// The payment endpoints, written as plain functions so they can be tested
// with a pretend database and pretend networks.
//
//   POST /payments/deposit   {provider, msisdn, amount, key}  -> {id, status}
//   GET  /payments/status?id=...                             -> {id, status}
//   POST /payments/withdraw  {amount, key}                    -> {id, status}
//   POST /payments/callback/<provider>  (from the network)    -> {ok}
//
// Golden rule: a network's callback is only a hint. We always ask the
// network ourselves before any money is credited.

import { Db } from "./db.ts";
import { normalizeMsisdn } from "./msisdn.ts";
import { NotConnectedError, PaymentProvider } from "./providers.ts";

export const MIN_DEPOSIT = 500;
export const MAX_DEPOSIT = 5_000_000;

export interface Deps {
  db: Db;
  providers: Map<string, PaymentProvider>;
  /** The signed-in player for a token, or null. */
  userOf(token: string): Promise<string | null>;
}

export class HttpError extends Error {
  constructor(readonly status: number, readonly code: string) { super(code); }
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

export async function deposit(d: Deps, token: string | null, body: Record<string, unknown>) {
  const user = await signedIn(d, token);
  const p = provider(d, body.provider);
  const amount = Number(body.amount);
  if (!Number.isInteger(amount) || amount < MIN_DEPOSIT || amount > MAX_DEPOSIT) {
    throw new HttpError(400, "bad_amount");
  }
  const msisdn = normalizeMsisdn(String(body.msisdn ?? ""));
  if (!msisdn) throw new HttpError(400, "bad_number");
  const key = String(body.key ?? "");
  if (key.length < 8 || key.length > 80) throw new HttpError(400, "bad_key");

  const pay = await d.db.insertPayment({
    user_id: user, direction: "in", provider: p.id, msisdn, amount,
    idempotency_key: `${user}:${key}`,
  });
  try {
    const r = await p.collect({ id: pay.id, msisdn, amount, currency: "UGX", note: "Licheckers wallet top-up" });
    if (r.providerRef) await d.db.setProviderRef(pay.id, r.providerRef);
    if (r.status === "failed") {
      await d.db.failPayment(pay.id, r.message ?? "refused");
      return { id: pay.id, status: "failed" };
    }
    return { id: pay.id, status: "pending" };
  } catch (e) {
    await d.db.failPayment(pay.id, e instanceof Error ? e.message : "error");
    if (e instanceof NotConnectedError) throw new HttpError(503, "provider_not_connected");
    throw e;
  }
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
    await d.db.failPayment(pay.id, r.message ?? "failed");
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

export async function withdraw(d: Deps, token: string | null, body: Record<string, unknown>) {
  const user = await signedIn(d, token);
  const amount = Number(body.amount);
  if (!Number.isInteger(amount) || amount < 1000) throw new HttpError(400, "bad_amount");
  const key = String(body.key ?? "");
  if (key.length < 8 || key.length > 80) throw new HttpError(400, "bad_key");
  const details = await d.db.payoutDetails(user);
  if (!details) throw new HttpError(400, "no_payout_details");
  const p = provider(d, details.provider);
  // The database takes the money off the balance (or refuses).
  let id: string;
  try {
    id = await d.db.requestWithdrawal(token!, amount, `${user}:${key}`);
  } catch (e) {
    const msg = e instanceof Error ? e.message : "";
    if (msg.includes("not enough")) throw new HttpError(400, "not_enough_money");
    if (msg.includes("changed recently")) throw new HttpError(400, "payout_hold");
    if (msg.includes("test money")) throw new HttpError(400, "test_money");
    throw e;
  }
  try {
    const r = await p.disburse({ id, msisdn: details.msisdn, amount, currency: "UGX", note: "Licheckers withdrawal" });
    if (r.status === "failed") {
      await d.db.failPayment(id, r.message ?? "refused");
      return { id, status: "failed" };
    }
    if (r.status === "success") await d.db.confirmWithdrawal(id, r.providerRef);
    return { id, status: r.status };
  } catch (e) {
    // Never keep the player's money if the request did not go out.
    await d.db.failPayment(id, e instanceof Error ? e.message : "error");
    if (e instanceof NotConnectedError) throw new HttpError(503, "provider_not_connected");
    throw e;
  }
}

/** A network tells us something changed. We find the payment and check
 * with the network ourselves (settle). Unknown payments are ignored. */
export async function callback(d: Deps, providerId: string, body: Record<string, unknown>) {
  // deno-lint-ignore no-explicit-any
  const b = body as any;
  const ourId: string | undefined =
    b?.transaction?.id ?? b?.externalId ?? b?.referenceId ?? b?.id;
  const theirRef: string | undefined =
    b?.transaction?.airtel_money_id ?? b?.financialTransactionId;
  let pay = ourId ? await d.db.getPayment(ourId).catch(() => null) : null;
  if (!pay && theirRef) pay = await d.db.findByProviderRef(providerId, theirRef);
  if (!pay || pay.provider !== providerId) return { ok: true };
  await settle(d, pay.id);
  return { ok: true };
}

/** Run every few minutes (Supabase cron): settles payments whose callback
 * never came. Protected by the CRON_SECRET header. */
export async function reconcile(d: Deps) {
  let settled = 0;
  for (const p of await d.db.pendingPayments(2 * 60 * 1000)) {
    try {
      const r = await settle(d, p.id);
      if (r.status !== "pending") settled++;
    } catch (e) {
      console.error("reconcile", p.id, e);
    }
  }
  return { settled };
}
