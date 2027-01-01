# Character Ledger (Forever)

![Interface](https://img.shields.io/badge/Forever-1.60.1-brown)
![CurseForge Version](https://img.shields.io/curseforge/v/1864857)
<br>
[![License](https://img.shields.io/badge/License-MIT-orange)](LICENSE)
[![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)](https://github.com/tusharsaxena/WowAddonStandards)
[![Tests](https://img.shields.io/badge/Tests-1521%2F1521_passing-green)](docs/automated-tests/RESULTS.md)

![Character Ledger: Every skill and stat as bars](https://media.forgecdn.net/attachments/2505/622/characterledger-showcase-webp.webp)

Character Ledger puts your character's skills into windows of bars you can style: each weapon skill, your primary and secondary professions, Defense, Lockpicking, Poisons and Riding, and your character stats. A bar shows your rank against its cap, and anything raising it (a racial, an item, a fishing lure, a buff) as its own colored segment, with a timer when it runs out. An unlearned skill tells you where to train it. Character Ledger also shows what the character panel's other tabs show: your reputations, your currencies and your Statistics.

- Six windows, one for each part of the character panel: Professions (primary and secondary), Skills (weapon skills and the rest), Character Stats (the paper doll's numbers), Currencies, Reputations, and Statistics (the Statistics tab's counters, such as Times camped).
- Skills in four groups (Primary, Secondary, Weapon, Other) and stats in four more. Each group is a block you can collapse, reorder, sort, filter (only the professions at their cap that need training, say, or only the stats that aren't zero) or pop out into a frame of its own.
- Reputations grouped the way the Reputation tab groups them, each a standing bar such as "Honored 3,672 / 12,000"; currencies under the Currency tab's headers, with a bar where a currency has a cap; the Statistics categories nested as the tab nests them. Each header folds, and folding never touches the character panel itself.
- Hover tooltips with the bonus breakdown, the next rank and its trainer, your profession specialization, how far a weapon is behind its cap, and gathering and fishing hints.
- Tooltips that explain what a stat or weapon skill does for this character: Agility's crit, attack power and armor, the chance to miss a boss, the damage armor and resistances cut. Values marked ~ are estimates from published formulas. A weapon skill's tooltip sets a same-level target beside a +3 boss in two columns. Turn it off under Layout > Character Stats.
- Click a profession to open it, or an unlearned skill for its trainers, nearest first with their distance in yards, and a waypoint: a map pin with Character Ledger's own arrow pointing the way, a TomTom waypoint if you use TomTom (or Character Ledger's arrow anyway, if you set *Show waypoints with* to it on the Trainers and Waypoints page), or directions in chat.
- Six broker feeds for Titan Panel and the like, one per window, each showing up to five rows you pin, or text of your own set on the Broker page.
- Alerts: a short toast on every skill-up, a warning when a profession reaches the top of its rank and needs training, another when a weapon skill falls behind its cap (25 points by default), and (if you turn it on) one when a currency fills to its cap. The Alerts page sets how long a toast stays, how big it is and which sound channel it plays on.
- A Journal of your skill-ups, reputation changes and currency gains and spends, with an overview of your alts.
- Every part of the look is a setting: bar sizes, fill direction, colors, border, font, text, one or two columns, frame layering, and skins.

You set it up in the game's Settings → AddOns → Ka0s Character Ledger, or with `/cl`.

WoW Forever only. Retail has no weapon skills, Defense, level-based skill caps or weapon masters, so there is nothing for this addon to show there.

## Screenshots

**_Your character, as bars_**

![Your character, as bars](https://media.forgecdn.net/attachments/2505/623/characterledger-showcase-01-jpg.jpg)

**_Rank, cap and every bonus_**

![Rank, cap and every bonus](https://media.forgecdn.net/attachments/2505/624/characterledger-showcase-02-jpg.jpg)

**_Find your next trainer_**

![Find your next trainer](https://media.forgecdn.net/attachments/2505/625/characterledger-showcase-03-jpg.jpg)

**_The character panel, in one place_**

![The character panel, in one place](https://media.forgecdn.net/attachments/2505/626/characterledger-showcase-04-jpg.jpg)

**_Every gain, logged_**

![Every gain, logged](https://media.forgecdn.net/attachments/2505/627/characterledger-showcase-05-jpg.jpg)

**_Nine skins, one click_**

![Nine skins, one click](https://media.forgecdn.net/attachments/2505/628/characterledger-showcase-06-jpg.jpg)

## Usage

### Getting started

Each window has its own command: `/cl professions`, `/cl skills`, `/cl stats`, `/cl currencies`, `/cl reputations` and `/cl statistics` open or close it. `/cl show` opens the Professions window. `/cl toggle` opens all six, or closes them all when any is open, and `/cl hide` closes them all. You can also bind a key to each window and to the Journal, under the game's Options → Keybindings → Ka0s Character Ledger or on the Keybindings tab of this addon's General page.

The minimap button opens the settings on a left-click (as `/cl config` does) and a menu on a right-click, whose *Journal* entry opens or closes the Journal. `/cl disable` turns the whole addon off until you type `/cl enable`.

### The window frame

A window remembers where you dropped it, and the first time you open one it appears next to the Professions window. Drag the grip in its bottom-right corner to resize it; the new size becomes that window's Window width and Window height on the Layout page. `/cl lock`, or the lock button in any title bar, stops every window from moving and hides the grips, and `/cl unlock` frees them. If a window ends up somewhere you can't reach, Reset position under General → Master controls moves every window, the Journal and the alert toasts back to where they started; a detached block stays where you put it. The title bar also has a button that expands or collapses everything in the window, and a minimize button that folds the window down to its title bar and back; a folded window stays folded after a `/reload`. The six windows can't be minimized or expanded in combat, because their rows open professions; the Journal can. The close button or Escape puts a window away. Windows fade in and out as they open and close; General → Window turns the fade off or sets how long each way takes (0 seconds shows or hides at once). *Tool window scale* on the same tab resizes the debug console, the Sim mode step panel and the skin picker.

### Blocks and categories

Click a block's header to collapse it, or use the mark on its right to pull the block out into a frame of its own that you can place anywhere; the same mark on the frame docks it again, and the frame's minimize button collapses it to its title. Drag one of those frames against the side of another and the two merge into one window; its minimize button collapses every block in it, and right-clicking its title lets you split a block back out, unmerge them all or dock them. In the Reputations, Currencies and Statistics windows every category header (Alliance, Player vs. Player, Character, Wealth and the like) folds on a click and carries the same mark, so a category can get a window of its own too. Statistics categories start folded, and Character Ledger reads one only once you open it.

### Rows and the waypoint arrow

Hover a row for the details. Click a profession to open its window (out of combat), a weapon or Defense for the Skills tab, or an unlearned skill to see its trainers and set a waypoint. Shift-click puts the skill into chat. Right-click opens the row menu, where you can hide a skill or stat, or pin the row to its window's broker feed (up to five per feed, ordered and removed on Broker → Pins); a pinned row shows a pin mark after its name. The Rows page lists every skill and stat with an eye for the windows and one for the broker tooltip, so a hidden row comes back from there. A row opens from anywhere on it; if you'd rather it opened from its go icon only, set Layout → All windows → *Open a row from* to *Go icon only*. *Show row tooltips* and *Show click hints*, on the same tab, turn off the tooltips or just their click hints.

The waypoint arrow can be dragged wherever you want it. Right-click it to clear the waypoint, share it in chat, show it on the map, reopen the trainers, lock it or reset its position, open its settings, or hide it. Its look, text and position are on the Trainers and Waypoints page, which also sets the trainer popup's scale and maximum height.

### The Journal

`/cl journal`, or the journal mark in a window's title bar, opens the Journal: every skill-up, reputation change and currency gain or spend, an estimate of how long each skill will take to reach its cap at your current pace, and your other characters side by side. New session starts the count over, and Clear log empties this character's log after asking. Click a Log column header (Date, Time, Type, Name, Change, Zone) to filter by it: a day, a part of the day, one type, one skill, faction or currency, gains or losses, a zone. Filters combine, the summary beside the Log counts what they leave, and Clear filters drops them all. The window's scale, opacity and strata are on the Journal page.

### Test mode, Sim mode and skins

Test mode fills everything with a sample character, a level 22 Dwarf Hunter, so you can try a layout before your own character has the skills to show it. Turn it on with `/cl test`, the minimap button's right-click menu or the Test mode box under General → Master controls. A band across each window and the sample arrow says you are looking at sample data, and each test alert starts with TEST. `/cl test empty` shows the same character with nothing recorded yet, as a fresh character's windows, Journal and feeds look, and `/cl test specs` shows its Leatherworking at 225, where the specializations open up. Sim mode plays a short fishing trip on the same character: a skill-up every few seconds (one takes Cooking to its cap), a lure going on and off, a mount changing your speed, a level-up that leaves two weapons behind their caps, a new weapon skill, one more kill for the Statistics window, a reputation crossing into Revered and two currency gains, the second filling it to its cap. Start it with `/cl sim` or the Sim mode box; its alerts start with SIM, and its step panel stays up until you stop it, which puts your own character back. Combat ends both, and neither saves anything.

`/cl skin` opens the skin picker. While it is open the windows show test mode's sample character, dressed in whichever skin you pick, and the eye button turns that preview off and on. Press Apply to keep the skin; closing the picker without applying puts everything back the way it was.

Everything else lives under Settings → AddOns → Ka0s Character Ledger, which `/cl` (or `/cl config`) opens, and `/cl help` (or `/characterledger help`) lists every command.

## How the bars work

- Character Ledger reads your skills, stats, reputations and currencies from the game when they change, never on a timer. A few things tick, and only while you can see them: a bonus timer, your speed while a speed stat is shown, the trainer window's distances, and the waypoint arrow. Statistics are read only while their window or feed tooltip is open, or while one is pinned.
- Each skill lands in its group and gets its cap: a profession's rank cap, or five times your level for a weapon skill.
- The bonus on top is split by where it comes from: your race, an item, a weapon enchant such as a lure, or a buff. Anything it can't place shows as Other rather than a guess.
- Stats are drawn against a scale for your level, with marks at the caps that matter (hit, resistances, crit immunity).
- The colors come from your skin unless you turn that off and pick your own. Each group keeps its own color either way.

## FAQ

| Question | Answer |
|---|---|
| Does it work on Retail? | No. The game doesn't list it on Retail at all. |
| Do I need to install anything else? | No. Everything the addon needs comes inside it. TomTom is optional: if you have it, waypoints go to TomTom, unless you set Trainers and Waypoints → *Show waypoints with* to *Character Ledger's arrow*. |
| Why does a cooking, first aid or fishing teacher say "Sells" or "Quest"? | Those ranks aren't trained. You buy a book from that vendor or do that NPC's quest, and the card says which. Artisan in those three is always a quest, and the trainer window says so. |
| Where do I train Artisan in a craft? | From a master trainer outside the capitals, such as Drakk Stonehand in the Hinterlands for Alliance leatherworkers. The capitals' trainers stop at Expert. |
| Can I see every trainer, not just my next rank's? | Tick Show all trainers in the trainer window. It lists every rank, Artisan first, and marks the trainers for your next rank. |
| Does it know my Gnomish, Goblin, leatherworking or blacksmithing specialization? | Yes. Once Engineering reaches 200, Leatherworking 225 or Blacksmithing 200, the profession's tooltip says a specialization is available (or names the level it opens at: 30 for Engineering, 40 for the others, 50 for the Axe, Hammer and Sword masters), and its trainer window lists each one's quest giver and trainers with a waypoint (a Weaponsmith at 250 also sees the Axe, Hammer and Sword masters). Once you have one, the tooltip names it and the Journal's Alts tab adds it after the skill, as in 230/300 · Gnomish. It's read from your spellbook. If it doesn't show, set it yourself with `/cl spec gnomish` (`/cl spec` lists the names; `/cl spec clear engineering` undoes it). |
| Can I see my alts' skills? | Yes. Log each character in once and the Journal's Alts tab shows them all, with their reputations and currencies. Hover a cell for that row's tooltip as of the last time you played that character, without the live bonus and session lines. A profession or weapon a character could learn and hasn't reads "-". |
| What is the difference between Character Stats and Statistics? | Character Stats are the paper doll's numbers (Strength, crit, armor). Statistics are the character panel's Statistics tab: counters such as Times camped or Auctions posted. |
| Does Character Ledger show my gold? | No. The Currencies window shows only the currencies the game lists. |
| Where are my settings stored? | In a profile, so characters can share a layout or keep their own; switch on the Profiles page. |

## Troubleshooting

| Symptom | Fix |
|---|---|
| The window doesn't move when I drag it | It is locked. Type `/cl unlock`. |
| Clicking a profession does nothing | You are in combat. Professions open from the window once combat ends. |
| A command says the addon is disabled | Type `/cl enable`. |
| The window shows a Dwarf Hunter's skills | Test mode is on. Type `/cl test` to turn it off. |
| The window sits behind my bags or another window | Raise it with Window strata, on that window's tab of the Layout page. |
| Something looks wrong and I want to report it | Follow [Reporting a bug](#reporting-a-bug) below. |

## Reporting a bug

- Type `/cl debug on` and reproduce the bug.
- Type `/cl diagnostics`.
- If the debug window isn't open, open it with `/cl debug`. Press **Copy**, copy the entire output, and include it with your bug report.

The report is added after the debug trace in the same window, so one copy carries both.

## Issues and feature requests

Bugs, ideas and planned work all go in the GitHub issue tracker:
[https://github.com/tusharsaxena/CharacterLedger/issues](https://github.com/tusharsaxena/CharacterLedger/issues).
Please file reports there rather than in comments, so nothing gets lost.

## Version History

| Version | Date | Highlights |
|---|---|---|
| 2.3.0 | 2027-01-02 | - Added alert settings for how long toasts stay, their scale, the sound channel, and whether a rank cap alert also prints in chat<br>- Added scale, opacity and strata settings for the Journal, scale and maximum height for the trainer popup, and a Tool window scale for the debug console and other tool windows<br>- Added Show row tooltips and Show click hints (Layout > All windows), so you can turn off the row tooltips or just the hints at their foot<br>- Added a Poisons bar for Rogues, next to Lockpicking<br>- Corrected the trade of five trainers on Zephras Isle and in Durotar, added Skinning and Herbalism trainers in Durotar, and removed one wrong entry |
| 2.2.0 | 2026-12-26 | - Added a Show waypoints with setting (Automatic, TomTom, Character Ledger's arrow or Chat only) in place of Waypoint method and Arrow source; your old choice carries over<br>- Windows draw only the rows you can see, so big windows open, scroll and fold faster, and a large Statistics unfold reads a step at a time<br>- Scrolling the Journal's log and opening its Alts tab do less work<br>- Row tooltips use the shared tooltip layout, with thin rules between sections and banded headings<br>- Long window titles are trimmed to fit, and test mode's sample arrow says when waypoints go to chat |
| 2.1.0 | 2026-12-17 | - Added profession specializations (Gnomish and Goblin Engineering, Dragonscale, Elemental and Tribal Leatherworking, Armorsmith and Weaponsmith), with the gates and trainers in the row tooltip, the trainer popup and the Journal's alt list<br>- Added a line under each stat and weapon skill in the row tooltip that says what the value does, with miss, dodge, parry and crit against a same-level mob and a +3 boss<br>- Reworked the row tooltips: labels tinted by whether you or the mob acts, and numbers colored from green to red<br>- Added a minimize button to every window's title bar, and windows that fade in and out (General > Window)<br>- Added an Arrow source setting that uses Character Ledger's arrow even with TomTom loaded, and locked windows now hide their resize grip |
| 2.0.0 | 2026-12-13 | - Added bars for every weapon skill, profession, Defense, Lockpicking and Riding, with bonus segments, timers and tooltips that break each bonus down<br>- Added six windows (Professions, Skills, Character Stats, Currencies, Reputations and Statistics), each with a broker feed that holds up to five pins<br>- Added trainer directions and waypoints for unlearned skills and the next rank<br>- Added blocks you can collapse, reorder, detach and lay out in one or two columns, with a separate bar look for detached windows, tooltips and the Journal<br>- Added cap and weapon alerts, the Journal, an alt overview, test and sim modes, a key binding per window and a minimap button |

## Credits

- Open Iconic by Waybury, MIT license, https://github.com/iconic/open-iconic (the window and console marks).
- Phosphor by Phosphor Icons, MIT license, https://github.com/phosphor-icons/core (the go mark on every row, the Progress sort mark, each block's filter mark and the pin mark on a pinned row).
