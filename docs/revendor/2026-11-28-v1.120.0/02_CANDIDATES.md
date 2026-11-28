# Candidates: LibKa0s v1.117.0 -> v1.120.0

Step 5 of `/dev-copilot:wow-revendor-libka0s`. Sources, in the spec's order: `git -C ../LibKa0s log --oneline
v1.117.0..v1.120.0` (26 commits), the tag's `CHANGELOG.md` blocks v1.118.0, v1.119.0 and v1.120.0 (`CHANGELOG.md:13-130`
at v1.120.0), and the `docs/api/` documents of every major whose minor moved (Media, DebugLog, Sim, plus the new
Verdict and the kit), old against new. `CHANGELOG.md:N` and `docs/api/...:N` below are line numbers at the v1.120.0
tag (`git -C ../LibKa0s show v1.120.0:<path>`). 01_DELTA.md 3g found no contract blocker, so nothing here is a
blocker re-offered.

Issue store: `gh issue list --search "LibKa0s" --state all` returns #5 (Callout, `state:will-not-do`), #8 and #9, none
about a surface in this range. `grep -rn 'LibKa0s' docs --include='*.md' | grep -iE 'declin|not adopt|no combat|exempt'`
finds no recorded decline of Verdict, `Sim:Cover` or `dash`.

## Class A: delivered on the re-vendor alone (not offered)

| # | What | Evidence | Why no host change |
|---|---|---|---|
| A1 | The `/cl` diagnostics report's `LibKa0s running:` line names Verdict when some addon in the client loads that major | `docs/api/DebugLog/version-23.13.1.5-docs.md:21` ("No member change"), `:1041-1043`; `CHANGELOG.md:72` | The report is the library's. Correction (verify pass, 2026-11-28): this addon now ships Verdict itself (`libs/LibKa0s/LibKa0s.xml:14-24` loads all eleven files and `Verdict.lua:86-88` registers the major whenever Core is present), so the `/cl` report's `LibKa0s running:` line will name Verdict. Delivered with no host change; the major stays unconsumed (C1) |
| A2 | Kit revision 66: `run-automated-tests.sh` runs in a `git worktree` checkout | `docs/api/testkit/version-66-docs.md:24-40`; `CHANGELOG.md:103` | Whole-folder copy of `tests/_kit/`; no suite here pins `KIT_VERSION` |
| A3 | Kit revision 67: the vendor-sync gate skips, with its reason, a provenance tag the sibling cannot resolve | `docs/api/testkit/version-67-docs.md:25-62`; `CHANGELOG.md:33` | `tests/test_vendor_sync.lua:7` already calls `VendorSync.register` bare, with no pre-tag shim to delete |
| A4 | `media/icons/CREDITS.txt` ships beside the Open Iconic license, naming `dash.tga` as the library's own art | `docs/api/Media/version-14.1-docs.md:25`, `:31`; `CHANGELOG.md:121` | The prune keeps it with any unprefixed icon; the addon declares 22. The README credits need no change, since `dash` itself is not shipped |

## Class B: host change required (candidates)

### B1. Draw the library's `dash` icon for the Journal's unknown-stat cells

- **What:** Media minor 14 adds `dash`, a thick rounded bar drawn by the library (MIT), as the 114th `ICONS` name.
- **Evidence:** `docs/api/Media/version-14.1-docs.md:20` (the addition, "Additive; no signature moves"), `:24` (Since
  14), `:31` ("What a consumer owes: to draw it, add `dash` to the `LibKa0s icons:` line ... A new texture file needs a
  full client restart"); `CHANGELOG.md:118-123`.
- **Where it would land here:** the Journal draws a text em dash for a stat a character's snapshot lacks:
  `modules/Journal.lua:90` (`local DASH = "\226\128\148"`), `:875-877` (a FontString per cell), `:961` (shown when the
  cell has no value). The Alts view describes the same dash (`modules/Alts.lua:10`, `modules/Preview.lua:247`).
- **Files it would touch:** `modules/Journal.lua` (a texture in place of, or beside, `cell.dash`), `CLAUDE.md:43` (add
  `dash` to the icons line), a re-copy of `media/icons` and a re-run of the prune, plus a Journal render test pinning
  the texture path and its tint.
- **Recommendation: never.** The dash in this grid is a text glyph inside a column of text values. It takes the
  cell's font, size and `disabled` color for free, and lines up with the numbers beside it. A texture there needs its
  own size, anchor and tint per skin, and one more texture per cell, to show the same mark. The icon was made for an
  icon row (Drop Watcher's "no skill-up" mark beside `ph:arrow-fat-up`, `version-14.1-docs.md:20`), which this addon
  does not have.
- **Blast radius:** replaces code the addon owns (the `cell.dash` FontString and its show rule). Small, but it changes
  rendered output on every Journal page with a missing stat.

### B2. `Sim:Cover`: put a second host table under the simulator's seam

- **What:** Sim minor 6 adds lib-level `Sim:Cover(seam, tbl, opts)`, which wraps another table in place under an
  existing seam's state (providers, guards, `Live`), and widens `seam:Keys()` / `seam:Unwrapped()` to covered tables.
- **Evidence:** `docs/api/Sim/version-6.3.11.4-docs.md:23` (Since 6), `:33-38` (the contract), `:43` ("What a consumer
  owes at its re-vendor: nothing ... **At adoption** (Drop Watcher, LibKa0s#111): the host covers its Verdict
  instance's `v.R`"); `CHANGELOG.md:41`. Its stated use is a read table a library instance builds for the host:
  `docs/api/Verdict/version-3.1.1.1.1.1.1.1.1.2.2-docs.md` (the `host.reads` row of *What changed at this version*).
- **Where it would land here:** `core/SimSetup.lua:33` (`Sim:NewSeam(NS.Compat, ...)`), `modules/Simulator.lua:450`
  (providers registered on the one seam).
- **Files it would touch:** `core/SimSetup.lua`, `modules/Simulator.lua`, `tests/test_sim.lua` (the `Unwrapped()`
  assertion at `:50` would then cover the second table).
- **Recommendation: never, on the present premise.** Every read the simulator must answer already goes through
  `NS.Compat`, which the seam wraps whole (`core/SimSetup.lua:1-7`, `tests/test_sim.lua:50`). The addon has no
  library instance that hands it a read table: it does not look up Verdict (01_DELTA.md 3e), and the other majors it
  uses (Env, Item) hand over no table to cover (`version-6.3.11.4-docs.md`, the *Reads that other LibKa0s majors make*
  row). The premise moves if a future major gives this addon a read table, or if the addon adopts Verdict (C1).
- **Blast radius:** additive. Nothing would be deleted, but there is nothing to wrap today.

## Class C: whole-module adoption (candidates)

### C1. Adopt `LibKa0s-Verdict-1.0`, the upgrade verdict engine

- **What:** a new major (eleven files) promoted from Ka0s Drop Watcher. It judges whether an item is an upgrade for
  the player, with reads, item facts, scorers (Pawn included), collection verdicts, a gear snapshot, `Judge(link)`, a
  Comparison settings section with stat-weight sliders, and from v1.120.0 `StandUp{ lazy = true }` and the read seam.
- **Evidence:** `CHANGELOG.md:69-74` (IS-B1, the shell and kernel), `:76-80` (IS-B2, the instance), `:82-86` (IS-B3,
  the settings section), `:21` (L1, weight range), `:27` (L2, lazy stand-up), `:40` (L4, `v.R`);
  `docs/api/Verdict/version-3.1.1.1.1.1.1.1.1.2.2-docs.md:1-22` (the header: consumers Drop Watcher and Item Search,
  `Requires` Core, Compat, Item and Role).
- **Consumption today:** none. `grep -rnoE 'LibStub\("LibKa0s-Verdict-1.0"'` outside `libs/` and `tests/` prints
  nothing (01_DELTA.md 3e). The eleven files load from the payload's `LibKa0s.xml` and sit idle.
- **Files it would touch:** a new `core/VerdictSetup.lua` (one `New(host)` instance with `config`, `L`, `reads`,
  `registerEvent`, `onChange`), a schema root for the six `comparison.*` rows (`settings/Schema.lua`), a Comparison
  page (`settings/`), the locale keys the section reads, and the TOC.
- **Recommendation: never.** Character Ledger records professions, skills, reputations and currencies across a
  player's characters. It judges no item and shows no tooltip verdict: `grep -niE 'upgrade|gear|item level|ilvl'`
  over `docs/scope.md` and `README.md` finds nothing. Adopting it would add a settings page and an event-driven gear
  snapshot that no view reads. This is a structural refusal, like the Callout decline (#5): the premise is the
  addon's scope, so it stays settled unless that scope grows to judging items.
- **Blast radius:** heavy and additive. Nothing is deleted, but it adds a new instance, events, six schema rows and a
  settings page, all with nothing to consume them.

## Not candidates

- `tools/seeds/classseeds.py` and its rulings (`CHANGELOG.md:45-49`) are library-side tools for Verdict's class data;
  not payload, nothing to adopt.
- `tools/artwork/dash_icon.py` (`CHANGELOG.md:121`) is the library's generator; not payload.

## Order for the interview (Step 6, run elsewhere)

None of the three fixes a live defect or closes a recorded gap; each is a new capability. By smallest blast radius:
B2 (additive, nothing to wrap), then B1 (replaces a small owned glyph), then C1 (a whole module).
