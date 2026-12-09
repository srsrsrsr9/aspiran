# Job: write Aspiran explainer video scripts

Paste this whole file into a new chat with a capable writing assistant, then add one line at the very bottom:
- **New scripts:** `TOPICS: <topic 1>; <topic 2>; ... START AT: <number>`. Get the number from the Mac with
  `python3 ~/Documents/app/content/tools/story/add_scripts.py next`.
- **Hindi for scripts that exist only in English:** `HINDI FOR:` and attach the English `explainer.json` files (or a zip of their folders).

---

## What you are making
Aspiran is a study app for UPSC Civil Services aspirants in India. An explainer is a 40 to 75 second vertical video:
a narrator speaks over a drawn diagram per line, with a full-screen painting behind each diagram. Videos are built
automatically on the owner's Mac from the script you write: the voice, the paintings, the diagrams and the extra short
formats (quiz, versus, timeline, one number) all come from it. So the script must be complete, correct and in the exact
format below. Every script is English (`explainer.json`) plus Hindi (`explainer.hi.json`) unless the job says Hindi only.

## Return
A zip with one folder per video, named `<n>-<id>`, for example `301-monsoon-trough/`, holding `explainer.json`
and `explainer.hi.json`. Plus a short `NOTES.md`: facts you were unsure of, anything that may change soon.
Numbers go up by one from START AT. `id` is short kebab-case English.

## The English script (explainer.json)
```json
{
 "n": 301,
 "id": "mangalyaan",
 "title": "Mangalyaan: Mars on the First Try",
 "format": "fast",
 "syllabusNodes": ["gs3-5", "pre-7"],
 "gsPaper": ["gs3"],
 "tone": "NEUTRAL",
 "voice": "auto",
 "endcard": {"from": 1, "line": "Paintings and diagrams: Aspiran"},
 "segments": [
  {"anim": {"type": "cards", "title": "A first", "items": ["Many early Mars missions failed", "India's reached orbit first try"]},
   "say": "Many of the world's first missions to Mars failed. India's reached Mars orbit on its very first try.",
   "art": "A small gold-wrapped spacecraft with one solar panel drifting toward the rust-red planet Mars, thin atmosphere glowing at the edge, black starry space, wide cinematic view"},
  {"anim": {"type": "timeline", "title": "The journey", "items": [{"year": "Nov 2013", "text": "Launch on PSLV-C25"}, {"year": "Sep 2014", "text": "Enters Mars orbit"}]},
   "say": "Mangalyaan launched on the fifth of November, twenty thirteen. On the twenty-fourth of September, twenty fourteen, it slipped into orbit around Mars.",
   "art": "A rocket lifting off from a coastal launch pad at dusk, a bright plume against a purple sky, the sea calm beside it, wide shot from across the water"},
  {"anim": {"type": "cards", "title": "The cost", "items": ["About ₹450 crore", "Less than some space films"]},
   "say": "The whole mission cost about four hundred and fifty crore rupees, less than some Hollywood space films.",
   "numbers": [{"text": "₹450 crore", "sub": "the whole mission", "word": "four"}],
   "art": "Engineers in white clean-room suits seen from behind, working around a small boxy spacecraft under bright lights, wide shot of the assembly hall"},
  {"anim": {"type": "bars", "title": "Planned vs actual life", "items": [{"label": "Planned", "value": 0.5, "show": "6 months"}, {"label": "Actual", "value": 8, "show": "about 8 years", "hi": true}]},
   "say": "It was built to last six months. It kept working for about eight years, until contact was lost in twenty twenty-two.",
   "art": "A small spacecraft orbiting Mars over a large swirling dust storm, the distant Sun rising over the curved red horizon, peaceful deep space view"},
  {"anim": {"type": "cards", "title": "For your answer", "items": ["Launched 2013, Mars orbit 2014", "First try, low cost", "Built for 6 months, lasted ~8 years"]},
   "say": "For GS Three: Mangalyaan showed that a careful, low-cost design could reach Mars, first time.",
   "art": "A night sky over a quiet Indian coastal town, Mars a small red point of light above the palms, a lone figure on a terrace seen from behind, looking up"},
  {"end": true}
 ],
 "sources": ["ISRO, Mars Orbiter Mission page: launched 5 November 2013 on PSLV-C25; Mars orbit 24 September 2014", "PIB, 24 September 2014: mission cost about ₹450 crore"],
 "quiz": [
  {"q": "When did Mangalyaan enter Mars orbit?", "options": ["24 September 2014", "5 November 2013", "15 August 2015", "23 August 2023"], "answerIndex": 0, "why": "Launch was November 2013; Mars orbit came on 24 September 2014."},
  {"q": "...", "options": ["...", "...", "...", "..."], "answerIndex": 2, "why": "..."},
  {"q": "...", "options": ["...", "...", "...", "..."], "answerIndex": 1, "why": "..."}
 ],
 "reviewNote": "Which sources each fact was read against; which facts may change (moving facts: none)."
}
```

### Fields
- `format`: `fast` (most topics), `calm` (ethics, society, history, anything reflective). Never `photo`.
- `tone`: `NEUTRAL`; `SERIOUS` for disasters, violence, poverty, health crises (calm pictures, no sound effects);
  `TRAGIC` for mass deaths or atrocities (these are not shared on social media). When unsure, `SERIOUS`.
- `syllabusNodes`: 1 to 3 ids from the list at the end. Only those ids. `gsPaper`: the papers they belong to (`gs1`..`gs4`, `prelims`, `csat`, `essay`, or the optional's paper id).
- `segments`: 5 to 8 narrated segments, then `{"end": true}`. **Every narrated segment has a drawn diagram (`anim`)
  and a painting (`art`). No photos or video clips (`src`): they can't be built from a script.**
- `say`: one or two short spoken sentences. 90 to 180 words in all. Plain words, as a good teacher speaks. Write years
  and numbers the way they're said ("twenty fourteen", "four hundred and fifty crore"). Open with a hook; close with the
  "For GS N" or "For Prelims" line that says what to write in an answer.
- `anim` types (on screen, short words; the same diagram type in Hindi):
  - `cards` / `flow`: `"items": ["short line", ...]`, 2 to 4 items (flow = steps in order).
  - `compare`: `"left": {"title", "items": [...]}, "right": {"title", "items": [...]}` (2 to 3 items each).
  - `timeline`: `"items": [{"year": "1905", "text": "..."}]`, 2 to 5 items.
  - `bars`: `"items": [{"label", "value": number, "show": "label on the bar", "hi": true on the one to highlight}]`.
  - `ring`: `"value"` 0 to 1, `"big"` (short), `"below"`.
  Each `anim` may have a `"title"` (two to four words).
- `numbers` (optional, one or two per video): a figure that pops up big. `"word"` is the first spoken word of that
  figure in `say` (it times the pop); `"count": true` only when `text` is plain digits, like "40".
- `art`: the painting behind that diagram, 15 to 60 words (aim for 30 to 45). See the rules below.
- `quiz`: exactly 3 questions, 4 options each, one right (`answerIndex` 0 to 3), `why` one sentence. UPSC style; no trick questions.
- `sources`: where each fact comes from (official first: PIB, ministries, RBI, ISRO, NCERT, Supreme Court, Acts).
- `endcard`: keep as in the example.

### The painting (`art`)
Paint the one concrete thing the line is about: the object, the place, the process or people doing it. Name the
subject, what happens, the setting, the light and the camera angle. Abstract ideas become a real scene that stands for
them (the Lok Sabha chamber from the gallery, a ration shop queue from behind, a dam spillway). Leave people out unless the line is about them (an empty landscape or object is often stronger). Vary shots within a
video (wide, close, aerial, low; day, dusk, night). India where it fits.
Never: text, letters, numbers, signs, logos; maps, flags, borders or globes; faces (people small, from behind or in
silhouette) or any real, named person; gods or religious symbols (a monument from outside is fine); anything gory or
frightening. SERIOUS and TRAGIC: calm, respectful, nobody in distress.

## The Hindi script (explainer.hi.json)
The same JSON with the same segments in the same order and the same diagram types, written fresh in natural spoken
Hindi (as a good Hindi-medium teacher would say it, not a word-for-word translation). Differences:
- Add `"titleEn"` (the English title), `"lang": "hi"`, `"voice": "hi"`. Leave out `art` (Hindi uses the English paintings).
- `say`: **Devanagari only: no Latin letters and no digits.** Numbers and years as words ("दो हज़ार चौदह",
  "चार सौ पचास करोड़"); English terms in Devanagari ("पीएसएलवी"). Standard UPSC Hindi terms (संसद, अनुच्छेद, राजकोषीय घाटा).
- On-screen text (titles, items, quiz) in Hindi; digits are fine there ("नवंबर 2013", "₹450 करोड़").
- `numbers[].word`: the first spoken Hindi word of that figure ("चार").
- `quiz`: same questions in Hindi, same `answerIndex`.

## House rules (all scripts)
- Correct and current as of the date you write; check every number against an official source. If something is in
  flux (a bill, a court case), say "as of <month year>" in `say` and list it in NOTES.md.
- Never the words "AI" or "artificial intelligence" anywhere a learner sees or hears.
- No timers, ranks, scores or "toppers"; no fear or pressure language. Every piece ends with what to write.
- No national borders or maps in diagrams or paintings. Neutral on politics: facts, both sides, no party praise or blame.
- People in history are named only for what they did; living people only in their public office.

## Check before you send
For each script: valid JSON; 3 quiz questions with 4 options; every narrated segment has `anim` and (English) `art`;
Hindi has the same number of segments and the same diagram types; no digits or Latin letters in Hindi `say`;
syllabus ids only from the list below. The owner runs a checker on the Mac (`add_scripts.py`); if it lists problems,
they'll paste the list back to you: fix exactly those and return the zip again.

## Syllabus ids
For other optionals, ask the owner for the ids.

**Prelims GS Paper I**
- `pre-1` Current events of national and international importance
- `pre-2` History of India and the Indian National Movement
- `pre-3` Indian and world geography
- `pre-4` Indian polity and governance
- `pre-5` Economic and social development
- `pre-6` Environment, biodiversity and climate change
- `pre-7` General science

**Prelims Paper II (CSAT)**
- `csat-1` Comprehension
- `csat-2` Logical reasoning and analytical ability
- `csat-3` Decision making and problem solving
- `csat-4` General mental ability
- `csat-5` Basic numeracy and data interpretation
- `csat-6` Interpersonal and communication skills

**Mains GS Paper I**
- `gs1-1` Indian culture: art forms, literature and architecture
- `gs1-2` Modern Indian history, mid-18th century on
- `gs1-3` The freedom struggle and its contributors
- `gs1-4` Post-independence consolidation
- `gs1-5` World history: revolutions, wars, colonisation
- `gs1-6` Indian society, diversity, women, population and urbanisation
- `gs1-7` Physical geography of the world
- `gs1-8` Resources and location of industries
- `gs1-9` Earthquakes, tsunamis, cyclones and other phenomena

**Mains GS Paper II**
- `gs2-1` Constitution: making, features, amendments, basic structure
- `gs2-2` Federalism and Centre–State relations
- `gs2-3` Parliament and state legislatures
- `gs2-4` Executive and judiciary
- `gs2-5` Elections and the Representation of the People Act
- `gs2-6` Constitutional, statutory and regulatory bodies
- `gs2-7` Governance, transparency, e-governance and civil services
- `gs2-8` Welfare schemes, health, education, poverty and hunger
- `gs2-9` India and its neighbourhood
- `gs2-10` Groupings, agreements and international institutions
- `gs2-11` Indian diaspora and other countries' policies

**Mains GS Paper III**
- `gs3-1` Economy: growth, planning, employment and inclusion
- `gs3-2` Government budgeting and taxation
- `gs3-3` Agriculture: crops, irrigation, MSP, PDS, food processing
- `gs3-4` Industry, liberalisation and infrastructure
- `gs3-5` Science and technology: space, IT, biotech, IPR
- `gs3-6` Conservation, pollution and environmental impact
- `gs3-7` Disaster management
- `gs3-8` Internal security: extremism, borders, cyber, money laundering

**Mains GS Paper IV: Ethics**
- `gs4-1` Ethics and human interface
- `gs4-2` Attitude, aptitude and foundational values
- `gs4-3` Emotional intelligence
- `gs4-4` Moral thinkers of India and the world
- `gs4-5` Public service values, probity and accountability
- `gs4-6` Case studies

**Essay paper**
- `essay-1` Essays on varied topics
- `essay-2` Answer structure and writing practice

**Optional: Political Science and IR, Paper I**
- `psir1-1` Political theory: meaning and approaches
- `psir1-2` Theories of the State
- `psir1-3` Justice
- `psir1-4` Equality
- `psir1-5` Rights
- `psir1-6` Democracy
- `psir1-7` Concept of power, hegemony, ideology and legitimacy
- `psir1-8` Political ideologies
- `psir1-9` Indian political thought
- `psir1-10` Western political thought
- `psir1-11` Indian nationalism
- `psir1-12` Making of the Indian Constitution
- `psir1-13` Salient features of the Indian Constitution
- `psir1-14` Principal organs of the Union and State governments
- `psir1-15` Grassroots democracy
- `psir1-16` Statutory institutions and commissions
- `psir1-17` Federalism
- `psir1-18` Planning and economic development
- `psir1-19` Caste, religion and ethnicity in Indian politics
- `psir1-20` Party system
- `psir1-21` Social movements

**Optional: Political Science and IR, Paper II**
- `psir2-1` Comparative politics: nature and major approaches
- `psir2-2` The State in comparative perspective
- `psir2-3` Politics of representation and participation
- `psir2-4` Globalisation
- `psir2-5` Approaches to the study of international relations
- `psir2-6` Key concepts in international relations
- `psir2-7` Changing international political order
- `psir2-8` Evolution of the international economic system
- `psir2-9` The United Nations
- `psir2-10` Regionalisation of world politics
- `psir2-11` Contemporary global concerns
- `psir2-12` Indian foreign policy
- `psir2-13` India's contribution to the Non-Alignment Movement
- `psir2-14` India and South Asia
- `psir2-15` India and the Global South
- `psir2-16` India and the global centres of power
- `psir2-17` India and the UN system
- `psir2-18` India and the nuclear question
- `psir2-19` Recent developments in Indian foreign policy

**Optional: Sociology, Paper I**
- `socio1-1` Sociology: the discipline
- `socio1-2` Sociology as science
- `socio1-3` Research methods and analysis
- `socio1-4` Sociological thinkers
- `socio1-5` Stratification and mobility
- `socio1-6` Works and economic life
- `socio1-7` Politics and society
- `socio1-8` Religion and society
- `socio1-9` Systems of kinship
- `socio1-10` Social change in modern society

**Optional: Sociology, Paper II**
- `socio2-1` Perspectives on the study of Indian society
- `socio2-2` Impact of colonial rule on Indian society
- `socio2-3` Rural and agrarian social structure
- `socio2-4` Caste system
- `socio2-5` Tribal communities in India
- `socio2-6` Social classes in India
- `socio2-7` Systems of kinship in India
- `socio2-8` Religion and society in India
- `socio2-9` Visions of social change in India
- `socio2-10` Rural and agrarian transformation
- `socio2-11` Industrialisation and urbanisation
- `socio2-12` Politics and society in India
- `socio2-13` Social movements in modern India
- `socio2-14` Population dynamics
- `socio2-15` Challenges of social transformation

**Optional: Geography, Paper I**
- `geog1-1` Geomorphology
- `geog1-2` Climatology
- `geog1-3` Oceanography
- `geog1-4` Biogeography
- `geog1-5` Environmental geography
- `geog1-6` Perspectives in human geography
- `geog1-7` Economic geography
- `geog1-8` Population and settlement geography
- `geog1-9` Regional planning
- `geog1-10` Models, theories and laws in human geography

**Optional: Geography, Paper II**
- `geog2-1` Physical setting
- `geog2-2` Resources
- `geog2-3` Agriculture
- `geog2-4` Industry
- `geog2-5` Transport, communication and trade
- `geog2-6` Cultural setting
- `geog2-7` Settlements
- `geog2-8` Regional development and planning
- `geog2-9` Political aspects
- `geog2-10` Contemporary issues

**Optional: Anthropology, Paper I**
- `anthro1-1` Meaning, scope and branches of anthropology
- `anthro1-2` Human evolution and the emergence of man; primates
- `anthro1-3` Fossil evidence and the biological basis of life
- `anthro1-4` Principles of prehistoric archaeology
- `anthro1-5` The nature of culture and society
- `anthro1-6` Marriage, family and kinship
- `anthro1-7` Economic organisation
- `anthro1-8` Political organisation and social control
- `anthro1-9` Religion
- `anthro1-10` Anthropological theories
- `anthro1-11` Culture, language and communication
- `anthro1-12` Research methods in anthropology
- `anthro1-13` Human genetics
- `anthro1-14` Race and racism; biological variation
- `anthro1-15` Human growth, demography and applied anthropology

**Optional: Anthropology, Paper II**
- `anthro2-1` Evolution of Indian culture and civilisation
- `anthro2-2` Palaeo-anthropological evidence from India
- `anthro2-3` Ethno-archaeology in India
- `anthro2-4` Demographic profile of India
- `anthro2-5` The traditional Indian social system
- `anthro2-6` Caste system in India
- `anthro2-7` Sacred complex and nature-man-spirit complex
- `anthro2-8` Impact of Buddhism, Jainism, Islam and Christianity on Indian society
- `anthro2-9` Emergence and growth of anthropology in India
- `anthro2-10` Indian village
- `anthro2-11` Linguistic and religious minorities
- `anthro2-12` Indigenous and exogenous processes of socio-cultural change
- `anthro2-13` Tribal situation in India and its problems
- `anthro2-14` Development projects and tribal displacement
- `anthro2-15` Scheduled Castes, Scheduled Tribes and Other Backward Classes; constitutional safeguards
- `anthro2-16` Ethnicity, tribal movements and the nation-state
- `anthro2-17` Tribal administration, plans and policies, including PESA
- `anthro2-18` Role of anthropology in tribal and rural development

**Optional: History, Paper I**
- `hist1-1` Sources
- `hist1-2` Pre-history and proto-history
- `hist1-3` Indus Valley Civilisation
- `hist1-4` Megalithic cultures
- `hist1-5` Aryans and the Vedic period
- `hist1-6` Period of Mahajanapadas
- `hist1-7` Mauryan Empire
- `hist1-8` Post-Mauryan period
- `hist1-9` Early state and society in eastern India, the Deccan and South India
- `hist1-10` Guptas, Vakatakas and Vardhanas
- `hist1-11` Regional states during the Gupta era
- `hist1-12` Themes in early Indian cultural history
- `hist1-13` Early medieval India, 750-1200
- `hist1-14` Cultural traditions in India, 750-1200
- `hist1-15` The thirteenth century
- `hist1-16` The fourteenth century
- `hist1-17` Society, culture and economy in the thirteenth and fourteenth centuries
- `hist1-18` Fifteenth and early sixteenth century: political developments and economy
- `hist1-19` Fifteenth and early sixteenth century: society and culture
- `hist1-20` Akbar
- `hist1-21` Mughal Empire in the seventeenth century
- `hist1-22` Economy and society in the sixteenth and seventeenth centuries
- `hist1-23` Culture in the Mughal Empire
- `hist1-24` The eighteenth century

**Optional: History, Paper II**
- `hist2-1` European penetration into India
- `hist2-2` British expansion in India
- `hist2-3` Early structure of the British Raj
- `hist2-4` Economic impact of British colonial rule
- `hist2-5` Social and cultural developments
- `hist2-6` Social and religious reform movements
- `hist2-7` Indian response to British rule
- `hist2-8` Factors leading to the birth of Indian nationalism
- `hist2-9` Rise of Gandhi and the character of Gandhian nationalism
- `hist2-10` Constitutional developments, 1858-1935
- `hist2-11` Other strands in the national movement
- `hist2-12` Politics of separatism
- `hist2-13` Consolidation as a nation
- `hist2-14` Caste and ethnicity after 1947
- `hist2-15` Economic development and political change
- `hist2-16` Enlightenment and modern ideas
- `hist2-17` Origins of modern politics
- `hist2-18` Industrialisation
- `hist2-19` Nation-state system
- `hist2-20` Imperialism and colonialism
- `hist2-21` Revolution and counter-revolution
- `hist2-22` World Wars
- `hist2-23` The world after World War II
- `hist2-24` Liberation from colonial rule
- `hist2-25` Decolonisation and underdevelopment
- `hist2-26` Unification of Europe
- `hist2-27` Disintegration of the Soviet Union and the rise of the unipolar world

**Optional: Public Administration, Paper I**
- `pubad1-1` Introduction: meaning, scope and evolution
- `pubad1-2` Administrative thought: Taylor, Weber, Simon and others
- `pubad1-3` Administrative behaviour
- `pubad1-4` Organisations
- `pubad1-5` Accountability and control
- `pubad1-6` Administrative law
- `pubad1-7` Comparative public administration
- `pubad1-8` Development dynamics
- `pubad1-9` Personnel administration
- `pubad1-10` Public policy
- `pubad1-11` Techniques of administrative improvement
- `pubad1-12` Financial administration

**Optional: Public Administration, Paper II**
- `pubad2-1` Evolution of Indian administration
- `pubad2-2` Philosophical and constitutional framework
- `pubad2-3` Public sector undertakings
- `pubad2-4` Union government and administration
- `pubad2-5` Plans and priorities
- `pubad2-6` State government and administration
- `pubad2-7` District administration since independence
- `pubad2-8` Civil services
- `pubad2-9` Financial management
- `pubad2-10` Administrative reforms since independence
- `pubad2-11` Rural development
- `pubad2-12` Urban local government
- `pubad2-13` Law and order administration
- `pubad2-14` Significant issues in Indian administration
