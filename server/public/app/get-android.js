// "Get the Android app" in the web app (Dec 2026). Shown only when the server says the Play listing is public
// (/config's `play`, off by default), only in a browser on Android, and never inside a WebView: the Android app shows
// this same web app in its demo, and an app shouldn't ask its own user to install it. One quiet card in Me, which
// "Not now" puts away for good, and one line on a centre's invite page, which always spells out the code.

let C = null;
export function init(ctx) { C = ctx; }

/** A WebView on Android says "; wv)" (Android's own rule); older ones say "Version/4.0 Chrome/…". */
export const androidBrowser = (ua) => /Android/i.test(ua) && !/;\s*wv\)/.test(ua) && !/Version\/[\d.]+ Chrome\//.test(ua);
const ready = () => !!C?.config?.()?.play?.url && androidBrowser(navigator.userAgent);

/** Play keeps the referrer and hands it to the app on first open (utm only; the app drops anything else). */
export function playLink(url, placement) {
  const ref = new URLSearchParams({ utm_source: "webapp", utm_medium: placement, utm_campaign: "play-link", utm_content: placement });
  return `${url}&referrer=${encodeURIComponent(ref)}`;
}
const a = (placement, cls, text) => C.h("a" + cls, { href: playLink(C.config().play.url, placement), target: "_blank", rel: "noopener" }, text);

/** Me: one card, until it's put away. */
export function meCard(hi) {
  if (!ready() || C.store.get("play:hide")) return null;
  const { h } = C;
  const card = h("div.card", h("strong", hi ? "Android ऐप" : "The Android app"),
    h("p.small.muted", { style: { margin: "2px 0 10px" } }, hi ? "Aspiran अब Google Play पर है। इसी अकाउंट से साइन इन कीजिए।" : "Aspiran is on Google Play. Sign in with the same account."),
    h("div.row", a("me", ".btn", hi ? "Android ऐप लीजिए" : "Get the Android app"),
      h("button.ghost", { onclick: () => { C.store.set("play:hide", true); card.remove(); } }, hi ? "अभी नहीं" : "Not now")));
  return card;
}

/**
 * A centre's invite page: joining here stays the way in. The app can't receive the code from Play (it reads only the
 * utm part of a Play link), so the code is written out to type in there, and it stays saved in this browser too.
 */
export function inviteLine(code, hi, preview) {
  if (!ready()) return null;
  const { h } = C;
  const shown = code.length === 8 ? code.slice(0, 4) + "-" + code.slice(4) : code;
  const box = h("div");
  preview(code).then((p) => {
    if (p?.role !== "student") return; // a staff invite opens the console, not the app
    box.append(h("p.small.muted.center", hi ? "ऐप में जुड़ना चाहते हैं? " : "Rather join in the app? ", a("invite", "", hi ? "Android ऐप लीजिए" : "Get the Android app"),
      hi ? ", फिर Me → Coaching centre में यह कोड डालिए: " : ", then enter this code in Me → Coaching centre: ", h("strong", { style: { whiteSpace: "nowrap" } }, shown)));
  });
  return box;
}
