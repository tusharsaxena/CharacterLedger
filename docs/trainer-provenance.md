# Trainer data provenance — Ka0s Character Ledger

How `defaults/Trainers_Forever.lua` is checked and what its sources allow it to carry (GitHub issue #3).
Moved out of the hub ([ARCHITECTURE.md](ARCHITECTURE.md)) on 2026-11-28 (audit SM-15); a Tier 3 doc in
its Documentation map. The seed re-validation against WoW Forever's DB2 is
[validate-seeds.md](validate-seeds.md).

`defaults/Trainers_Forever.lua` is checked offline by the trainer probe (`tools/trainer_probe.lua`,
dev-only): every record against QuestieDB's Forever NPC table at a pinned commit, cross-checked by the
CMaNGOS 1.12 dump read the way ItemTree reads it (what a trainer's rows teach), pfQuest's Era spawns
projected into Forever's frame, and Method.gg's guides. The probe writes a frozen run under
`docs/trainer-probe/<date>[-<run>]/` and the generated `defaults/TrainerProvenance_Forever.lua`: a
record it confirms carries `verified = "questiedb@<sha12>"`. One it does not confirm takes the seeds run's
ForeverDB tag instead (`defaults/TrainerEvidence_Forever.lua`, GitHub issue #10; the probe's reason stays in
`probe`), and with neither it is `verified = false` with an `unverified` reason. All 202 are verified today,
and `tests/test_trainers.lua` holds them to both files. No surface shows that
provenance (the owner, 2026-11-25: nothing ships marked unverified): it serves the probe and the suites. A record the data holds back (`hold`: since
round 2 the Forever-only trainers, 56 of them today, placed by QuestieDB alone) is never confirmed by the probe, whatever its
checks say, until it is seen in game.

**Licensing decision (2026-11-23, issue #3).** QuestieDB is GPLv3 for contributions, the CMaNGOS dump
GPL-3.0, pfQuest MIT, ItemTree All Rights Reserved. Character Ledger (MIT) ships none of their tables, no
fixture and no copy: only its own corrected records (names, `npcID`s, item and quest ids, coordinates
rounded to 0.1 map-%) and the sources' commits in `NS.DataMeta.Trainers_Forever`. The probe reads the
sources from checkouts outside the repo, and its reports quote a source only against one record. This
is no deviation from the standard; it is recorded here as the provenance rule a future data change
keeps.
