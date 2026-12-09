# Settings rework 2026-12-09: lead approval

**Decision: approve-amended.** The run lead approved this on the owner's behalf, per the owner ruling in
`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/00_PLAN.md` ("Settings-rework Phase 2
approval"). The owner reviews the result through this bundle and the smoke list before merge.

Open decisions: **Q1 a, Q2 a, Q3 a.** Q4 is answered by amendments 2, 3 and 6 below.

## Why the layout changes

Each of the four questions was checked against `settings/*.lua` as it stands at `1e4766c`, and
against options-ui of the standard v2.128.0.

- **Easier to find? Yes, and in each case the gain is a specific one.**
  - Layout's *Blocks* tab is 83 rows of seven blocks. The same windows' sizes sit on a separate
    *Window* tab (`settings/Layout.lua`: `WINDOW, BLOCKS, ORDER`). With one tab per window, a
    player setting up the Skills window stays on one tab (D-4).
  - The LDB tooltip is set on four tabs across three pages (D-1). `settings/Tooltips.lua` holds 8 rows
    on two tabs, and `settings/Skills.lua` holds 3 rows on a tab named *General*. That tab collides
    with the General page and makes "General > Master controls" ambiguous (D-3, SF-7). Both pages
    are thin remainders of earlier moves (GitHub issue #1 already took the heights to Bars). Folding
    them gives every row the page of the surface it changes.
  - The unheaded runs on Layout > Window, Alerts > Alerts and Waypoints are genuine options-ui-§7
    findings. They are not a matter of taste (D-5, D-6).
- **Every schema path kept? Yes.** Only `page`, `group`, `subgroup`, `solo`, declaration order and
  words change. `skills.*` and `tooltips.*` keep their paths, so no migration and no `schemaVersion`
  bump. A page key is not a stored path (options-ui-§14).
- **Standard or muscle memory broken for no gain? No.**
  - Sub-pages drop from 11 to 9. Layout's strip lands on the eight-label ceiling and does not wrap
    (options-ui-§13).
  - Every moved row is restamped to the page that draws it, and each affected Defaults tooltip is
    rewritten in the same change (options-ui-§13, §14).
  - The addon has no release tag (`git tag` is empty), so the only muscle memory at stake is the
    owner's.
  - Q1 undoes part of owner feedback round 4 (`bd32857`), which put each tooltip's frame "apart
    from its bars". GitHub issue #1's per-surface ruling has since put the heights on the Bars
    tooltip tabs, and the widths and font sizes are the last of that split. The owner can still veto
    this at the merge review.
- **Churn for its own sake? No.** Rows, Journal, General, Profiles and the landing page do not move.
  Bars keeps its five tabs, and Broker > Feed and Pins stay. The test and smoke churn (section 4 of
  the proposal) is real. It is the cost of removing the two thinnest pages and the largest tab, and
  it is accepted.

## Amendments (binding on Phase 2b)

1. **Bars > LDB tooltip note row goes under the *Size* heading, not under the link hint.**
   - options-ui-§7 (v2.124.0) lets one `note` row sit unheaded: the hint that explains the leading
     *Link to Main window* switch. Any other note row sits under the heading of the subject it
     explains.
   - Declare the note in the *Size* subgroup, with `shownWhen = { path = "tooltips.ldb.style",
     equals = "window" }`, so the *Size* heading still draws in the Main window style with the note
     as its only row.
   - Its location string follows options-ui-§21: "These sizes apply in the Classic style. Tooltip
     style is on Broker > Tooltip > Style and size."
2. **SF-3 is required, not optional.**
   - Today `settings/Tooltips.lua` `onlyIn` dims (`disabledIf`) the rows of the style that is not
     picked: `tooltips.ldb.width`, `.height`, `broker.tooltip.skin`, `tooltips.ldb.barWidth`,
     `.fontSize`. options-ui-§22 (MUST) names "a dimmed group of rows that describes a value no
     selector picks" as the finding.
   - Since these rows move anyway, they take `shownWhen` on `tooltips.ldb.style` in 2b, as the
     Classic heights already do.
3. **SF-6 and SF-8 ride along in 2b.** Both are options-ui-§21 MUSTs on rows the rework already
   touches:
   - SF-6: *Block width* becomes *Block width (px)*.
   - SF-8: *Thresholds in the window* gets a per-tab label naming that tab's own surface.
4. **The skill-up sound gets a dependent-row tail.** `alerts.skillUpSound` moves from *Skill ups* to
   *Sound*, away from its parent. So its tooltip ends "Needs Skill-up alert." (options-ui-§21,
   *Dependent rows*, same tab, so no location suffix). Because *Play a sound* now names three
   toasts (D-8), it must also say it needs at least one of their alerts on.
5. **The Muted weapons tails use the parent's exact label and location:** "Needs Weapon skill alert.
   (Alerts > Alerts)". This is as proposed, and it is restated here so that the new *Weapon skills*
   subsection heading does not leak into the string.
6. **Side findings outside 2b's moves:**
   - **SF-2 (Pins to `ReorderList`):** a separate commit after the rework, with its own test. The
     condition is that `LibKa0s-Widgets-1.0`'s `ReorderList` must already support one boundary per
     feed. If it does not, record a library gap for P4 and file a GitHub issue. Do not hand-roll
     the boundary (anti-pattern #75).
   - **SF-4 ('&' in block short names):** not in 2b. `NS.BlockDefs[id].short` heads the blocks in
     the windows, the Journal sub-tabs and the Groups band (`modules/Journal.lua:48`,
     `modules/Groups.lua:282`), and `Rows.TabKey` keys tabs on it. That makes it a words change
     beyond settings. File it as a GitHub issue (`state:triaged`). The new Layout subsection headings
     use the same short names in the meantime, so they stay consistent with the Rows tabs.
   - **SF-1 (load-on-demand options):** do not ship `CharacterLedger_Options`. Add a row to
     `docs/ARCHITECTURE.md` → `## Documented deviations` against options-ui-§4 (a SHOULD) for an
     unreleased addon at 9 sub-pages with small options code. Record the standard gap ("None of
     the current Ka0s addons need this" is stale) for P4.
7. **Location-string sweep.** After the moves, run the options-ui-§21 grep of `core/`, `modules/`,
   `locales/` and `settings/` for every retired name: *Tooltips >*, the *Skills* page, *Layout >
   Window*, *Layout > Blocks*, *Layout > Block order* and *Waypoint arrow*. Rewrite each hit to the
   exact new label, including the LDB *Width (px)* tooltip's "counted as Layout > Window width is"
   and the chat route lines and drag-handle tooltips. When the Skills page's *General* tab retires,
   "General > Master controls" is correct as written. Do not change it to "the General page > …".

Nothing else in the proposal is amended: the subsection names, declaration order, the merged
*Currencies, reputations and statistics* subsection, the Trainers `solo` placement and the
*Arrow* rename all stand.
