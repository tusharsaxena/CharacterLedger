# 02 Candidates

Sources, read in the order Step 5 names them, over `v1.130.1..v1.131.0` (the base from 01):

- `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0`: the eight commits listed in 01.
- The `CHANGELOG.md` block `## v1.131.0 — 2026-12-10` (LibKa0s `CHANGELOG.md:13-40` at v1.131.0). Each
  of its three entries ends "What a consumer owes: nothing in code" (`:23`, `:29`, `:36`).
- `Since` markers: `docs/api/TooltipBlock/version-3-docs.md` adds `perfParent` (NewBlock, minor 3). The
  Perf and Options documents for the new keys add no member (`CHANGELOG.md:21`, `:33`: "No member
  moves").

## Class A: delivered on the copy

| Item | Evidence | What it does here |
|---|---|---|
| A1. Perf report prints `(no bucket fired)` under an empty bucket table (PF-LK-01, Perf 18) | LibKa0s `CHANGELOG.md:21` at v1.131.0 | `/cl perf finish` on a capture where no bucket fired now says so instead of an empty table. No host suite pins the empty report's line count. |
| A2. A first-run skin picker closed with no choice leaves the client's default skin (PF-LK-04, OptionsSkinPicker 13, OptionsSkinPickerQueue 3) | LibKa0s `CHANGELOG.md:33-36` at v1.131.0 | Already true here by construction: `NS.SkinChoice` falls back to `NS.DEFAULT_SKIN` = `Skin:DefaultSkin()` (`core/SkinSetup.lua:20,118-120`), so the close puts back WoW Forever and the settle never needs to write. The re-vendor commit adds a host test that pins it. |

## Class B: host change required

| Item | Evidence | Files | Recommendation | Blast radius |
|---|---|---|---|---|
| B1. `perfParent` on `TooltipBlock.NewBlock` (PF-LK-02, TooltipBlock 3) | LibKa0s `CHANGELOG.md:27-29` at v1.131.0; `LibKa0s/TooltipBlock.lua` NewBlock doc comment | `modules/Chrome.lua:193` | **Decline.** The block passes no `perf`, so `Guard` never brackets and `perfParent` has nothing to describe. Wiring `perf` in to time the tooltip-font block is outside this run, which adopts only what it needs. | Additive |

## Class C: whole-module adoption

None new. No major is new in the range (`CHANGELOG.md:17`), and the consumption map is unchanged, so no
premise behind an earlier decline moved.

## Blockers

None (01, 3g).

**Candidates offered: 1 (B1).**
