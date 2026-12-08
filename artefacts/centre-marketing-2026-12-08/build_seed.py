import json, re, sys, os, glob
DATA = sys.argv[1]; OUT_JSON = sys.argv[2]; OUT_SQL = sys.argv[3]
TIER1 = {"delhi","new delhi","mumbai","bengaluru","bangalore","hyderabad","chennai","kolkata","pune","ahmedabad"}
TIER3 = {"hazaribagh","davanagere","rishikesh","belagavi","dharwad","mohali"}  # smaller; anything else known is tier 2
BRANDS = [("drishti ias", "Drishti IAS"), ("vision ias", "Vision IAS"), ("khan study group", "KSG"), ("ksg", "KSG"), ("dhyeya", "Dhyeya IAS"),
  ("chahal", "Chahal Academy"), ("chanakya ias", "Chanakya IAS Academy"), ("als ias", "ALS IAS"), ("alternative learning", "ALS IAS"), ("als interactions", "ALS IAS"),
  ("eten", "ETEN IAS"), ("vajirao", "Vajirao"), ("pt education", "PT Education"), ("p.t. education", "PT Education"), ("sachdeva", "Sachdeva"), ("shankar ias", "Shankar IAS Academy"),
  ("rau's", "Rau's IAS"), ("pw onlyias", "PW OnlyIAS"), ("utkarsh", "Utkarsh Classes"), ("iasbaba", "IASbaba"), ("insights ias", "Insights IAS"), ("chandra institute", "Chandra Institute"),
  ("kautilya academy", "Kautilya Academy"), ("analog ias", "Analog IAS"), ("sriram", "Sriram's IAS"), ("impact ias", "Impact IAS Academy")]
def brand_of(name, given):
    if given: return given
    n = name.lower()
    if "banking" in n: return ""
    for k, b in BRANDS:
        if k in n: return b
    return ""
def norm(s): return re.sub(r"[^a-z0-9]", "", s.lower())
def phones(raw):
    mob, land, other = [], [], []
    for part in re.split(r"[,/;]| or ", raw or ""):
        d = re.sub(r"\D", "", part)
        if not d: continue
        std = re.match(r"^\(?0\d{2,4}\)?[\s-]", part.strip())  # an STD code written apart: a landline
        if not std and re.fullmatch(r"(91|0)?[6-9]\d{9}", d): mob.append("+91" + d[-10:])
        elif d.startswith("1800"): continue
        elif re.fullmatch(r"0\d{9,10}", d): land.append(d)
        else: other.append(part.strip())
    return mob, land, other
def url(s):
    s = (s or "").strip()
    if not s or s.upper() == "N.A": return ""
    if not re.match(r"https?://", s): s = "https://" + s
    return s
rows = {}; order = []
for path in sorted(glob.glob(os.path.join(DATA, "*.txt"))):
    meta = {"conf": "medium", "note": "", "fmt": "", "city": None, "src": ""}
    for line in open(path, encoding="utf-8"):
        line = line.rstrip("\n")
        if not line.strip(): continue
        if line.startswith("#"):
            k, _, v = line[1:].partition(" ")
            meta[k] = v.strip(); continue
        f = [x.strip() for x in line.split("|")]
        if meta["city"]:
            city, state = meta["city"].split("|")
            f = [f[0], city, state] + f[1:]
        if meta.get("fmt") == "short":
            f = f[:6] + ["", "", "", "", ""]
        f += [""] * (11 - len(f))
        name, city, state, loc, addr, ph, email, web, owner, role = f[:10]
        given_brand = f[-1] if len(f) > 10 and f[-1] and f[-1] not in (owner, role) and len([x for x in f[10:] if x]) else ""
        if not name: continue
        brand = brand_of(name, given_brand)
        mob, land, other = phones(ph)
        key = (norm(brand or name), city.lower(), norm(loc)[:10] if brand else "")
        r = rows.get(key)
        if not r:
            r = {"name": name, "brand": brand, "city": city, "state": state, "locality": loc, "address": addr, "mob": [], "land": [], "other": [], "email": "", "website": "",
                 "owner_name": "", "owner_role": "", "source_url": meta["src"], "confidence": meta["conf"], "notes": set()}
            rows[key] = r; order.append(key)
        for k, v in (("locality", loc), ("address", addr), ("state", state)):
            if v and not r[k]: r[k] = v
        if email and email.upper() != "N.A" and "@" in email and not r["email"]: r["email"] = email.lower()
        if url(web) and not r["website"]: r["website"] = url(web)
        if owner and owner.upper() != "N.A" and not r["owner_name"]: r["owner_name"], r["owner_role"] = owner, (role if role.upper() != "N.A" else "")
        for m in mob:
            if m not in r["mob"]: r["mob"].append(m)
        for m in land:
            if m not in r["land"]: r["land"].append(m)
        if meta["note"]: r["notes"].add(meta["note"])
        if meta["src"] and meta["src"] != r["source_url"]: r["notes"].add("Also listed on " + re.sub(r"^https?://(www\.)?", "", meta["src"]).split("/")[0] + ".")
out = []
for i, key in enumerate(order, 1):
    r = rows[key]
    nums = r["mob"] + r["land"]
    note = list(sorted(r["notes"]))
    if len(nums) > 1: note.insert(0, "Other numbers: " + ", ".join(nums[1:]) + ".")
    c = r["city"].lower()
    tier = 1 if c in TIER1 else 3 if c in TIER3 else 2
    out.append({"id": "c%04d" % i, "name": r["name"], "brand": r["brand"] or None, "city": r["city"], "state": r["state"] or None, "locality": r["locality"] or None,
        "tier": tier, "address": r["address"] or None, "phone": nums[0] if nums else None, "email": r["email"] or None, "website": r["website"] or None,
        "owner_name": r["owner_name"] or None, "owner_role": r["owner_role"] or None, "source_url": r["source_url"] or None, "confidence": r["confidence"],
        "research_note": " ".join(note) or None, "stage": "owner_found" if r["owner_name"] else "identified"})
json.dump(out, open(OUT_JSON, "w", encoding="utf-8"), ensure_ascii=False, indent=0)
q = lambda v: "NULL" if v is None else str(v) if isinstance(v, int) else "'" + str(v).replace("'", "''") + "'"
cols = ["id", "name", "brand", "city", "state", "locality", "tier", "address", "phone", "email", "website", "owner_name", "owner_role", "source_url", "confidence", "research_note", "stage"]
with open(OUT_SQL, "w", encoding="utf-8") as fh:
    for r in out:
        fh.write(f"INSERT OR IGNORE INTO abm_centres ({', '.join(cols)}, stage_at, created_by, created_at, updated_at) VALUES ({', '.join(q(r[k]) for k in cols)}, '2026-12-08T00:00:00.000Z', 'research 8 Dec 2026', '2026-12-08T00:00:00.000Z', '2026-12-08T00:00:00.000Z');\n")
from collections import Counter
print(len(out), "centres;", sum(1 for r in out if r["phone"]), "with a phone;", sum(1 for r in out if r["owner_name"]), "with an owner;", sum(1 for r in out if r["email"]), "with email")
print(Counter(r["city"] for r in out).most_common())
