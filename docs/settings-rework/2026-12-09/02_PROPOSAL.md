# Settings rework 2026-12-09: proposal

Phase 2a of `/dev-copilot:wow-settings-rework`. It is checked against the Ka0s WoW Addon Standard
**v2.128.0** and the vendored LibKa0s **v1.129.0**. The evidence is in `01_INVENTORY.md`, and `D-n`
refers to its diagnosis. **Nothing here is executed.** Phase 2b runs only after the owner approves,
and it moves only `page`, `group`, `subgroup`, `solo` and declaration order, plus the words and hooks
listed below. **No schema path moves**, so no stored value and no profile migrates.

## 1. What is confusing now

| # | Point | Row and tab | Surface it actually changes |
|---|---|---|---|
| D-1 | The LDB tooltip is set up on four pages, two of them (Broker > Tooltip and Tooltips > LDB tooltip) split for no recorded reason | `broker.tooltip.sections.*` on Broker > Tooltip; `tooltips.ldb.*` and `broker.tooltip.skin` on Tooltips > LDB tooltip | the LDB tooltip |
| D-2 | *Tooltip style* hides the Classic heights on another page, with nothing saying why | `tooltips.ldb.style` (Tooltips > LDB tooltip) → `shownWhen` on `bars.miniHeight`, `bars.brokerRowHeight`, `surfaces.broker.bars.timer` (Bars > LDB tooltip) | the LDB tooltip's renderer |
| D-3 | "Tooltip" names three places. The **Skills** page is named after a family whose window it barely touches, and its only tab is *General* | Tooltips page, Broker > Tooltip, Bars > … tooltip; Skills > General (`skills.helperTooltip`, `skills.helperHint` act on Professions rows) | row tooltip, Professions and Skills windows |
| D-4 | One window's setup is split across two long tabs | Layout > Window > Skills (size) and Layout > Blocks > Weapon Skills / Other skills (83-row tab) | one family window |
| D-5 | Unheaded rows that are not a leading master switch | Layout > Window (`layout.blockGap`, `layout.openFrom`); Alerts > Alerts (six rows, four subjects); Waypoints (`waypoints.method`, `.announce`); Trainers (`trainers.showAll`, which is a trainer popup row) | several |
| D-6 | A subsection restates its tab | *Waypoint arrow* under Waypoints; the *Block order* heading under the *Block order* tab | waypoint arrow, block order |
| D-7 | A dependent row sits on another tab with no tail naming its parent | Alerts > Muted weapons (16 rows) need *Weapon skill alert* (Alerts > Alerts); *Weapons that alert* says nothing | weapon alert |
| D-8 | Rows reach more than their words say | `layout.blockGap` (also the LDB tooltip, `modules/BrokerPanel.lua:258`); `alerts.sound` (also the currency cap toast, `modules/Alerts.lua:466-467`) | as named |

## 2. The proposed layout

Pages drop from **11 to 9** sub-pages: the Tooltips and Skills pages fold into the pages that own
their surfaces. Every other page keeps its key and title. In the list below, **moved** marks a row
or block that changes place, **stays** marks one that does not, and the rule each change satisfies
follows it in brackets.

### Ka0s Character Ledger (landing), General, Rows, Journal, Profiles: **stay**

- General keeps Master controls, Skin, Keybindings [options-ui-§15, §20, skinning-§3].
- Rows keeps its eight block tabs.
- Journal keeps its one tab.
- The landing page and Profiles are untouched [options-ui-§5, §3].

### Layout (key `layout`, title kept): 4 tabs → 8 tabs, one per window (Q2)

| Tab | Subsection | Rows | Change |
|---|---|---|---|
| **All windows** | Spacing and clicks | Block spacing (px), Open a row from | **moved** from Layout > Window, where they were unheaded [options-ui-§7, D-5] |
| | Block order | the 11 `layout.blocks.<id>.order` rows (skipRender), then the drag list | **moved**: the rows regroup from group *Block order* to *All windows*, subgroup *Block order*. The list leaves its host tab for `afterSubgroup["Block order"]`, so its heading is drawn by the row and no longer repeats a tab [options-ui-§7, D-6]. The controller is still canceled in `beforeRender` [options-ui-§18] |
| **Professions** | Window | the six `windows.professions.*` rows | **moved** from Layout > Window > Professions |
| | Primary | the eight `layout.blocks.primary.*` rows | **moved** from Layout > Blocks > Primary Professions. The heading is the block's short name: *Primary Professions* would restate the tab [options-ui-§7] |
| | Secondary | the eight `layout.blocks.secondary.*` rows | **moved** from Layout > Blocks |
| | Gathering hints | Gathering and fishing hints (`skills.helperTooltip`), Hint under the row (`skills.helperHint`) | **moved** from Skills > General (Q3). They act on the gathering rows in this window (D-3) |
| **Skills** | Window | the six `windows.skills.*` rows, then Show unlearned skills (`skills.showUnlearned`) | **moved**: unlearned is a "which rows this window lists" decision (`modules/BlockProviders.lua:29`) (Q3) |
| | Weapons | the nine `layout.blocks.weapon.*` rows (with *Equipped and below cap only*) | **moved** from Layout > Blocks > Weapon Skills |
| | Other | the eight `layout.blocks.other.*` rows | **moved** from Layout > Blocks > Other skills |
| **Character Stats** | Window | the six `windows.stats.*` rows | **moved** |
| | Base & Combat, Spell & Regen, Defense & Resists, Utility | the eight rows of each stat block | **moved** from Layout > Blocks > Stats · …. The "Stats ·" stem would restate the tab [options-ui-§7]. For '&', see SF-4 |
| **Currencies** | Window; Block | six `windows.currencies.*`; six `layout.blocks.currencies.*` | **moved**. *Block*, because *Currencies* would restate the tab |
| **Reputations** | Window; Block | likewise | **moved** |
| **Statistics** | Window; Block | likewise | **moved** |
| **Detached windows** | Window, Background, Border | 13 rows | **stays** |

- Rows per tab: All windows has 2 rows plus the list, Professions 24, Skills 24, Character Stats 38,
  Currencies, Reputations and Statistics 12 each, Detached windows 13. The 83-row tab is gone.
- The strip has eight labels, at the ceiling, so it does not wrap [options-ui-§13].
- The block subsection names are the blocks' `short` names, the same words the Rows page's tabs use.

### Bars (key `bars`): 5 tabs, **stay**, two subsections grow (Q1)

- **Main window tooltip > Size:** Bar height (px) and Row height (px) **stay**. Bar width (px)
  (`tooltips.row.barWidth`) and Font size (`tooltips.row.fontSize`) are **moved** in from
  Tooltips > Main window tooltip. They are the row tooltip's dimensions, and this tab is that
  surface's [the per-surface ruling of GitHub issue #1, D-1].
- **LDB tooltip > Size:** the Classic heights **stay**. Bar width (px) (`tooltips.ldb.barWidth`) and
  Font size (`tooltips.ldb.fontSize`) are **moved** in from Tooltips > LDB tooltip. This makes the
  subsection the whole Classic size set, shown only in the Classic style (SF-3).
- Bars > LDB tooltip gets one `note` row under the *Link to Main window* hint, shown while
  *Tooltip style* is *Main window*: "The Size rows show in the Classic style. Tooltip style is on
  Broker > Tooltip." It has no schema path. This answers D-2, and the standard is silent on it
  (see the gap row in section 5).

### Broker (key `broker`): 3 tabs; the Tooltip tab gathers the LDB tooltip (Q1)

| Tab | Subsection | Rows | Change |
|---|---|---|---|
| Feed | one per feed, Skill-up flash | 13 | **stays** |
| **Tooltip** | **Style and size** | Tooltip style, Apply skin to the tooltip (Classic), Width (px), Height (px) (Main window style) | **moved** from Tooltips > LDB tooltip, declared first so the tab opens on them [D-1, D-3] |
| | Professions, Skills, Character Stats | the section switches, 2 + 2 + 4 | **stays** |
| | **Currencies, reputations and statistics** | Currencies, Reputations, Statistics | **merged** from three one-row subsections whose heading equals the row's label [options-ui-§7, U-05c] |
| Pins | host tab | | **stays** (SF-2) |

### Skills (key `skills`) and Tooltips (key `tooltips`): **retired**

- Their rows move as above.
- `settings/Skills.lua` keeps `NS.SortedSkillKeys`, which the Rows and Alerts pages walk, and stops
  registering a page.
- `settings/Tooltips.lua` leaves the TOC. Its rows are declared in `settings/Bars.lua` and
  `settings/Broker.lua` at the strip positions above, because a row registered by a later file joins
  the end of its group and would land after *Copy settings from* (`01_INVENTORY.md` §1.2).

### Alerts (key `alerts`): the Alerts tab gets headings

| Subsection | Rows | Change |
|---|---|---|
| Rank and currency caps | Rank cap alert, Currency cap alert | **moved** out of the unheaded run [options-ui-§7, D-5] |
| Weapon skills | Weapon skill alert, Weapons that alert, Weapon skill gap (points) | **moved** |
| Skill ups | Skill-up alert, Skill-up alerts for | **stays** (less its sound) |
| Sound | Play a sound, Play a sound on skill up | **moved**: `alerts.sound` from the unheaded run and `alerts.skillUpSound` from Skill ups. One subject, two rows on one line |

- The *Muted weapons* tab **stays**.
- Each of its rows gains the tail "Needs Weapon skill alert. (Alerts > Alerts)", and *Weapons that
  alert* gains "Needs Weapon skill alert." [options-ui-§21, D-7].
- *Play a sound* names the three toasts it reaches: rank cap, weapon skill and currency cap (D-8).

### Trainers and Waypoints (key `trainers`): headings only

- **Trainers > Trainer popup:** Show all trainers (**moved** into the subsection, `solo`, first), then
  Trainer name color with Use class color beside it, then Use the skin's color. `solo` keeps the
  swatch's companion immediately to its right [options-ui-§17, D-5].
- **Waypoints > Map pin and chat:** Waypoint method, Say where in chat (**moved** out of the unheaded
  run) [options-ui-§7].
- **Waypoints > Arrow** (renamed from *Waypoint arrow*, which restated the tab), then **Arrow text**
  and **Arrow position**, which **stay** [options-ui-§7, D-6]. The library block takes the subsection
  name from the host (`settings/Trainers.lua`, `SettingsRows{ subgroup = ARROW }`), so nothing
  changes upstream.

### Words (Phase 2b step 5)

- **Location strings to rewrite:**
  - "(Tooltips > LDB tooltip)" becomes "(Broker > Tooltip)" (`settings/Bars.lua:592`).
  - "Drag it on Layout > Block order." becomes "Drag it on Layout > All windows." (`settings/Layout.lua:205`).
  - The LDB *Width (px)* tooltip quotes the exact label *Window width (px)* and its new tabs.
- **Defaults tooltips to rewrite:**
  - **Layout**: every window, every block, the block order, the detached windows, the gathering hints
    and *Show unlearned skills*.
  - **Bars**: also the two tooltips' bar width and font size.
  - **Broker**: also the LDB tooltip's style and size; pins are kept.
- **Keys to retire:** the Tooltips and Skills page Defaults strings, *Waypoint arrow*, *Block order*
  as a tab label (it stays as a heading), *Window* and *Blocks* as tab labels (*Window* stays as a
  heading), and the *Stats · …* subsection titles. The unused-key locale case catches leftovers.
- **Tooltip tails:** *Block spacing (px)* names the LDB tooltip's Main window style (D-8).

## 3. Why it stays inside the standard

| Check | Section | Result |
|---|---|---|
| Landing page | options-ui-§5 | untouched |
| General page, Master controls first, canonical set | options-ui-§15, anti-pattern #68 | untouched |
| Keybindings last on General, one intro line | options-ui-§20, anti-pattern #98 | untouched |
| Profiles | options-ui-§3 | untouched; still `skipRestoreAll` |
| Tab strip | options-ui-§13, anti-pattern #69 | Every page keeps a strip. The widest pages are Layout and Rows at 8 labels each (the ceiling); then Bars 5, Broker 3, General 3, Alerts 2, Trainers and Waypoints 2, Journal 1. All windows is the page's first tab and holds a host editor, so the two-line minimum's exceptions cover it. Every row keeps a `group`. Defaults stays page-wide, with its tooltip rewritten in the same change. The active tab stays session state |
| Rows stamped to the drawing page | options-ui-§14 | Every moved row takes the `page` of the page that now draws it, so that page's Defaults resets it. No row stays stamped elsewhere |
| Subsection headings | options-ui-§7, anti-pattern #71 | Fixes D-5 and D-6. The only unheaded lead rows left are the Bars *Link to Main window* switch and its hint. Every new subsection holds 2+ rows, a list, or merges one-row neighbors. Headings are declared by rows (`Section` via the flow) |
| Sub-page count | options-ui-§4 | 11 → 9. Still over the threshold of 5 (SF-1) |
| Labels: case, 'and', units, locations, dependent tails | options-ui-§21 | New headings are sentence case and join with 'and'. Locations and tails are rewritten. The block short names keep their '&' (SF-4) |
| Hidden sections | options-ui-§22 | The proposal moves Classic rows beside rows already hidden by *Tooltip style*. SF-3 is the matching hide for the rows still dimmed |
| Class-color companion | options-ui-§17 | The Trainer popup's pair stays adjacent (*Show all trainers* goes `solo`). The Detached window pairs stay |
| Reorder list | options-ui-§18, anti-pattern #75 | The Block order list keeps `ReorderList` and its cancel at the top of the render. The Pins list is SF-2 |
| Skin tab | skinning-§3 | untouched |
| Test mode switch | preview-mode | untouched |
| Default keys | launcher-§6 | untouched |
| Defaults and stored shape | savedvariables-§1, §2 | No path, default or type changes. `skills.*` and `tooltips.*` keep their paths on their new pages |
| Case inventory and badge | testing-§5 | regenerated in 2b if case names or counts move |
| Doc homes | documentation-§3 | `docs/settings-panel.md` (Tier 1) is rewritten. `module-map.md`, `smoke-tests.md`, `common-tasks.md` and `scope.md` follow |

None of the proposed changes is a deviation. Nothing needs a register row, and nothing is done
silently.

## 4. Trade-offs

| Trade-off | Choice and why |
|---|---|
| Page count against the load-on-demand threshold | The proposal **reduces** pages (11 → 9) and splits nothing. Layout gains tabs, not pages |
| What each Defaults button resets | Moved rows are cheap: toggles, widths, font sizes, a style. Layout's Defaults now also resets three skill-row toggles. Broker's resets the LDB tooltip's style and size. Bars' resets the tooltips' widths and fonts. No costly user data moves. Pins are per character and not schema rows. The hidden sets stay on Rows |
| Cross-addon consistency | `LibKa0s-WaypointArrow-1.0`'s block is shared with sibling consumers. Calling its subsection *Arrow* here may differ from a sibling's heading. The words are host-supplied, so this is allowed; the two addons will read differently |
| Library-owned words | None change. The arrow's words already come from this addon's locale |
| Tabs against subsections | Layout goes from 4 to 8 tabs. Each scroll is shorter, and a player setting up one window stays on one tab. The strip sits at the ceiling, so a ninth window family would force a merge. The minimal alternative (Q2 b) keeps 4 tabs and only heads the two loose rows |
| Test churn | Suites that pin the layout: `tests/test_options.lua` (page row counts, the arrow's eighteen rows), `tests/test_surface_options.lua` and `tests/test_surface_looks.lua` (the `tooltips` page), `tests/test_broker.lua`, `tests/test_round2_layout.lua` and `tests/test_note_gaps.lua` (the Block order tab and its note), `tests/test_round8.lua` and `tests/test_round9.lua` (Waypoint arrow), `tests/test_round5_followups.lua` and `tests/test_round5_style.lua` (the *Window* tab), and `tests/test_locale.lua` (unused keys). Any case that rendered Layout and checked Block order or a Window row has to select the new tab first |
| Smoke records | Path updates: about 28 lines name Tooltips > … or the Skills page, 13 name Trainers and Waypoints, and 13 name Layout > Window, Layout > Blocks or Layout > Block order (`docs/smoke-tests.md`), among them SM-OPT-13, SM-OPT-16, SM-FB-4 and SM-DISP-52. The rows that describe a page's layout (SM-FB-4 for Trainers and Waypoints, and the Layout and Broker strip rows) are rewritten and owe a new sign-off |
| Reversing earlier calls | The Tooltips page was owner feedback round 4 (`bd32857`). The Skills page dates from design §6.6 (`71df5f5`). The Block order tab is feedback round 2. None of the three is a ruling on keeping the page apart, but the owner made the first, so Q1 asks |

## 5. Side findings (reported, changed only if the owner says so)

| # | Rule | Finding | Evidence | Recommendation |
|---|---|---|---|---|
| SF-1 | options-ui-§4 (SHOULD) | 11 sub-pages, 9 after this proposal, and no load-on-demand options addon or register row | the `RegisterSchemaPage` / `RegisterOptionsPage` calls in `settings/*.lua` | Ratify a register row (an unpublished 0.1.0 addon with small options code), or ship `CharacterLedger_Options`. A gap row asks the standard to revisit "None of the current Ka0s addons need this" |
| SF-2 | options-ui-§18, anti-pattern #75 | Broker > Pins orders pins with *Move up* / *Move down* chevrons | `settings/BrokerPins.lua` `pinRow` | Use `ReorderList` with one boundary per feed, as Block order does. This is a separate change from the rework |
| SF-3 | options-ui-§22 | *Tooltip style* picks a style whose rows are **dimmed** (`disabledIf`) in the other style: `tooltips.ldb.width`, `.height`, `broker.tooltip.skin`, `.barWidth`, `.fontSize` | `settings/Tooltips.lua` `onlyIn` | Turn them into `shownWhen`, as the Classic heights already are. Recommended alongside Q1, because those rows move anyway |
| SF-4 | options-ui-§21 (Two subjects) | '&' in block names drawn as labels: the Rows tabs *Base & Combat*, *Spell & Regen*, *Defense & Resists*, the Broker > Tooltip section rows, and the Layout subsections | `NS.BlockDefs[id].short` / `.title` | Rename to 'and'. The same names head the blocks in the windows, so this is a words change beyond settings: a separate item |
| SF-5 | options-ui-§21 (Case) | Layout subsections *Primary Professions*, *Secondary Professions*, *Weapon Skills* (Title Case) beside *Other skills* | `settings/Layout.lua` `subgroup = d.title` | Resolved by Q2 (short names). Otherwise use the sentence-case title |
| SF-6 | options-ui-§21 (Units) | *Block width* has no "(px)" (200 to 600) | `settings/Layout.lua:200` | Relabel *Block width (px)* in 2b |
| SF-7 | options-ui-§21 (Location strings) | "Multiplied by Master scale on General > Master controls." while the Skills page has a *General* tab | `locales/enUS_Windows.lua:49`, `settings/Skills.lua` | Resolved by Q3. Otherwise write "the General page > Master controls" |
| SF-8 | options-ui-§21 | *Thresholds in the window* on Bars > Detached windows and Bars > LDB tooltip names the main window on another surface's tab | `surfaces.<s>.bars.markersWindow` | Relabel per tab (for example *Thresholds on the bars*) in 2b |

## 6. Open decisions

AskUserQuestion is not available to this workflow subagent, so these go to the owner with the
proposal. Claude decided everything else (the subsection names, the declaration order, the note row,
the tails).

| # | Decision | Options | Recommendation |
|---|---|---|---|
| Q1 | Fold the **Tooltips** page: LDB style and size go to Broker > Tooltip, the four widths and font sizes to the Bars tooltip tabs | a) yes, as proposed; b) keep the Tooltips page and move Broker > Tooltip's section switches onto it instead | **a**: one page per question (the LDB feed and its tooltip; every surface's look), and one page fewer |
| Q2 | **Layout** by window | a) eight tabs: All windows (with Block order folded in), the six windows, Detached windows; b) minimal: keep Window, Blocks, Detached windows and Block order, and head the two loose rows *Spacing and clicks* | **a**: ends the 83-row tab and the size-versus-blocks split |
| Q3 | Fold the **Skills** page (needs Q2 a) | a) yes: *Gathering hints* on Layout > Professions, *Show unlearned skills* on Layout > Skills > Window; b) keep the page and rename its tab from *General* to *Skill rows* | **a**: removes D-3's collisions and SF-7 |
| Q4 | Which side findings ride along in 2b | SF-3, SF-6, SF-8 (words and row keys on rows the rework already touches); SF-2 as its own commit; SF-4 as a separate words item; SF-1 as a register row | the recommended split as listed |

**Phase 1 and 2a stop here.** Phase 2b (`execute`) starts from the owner's answers.
