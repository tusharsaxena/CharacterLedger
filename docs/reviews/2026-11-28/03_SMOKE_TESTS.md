# Smoke tests: review 2026-11-28 (in-client)

This list holds only what the client can verify. The headless half is the green gate, and it re-runs once the changes land.

**Pre-flight (shell):**
- `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua5.1 tests/run.lua`: expect **1087 or more passed, 0 failed, 1 skipped**. That is 1085 plus the C-1 cases, plus the C-2 cases.
- `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` must report 0/0.
- `python3 -m pytest -q -p no:cacheprovider tools/seeds` must pass.

**Pre-flight (client):**
- WoW Forever (TOC `## Interface: 16001`), on a character with at least one currency and some Statistics.
- Run `/console scriptErrors 1` so Lua errors pop.
- Copy `CharacterLedger` into `Interface\AddOns\` and `/reload`.

## C-1: Stand-up re-reads currencies and re-arms the Statistics watch

**Setup:**
- Note one currency you can change quickly (e.g. buy or sell an item for a token currency, or loot a currency).
- Pin one statistic you can move, e.g. *Total kills* under Combat. Use the Statistics window: right-click the row and pick Pin.

**Steps (currencies):**
1. `/cl currencies`, and note the amount.
2. `/cl disable`. Every window closes.
3. Change that currency in game (loot or vendor).
4. `/cl enable`, then `/cl currencies`.

**Expected:** within about 0.5 s the row and the Currencies feed text show the **new** amount. There is no Lua error.

**Steps (Statistics):**
1. `/cl statistics` with the window open, and confirm the pinned statistic's feed text.
2. `/cl disable`, then `/cl enable`, and leave the window closed.
3. Kill one mob.

**Expected:** within about 1 s of the kill the Statistics feed's pinned text moves. There is no loading screen in between.

**Steps (perf hold):**
1. `/cl perf`, then start a capture and finish it.
2. Repeat the currency check.

**Expected:** the amount is current after the capture ends.

**Pass / Fail:** PASS if all three expectations hold. FAIL if any value is stale until a loading screen.

## C-2: `statisticsRead` nesting in the perf report

**Setup:** the Statistics window open with two categories unfolded, and one Statistics block detached (drag it out).

**Steps:**
1. `/cl perf`, then start a capture.
2. Scroll and unfold a category in the window, and let the detached block repaint (fold and unfold its header).
3. Stand still 3 s so a `CRITERIA_UPDATE` refresh lands (kill a mob if one is near).
4. Finish the capture and copy the report.

**Expected:**
- The report's nesting line for `statisticsRead` says it was observed inside `windowRender`, and also inside `detachedRender` and/or at top level (the library's mixed-parent sentence).
- The descriptor lists `statisticsRead` with `within = windowRender`.
- No "declared X but observed inside Y" refusal names a parent the code never opens.

**Pass / Fail:** PASS when the report's nesting matches the windows you had open.

Record the capture as a frozen `docs/perf-analysis/<YYYYMMDD-HHMMSS>/` bundle via `/dev-copilot:wow-perf-analysis`. This is the first in-game capture, so it becomes the evidence for C-2. Follow the two-arm protocol: clean arm first, suspend as the second arm, no `/reload` between arms. Read bucket figures, not the frame-time delta.

## C-3: Refactored functions behave as before (spot-checks on the in-client paths)

**Setup:** the Professions window open on a character with a crafting profession (e.g. Tailoring) and First Aid. Set Layout › Window › *Open a row from* to *Full row*.

**Steps and expected results:**
1. Hover a crafting row and left-click it. That profession's window opens (`Compat.TradeSkillLink` and `postClick` on the secure overlay).
2. Shift-click the same row with the chat edit box open. The profession link is inserted, and no profession window opens.
3. Right-click the row. The row menu opens.
4. Hover a weapon row and left-click it. The character panel opens on the Skills tab with that line selected.
5. Enter combat (attack a training dummy) and click a crafting row. One chat line says why it cannot open, and there is **no** `Interface action failed because of an AddOn`.
6. Leave combat and repeat step 1. It works again.
7. Detach two blocks and drag one onto the other's top edge, then its right edge (`M.Merge`). They merge as stacked, then as side-by-side columns. `/reload`: the merged layout persists (`M.Normalize`).
8. `/cl journal`, then the Alts tab. Every column cell shows its value and tooltip (`bindCell`).
9. `/cl debug on`, hover an overlay, then `/cl diagnostics`. The report prints its groups (`Diagnostics groups`). The debug console shows the mouse-foci line (`SO.MouseFoci`).

**Pass / Fail:** PASS if all nine hold with no Lua error and no taint message.

## C-4, C-5, C-6, C-7

| Change | Steps | Expected | Pass / Fail |
|---|---|---|---|
| C-4 | None in client. This is doc and comment text only. | — | — |
| C-5 | Open `docs/perf-analysis/README.md` and follow "Taking a capture" literally in game. | Every command it names (`/cl perf`, `/cl perf finish`) answers. The SavedVariables file it names (`CharacterLedgerPerfDB`) exists under `WTF\Account\<acct>\SavedVariables\`. | PASS when every named command and file exists |
| C-6 | `/cl help` | The `lock` and `unlock` lines read "Lock every window in place" and "Unlock every window so it can be dragged". `/cl lock` then `/cl skills` then `/cl professions`: neither window drags. | PASS when the wording and behavior agree |
| C-7 | Train a skill to its cap with a next rank available (or `/cl sim` and step to the cap step). | The chat line reads `<Skill> <rank> / <max>. Train <Rank> (Lv N)`, identical to before. | PASS when it is unchanged in enUS |

## Regression suite

1. `/reload` cleanly. No error pops through ADDON_LOADED, PLAYER_LOGIN and PLAYER_ENTERING_WORLD.
2. Open each of the six windows by its verb (`/cl professions`, `skills`, `stats`, `currencies`, `reputations`, `statistics`) and the Journal. Each opens and closes, and Escape closes each.
3. Enter and leave combat with the Professions window and a detached block shown. Everything stays visible, and there is no taint line.
4. `/cl test` on, then off. The sample character shows, and the windows test mode opened close again.
5. Profiles: create a profile, switch to it, copy from Default, reset. The windows re-read each time.
6. `/cl config`. Open every settings page and toggle at least one option per page.
7. `/cl disable`, then `/cl config` (it still opens), then `/cl enable`. Everything comes back.

**Cross-addon (in client).** Load this addon with every roster sibling. Type `/cl`, `/characterledger`, and each sibling's root, and confirm each reaches its own addon. Then open Settings › AddOns and confirm *Ka0s Character Ledger* appears exactly once, with each of its pages once.

## Localization sanity
Switch the client to deDE (or frFR). Repeat C-6 and C-7. The lines render in English through the enUS fallback (the stubs are unfilled), with no `nil` and no key shown raw.

## Sign-off

| ID | Tested? | Pass/Fail | Notes |
|---|---|---|---|
| C-1 | | | |
| C-2 | | | |
| C-3 | | | |
| C-4 | n/a | | doc-only |
| C-5 | | | |
| C-6 | | | |
| C-7 | | | |
| Regression | | | |
| Cross-addon | | | |
