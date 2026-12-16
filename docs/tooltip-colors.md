# Tooltip colors — Ka0s Character Ledger

What each line of a row tooltip is colored by, and why. The layout and the R8-CL2 roles (the name, the kind line,
the section headings and their bands, the notes, the click hints) are in `modules/RowTooltip.lua`'s header; this doc
covers the round-9 color rules laid over them (owner feedback round 9, 2026-12-16: "add some color coding to the
numbers", "better coloring to the LHS text", "vertical spacing around the green text", "apply similar logic to all
other type of tooltips"). The owner picked them from the round-9 mockups' "Chosen" artboard: labels option B,
numbers option C. A Tier 3 doc in [ARCHITECTURE.md](ARCHITECTURE.md)'s Documentation map; the in-game checks are
SM-R9CL-1..8 in [smoke-tests.md](smoke-tests.md).

Every color is a CL skin token (`core/SkinSetup.lua`, `NS.SKIN_OWNER_TOKENS`), read through `NS.SkinColor`; nothing
is hard-coded. The row tooltip's tone names map to them in `NS.RowTooltip.TONES`.

## Labels (R9-CL1, option B: who acts)

| Tone | Token | Default | Used for |
|---|---|---|---|
| `you` | `cl.labelYou` | `#BFE3FF` pale blue | A row about the character: You miss, White hits miss (dual wielding), Your crit chance, Crit chance lost or gained, Your cap, Below cap, Bonuses (none), This session, To N, Next rank, Specialization; every row of a stat's explanation but Defense's; a currency's Amount, Cap, This week and This session; a reputation's Standing, Progress and This session; a statistic's Value |
| `youSub` | `cl.labelYouSub` | `#9CC4E0` | An indented row under a group about the character ("You miss" > Same-level target, "Physical damage cut" > +3 boss) |
| `them` | `cl.labelThem` | `#FFC79A` pale orange | A row about the target, the mob or the world: It dodges, It parries (from the front), Glancing white hits |
| `themSub` | `cl.labelThemSub` | `#D9B08C` | An indented row under a group about the other side: the weapon table's "their damage", Defense's Misses you, Crits you and Crushing blows (what the mob does) |
| `muted` | `gtip.muted` | the skin's | A context row: the weapon table's "target defense"; a description |
| `info` | `sem.info` | the skin's | A group's sub-heading (Same-level mob, +3 boss, You miss) and the weapon table's column heads, unchanged |

Purely informational rows keep the body color: Trainer, Can gather, Next (a node), the skinning and fishing helpers,
a statistic's Category. A rate under a row ("1% crit per") stays muted on both sides. High Contrast draws no dim
text, so its `youSub` and `themSub` are the full tints (the token's `skins.contrast`).

## Numbers (R9-CL1, option C: the heat scale)

A number with a clear good or bad sense takes one of five steps by how it treats the character. The "~" of an
estimate and a trailing qualifier ("at 65% damage") stay muted, as in R8-CL2. A table row's two columns (the
same-level target, the +3 boss) each take their own step (`colTones`).

| Step | Token | Default |
|---|---|---|
| `heat1` | `cl.heat1` | `#59CC73` green (follows `sem.good`) |
| `heat2` | `cl.heat2` | `#B5E06A` lime |
| `heat3` | `cl.heat3` | `#FFD24D` yellow |
| `heat4` | `cl.heat4` | `#FF8000` orange (follows `sem.warn`) |
| `heat5` | `cl.heat5` | `#FF5454` red (follows `sem.bad`) |

The bands (`NS.StatMeaning.BANDS`, read by `NS.StatMeaning.Heat` at the one decimal the value is drawn at):

| Band | Direction | heat1 | heat2 | heat3 | heat4 | heat5 | Numbers |
|---|---|---|---|---|---|---|---|
| `worse` | higher is worse | < 5 | < 10 | < 20 | < 40 | 40+ | You miss, White hits miss (dual wielding), It dodges, It parries, Glancing white hits (the chance), a stat's You miss and Your spells miss rows, Crushing blows |
| `better` | higher is better | 15+ | 12+ | 8+ | under 8 | never | Your crit chance (the weapon table), Crit chance's Same-level target and +3 boss rows |
| `critsYou` | higher is worse | 0% | < 2 | 5 or less (the base) | < 8 | 8+ | Defense's Crits you |
| `missesYou` | higher is better | 10+ | 7.5+ | 5+ (the base at the cap) | 4+ | under 4 | Defense's Misses you |
| `glanceDmg` | higher is better | 95+ | 85+ | 75+ | 65+ | under 65 | The weapon table's "their damage" (a glancing hit's damage: 95% on a same-level mob at the cap, about 65% on a +3 boss) |
| `critLost` | higher is worse | 0% | < 1 | < 3 | < 5 | 5+ | Crit chance lost |
| `critGained` | any gain | always | | | | | Crit chance gained |
| signed | the sign | a gain (+) | | | a loss under 3 points | a loss of 3+ | Crit chance change (`NS.StatMeaning.HeatSigned`) |

Why the tuned bands: the owner's two scales are `worse` and `better`; the rest are stats whose natural range would
leave those meaningless. A mob's crit on you is 5% at the base and 0% at crit immunity, so `worse` would draw every
character green; a mob's miss on you sits at 5% at the cap, so `better` would draw every character orange; a
glancing hit's damage runs 65% to 95%; a crit chance lost or gained is a point or two.

The meaning tones already in use are on the same scale: `good` is `heat1` (the cap sentence, "no fish escape", a
session gain, Below cap "fine"), `warn` is `heat4` (Below cap "low", a currency at its cap, "fish will escape") and
`bad` is `heat5` (Below cap "far below", At war, a session loss). The LDB tooltip's session gain ("+3" after a skill)
is `cl.heat1` too.

Where test mode draws each (the sample of `defaults/Preview_Forever.lua`, docs/test-sim/2026-12-16/): a session gain on
Stormwind and Ironforge (+25) and Honor Points (+34), a session loss on Darkmoon Prize Ticket (-8), "At war" on Bloodsail
Buccaneers, a currency at its cap on Tarnished Undermine Real (165 / 165), Below cap "fine" on Guns (105 / 110), "far
below" on Bows (81 / 110) and "low" on the Warrior alt's Maces (188 / 205, the Journal's Alts tab), and "Your crit
chance" on the sample's own weapons (Bows about 8.0% yellow and 6.2% orange). A simulation draws the same tree lines.

Left alone, as numbers with no good or bad sense, or one that depends on the class: target defense, the caps, counts,
ranks, money, a currency's amount, a reputation's standing, attack power, health, mana and regeneration, the armor and
resistance cuts, and a stat's own dodge, parry and block chance.

## The summary line (R9-CL2)

The one green sentence a tooltip ends its explanation with sits between two spacer lines: a gap with no rule, each a
line `RT.SPACER_H` (4 px) high, so with its own 2 px line gap the sentence has 6 px more room above and below than two
ordinary lines. The weapon table's "At N skill: boss miss ~X%, glancing hits deal ~Y%" (below the cap) is one, and
Defense's "No crits from a +3 boss at N defense" (the Defense skill and the Defense stat) is the other.
