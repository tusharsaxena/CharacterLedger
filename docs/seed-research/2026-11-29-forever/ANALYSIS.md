# Analysis: Character Ledger seed validation, 2026-11-29 (forever, build 1.60.1.71139 + ForeverDB v2026.11.27.57)

The fourth run of `tools/seeds/seeds.py` (contract: `docs/validate-seeds.md`), the third with
ForeverDB. It was run for GitHub issue #4's open item 2: the trainer popup's book and quest rank
sources gain their price and their level and skill requirement, sourced, never guessed. DB2:
wago.tools product `wowf`, build `1.60.1.71139` (still the newest live build on 2026-11-29). ForeverDB:
tag `v2026.11.27.57`, commit `70113b63e998`, pinned on purpose to the previous run's tag so the only
new evidence is the learn sources' (`v2026.11.29.62` is newer; the next full run should move to it).
`SOURCES.md` has the full pin. The previous bundle is `2026-11-27-forever`.

## What the tool gained

- A ninth DB2 table, `ItemSparse` (`BuyPrice`, `RequiredLevel`, `RequiredSkill`,
  `RequiredSkillRank`), with a sentinel (16072 is Expert Cookbook).
- A `learn` list: the seven `learn` tables of `defaults/Trainers_Forever.lua`. A book is checked
  against its ItemSparse row (`learn-item`, `learn-cost`, `learn-level`, `learn-skill`); a quest,
  which DB2 does not hold, against ForeverDB's `quest` row (title, minLevel) and `qx` requiredSkill
  (`fdb-quest`, `fdb-quest-level`, `fdb-quest-skill`). Each verdict in `candidates.json`
  (`learn.verdicts`) keeps the values it compared and the source's tag.
- `seeds.py evidence` also writes `learn` into `defaults/TrainerEvidence_Forever.lua`: each source
  whose shipped values equal its verdict's, with that source's tag, which is the source's `verified`.

## DB2 (1.60.1.71139, unchanged)

The eight tables of the previous run are byte-identical to `2026-11-27-forever`'s raw files. The
15 candidates and the 52 label flags are the same and keep their 2026-11-15 rulings.

| Book | ItemSparse | Shipped after the fix |
| --- | --- | --- |
| Expert Cookbook (16072) | BuyPrice 10000, RequiredLevel 0, Cooking (185) 125 | 1g, Cooking 125 |
| Expert First Aid - Under Wraps (16084) | BuyPrice 10000, RequiredLevel 0, First Aid (2942, a child of 129) 125 | 1g, First Aid 125 |
| Expert Fishing - The Bass and You (16083) | BuyPrice 10000, RequiredLevel 20, Fishing (356) 125 | 1g, level 20, Fishing 125 |

`BuyPrice` is the vendor's list price; a reputation discount in game is not modeled
(`docs/known-limitations.md`). A RequiredLevel of 0 is no level requirement, shipped as nil.

## ForeverDB (v2026.11.27.57, unchanged)

The 13 trainer and gathering flags of the previous run, with their rulings. New:

| Quest | ForeverDB | Shipped after the fix |
| --- | --- | --- |
| Clamlette Surprise (6610) | minLevel 35, requiredSkill Cooking (185) 225 | level 35, Cooking 225 |
| Nat Pagle, Angler Extreme (6607) | minLevel 35, requiredSkill Fishing (356) 225 | level 35, Fishing 225 |
| Triage (6624, Alliance) | minLevel 35, requiredSkill First Aid (129) 225 | level 35, First Aid 225 |
| Triage (6622, Horde) | minLevel 35, requiredSkill First Aid (129) 225 | level 35, First Aid 225 |

A quest has no price: none is shipped. ForeverDB's quest values are QuestieDB's (its `qx` is
QuestieDB's quest details), so they rest on one source; the client cannot confirm them.

## Flags and rulings

The derive raised 15 learn flags, every one a value the seed did not carry yet (`shipped none`). Each
was fixed by hand to the source's value, cited in its ruling, and ruled `keep` ("fixed by hand: ...").
80 flags in all, 80 keep; 15 candidates, 15 reject. `apply` changed nothing. `evidence` confirms 7 of
7 learn sources (3 `wowf@1.60.1.71139`, 4 `foreverdb@v2026.11.27.57`) and the same 201 of 201 trainers
as the previous run.

## Judgment calls applied

- A child skill line counts as its parent: Forever's First Aid book requires line 2942, a First Aid
  line under 129 (as `docs/forever-quirks.md` records for 2937-2948).
- The quests' requirement is shipped on ForeverDB's word alone, since DB2 holds no quest.

## Re-check next run

Move ForeverDB to the newest tag; whether a quest's requirement or a book's price changed on a new
build. One smoke check covers the shipped change: SM-TPROBE-16 in `docs/smoke-tests.md`.
