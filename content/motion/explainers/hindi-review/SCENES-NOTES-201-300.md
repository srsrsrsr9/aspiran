# Aspiran scenes job, 9 Dec 2026: notes (DRAFT, for review)

`python3 tools/check_art.py explainers originals` reports: **430 of 430 diagram segments have art; 0 issues**.
426 new scenes, plus the 4 examples in 264-tejas-lca that were left as they were. Nothing else in the files was changed:
the CRLF/LF line endings, key order and `ensure_ascii` style of each file are the same as before. The only extra
change in the diff is the comma that JSON needs after `"say"` when `"art"` follows it.

Scenes run 19 to 36 words (average about 27), close to the length of the owner's four Tejas examples (22 to 31).

## Scenes that were hard to picture well (worth a look by Gemma or the owner)
- **Procedure and law** (236, 237, 238, 281, 284, 285, 287, 288, 299, 300): these stand in as court corridors,
  chambers, committee rooms and files. They are accurate but alike from video to video. A second pass could vary them more.
- **Monetary ideas** (229 seg 5 corridor = a three-landing stairway; 274 seg 5-6 multiplier = pots and coin stacks;
  231 seg 3-4 deficits = a balance and coin stacks; 273 seg 6 "smaller gap" = two ships): these are metaphors, not literal scenes.
- **Quantum** (266 seg 2-3): a switch beside a glowing two-colour sphere and two linked spheres are as literal as this can get.
- **Ballistic vs cruise** (262): missiles are painted in flight over sea or test ranges, with no targets or strikes, so they don't frighten.
- **Two leagues, two cities** (295 seg 1) and **two hotspot-type contrasts** ask the painter to put two places in one frame. FLUX may merge them.
- **Clocks, ballots, phones**: 218 seg 1 and 282 seg 6 show a phone screen, and 236/297 show ballot boxes and slips. If FLUX adds
  numbers or text to these, swap in another scene.

## Rules applied
- No real named person is shown (Clive, Mir Jafar, Gandhi, Dr Ambedkar, Lajpat Rai, Tilak, Besant, Bhabha, Curzon and others).
  Those lines show places, objects or crowds seen from behind instead.
- Monuments (244 Sanchi, 245 Khajuraho, 246 Brihadisvara, 291 Kailasa, 293 Qutb) are painted only from outside. They show no deities,
  carvings of gods or religious symbols. The Sanchi "symbols" line (244 seg 4) shows the gateway and a peepal tree only.
- SERIOUS (212, 223, 240, 254, 256, 296): every scene is calm, with no damage or distress. 254 (tsunami) uses calm seas and a
  quiet monitoring room. 256 (landslides) uses still slopes and terraces. 296 seg 5 (Saunders shooting) is an empty Lahore street
  at dusk. 250 seg 6 (Calcutta violence, NEUTRAL tone) gets the same treatment: an empty street at dawn.
- No TRAGIC explainers were in this set.

## Facts in the narration that may be wrong or need checking (narration NOT changed)
1. **236 seg 2**: the electoral college list gives "Delhi and Puducherry". Since 2019 the J&K Reorganisation Act also adds the
   elected members of the Union Territory of Jammu and Kashmir's assembly. Consider adding it.
2. **255 seg 2**: "the only live one on a chain of volcanoes from Sumatra to Myanmar". Sumatra itself has many active volcanoes
   (for example Sinabung and Marapi). The safe claim is only "India's only confirmed active volcano". Check the source wording.
3. **221 seg 4 / 224 seg 6**: "PFBR went critical for the first time in April 2026". Please confirm against a DAE/PIB release.
   I could not check it.
4. **239 seg 4**: "the sixteenth [FC] kept it at forty-one". Confirm against the 16th FC report / Budget 2026-27.
5. **234 seg 4**: "the first treaty signed by every country in the UN". Strictly, it was *ratified* by all (universal ratification
   in 2009). "Ratified" is the correct word.
6. **293 seg 2-3**: lightning in **1369**. Several ASI/UNESCO texts give **1368** for the lightning strike, with Firuz Shah's
   repairs after it. Check the source used.
7. **278 seg 7**: "India launched this index in October 2014". Sources differ (17 Sept 2014, Oct 2014, and the PM's formal launch on
   6 April 2015). Pick one and cite it.
8. **298 seg 1**: 2021-22 food grains "over 314 million". That is the 4th advance estimate. The final figure is about 315.7 Mt, so
   "over 314" still holds, but the bar label could be updated.
9. **233 vs 260**: 233 says India joined Ramsar in 1982, and 260 says its first two sites were named in 1981. Both are true
   (sites designated Oct 1981, in force for India Feb 1982), but a viewer may see a clash. Consider a clarifying word.
10. **257 seg 6** (photo segment): "NASA found it retreated more than 850 m in 25 years". NASA's Earth Observatory gives
   1971-2004 for that figure, which is about 33 years. Check the span.

Everything else I noticed matched what I know. Moving figures (UPI volumes, Ramsar count, tiger count, Mk-1A deliveries,
cVIGIL figures) were not re-checked.
