import type { Env } from "./shared";

/**
 * The public side of the Google Play listing (Dec 2026): the link the web app shows, and the file Android reads to
 * trust app.aspiran.in for `in.aspiran.app`. Nothing to do with billing (that is play.ts). Both are off until set:
 * - PLAY_LISTING "on": /config carries `play: { url }`, so the web app shows its Play links (get-android.js), and
 *   Chotu on the website stops saying the app is in testing.
 * - PLAY_SIGNING_SHA256: SHA-256 of Play's app-signing certificate (Play Console → App integrity), one or more,
 *   comma-separated. A public value, not a secret. Unset or malformed: /.well-known/assetlinks.json is a 404.
 */
export const PLAY_PACKAGE = "in.aspiran.app";
export const PLAY_URL = `https://play.google.com/store/apps/details?id=${PLAY_PACKAGE}`;

export const playListed = (env: Env) => env.PLAY_LISTING === "on";
export const playConfig = (env: Env) => (playListed(env) ? { url: PLAY_URL } : null);

/** The fingerprints as Android wants them, or null if any is missing or wrong (better no file than a wrong one). */
export function fingerprints(raw: string | undefined): string[] | null {
  const list = String(raw ?? "").split(",").map((s) => s.trim().toUpperCase()).filter(Boolean);
  return list.length && list.every((f) => /^([0-9A-F]{2}:){31}[0-9A-F]{2}$/.test(f)) ? list : null;
}

export function assetLinks(env: Env, req: Request): Response {
  const prints = fingerprints(env.PLAY_SIGNING_SHA256);
  if (!prints || new URL(req.url).hostname === "admin.aspiran.in") return new Response("Not found", { status: 404, headers: { "cache-control": "no-store" } });
  return new Response(JSON.stringify([{
    relation: ["delegate_permission/common.handle_all_urls"],
    target: { namespace: "android_app", package_name: PLAY_PACKAGE, sha256_cert_fingerprints: prints },
  }]), { headers: { "content-type": "application/json", "cache-control": "public, max-age=3600" } });
}

/**
 * Where a Play install came from, for the install's `source`: "play:aspiran-hero", "play:telegram-chai", "play:organic".
 * Every report (Growth, Insights, Marketing) groups by source, so this alone tells Play sign-ups from web ones.
 * `ref` is metrics.ts's cleaned "source/medium/campaign".
 */
export function playSource(ref: string): string {
  const [s, m] = ref.split("/").map((x) => x.replace(/:/g, "-"));
  if (s === "google-play" || (!s && m === "organic")) return "play:organic";
  return `play:${[s, m].filter(Boolean).join("-") || "other"}`.slice(0, 40);
}
