# Debug — Ka0s Character Ledger

## The console

LibKa0s-DebugLog-1.0's console (`core/DebugLogSetup.lua`). `/cl debug` toggles the window;
`/cl debug on` and `/cl debug off` turn logging on and off. The flag is session-only
(`NS.State.debug`, off at every login and `/reload`, never saved) and independent of the window, so a
bug can be reproduced with the console closed and read afterwards. Lines are tag-first.

| Tag | What its lines say |
|---|---|
| `[Set]` | a setting written (the library, at the write seam; a list or a color with its values), a profile switched, copied or reset, a broker pin removed, moved or refused, a specialization set or cleared by hand or refused |
| `[Test]` | test mode on, off, refused, ended by combat |
| `[Sim]` | the simulator and its seam |
| `[Migrate]` | the schema's old and new version, held until logging is turned on |
| `[Bus]` | events refused as the addon stands up again |
| `[Click]` | one line a click on a crafting mark: the cast, or the button that did something else; a click that found no armed button, with what stood in the way; a click refused, and why; a fold; a broker pin set from the row menu |
| `[Skills]` | a scan's line and row counts when they change, or an empty list; every skill that rose, with its ranks and whether the Journal has it |
| `[Reps]`, `[Currencies]` | a full read's rows when they change, and why one was partial; a full read that waits, once per reason; what moved, up to three named and the rest counted |
| `[Statistics]` | the category tree's first build |
| `[Bonus]` | more bonus found than a skill has, once until the numbers change; the game hiding the buffs, and when they can be read again |
| `[Stats]` | how many stats the game hides, when that changes, and when all can be read again; a count, never a value; a stat whose game function raised, with the error, once per stat and error |
| `[Waypoint]` | who shows a waypoint (TomTom, the map pin, chat) and why it was not a better one; why the arrow went away |
| `[Trainers]` | a trainer popup with no trainer recorded for the faction |
| `[Alerts]` | an alert shown, and the toast's queue; why one did not show, once per skill and reason a session |
| `[Alts]` | this character saved for the Alts tab, when its counts change, or why it was not |
| `[Journal]` | what the open tab lists, when that changes; the log cleared or trimmed, a character forgotten, a new session |
| `[Window]` | what a window shows (rows, sections, and the rows hidden, filtered out or folded away), at each opening and when it changes; how many rows a layout change drew again |
| `[Broker]` | the broker library missing, held until logging is turned on; a token of the text that raised, once per token and error |
| `[Probe]` | the probe's counts |
| `[Layout]` | a merge, a split, a snap drop, a section detached, docked or resized |
| `[Combat]` | an action held until combat ends, and what ran when it did |
| `[Arrow]` | the waypoint arrow's library lines |
| `[TIMING]` | each timed open (`modules/OpenTimers.lua`), a stepped read, a long frame |
| `[Cmd]`, `[Cfg]`, `[Launcher]`, `[Lifecycle]` | the library's own: a refused command, the settings panel, the launcher, enable and disable |

A line about a repeating pass is written only when it says something else than last time; clearing the console or turning
logging on starts that comparison again. No line is built while logging is off. A skill-up or a change made by a
simulation says so in its line.

## Reports

A report is a multi-line read-out the player asks for by name (the owner's report-routing ruling of
2026-11-08, debug-logging). `/cl probe` is this addon's one report verb besides diagnostics: it writes
the probe's JSON through `NS.DebugLog:Report("Probe", "probe", fn)`, ungated (it lands with logging
off), under a `/cl probe` header line. A hidden console opens, and chat gets exactly one pointer line,
`probe: N lines written to the debug console. Use Copy to share it.` (`REPORT_WRITTEN`, localized
through the descriptor's `L`). Without the library the probe has no JSON encoder, so it refuses in
chat on one line and writes nothing. Acknowledgments, refusals, usage, `help` and the reserved
`/cl list` stay in chat; the Journal shows its log in its own window and has no chat read-out.

## The diagnostics report

Two forms and no third: `/cl diagnostics` and `/cl debug diagnostics`, plus the console title bar's
Diagnostics link. All three run `NS.DebugLog:RunDiagnostics()`.

- It runs while the addon is disabled.
- It turns debug logging on for the session first when it is off (the addon keeps the default; it
  never calls `SetEnabled` around the run).
- It **appends** to the console, after whatever trace is already there, and never clears it, so one
  Copy carries the trace and the report.
- It stays under the library's line cap and per-list caps; a capped report ends with a `truncated` line.

The library writes both markers (with the brand `Ka0s Character Ledger`), the identity header (client
build, locale, debug flag, combat reads, the LibKa0s minors, the `[Init]` summary) and a guard per
section. This addon writes the sections, in `modules/Diagnostics.lua`:

| Section | Lines |
|---|---|
| `identity` | stored and code schema version, the profile, `enabled` and stood-down, the latch's holds |
| `settings` | every setting that differs from its default, plus `enabled`, `skin.source`, `skin.skin` always |
| `state` | whether the window is shown, test mode is on and Sim mode is on (`simMode`); or "stood down: runtime state released" |
| `skin` | the skin engine's minor, the stored and the applied choice |
| `model` | the live skill model's counts (total, learned, unlearned, rows per category), the stat count and how many the game hides (`hidden`), the session log's entries and gains, the alts, whether test mode's preview source is on; stood down, a note that the last scan is kept |
| `lists` | the reputations and the currencies (rows, read, complete, and what a full read waits for), the statistics, the pins stored per broker, the alerts shown this session, the waypoint choice and target, the Journal's tab, range and filter |
| `probe` | the probe's read-only half: the skill-list API (`C_SkillInfo`, `global` or `none`) and its visible line count, how many probed globals are present and the missing ones (capped) |
| `bonuses` | each learned skill with a modifier as `key=+N (temp N)`, then the bonus cache as it stands (sources, items, buffs, whether the temp ticker runs) and each cached source; "bonus cache empty" before the first collect |
| `layout` | the window's stored scale, opacity, lock, point, max height, summary strip, column count and strata, and the detached blocks' strata; each block's docked, order, collapsed, scale, lock, point, detached-frame state and merged-window group; the docked order and the detached blocks; then the merged windows (their count, and each one's columns, point and frame state) |
| `sim` | the simulation's state (active, step panel, scenario, step, events), the seam's wrapped and unwrapped counts, whether test mode's sample data is on |
| `rejected` | the events `SafeRegisterEvent` refused this session |
| `timing` | each timed open this session (every family window's open, the Journal's open and tab switch, the trainer popup's open; `modules/OpenTimers.lua`, PL-R-CharacterLedger F7): its count, first, last and largest milliseconds, through LibKa0s-DebugLog-1.0's `TimingSection`; "no open timer" without the library |

The report reads state only. It registers no event, takes no hold, starts no timer, calls no
protected function and is safe in combat. It never runs the probe's scan (which expands a
collapsed Skills-tab header) and never collects the bonus sources (which reads gear tooltips): both
sections read what is already there. It does not read other addons' data or the chat log.
