// Phone numbers for mobile money, written the way the networks want them:
// country code + number, digits only ("256772123456").

export type Country = "UG" | "KE" | "TZ" | "RW" | "CI" | "SN" | "CM";

const codes: Record<Country, string> = {
  UG: "256", KE: "254", TZ: "255", RW: "250", CI: "225", SN: "221", CM: "237",
};

/** Digits only, with the country code. Returns null if it cannot be a
 * mobile number of that country. */
export function normalizeMsisdn(raw: string, country: Country = "UG"): string | null {
  let d = raw.replace(/[\s\-().]/g, "");
  if (d.startsWith("+")) d = d.slice(1);
  if (!/^\d+$/.test(d)) return null;
  const cc = codes[country];
  if (d.startsWith("00" + cc)) d = d.slice(2);
  if (d.startsWith("0")) d = cc + d.slice(1);
  if (!d.startsWith(cc)) d = cc + d;
  const local = d.slice(cc.length);
  // East African mobile numbers have 9 digits after the country code;
  // Côte d'Ivoire has 10, Senegal and Cameroon 9.
  const len = country === "CI" ? 10 : 9;
  return local.length === len ? d : null;
}

/** Which Ugandan network a number belongs to (by its prefix). */
export function ugandaNetwork(msisdn: string): "mtn" | "airtel" | null {
  const p = msisdn.slice(3, 5); // the 2 digits after 256
  if (["77", "78", "76", "79", "31", "39"].includes(p)) return "mtn";
  if (["70", "75", "74", "20"].includes(p)) return "airtel";
  return null;
}
