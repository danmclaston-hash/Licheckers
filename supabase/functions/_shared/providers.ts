// One small "adapter" per mobile money network. Every adapter has the same
// three abilities, so the rest of the code never cares which network it is:
//   collect  - ask the player to approve a payment on their phone
//   status   - ask the network what happened to a payment
//   disburse - send money to a player (prizes, withdrawals)
//
// The most important rule: only say "failed" when the network clearly said
// no. After a timeout or a server error nobody knows whether the money moved;
// then the answer is "pending", and we ask again later. Calling that a
// failure would pay a withdrawal twice, or lose a deposit.
import { simulatedEnv, simulator, type Lookup } from "./simulator.ts";

/** "unknown": the network has never heard of this payment. */
export type PayStatus = "pending" | "success" | "failed" | "unknown";

export interface CollectRequest {
  /** Our payment id; the network echoes it back. */
  id: string;
  msisdn: string;
  amount: number;
  currency: string;
  note: string;
}

export interface ProviderResult {
  status: PayStatus;
  /** The network's own id for this payment, when it gives one. */
  providerRef?: string;
  message?: string;
}

export interface PaymentProvider {
  readonly id: string;
  readonly connected: boolean;
  collect(r: CollectRequest): Promise<ProviderResult>;
  status(id: string, direction: "in" | "out"): Promise<ProviderResult>;
  disburse(r: CollectRequest): Promise<ProviderResult>;
}

export class NotConnectedError extends Error {
  constructor(provider: string) {
    super(`${provider} is not connected yet`);
  }
}

type Env = Record<string, string | undefined>;
type Fetch = typeof fetch;

/** A network whose keys are not set yet. */
export class NotConnectedProvider implements PaymentProvider {
  readonly connected = false;
  constructor(readonly id: string) {}
  collect(): Promise<ProviderResult> { throw new NotConnectedError(this.id); }
  status(): Promise<ProviderResult> { throw new NotConnectedError(this.id); }
  disburse(): Promise<ProviderResult> { throw new NotConnectedError(this.id); }
}

/** Send a request that moves money. Null when nobody knows if it arrived
 * (no answer, or the network's own server broke). */
async function send(http: Fetch, url: string, init: RequestInit): Promise<Response | null> {
  try {
    const res = await http(url, { ...init, signal: AbortSignal.timeout(25_000) });
    return res.status >= 500 || res.status === 408 || res.status === 429 ? null : res;
  } catch {
    return null;
  }
}

/** Airtel Money Open API (https://developers.airtel.africa).
 * Secrets: AIRTEL_CLIENT_ID, AIRTEL_CLIENT_SECRET, AIRTEL_BASE_URL
 * (https://openapiuat.airtel.africa for testing, https://openapi.airtel.africa
 * live), AIRTEL_COUNTRY (UG), AIRTEL_CURRENCY (UGX), and for payouts
 * AIRTEL_DISBURSE_PIN (the PIN already encrypted with Airtel's public key,
 * from the Airtel developer portal). */
export class AirtelProvider implements PaymentProvider {
  readonly id = "airtel";
  readonly connected = true;
  private token?: { value: string; until: number };
  constructor(private env: Env, private http: Fetch = fetch) {}

  private get base() { return this.env.AIRTEL_BASE_URL ?? "https://openapiuat.airtel.africa"; }
  private get country() { return this.env.AIRTEL_COUNTRY ?? "UG"; }
  private get currency() { return this.env.AIRTEL_CURRENCY ?? "UGX"; }

  private async auth(): Promise<string> {
    if (this.token && Date.now() < this.token.until) return this.token.value;
    const res = await this.http(`${this.base}/auth/oauth2/token`, {
      method: "POST",
      headers: { "Content-Type": "application/json", Accept: "*/*" },
      body: JSON.stringify({
        client_id: this.env.AIRTEL_CLIENT_ID,
        client_secret: this.env.AIRTEL_CLIENT_SECRET,
        grant_type: "client_credentials",
      }),
    });
    if (!res.ok) throw new Error(`airtel auth ${res.status}`);
    const j = await res.json();
    // Renew a minute early so a token never expires mid-request.
    this.token = { value: j.access_token, until: Date.now() + (Number(j.expires_in ?? 180) - 60) * 1000 };
    return this.token.value;
  }

  private async headers() {
    return {
      "Content-Type": "application/json",
      Accept: "*/*",
      "X-Country": this.country,
      "X-Currency": this.currency,
      Authorization: `Bearer ${await this.auth()}`,
    };
  }

  /** Airtel wants the number WITHOUT the country code. */
  private local(msisdn: string) { return msisdn.slice(-9); }

  /** Did Airtel take the request? Codes ending in 1000 (ambiguous) and 1006
   * (in process) are not a no. */
  private async taken(res: Response | null): Promise<{ no?: string; ref?: string }> {
    if (!res) return {};
    // deno-lint-ignore no-explicit-any
    const j: any = await res.json().catch(() => ({}));
    const code = String(j?.status?.response_code ?? j?.status?.result_code ?? "");
    if ((!res.ok || j?.status?.success === false) && !/(1000|1006)$/.test(code)) {
      return { no: j?.status?.message ?? `airtel ${res.status}` };
    }
    return { ref: j?.data?.transaction?.reference_id };
  }

  private map(code: string | undefined): PayStatus {
    switch (code) {
      case "TS": return "success";
      case "TF": case "TE": return "failed";
      default: return "pending"; // TIP (in progress), TA (ambiguous): ask again later
    }
  }

  async collect(r: CollectRequest): Promise<ProviderResult> {
    const headers = await this.headers(); // no token: nothing was sent
    const answer = await this.taken(await send(this.http, `${this.base}/merchant/v2/payments/`, {
      method: "POST",
      headers,
      body: JSON.stringify({
        reference: r.note.slice(0, 64),
        subscriber: { country: this.country, currency: this.currency, msisdn: this.local(r.msisdn) },
        transaction: { amount: r.amount, country: this.country, currency: this.currency, id: r.id },
      }),
    }));
    return answer.no ? { status: "failed", message: answer.no } : { status: "pending" };
  }

  async status(id: string, direction: "in" | "out"): Promise<ProviderResult> {
    const path = direction === "in"
      ? `/standard/v1/payments/${id}`
      : `/standard/v1/disbursements/${id}`;
    const res = await this.http(this.base + path, { headers: await this.headers() });
    if (res.status === 404) return { status: "unknown" };
    if (!res.ok) return { status: "pending", message: `airtel ${res.status}` };
    const j = await res.json();
    const t = j?.data?.transaction ?? {};
    return { status: this.map(t.status), providerRef: t.airtel_money_id };
  }

  async disburse(r: CollectRequest): Promise<ProviderResult> {
    const pin = this.env.AIRTEL_DISBURSE_PIN;
    if (!pin) throw new NotConnectedError("airtel payouts");
    const headers = await this.headers();
    const answer = await this.taken(await send(this.http, `${this.base}/standard/v1/disbursements/`, {
      method: "POST",
      headers,
      body: JSON.stringify({
        payee: { msisdn: this.local(r.msisdn) },
        reference: r.note.slice(0, 64),
        pin,
        transaction: { amount: r.amount, id: r.id },
      }),
    }));
    return answer.no ? { status: "failed", message: answer.no } : { status: "pending", providerRef: answer.ref };
  }
}

/** MTN Mobile Money Open API (https://momodeveloper.mtn.com).
 * Secrets: MTN_BASE_URL (https://sandbox.momodeveloper.mtn.com for testing),
 * MTN_TARGET_ENV (sandbox / mtnuganda), MTN_CURRENCY (EUR in sandbox, UGX
 * live), MTN_COLLECTION_KEY + MTN_COLLECTION_USER + MTN_COLLECTION_SECRET,
 * MTN_DISBURSE_KEY + MTN_DISBURSE_USER + MTN_DISBURSE_SECRET, and
 * MTN_CALLBACK_URL (optional). */
export class MtnProvider implements PaymentProvider {
  readonly id = "mtn";
  readonly connected = true;
  private tokens = new Map<string, { value: string; until: number }>();
  constructor(private env: Env, private http: Fetch = fetch) {}

  private get base() { return this.env.MTN_BASE_URL ?? "https://sandbox.momodeveloper.mtn.com"; }

  private creds(product: "collection" | "disbursement") {
    const p = product === "collection" ? "COLLECTION" : "DISBURSE";
    const key = this.env[`MTN_${p}_KEY`], user = this.env[`MTN_${p}_USER`], secret = this.env[`MTN_${p}_SECRET`];
    if (!key || !user || !secret) throw new NotConnectedError(`mtn ${product}`);
    return { key, user, secret };
  }

  private async auth(product: "collection" | "disbursement") {
    const hit = this.tokens.get(product);
    if (hit && Date.now() < hit.until) return hit.value;
    const c = this.creds(product);
    const res = await this.http(`${this.base}/${product}/token/`, {
      method: "POST",
      headers: {
        Authorization: "Basic " + btoa(`${c.user}:${c.secret}`),
        "Ocp-Apim-Subscription-Key": c.key,
      },
    });
    if (!res.ok) throw new Error(`mtn auth ${res.status}`);
    const j = await res.json();
    const t = { value: j.access_token as string, until: Date.now() + (Number(j.expires_in ?? 3600) - 60) * 1000 };
    this.tokens.set(product, t);
    return t.value;
  }

  private async headers(product: "collection" | "disbursement", ref?: string) {
    const h: Record<string, string> = {
      Authorization: `Bearer ${await this.auth(product)}`,
      "X-Target-Environment": this.env.MTN_TARGET_ENV ?? "sandbox",
      "Ocp-Apim-Subscription-Key": this.creds(product).key,
      "Content-Type": "application/json",
    };
    if (ref) h["X-Reference-Id"] = ref;
    if (ref && this.env.MTN_CALLBACK_URL) h["X-Callback-Url"] = this.env.MTN_CALLBACK_URL;
    return h;
  }

  private map(s: string | undefined): PayStatus {
    return s === "SUCCESSFUL" ? "success" : s === "FAILED" || s === "REJECTED" ? "failed" : "pending";
  }

  private body(r: CollectRequest, party: "payer" | "payee") {
    return JSON.stringify({
      amount: String(r.amount),
      currency: this.env.MTN_CURRENCY ?? r.currency,
      externalId: r.id,
      [party]: { partyIdType: "MSISDN", partyId: r.msisdn },
      payerMessage: r.note.slice(0, 80),
      payeeNote: r.note.slice(0, 80),
    });
  }

  /** 202: accepted, the request is on its way. 409: we sent this id before. */
  private async ask(url: string, init: RequestInit): Promise<ProviderResult> {
    const res = await send(this.http, url, init);
    if (!res || res.status === 202 || res.status === 409) return { status: "pending" };
    return { status: "failed", message: `mtn ${res.status}` };
  }

  async collect(r: CollectRequest): Promise<ProviderResult> {
    return await this.ask(`${this.base}/collection/v1_0/requesttopay`, {
      method: "POST", headers: await this.headers("collection", r.id), body: this.body(r, "payer"),
    });
  }

  async status(id: string, direction: "in" | "out"): Promise<ProviderResult> {
    const product = direction === "in" ? "collection" : "disbursement";
    const path = direction === "in" ? "requesttopay" : "transfer";
    const res = await this.http(`${this.base}/${product}/v1_0/${path}/${id}`, {
      headers: await this.headers(product),
    });
    if (res.status === 404) return { status: "unknown" };
    if (!res.ok) return { status: "pending", message: `mtn ${res.status}` };
    const j = await res.json();
    return { status: this.map(j.status), providerRef: j.financialTransactionId, message: j.reason?.code ?? j.reason };
  }

  async disburse(r: CollectRequest): Promise<ProviderResult> {
    return await this.ask(`${this.base}/disbursement/v1_0/transfer`, {
      method: "POST", headers: await this.headers("disbursement", r.id), body: this.body(r, "payee"),
    });
  }
}

/** Test money or real money (the platform table in the database). */
export type Money = "test" | "live";

/** The networks for this mode. The two worlds never mix:
 *   test - MTN's and Airtel's own sandbox when sandbox keys are set,
 *          otherwise the built-in simulator. Real keys are refused.
 *   live - real keys only.
 * M-Pesa and Orange get an adapter when their countries open. */
export function providersFor(
  money: Money, env: Env, lookup: Lookup, http: Fetch = fetch,
): Map<string, PaymentProvider> {
  const live = money === "live";
  const pretend = simulator(lookup);
  const m = new Map<string, PaymentProvider>();
  const add = (id: string, hasKeys: boolean, realKeys: boolean, make: (e: Env, f: Fetch) => PaymentProvider) =>
    m.set(id, hasKeys && realKeys === live ? make(env, http)
      : live || hasKeys ? new NotConnectedProvider(id)
      : make(simulatedEnv, pretend));
  add("mtn", !!(env.MTN_COLLECTION_KEY && env.MTN_COLLECTION_USER && env.MTN_COLLECTION_SECRET),
    (env.MTN_TARGET_ENV ?? "sandbox") !== "sandbox", (e, f) => new MtnProvider(e, f));
  add("airtel", !!(env.AIRTEL_CLIENT_ID && env.AIRTEL_CLIENT_SECRET),
    env.AIRTEL_BASE_URL === "https://openapi.airtel.africa", (e, f) => new AirtelProvider(e, f));
  return m;
}
