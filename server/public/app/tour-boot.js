// The tour's fast start (12 Dec 2026). A visitor opening #tour/<topic> (the website's hero player) used to wait for the
// whole app first: app.js and ~35 other files (1.3 MB of code, in two rounds because app.js names most of them only once
// it has arrived), and only then did the tour start downloading the topic. On a phone over 4G that was ~3.6 s of
// "Loading…" before the cover. The tour needs only showreel.js and kulhad.js (~40 KB compressed), and index.html starts
// the topic download with the page. So this draws the cover as soon as those arrive; app.js takes the tour over when
// it is ready (app.js render(): adoptTour), and nothing on screen is redrawn.
//
// index.html loads this instead of app.js for a visitor on the tour; this loads app.js once the cover is up (or after
// 4 s, or at once if the tour can't be drawn). Members (a profile on this device) and every other page get app.js
// straight away, as before.
import * as SR from "./showreel.js";

const tour = /^#tour\//.test(location.hash) && SR.TOPICS.includes(decodeURIComponent(location.hash.slice(6).split("?")[0]));
let member = false;
try { member = localStorage.getItem("upsc:profile") != null; } catch {}

if (!tour || member) window.__startApp?.();
else {
  // Events from before app.js is ready wait here; app.js sends them (adoptTour).
  const queue = [];
  const store = {
    get(k, d = null) { try { const v = localStorage.getItem("upsc:" + k); return v == null ? d : JSON.parse(v); } catch { return d; } },
    set(k, v) { try { localStorage.setItem("upsc:" + k, JSON.stringify(v)); } catch {} },
    del(k) { try { localStorage.removeItem("upsc:" + k); } catch {} },
  };
  const root = document.getElementById("root");
  try {
    SR.init({ store, track: (name, props) => queue.push([name, props]), profile: () => null });
    // The same frame app.js draws an open page in, so taking over changes nothing on screen.
    const main = document.createElement("main"); main.id = "main";
    const shell = document.createElement("div"); shell.className = "shell public";
    main.append(SR.view(location.hash.slice(6)));
    shell.append(main);
    root.replaceChildren(shell);
    window.__tourFast = { hash: location.hash, queue };
  } catch (e) { console.warn("tour-boot", e); window.__tourFast = null; }
  // The rest of the app once the cover (or the offline note) is on screen.
  const ready = () => root?.querySelector(".sr-cover, .sr-top, .sr-loading a");
  let done = false;
  const go = () => { if (done) return; done = true; mo.disconnect(); window.__startApp?.(); };
  const mo = new MutationObserver(() => { if (ready()) requestAnimationFrame(() => setTimeout(go, 0)); });
  if (window.__tourFast) { mo.observe(root, { childList: true, subtree: true }); setTimeout(go, 4000); } else go();
}
