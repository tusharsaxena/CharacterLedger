# In-client smoke tests — Ka0s Character Ledger review, 2026-12-08

These are for what only the client can show. The headless suites ran in the measurement block of `01_FINDINGS.md`.

## Pre-flight

1. After the changes land, run the gate once: `KA0S_KIT_CLIENT=forever lua tests/run.lua`, then `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` (expect 0/0), then `python3 -m pytest -q -p no:cacheprovider tools/seeds`.
2. Client: **WoW Forever** (Interface 16001), with one character that has at least one reputation and one currency, and at least one collapsed header in the character panel's Reputation tab and in its Currency tab.
3. `/console scriptErrors 1`, then `/reload`.
4. Have the debug console ready: `/cl debug` turns logging on, which the Currencies and Reputations read lines need.

## C-01: The panel hooks refuse while stood down (F-001)

- **Setup:** the addon enabled. Open the character panel (`C`) on the **Currency** tab *before* anything has read currencies this session, so do it right after `/reload`, before opening the Currencies window. The first read then sees the panel shown and arms the hook.
- **Steps:**
  1. With the Currency tab still open, type `/cl currencies`. The window opens, and the debug console shows `full read: N rows (partial: panel shown)`.
  2. Close the character panel. The console shows a second full read with no "partial" marker. This is the hook working while enabled.
  3. Reopen the character panel on the Currency tab, then type `/cl disable`.
  4. Close the character panel, wait 2 seconds, then reopen it.
  5. Repeat steps 1-4 on the **Reputation** tab with `/cl reputations`.
- **Expected:** after step 4, nothing new appears in the debug console. The headers you left collapsed are still collapsed, with no flicker. No Lua error.
- **Pass / Fail:** pass if, while disabled, no read line is logged and no header changes. Fail on any read line or header movement while disabled.
- **Data check (the Journal half):**
  1. With the addon disabled, earn or spend one currency (buy something from a vendor that costs a token, or loot a currency).
  2. `/cl enable`, then `/cl journal`, Log tab.
  3. **Pass** if the change appears as a Currency row.

## C-02: The simulation does not trim the stored log (F-002)

- **Setup:**
  1. Profile **A** with Journal → *Entries kept* at 1000. Let the character's log fill past 500 rows of one sort (or import a SavedVariables file that already has them).
  2. Create profile **B** with *Entries kept* at 500.
  3. Log in on profile B and **do nothing that earns a row**: no kills, no currency, no skill-ups.
- **Steps:**
  1. `/cl journal` and note the Log's row count.
  2. `/cl sim`, let it run to the end, then stop it.
  3. Earn one real row: kill a mob that gives reputation, or fish once for a skill-up.
  4. Look at the Log's row count again.
- **Expected:** the count is the old count plus 1.
- **Pass / Fail:** pass if no stored row disappeared. Fail if the count dropped toward 500.

## C-04: Band marks still draw (F-004)

- **Setup:** detach any block (drag it out of a window). Merge two detached blocks.
- **Steps:**
  1. Hover the detached band and check the dock, collapse, sort, filter and restore marks.
  2. Filter the block so it narrows, and check that the filter mark shows its filled badge.
  3. Hide a row (right-click → Hide), and check that the restore mark appears with its count.
  4. `/cl skin` and switch skins. Confirm the badge repaints in the new skin's colors.
- **Expected:** the same marks as before the change.
- **Pass / Fail:** pass if every mark draws and responds as before.

## C-05: Repaints after a stand-down (F-005)

- **Steps:**
  1. Open the Professions window. Click its title bar so it raises.
  2. `/cl disable`, then `/cl enable`.
  3. Hover a crafting row and click it: the profession opens.
  4. Open Settings → Bars, press **Defaults**, and confirm. The windows restyle at once.
  5. Open Settings → Rows, and change a row toggle. The page redraws.
- **Expected:** every step responds, with no Lua error.
- **Pass / Fail:** pass if all five steps respond.

## C-03, C-06, C-07

Test-only and docs-only changes have nothing to do in the client. Covered by the pre-flight run.

## Regression suite

1. `/reload` cleanly, with no Lua error popup.
2. Log in on a fresh character (defaults populate). `ADDON_LOADED` → `PLAYER_LOGIN` → `PLAYER_ENTERING_WORLD` raise no errors.
3. Enter and leave combat at a training dummy with all six windows open. The crafting overlays disarm in combat and work again after it. No `Interface action failed because of an AddOn` line.
4. Switch profile under Settings → Profiles, and switch back. The windows restyle, and the Journal keeps its rows.
5. `/cl disable` → every window hides, the LDB feeds read "Off", and the minimap button's left-click still opens settings. `/cl enable` restores them.
6. `/cl perf`, then complete a capture as the printed workflow says. Afterwards the addon stands back up, and currencies and reputations re-read.
7. **Cross-addon, in-client half:** with several roster addons loaded, type each addon's root (`/cl`, and each sibling's) and confirm it reaches its own addon. Open Settings → AddOns and confirm each addon appears exactly once, and each multi-page addon's pages appear once each.

## Sign-off

| ID | Tested? | Pass/Fail | Notes |
|---|---|---|---|
| C-01 | | | |
| C-02 | | | |
| C-03 | | | headless only |
| C-04 | | | |
| C-05 | | | |
| C-06 | | | docs only |
| C-07 | | | headless only |
| Regression | | | |
