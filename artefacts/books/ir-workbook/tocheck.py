import json,sys
wb=json.load(open(sys.argv[1])); name=sys.argv[2]; extra=sys.argv[3:] 
L=[f"# {name} workbook: facts still to check","",
"Draft of 15 December 2026. Each item below was written from standard primary sources (NCERT, ASI, treaty texts, MEA) but has not yet been opened and confirmed line by line. Fix any error in both the English and Hindi text of `workbook.json` (and in the source `.py` file), then rebuild.",""]
for x in extra: L.append(x)
for c in wb['chapters']:
    L+=["",f"## Chapter {c['n']}: {c['title']['en']}",""]
    L+=[f"- [ ] {f}" for f in c['factsToCheck']]
    L+=[f"- [ ] Open source: {s['name']} ({s['url']}): {s['what']}" for s in c['sources']]
open(sys.argv[1].replace('workbook.json','TO-CHECK.md'),'w').write("\n".join(L)+"\n")
print(sum(len(c['factsToCheck'])+len(c['sources']) for c in wb['chapters']),'items')
