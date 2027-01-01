// The notifications in every language of the app. {name}: the other player,
// or the tournament in the messages about one.

export type NoticeKind =
  | "friend_asked" | "friend_accepted" | "match_asked" | "match_accepted" | "match_cancelled"
  | "match_soon" | "match_now" | "sponsor_waiting" | "sponsor_approved" | "sponsor_refused" | "invite_here"
  | "tour_soon" | "tour_now" | "tour_cancelled" | "password_changed" | "payout_changed";

const texts: Record<string, Record<NoticeKind, string>> = {
  en: {
    friend_asked: "{name} wants to be your friend",
    friend_accepted: "{name} is now your friend",
    match_asked: "{name} asks you for a game",
    match_accepted: "{name} said yes to your game",
    match_cancelled: "{name} cancelled your game",
    match_soon: "Your game with {name} starts in 10 minutes",
    match_now: "Your game with {name} starts now",
    sponsor_waiting: "Check the sponsor of {name}",
    sponsor_approved: "The sponsor of {name} is approved",
    sponsor_refused: "The sponsor of {name} was refused. The sponsor fee is back in your wallet",
    invite_here: "{name} is here for your game. Tap to play",
    tour_soon: "{name} starts in 10 minutes",
    tour_now: "{name} starts now. Tap to play",
    tour_cancelled: "{name} did not take place. Your entry fee, if you paid one, is back in your wallet",
    password_changed: "Your password was changed. Not you? Open Settings and sign out the other devices",
    payout_changed: "The number for your prizes was changed. Not you? Open the app and check it",
  },
  fr: {
    friend_asked: "{name} veut être votre ami",
    friend_accepted: "{name} est maintenant votre ami",
    match_asked: "{name} vous propose une partie",
    match_accepted: "{name} a accepté votre partie",
    match_cancelled: "{name} a annulé votre partie",
    match_soon: "Votre partie avec {name} commence dans 10 minutes",
    match_now: "Votre partie avec {name} commence maintenant",
    sponsor_waiting: "Vérifiez le sponsor de {name}",
    sponsor_approved: "Le sponsor de {name} est approuvé",
    sponsor_refused: "Le sponsor de {name} a été refusé. Les frais sont revenus dans votre portefeuille",
    invite_here: "{name} est là pour votre partie. Touchez pour jouer",
    tour_soon: "{name} commence dans 10 minutes",
    tour_now: "{name} commence maintenant. Touchez pour jouer",
    tour_cancelled: "{name} n'a pas eu lieu. Vos frais d'entrée, si vous en avez payé, sont revenus dans votre portefeuille",
    password_changed: "Votre mot de passe a été changé. Pas vous ? Ouvrez les réglages et déconnectez les autres appareils",
    payout_changed: "Le numéro pour vos prix a été changé. Pas vous ? Ouvrez l'application et vérifiez",
  },
  sw: {
    friend_asked: "{name} anataka kuwa rafiki yako",
    friend_accepted: "{name} sasa ni rafiki yako",
    match_asked: "{name} anakuomba mchezo",
    match_accepted: "{name} amekubali mchezo wako",
    match_cancelled: "{name} ameghairi mchezo wenu",
    match_soon: "Mchezo wako na {name} unaanza baada ya dakika 10",
    match_now: "Mchezo wako na {name} unaanza sasa",
    sponsor_waiting: "Kagua mdhamini wa {name}",
    sponsor_approved: "Mdhamini wa {name} amekubaliwa",
    sponsor_refused: "Mdhamini wa {name} amekataliwa. Ada imerudi kwenye pochi yako",
    invite_here: "{name} yuko hapa kwa mchezo wenu. Gusa ucheze",
    tour_soon: "{name} inaanza baada ya dakika 10",
    tour_now: "{name} inaanza sasa. Gusa ucheze",
    tour_cancelled: "{name} haikufanyika. Ada yako, kama ulilipa, imerudi kwenye pochi yako",
    password_changed: "Nenosiri lako limebadilishwa. Si wewe? Fungua mipangilio na uondoe vifaa vingine",
    payout_changed: "Namba ya zawadi zako imebadilishwa. Si wewe? Fungua programu uangalie",
  },
  lg: {
    friend_asked: "{name} ayagala kubeera mukwano gwo",
    friend_accepted: "{name} kati mukwano gwo",
    match_asked: "{name} akusaba omuzannyo",
    match_accepted: "{name} akkirizza omuzannyo gwo",
    match_cancelled: "{name} asazizzaamu omuzannyo gwammwe",
    match_soon: "Omuzannyo gwo ne {name} gutandika mu ddakiika 10",
    match_now: "Omuzannyo gwo ne {name} gutandika kati",
    sponsor_waiting: "Kebera omuvujjirizi wa {name}",
    sponsor_approved: "Omuvujjirizi wa {name} akkiriziddwa",
    sponsor_refused: "Omuvujjirizi wa {name} agaaniddwa. Ssente zikomyewo mu nsawo yo",
    invite_here: "{name} ali wano okuzannya naawe. Nyiga ozannye",
    tour_soon: "{name} zitandika mu ddakiika 10",
    tour_now: "{name} zitandika kati. Nyiga ozannye",
    tour_cancelled: "{name} tezaabaawo. Ssente z'okuyingira, bw'oba wasasula, zikomyewo mu nsawo yo",
    password_changed: "Ekigambo kyo eky'okuyingira kikyusiddwa. Si ggwe? Ggulawo enteekateeka oggyemu ebyuma ebirala",
    payout_changed: "Ennamba y'ebirabo byo ekyusiddwa. Si ggwe? Ggulawo app okebere",
  },
  ar: {
    friend_asked: "{name} يريد أن يكون صديقك",
    friend_accepted: "{name} أصبح صديقك",
    match_asked: "{name} يطلب منك مباراة",
    match_accepted: "{name} وافق على مباراتك",
    match_cancelled: "{name} ألغى مباراتكما",
    match_soon: "مباراتك مع {name} تبدأ بعد 10 دقائق",
    match_now: "مباراتك مع {name} تبدأ الآن",
    sponsor_waiting: "راجع راعي {name}",
    sponsor_approved: "تمت الموافقة على راعي {name}",
    sponsor_refused: "رُفض راعي {name}. عادت الرسوم إلى محفظتك",
    invite_here: "{name} هنا لمباراتكما. المس للعب",
    tour_soon: "{name} تبدأ بعد 10 دقائق",
    tour_now: "{name} تبدأ الآن. المس للعب",
    tour_cancelled: "لم تُقم {name}. إن دفعت رسوم دخول فقد عادت إلى محفظتك",
    password_changed: "تم تغيير كلمة مرورك. لست أنت؟ افتح الإعدادات وأخرج الأجهزة الأخرى",
    payout_changed: "تم تغيير رقم جوائزك. لست أنت؟ افتح التطبيق وتحقق",
  },
  pt: {
    friend_asked: "{name} quer ser seu amigo",
    friend_accepted: "{name} agora é seu amigo",
    match_asked: "{name} pede uma partida com você",
    match_accepted: "{name} aceitou a sua partida",
    match_cancelled: "{name} cancelou a partida de vocês",
    match_soon: "Sua partida com {name} começa em 10 minutos",
    match_now: "Sua partida com {name} começa agora",
    sponsor_waiting: "Verifique o patrocinador de {name}",
    sponsor_approved: "O patrocinador de {name} foi aprovado",
    sponsor_refused: "O patrocinador de {name} foi recusado. A taxa voltou para a sua carteira",
    invite_here: "{name} está aqui para a partida. Toque para jogar",
    tour_soon: "{name} começa em 10 minutos",
    tour_now: "{name} começa agora. Toque para jogar",
    tour_cancelled: "{name} não aconteceu. A sua taxa de entrada, se pagou, voltou para a sua carteira",
    password_changed: "A sua senha foi alterada. Não foi você? Abra as definições e termine a sessão nos outros aparelhos",
    payout_changed: "O número dos seus prémios foi alterado. Não foi você? Abra a aplicação e verifique",
  },
  es: {
    friend_asked: "{name} quiere ser tu amigo",
    friend_accepted: "{name} ahora es tu amigo",
    match_asked: "{name} te pide una partida",
    match_accepted: "{name} aceptó tu partida",
    match_cancelled: "{name} canceló vuestra partida",
    match_soon: "Tu partida con {name} empieza en 10 minutos",
    match_now: "Tu partida con {name} empieza ahora",
    sponsor_waiting: "Revisa el patrocinador de {name}",
    sponsor_approved: "El patrocinador de {name} está aprobado",
    sponsor_refused: "El patrocinador de {name} fue rechazado. La tarifa volvió a tu cartera",
    invite_here: "{name} está aquí para la partida. Toca para jugar",
    tour_soon: "{name} empieza en 10 minutos",
    tour_now: "{name} empieza ahora. Toca para jugar",
    tour_cancelled: "{name} no se celebró. Tu cuota, si pagaste, volvió a tu cartera",
    password_changed: "Tu contraseña ha cambiado. ¿No fuiste tú? Abre los ajustes y cierra la sesión en los otros dispositivos",
    payout_changed: "El número para tus premios ha cambiado. ¿No fuiste tú? Abre la aplicación y revísalo",
  },
};

export interface Notice { kind: NoticeKind; data: { name?: string; match?: string; code?: string; tour?: string }; lang: string }

/** What the service worker shows. A tap opens the right page of the app. */
export function noticeMessage(n: Notice) {
  const text = (texts[n.lang] ?? texts.en)[n.kind];
  return {
    title: "Licheckers",
    body: text.replace("{name}", n.data.name ?? ""),
    open: n.data.code
      ? `invite-${n.data.code}`
      : n.data.tour
      ? `tour-${n.data.tour}`
      : /^(sponsor|password|payout)_/.test(n.kind) ? "" : "friends",
    // A newer message about the same game, link or tournament takes the place of the older one.
    tag: n.data.match ?? n.data.code ?? n.data.tour ?? n.kind,
  };
}
export const noticeLanguages = Object.keys(texts);
export const noticeKinds = Object.keys(texts.en) as NoticeKind[];
