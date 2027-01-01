# CharacterLedger: owed before the release, 2026-12-30

## The owner, in game

- **SM-FADE-13** (docs/smoke-tests.md:2005), blank, new since 2.2.0-release: the Tool window scale tooltip names this addon's own windows.
- **SM-FIG-1** (docs/smoke-tests.md:2546), blank, new since 2.2.0-release: the look of the Journal's two side cards.

## The owner, a decision

- The version: 2.3.0 is proposed (03_VERSION.md).
- How to unblock the seeds step: fix dev-copilot's `scripts/foreverdb.py`, which cannot read ForeverDB_API.lua, or pin the older
  ForeverDB tag v2026.12.13.219, which nobody has tried.
- Warnings to read: W1 (227 older smoke checks), W3 (screenshots), W5 (seeds last checked on build 1.60.1.71139, live is 1.60.1.71619),
  W6 (5 Low deviations, each a question below).

### Open questions, from the audit

- **SM-28** (core/CharacterLedger.lua:149, blocks the release). Should disabling the addon, or starting a performance capture, also close the LDB feed's tooltip, which today stays on screen if the pointer is resting on it (05_EXECUTION_PLAN.md S1.1 to S1.3; slash-commands-§7 MUST, Medium; includes SM-28a, the conformance test that misses it)? Recommended: Yes, fix it before the release: it is one line plus tests.
- **SM-29** (modules/StatisticsData.lua:454). Should the five checks for an open detached or merged window use the fade's logical state instead of frame:IsShown() (05_EXECUTION_PLAN.md S2.1; standalone-windows, Fading in and out, MUST, Low)? Recommended: Yes; small and safe. It can wait, since a player sees nothing.
- **SM-30** (CharacterLedger.toc:134). Should the twelve TOC lines that load only in their present order be marked LOAD-BEARING (05_EXECUTION_PLAN.md S3.1; toc-file-§5 MUST, Low; includes SM-30a to SM-30k)? Recommended: Yes; comments only.
- **SM-31** (modules/Simulator.lua:507). Should the simulator's settings refresh use the library's panel.onShown instead of hooking the library's panel frame by its global name (05_EXECUTION_PLAN.md S2.2; preview-mode MUST, Low)? Recommended: Yes; the vendored library already offers it.
- **SM-32** (modules/StatisticsData.lua:177). Should the 'Loading...' row shown while Statistics are read in steps be kept and recorded as a deviation (05_EXECUTION_PLAN.md S2.3; performance-§13 MUST, Low)? Recommended: Yes, keep the row and record it.
- **SM-33** (docs/ARCHITECTURE.md:292). Should the documentation map name docs/pre-release-checklist/ among its frozen stores (05_EXECUTION_PLAN.md S3.2; documentation-§3 MUST, Low)? Recommended: Yes; one phrase.

### Open questions, from the settings review

- **SETTINGS:gap:modules/Alerts.lua:toast** (modules/Alerts.lua:42). Should alert toasts get settings for how long they stay, their size, their sound channel and the rank cap alert's chat line (D-1)? Recommended: Yes, build.
- **SETTINGS:gap:modules/Journal.lua:window** (modules/Journal.lua:1288). Should the Journal get its own scale, opacity and layer settings (D-2)? Recommended: Yes, build.
- **SETTINGS:gap:modules/TrainerPopup.lua:size** (modules/TrainerPopup.lua:56). Should the trainer popup get a scale and a maximum height (D-3)? Recommended: Yes, build; it can also wait.
- **SETTINGS:gap:modules/RowTooltip.lua:shown** (modules/RowTooltip.lua:692). Should players be able to turn off the row tooltip, or only the click hints at its foot (D-4)? Recommended: Yes, build.
- **SETTINGS:gap:modules/Window.lua:reset-position** (modules/Window.lua:1191). Should Reset position also move the Journal and the alert toasts back (D-5)? Recommended: Yes. It changes what an existing button does.
- **SETTINGS:gap:docs/settings-panel.md:fixed-by-design** (docs/settings/2026-12-30/03_PROPOSAL.md:252). Should the 24 remaining fixed values be written down as fixed by design (D-6)? Recommended: Fixed, all of them. Name any row you would rather have as a setting.
- **SETTINGS:move:Broker/Feed** (settings/Broker.lua:63). Should Broker > Feed put its six feed texts in one section (D-7)? Recommended: Yes, do it.
- **SETTINGS:move:Bars/sections** (settings/Bars.lua:310). Should the long Bars tabs and the 16-row Muted weapons list stay as they are, with the reason recorded (D-8)? Recommended: Yes, keep them.
- **SETTINGS:words:Layout/all-tabs** (settings/Layout.lua:200). Fix the wording and graying on the Layout page (D-9, SR-1 to SR-6)? Recommended: Yes, fix.
- **SETTINGS:words:Bars/all-tabs** (settings/Bars.lua:213). Fix the wording and the unused rows on the Bars page (D-10, SR-7 to SR-14)? Recommended: Yes, fix.
- **SETTINGS:words:Rows/all-tabs** (settings/Rows.lua:101). Fix two texts on the Rows page: the tab named Other and the LDB tooltip eye (D-11, SR-15, SR-16)? Recommended: Yes, fix.
- **SETTINGS:words:Broker/all-tabs** (settings/Broker.lua:63). Add the missing default to every Broker tooltip (D-12, SR-17)? Recommended: Yes, fix.
- **SETTINGS:words:Alerts/all-tabs** (settings/Alerts.lua:23). Fix the Alerts page: gray the rows of an alert that is off, and say each default (D-13, SR-18 to SR-21)? Recommended: Yes, fix.
- **SETTINGS:words:Journal/Journal** (settings/Journal.lua:24). Add the missing default to the three Journal tooltips (D-14, SR-22)? Recommended: Yes, fix.
- **SETTINGS:words:Trainers and Waypoints/all-tabs** (settings/Trainers.lua:20). Fix the wording of the addon's own rows on Trainers and Waypoints (D-15, SR-23, SR-24)? Recommended: Yes, fix.
- **SETTINGS:words:LibKa0s/WaypointArrow-settings** (libs/LibKa0s/WaypointArrowSettings.lua:161). Report two gaps in the shared waypoint arrow settings on LibKa0s (D-16): its rows stay live while the arrow is off, and one tooltip gives the Skin tab's place in the old form? Recommended: Yes, report it.

## A command

- B4, the red case: `tests/test_sample_names.lua:42` against `docs/settings/2026-12-30/03_PROPOSAL.md:31` (01_CHECKLIST.md, B4). A one-line
  fix that no step of the chain owns yet; it has to land before any gated commit can.
- B17: `/dev-copilot:wow-apply-fixes SM-28`, once accepted.
- W5: `/dev-copilot:wow-validate-seeds CharacterLedger forever`, once the helper works.
- B18, W7: `/dev-copilot:wow-debug-coverage`, never run for this addon.
- B13: `/dev-copilot:sync-docs`, for the five findings in 01_CHECKLIST.md.
- B15: `/dev-copilot:wow-test-sim-mode-data release`, then the battery.
- B4: `/dev-copilot:wow-automated-tests release=2.3.0 commit`, after everything above.
- W3: `/dev-copilot:wow-screenshot-showcase`, if wanted.

`/dev-copilot:wow-pre-release CharacterLedger` runs all of these but the first and the last.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, then `/dev-copilot:wow-release-checklist after-bump`.
