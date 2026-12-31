# Analysis: Character Ledger seed validation, 2026-12-31, second run (forever, build 1.60.1.71619 + ForeverDB v2026.12.31.377)

The sixth run of `tools/seeds/seeds.py` (contract: `docs/validate-seeds.md`), part of the release check. DB2:
wago.tools product `wowf`, build `1.60.1.71619`, as in the first run of the day. ForeverDB: tag `v2026.12.31.377`,
commit `33ab830775e5` (`SOURCES.md` has the full pin); the first run read `v2026.12.31.374`. The folder carries `-r2`
because `docs/seed-research/2026-12-31-forever` is frozen and holds the same date.

## What changed in the sources

- DB2: nothing. All nine raw tables hold the same rows as the first run's.
- ForeverDB: no row of an NPC we ship differs between the two tags, and no NPC with a profession in its title was
  added, dropped or renamed.

## Applied, by the owner's answers

Two trainers join the list in Durotar, beside Norzsh. Both rows were added by hand, since the tool proposes no trainers.

| Trainer | npcID | Side | Point | Teaches |
| --- | --- | --- | --- | --- |
| Kagil | 267327 | Horde | 40.8, 67.9 | Skinning, to 75 |
| Zor'la | 267329 | Horde | 42.7, 67.4 | Herbalism, to 75 |

The question put to the owner said the evidence was ForeverDB's title alone. That was wrong. ForeverDB's profession
trainer table names both, Kagil for Skinning and Zor'la for Herbalism, in every tag read since v2026.11.24.46, and the
titles have agreed with it since v2026.11.27.57. So the case is stronger than the one the owner accepted.

QuestieDB still titles them as merchants ("Cloth & Leather Armor Merchant", "General Goods"), as it still calls Norzsh a
Weaponsmith. The trainer probe therefore lists both under its role check, and holds them with the other Forever-only
trainers. Neither has been seen in game: SM-SEED1231-6 is the check.

## Result

- 13 candidates and 46 flags, every one already ruled. `apply` changed nothing.
- 202 trainers ship, and `seeds.py evidence` confirms 202 of 202, with 7 of 7 learn sources. For both new rows the
  npcID, name, side, point and role all agree.
- The trainer probe (`docs/trainer-probe/2026-12-31-r2/`), from the same pinned files: 145 of 202 confirmed. The 57 it
  does not confirm are the earlier 55 and these two.

## Re-check next run

As the first run says: compare ForeverDB's NPC titles with the shipped roles by hand, and see whether `oskill` holds a
mining node or a herb yet.
