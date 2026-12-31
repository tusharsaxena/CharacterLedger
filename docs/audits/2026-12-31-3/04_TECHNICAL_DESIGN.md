# 04 — Technical design: Ka0s Character Ledger, 2026-12-31, third run

## SM-37 — the row tooltip's kept switches (Medium)

**Before.** `modules/RowTooltip.lua` keeps `{ show, hints }` until `LAYOUT_CHANGED`. A write made while the addon is
stood down sends no message, and the listener is down, so the stand-up starts with the old pair.

**After.** The module offers one function that forgets the pair, and both routes use it:

```lua
--- Forget the kept switches; the next hover reads them again. LAYOUT_CHANGED does it on a write, and NS.StandUp
--- for a write or a profile switch made while stood down, which sends and hears no message.
function RT.ForgetLook() shows = nil end
```

`NS.StandUp` calls `NS.RowTooltip.ForgetLook()` beside `NS.MainWindow.ApplySettings()`. It must not send
`LAYOUT_CHANGED` instead: the stand-up already lays every window once, and the message would lay them again.

**Tests.** In `tests/test_disabled.lua`, step 9, over the file's `HOLDS`: hover a row, stand down, write
`tooltips.row.show` off, stand up, and assert that a hover opens nothing. `-- red under:` the call dropped from
`NS.StandUp`.

**Risk.** Very low. One extra settings read at the first hover after a stand-up.

## SM-34 — the diagnostics report's ceiling (Low)

A new ceiling of the measured figure plus about 2%: 186797 gives 190600 today. The debug step adds report sections, so
measure last, and put the figure, the date and the cause in the comment. No shipped code changes.

## SM-38 — the launcher's TOC line (Low)

A comment only; no line moves.

**Before.** `# Conventional: builds the launcher object at load; Register() runs from OnEnable.`

**After.** `# LOAD-BEARING: reads NS.Constants (core\Constants.lua) at FILE SCOPE to build the launcher object; Register()
runs from OnEnable.`

## SM-39 — a fading window as a drop target (Low)

**Before.** `if f and f:IsShown() and not excluded(exclude, id) then` in `S.Targets`.

**After.** `if NS.Fade.Shown(f) and not excluded(exclude, id) then`. `NS.Fade.Shown` answers false for no frame.

**Tests.** One case beside the snap suite's: with the fade live, dock a detached block and assert that it is no longer a
target. `-- red under:` the frame's own `IsShown`.

## SM-19 — no change

Recorded only.
