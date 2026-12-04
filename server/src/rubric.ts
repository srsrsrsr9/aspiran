/**
 * Answer Studio's rubric (answers.ts) and the reader for the model's reply. No imports, so the tests can load it.
 */

export const RUBRIC = ["directive", "structure", "content", "examples", "conclusion"] as const;
/**
 * Marks out of 10 per part (owner, 4 Dec 2026: Marks Back shows marks out of 10, 15 for a 250-word answer; this replaces
 * the 14 Nov "no number scores" rule for Answer Studio). Scaled by outOf / 10. Bands stay for older app builds.
 */
export const MAX_MARKS = { directive: 2, structure: 1.5, content: 3, examples: 2, conclusion: 1.5 } as const;
const half = (n: number) => Math.round(n * 2) / 2;
/** Where the model gave no usable mark, one from the band: a fair middle of each. */
const BAND_SHARE = { below: 0.3, at: 0.55, above: 0.8 } as const;
type Area = (typeof RUBRIC)[number];
type Band = "below" | "at" | "above";

export const wordsIn = (t: string) => t.trim().split(/\s+/).filter(Boolean).length;
export const clip = (v: unknown, n: number) => String(v ?? "").replace(/\s+/g, " ").trim().slice(0, n);
const band = (v: unknown): Band => {
  const s = String(v ?? "").toLowerCase();
  return s.startsWith("above") ? "above" : s.startsWith("below") ? "below" : "at";
};

type Lab = { slug: string; title: string; url: string };
type Check = { q: string; options: string[]; answer: number };

/** Up to 2 multiple-choice checks on what the answer missed (Marks Back); anything malformed is dropped. */
const readChecks = (v: unknown): Check[] => (Array.isArray(v) ? v : []).map((c: any) => {
  const options = (Array.isArray(c?.options) ? c.options : Array.isArray(c?.o) ? c.o : []).map((o: unknown) => clip(o, 140)).filter(Boolean).slice(0, 4);
  const answer = Number(c?.answer ?? c?.a);
  return { q: clip(c?.q, 240), options, answer };
}).filter((c) => c.q && c.options.length >= 2 && Number.isInteger(c.answer) && c.answer >= 0 && c.answer < c.options.length).slice(0, 2);

/** Band movement between a first answer and its rewrite: "up", "same" or "down" per part, null where either is missing. */
export function moved(before: Record<string, unknown> | null | undefined, after: Record<string, { band: Band }>) {
  if (!before || typeof before !== "object") return null;
  const rank = { below: 0, at: 1, above: 2 } as const;
  const out = {} as Record<Area, "up" | "same" | "down" | null>;
  for (const k of RUBRIC) {
    const b = String(before[k] ?? "");
    out[k] = b in rank ? (rank[after[k].band] > rank[b as Band] ? "up" : rank[after[k].band] < rank[b as Band] ? "down" : "same") : null;
  }
  return out;
}

/**
 * The model's JSON, read leniently: fenced or with text around it, and every field checked. Null if unusable.
 * `lab` looks up a lab slug the model picked for a part; a slug it doesn't know is dropped, never shown.
 */
export function readFeedback(raw: string, typedWords: number | null, lab: (slug: string) => Lab | undefined = () => undefined, outOf = 10) {
  const m = raw.match(/\{[\s\S]*\}/);
  if (!m) return null;
  let o: any;
  try { o = JSON.parse(m[0]); } catch { return null; }
  if (!o || typeof o !== "object" || !o.areas) return null;
  const areas = {} as Record<Area, { band: Band; marks: number; max: number; note: string; fix: string; lab: Lab | null }>;
  for (const k of RUBRIC) {
    const a = o.areas[k] ?? {};
    const b = band(a.band);
    // A lab only where the part fell short: an "above" part needs no winning back.
    const l = b === "above" ? undefined : lab(String(a.lab ?? "").trim().toLowerCase());
    const max = MAX_MARKS[k] * outOf / 10;
    const given = Number(a.marks);
    const marks = Number.isFinite(given) && a.marks !== null && a.marks !== "" ? Math.min(max, Math.max(0, half(given))) : half(max * BAND_SHARE[b]);
    areas[k] = { band: b, marks, max, note: clip(a.note, 300), fix: clip(a.fix, 300), lab: l ? { slug: l.slug, title: l.title, url: l.url } : null };
  }
  if (RUBRIC.every((k) => !areas[k].note && !areas[k].fix)) return null;
  const sk = o.skeleton ?? {};
  return {
    // A typed answer's count is ours; the model only counts handwriting.
    wordCount: typedWords ?? Math.max(0, Math.round(Number(o.wordCount) || 0)),
    readable: o.readable !== false,
    areas,
    skeleton: {
      intro: clip(sk.intro, 300),
      body: (Array.isArray(sk.body) ? sk.body : []).map((b: unknown) => clip(b, 200)).filter(Boolean).slice(0, 8),
      conclusion: clip(sk.conclusion, 300),
    },
    summary: clip(o.summary, 300),
    check: readChecks(o.check),
    score: half(RUBRIC.reduce((t, k) => t + areas[k].marks, 0)),
    outOf,
  };
}
