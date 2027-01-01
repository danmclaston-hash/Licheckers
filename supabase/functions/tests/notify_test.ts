import { noticeKinds, noticeLanguages, noticeMessage } from "../_shared/notice_texts.ts";
import { encrypt, fromB64, makeVapidKeys, push, toB64, vapidHeader } from "../_shared/webpush.ts";

function eq(a: unknown, b: unknown, what = "") {
  if (JSON.stringify(a) !== JSON.stringify(b)) throw new Error(`${what}: ${JSON.stringify(a)} is not ${JSON.stringify(b)}`);
}

Deno.test("encryption gives the exact answer of the official example (RFC 8291)", async () => {
  const pub = "BP4z9KsN6nGRTbVYI_c7VJSPQTBtkgcy27mlmlMoZIIgDll6e3vCYLocInmYWAmS6TlzAC8wEqKK6PBru3jl7A8";
  const raw = fromB64(pub);
  const jwk = { kty: "EC", crv: "P-256", x: toB64(raw.slice(1, 33)), y: toB64(raw.slice(33)) };
  const alg = { name: "ECDH", namedCurve: "P-256" };
  const sender = {
    publicKey: await crypto.subtle.importKey("jwk", jwk, alg, true, []),
    privateKey: await crypto.subtle.importKey(
      "jwk", { ...jwk, d: "yfWPiYE-n46HLnH0KqZOF1fJJU3MYrct3AELtAQ-oRw" }, alg, true, ["deriveBits"]),
  };
  const body = await encrypt("When I grow up, I want to be a watermelon", {
    endpoint: "", auth: "BTBZMqHH6r4Tts7J_aSIgg",
    p256dh: "BCVxsr7N_eNgVRqvHtD0zTZsEc6-VV-JvLexhqUzORcxaOzi6-AYWXvTBHm4bjyPjs7Vd8pZGH6SRpkNtoIAiw4",
  }, fromB64("DGv6ra1nlYgDCS1FRnbzlw"), sender);
  eq(toB64(body),
    "DGv6ra1nlYgDCS1FRnbzlwAAEABBBP4z9KsN6nGRTbVYI_c7VJSPQTBtkgcy27mlmlMoZIIgDll6e3vCYLocInmYWAmS6TlzAC8wEqKK6PBru3jl7A_yl95bQpu6cVPTpK4Mqgkf1CXztLVBSt2Ks3oZwbuwXPXLWyouBWLVWGNWQexSgSxsj_Qulcy4a-fN");
});

Deno.test("the sender's note is signed with our key, for that push service only", async () => {
  const k = await makeVapidKeys();
  const h = await vapidHeader("https://fcm.googleapis.com/fcm/send/abc", k, "https://licheckers.example", 0);
  const [, token, key] = h.match(/^vapid t=(.+), k=(.+)$/)!;
  const [head, claim, sig] = token.split(".");
  const pub = await crypto.subtle.importKey("raw", fromB64(key), { name: "ECDSA", namedCurve: "P-256" }, false, ["verify"]);
  eq(await crypto.subtle.verify({ name: "ECDSA", hash: "SHA-256" }, pub, fromB64(sig), new TextEncoder().encode(`${head}.${claim}`)), true, "signature");
  eq(JSON.parse(atob(claim.replace(/-/g, "+").replace(/_/g, "/"))),
    { aud: "https://fcm.googleapis.com", exp: 43200, sub: "https://licheckers.example" });
});

Deno.test("what the push service answers", async () => {
  const k = await makeVapidKeys();
  const device = { endpoint: "https://x.example/1", p256dh: (await makeVapidKeys()).publicKey, auth: toB64(new Uint8Array(16)) };
  const answer = (status: number) => push(device, {}, k, "https://a.example", () => Promise.resolve(new Response(null, { status })));
  eq([await answer(201), await answer(410), await answer(404), await answer(500)], ["sent", "gone", "gone", "failed"]);
  eq(await push(device, {}, k, "https://a.example", () => Promise.reject(new Error("no net"))), "failed");
});

Deno.test("every notification exists in every language", () => {
  eq(noticeLanguages.sort(), ["ar", "en", "es", "fr", "lg", "pt", "sw"]);
  for (const lang of noticeLanguages) {
    for (const kind of noticeKinds) {
      const m = noticeMessage({ kind, lang, data: { name: "Amina" } });
      const named = kind !== "password_changed" && kind !== "payout_changed";
      if (m.body.includes("Amina") !== named || m.body.includes("{")) throw new Error(`${lang} ${kind}`);
    }
  }
});

Deno.test("a call to an invite link opens its waiting room", () => {
  const m = noticeMessage({ kind: "invite_here", lang: "en", data: { name: "Kato", code: "abcd2345" } });
  eq([m.open, m.tag], ["invite-abcd2345", "abcd2345"]);
});

Deno.test("a reminder opens the page of its tournament", () => {
  const m = noticeMessage({ kind: "tour_now", lang: "en", data: { name: "Friday Cup", tour: "AB12CD34" } });
  eq([m.open, m.tag, m.body], ["tour-AB12CD34", "AB12CD34", "Friday Cup starts now. Tap to play"]);
});

Deno.test("a security message opens the app, not the page of friends", () => {
  for (const kind of ["password_changed", "payout_changed"] as const) {
    eq(noticeMessage({ kind, lang: "en", data: {} }).open, "");
  }
});
