"""Puts the Aspiran logo on every video the Campaigns plan points at (Pooja, 10 Dec 2026: "add Aspiran logo in images
and videos to be posted across social media").

The originals stay as they are (the app and the website keep showing them clean). Each video gets a copy with the logo
badge (video-badge.png, the logo on a dark pill) in the top-left corner, stored in R2 under media/social/...:
  https://app.aspiran.in/media/ca/2001-20/203-basic-structure.mp4 -> media/social/ca/2001-20/203-basic-structure.mp4
  https://aspiran.in/media/not-alone/01-five-desks.hi.mp4         -> media/social/web/media/not-alone/01-five-desks.hi.mp4
Admin's "Download video" buttons open the social/ copy; until a copy exists the server sends the original.

Run on the Mac (needs ffmpeg and a wrangler login), from any folder:
  python3 <repo>/artefacts/brand/kit/logo_videos.py            # all of them, skipping ones already done
  python3 <repo>/artefacts/brand/kit/logo_videos.py --dry-run  # list only
Uploads go through <repo>/server with --env production (the "chotu" account).
Safe to stop and run again: done files are listed in ~/Documents/logo-videos/done.txt.
"""
import json, os, re, subprocess, sys, urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
APP = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
BADGE = os.path.join(HERE, "video-badge.png")
SERVER = os.path.join(APP, "server")
WORK = os.path.expanduser("~/Documents/logo-videos")
BUCKET = "upsc-pods-media"
EXTRA = ["https://aspiran.in/dispatch/video/trailer.mp4", "https://aspiran.in/dispatch/video/trailer-vertical.mp4"]


def urls():
  src = open(os.path.join(APP, "server", "src", "campaign-plan.ts"), encoding="utf-8").read()
  posts = json.loads(re.search(r"const POSTS: PlanPost\[\] = (\[.*?\]);\n", src, re.S).group(1))
  found = {u for p in posts for u in re.findall(r"https?://[^\s),;]+\.mp4", p.get("notes") or "")}
  return sorted(found | set(EXTRA))


def social_key(u):
  m = re.match(r"https://app\.aspiran\.in/media/(.+)$", u)
  if m:
    return "social/" + m.group(1)
  m = re.match(r"https://aspiran\.in/(.+)$", u)
  return "social/web/" + m.group(1) if m else None


def size_of(path):
  out = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height", "-of", "json", path],
                       capture_output=True, text=True, check=True).stdout
  s = json.loads(out)["streams"][0]
  return s["width"], s["height"]


def stamp(src, dst):
  w, h = size_of(src)
  bh = max(24, round(min(w, h) * 0.08) // 2 * 2)
  m = round(min(w, h) * 0.05)
  subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", src, "-i", BADGE, "-filter_complex",
                  f"[1]scale=-2:{bh}[b];[0][b]overlay=x={m}:y={m}", "-c:v", "libx264", "-preset", "medium", "-crf", "22",
                  "-pix_fmt", "yuv420p", "-c:a", "copy", "-movflags", "+faststart", dst], check=True)


def main():
  dry = "--dry-run" in sys.argv
  os.makedirs(WORK, exist_ok=True)
  done_file = os.path.join(WORK, "done.txt")
  done = set(open(done_file).read().split()) if os.path.exists(done_file) else set()
  todo = [u for u in urls() if social_key(u) and social_key(u) not in done]
  print(f"{len(todo)} videos to stamp ({len(done)} done before)")
  if dry:
    print("\n".join(todo)); return
  for i, u in enumerate(todo, 1):
    key = social_key(u)
    raw, out = os.path.join(WORK, "in.mp4"), os.path.join(WORK, "out.mp4")
    try:
      req = urllib.request.Request(u, headers={"user-agent": "aspiran-logo-videos"})
      with urllib.request.urlopen(req, timeout=120) as r, open(raw, "wb") as f:
        f.write(r.read())
      stamp(raw, out)
      # --env production picks the "chotu" account from wrangler.jsonc (without it wrangler can't tell which account).
      put = subprocess.run(["npx", "wrangler", "r2", "object", "put", f"{BUCKET}/{key}", "--remote", "--env", "production", "--file", out,
                            "--content-type", "video/mp4", "--cache-control", "public, max-age=86400"],
                           cwd=SERVER, capture_output=True, text=True)
      if put.returncode:
        raise RuntimeError("upload failed: " + " ".join((put.stderr or put.stdout).split())[-300:])
      with open(done_file, "a") as f:
        f.write(key + "\n")
      print(f"[{i}/{len(todo)}] ok   {key}")
    except Exception as e:  # one bad file doesn't stop the rest; run again later for it
      print(f"[{i}/{len(todo)}] FAIL {u}: {str(e)[-300:]}")
  print("Done. Admin's Download video buttons now give the logo versions.")


if __name__ == "__main__":
  main()
