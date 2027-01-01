local _, NS = ...
-- modules/RowTooltip.lua — the row tooltip (design §6.2/§6.3, mockup "Tooltips", plan Task 3.3): the
-- numbers with the effective rank, the bar, every bonus source (a temp one with its time left), the
-- session's gains and the ETA (T4.3's session log, when loaded), the next rank and its trainer, a
-- weapon's distance to its cap, the gathering and fishing helpers (design §12 item 4), a stat's
-- markers and scale, what a stat or weapon-skill value does in game (NS.StatMeaning, GitHub issue #20), and the
-- click hints. Drawn on GameTooltip with one tooltip-style Widgets Bar laid
-- under its header; GameTooltip is never re-skinned (Skin's Tooltip is for library tooltips).
--
-- The layout is option A of the 2026-12-15 tooltip mockup (CL-TIP): the name with its numbers on the right and a
-- muted kind line under it (a stat: its bar scale), the bar; the rows (their roles below); "What it means" (a
-- primary stat: "What it gives you") after a divider, a target group's rows indented under its sub-heading;
-- the footnotes after a divider at the foot; then the click hints, one per line, the key left and what it does
-- right. Every row tooltip opens at least RT.MIN_WIDTH wide (or the bar's room), so each wraps alike.
--
-- Roles (R8-CL2, the owner's round-8 ruling): every row tooltip draws option A's roles. The name in the title
-- color two sizes up with its value in the value color; the kind line muted, one size down; a row's label in the
-- body color, its value in the value color (a meaning value keeps good, warn or bad; a bonus its own); a section
-- heading in the title color one size up; a target group's sub-heading in the info color; an indented row's label
-- subtle and its value body, its "~" and trailing qualifier muted; the notes in the footer color and the click
-- hints (the key in the emphasis color, the action muted) one size down; each divider a hairline rule. A skill's
-- tooltip is option B: option A's colors, each section heading on a tinted band, a weapon's "What it means" as a
-- two-column table (the same-level target and the +3 boss, NS.StatMeaning.WeaponTable), its notes on one line and
-- its click hints on one line.
--
-- R8B-CL1 (the owner's round-8b Axes tooltip): a line whose left text is empty draws at no height in the client, so
-- the table's header row ran over the next row and up into the band: every line goes over with a left text (a space at
-- least). The same-level column sits at least RT.COL_W in from the boss column's right edge, further when the widest
-- boss value needs it, and the tooltip opens wide enough for the widest table row (measured in its fonts before Show).
--
-- R9-CL1 (the owner's round-9 pick from the 2026-12-16 color mockups): a label tints by who acts (option B), `you`
-- (the character: "You miss", "Your cap", "Below cap") pale blue or `them` (the target, the mob, the world: "It
-- dodges", Defense's "Crits you") pale orange, an indented row its tint's dimmer step (`youSub`, `themSub`); a context
-- row stays muted and a group's sub-heading info. A number with a clear good or bad sense takes a step of the
-- five-step heat scale (option C), `heat1` green to `heat5` red (NS.StatMeaning.Heat); `good`, `warn` and `bad` read
-- heat1, heat4 and heat5, so every meaning color is on the one scale. A table row's two columns tone apart
-- (`colTones`). Every color is a CL skin token (cl.labelYou .. cl.heat5, core/SkinSetup.lua). docs/tooltip-colors.md.
-- R9-CL2: a summary line (the weapon table's cap sentence, Defense's crit-immune defense) has a `spacer` above and
-- below it: a line RT.SPACER_H high, a gap with no rule.
--
-- NS.RowTooltip.Lines(entry, kind, openFrom[, alt]) -> { { left, right, tone, rightTone, size?, est?, tail?,
--   section?, cols?, colTone?, colTones?, hints? } | { bar = true } | { divider = true } | { spacer = true } }, pure;
--   tones: body, value, muted, subtle, title, heading, info, footer, emphasis, accent, temp, perm, good, warn, bad,
--   you, youSub, them, themSub, heat1..heat5 (RT.TONES their tokens); size: the font size's step from the body
--   (RT.SIZES); `cols` a table row's two value columns, `colTones` their tones ({ same-level, boss }; `colTone` both
--   when absent); `hints` a one-line hint's { key, action } pairs.
-- NS.RowTooltip.Show(row), .ShowEntry(owner, entry, kind, opts), .Hide(row), .Bar()
--
-- `alt` (R6-SM-04, the Journal's Alts cells): { level, faction, race, specs } of another character, whose entry is its
-- snapshot row (modules/Alts.lua). The lines then leave out what only the player's own client knows: the bonus
-- breakdown (live buffs, items, racials), this session's gains and ETA (the log is the player's), the fishing
-- helper (the player's zone); the next rank, its trainer and a weapon's cap are that character's own.

NS.RowTooltip = {}
local RT = NS.RowTooltip
local L = NS.L
local Bar = NS.BarStyle   -- the bar's settings; the bar itself is NS.Widgets.Bar (AD-80-SM)
local DOT = " \194\183 "

-- The muted line under a skill's name: what kind of skill it is (CL-TIP).
local KIND_WORD = { primary = L["Primary skill"], secondary = L["Secondary skill"], weapon = L["Weapon skill"],
                    other = L["Other skill"] }

-- An indented row (CL-TIP): GameTooltip draws a line's leading spaces, so a row under a sub-heading starts in.
local INDENT = "    "
RT.INDENT = INDENT

-- The least width every row tooltip opens at, so each wraps alike (CL-TIP); the bar's own room wins when wider.
RT.MIN_WIDTH = 310

local function line(out, left, right, tone, rightTone)
    local l = { left = left, right = right, tone = tone or "body", rightTone = rightTone or tone or "body" }
    out[#out + 1] = l
    return l
end

--- A row (R8-CL2, option A): a body label and its value in the value color, or `rightTone` (a meaning color).
local function kv(out, left, right, rightTone) return line(out, left, right, "body", rightTone or "value") end

--- A row about the character (R9-CL1, option B): its label in the `you` tint.
local function mine(out, left, right, rightTone) return line(out, left, right, "you", rightTone or "value") end

--- A section heading: the title color one size up; option B draws it on a tinted band.
local function heading(out, text)
    local l = line(out, text, nil, "heading")
    l.size, l.section = 1, true
    return l
end

-- The size steps (R8-CL2): the name two up, a heading one up, the kind line, notes and hints one down. Since
-- LibKa0s#142 (the owner's R16) the steps and the line roles are the library's (LibKa0s-TooltipBlock-1.0's
-- SIZES and ROLES, which were this tooltip's): read from it, with the same values here without it.
local TBL = LibStub and LibStub("LibKa0s-TooltipBlock-1.0", true)
local ROLES = TBL and type(TBL.ROLES) == "table" and TBL.ROLES or nil
RT.SIZES = TBL and type(TBL.SIZES) == "table" and TBL.SIZES or { title = 2, heading = 1, body = 0, small = -1 }

-- ---------------------------------------------------------------------------------------------
-- Skill lines
-- ---------------------------------------------------------------------------------------------

--- The header (CL-TIP): the name with its numbers on the right, the kind of skill muted under it, the bar.
local function header(out, e)
    local mod = tonumber(e.modifier) or 0
    local text = NS.Widgets.BarText(e.rank, mod, e.max)
    if mod ~= 0 then text = text .. DOT .. L["effective %d"]:format(e.rank + mod) end
    line(out, e.name, text, "title", "value").size = RT.SIZES.title
    line(out, KIND_WORD[e.category] or L["Other skill"], nil, "muted").size = RT.SIZES.small
    out[#out + 1] = { bar = true }
end

local function bonusLines(out, e)
    local b = NS.Bonuses and NS.Bonuses:Breakdown(e.key)
    local sources = b and b.sources or {}
    if #sources == 0 then
        mine(out, L["Bonuses"], L["none"], "muted")
        return
    end
    heading(out, L["Bonuses"])
    for _, s in ipairs(sources) do
        local amount = ("%+d"):format(s.amount or 0)
        if s.kind == "temp" and s.expires then
            amount = amount .. DOT .. NS.Widgets.BarFormatTimer(s.expires - GetTime())
        end
        line(out, s.label, amount, "body", s.kind == "temp" and "temp" or "perm")
        out[#out].tone = s.kind == "temp" and "temp" or "perm"
    end
end

--- An ETA as the mockup reads it: "~30 m", "~14 h" (the Journal and the alerts).
function RT.FormatETA(sec)
    if sec < 3600 then return L["~%d m"]:format(math.max(1, math.floor(sec / 60 + 0.5))) end
    return L["~%d h"]:format(math.floor(sec / 3600 + 0.5))
end

--- An ETA as the row tooltip words it (CL-TIP): "about 26 min", "about 14 h".
function RT.AboutETA(sec)
    if sec < 3600 then return L["about %d min"]:format(math.max(1, math.floor(sec / 60 + 0.5))) end
    return L["about %d h"]:format(math.floor(sec / 3600 + 0.5))
end

local function sessionLines(out, e)
    local log = NS.Preview.Log()
    if not log then return end
    -- This skill's points and its rate over the whole session ("+6 \194\183 3 per hour").
    local gains = log:GainsFor(e.key)
    if gains > 0 then
        local rate = math.floor(log:Rate(math.huge, nil, e.key) + 0.5)
        mine(out, L["This session"], L["+%d \194\183 %d per hour"]:format(gains, rate))
    end
    local eta = log:ETA(e.key)
    if type(eta) == "number" then
        mine(out, L["To %d"]:format(e.max), RT.AboutETA(eta))
    end
end

local function trainerText(t)
    local text = ("%s, %s"):format(t.name, NS.Rows.Place(t))
    local learn = NS.Trainers.LearnNote(t)   -- GitHub issue #3: a book or quest, not a trainer
    if learn then text = text .. " \194\183 " .. learn end
    return NS.Specs and NS.Specs.WithRole(t, text) or text   -- GitHub issue #12: Melbin's school
end

local function rankLines(out, e, alt)
    local nr = NS.Trainers and (alt and NS.Trainers:NextRank(e.key, e.rank, e.max, alt.level, alt.faction, alt.race)
        or NS.Trainers:NextRank(e.key, e.rank, e.max))
    if not nr then return end
    mine(out, L["Next rank"], L["%s at %d \194\183 Lv %d"]:format(nr.rankName, e.max, nr.minLevel))
    if nr.trainers[1] then kv(out, L["Trainer"], trainerText(nr.trainers[1])) end
end

-- GitHub issue #12: the character's specializations, else the hint at the gate (NS.Specs.TooltipLines); another
-- character's from its snapshot (alt.specs), the player's from the spellbook over the stored record.
local function specLines(out, e, alt)
    local S = NS.Specs
    if not (S and S.For(e.key)) then return end
    local map, level = alt and alt.specs, alt and alt.level
    if not alt then map, level = S.Mine(), NS.Preview.Character().level end   -- the sample's level in test mode
    for _, l in ipairs(S.TooltipLines(map, e, level)) do   -- the character's own specs: the `you` tint (R9-CL1)
        line(out, l.left, l.right, l.tone == "body" and "you" or l.tone, l.rightTone)
    end
end

local function weaponLines(out, e, alt)
    local level = tonumber(alt and alt.level or NS.Preview.Character().level) or 0
    local cap = NS.SkillHelpers.WeaponCap(level)
    mine(out, (alt and L["Their cap (Lv %d)"] or L["Your cap (Lv %d)"]):format(level), tostring(cap))
    local gap = cap - e.rank   -- the base rank's distance, as the weapon-gap alert measures it
    local tone, word = "good", L["fine"]
    if gap >= 25 then tone, word = "bad", L["far below"] elseif gap > 10 then tone, word = "warn", L["low"] end
    mine(out, L["Below cap"], ("%d" .. DOT .. "%s"):format(math.max(gap, 0), word), tone)
end

-- GitHub issue #20: what the value does in game, with this character's numbers (NS.StatMeaning), under the
-- numbers while Bars > Main window tooltip > Explain stats and weapon skills is on. Its rows come in copies (the
-- memo's tables stay as they are): an indented one starts INDENT in, and a footnote goes to `notes`, which
-- footer draws at the tooltip's foot (CL-TIP).
-- Option B (R8-CL2): a learned weapon skill's explanation is NS.StatMeaning.WeaponTable's two-column table.
local function meaningLines(out, notes, e, kind, alt, b)
    local SM = NS.StatMeaning
    local lines = SM and (b and e.category == "weapon" and SM.WeaponTable(e, alt) or SM.Lines(e, kind, alt)) or {}
    if #lines == 0 then return end
    out[#out + 1] = { divider = true }
    for _, l in ipairs(lines) do
        if l.note then
            notes[#notes + 1] = l.left
        elseif l.spacer then
            out[#out + 1] = { spacer = true }   -- R9-CL2: the gap around a summary line
        else
            local c = line(out, l.indent and (INDENT .. l.left) or l.left, l.right, l.tone, l.rightTone)
            c.size, c.est, c.tail, c.section, c.cols, c.colTone = l.size, l.est, l.tail, l.section, l.cols, l.colTone
            c.colTones, c.summary = l.colTones, l.summary
        end
    end
end

--- The footnotes, after a divider: in the footer color one size down, one per line, wrapping; option B's (`merged`)
--- on one line.
local function footer(out, notes, merged)
    if #notes == 0 then return end
    out[#out + 1] = { divider = true }
    if merged then
        line(out, table.concat(notes, " "), nil, "footer").size = RT.SIZES.small
        return
    end
    for _, n in ipairs(notes) do line(out, n, nil, "footer").size = RT.SIZES.small end
end

--- The rank that next raises the skinnable level: every 5 from 100, every 10 below.
local function skinBreakpoint(rank)
    if rank >= 100 then return rank - rank % 5 + 5 end
    return rank - rank % 10 + 10
end

local HELPERS = {}

-- Layout > Professions > Gathering hints' Gathering and fishing hints row (skills.helperTooltip).
local function helpersOn()
    return not (NS.GetSetting and NS.db and NS.GetSetting("skills.helperTooltip") == false)
end

function HELPERS.skinning(out, e)
    local H = NS.SkillHelpers
    line(out, L["Skinning %d: mobs up to Lv %d"]:format(e.rank, H.SkinnableLevel(e.rank)), nil, "body")
    local nxt = skinBreakpoint(e.rank)
    line(out, L["Next breakpoint: %d (mobs up to Lv %d)"]:format(nxt, H.SkinnableLevel(nxt)), nil, "muted")
end

local function nodeLines(out, e)
    local n = NS.SkillHelpers.Nodes(e.key, e.rank)
    if not n then return end
    local best = n.gatherable[#n.gatherable]
    if best then kv(out, L["Can gather"], best.name) end
    if n.next then kv(out, L["Next"], L["%s at %d"]:format(n.next.name, n.next.need)) end
end
HELPERS.mining, HELPERS.herbalism = nodeLines, nodeLines

function HELPERS.fishing(out, e)
    local need = NS.SkillHelpers.FishingNeedHere()
    if not need then return end
    local zone = type(GetZoneText) == "function" and GetZoneText() or ""
    local mod = tonumber(e.modifier) or 0
    local ok = e.rank + mod >= need
    kv(out, L["Fishing in %s needs ~%d (you: %d +%d)"]:format(zone, need, e.rank, mod),
        ok and L["no fish escape"] or L["fish will escape"], ok and "good" or "warn")
end

-- The click hints, one per line, the key left and what it does right (CL-TIP), as Open a row from says (round 8,
-- R8-1): Go icon only names the Arrow (the go icon), Full row a Click anywhere on the row. A trainer row links
-- nothing, so it has no Shift-click line. A double line never wraps.
local ACTION = {
    secure = L["open the profession"], tradeskill = L["open the profession"], skills = L["Skills tab"],
    trainer = L["trainers and waypoint"], paperdoll = L["character panel"],
}
local NO_LINK = { trainer = true }

-- What the tooltip shows (Layout > All windows > Row tooltip; the settings review of 2026-12-30, D-4): { show,
-- hints }, read at the first hover after a change. Every write, profile switch and reset sends LAYOUT_CHANGED,
-- which drops the record, so a hover reads no setting for it (options-ui-§29); NS.StandUp drops it too.
local shows
local function look()
    if not shows then
        shows = { show = NS.GetSetting("tooltips.row.show") ~= false, hints = NS.GetSetting("tooltips.row.hints") ~= false }
    end
    return shows
end

--- Forget the kept switches; the next hover reads them again. LAYOUT_CHANGED does it on a write, and NS.StandUp
--- for a write or a profile switch made while stood down, which sends and hears no message (SM-37).
function RT.ForgetLook() shows = nil end

if NS.NewBusTarget then
    RT.events = NS.NewBusTarget()
    if RT.events then RT.events:RegisterMessage(NS.MSG.LAYOUT_CHANGED, RT.ForgetLook) end
end

--- Draw `pairs` ({ key, action } each) after a divider: one double line each (option A: the key in the emphasis
--- color, the action muted, one size down), or option B's one line (`oneLine`), "Click Skills tab · ...".
local function hintLines(out, list, oneLine)
    if #list == 0 or not look().hints then return end   -- Show click hints off: the divider goes with them
    out[#out + 1] = { divider = true }
    if oneLine then
        local words = {}
        for i, h in ipairs(list) do words[i] = h[1] .. " " .. h[2] end
        local l = line(out, table.concat(words, DOT), nil, "muted")
        l.size, l.hints = RT.SIZES.small, list
        return
    end
    for _, h in ipairs(list) do line(out, h[1], h[2], "emphasis", "muted").size = RT.SIZES.small end
end

local function hint(out, kind, e, openFrom, oneLine)
    if openFrom == "none" then return end   -- a row nothing opens from (the LDB tooltip's, SMW-07)
    local target = NS.Interact.Target({ kind = kind, entry = e })
    local list = {}
    if ACTION[target] then list[#list + 1] = { openFrom == "icon" and L["Arrow"] or L["Click"], ACTION[target] } end
    if not NO_LINK[target] then list[#list + 1] = { L["Shift-click"], L["link in chat"] } end
    list[#list + 1] = { L["Right-click"], L["menu"] }
    hintLines(out, list, oneLine)
end

-- A tree family's row (SMW-08..10, R8-CL2): a header folds on a click; a leaf links on a shift-click and opens the
-- row menu on a right-click.
local function treeHint(out, e, openFrom)
    if openFrom == "none" then return end
    if e.header then return hintLines(out, { { L["Click"], L["collapse or expand"] } }) end
    hintLines(out, { { L["Shift-click"], L["link in chat"] }, { L["Right-click"], L["menu"] } })
end

-- The helpers that read the player's own world (the zone's fishing need): never for another character.
local LIVE_HELPERS = { fishing = true }

local function skillLines(e, openFrom, alt)
    local out, notes = {}, {}
    if e.learned == false then
        line(out, e.name, nil, "title").size = RT.SIZES.title
        line(out, KIND_WORD[e.category] or L["Other skill"], nil, "muted").size = RT.SIZES.small
        line(out, NS.Rows.UnlearnedText(e), nil, "muted")
        hint(out, "skill", e, openFrom, true)
        return out
    end
    header(out, e)
    if not alt then bonusLines(out, e) end
    out[#out + 1] = { divider = true }
    if not alt then sessionLines(out, e) end
    rankLines(out, e, alt)
    specLines(out, e, alt)
    if e.category == "weapon" or e.key == "defense" then weaponLines(out, e, alt) end
    meaningLines(out, notes, e, "skill", alt, true)
    if HELPERS[e.key] and helpersOn() and not (alt and LIVE_HELPERS[e.key]) then HELPERS[e.key](out, e) end
    footer(out, notes, true)
    hint(out, "skill", e, openFrom, true)
    out.styleB = true   -- option B: its section headings on a band (R8-CL2)
    return out
end

-- ---------------------------------------------------------------------------------------------
-- Stat lines
-- ---------------------------------------------------------------------------------------------

-- What a stat's full bar stands for (its catalog `ref`, defaults/Stats_Forever.lua; StatData resolves it into
-- e.ref): a plain number, the group's highest primary stat, the top threshold, the skill cap or the resist cap.
local SCALE = {
    number = L["Bar scale: %s is full"],
    maxInGroup = L["Bar scale: %s is full, your highest primary stat"],
    cap = L["Bar scale: %s is full, the top threshold"],
    skillCap = L["Bar scale: %s is full, the skill cap at your level"],
    resistCap = L["Bar scale: %s is full, the resist cap at your level"],
}

local function refSpecOf(key)
    for _, def in ipairs(NS.STAT_DEFS or {}) do if def.key == key then return def.ref end end
    return nil
end

--- The bar-scale line under a stat's name (CL-TIP), or nil with no reference (an alt's snapshot row has none).
function RT.ScaleText(e, pct)
    local ref = tonumber(e.ref)
    if not ref or ref <= 0 then return nil end
    local spec = refSpecOf(e.key)
    local value = (ref == math.floor(ref) and ("%d"):format(ref) or ("%.1f"):format(ref)) .. (pct or "")
    return (SCALE[type(spec) == "string" and spec or "number"] or SCALE.number):format(value)
end

local function statLines(e, openFrom, alt)
    local out, notes = {}, {}
    local pct = tostring(e.display or ""):find("%%") and "%" or ""
    line(out, e.label, e.display, "title", "value").size = RT.SIZES.title
    local scale = RT.ScaleText(e, pct)
    if scale then line(out, scale, nil, "muted").size = RT.SIZES.small end
    out[#out + 1] = { bar = true }
    -- The threshold lines follow Bars > Main window > Marks > Thresholds in the row tooltip, as its bar does (R6-4).
    for _, m in ipairs(Bar.ShowMarkers("tooltip", "rowTooltip") and e.markers or {}) do
        line(out, ("\194\183 %s%s %s"):format(tostring(m.value or ""), pct, m.label or ""), nil, "muted")
    end
    meaningLines(out, notes, e, "stat", alt)
    footer(out, notes)
    hint(out, "stat", e, openFrom)
    return out
end

--- The tooltip's lines for a skill or stat entry; `openFrom` ("row", the default, or "icon": the
--- row's Open a row from, NS.Rows.OpenFrom) words the click hint; `alt` another character's (header): its
--- explanation is at that character's level, with no reading of the player's own client.
function RT.Lines(e, kind, openFrom, alt)
    local tree = NS.Tree.Kind(kind)   -- a tree family's row (SMW-08..10): its kind's own lines, then its hints
    if tree then
        local out = tree.lines(e, alt)
        treeHint(out, e, openFrom)
        return out
    end
    if kind == "stat" then return statLines(e, openFrom, alt) end
    return skillLines(e, openFrom, alt)
end

-- ---------------------------------------------------------------------------------------------
-- Drawing on GameTooltip
-- ---------------------------------------------------------------------------------------------

-- A line's tone and its token. Lines on the stock GameTooltip read the gtip family, drawn for its
-- dark backing (the owner's U-7, skinning-§7); the good, warn and bad tones are meaning colors and
-- keep their semantic tokens, and a group's sub-heading is the info color (R8-CL2). The tones the line
-- roles name are read off the library's role table (LibKa0s#142): a row's label and value, a heading, a group,
-- an indented row, a rate's muted label, a note and a hint's key.
local function role(name, side, fallback)
    local r = ROLES and ROLES[name]
    return r and r[side] or fallback
end
local TONES = {
    body = role("row", "token", "gtip.body"), value = role("row", "value", "gtip.value"),
    muted = role("rate", "token", "gtip.muted"), subtle = role("subrow", "token", "gtip.subtle"),
    title = role("heading", "token", "gtip.title"), heading = role("heading", "token", "gtip.title"),
    accent = "gtip.title", info = role("group", "token", "sem.info"),
    footer = role("note", "token", "gtip.footer"), emphasis = role("hint-key", "token", "gtip.emphasis"),
    -- R9-CL1: the meaning colors on the heat scale (the same colors as the semantic tokens' Ka0s Default), the
    -- label tints and the five heat steps, all CL tokens a skin can restate (core/SkinSetup.lua).
    good = "cl.heat1", warn = "cl.heat4", bad = "cl.heat5",
    you = "cl.labelYou", youSub = "cl.labelYouSub", them = "cl.labelThem", themSub = "cl.labelThemSub",
    heat1 = "cl.heat1", heat2 = "cl.heat2", heat3 = "cl.heat3", heat4 = "cl.heat4", heat5 = "cl.heat5",
}
RT.TONES = TONES

-- The rules' and the bands' tokens (R8-CL2): a divider is a hairline in the tooltip's line color, option B's
-- section heading sits on the block header's band. Drawn by the library's block:Rule and block:Band (LibKa0s#142),
-- several per tooltip, with these constant opts (8 in for a rule, the library's 4 for a band, as before).
RT.RULE_TOKEN, RT.BAND_TOKEN = "gtip.line", "cl.headerBg"
RT.RULE_INSET = 8      -- a rule's inset from each edge of the tooltip (as LibKa0s-TooltipBlock's separator)
local RULE_OPTS = { token = RT.RULE_TOKEN, inset = RT.RULE_INSET }
local BAND_OPTS = { token = RT.BAND_TOKEN }
RT.COL_W = 72          -- option B's table: the same-level column's right edge, at least this far in from the boss column's
RT.COL_GAP = 12        -- the least gap between a table row's label and its columns, and between the two columns (R8B-CL1)
RT.TABLE_WIDTH = 360   -- the least width a tooltip with option B's table opens at
RT.EDGES = 20          -- the tooltip's own inset on its two sides (10 px each)
RT.SPACER_H = 4        -- a spacer line's height (R9-CL2): with its own 2 px line gap, 6 px more than two lines' gap

local function toneColor(tone)
    if tone == "temp" then return Bar.PlayerColor("bonusTemp", "cl.bonusTemp", "rowTooltip") end
    if tone == "perm" then return Bar.PlayerColor("bonusPerm", "cl.bonusPerm", "rowTooltip") end
    return NS.SkinColor(TONES[tone] or "gtip.body") or NS.SkinColor("cl.barText")
end

--- `text` in `tone`'s color as an inline escape: the line's own color comes back after it.
local function colored(tone, text)
    local c = toneColor(tone)
    return ("|cff%02x%02x%02x%s|r"):format(c[1] * 255, c[2] * 255, c[3] * 255, text)
end

--- A value as drawn (R8-CL2): an estimate's "~" and a trailing qualifier muted.
local function valueText(l, v)
    if type(v) ~= "string" then return v end
    local tail = l.tail
    if tail and #v > #tail and v:sub(-#tail) == tail then v = v:sub(1, #v - #tail) .. colored("muted", tail) end
    if l.est and v:sub(1, 1) == "~" then v = colored("muted", "~") .. v:sub(2) end
    return v
end

--- A table row's column `i`'s tone (R9-CL1): its own (`colTones`), else the row's one `colTone`.
local function colTone(l, i)
    return l.colTones and l.colTones[i] or l.colTone
end
RT.ColTone = colTone

--- Option B's one-line hints: each key in the emphasis color, its action and the dots in the line's own (muted).
local function hintText(l)
    local words = {}
    for i, h in ipairs(l.hints) do words[i] = colored("emphasis", h[1]) .. " " .. h[2] end
    return table.concat(words, DOT)
end

local tipBar

function RT.Bar() return tipBar end

-- The lines given a height of their own (the bar's, sized to Bars > Main window tooltip row height; R9-CL2's spacers,
-- RT.SPACER_H); back to auto height (0) with the bar, since GameTooltip keeps a font string's height for whoever
-- fills the line next.
local sizedLines = {}

-- The tooltip's own settings (Bars > Main window tooltip > Size, owner feedback round 4).
local function tipSettings()
    local t = NS.db and NS.db.profile.tooltips
    return t and t.row or NS.defaults.profile.tooltips.row
end

--- The one tooltip bar, on GameTooltip, down with its sized line. It goes with the tooltip's CONTENT,
--- not only with the tooltip: SetOwner on a shown GameTooltip clears it (OnTooltipCleared) without
--- hiding it, and a bar hidden by OnHide alone stayed on screen over whatever the tooltip showed next,
--- the broker feed's rows among them (feedback round 2, FB-9). NS.Chrome.MarkTip runs it on either.
-- The table columns hung on GameTooltip's lines (R8-CL2), the host's own font strings, reused: hung through
-- LibKa0s-TooltipBlock's Hang, so the tooltip's clear marks them stale and the library's sweep hides them; hideBar
-- hides them at once too, and takes the block's rules and bands (LibKa0s#142) down at once as well.
local decor = { col = { used = 0 } }
RT.__decor = decor

local function hideDecor()
    for _, pool in pairs(decor) do
        for i = 1, #pool do pool[i]:Hide() end
        pool.used = 0
    end
    local b = NS.Chrome.TipBlock()
    if b and type(b.DropRules) == "function" then
        b:DropRules(GameTooltip)
        b:DropBands(GameTooltip)
    end
end

local function hideBar()
    if tipBar then tipBar:Hide() end
    for i = #sizedLines, 1, -1 do
        sizedLines[i]:SetHeight(0)
        sizedLines[i] = nil
    end
    hideDecor()
end

local function ensureBar()
    if tipBar then return tipBar end
    tipBar = NS.Widgets.Bar(GameTooltip, Bar.Opts("tooltip", "rowTooltip"))
    return tipBar
end

-- `plainCols`: no block to hang the same-level column on, so both columns go on the right side.
local function addLine(l, plainCols)
    local c, r = toneColor(l.tone), toneColor(l.cols and colTone(l, 2) or l.rightTone)
    local right = l.right
    if l.cols then
        right = valueText(l, l.cols[2])
        if plainCols then right = colored(colTone(l, 1), valueText(l, l.cols[1])) .. "    " .. right end
    else
        right = valueText(l, right)
    end
    local left = l.hints and hintText(l) or l.left
    -- R8B-CL1: the client draws a line whose left text is empty at no height, so its right text (the table's
    -- header row, "Lv 51 / Lv 54 boss") sat over the next line; a space keeps the line's own height.
    if left == nil or left == "" then left = " " end
    if right then
        GameTooltip:AddDoubleLine(left, right, c[1], c[2], c[3], r[1], r[2], r[3])
    else
        GameTooltip:AddLine(left, c[1], c[2], c[3], true)
    end
end

local function plainNumber(v)
    if (type(issecretvalue) == "function" and issecretvalue(v)) or type(v) ~= "number" or v ~= v then return nil end
    return v
end

--- The next region of `pool`, made on first need by `make()`; nil when the tooltip makes no region of its own (a
--- plain stand-in answering itself).
local function take(pool, make)
    local r = pool[pool.used + 1]
    if not r then
        r = make()
        if type(r) ~= "table" or r == GameTooltip then return nil end
        pool[pool.used + 1] = r
    end
    pool.used = pool.used + 1
    return r
end

local function measured(fs)
    return fs and fs.GetStringWidth and plainNumber(fs:GetStringWidth()) or 0
end

--- Option B's table (R8B-CL1), before the tooltip shows: each row's same-level value set on a font string of its own
--- (m.fs), in the row's right font, and where it goes measured from the drawn strings: its right edge `x` in from
--- the boss column's right edge (RT.COL_W, or the widest boss value and a gap when that is wider), and the least
--- width the widest label, both columns, the gaps and the tooltip's edges take. Answers x and that width (0, none).
local function prepareCols(marks)
    local TB = LibStub and LibStub("LibKa0s-TooltipBlock-1.0", true)
    local tip, boss, label, same = GameTooltip, 0, 0, 0
    for _, m in ipairs(marks) do
        if m.col then
            local fs = take(decor.col, function() return tip:CreateFontString(nil, "ARTWORK") end)
            if not fs then return RT.COL_W, 0 end
            m.fs = fs
            local right = TB and TB.RightLine(tip, m.n)
            if right and right.GetFontObject and right:GetFontObject() then fs:SetFontObject(right:GetFontObject()) end
            fs:SetJustifyH("RIGHT")
            fs:SetText(valueText(m.col, m.col.cols[1]))
            local c = toneColor(colTone(m.col, 1))
            fs:SetTextColor(c[1], c[2], c[3])
            boss = math.max(boss, measured(right))
            label = math.max(label, measured(TB and TB.LeftLine(tip, m.n)))
            same = math.max(same, measured(fs))
        end
    end
    local x = math.max(RT.COL_W, boss + RT.COL_GAP)
    if boss == 0 and label == 0 and same == 0 then return x, 0 end
    return x, label + RT.COL_GAP + same + x + RT.EDGES
end

--- Hang the decorations `marks` asks for ({ n, rule | band | col = line }) on the shown tooltip, `width` wide at
--- least: a divider's hairline, option B's heading band, the table's same-level column (prepared by prepareCols,
--- its right edge `colX` in from the boss column's). Without the block, none.
-- decorate's marks: a rule and a band are the block's own (LibKa0s#142), a column is hung. hangCol answers false
-- when it ran out of font strings (decorate then stops).
local function hangCol(b, tip, m, colX)
    if not b:Hang(tip, m.n, m.fs, { point = "RIGHT", side = "right", x = -(colX or RT.COL_W) }) then m.fs:Hide() end
    return true
end

local function decorate(marks, colX)
    local b = NS.Chrome.TipBlock()
    if not (b and #marks > 0) then return end
    local tip = GameTooltip
    local roles = type(b.Rule) == "function"
    for _, m in ipairs(marks) do
        if m.rule then
            if roles then b:Rule(tip, m.n, RULE_OPTS) end
        elseif m.band then
            if roles then b:Band(tip, m.n, BAND_OPTS) end
        elseif m.col and m.fs and not hangCol(b, tip, m, colX) then
            return
        end
    end
end

--- Line `n`'s left font string at `h` high, put back to auto height with the bar (hideBar).
local function sizeLine(n, h)
    local fs = _G["GameTooltipTextLeft" .. n]
    if not (fs and fs.SetHeight) then return end
    fs:SetHeight(h)
    sizedLines[#sizedLines + 1] = fs
end

local function sizeBarLine(n) sizeLine(n, Bar.TooltipRowHeight("tooltip")) end

local function placeBar(entry, kind, n)
    local b = ensureBar()
    b:ApplyStyle(Bar.Resolve("tooltip", "rowTooltip"))   -- each show, so a skin switch since the last one lands
    local anchor = _G["GameTooltipTextLeft" .. n]
    b:ClearAllPoints()
    if anchor then
        local w = tonumber(tipSettings().barWidth) or 200   -- Bar width (px)
        b:SetPoint("LEFT", anchor, "LEFT", 0, 0)
        b:SetWidth(w)
        b.knownWidth = w   -- the width Layout uses when the tooltip answers its own as secret
    end
    local tree = NS.Tree.Kind(kind)
    local v = tree and tree.values(entry, "rowTooltip")
    if not v then
        local stat = kind == "stat"
        v = stat and NS.Rows.StatValues(entry) or (NS.Rows.SkillValues(entry))
        v.color = NS.Rows.FillColor(entry, stat, "rowTooltip")   -- the row's own fill: Color mode, the palette, Bar color
    end
    b:SetValues(v)
    b:Show()
end

-- Line `l` of a row tooltip, the `n`th, added to GameTooltip; `acc` collects the bar's line, the marks
-- decorate hangs, the spacers and whether a table shows (`plainCols`: no block, so no column marks).
local function addEntryLine(acc, l, n, plainCols, styleB)
    acc.steps[n] = l.size or 0
    if l.bar then
        GameTooltip:AddLine(" ")
        acc.barAt = n
    elseif l.divider then
        GameTooltip:AddLine(" ")
        acc.marks[#acc.marks + 1] = { n = n, rule = true }
    elseif l.spacer then   -- R9-CL2: a gap with no rule
        GameTooltip:AddLine(" ")
        acc.spacers[#acc.spacers + 1] = n
    else
        addLine(l, plainCols)
        if l.section and styleB then acc.marks[#acc.marks + 1] = { n = n, band = true } end
        if l.cols then
            acc.hasCols = true
            if not plainCols then acc.marks[#acc.marks + 1] = { n = n, col = l } end
        end
    end
end

-- Every line of `lines` added: { barAt, steps, marks, hasCols, spacers }.
local function addLines(lines, plainCols)
    local acc = { steps = {}, marks = {}, hasCols = false, spacers = {} }
    for n, l in ipairs(lines) do addEntryLine(acc, l, n, plainCols, lines.styleB) end
    return acc
end

-- The least width (CL-TIP): RT.MIN_WIDTH, or the bar's room when that is wider, so every row tooltip wraps
-- alike; option B's table its own (R8-CL2), and its measured columns (`colW`, R8B-CL1).
local function leastWidth(t, barAt, hasCols, colW)
    return math.max(RT.MIN_WIDTH, barAt and (tonumber(t.barWidth) or 200) + 20 or 0,
        hasCols and RT.TABLE_WIDTH or 0, colW)
end

--- Show `row`'s tooltip. A row is a BODY element (standalone-windows, *Tooltip placement*;
--- LibKa0s#92, AD-92-SM): owned at ANCHOR_NONE, filled, shown, then placed beside its window group
--- (NS.Chrome.PlaceBeside, the group GroupOf: the main window, the detached or merged HUD, the
--- broker panel), right when it fits and otherwise left, level with the row. It was owned at
--- ANCHOR_RIGHT, the corner offset the rule retires. The bar is laid after the placement.
function RT.Show(row)
    if not row then return end
    return RT.ShowEntry(row, row.entry, row.kind, { openFrom = NS.Rows.OpenFrom(row) })
end

--- Show `entry`'s tooltip (its `kind`'s lines and bar) owned by `owner`, as RT.Show does for a row. `opts`:
--- { openFrom (the hint's wording; "none" for none), alt (RT.Lines), group (the window PlaceBeside sets it
--- beside; nil, the owner's own group) }. The Journal's Alts cells call it with their character (R6-SM-04).
function RT.ShowEntry(owner, entry, kind, opts)
    if not (GameTooltip and owner and entry) or not look().show then return end
    opts = opts or {}
    hideBar()   -- shown again below only when this row's lines ask for it
    GameTooltip:SetOwner(owner, "ANCHOR_NONE")
    local lines = RT.Lines(entry, kind, opts.openFrom, opts.alt)
    local plainCols = NS.Chrome.TipBlock() == nil
    local acc = addLines(lines, plainCols)
    local barAt, steps, marks, hasCols, spacers = acc.barAt, acc.steps, acc.marks, acc.hasCols, acc.spacers
    if barAt then sizeBarLine(barAt) end
    for _, at in ipairs(spacers) do sizeLine(at, RT.SPACER_H) end
    -- Its Font size on this tooltip's lines, and room for its Bar width (px). GameTooltip is
    -- shared: its lines' fonts and its least width go back for the next owner, and the bar goes down,
    -- when it clears or hides (LibKa0s-TooltipBlock's block, through NS.Chrome).
    local t = tipSettings()
    NS.Chrome.MarkTip(GameTooltip, hideBar)
    NS.Chrome.TooltipFontSize(GameTooltip, t.fontSize, "row", steps)
    -- The least width (CL-TIP): RT.MIN_WIDTH, or the bar's room when that is wider, so every row tooltip wraps alike;
    -- option B's table its own (R8-CL2).
    -- R8B-CL1: the table's columns measured in their fonts, so the tooltip opens wide enough for its widest row.
    local colX, colW = RT.COL_W, 0
    if hasCols and not plainCols then colX, colW = prepareCols(marks) end
    local minW = leastWidth(t, barAt, hasCols, colW)
    NS.Chrome.TipWidth(GameTooltip, minW)
    GameTooltip:Show()
    NS.Chrome.PlaceBeside(GameTooltip, owner, opts.group)
    if barAt then placeBar(entry, kind, barAt) end
    decorate(marks, colX)
end

function RT.Hide(row)
    if GameTooltip and GameTooltip:IsOwned(row) then GameTooltip:Hide() end
end
