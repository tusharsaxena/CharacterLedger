# 02 Candidates

From `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0`, the tag's `CHANGELOG.md` v1.130.0 block
(lines 13-109 of `git -C ../LibKa0s show v1.130.0:CHANGELOG.md`) and the `Since` and *What changed*
sections of the moved majors' API documents (01, 3g). Blocker B1 (01) is not a candidate: it lands with
the copy.

## Class A: delivered on the re-vendor alone

- **LG-03, OptionsComposeMaster 2:** the composed Test mode row declares `default = false` (Options 41
  document, lines 85-92). Character Ledger already got that behavior from its TS-1 patch; the patch is
  candidate C1.
- **LG-05, OptionsCompose 22:** the *From skin* and *Use the skin's font / texture* tooltips name the
  General page > Skin (Options 41 document, line 73 on). Character Ledger composes `FontGroup` and
  `BarGroup` (`settings/Bars.lua:174`, `:341`). No test or smoke row quotes the old words
  (`grep -rn "this addon's Skin tab\|the Font outline setting" tests docs/smoke-tests.md`).
- **LG-09, OptionsFlow 4:** the stray-row report. No page carries such a row (01, 3g item 2), and the
  probe `tests/test_flow_report.lua` holds it.
- **LG-13, kit 73:** the prose gate skips `docs/seed-research/`, `docs/test-sim/` and
  `docs/settings-rework/` (CHANGELOG lines 93-97). Character Ledger keeps all three and carried no
  `skipDirs` waiver for them.
- **LG-01 and LG-REL:** a Sim document correction and three splits inside the library. Character Ledger
  restates no H5, H7 or H8 host contract in its own docs.

## Class B: host change required

Ordered as the interview would be: live defect, then recorded gap, then new capability; ties by
smallest blast radius.

### C2, `O.RefuseInCombat` on the settings pages' own confirmations (G-37, LG-07)

- **What:** the Bars page's *Copy settings…* accept refuses through the library instead of
  `InCombatLockdown()` and its own *Not available in combat.*; the General page's *Reset all settings*
  accept, which has no combat check at all, refuses too.
- **Evidence:** Options 41 document lines 40-46; CHANGELOG lines 56-60 (names Character Ledger);
  options-ui-§2, *A host confirmation is refused in combat too* (MUST from LibKa0s v1.130.0; anti-pattern
  #132); GAPS G-37 consumers (`settings/Bars.lua:599-602`, and the General sweep).
- **Touches:** `settings/Bars.lua`, `settings/General.lua`, a test, a smoke row.
- **Live defect:** yes. *Reset all settings* opened before a pull can be accepted mid-pull and resets the
  profile, past the page's cover. The press is already refused by the library's button
  (`OptionsWidgets.lua` InlineButtonPair and the Defaults forwarder both ask `O.__combatRefused`, the
  function `RefuseInCombat` aliases), so only the accepts move.
- **Blast radius:** replaces a host check (Bars) and adds one (General). The slash verb `/cl reset`
  shows the same popup; options-ui-§2 leaves a slash verb its own combat rule, so the General accept
  refuses only when the popup came from the settings page (its `data`).
- **Recommendation:** adopt.

### C3, the test and sim toasts carry the mode's tag in their own text (G-16, LG-10's Toast note)

- **What:** each test toast leads its title line with a localized `TEST`, and each toast drawn while a
  simulation runs with `SIM`, through the host's `build`; the HUD strip docked on the stack's head goes.
- **Evidence:** preview-mode, *A toast and a call-out carry the tag in their own text* (MUST, standard
  v2.129.0); Toast version 5 document, line 215, *A test toast carries the mode's tag in its own text*;
  CHANGELOG lines 74-79 ("CharacterLedger and CombatTrail tag their test toasts in `build`"); GAPS G-16
  consumers (`modules/Alerts.lua:262-313`, `:470`; amend SM-TEST-2).
- **Touches:** `modules/Alerts.lua`, `locales/enUS.lua`, `tests/test_testsim.lua`, smoke rows SM-TEST-2
  and SM-SIM-1, `docs/module-map.md`.
- **Live defect:** yes, against the standard this run carries: the strip sits on `A.toast:Frame()`, the
  head, which changes as toasts come and go; and a simulated cap toast (the Cooking step) carries no
  marker at all.
- **Blast radius:** replaces host code (the strip on the stack) with text in the builder.
- **Recommendation:** adopt. Callout's `tag` itself does not apply: no Callout lookup (01, 3e).

### C1, delete the TS-1 `default = false` patch (G-11, LG-03)

- **What:** `settings/General.lua` stops writing `default = false` onto the composed Test mode row; the
  library's row carries it.
- **Evidence:** Options 41 document line 92 ("A host that patched `row.default = false` onto the returned
  row (CharacterLedger, TradeCraft) deletes the patch"); GAPS G-11 consumers (keep the test *Reset all
  settings ends test mode*).
- **Touches:** `settings/General.lua`, one assertion.
- **Recorded gap:** TS-1 of `docs/test-sim/2026-12-09/03_FIX_LIST.md`.
- **Blast radius:** removes three lines; the row's `set` is unchanged.
- **Recommendation:** adopt.

### C4, the sample arrow's strip through `sampleStrip` (G-20, LG-11)

- **What:** `WA.Instance()` passes `sampleStrip` (the addon's own test-strip line) and `WA.ShowTest` /
  `WA.HideTest` stop drawing and hiding `NS.Chrome.HudStrip` on the arrow. With C3 that leaves
  `NS.Chrome.HudStrip` without a caller, so it goes too.
- **Evidence:** WaypointArrow version 4.3 document lines 27-36; CHANGELOG lines 81-85 ("TradeCraft and
  CharacterLedger pass `sampleStrip` and delete their own strip and its hide, never both"); GAPS G-20
  consumers (`modules/WaypointArrow.lua:328-340`).
- **Touches:** `modules/WaypointArrow.lua`, `modules/Chrome.lua`, `tests/test_testsim.lua`,
  `docs/module-map.md`.
- **Recorded gap:** G-20. The library now also hides the strip on `Suspend` and when a real target takes
  the frame, which the host did by hand.
- **Blast radius:** replaces host code with a descriptor field.
- **Recommendation:** adopt.

### C5, drop the hand-threaded kit table from the runner (G-22, LG-12)

- **What:** `tests/run.lua` stops passing `kit = Kit`; the suites read `T.secret` and
  `T.installSecretValue`, which `Kit.expose` now publishes.
- **Evidence:** testkit version 73 document, lines 22 and 53 on; CHANGELOG lines 87-91; GAPS G-22
  consumers (Character Ledger named for the optional cleanup).
- **Touches:** `tests/run.lua`, `tests/test_bar.lua`, `tests/test_bonuses.lua`,
  `tests/test_round5_followups.lua`.
- **Blast radius:** test code only, no behavior.
- **Recommendation:** adopt.

### C6, name `docs/settings-rework/` in the Documentation map's out-of-scope sentence (G-23, LG-13)

- **What:** `docs/ARCHITECTURE.md`'s frozen-material paragraph names `docs/settings-rework/<date>/`
  beside `docs/test-sim/<date>/`, which it already names.
- **Evidence:** CHANGELOG lines 93-97; GAPS G-23 consumers ("name both stores in the Documentation map's
  out-of-scope sentence"; Character Ledger listed); `docs/ARCHITECTURE.md:288-297`.
- **Touches:** `docs/ARCHITECTURE.md`.
- **Blast radius:** one sentence.
- **Recommendation:** adopt.

### Declined candidates

- **LG-02, `d.panel.close = "session"` (Sim 8):** Character Ledger passes `close = false`
  (`modules/Simulator.lua:470`) on the owner's TS-6 ruling of the 2026-12-09 test and sim re-look: the
  panel keeps no close mark. `"session"` would add one while idle, a behavior change that re-look did not
  ask for. GAPS G-21 does not name this addon.
- **LG-04, OptionsCompose `needs`:** no composed group sits under an enabling switch. The one gate over
  composed rows is Bars' *Link to Main window* (`NS.GateOnLink`, `settings/Bars.lua:111-125`), an
  inverse condition ("not read while on") that the ` Needs <label>.` tail does not phrase.
- **LG-06, `O.PageHeader{ layout }`:** no page builds a band bridge; the `SimpleGroup`s in
  `settings/BoxList.lua` and `settings/Profiles.lua` are list rows and a page body, not a band.
- **LG-08, `O.Section(ctx, label, { parent })`:** no bespoke editor draws a section heading.
- **LG-10, Callout `tag` (class C, whole module):** Character Ledger has no call-out and looks up no
  Callout (01, 3e). Not offered as a module adoption: there is nothing for it to show.
- **LG-12, `Kit.installSecretType`:** no suite shadows `type` by hand.

## Outside this range

- **G-40, one ReorderList per Broker pins feed:** GAPS rules it addon-side, with no library change
  (`LibKa0s/WidgetsReorder.lua` as vendored since well before v1.129.0). It is the settings rework's
  SF-2 (`docs/settings-rework/2026-12-09/APPROVAL.md` amendment 6), whose commit rule is a separate SR
  commit with its own test. It is not a surface of this delta, so this run does not implement it; the
  side-findings row SR-SF-2 is updated to say the hold is lifted.
- **G-01 and G-30:** standard rulings, carried by the standards re-vendor, not this one.
