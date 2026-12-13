# Prelims trap bank (draft, 11 Dec 2026 pack)

300 original questions in `aspiran/trapbank@1`: polity, economy, environment, history, geography, science (50 each).
Each has en + hi, the answer, a true/false reason per statement, the trap and a trap type. `traps-en.md` and
`traps-hi.md` are readable copies. Not in the app yet: there is no importer for this format.
The nearest existing route is the `mock` content kind (same statement/options/answerIndex/why shape), so a small
converter script could turn each subject into a 50-question sectional mock pack for `npm run import`.

**Now in the app as six practice sets (13 Dec 2026):** `python3 content/tools/trapbank_to_mocks.py` writes
`content/mocks/trap-<subject>.json` (50 questions each, section "Trap set", 60 minutes, Prelims marking).
They pack and import with the other mocks (`node server/scripts/syllabus.mjs pack`). Re-run the script after editing a trap.
