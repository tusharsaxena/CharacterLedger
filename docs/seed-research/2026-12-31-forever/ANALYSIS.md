# Analysis: Character Ledger seed validation, 2026-12-31 (forever, build 1.60.1.71619 + ForeverDB v2026.12.31.374)

The fifth run of `tools/seeds/seeds.py` (contract: `docs/validate-seeds.md`), part of the release check. DB2:
wago.tools product `wowf`, build `1.60.1.71619`. ForeverDB: tag `v2026.12.31.374`, commit `07f45e85cb67`
(`SOURCES.md` has the full pin). The previous bundle is `2026-11-29-forever` (build 1.60.1.71139, ForeverDB
v2026.11.27.57). The bundle was frozen first, the open points went to the owner as questions, and the owner's
answers of 2026-12-31 were then applied from the same frozen data.

## DB2 (1.60.1.71619 against 1.60.1.71139)

`SkillLine`, `UiMap`, `UiMapAssignment` and `WMOAreaTable` are unchanged. `AreaTable`, `Creature`, `ItemSparse`, `Map`
and `SpellName` grew. The run proposes the same 15 candidates and raises the same 52 label flags as the last one. No
skill line, alias, spell, zone or learn book we ship disagrees with the client.

## ForeverDB (v2026.12.31.374)

All 201 trainers, 18 specialization NPCs, 41 gathering names and every quest are found. 13 flags: 12 seen before and one
new, Sarah Tanner's spot. Gur'dok's side flag is gone, because ForeverDB no longer gives him a side.

The tool compares trainers with ForeverDB's trainer table only. Reading the NPC titles by hand showed that six
Zephras Isle and Durotar NPCs have had new titles since v2026.11.27.57. Five now agree with the trainer table, against
what we shipped. The sixth, Miriaan Mistblade, is titled Rogue Trainer and is in no profession table. The 2026-11-27 and
2026-11-29 runs kept the old rulings and missed this.

## Applied, by the owner's answers

| Row | Was | Is now |
| --- | --- | --- |
| Aedi Thriceforged | Mining, to 300 | Blacksmithing, to 150 |
| Eaysaa Brightgust | Alchemy, to 150 | Enchanting, to 150 |
| Nasalanna Windsinger | Skinning, to 300 | Enchanting, to 150 |
| Messana Crestwind | Leatherworking, to 150 | Mining, to 300 |
| Norzsh | Blacksmithing, to 150 | Mining, to 75 |
| Miriaan Mistblade | Skinning, to 300 | removed by hand (no flag names her) |
| 14 Undercity trainers | "The War Quarter" and the like | the client's spelling, without "The" |
| Poisons (skill line 40) | not in the catalog | its own row under Other, after Lockpicking |
| Galestrider Riding (3011) | not in the catalog | an alias of Riding |

The ranks follow the file's own rule for each title. The Method.gg guides read on 2026-11-23 agree with all five role
changes: they name each of the five under its new profession only (`docs/trainer-probe/2026-11-23-r5/report.md`), and
do not name Miriaan Mistblade.

Kept as they are, now as the owner's decisions: Sarah Tanner's point (63.6, 76.0), the eight zones with no known fishing
level, and Comprehension (3012) and Feral Combat (3014) outside the catalog. No ruling is marked "needs owner review" any
more. `apply` changed nothing, since no flag was ruled `remove`.

## Checks after the edits

- `derive --replay` over a scratch copy of this bundle, with the edited seed files: 13 candidates, 46 flags, 0 unruled.
  The five role flags and the 14 district flags are gone, and so are candidates 40 and 3011.
- The same against ForeverDB `v2026.12.31.375`, which came out during the run: the same 13, 46 and 0.
- `seeds.py evidence` was run over that scratch replay, because the frozen `candidates.json` still lists Miriaan
  Mistblade. It confirms 200 of 200 trainers and 7 of 7 learn sources.
- `evidence` needed one change. A side ForeverDB does not give (`unknown`) raises no flag, so Gur'dok's recorded owner
  ruling (Neutral, 2026-11-23) no longer counted and he read as unverified. The ruling now counts for that case, and a
  trainer with an unknown side and no ruling is still not confirmed.
- The trainer probe was run again (`docs/trainer-probe/2026-12-31/`) from the same pinned QuestieDB, CMaNGOS and pfQuest
  files: 145 of 200 confirmed, as before. Its Method.gg names list was not kept from 2026-11-23, so this run has no
  Method.gg column and the provenance file no longer lists that source.

## Not settled by the sources

- Which skill group the client lists Poisons under on Forever. The 1.12 client puts it under Class Skills, whose unknown
  lines the addon leaves out, so it may not have been shown at all until now. SM-SEED1231-3 is the check.
- The poison icon is a vanilla path, like the other icons not yet seen in game.
- Kagil and Zor'la, beside Norzsh in Durotar, are titled Junior Skinning Trainer and Junior Herbalism Trainer in
  ForeverDB, and we list neither. The tool proposes no trainers, so this is a question for the owner.

## Re-check next run

Compare ForeverDB's NPC titles with the shipped roles again, not only its trainer table: a title changed here with no
flag. `oskill` is no longer empty (53 rows since v2026.12.30.372), but every row is a locked chest and none is a mining
node or a herb, so the gathering `need` values still cannot be checked here.
