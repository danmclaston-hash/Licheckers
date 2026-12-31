// A tiny database client over Supabase's REST API, with no outside
// libraries (so it is easy to test and has nothing to keep updated).

import type { Money } from "./providers.ts";

type Fetch = typeof fetch;

export interface Payment {
  id: string;
  user_id: string;
  direction: "in" | "out";
  provider: string;
  msisdn: string;
  amount: number;
  status: "pending" | "success" | "failed";
  provider_ref: string | null;
  created_at: string;
  sent_at: string | null;
  country: string;
}

export type NewPayment =
  & Pick<Payment, "user_id" | "direction" | "provider" | "msisdn" | "amount" | "country">
  & { idempotency_key: string };

/** What the payment handlers need from the database. */
export interface Db {
  money(): Promise<Money>;
  /** The new payment, or the one already made with the same key. */
  insertPayment(p: NewPayment): Promise<Payment>;
  /** True only the first time: one payment is sent to the network once. */
  claimSend(id: string): Promise<boolean>;
  paymentsSince(userId: string, ms: number): Promise<number>;
  /** True at most once a minute. */
  claimReconcile(): Promise<boolean>;
  getPayment(id: string): Promise<Payment | null>;
  setProviderRef(id: string, ref: string): Promise<void>;
  confirmDeposit(id: string, ref?: string): Promise<void>;
  confirmWithdrawal(id: string, ref?: string): Promise<void>;
  failPayment(id: string, reason: string): Promise<void>;
  /** The database checks the balance, holds and pauses. Returns the payment id. */
  requestWithdrawal(userId: string, amount: number, key: string): Promise<string>;
  payoutDetails(userId: string): Promise<{ provider: string; msisdn: string; country: string } | null>;
  /** Payments still pending after [olderThanMs] (for the reconcile job). */
  pendingPayments(olderThanMs: number): Promise<Payment[]>;
}

export class RestDb implements Db {
  constructor(
    private url: string,
    private serviceKey: string,
    private http: Fetch = fetch,
  ) {}

  private h(): Record<string, string> {
    return { apikey: this.serviceKey, Authorization: `Bearer ${this.serviceKey}`, "Content-Type": "application/json" };
  }

  private async call(path: string, init: RequestInit): Promise<unknown> {
    const res = await this.http(`${this.url}/rest/v1/${path}`, init);
    const text = await res.text();
    if (!res.ok) throw new Error(`db ${path}: ${res.status} ${text}`);
    return text ? JSON.parse(text) : null;
  }

  private rpc(name: string, args: Record<string, unknown> = {}) {
    return this.call(`rpc/${name}`, { method: "POST", headers: this.h(), body: JSON.stringify(args) });
  }

  async money(): Promise<Money> {
    const rows = await this.call("platform?select=money", { headers: this.h() }) as { money: Money }[];
    return rows[0].money;
  }

  async insertPayment(p: NewPayment): Promise<Payment> {
    const made = await this.call("payments?on_conflict=idempotency_key", {
      method: "POST",
      headers: { ...this.h(), Prefer: "return=representation,resolution=ignore-duplicates" },
      body: JSON.stringify(p),
    }) as Payment[];
    if (made[0]) return made[0];
    const key = encodeURIComponent(p.idempotency_key);
    return (await this.call(`payments?idempotency_key=eq.${key}&select=*`, { headers: this.h() }) as Payment[])[0];
  }

  async claimSend(id: string): Promise<boolean> {
    const rows = await this.call(`payments?id=eq.${encodeURIComponent(id)}&sent_at=is.null&status=eq.pending`, {
      method: "PATCH",
      headers: { ...this.h(), Prefer: "return=representation" },
      body: JSON.stringify({ sent_at: new Date().toISOString() }),
    }) as Payment[];
    return rows.length === 1;
  }

  async paymentsSince(userId: string, ms: number): Promise<number> {
    const from = encodeURIComponent(new Date(Date.now() - ms).toISOString());
    const rows = await this.call(
      `payments?user_id=eq.${encodeURIComponent(userId)}&created_at=gt.${from}&select=id&limit=100`,
      { headers: this.h() },
    ) as unknown[];
    return rows.length;
  }

  async claimReconcile(): Promise<boolean> {
    return await this.rpc("claim_reconcile") as boolean;
  }

  async getPayment(id: string): Promise<Payment | null> {
    const rows = await this.call(`payments?id=eq.${encodeURIComponent(id)}&select=*`, { headers: this.h() }) as Payment[];
    return rows[0] ?? null;
  }

  async setProviderRef(id: string, ref: string): Promise<void> {
    await this.call(`payments?id=eq.${encodeURIComponent(id)}`, {
      method: "PATCH", headers: this.h(), body: JSON.stringify({ provider_ref: ref }),
    });
  }

  async confirmDeposit(id: string, ref?: string) { await this.rpc("confirm_deposit", { p_payment: id, p_provider_ref: ref ?? null }); }
  async confirmWithdrawal(id: string, ref?: string) { await this.rpc("confirm_withdrawal", { p_payment: id, p_provider_ref: ref ?? null }); }
  async failPayment(id: string, reason: string) { await this.rpc("fail_payment", { p_payment: id, p_reason: reason }); }

  async requestWithdrawal(userId: string, amount: number, key: string): Promise<string> {
    return await this.rpc("request_withdrawal", { p_user: userId, p_amount: amount, p_key: key }) as string;
  }

  async pendingPayments(olderThanMs: number): Promise<Payment[]> {
    const before = new Date(Date.now() - olderThanMs).toISOString();
    return await this.call(
      `payments?status=eq.pending&created_at=lt.${encodeURIComponent(before)}&select=*&order=created_at&limit=200`,
      { headers: this.h() },
    ) as Payment[];
  }

  async payoutDetails(userId: string) {
    const rows = await this.call(`payout_details?user_id=eq.${encodeURIComponent(userId)}&select=provider,msisdn,country`, { headers: this.h() }) as { provider: string; msisdn: string; country: string }[];
    return rows[0] ?? null;
  }
}

/** Who owns a sign-in token (asks Supabase Auth). */
export async function userFromToken(url: string, anonKey: string, token: string, http: Fetch = fetch): Promise<string | null> {
  const res = await http(`${url}/auth/v1/user`, { headers: { apikey: anonKey, Authorization: `Bearer ${token}` } });
  if (!res.ok) return null;
  const j = await res.json();
  return typeof j?.id === "string" ? j.id : null;
}
