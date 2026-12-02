// A tiny database client over Supabase's REST API, with no outside
// libraries (so it is easy to test and has nothing to keep updated).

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
}

/** What the payment handlers need from the database. */
export interface Db {
  insertPayment(p: Omit<Payment, "id" | "status" | "provider_ref" | "created_at"> & { idempotency_key: string }): Promise<Payment>;
  getPayment(id: string): Promise<Payment | null>;
  findByProviderRef(provider: string, ref: string): Promise<Payment | null>;
  setProviderRef(id: string, ref: string): Promise<void>;
  confirmDeposit(id: string, ref?: string): Promise<void>;
  confirmWithdrawal(id: string, ref?: string): Promise<void>;
  failPayment(id: string, reason: string): Promise<void>;
  /** Runs request_withdrawal AS THE PLAYER (their token), so the database
   * itself checks who is asking and their balance. */
  requestWithdrawal(userToken: string, amount: number, key: string): Promise<string>;
  payoutDetails(userId: string): Promise<{ provider: string; msisdn: string } | null>;
  /** Payments still pending after [olderThanMs] (for the reconcile job). */
  pendingPayments(olderThanMs: number): Promise<Payment[]>;
}

export class RestDb implements Db {
  constructor(
    private url: string,
    private serviceKey: string,
    private anonKey: string,
    private http: Fetch = fetch,
  ) {}

  private h(token = this.serviceKey, key = this.serviceKey): Record<string, string> {
    return { apikey: key, Authorization: `Bearer ${token}`, "Content-Type": "application/json" };
  }

  private async call(path: string, init: RequestInit): Promise<unknown> {
    const res = await this.http(`${this.url}/rest/v1/${path}`, init);
    const text = await res.text();
    if (!res.ok) throw new Error(`db ${path}: ${res.status} ${text}`);
    return text ? JSON.parse(text) : null;
  }

  private rpc(name: string, args: Record<string, unknown>, token?: string) {
    return this.call(`rpc/${name}`, {
      method: "POST",
      headers: token ? this.h(token, this.anonKey) : this.h(),
      body: JSON.stringify(args),
    });
  }

  async insertPayment(p: Parameters<Db["insertPayment"]>[0]): Promise<Payment> {
    const rows = await this.call("payments", {
      method: "POST",
      headers: { ...this.h(), Prefer: "return=representation" },
      body: JSON.stringify(p),
    }) as Payment[];
    return rows[0];
  }

  async getPayment(id: string): Promise<Payment | null> {
    const rows = await this.call(`payments?id=eq.${encodeURIComponent(id)}&select=*`, { headers: this.h() }) as Payment[];
    return rows[0] ?? null;
  }

  async findByProviderRef(provider: string, ref: string): Promise<Payment | null> {
    const q = `payments?provider=eq.${encodeURIComponent(provider)}&provider_ref=eq.${encodeURIComponent(ref)}&select=*`;
    const rows = await this.call(q, { headers: this.h() }) as Payment[];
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

  async requestWithdrawal(userToken: string, amount: number, key: string): Promise<string> {
    return await this.rpc("request_withdrawal", { p_amount: amount, p_key: key }, userToken) as string;
  }

  async pendingPayments(olderThanMs: number): Promise<Payment[]> {
    const before = new Date(Date.now() - olderThanMs).toISOString();
    return await this.call(
      `payments?status=eq.pending&created_at=lt.${encodeURIComponent(before)}&select=*&limit=200`,
      { headers: this.h() },
    ) as Payment[];
  }

  async payoutDetails(userId: string) {
    const rows = await this.call(`payout_details?user_id=eq.${encodeURIComponent(userId)}&select=provider,msisdn`, { headers: this.h() }) as { provider: string; msisdn: string }[];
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
