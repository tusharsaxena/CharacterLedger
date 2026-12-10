# Character Ledger (Forever)

![WoW](https://img.shields.io/badge/WoW-Forever_1.60.1-purple)
![CurseForge Version](https://img.shields.io/curseforge/v/1864857)
![License](https://img.shields.io/badge/License-MIT-orange)
![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)
![Tests](https://img.shields.io/badge/Tests-1274%2F1274_passing-green)

Character Ledger puts your character's skills into windows of bars you can style: each weapon skill, your primary and secondary professions, Defense, Lockpicking and Riding, and your character stats. A bar shows your rank against its cap, and anything raising it (a racial, an item, a fishing lure, a buff) as its own colored segment, with a timer when it runs out. An unlearned skill tells you where to train it. Character Ledger also shows what the character panel's other tabs show: your reputations, your currencies and your Statistics.

- Six windows, one for each part of the character panel: Professions (primary and secondary), Skills (weapon skills and the rest), Character Stats (the paper doll's numbers), Currencies, Reputations, and Statistics (the Statistics tab's counters, such as Times camped).
- Skills in four groups (Primary, Secondary, Weapon, Other) and stats in four more. Each group is a block you can collapse, reorder, sort, filter (only the professions at their cap that need training, say, or only the stats that aren't zero) or pop out into a frame of its own.
- Reputations grouped the way the Reputation tab groups them, each a standing bar such as "Honored 3,672 / 12,000"; currencies under the Currency tab's headers, with a bar where a currency has a cap; the Statistics categories nested as the tab nests them. Each header folds, and folding never touches the character panel itself.
- Hover tooltips with the bonus breakdown, the next rank and its trainer, how far a weapon is behind its cap, and gathering and fishing hints.
- Click a profession to open it, or an unlearned skill for its trainers, nearest first with their distance in yards, and a waypoint: a map pin with Character Ledger's own arrow pointing the way, a TomTom waypoint if you use TomTom, or directions in chat.
- Six broker feeds for Titan Panel and the like, one per window, each showing up to five rows you pin.
- Alerts: a short toast on every skill-up, a warning when a profession reaches the top of its rank and needs training, another when a weapon skill falls behind its cap (25 points by default), and (if you turn it on) one when a currency fills to its cap.
- A Journal of your skill-ups, reputation changes and currency gains and spends, with an overview of your alts.
- Every part of the look is a setting: bar sizes, fill direction, colors, border, font, text, one or two columns, frame layering, and skins.

You set it up in the game's Settings → AddOns → Ka0s Character Ledger, or with `/cl`.

WoW Forever only. Retail has no weapon skills, Defense, level-based skill caps or weapon masters, so there is nothing for this addon to show there.

## Usage

Each window has its own command: `/cl professions`, `/cl skills`, `/cl stats`, `/cl currencies`, `/cl reputations` and `/cl statistics` open or close it. `/cl toggle` opens all six, or closes them all when any is open, and `/cl hide` closes them all. You can also bind a key to each window and to the Journal, under the game's Options → Keybindings → Ka0s Character Ledger or on the Keybindings tab of this addon's General page.

A window remembers where you dropped it. The first time you open one, it appears next to the Professions window. Drag the grip in its bottom-right corner to resize it, and the new size becomes that window's Window width and Window height on the Layout page. `/cl lock`, or the lock button in any title bar, stops every window from moving and hides the grips; `/cl unlock` frees them again. The title bar also has a button that expands or collapses everything in the window at once. The close button or Escape puts a window away.

Each block has a header. Click it to collapse the block, or use the mark on its right to pull the block out into a frame of its own that you can place anywhere; the same mark on the frame docks it again. Drag one of those frames against the side of another and the two merge into a single window. Right-click the merged window's title to split a block back out, unmerge them all or dock them. In the Reputations, Currencies and Statistics windows every category header (Alliance, Player vs. Player, Character, Wealth and the like) folds when you click it and carries the same mark, so a category can get a window of its own too. Every Statistics category starts folded, and Character Ledger reads one only once you open it, so the window costs nothing until you look.

Hover a row for the details. Click a profession to open its window (out of combat), a weapon or Defense for the Skills tab, or an unlearned skill to see its trainers and set a waypoint. Shift-click puts the skill into chat. Right-click opens the row menu, where you can hide the row or pin it to its window's broker feed (up to five per feed, ordered and removed on Broker → Pins); a pinned row shows a pin mark after its name. A row opens from anywhere on it; if you'd rather it opened from its go icon only, set Layout → All windows → *Open a row from* to *Go icon only*.

The waypoint arrow can be dragged wherever you want it. Right-click it to clear the waypoint, share it in chat, show it on the map, reopen the trainers, lock it or reset its position, open its settings, or hide it. Its look, text and position are on the Trainers and Waypoints page.

Test mode fills everything with a sample character, a level 22 Dwarf Hunter, so you can try a layout before your own character has the skills to show it. Turn it on with `/cl test`, from the minimap button's right-click menu, or with the Test mode box under General → Master controls. A band across each window and across the top of the sample arrow says you are looking at sample data, and each test alert starts with TEST. `/cl test empty` shows the same character with nothing recorded yet, which is what each window, the Journal and the feeds look like on a fresh character. Sim mode plays a short fishing trip on the same character: a skill-up every few seconds (one takes Cooking to its cap), a lure going on and off, a mount changing your speed, then a reputation crossing into Revered and two currency gains, the second filling it to its cap. Start it with `/cl sim` or the Sim mode box; its alerts start with SIM. Its step panel stays up until you stop it, and stopping it puts your own character back. Combat ends both, and neither saves anything.

`/cl skin` opens the skin picker. While it is open the windows show test mode's sample character, dressed in whichever skin you pick, and the eye button turns that preview off and on. Press Apply to keep the skin; closing the picker without applying puts everything back the way it was.

`/cl journal`, or the journal mark in a window's title bar, opens the Journal: every skill-up, reputation change and currency gain or spend, an estimate of how long each skill will take to reach its cap at your current pace, and your other characters side by side. New session starts the count over, and Clear log empties this character's log after asking. Each Log row says its type (Skill-up, Reputation or Currency) in a color of its own. Click a Log column header (Date, Time, Type, Name, Change, Zone) to filter by it: a day, a part of the day, one type, one skill, faction or currency, gains or losses, a zone. Filters combine, the summary beside the Log counts what they leave, and Clear filters drops them all.

The minimap button opens the settings on a left-click and a menu on a right-click, whose *Journal* entry opens or closes the Journal. `/cl disable` turns the whole addon off until you type `/cl enable`. If you'd like to help, type `/cl probe` once, press Copy on the debug console it writes to, and send the text to the author. It records how WoW Forever reports your skills, reputations, currencies and Statistics, and changes nothing.

Everything else lives under Settings → AddOns → Ka0s Character Ledger, and `/cl help` (or `/characterledger help`) lists every command.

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
| Do I need to install anything else? | No. Everything the addon needs comes inside it. TomTom is optional: if you have it, waypoints go to TomTom. |
| Why does a cooking, first aid or fishing teacher say "Sells" or "Quest"? | Those ranks aren't trained. You buy a book from that vendor or do that NPC's quest, and the card says which. Artisan in those three is always a quest, and the trainer window says so. |
| Where do I train Artisan in a craft? | From a master trainer outside the capitals, such as Drakk Stonehand in the Hinterlands for Alliance leatherworkers. The capitals' trainers stop at Expert. |
| Can I see every trainer, not just my next rank's? | Tick Show all trainers in the trainer window. It lists every rank, Artisan first, and marks the trainers for your next rank. |
| Can I see my alts' skills? | Yes. Log each character in once and the Journal's Alts tab shows them all, with their reputations and currencies. Hover a cell for the same tooltip the main window shows for that row, from the last time you played that character (without the bonuses and session lines only the character you're on knows). A profession or weapon a character could learn and hasn't reads "-". |
| What is the difference between Character Stats and Statistics? | Character Stats are the paper doll's numbers (Strength, crit, armor). Statistics are the character panel's Statistics tab: counters such as Times camped or Auctions posted. |
| Does Character Ledger show my gold? | No. The Currencies window shows only the currencies the game lists. |
| Where are my settings stored? | In your own profile, so characters can share a layout or keep their own. |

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
| 0.1.0 | Unreleased | - Every weapon skill, profession, Defense, Lockpicking and Riding as bars, with your stats beside them<br>- Bonus segments with timers, and tooltips that break each bonus down<br>- Trainer directions and waypoints for unlearned skills and the next rank<br>- Blocks you can collapse, reorder, detach, and lay out in one or two columns<br>- Six windows: Professions, Skills, Character Stats, Currencies, Reputations and Statistics<br>- Six broker feeds with up to five pins each, cap and weapon alerts, the Journal and an alt overview<br>- Settings for every part of the look, skins, test mode and a sim mode<br>- A key binding per window and the Journal, and the minimap button |

## Credits

- Open Iconic by Waybury, MIT license, https://github.com/iconic/open-iconic (the window and console marks).
- Phosphor by Phosphor Icons, MIT license, https://github.com/phosphor-icons/core (the go mark on every row, the Progress sort mark, each block's filter mark and the pin mark on a pinned row).
