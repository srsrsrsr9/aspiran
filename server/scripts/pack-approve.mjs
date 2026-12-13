// Publishes, or takes back, a pack that is already on the server, without a click per item on the desk.
//   npm run approve -- <pack id>      approve every draft in the pack (English, plus Hindi where it has Hindi)
//   npm run unapprove -- <pack id>    back to drafts: nothing from the pack shows in the app until approved again
// The pack id is the "packId" in the pack's manifest.json (also shown under Packs on the desk), e.g. syllabus-2026-12-13.
// npm run import approves what it imports by itself; this is for packs imported earlier as drafts, and for undo.
// Needs EDITOR_TOKEN (and BASE for production), as import-pack does.
import { fileURLToPath } from "node:url";

export async function approvePack({ BASE, TOKEN, pack, ids, undo = false }) {
  const res = await fetch(`${BASE}/desk/api/packs/${encodeURIComponent(pack)}/approve`, {
    method: "POST",
    headers: { authorization: "Bearer " + TOKEN, "content-type": "application/json" },
    body: JSON.stringify(ids ? { ids, undo } : { undo }),
  });
  const out = await res.json().catch(() => ({}));
  if (res.status === 404 && !out.error) throw new Error("The server doesn't know pack approval yet: deploy the server first (npm run deploy), then run: npm run approve -- " + pack);
  if (!res.ok) throw new Error(out.error ?? `Approval failed (${res.status})`);
  const n = out.done.length;
  if (undo) console.log(`\nTook back ${n} item${n === 1 ? "" : "s"} from pack ${pack}: they are drafts again and gone from the app.`);
  else console.log(`\nPublished ${n} item${n === 1 ? "" : "s"} from pack ${pack} (${out.hindi} with Hindi). They are in the app now.`);
  for (const h of out.held ?? []) console.log(`  held as a draft: ${h.id}: ${h.why.join("; ")}`);
  if (!undo && out.held?.length) console.log(`  Fix those and import again, or look at them on the desk: ${BASE}/desk`);
  if (n) console.log(`To take this back: npm run unapprove -- ${pack}`);
  return out;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const BASE = process.env.BASE ?? "http://127.0.0.1:8787";
  const TOKEN = process.env.EDITOR_TOKEN;
  const pack = process.argv.slice(2).find((a) => !a.startsWith("--"));
  if (!pack) throw new Error("Usage: npm run approve -- <pack id>   (or npm run unapprove -- <pack id>)");
  if (!TOKEN) throw new Error("Set EDITOR_TOKEN to the value in your .dev.vars");
  await approvePack({ BASE, TOKEN, pack, undo: process.argv.includes("--undo") });
}
