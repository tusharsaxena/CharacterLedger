# 02 Candidates

Sources: `git -C ../LibKa0s log --oneline v1.134.0..v1.135.0`, the tag's `docs/releasing.md` step 8 (v1.135.0),
the tag's `CHANGELOG.md` v1.135.0 block, and the run's grip brief (Ka0sAddonsCommonTasks
`docs/2026-12-15-OWNER_FEEDBACK_ROUND8/plan-data/grip-brief.md`).

## A. Delivered on the copy

- **OptionsComposeMaster 4**: the *Lock frame* row's tooltip names resizing.

## B. Host change required

- **Core 22 + WidgetsHeader 7** (the owner's ruling of 2026-12-16, WowAddonStandards v2.134.0 standalone-windows
  *Locking*, anti-pattern #135): every lockable resizable window passes `isLocked`, re-syncs its grip from every
  lock route, and drops the hand-rolled grip `SetShown` and the fold's lock-mirroring `gripShown`. The windows:
  the six family windows (`modules/Window.lua`), the Journal (`modules/Journal.lua`), detached blocks
  (`modules/Detached.lua`) and merged windows (`modules/Groups.lua`).

## C. Whole-module adoption

None: no major is new.
