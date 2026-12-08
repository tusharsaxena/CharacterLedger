# Decisions: LibKa0s v1.124.1 -> v1.129.0

Decided by the sweep, not by interview: the mandated items come from Ka0sAddonsCommonTasks
`docs/2026-12-08-COLLECTION_SWEEP/01_SPEC.md` §6, and the other candidates by the run lead's standing rule (adopt a
clear win: it retires host code or a deviation, carries no behavior regression and tests headlessly). By the owner's
ruling for this run a decline is a row in that run's `DECLINES.md` (gathered from
`plan-data/declines/CharacterLedger.md`), never a GitHub issue, so no issue was filed.

| # | Candidate | Decision | Why | Commit / record |
|---|---|---|---|---|
| B1 | `TextRow{gapBelow}` under the three drag-list notes | **adopt** (mandated) | Retires three copied spacer numbers; the library's row gap | `cdb5998` |
| B2 | CL-9, the minor guards | **adopt** (mandated) | The guarded state cannot occur; the suite case stubbed the library field | `9d45c93` |
| B3 | `Section{gapAbove}` | decline (not applicable) | No copied section gap here | declines row |
| B4 | `O.SkinNoticeArm` | decline (not applicable) | No `NOTICE_RETRY`; the addon shows the picker, not the notice | declines row |
| B5 | Slash `isPerfHeld` | decline | Refusal is per feature and shared with keybinds and the launcher; retires nothing | declines row |
| B6 | Sim `panel.onShown` | decline | No `ShowPanel` wrapper or panel hook | declines row |
| B7 | Sim `panel.close = false` | decline | No pinned panel by hand; would change the idle panel's close | declines row |
| B8 | DebugLog `unchangedSuffix` | decline | No host change gate; rewords lines for no need | declines row |
| B9 | `Skin.Escape` | decline | `B.Colored`'s bytes differ (truncation vs rounding, white fallback) | declines row |
| B10 | `Core.PixelStop` / `pixelStopAt` | decline | Windows sit on UIParent; retires nothing | declines row |
| B11 | `place.width` | decline (not applicable) | No `spec.place` host | declines row |
| B12 | function tooltip | decline | No live-state tooltip | declines row |
| B13 | `CreateMediaPicker` | decline (not applicable) | No host media picker | declines row |
| B14 | IconBrowser `fileIdOnly` / picker seam | decline (not applicable) | No icon chooser | declines row |
| B15 | Kit `__hooks` / `__fireHooks` | decline | No host hook recorder to retire | declines row |
| C1 | Export-1.0 | decline | No export surface, none asked for | declines row |
| C2 | Recipes-1.0 / `GatherNode` | decline | Different source and shape from the validated gathering list | declines row |

Fifteen declines, recorded in Ka0sAddonsCommonTasks
`docs/2026-12-08-COLLECTION_SWEEP/plan-data/declines/CharacterLedger.md`. No exception row was written.
