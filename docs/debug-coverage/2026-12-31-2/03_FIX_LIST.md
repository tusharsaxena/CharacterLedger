# Ka0s Character Ledger: debug coverage, fix list, 2026-12-31, second run

Every row is for WoW Forever, the one client the addon ships on. The newest audit (`docs/audits/2026-12-31-3`) lists no debug-logging
row. Example values are invented. Nothing here blocks a release.

## Does not block a release

### DC-1: Log a stat that is missing because the game's own function for it failed?

- **Id:** `DEBUG:missing:modules/StatData.lua:read:raised`
- **Where:** `modules/StatData.lua:219`
- **Rule:** debug-logging-§8
- **Blocks the release:** no
- **Before:** No line. If a game function raises an error, for example after a patch changes it, its stat leaves the window. The
  report's probe section still counts the function as present.
- **After:** [Stats] spellHit unreadable: bad argument #1, once per stat and error in a session.
- **How often:** none in normal play; at most one line per broken stat.
- **Test:** a stat function that raises, over 100 scans (one line), and with logging off (none).
- **Recommendation:** Yes. It is one line behind the logging check, and a missing row has no other clue.

## For LibKa0s

Nothing to ask. These are already open on the library, and all three still reach this addon at v1.152.0:

- LibKa0s#184: the timing line of an opened window is prepared while logging is off (`libs/LibKa0s/DebugLogTiming.lua:145`, 28 times
  in the measured session).
- LibKa0s#185: dragging in a color picker writes one line per step.
- LibKa0s#186: a simulation's start line prints `size nil`.

## Side findings

None.
