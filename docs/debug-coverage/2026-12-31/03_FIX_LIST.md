# Ka0s Character Ledger: debug coverage, fix list, 2026-12-31

Every row is for WoW Forever, the one client the addon ships on. The newest audit (`docs/audits/2026-12-31`) lists no debug-logging
row. Example values are invented. The numbers are this bundle's own; the stable ids are what lasts.

## Blocks a release

### DC-1: Stop preparing log text while debug logging is off, in every place that does it?

- **Id:** `DEBUG:unsafe:modules/RepData.lua:Read`
- **Where:** `modules/RepData.lua:192`, `modules/CurrencyData.lua:182`, `core/Bus.lua:51`, `modules/Interact.lua:79`, `:112`, `:147`, `:148`, `:150`, `modules/SecureOverlay.lua:164`, `:206`, `:215`, `:249`, `modules/Groups.lua:422`, `modules/GroupsSnap.lua:367`, `modules/BrokerFolds.lua:42`, `modules/Tree.lua:101`, `modules/WaypointArrow.lua:222`
- **Rule:** debug-logging-§4
- **Blocks the release:** yes
- **Before:** Text is joined or converted before the log checks whether it is on. The heaviest is a click on a crafting mark whose button is not ready: two long descriptions of the button and a list of the frames under the pointer.
- **After:** The values go in as they are, and the log turns them into text only when it is on. The three button descriptions stand behind one check of the logging flag. The lines read the same.
- **How often:** per click, fold, drop or partial list read; no line more or less.
- **Test:** each path played with logging off, counting what was built, and with logging on, the same line as today.
- **Recommendation:** Yes. The standard allows no work for a line nobody will see.

### DC-2: Log which skill went up, and from what to what?

- **Id:** `DEBUG:missing:modules/SkillData.lua:Scan`
- **Where:** `modules/SkillData.lua:238`, `modules/SessionLog.lua:299`
- **Rule:** debug-logging-§8
- **Blocks the release:** yes
- **Before:** [Skills] 6 lines, 21 rows: the same line whether a skill rose or not. The Journal's row is stored with no line.
- **After:** [Skills] up: mining 60 -> 61, one line per scan naming every skill that rose, and "in the Journal" or "not stored". A list that comes back empty says so: [Skills] the client's list is empty, nothing read.
- **How often:** once per skill-up.
- **Test:** a scan with one rise, two rises, none, and an empty list.
- **Recommendation:** Yes. "My skill-up is not in the Journal" cannot be answered today, and it is the addon's main job.

### DC-3: Log the reputation and currency changes the addon notices?

- **Id:** `DEBUG:missing:modules/RepData.lua:publish`
- **Where:** `modules/RepData.lua:160`, `modules/CurrencyData.lua:146`
- **Rule:** debug-logging-§8
- **Blocks the release:** yes
- **Before:** No line for a gain or a loss, on either list.
- **After:** [Reps] changed: Stormwind 12672 -> 12697, and [Currencies] changed: Honor Points 1200 -> 1250. One line per read, naming up to three and counting the rest.
- **How often:** once per read that found a change; none when nothing moved.
- **Test:** a read with one change, with five, with none, and the first read of a session.
- **Recommendation:** Yes. These rows feed the Journal, and a missing one leaves no trace.

### DC-4: Log when a reputation or currency list cannot be read in full yet, and why?

- **Id:** `DEBUG:missing:modules/RepData.lua:readNow`
- **Where:** `modules/RepData.lua:216`, `:246`, `modules/CurrencyData.lua:205`
- **Rule:** debug-logging-§8
- **Blocks the release:** yes
- **Before:** No line when a new faction appears in combat, or while the game's own panel is open. The faction is missing from the window until a later read.
- **After:** [Reps] full read waits: combat, once per reason, then the existing full read line when it runs. The same for currencies.
- **How often:** once per held read.
- **Test:** a new faction in combat and with the panel open, then the read that follows.
- **Recommendation:** Yes. The window is missing a row at that moment and nothing says why.

### DC-5: Log when this character's record for the Alts tab is saved, or why it is not?

- **Id:** `DEBUG:missing:modules/Alts.lua:Snapshot`
- **Where:** `modules/Alts.lua:144`
- **Rule:** debug-logging-§8
- **Blocks the release:** yes
- **Before:** No line. Nor when nothing is saved because a simulation runs or the character is not known yet.
- **After:** [Alts] saved this character: 12 skills, 24 stats, 31 reputations, 4 currencies, written when the counts change. [Alts] not saved: simulation running.
- **How often:** at login and when a count changes.
- **Test:** a save, the same save again (no line), and each refusal.
- **Recommendation:** Yes. "My alt shows old numbers" depends on this one act.

### DC-6: Log it when Journal data is removed or a new session starts?

- **Id:** `DEBUG:missing:modules/Journal.lua:ClearLog`
- **Where:** `modules/Journal.lua:1361`, `:1356`, `:1391`, `modules/Alts.lua:186`, `modules/SessionLog.lua:114`
- **Rule:** debug-logging-§8
- **Blocks the release:** yes
- **Before:** No line when the player clears the log, forgets a character, starts a new session, or lowers the number of rows kept.
- **After:** [Journal] log cleared: 214 rows. [Journal] forgot Tester - Realm. [Journal] new session. [Journal] kept 100 rows of each sort, 114 dropped.
- **How often:** per action.
- **Test:** each action once, and a forget of a character that is not stored.
- **Recommendation:** Yes. Lost data is the worst report to answer with no trace.

### DC-7: Log every change to broker pins and to specializations set by hand, and every refusal?

- **Id:** `DEBUG:missing:modules/Pins.lua:Remove`
- **Where:** `modules/Pins.lua:150`, `:158`, `:168`, `modules/Specs.lua:287`, `:316`
- **Rule:** debug-logging-§8
- **Blocks the release:** yes
- **Before:** A pin set from the row menu has a line. A pin removed or moved on the settings page, a pin refused because the list is full, and /cl spec have none.
- **After:** [Set] pins.professions: removed mining. [Set] pins.professions: cooking moved 1 -> 2. [Set] pin refused: skills holds 5. [Set] spec armorsmith set by hand. [Set] spec cleared: 1.
- **How often:** per action.
- **Test:** each action, the refusal at the limit, and an unknown specialization.
- **Recommendation:** Yes. These are saved choices, and half of them already have a line.

### DC-8: Log what a window or the Journal ends up showing, when that changes?

- **Id:** `DEBUG:missing:modules/Window.lua:Render`
- **Where:** `modules/Window.lua:981`, `modules/Journal.lua:1323`
- **Rule:** debug-logging-§8
- **Blocks the release:** yes
- **Before:** Opening a window logs only how long it took. Rows shown, rows hidden and an empty window are not logged.
- **After:** [Window] skills: 15 rows in 1 section, 2 hidden, 1 folded. [Window] stats: empty, every section is detached. [Journal] log: 38 rows, filter primary. Written only when the text changes.
- **How often:** on an opening, a fold, a filter; never on a value change.
- **Test:** an opening, the same drawing 100 times (no line), an empty window and a filter with no match.
- **Recommendation:** Yes. "A row is missing" is the likeliest report, and this line answers it.

### DC-9: Log why an alert did not show?

- **Id:** `DEBUG:missing:modules/Alerts.lua:CheckCap`
- **Where:** `modules/Alerts.lua:165`, `:181`, `:191`, `:216`, `:231`
- **Rule:** debug-logging-§8
- **Blocks the release:** yes
- **Before:** [Alerts] cap:blacksmithing:75 when one shows. Nothing when one does not: turned off, muted, shown before, nothing left to train, or gap too small.
- **After:** [Alerts] no cap alert for blacksmithing 75/75: shown already this session. [Alerts] no weapon alert for swords: 10 below its cap, alert starts at 25. One line per skill and reason a session.
- **How often:** once per skill and reason a session.
- **Test:** each reason once, and the same reason again (no line).
- **Recommendation:** Yes. The usual report about alerts is that none came.

## Does not block

### DC-10: Print the value when a list or a color setting changes?

- **Id:** `DEBUG:missing:settings/Schema.lua:SchemaRuntime:skills.hidden`
- **Where:** `settings/Schema.lua:203`
- **Rule:** debug-logging-§10
- **Blocks the release:** no
- **Before:** [Set] skills.hidden = table: 0x5f01, and the same for every color, the muted weapons and the hidden stats.
- **After:** [Set] skills.hidden = {mining, swords}, and [Set] layout.detached.bgColor = 1.00, 0.00, 0.00, 1.00.
- **How often:** per write; no line more.
- **Test:** a write of a list, an empty list and a color; the text is built only while logging is on.
- **Recommendation:** Yes. The line is there, and its value says nothing.

### DC-11: Log what combat held back when it runs, and a click refused in combat?

- **Id:** `DEBUG:missing:modules/SecureOverlay.lua:onCombatEnd`
- **Where:** `modules/SecureOverlay.lua:510`, `modules/Interact.lua:93`, `:142`
- **Rule:** debug-logging-§8
- **Blocks the release:** no
- **Before:** [Combat] queued dock:weapon until combat ends, and nothing when it runs. A crafting click refused in combat, or the character panel left to the player, prints to chat alone.
- **After:** [Combat] ran 1 held action: dock:weapon. [Click] refused: crafting window for blacksmithing (in combat). [Click] refused: character panel (no secure button).
- **How often:** per event; no line for a combat with nothing held.
- **Test:** an action held and run, a combat with nothing held, and each refusal.
- **Recommendation:** Yes. Two short lines finish a story the log already starts.

### DC-12: Log how a waypoint was placed, why the arrow went away, and an empty trainer popup?

- **Id:** `DEBUG:missing:modules/Waypoints.lua:Set`
- **Where:** `modules/Waypoints.lua:153`, `modules/WaypointArrow.lua:452`, `modules/TrainerPopup.lua:796`
- **Rule:** debug-logging-§8
- **Blocks the release:** no
- **Before:** No line. TomTom failing, a map pin that could not be set and an arrow hidden because the pin changed are all silent.
- **After:** [Waypoint] Brikk Keencraft: map pin and arrow. [Waypoint] Brikk Keencraft: chat only, this map takes no pin. [Waypoint] arrow hidden: the pin was cleared. [Trainers] mining: none recorded for Alliance.
- **How often:** per action.
- **Test:** TomTom, TomTom failing, the pin, chat only, the pin cleared and replaced, and a skill with no trainer.
- **Recommendation:** Yes. The reason is known at that moment and lost afterwards.

### DC-13: Log when the game hides a stat or the player's buffs from the addon?

- **Id:** `DEBUG:missing:modules/StatData.lua:read`
- **Where:** `modules/StatData.lua:225`, `modules/Bonuses.lua:176`
- **Rule:** debug-logging-§8
- **Blocks the release:** no
- **Before:** No line. The window keeps the last value it could read.
- **After:** [Stats] 3 stats are hidden by the game, last known values shown, and [Stats] all stats readable again. [Bonus] buffs unreadable, last list kept. Counts and names only, never the value.
- **How often:** when it starts and when it ends.
- **Test:** hidden values from the kit's helper, the change both ways, and 100 reads unchanged (no line).
- **Recommendation:** Yes. An old number on screen is hard to explain without it.

### DC-14: Make the line about a missing broker library reach the log?

- **Id:** `DEBUG:missing:modules/Broker.lua:main`
- **Where:** `modules/Broker.lua:684`
- **Rule:** debug-logging-§8
- **Blocks the release:** no
- **Before:** The line is written while the files load, when logging is always off, so it is always lost.
- **After:** The same line, held until logging is turned on.
- **How often:** at most once a session.
- **Test:** the file loaded without the library, then logging turned on.
- **Recommendation:** Yes. It is a change of one word.

### DC-15: Log an error caught while the broker text is built?

- **Id:** `DEBUG:missing:modules/Template.lua:resolveToken`
- **Where:** `modules/Template.lua:124`
- **Rule:** debug-logging-§8
- **Blocks the release:** no
- **Before:** No line. The token prints as nothing.
- **After:** [Broker] token {skill} failed: <the error>, once per token and error.
- **How often:** once per token and error a session.
- **Test:** a token that raises, twice.
- **Recommendation:** Yes. A blank broker text has no other clue.

### DC-16: Add the lists, pins, alerts and waypoint to the diagnostics report?

- **Id:** `DEBUG:missing:diagnostics:lists`
- **Where:** `modules/Diagnostics.lua:71`
- **Rule:** debug-logging-§14
- **Blocks the release:** no
- **Before:** The report counts skills, stats and Journal rows. It says nothing on reputations, currencies, statistics, broker pins, alerts shown, the waypoint in use or the Journal's tab and filter.
- **After:** About 7 more lines, such as: reputations rows=31 read=yes complete=no (waits for combat), pins professions=2 skills=5, alerts shown caps=1 weapons=0, waypoint choice=auto target=none, stats hidden=0.
- **How often:** 7 lines more in a report of 84.
- **Test:** the report with data, with none, and while disabled.
- **Recommendation:** Yes. It costs little and covers half of the addon's windows. The report's byte limit moves up with it.

### DC-17: Stop repeating the lines about reading skills, reputations and currencies when nothing changed?

- **Id:** `DEBUG:noise:modules/SkillData.lua:Scan`
- **Where:** `modules/SkillData.lua:240`, `modules/RepData.lua:192`, `modules/CurrencyData.lua:182`
- **Rule:** debug-logging-§9
- **Blocks the release:** no
- **Before:** [Skills] 6 lines, 21 rows on every skill event, and [Reps] and [Currencies] full read on every loading screen: 100 lines for 100 events that found the same.
- **After:** The same lines, written only when they say something else than last time.
- **How often:** 500 of the 700 steady-state lines go.
- **Test:** 100 unchanged reads of each list give no line, a changed one gives one.
- **Recommendation:** Yes. It is most of the repetition in the log.

### DC-18: Write the line about windows drawn again only when it changes?

- **Id:** `DEBUG:noise:modules/Blocks.lua:relayout`
- **Where:** `modules/Blocks.lua:991`
- **Rule:** debug-logging-§10
- **Blocks the release:** no
- **Before:** [Set] relayout: 27 window rows restyled, bar height 14, a second line after most settings, folds and pins, and counted afresh each time.
- **After:** The same line, written only when the count or the bar height changed, under a [Window] tag.
- **How often:** 100 of the 700 steady-state lines go.
- **Test:** 100 unchanged layouts give no line, a new bar height gives one.
- **Recommendation:** Yes. The setting already has its own line.

### DC-19: Log one line per click on a crafting mark instead of four?

- **Id:** `DEBUG:noise:modules/SecureOverlay.lua:postClick`
- **Where:** `modules/SecureOverlay.lua:215`, `:249`, `:206`
- **Rule:** debug-logging-§9
- **Blocks the release:** no
- **Before:** [Click] overlay blacksmithing mouse-down LeftButton, then PostClick down=true, then PostClick down=false, then crafting overlay blacksmithing cast Blacksmithing.
- **After:** [Click] crafting overlay blacksmithing cast Blacksmithing. Another button gives one line that names it.
- **How often:** 3 lines less per click.
- **Test:** a left click, a right click and a shift-click, one line each.
- **Recommendation:** Yes. The other three were for a problem that is solved.

### DC-20: Drop the second line test mode writes?

- **Id:** `DEBUG:noise:modules/Preview.lua:Apply`
- **Where:** `modules/Preview.lua:404`
- **Rule:** debug-logging-§4
- **Blocks the release:** no
- **Before:** [Test] test mode on, then [Test] preview data on, every time.
- **After:** [Test] test mode on alone. The report still says whether sample data is on.
- **How often:** 1 line less per switch.
- **Test:** test mode on, off and ended by combat, one line each.
- **Recommendation:** Yes. Both lines say the same thing.

### DC-21: Log a bonus that does not add up once, not at every drawing?

- **Id:** `DEBUG:noise:modules/Bonuses.lua:Compute`
- **Where:** `modules/Bonuses.lua:309`
- **Rule:** debug-logging-§9
- **Blocks the release:** no
- **Before:** [Bonus] mining: 5 attributed past a modifier of 2, at each tooltip and window update while it lasts.
- **After:** The same line, written once until the numbers change.
- **How often:** 100 of the 700 steady-state lines go.
- **Test:** 100 unchanged calls give one line, other numbers give a second.
- **Recommendation:** Yes. One line is enough to find it.

## For LibKa0s

Nothing to ask. These are already open on the library, and all three reach this addon at v1.151.0:

- LibKa0s#184: the timing line of an opened window is prepared while logging is off (`libs/LibKa0s/DebugLogTiming.lua:145`,
  28 times in the measured session), and so is a finished stepped job's.
- LibKa0s#185: dragging in a color picker writes one line per step.
- LibKa0s#186: a simulation's start line prints `size nil`. The addon's own list and color values are DC-10, because its settings
  descriptor passes no formatter.

`libs/LibKa0s/Slash.lua:518` and `libs/LibKa0s/Lifecycle.lua:149` join their line before the addon's check, once per refused command and
once per enable or disable. That is too rare to raise.

## Side findings

None new. The frozen pinned statistic is SM-35 in the attempt file, and is not asked again.
