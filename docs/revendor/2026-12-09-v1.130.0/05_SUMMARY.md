# 05 Summary

**LibKa0s v1.129.0 -> v1.130.0** (base from `CLAUDE.md`'s provenance line, cross-checked against the
last payload commit `4bc2b82`), kit revision 72 -> 73, re-vendored in `7a7a909` from the pushed tag
(`b59690c`). Unattended run: the run lead's rulings stood in for the interview (03).

## Minors

Callout 7 -> 8, WaypointArrow 3 -> 4, Options 40 -> 41, OptionsWidgets 47 -> 48, OptionsFlow 3 -> 4,
OptionsHeader 1 -> 2, OptionsCompose 21 -> 22, OptionsComposeMaster 1 -> 2, Sim 7 -> 8, SimPanel 12 -> 13,
SimPanelRender 5 -> 6. Every other file unchanged; no file new or removed; no cross-major skew.

## Span bundle and base correction

None. 3h found no vendored tag without a bundle, and Step 0 read `ok` for this addon.

## Delivered on the copy (class A)

The composed Test mode row's `default = false` (LG-03), the skin tooltips naming the General page > Skin
(LG-05), the stray-row report (LG-09: no page carries one), and the prose gate's skip of
`docs/seed-research/`, `docs/test-sim/` and `docs/settings-rework/` (LG-13).

## Contract blocker

B1: the library-absent Options stub lacked `RefuseInCombat`, which Options 41 publishes, and the
surface-parity case went red in the dry run. Fixed in `7a7a909` (`settings/OptionsSetup.lua`). The
OptionsFlow 4 report was checked before the copy and is held by the new `tests/test_flow_report.lua` (32
tabs, no report; falsified with a planted row).

## Icons, credits, stubs

`LibKa0s icons:` (27 names) and `LibKa0s sounds: none.` kept as they stood; the prune kept 30 icon files
and removed 5812, and removed all 362 sound files (Open Iconic and Phosphor stay; no `gi:` mark). No
provenance split, no README credit change, no dead stub mirror (`__releaseChrome` absent).

## Adopted

| Candidate | Commit |
|---|---|
| C2 `O.RefuseInCombat` on the Copy settings and Reset all settings confirmations (G-37) | `76a9544` |
| C3 the test and sim toasts carry TEST / SIM in their title; the stack's strip goes (G-16) | `065ceaf` |
| C1 the TS-1 `default = false` patch dropped (G-11) | `9499015` |
| C4 the arrow's strip through `sampleStrip`; `NS.Chrome.HudStrip` removed (G-20) | `69ecc6a` |
| C5 the suites read the secret simulator off `Kit.expose` (G-22) | `610bb83` |
| C6 `docs/settings-rework/` named in the Documentation map (G-23) | `7268179` |

Two departures from 04: C5 touched five suites, not three (`test_round6.lua` and `test_statdata.lua`
also read `T.kit`); and 02's "SR-SF-2 is updated" was done as a new side-findings row, LG-SF-1, beside
SR-SF-2 rather than an edit of it.

## Declined

LG-02 (`close = "session"`: TS-6 pins the panel by the owner's ruling), LG-04 (`needs`: no composed
group under an enabling switch), LG-06 (`PageHeader{ layout }`: no band bridge), LG-08 (`O.Section`
parent: no bespoke heading), LG-10 (Callout `tag`: no call-out), LG-12 (`installSecretType`: no `type`
shadow). No GitHub issue was filed (this run makes no GitHub write); none was worth a side-findings row.

## Skipped or unreached

None unreached. G-40 (SF-2, one ReorderList per pins feed) is outside this range and left to its own
SR commit; side-findings row LG-SF-1 records that its hold is lifted.

## Smoke rows

New SM-LG-1 (confirmations in combat), SM-LG-2 (the toasts' tag), SM-LG-3 (the arrow's one strip), each
with an empty Result; SM-TEST-2 and SM-SIM-1 amended; SM-LOOK-13 (passed) carries a note that its line
changed.

## Gates

Every commit: `ka0s-bounded luacheck .` 0 warnings / 0 errors in 218 files; `KA0S_KIT_CLIENT=forever
ka0s-bounded lua tests/run.lua` (the only profile; `tests/client_pin.lua` pins it) green at 1254, 1255,
1257, 1257, 1257, 1257 and 1257 passed, 0 failed, 1 skipped; `python3 -m pytest tools/seeds` 35 passed.
`docs/test-cases.md` regenerated and the README badge moved with the count. No Lua file passes 1500
lines. CR bytes match each touched file's `eol=crlf`.
