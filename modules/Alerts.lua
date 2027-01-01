local addonName, NS = ...
-- modules/Alerts.lua — the rank-cap, weapon-gap and skill-up alerts (design §5.2, plan Task 4.2) on
-- LibKa0s-Toast-1.0: a profession at its rank's cap with a next rank to train toasts once per cap
-- and says the trainer in chat; a weapon skill `alerts.weaponGap` or more below its cap toasts once
-- per skill per session, on SKILL_UP or a level-up. Each alert has its switch; `alerts.sound` plays
-- the toast's sound. A left-click on a cap toast sets a waypoint to the trainer (NS.Waypoints, T3.3)
-- or, without it, prints the directions.
--
-- Test mode's toasts (round 5) and every toast drawn while a simulation runs lead their title line with
-- the mode's tag, TEST or SIM, never a strip (preview-mode, the toast and call-out bullet, standard
-- v2.129.0; LibKa0s v1.130.0's Toast note): the stack's head changes as toasts come and go. With
-- alerts.currencyCap on, test mode adds the sample's capped currency (TS-21), the stack sized to hold them all.
--
-- Owner feedback round 4 (the mockup "Character Ledger alert toasts"): a skill-up toast on every point
-- (alerts.skillUp, alerts.skillUpScope), green, short-lived (alerts.skillUpSeconds), its own sound
-- switch; skill-ups within A.FOLD_SECONDS of the last share one toast.
--
-- Owner feedback round 6 (R6-1): every kind wears the cap toast's look, the skin's toast shell, its
-- body text and the cap toast's icon size, with no tint or edge of its own. The weapon-gap and
-- skill-up toasts keep a small uppercase label and their numbers in the kind's semantic color
-- (A.KIND_TOKEN), the delta in brackets: "Daggers 74 / 110 (-36)", "Bows 81 / 110 (+1)".
--
-- Reads the model through NS.SkillData:Get / the SKILLS_UPDATED payload and the next rank through
-- NS.Trainers:NextRank, both at call time. The toast frames are plain (never protected), so they
-- show in combat; the mockup is Detached.dc.html's two toasts.

NS.Alerts = {}
local A = NS.Alerts
local L = NS.L

local Toast = LibStub and LibStub("LibKa0s-Toast-1.0", true)

A.WIDTH = 420
A.PAD_X, A.PAD_Y = 14, 12
A.ICON = 36   -- every kind's icon (round 6: the cap toast's size)
A.GAP = 12
A.CLOSE_CLEAR = 26   -- the toast's close mark: 18 px, 4 px in, plus a margin
A.STACK = 3          -- test mode shows a cap, a weapon-gap and a skill-up toast together (round 5)
A.DEFAULT_GAP = 25
A.UNTRAINED = 5   -- a weapon at this many points or fewer was never really used (alerts.weaponMode)

A.FOLD_SECONDS = 5      -- skill-ups this close together share one toast
-- The semantic color each kind's label and numbers take (the skin's tokens): skill up green,
-- weapon gap red. The toast itself is the skin's shell, as the cap toast's (round 6).
A.KIND_TOKEN = { skillup = "sem.good", weapon = "sem.bad", currency = "sem.warn" }

local shownCap, shownGap, lastMax = {}, {}, {}
local shownCurrency = {}   -- the currencies whose cap alert showed this session (SMW-09)
local recentUps, lastUpAt = {}, nil   -- the skill-ups the open skill-up toast folds

--- Forget what this session alerted (the suites; a session otherwise never resets).
function A.Reset()
    shownCap, shownGap, lastMax = {}, {}, {}
    shownCurrency = {}
    recentUps, lastUpAt = {}, nil
end

local function copy(t)
    local out = {}
    for k, v in pairs(t) do out[k] = v end
    return out
end

--- What this session has alerted, as a copy (the simulator takes it at start).
function A.State()
    return { cap = copy(shownCap), gap = copy(shownGap), max = copy(lastMax), currency = copy(shownCurrency) }
end

--- Put a State() back (the simulator's stop): a simulated alert never silences a real one.
function A.RestoreState(s)
    if type(s) ~= "table" then return end
    shownCap, shownGap, lastMax = copy(s.cap or {}), copy(s.gap or {}), copy(s.max or {})
    shownCurrency = copy(s.currency or {})   -- a simulated currency at its cap never silences a real one (SMW-11)
end

local function setting(key) return NS.GetSetting and NS.GetSetting("alerts." .. key) end

-- ---------------------------------------------------------------------------------------------
-- What the alerts say
-- ---------------------------------------------------------------------------------------------

--- The rank whose cap the skill sits at ("Journeyman" at 150), or nil.
local function rankNameAt(key, max)
    local ladder = NS.RankLadderFor_Forever and NS.RankLadderFor_Forever[key]
    for _, step in ipairs(ladder and NS.Ranks_Forever and NS.Ranks_Forever[ladder] or {}) do
        if step.cap == max then return step.rankName end
    end
    return nil
end

--- "Name, City (x, y)", or "Name, Subzone, City" where the table has no coordinates.
function A.Directions(trainer)
    if not trainer then return L["no trainer known"] end
    if trainer.x and trainer.y then
        return ("%s, %s (%g, %g)"):format(trainer.name, trainer.city or "", trainer.x, trainer.y)
    end
    if trainer.subzone then return ("%s, %s, %s"):format(trainer.name, trainer.subzone, trainer.city or "") end
    return ("%s, %s"):format(trainer.name, trainer.city or "")
end

local function capPayload(e, nextRank)
    local rankName = rankNameAt(e.key, e.max)
    local title = ("%s %d / %d"):format(e.name, e.rank, e.max)
    if rankName then title = L["%s · %s cap"]:format(title, rankName) end
    local trainer = nextRank.trainers and nextRank.trainers[1]
    return {
        kind = "cap", key = e.key, name = e.name, title = title, trainer = trainer,
        detail = L["Train %s (Lv %d): %s"]:format(nextRank.rankName, nextRank.minLevel, A.Directions(trainer)),
    }
end

local function gapPayload(e, cap, gap)
    return {
        kind = "weapon", key = e.key, name = e.name, gap = gap,
        label = L["Weapon skill gap"],
        title = ("%s %d / %d"):format(e.name, e.rank, cap), delta = ("-%d"):format(gap),
        detail = L["Glancing blows and misses are more likely."],
    }
end

local function log() return NS.Preview and NS.Preview.Log() or NS.SessionLog end

--- The skill-up line under the title: this session's points, the points to cap and the ETA, each
--- when known ("3 this session · 49 to cap · ~2 h at this pace").
local function upDetail(e)
    local parts, SL = {}, log()
    local n = SL and SL.GainsFor and SL:GainsFor(e.key)
    if type(n) == "number" and n > 0 then parts[#parts + 1] = L["%d this session"]:format(n) end
    local left = (e.max or 0) - (e.rank or 0)
    if left > 0 then parts[#parts + 1] = L["%d to cap"]:format(left) end
    local eta = left > 0 and SL and SL.ETA and SL:ETA(e.key)
    if eta and eta > 0 and NS.RowTooltip then
        parts[#parts + 1] = L["%s at this pace"]:format(NS.RowTooltip.FormatETA(eta))
    end
    return table.concat(parts, " \194\183 ")
end

--- The skill-up toast over `ups` (oldest first, the newest titles it): one skill, or "Skill up · 3
--- skills" with the others named under it.
function A.SkillUpPayload(ups)
    local e = ups[#ups]
    local p = { kind = "skillup", key = e.key, name = e.name,
                title = ("%s %d / %d"):format(e.name, e.rank or 0, e.max or 0), delta = "+1" }
    if #ups == 1 then
        p.label, p.detail = L["Skill up"], upDetail(e)
        return p
    end
    local others = {}
    for i = #ups - 1, 1, -1 do others[#others + 1] = ("%s %d"):format(ups[i].name, ups[i].rank or 0) end
    p.label = L["Skill up \194\183 %d skills"]:format(#ups)
    p.detail = L["Also %s"]:format(table.concat(others, ", "))
    return p
end

-- ---------------------------------------------------------------------------------------------
-- The two checks
-- ---------------------------------------------------------------------------------------------

local function show(payload, key)
    NS.Debug("Alerts", "%s", key)
    A.toast:Show(payload, { key = key })
end

-- What `kind`'s line calls entry `e`: a cap's numbers tell one rank from the next.
local LABEL = {
    cap      = function(e) return ("%s %d/%d"):format(e.key, e.rank, e.max) end,
    currency = function(e) return e.name end,
}

-- No `kind` alert for `e`, and why: one debug line per entry and reason a session (a simulation's apart), so the
-- log can answer "no alert came". `why` is a format its arguments fill. Answers false.
local function held(kind, e, why, ...)
    if not NS.State.debug then return false end
    local label = LABEL[kind] and LABEL[kind](e) or e.key
    local sim = NS.IsSimRunning and NS.IsSimRunning() and " (simulation)" or ""
    NS.DebugOnce(table.concat({ "alert", kind, label, why, sim }, ":"), "Alerts",
        "no " .. kind .. " alert for %s: " .. why .. sim, label, ...)
    return false
end

--- A skill at its cap with a next rank to train: toast and (alerts.capChat) chat, once per skill and cap.
function A.CheckCap(e)
    if not (e and e.learned and e.max and e.max > 0 and e.rank >= e.max) then return false end
    if setting("cap") == false then return held("cap", e, "turned off") end
    local key = ("cap:%s:%d"):format(e.key, e.max)
    if shownCap[key] then return held("cap", e, "shown already this session") end
    local nextRank = NS.Trainers and NS.Trainers:NextRank(e.key, e.rank, e.max)
    if not nextRank then return held("cap", e, "nothing left to train") end
    shownCap[key] = true
    local p = capPayload(e, nextRank)
    show(p, key)
    if setting("capChat") ~= false then NS.Print(L["%s. %s"]:format(p.title, p.detail)) end
    return true
end

--- Whether weapon `e` is one the gap alert reads: not muted, and as alerts.weaponMode says
--- (owner feedback round 3: Unarmed at 4 / 120 toasted on every level-up). Not watched, the reason comes second.
function A.WeaponWatched(e)
    local muted = setting("weaponMuted")
    if type(muted) == "table" and muted[e.key] then return false, "muted" end
    local mode = setting("weaponMode") or "untrained"
    if mode == "equipped" and NS.SkillHelpers.EquippedWeaponSkills()[e.key] ~= true then return false, "not equipped" end
    if mode == "untrained" and (e.rank or 0) <= A.UNTRAINED then return false, "too few points in it to count" end
    return true
end

--- A weapon skill `alerts.weaponGap` or more below its cap: toast, once per skill per session.
function A.CheckGap(e)
    if not (e and e.learned and e.kind == "weapon") then return false end
    if shownGap[e.key] then return held("weapon", e, "shown already this session") end
    if setting("weapon") == false then return held("weapon", e, "turned off") end
    local watched, why = A.WeaponWatched(e)
    if not watched then return held("weapon", e, why) end
    local cap = math.max(e.max or 0, NS.SkillHelpers.WeaponCap(NS.Compat.PlayerLevel()))
    local gap = cap - (e.rank or 0)
    local from = tonumber(setting("weaponGap")) or A.DEFAULT_GAP
    if gap < from then return held("weapon", e, "%d below its cap, alert starts at %d", gap, from) end
    shownGap[e.key] = true
    show(gapPayload(e, cap, gap), "weapon:" .. e.key)
    return true
end

--- Whether the skill-up alert reads entry `e` (alerts.skillUp, alerts.skillUpScope); if not, why comes second.
function A.SkillUpWatched(e)
    if setting("skillUp") == false then return false, "turned off" end
    local scope = setting("skillUpScope") or "all"
    local prof = e.category == "primary" or e.category == "secondary"
    if (scope == "professions" and not prof) or (scope == "combat" and prof) then return false, "outside its scope" end
    return true
end

local function now() return type(GetTime) == "function" and GetTime() or 0 end

--- A skill point on `e`: the skill-up toast, folded into the open one when the last skill-up was
--- under A.FOLD_SECONDS ago (the same skill's again replaces its own entry).
function A.CheckSkillUp(e)
    if not (e and e.learned ~= false) then return false end
    local watched, why = A.SkillUpWatched(e)
    if not watched then return held("skill-up", e, why) end
    local t = now()
    if not (lastUpAt and t - lastUpAt <= A.FOLD_SECONDS) then recentUps = {} end
    for i = #recentUps, 1, -1 do if recentUps[i].key == e.key then table.remove(recentUps, i) end end
    recentUps[#recentUps + 1] = { key = e.key, name = e.name, rank = e.rank, max = e.max,
                                  category = e.category }
    lastUpAt = t
    if A.toast.Remove then A.toast:Remove("skillup") end
    show(A.SkillUpPayload(recentUps), "skillup")
    return true
end

--- CURRENCY_CHANGED(key, old, new) (SMW-09, GitHub issue #7): a currency that reached its cap from below toasts,
--- once per currency per session, while alerts.currencyCap is on (off by default). Answers whether it toasted.
function A.CheckCurrencyCap(key, old, new)
    local e = NS.CurrencyData and NS.CurrencyData:Get(key)
    local max = e and tonumber(e.maxQuantity) or 0
    if not (e and e.hasBar and max > 0 and (tonumber(new) or 0) >= max and (tonumber(old) or 0) < max) then
        return false
    end
    if setting("currencyCap") ~= true then return held("currency", e, "turned off") end
    if shownCurrency[key] then return held("currency", e, "shown already this session") end
    shownCurrency[key] = true
    show(A.CurrencyCapPayload(key, e, new, max), "currency:" .. key)
    return true
end

--- The currency cap toast's payload for model entry `e` at `amount` of `max` (test mode's sample uses it too).
function A.CurrencyCapPayload(key, e, amount, max)
    return { kind = "currency", key = key, name = e.name, icon = e.icon, label = L["Currency at cap"],
             title = ("%s %d / %d"):format(e.name, amount, max), delta = "",
             detail = L["Spend some before you earn more: what you earn past the cap is lost."] }
end

--- SKILL_UP(key, old, new): the model already holds the new rank.
function A.OnSkillUp(key)
    local e = NS.SkillData and NS.SkillData:Get(key)
    if not e then return end
    if e.kind == "weapon" then A.CheckGap(e) else A.CheckCap(e) end
    A.CheckSkillUp(e)
end

--- SKILLS_UPDATED(model): a weapon whose cap rose (a level-up) is checked; the first model, at
--- login, only records the caps.
function A.OnSkillsUpdated(model)
    if not (model and model.byKey and model.order) then return end
    for _, key in ipairs(model.order.weapon or {}) do
        local e = model.byKey[key]
        if e and e.learned and e.kind == "weapon" then
            if lastMax[key] and e.max > lastMax[key] then A.CheckGap(e) end
            lastMax[key] = e.max
        end
    end
end

-- ---------------------------------------------------------------------------------------------
-- Test mode's toasts (owner feedback round 5, R5-1): one of each kind from the sample character,
-- sticky while test mode is on (and draggable, so the player can place them), taken down when it ends.
-- Built from the preview's model (NS.Preview.Skill), never the live one; nothing is recorded in the
-- session's alerted sets, so a real alert after test mode still shows.
-- ---------------------------------------------------------------------------------------------

A.TEST_CAP, A.TEST_WEAPON, A.TEST_SKILLUP = "leatherworking", "daggers", "bows"
A.TEST_KEYS = { "test:cap", "test:weapon", "test:skillup", "test:currency" }

local function testCap(P)
    local e = P.Skill(A.TEST_CAP)
    if not (e and e.max) then return nil end
    e = { key = e.key, name = e.name, rank = e.max, max = e.max }   -- the sample's craft, at its cap
    local nextRank = NS.Trainers and NS.Trainers:NextRank(e.key, e.rank, e.max)
    return nextRank and capPayload(e, nextRank) or nil
end

local function testGap(P)
    local e = P.Skill(A.TEST_WEAPON)
    if not e then return nil end
    local cap = math.max(e.max or 0, NS.SkillHelpers.WeaponCap(P.Character().level))
    return gapPayload(e, cap, cap - (e.rank or 0))
end

local function testUp(P)
    local e = P.Skill(A.TEST_SKILLUP)
    if not e then return nil end
    return A.SkillUpPayload({ { key = e.key, name = e.name, rank = e.rank, max = e.max, category = e.category } })
end

-- The sample's first currency at its cap, while the currency cap alert is on (off by default; TS-21).
local function testCurrency()
    if setting("currencyCap") ~= true then return nil end
    local _, _, models = NS.Blocks.Data()
    for _, e in ipairs(models and models.currencies and models.currencies.order or {}) do
        if e.hasBar and (e.quantity or 0) >= (e.maxQuantity or 0) then
            return A.CurrencyCapPayload(e.key, e, e.quantity, e.maxQuantity)
        end
    end
    return nil
end

--- Test mode's toasts: { { key, payload } ... }, cap, weapon gap, skill up and, with its alert on, currency cap:
--- those the sample draws.
function A.TestToasts()
    local P, out = NS.Preview, {}
    if not (P and P.IsOn()) then return out end
    local payloads = { testCap(P), testGap(P), testUp(P), testCurrency() }
    for i, key in ipairs(A.TEST_KEYS) do
        local p = payloads[i]
        if p then
            p.test = true   -- A.ModeTag: a test toast, whatever mode is on when it draws
            out[#out + 1] = { key = key, payload = p }
        end
    end
    return out
end

--- Show test mode's toasts, sticky (any of them already up is replaced); each carries the TEST tag in its
--- title line (A.ModeTag).
function A.ShowTestToasts()
    A.HideTestToasts()
    local toasts = A.TestToasts()
    A.testStack = math.max(A.STACK, #toasts)
    for _, t in ipairs(toasts) do A.toast:Show(t.payload, { key = t.key, sticky = true }) end
end

--- Take test mode's toasts down (and drop any still waiting).
function A.HideTestToasts()
    for _, key in ipairs(A.TEST_KEYS) do A.toast:Remove(key) end
    A.testStack = nil
end

--- A left-click on a toast: a cap toast sets a waypoint to its trainer, or prints the directions.
function A.OnToastClick(payload)
    if not (payload and payload.kind == "cap" and payload.trainer) then return end
    local W = NS.Waypoints
    if W and type(W.Set) == "function" then
        W:Set(payload.trainer)
        return
    end
    NS.Print(L["%s: %s"]:format(payload.name, A.Directions(payload.trainer)))
end

-- ---------------------------------------------------------------------------------------------
-- The toast (Detached.dc.html): an icon square, a title, a detail and a hint for the cap; the same
-- square, a small label, the title and one line for the others. Colors are the skin's roles and tokens.
-- ---------------------------------------------------------------------------------------------

local function colorCode(token)
    local r, g, b = NS.Skin.Color(token)
    if not r then return "", "" end
    return ("|cff%02x%02x%02x"):format(r * 255, g * 255, b * 255), "|r"
end

local function text(frame, role, size)
    local fs = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    NS.Skin.Text(fs, role)
    if size and fs.GetFont and fs.SetFont then
        local face, _, flags = fs:GetFont()
        if face then fs:SetFont(face, size, flags) end
    end
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    return fs
end

local function onMouseUp(frame, button)
    if button == "LeftButton" and not NS.IsTestMode() and frame.clPayload and frame.clPayload.kind == "cap" then
        A.OnToastClick(frame.clPayload)
    end
end

--- The mode's tag toast payload `p` carries in its own text, and its color token: TEST on test mode's own
--- toasts, SIM on one drawn while a simulation runs, nil on a real toast (even one shown while test mode is
--- on). preview-mode, the toast and call-out bullet: the tag, never a strip.
function A.ModeTag(p)
    if p.test then return L["TEST"], "sem.warn" end
    if NS.IsSimRunning and NS.IsSimRunning() then return L["SIM"], "sem.info" end
    return nil
end

--- `title` led by `p`'s mode tag in its color and " · ", or `title` as it is when `p` carries none.
local function withTag(p, title)
    local tag, token = A.ModeTag(p)
    if not tag then return title end
    local open, close = colorCode(token)
    return ("%s%s%s \194\183 %s"):format(open, tag, close, title or "")
end

--- "Daggers 74 / 110 (-36)": the name in the title's role, the numbers and the bracketed delta in
--- `token`'s color (the kind's semantic one).
function A.KindTitle(p, token)
    local open, close = colorCode(token)
    local delta = (p.delta and p.delta ~= "") and (" (%s)"):format(p.delta) or ""
    local name, nums = (p.title or ""):match("^(.-) (%d+ / %d+)$")
    if name then return ("%s %s%s%s%s"):format(name, open, nums, delta, close) end
    return ("%s%s%s%s"):format(p.title or "", open, delta, close)
end

local function rows(frame)
    if frame.clTitle then return end
    local icon = CreateFrame("Frame", nil, frame)
    NS.Skin.IconBorder(icon, { fromSkin = true })
    -- The skill's in-game icon (FB-14, the row's), inside the skin's icon border.
    icon.art = icon:CreateTexture(nil, "ARTWORK")
    icon.art:SetPoint("TOPLEFT", icon, "TOPLEFT", 1, -1)
    icon.art:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", -1, 1)
    frame.clIcon = icon
    frame.clLabel = text(frame, "body", 10)
    frame.clTitle = text(frame, "heading", 13)
    frame.clDetail = text(frame, "body")
    frame.clHint = text(frame, "accent", 11)
    frame.clHint:SetText(L["Click to set waypoint · right-click to dismiss"])
    -- The shell does nothing on a left-click; the builder's frame keeps it (Toast's contract). In
    -- test mode the left button drags, so the click is not read there.
    frame:HookScript("OnMouseUp", onMouseUp)
end

local function layout(frame, p)
    local cap = p.kind == "cap"
    local size, padY = A.ICON, A.PAD_Y
    local icon, title, detail = frame.clIcon, frame.clTitle, frame.clDetail
    icon:SetSize(size, size)
    icon:ClearAllPoints()
    icon:SetPoint("TOPLEFT", frame, "TOPLEFT", A.PAD_X, -padY)
    local textW = A.WIDTH - A.PAD_X - size - A.GAP - A.CLOSE_CLEAR
    for _, fs in ipairs({ title, detail, frame.clHint }) do
        fs:ClearAllPoints()
        fs:SetWidth(textW)
    end
    local label = frame.clLabel
    label:ClearAllPoints()
    label:SetWidth(textW)
    if cap then
        label:Hide()
        title:SetPoint("TOPLEFT", icon, "TOPRIGHT", A.GAP, 0)
    else
        label:Show()
        label:SetPoint("TOPLEFT", icon, "TOPRIGHT", A.GAP, 0)
        title:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -2)
    end
    detail:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -2)
    frame.clHint:SetPoint("TOPLEFT", detail, "BOTTOMLEFT", 0, -4)
    return size, padY
end

--- Toast's builder: draws `p` and answers the frame's size.
function A.Build(frame, p)
    if type(p) ~= "table" then return false end
    rows(frame)
    frame.clPayload = p
    -- A currency's own (SMW-09), else the skill's; game icon art, cropped through the library (skinning-§11).
    NS.SetIcon(frame.clIcon.art, p.icon or NS.Rows.Icon("skill", p.key))
    local size, padY = layout(frame, p)
    local cap = p.kind == "cap"
    A.lastKind = p.kind   -- the duration and sound getters run right after the build
    frame.clDetail:SetText(p.detail or "")
    frame.clDetail:Show()
    frame.clHint:SetShown(cap)
    if cap then
        frame.clTitle:SetText(withTag(p, p.title))
    else
        -- The label and the numbers in the kind's color: "Bows 81 / 130 (+1)", "Crossbows 97 / 130 (-33)".
        local token = A.KIND_TOKEN[p.kind]
        local open, close = colorCode(token)
        frame.clTitle:SetText(withTag(p, A.KindTitle(p, token)))
        frame.clLabel:SetText(open .. (p.label or ""):upper() .. close)
    end
    local h = frame.clTitle:GetStringHeight() or 0
    h = h + 2 + (frame.clDetail:GetStringHeight() or 0)
    if cap then h = h + 4 + (frame.clHint:GetStringHeight() or 0)
    else h = h + 2 + (frame.clLabel:GetStringHeight() or 0) end
    return A.WIDTH, math.max(size, h) + 2 * padY
end

-- The degradation stub (anti-pattern #47): the instance's surface, each member a no-op.
A.ToastStub = {
    Show = function() return false end, Dismiss = function() end, Remove = function() return 0 end,
    Clear = function() end, Hold = function() end, Release = function() end,
    Preview = function() end, Pause = function() end, Resume = function() end,
    Attach = function() end, Refresh = function() end, ResetPosition = function() end,
    -- Toast minor 6 (LibKa0s v1.142.0): the live instance's runtime opacity; nothing to fade here.
    SetAlpha = function() end,
    SetStack = function() return 1, "DOWN" end, Visible = function() return {} end,
    FrameFor = function() return nil end,
    Current = function() return nil end, Frame = function() return nil end,
    Stats = function() return { built = false, shown = false, waiting = 0, held = false,
        paused = false, sticky = false, keys = {}, visible = 0, visibleKeys = {},
        stack = 1, grow = "DOWN" } end,
}

local function alertsTable() return NS.db and NS.db.profile.alerts end

--- A new toast instance on this addon's descriptor (the stub without the library).
function A.NewToast()
    if not Toast then return A.ToastStub end
    return Toast:New({
        owner = addonName, name = "CharacterLedgerAlertToast", build = A.Build,
        -- Test mode's stack holds every test toast (a fourth with the currency cap alert on, TS-21).
        width = A.WIDTH, stack = function() return A.testStack or A.STACK end,
        -- Read right after each build (Toast's present): the kind just built picks its own sound
        -- switch and its life (a skill-up toast is short).
        sound = function()
            if A.lastKind == "skillup" then return setting("skillUpSound") == true end
            return setting("sound") == true
        end,
        duration = function() return setting(A.lastKind == "skillup" and "skillUpSeconds" or "toastSeconds") end,
        -- Re-read by A.Refresh too, so a toast already up takes a new scale (settings/Alerts.lua).
        scale = function() return setting("toastScale") end,
        channel = function() return setting("soundChannel") end,
        draggable = function() return NS.IsTestMode() end,
        -- Drag-only geometry (architecture-§5's named owner): only this file writes alerts.point.
        getPosition = function() local t = alertsTable() return t and t.point or nil end,
        setPosition = function(point) local t = alertsTable() if t then t.point = point or false end end,
        debug = function(_, fmt, ...) NS.Debug("Alerts", fmt, ...) end,
    })
end

A.toast = A.NewToast()

--- NS.StandDown: nothing stays on screen or waits.
function A.StandDown() A.toast:Clear() end

--- A profile switch or a new scale: the position and the scale are re-read, on every toast on screen.
function A.Refresh() A.toast:Refresh() end

-- A tracked bus target: the stand-down takes these down and the stand-up replays them.
A.events = NS.NewBusTarget()
if A.events then
    A.events:RegisterMessage(NS.MSG.SKILL_UP, function(_, key) A.OnSkillUp(key) end)
    A.events:RegisterMessage(NS.MSG.SKILLS_UPDATED, function(_, model) A.OnSkillsUpdated(model) end)
    A.events:RegisterMessage(NS.MSG.CURRENCY_CHANGED, function(_, key, old, new) A.CheckCurrencyCap(key, old, new) end)
end
