// The countries and mobile money networks of the wallet: one list, used by
// the payment code and sent to the app (route /payments/options), so a new
// country is added here and nowhere else.

export interface Country {
  code: string;
  /** Country calling code, without "+". */
  dial: string;
  /** Digits of a mobile number after the calling code. */
  digits: number;
  currency: string;
  /** Can players here use the wallet now? */
  open: boolean;
  /** Networks, each with the first digits of its numbers when they are known
   * and numbers cannot move between networks. */
  networks: { id: string; prefixes: string[] }[];
}

export const countries: Country[] = [
  { code: "UG", dial: "256", digits: 9, currency: "UGX", open: true, networks: [
    { id: "mtn", prefixes: ["76", "77", "78", "79", "39", "31"] },
    { id: "airtel", prefixes: ["70", "74", "75", "20"] },
  ] },
  // Next: opened one by one, when the wallet knows their currency.
  { code: "KE", dial: "254", digits: 9, currency: "KES", open: false, networks: [
    { id: "mpesa", prefixes: [] }, { id: "airtel", prefixes: [] },
  ] },
  { code: "TZ", dial: "255", digits: 9, currency: "TZS", open: false, networks: [
    { id: "mpesa", prefixes: [] }, { id: "airtel", prefixes: [] },
  ] },
  { code: "RW", dial: "250", digits: 9, currency: "RWF", open: false, networks: [
    { id: "mtn", prefixes: [] }, { id: "airtel", prefixes: [] },
  ] },
];

/** "0772 123 456" -> "256772123456": calling code and digits only, the way
 * the networks want it. Null when it cannot be a number of that country. */
export function normalizeMsisdn(raw: string, country: Country): string | null {
  let d = raw.replace(/[\s\-().]/g, "").replace(/^\+/, "").replace(/^00/, "");
  if (!/^\d+$/.test(d)) return null;
  if (d.length === country.dial.length + country.digits && d.startsWith(country.dial)) {
    d = d.slice(country.dial.length);
  } else {
    d = d.replace(/^0/, "");
  }
  return d.length === country.digits ? country.dial + d : null;
}

/** The network a number belongs to, when its first digits say so. */
export function networkOf(msisdn: string, country: Country): string | null {
  const local = msisdn.slice(country.dial.length);
  return country.networks.find((n) => n.prefixes.some((p) => local.startsWith(p)))?.id ?? null;
}
