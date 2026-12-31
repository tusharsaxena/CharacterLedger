# Scope — Ka0s Character Ledger

## What it does

Character Ledger shows a WoW Forever character's skills and stats as bars the player can style:

- every weapon skill, every primary and secondary profession, and Defense, Lockpicking, Poisons and Riding,
  in four categories (Primary, Secondary, Weapon, Other);
- every bonus on a skill (racial, item, weapon enchant such as a fishing lure, buff), as an overlay
  segment, a text suffix, a tooltip breakdown and an expiry timer;
- character stats in four groups (base and melee/ranged, spell and regen, defense and resists,
  utility including movement speed), each scaled against its own reference with threshold markers;
- trainer directions for unlearned skills and the next rank, with a map-pin waypoint and Character Ledger's own arrow (its look, text, position and right-click menu are settings), or chat directions; a TomTom waypoint instead of the pin when the real TomTom is loaded (AF-SM-TOMTOM), unless Show waypoints with is set to Character Ledger's arrow (R8-CL3, LibKa0s#141's shared list);
- the character panel's other tabs (the six-windows run, 2026-11-26): reputations grouped as the Reputation tab
  groups them, each a standing bar (GitHub issue #6); currencies under the Currency tab's headers, a bar where one
  has a cap, never gold (#7); and the Statistics tab's counters, nested and folding, read only as a category opens;
- six windows, one per family (Professions, Skills, Character Stats, Currencies, Reputations, Statistics), and six
  LibDataBroker feeds, one per window, each tooltip sectioned and skinned and each feed with up to five pins (#11);
  alerts, a session log with ETA, an alt overview and gathering helpers;
- the profession specializations (Engineering's Gnomish and Goblin, Leatherworking's Dragonscale, Elemental
  and Tribal, Blacksmithing's Armorsmith and Weaponsmith with the Axe, Hammer and Sword masters), read from the
  spellbook or set by hand with `/cl spec`, with each one's quest giver and trainers once its gate is reached
  (GitHub issue #12);
- in a stat's or weapon skill's tooltip, what the value does in game with this character's numbers, an estimate
  marked "~" where only a published formula gives it (GitHub issue #20, `tooltips.row.explain`).

Each piece of the window is a setting: bar sizes, fill direction, colors (the skin's or the
player's), the border and the font, block order, docking, one or two columns, and the window's and
the detached blocks' frame strata. Test mode shows a sample character (`/cl test`), or the same
character with nothing recorded so every surface draws its empty view (`/cl test empty`), or with
Leatherworking at a specialization's gate under its level (`/cl test specs`); its alts hold a
specialization and weapon skills at their own level, and the Warrior its stats, and a Rogue fills Lockpicking
and Poisons in the Alts tab (docs/test-sim/2026-12-31-2/). The sample's weapons read its
own crit, its reputation and currency tooltips its own session gains, and one faction is at war
(docs/test-sim/2026-12-16/). The simulator plays a scripted session on the sample: skill-ups, one
to Cooking's cap, a lure, a mount, a level-up that leaves two weapons behind their caps, a weapon skill
trained, a statistic counted (docs/test-sim/2026-12-31/), a reputation crossing into Revered and two
currency gains, the second to its cap. No step learns a specialization: the sample is under every
specialization's level gate, and a session writes nothing (docs/test-sim/2026-12-14/).

## What it deliberately does not do

- **Retail.** The addon is Forever-only by owner decision; Retail does not list it (clients-§9).
- **Per-item or per-category broker feeds.** One feed per window (the six-windows run), each tooltip showing and hiding its own sections and rows (feedback round 2, FB-12); a feed shows several elements through its pins, never a feed per element.
- **Gold.** The Currencies window shows only the client's currency list (the owner's ruling, 2026-11-26).
- **Folding the character panel.** The tree windows' folds are the addon's own; reading a reputation or currency
  list opens its collapsed headers for the read and closes them again, never while that tab shows.
- **Recipe browsing or a tradeskill-window replacement.** Character Ledger opens the stock window.
- **Armor proficiencies, languages and class spell-school lines.** Not selected for v1.
- **Guessing.** A bonus it cannot attribute shows as "Other"; a trainer record no offline source confirms
  (the trainer probe, GitHub issue #3) keeps that in its data for the probe and the suites, and the popup
  shows no unverified mark (the owner, 2026-11-25). A stat the client API cannot give is left out, never faked.
- **Polling.** Skills update on `SKILL_LINES_CHANGED` / `CHAT_MSG_SKILL`, stats on throttled unit
  events, reputations on `UPDATE_FACTION`, currencies on `CURRENCY_DISPLAY_UPDATE`, and the Statistics on
  `CRITERIA_UPDATE`, registered only while they show or one is pinned, with a one-shot 1 s debounce; the only tickers run while something visible needs them (expiry timers, the speed read, the
  trainer popup's distances, the waypoint arrow) and stop when it hides.
