// Web Push: a short encrypted message to one browser, through the push
// service of its maker (Google, Mozilla, Apple, Microsoft). Those services
// carry the message but cannot read it.
//   RFC 8291 (encryption), RFC 8188 (format), RFC 8292 (who sends: "VAPID").

export interface Device { endpoint: string; p256dh: string; auth: string }
export interface VapidKeys { publicKey: string; privateJwk: JsonWebKey }

type Bytes = Uint8Array<ArrayBuffer>;
const utf8 = (s: string): Bytes => new TextEncoder().encode(s) as Bytes;
const P256 = { name: "ECDH", namedCurve: "P-256" };

export function toB64(b: Uint8Array): string {
  return btoa(String.fromCharCode(...b)).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}
export function fromB64(s: string): Bytes {
  return Uint8Array.from(atob(s.replace(/-/g, "+").replace(/_/g, "/")), (c) => c.charCodeAt(0));
}
function join(...parts: Uint8Array[]): Bytes {
  const out = new Uint8Array(parts.reduce((n, p) => n + p.length, 0));
  let at = 0;
  for (const p of parts) {
    out.set(p, at);
    at += p.length;
  }
  return out;
}

export async function makeVapidKeys(): Promise<VapidKeys> {
  const pair = await crypto.subtle.generateKey({ name: "ECDSA", namedCurve: "P-256" }, true, ["sign", "verify"]);
  return {
    publicKey: toB64(new Uint8Array(await crypto.subtle.exportKey("raw", pair.publicKey))),
    privateJwk: await crypto.subtle.exportKey("jwk", pair.privateKey),
  };
}

async function hkdf(salt: Bytes, secret: Bytes, info: Bytes, length: number): Promise<Bytes> {
  const key = await crypto.subtle.importKey("raw", secret, "HKDF", false, ["deriveBits"]);
  return new Uint8Array(await crypto.subtle.deriveBits({ name: "HKDF", hash: "SHA-256", salt, info }, key, length * 8));
}

/** The encrypted body. [salt] and [sender] are random; tests give fixed ones. */
export async function encrypt(
  text: string, to: Device,
  salt: Bytes = crypto.getRandomValues(new Uint8Array(16)),
  sender?: CryptoKeyPair,
): Promise<Bytes> {
  sender ??= await crypto.subtle.generateKey(P256, true, ["deriveBits"]) as CryptoKeyPair;
  const theirRaw = fromB64(to.p256dh);
  const theirs = await crypto.subtle.importKey("raw", theirRaw, P256, false, []);
  const ours = new Uint8Array(await crypto.subtle.exportKey("raw", sender.publicKey));
  const shared = new Uint8Array(await crypto.subtle.deriveBits({ name: "ECDH", public: theirs }, sender.privateKey, 256));
  const secret = await hkdf(fromB64(to.auth), shared, join(utf8("WebPush: info\0"), theirRaw, ours), 32);
  const key = await crypto.subtle.importKey(
    "raw", await hkdf(salt, secret, utf8("Content-Encoding: aes128gcm\0"), 16), "AES-GCM", false, ["encrypt"]);
  const iv = await hkdf(salt, secret, utf8("Content-Encoding: nonce\0"), 12);
  // One record; the byte 2 marks the end of the last one.
  const data = await crypto.subtle.encrypt({ name: "AES-GCM", iv }, key, join(utf8(text), new Uint8Array([2])));
  return join(salt, new Uint8Array([0, 0, 16, 0, ours.length]), ours, new Uint8Array(data));
}

/** The signed note "this comes from Licheckers", good for 12 hours. */
export async function vapidHeader(endpoint: string, keys: VapidKeys, contact: string, now = Date.now()): Promise<string> {
  const part = (o: unknown) => toB64(utf8(JSON.stringify(o)));
  const claim = `${part({ typ: "JWT", alg: "ES256" })}.${
    part({ aud: new URL(endpoint).origin, exp: Math.floor(now / 1000) + 12 * 3600, sub: contact })}`;
  const key = await crypto.subtle.importKey("jwk", keys.privateJwk, { name: "ECDSA", namedCurve: "P-256" }, false, ["sign"]);
  const signature = await crypto.subtle.sign({ name: "ECDSA", hash: "SHA-256" }, key, utf8(claim));
  return `vapid t=${claim}.${toB64(new Uint8Array(signature))}, k=${keys.publicKey}`;
}

/** Sends one message. "gone": this device no longer exists, forget it. */
export async function push(
  to: Device, message: unknown, keys: VapidKeys, contact: string, http: typeof fetch = fetch,
): Promise<"sent" | "gone" | "failed"> {
  try {
    const res = await http(to.endpoint, {
      method: "POST",
      headers: {
        Authorization: await vapidHeader(to.endpoint, keys, contact),
        "Content-Encoding": "aes128gcm",
        "Content-Type": "application/octet-stream",
        TTL: "3600", // older than an hour is no use
        Urgency: "high",
      },
      body: await encrypt(JSON.stringify(message), to),
      signal: AbortSignal.timeout(10_000),
    });
    await res.body?.cancel();
    return res.ok ? "sent" : res.status === 404 || res.status === 410 ? "gone" : "failed";
  } catch {
    return "failed";
  }
}
