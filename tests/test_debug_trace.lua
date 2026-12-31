-- tests/test_debug_trace.lua — what the debug trace (`/cl debug on`) says of the addon's flows, and that it costs
-- nothing while logging is off (debug-logging-§4, §8, §9, §10): the rows DC-1 to DC-21 of
-- docs/debug-coverage/2026-12-31/. The kit's sentinels (tests/_kit/secrets.lua) stand in for hidden values.
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

-- ---------------------------------------------------------------------------------------------
-- Reading the trace
-- ---------------------------------------------------------------------------------------------

--- Run `fn` with logging on (the change gates re-armed); answers the lines written, without their clock.
local function trace(fn)
    local D, was = NS.DebugLog, NS.State.debug
    NS.State.debug = true
    D:Clear()
    local ok, err = pcall(fn)
    local out = {}
    for i, line in ipairs(D.buffer) do out[i] = tostring(line):gsub("^[^%[]*", "") end
    D:Clear()
    NS.State.debug = was
    if not ok then error(err, 0) end
    return out
end

--- The lines of `out` that carry `tag` ("Skills").
local function tagged(out, tag)
    local hits = {}
    for _, line in ipairs(out) do if line:find("[" .. tag .. "]", 1, true) then hits[#hits + 1] = line end end
    return hits
end

local function assertLine(out, want)
    for _, line in ipairs(out) do if line == want then return end end
    error("no line '" .. want .. "' in:\n" .. table.concat(out, "\n"), 2)
end

local function assertNoLine(out, part)
    for _, line in ipairs(out) do
        if line:find(part, 1, true) then error("an unwanted line: " .. line, 2) end
    end
end

--- Run `fn` with logging off; answers the texts built meanwhile by the addon's files named in `files`
--- (format, concat and tostring calls, by the file that made them) and asserts that no line was written.
local function builtOff(files, fn)
    local D, was = NS.DebugLog, NS.State.debug
    NS.State.debug = false
    local before, n = #D.buffer, 0
    local real = { format = string.format, concat = table.concat, tostring = tostring }
    local function count(f)
        return function(...)
            local src = debug.getinfo(2, "S").short_src
            for _, file in ipairs(files) do if src:find(file, 1, true) then n = n + 1 end end
            return f(...)
        end
    end
    local function install(f, c, t)   -- raw writes: the shared library tables, put back below
        rawset(string, "format", f); rawset(table, "concat", c); rawset(_G, "tostring", t)
    end
    install(count(real.format), count(real.concat), count(real.tostring))
    local ok, err = pcall(fn)
    install(real.format, real.concat, real.tostring)
    NS.State.debug = was
    if not ok then error(err, 0) end
    assertEqual(#D.buffer, before, "no line while logging is off")
    return n
end

--- Run `fn` with `fakes` standing in the client, and put everything back.
local function withFakes(fakes, fn)
    local saved = {}
    for k, v in pairs(fakes) do saved[k] = { M[k] }; M[k] = v end
    local ok, err = pcall(fn)
    for k in pairs(fakes) do M[k] = saved[k][1] end
    if not ok then error(err, 0) end
end

-- ---------------------------------------------------------------------------------------------
-- Skills (DC-2, DC-17)
-- ---------------------------------------------------------------------------------------------

--- `ranks` is { Mining = 60, ... } read at each scan; an empty table is an empty list.
local function withSkills(ranks, fn)
    local names = { "Mining", "Cooking", "Swords" }
    local function shown()
        local out = {}
        for _, n in ipairs(names) do if ranks[n] then out[#out + 1] = n end end
        return out
    end
    local log = NS.db.char.log
    NS.db.char.log = {}
    NS.SkillData:Reset()
    withFakes({
        InCombatLockdown = function() return false end,
        C_SkillInfo = {
            GetNumSkillLines = function() return #shown() end,
            GetSkillLineInfo = function(i)
                local n = shown()[i]
                return n and { name = n, isHeader = false, isCollapsed = false, rank = ranks[n], maxRank = 75,
                               modifier = 0, tempPoints = 0, skillID = 0, parentSkillLineID = 0 }
            end,
            ExpandSkillHeader = function() end, CollapseSkillHeader = function() end,
        },
    }, function()
        local ok, err = pcall(fn)
        NS.SkillData:Reset()
        NS.db.char.log = log
        if not ok then error(err, 0) end
    end)
end

test("trace: a skill-up names the skill, its ranks and whether the Journal has it, one line a scan (DC-2)", function()
    -- red under: a scan that writes its counts alone, one line per skill, or a line that says "in the Journal"
    -- without reading the log.
    local ranks = { Mining = 60, Cooking = 10 }
    withSkills(ranks, function()
        NS.SkillData:Scan()
        ranks.Mining = 61
        assertLine(trace(function() NS.SkillData:Scan() end), "[Skills] up: mining 60 -> 61 (in the Journal)")
        ranks.Mining, ranks.Cooking = 62, 12
        local two = tagged(trace(function() NS.SkillData:Scan() end), "Skills")
        assertLine(two, "[Skills] up: mining 61 -> 62 (in the Journal), cooking 10 -> 12 (in the Journal)")
        assertEqual(#two, 2, "one line for the rises, one for the scan")
        ranks.Mining = 63
        local store = NS.db.char
        NS.db.char = nil
        local ok, out = pcall(trace, function() NS.SkillData:Scan() end)
        NS.db.char = store
        assertTrue(ok, tostring(out))
        assertLine(out, "[Skills] up: mining 62 -> 63 (not stored)")
        assertNoLine(trace(function() NS.SkillData:Scan() end), "up:")
        ranks.Mining, ranks.Cooking = nil, nil
        assertLine(trace(function() NS.SkillData:Scan() end), "[Skills] the client's list is empty, nothing read")
    end)
end)

test("trace: a skill-up in a simulation says so (DC-2)", function()
    -- red under: a line that claims the player's Journal holds a simulated skill-up.
    local ranks = { Mining = 60 }
    withSkills(ranks, function()
        NS.SkillData:Scan()
        NS.SessionLog:Override({})
        ranks.Mining = 61
        local ok, out = pcall(trace, function() NS.SkillData:Scan() end)
        NS.SessionLog:Override(nil)
        assertTrue(ok, tostring(out))
        assertLine(out, "[Skills] up: mining 60 -> 61 (in the simulation's log)")
    end)
end)

test("trace: 100 scans that found the same write one line, and none is built while logging is off (DC-17)", function()
    -- red under: a scan that writes its counts each time, or names the rises before asking the gate.
    local ranks = { Mining = 60 }
    withSkills(ranks, function()
        NS.SkillData:Scan()
        local out = tagged(trace(function() for _ = 1, 100 do NS.SkillData:Scan() end end), "Skills")
        assertEqual(#out, 1, table.concat(out, "\n"))
        assertEqual(builtOff({ "modules/SkillData.lua", "modules/SessionLog.lua" }, function()
            ranks.Mining = 61
            NS.SkillData:Scan()
        end), 0, "nothing built")
    end)
end)

-- ---------------------------------------------------------------------------------------------
-- Reputations and currencies (DC-1, DC-3, DC-4, DC-17)
-- ---------------------------------------------------------------------------------------------

-- One list behind both APIs: rows { id, name, n } under one open header; `client.combat` is the lockdown.
local function withLists(fn)
    local client = { combat = false, rows = {} }
    for i, name in ipairs({ "Stormwind", "Ironforge", "Darnassus", "Gnomeregan Exiles", "Booty Bay" }) do
        client.rows[i] = { id = 100 + i, name = name, n = 100 * i }
    end
    local function at(i) return client.rows[i - 1] end
    local function rep(r)
        return { factionID = r.id, name = r.name, isHeader = false, isChild = false, reaction = 6,
                 currentReactionThreshold = 0, nextReactionThreshold = 21000, currentStanding = r.n }
    end
    local function cur(r)
        return { name = r.name, currencyID = r.id, isHeader = false, currencyListDepth = 1, quantity = r.n, maxQuantity = 0 }
    end
    local function byID(shape)
        return function(id)
            for _, r in ipairs(client.rows) do if r.id == tonumber(id) then return shape(r) end end
        end
    end
    local log = NS.db.char.log
    NS.db.char.log = {}
    NS.RepData:Reset()
    NS.CurrencyData:Reset()
    withFakes({
        InCombatLockdown = function() return client.combat end,
        C_Reputation = {
            GetNumFactions = function() return #client.rows + 1 end,
            GetFactionDataByIndex = function(i)
                if i == 1 then return { factionID = 1, name = "Alliance", isHeader = true, isCollapsed = false } end
                return at(i) and rep(at(i))
            end,
            GetFactionDataByID = byID(rep),
            ExpandFactionHeader = function() end, CollapseFactionHeader = function() end,
        },
        C_CurrencyInfo = {
            GetCurrencyListSize = function() return #client.rows + 1 end,
            GetCurrencyListInfo = function(i)
                if i == 1 then return { name = "Other", isHeader = true, isHeaderExpanded = true, currencyListDepth = 0 } end
                return at(i) and cur(at(i))
            end,
            GetCurrencyInfo = byID(cur), ExpandCurrencyList = function() end,
        },
    }, function()
        local ok, err = pcall(fn, client)
        NS.RepData:Reset()
        NS.CurrencyData:Reset()
        NS.db.char.log = log
        if not ok then error(err, 0) end
    end)
end

-- { the module, its debug tag }
local LISTS = { { NS.RepData, "Reps" }, { NS.CurrencyData, "Currencies" } }

test("trace: a read names what moved, up to three and the rest counted (DC-3)", function()
    -- red under: a change that reaches the Journal with no line, one line per change, or a first read that calls
    -- every row a change.
    for _, l in ipairs(LISTS) do
        withLists(function(client)
            local data, tag = l[1], l[2]
            assertNoLine(trace(function() data:Read() end), "changed:")
            client.rows[1].n = 125
            local out = tagged(trace(function() data:Refresh() end), tag)
            assertLine(out, "[" .. tag .. "] changed: Stormwind 100 -> 125")
            for _, r in ipairs(client.rows) do r.n = r.n + 1 end
            assertLine(trace(function() data:Refresh() end), "[" .. tag
                .. "] changed: Stormwind 125 -> 126, Ironforge 200 -> 201, Darnassus 300 -> 301, 2 more")
            assertEqual(#tagged(trace(function() data:Refresh() end), tag), 0, "nothing moved, no line")
        end)
    end
end)

test("trace: a full read held by combat says so once, and the read that follows always writes (DC-4)", function()
    -- red under: a held read with no line, a line at every update of a long fight, or a flush that the change
    -- gate swallows because the row count is the one written before.
    for _, l in ipairs(LISTS) do
        withLists(function(client)
            local data, tag = l[1], l[2]
            local out = tagged(trace(function()
                data:Read()
                client.combat = true
                local met = table.remove(client.rows)
                data:Reset(); data:Read()
                client.rows[#client.rows + 1] = met
                for _ = 1, 100 do data:Refresh() end
                client.combat = false
                data:Read()
            end), tag)
            assertEqual(table.concat(out, "\n"), table.concat({
                "[" .. tag .. "] full read: 6 rows",
                "[" .. tag .. "] full read: 5 rows",
                "[" .. tag .. "] full read waits: combat",
                "[" .. tag .. "] full read: 6 rows",
            }, "\n"))
        end)
    end
end)

test("trace: 100 full reads of the same list write one line, a partial one says why, and nothing is built while off", function()
    -- red under: DC-17's line per loading screen, or DC-1's reason joined before the gate.
    for _, l in ipairs(LISTS) do
        withLists(function(client)
            local data, tag = l[1], l[2]
            local out = tagged(trace(function() for _ = 1, 100 do data:Read() end end), tag)
            assertEqual(#out, 1, table.concat(out, "\n"))
            assertEqual(builtOff({ "modules/SharedList.lua" }, function()
                client.rows[2].n = 999
                data:Read()
                client.combat = true
                client.rows[#client.rows + 1] = { id = 200, name = "Ravenholdt", n = 5 }
                data:Refresh()
            end), 0, "nothing built")
        end)
    end
    assertLine(trace(function() NS.SharedList.NoteRead("Reps", 3, false, "combat") end),
        "[Reps] full read: 3 rows (partial: combat)")
end)

-- ---------------------------------------------------------------------------------------------
-- Clicks and combat (DC-1, DC-11, DC-19)
-- ---------------------------------------------------------------------------------------------

local function markRow(key)
    return { kind = "skill", entry = { key = key, name = key, learned = true, category = "primary", rank = 1, max = 75 },
             frame = M.UIParent }
end

--- Run `fn` with the click target forced to `target`, in combat or out.
local function withTarget(target, combat, fn)
    local real = NS.Interact.Target
    NS.Interact.Target = function() return target end
    withFakes({ InCombatLockdown = function() return combat end }, function()
        local ok, err = pcall(fn)
        NS.Interact.Target = real
        if not ok then error(err, 0) end
    end)
end

test("trace: a click refused in combat, or for want of a secure button, says so (DC-11)", function()
    -- red under: a refusal that reaches chat alone.
    withTarget("secure", true, function()
        assertLine(trace(function() NS.Interact.Open(markRow("blacksmithing")) end),
            "[Click] refused: crafting window for blacksmithing (in combat)")
    end)
    withTarget("paperdoll", true, function()
        assertLine(trace(function() NS.Interact.Open(markRow("swords")) end), "[Click] refused: character panel (in combat)")
    end)
    withTarget("paperdoll", false, function()
        assertLine(trace(function() NS.Interact.Open(markRow("swords")) end),
            "[Click] refused: character panel (no secure button)")
    end)
end)

test("trace: a click with no armed overlay describes the button only while logging is on (DC-1)", function()
    -- red under: SO.Describe or SO.MouseFoci called before the gate.
    local SO = NS.SecureOverlay
    local real, calls, syncs = { SO.Describe, SO.MouseFoci, SO.Sync }, 0, 0
    SO.Describe = function() calls = calls + 1 return "described" end
    SO.MouseFoci = function() calls = calls + 1 return "foci" end
    SO.Sync = function() syncs = syncs + 1 return true end
    local ok, err = pcall(withTarget, "secure", false, function()
        assertEqual(builtOff({ "modules/Interact.lua" }, function() NS.Interact.Open(markRow("tailoring")) end), 0)
        assertEqual(calls, 0, "nothing described while logging is off")
        assertEqual(syncs, 1, "the overlays are laid again all the same")
        local out = tagged(trace(function() NS.Interact.Open(markRow("tailoring")) end), "Click")
        assertEqual(#out, 4)
        assertLine(out, "[Click] before: described")
    end)
    SO.Describe, SO.MouseFoci, SO.Sync = unpack(real, 1, 3)
    if not ok then error(err, 0) end
end)

test("trace: what combat held is named when it runs, and a combat that held nothing is silent (DC-11)", function()
    -- red under: a queue line with no flush line, or a flush line at the end of every combat.
    local combat, ran = true, 0
    withFakes({ InCombatLockdown = function() return combat end }, function()
        local out = tagged(trace(function()
            NS.SecureOverlay:AfterCombat("dock:weapon", function() ran = ran + 1 end)
            NS.SecureOverlay:AfterCombat("lock", function() ran = ran + 1 end)
            combat = false
            M.__fireEvent("PLAYER_REGEN_ENABLED")
        end), "Combat")
        assertEqual(ran, 2)
        assertLine(out, "[Combat] ran 2 held actions: dock:weapon, lock")
        assertEqual(#out, 3, "two queued, one run")
        assertEqual(#tagged(trace(function() M.__fireEvent("PLAYER_REGEN_ENABLED") end), "Combat"), 0)
    end)
end)

test("trace: the fold, tab and drop lines hand their values over as they are (DC-1)", function()
    -- red under: a tostring or a joined title before the gate, in any of the files below.
    local built = builtOff({ "modules/BrokerFolds.lua", "modules/Interact.lua", "modules/WaypointArrow.lua" }, function()
        NS.Broker.SetTipFolded("weapon", true)
        NS.Broker.SetTipFolded("weapon", false)
        NS.Interact.SelectSkillLine("nosuch")
    end)
    assertEqual(built, 0)
    assertLine(trace(function() NS.Interact.SelectSkillLine("nosuch") end),
        "[Click] Skills tab for nosuch: line nil, selected by nil")
end)

-- ---------------------------------------------------------------------------------------------
-- Stored data (DC-5, DC-6, DC-7, DC-10)
-- ---------------------------------------------------------------------------------------------

test("trace: this character's save says its counts when they change, and why there was none (DC-5)", function()
    -- red under: a save with no line, a line at every save, or a refusal that stays silent.
    local A, stored = NS.Alts, NS.db.global.alts
    local keys = NS.db.keys
    NS.db.keys = { char = "Tester", realm = "Realm" }
    local ok, err = pcall(function()
        withSkills({ Mining = 60, Swords = 5 }, function()
            NS.SkillData:Scan()
            local out = tagged(trace(function() for _ = 1, 100 do A:Snapshot() end end), "Alts")
            assertEqual(#out, 1, table.concat(out, "\n"))
            assertTrue(out[1]:find("[Alts] saved this character: 2 skills, ", 1, true) == 1, out[1])
            assertEqual(builtOff({ "modules/Alts.lua" }, function() A:Snapshot() end), 0, "nothing built")
            NS.db.keys = nil
            assertLine(trace(function() A:Snapshot() end), "[Alts] not saved: this character is not known yet")
            local real = NS.Sim.IsActive
            NS.Sim.IsActive = function() return true end
            local ran, sim = pcall(trace, function() A:Snapshot(); A:RequestSnapshot() end)
            NS.Sim.IsActive = real
            assertTrue(ran, tostring(sim))
            assertEqual(table.concat(sim, "\n"), "[Alts] not saved: simulation running")
        end)
    end)
    NS.db.keys, NS.db.global.alts = keys, stored
    if not ok then error(err, 0) end
end)

test("trace: a cleared or trimmed log, a forgotten character and a new session each have a line (DC-6)", function()
    -- red under: data removed with no line, or a line that claims the sample log was the player's.
    local J, SL, log = NS.Journal, NS.SessionLog, NS.db.char.log
    NS.db.char.log = {}
    local start = SL:SessionStart()
    local ok, err = pcall(function()
        for i = 1, 5 do SL:Add("mining", i, i + 1) end
        assertLine(trace(function() SL:Trim(2) end), "[Journal] kept 2 rows of each sort, 3 dropped")
        assertEqual(#trace(function() SL:Trim(2) end), 0, "nothing dropped, no line")
        assertLine(trace(function() J.ClearLog() end), "[Journal] log cleared: 2 rows")
        assertLine(trace(function() J.NewSession() end), "[Journal] new session")
        local forget = M.StaticPopupDialogs.CHARACTERLEDGER_FORGET_ALT.OnAccept
        assertLine(trace(function() forget(nil, "Nobody - Nowhere") end), "[Journal] nothing to forget for Nobody - Nowhere")
        local real = NS.Alts.Forget
        NS.Alts.Forget = function() return true end
        local ran, out = pcall(trace, function() forget(nil, "Tester - Realm") end)
        NS.Alts.Forget = real
        assertTrue(ran, tostring(out))
        assertLine(out, "[Journal] forgot Tester - Realm")
        NS.Preview.Apply(true)
        out = trace(function() J.NewSession() end)
        NS.Preview.Apply(false)
        assertLine(out, "[Journal] new session (sample data)")
    end)
    NS.db.char.log = log
    SL:NewSession(start)
    if not ok then error(err, 0) end
end)

test("trace: every change to a broker's pins and every refusal has a line (DC-7)", function()
    -- red under: a pin removed or moved on the settings page, or refused at the limit, with no line.
    local Pins, pins = NS.Pins, NS.db.char.pins
    NS.db.char.pins = {}
    local ok, err = pcall(function()
        local out = trace(function()
            Pins.Toggle("professions", "mining"); Pins.Toggle("professions", "cooking")
            Pins.Move("professions", 2, 1)
            Pins.Remove("professions", "mining")
            Pins.Remove("professions", "mining")
            for _, k in ipairs({ "a", "b", "c", "d", "e", "swords" }) do Pins.Toggle("skills", k) end
        end)
        assertLine(out, "[Set] pins.professions: cooking moved 2 -> 1")
        assertLine(out, "[Set] pins.professions: removed mining")
        assertLine(out, "[Set] pin refused: skills holds 5")
        assertEqual(#tagged(out, "Set"), 3, "one line an act, none for a pin that was not there")
    end)
    NS.db.char.pins = pins
    if not ok then error(err, 0) end
end)

test("trace: a specialization set or cleared by hand, or refused, has a line (DC-7)", function()
    -- red under: /cl spec answering in chat alone.
    local keys, stored = NS.db.keys, NS.db.global.alts
    NS.db.keys, NS.db.global.alts = { char = "Tester", realm = "Realm" }, {}
    local ok, err = pcall(function()
        assertLine(trace(function() NS.Specs.SetManual("armorsmith") end), "[Set] spec armorsmith set by hand")
        assertLine(trace(function() NS.Specs.SetManual("nosuch") end), "[Set] spec nosuch refused: unknown")
        assertLine(trace(function() NS.Specs.Clear("all") end), "[Set] spec cleared: 1 (all)")
    end)
    NS.db.keys, NS.db.global.alts = keys, stored
    if not ok then error(err, 0) end
end)

test("trace: a list or a color setting prints its value, built only while logging is on (DC-10)", function()
    -- red under: "= table: 0x5f01", or the text built on every write.
    local hiddenRows = NS.GetSetting("skills.hidden")
    local color
    for _, r in ipairs(NS.Schema) do if r.type == "color" then color = r break end end
    local was = NS.GetSetting(color.path)
    local out = trace(function()
        NS.SetByPath("skills.hidden", { swords = true, mining = true })
        NS.SetByPath("skills.hidden", {})
        NS.SetByPath(color.path, { 1, 0, 0, 1 })
    end)
    local built = builtOff({ "settings/Schema.lua" }, function() NS.SetByPath("skills.hidden", { mining = true }) end)
    NS.SetByPath("skills.hidden", hiddenRows)
    NS.SetByPath(color.path, was)
    assertLine(out, "[Set] skills.hidden = {mining, swords}")
    assertLine(out, "[Set] skills.hidden = {}")
    assertLine(out, "[Set] " .. color.path .. " = 1.00, 0.00, 0.00, 1.00")
    assertEqual(built, 0, "nothing built")
end)

-- ---------------------------------------------------------------------------------------------
-- What is drawn (DC-8, DC-18, DC-20)
-- ---------------------------------------------------------------------------------------------

test("trace: a window says what it shows when that changes, also when it is empty (DC-8, DC-18)", function()
    -- red under: an opening with no line, a line at every render, a value change that writes one, or an empty
    -- window that does not say its sections are detached.
    local win, hidden = NS.Windows.Get("professions"), NS.GetSetting("skills.hidden")
    local blocks = NS.db.profile.layout.blocks
    win.Hide()
    local ranks = { Mining = 60, Cooking = 10 }
    local ok, err = pcall(withSkills, ranks, function()
        NS.SkillData:Scan()
        local out = tagged(trace(function() win.Show() end), "Window")
        assertLine(out, "[Window] professions: 2 rows in 2 sections, 0 hidden, 0 filtered out, 0 folded")
        out = tagged(trace(function()
            for i = 1, 100 do ranks.Mining = 60 + i % 2; NS.SkillData:Scan(); NS.Blocks.Changed() end
        end), "Window")
        assertEqual(#out, 2, "the rows once, the relayout once:\n" .. table.concat(out, "\n"))
        assertTrue(out[2]:find("relayout: ", 1, true) ~= nil or out[1]:find("relayout: ", 1, true) ~= nil)
        out = trace(function()
            win.Show()
            NS.SetByPath("layout.blocks.secondary.collapsed", true)
            NS.SetByPath("skills.hidden", { mining = true })
        end)
        NS.SetByPath("layout.blocks.secondary.collapsed", false)
        NS.SetByPath("skills.hidden", hidden)
        assertLine(out, "[Window] professions: 1 rows in 1 section, 0 hidden, 0 filtered out, 1 folded")
        assertLine(out, "[Window] professions: 0 rows in 0 sections, 1 hidden, 0 filtered out, 1 folded")
        blocks.primary.docked, blocks.secondary.docked = false, false
        out = trace(function() win.Refresh(true) end)
        blocks.primary.docked, blocks.secondary.docked = true, true
        assertLine(out, "[Window] professions: empty, every section is detached")
    end)
    blocks.primary.docked, blocks.secondary.docked = true, true
    win.Hide()
    if not ok then error(err, 0) end
end)

test("trace: the Journal says what its tab lists, once until it changes (DC-8)", function()
    -- red under: a tab or a filter that changes the list with no line, or a line at every repaint.
    local J, log, range = NS.Journal, NS.db.char.log, NS.GetSetting("journal.range")
    NS.db.char.log = {}
    NS.SetByPath("journal.range", "all")
    local ok, err = pcall(function()
        for i = 1, 3 do NS.SessionLog:Add("mining", i, i + 1) end
        local out = tagged(trace(function()
            J.Show(); J.SelectTab("log")
            for _ = 1, 100 do J.Refresh() end
        end), "Journal")
        assertEqual(table.concat(out, "\n"), "[Journal] log: 3 of 3 rows, range all")
        out = tagged(trace(function() J.SelectTab("alts"); J.SelectFilter("weapon"); J.SelectFilter("weapon") end), "Journal")
        assertTrue(out[#out]:find("^%[Journal%] alts: %d+ rows for %d+ characters, filter weapon$") ~= nil, out[#out])
        assertEqual(builtOff({ "modules/JournalFilters.lua" }, function() J.Refresh() end), 0, "nothing built")
    end)
    J.SelectFilter("primary"); J.SelectTab("log"); J.Hide()
    NS.db.char.log = log
    NS.SetByPath("journal.range", range)
    if not ok then error(err, 0) end
end)

test("trace: test mode writes one line on and one line off (DC-20)", function()
    -- red under: the sample data's own line beside test mode's.
    withFakes({ InCombatLockdown = function() return false end }, function()
        local out = tagged(trace(function() NS.ToggleTestMode(); NS.ToggleTestMode() end), "Test")
        assertEqual(table.concat(out, "\n"), "[Test] test mode on\n[Test] test mode off")
    end)
end)

-- ---------------------------------------------------------------------------------------------
-- Alerts (DC-9)
-- ---------------------------------------------------------------------------------------------

test("trace: an alert that does not show says why, once per entry and reason (DC-9)", function()
    -- red under: a switch, a mute, a repeat, a finished ladder or a small gap that ends in nothing with no line, or
    -- one line per skill point.
    local A, saved = NS.Alerts, NS.db.profile.alerts
    local toast, trainers = A.toast, NS.Trainers.NextRank
    A.toast = { Show = function() return true end, Remove = function() end }
    A.Reset()
    local set = { cap = true, weapon = true, weaponGap = 25, weaponMode = "all", weaponMuted = {}, skillUp = true,
                  skillUpScope = "all", currencyCap = false, capChat = false }
    NS.db.profile.alerts = set
    local smith = { key = "blacksmithing", name = "Blacksmithing", category = "primary", learned = true, rank = 75, max = 75 }
    local swords = { key = "swords", name = "Swords", category = "weapon", kind = "weapon", learned = true, rank = 90, max = 100 }
    local real = NS.CurrencyData.Get
    NS.CurrencyData.Get = function() return { key = "1", name = "Honor Points", hasBar = true, maxQuantity = 50 } end
    local ok, err = pcall(withFakes, { UnitLevel = function() return 20 end }, function()
        NS.Trainers.NextRank = function() return { rankName = "Journeyman", minLevel = 10, trainers = {} } end
        A.CheckCap(smith)
        local out = trace(function() for _ = 1, 100 do A.CheckCap(smith); A.CheckGap(swords) end end)
        assertEqual(table.concat(out, "\n"), "[Alerts] no cap alert for blacksmithing 75/75: shown already this session\n"
            .. "[Alerts] no weapon alert for swords: 10 below its cap, alert starts at 25")
        A.Reset()
        NS.Trainers.NextRank = function() return nil end
        assertLine(trace(function() A.CheckCap(smith) end), "[Alerts] no cap alert for blacksmithing 75/75: nothing left to train")
        assertEqual(#trace(function() A.CheckCap({ key = "x", learned = true, rank = 1, max = 75 }) end), 0, "not at its cap")
        assertLine(trace(function() A.CheckCurrencyCap("1", 40, 50) end), "[Alerts] no currency alert for Honor Points: turned off")
        assertEqual(#trace(function() A.CheckCurrencyCap("1", 30, 40) end), 0, "not at its cap")
        set.weaponMuted.swords = true
        assertLine(trace(function() A.CheckGap(swords) end), "[Alerts] no weapon alert for swords: muted")
        set.weaponMuted, set.weaponMode = {}, "untrained"
        swords.rank = 4
        assertLine(trace(function() A.CheckGap(swords) end), "[Alerts] no weapon alert for swords: too few points in it to count")
        set.cap, set.weapon, set.skillUp = false, false, false
        out = trace(function() A.CheckCap(smith); A.CheckGap(swords); A.CheckSkillUp(smith) end)
        assertLine(out, "[Alerts] no cap alert for blacksmithing 75/75: turned off")
        assertLine(out, "[Alerts] no weapon alert for swords: turned off")
        assertLine(out, "[Alerts] no skill-up alert for blacksmithing: turned off")
        set.skillUp, set.skillUpScope = true, "combat"
        assertLine(trace(function() A.CheckSkillUp(smith) end), "[Alerts] no skill-up alert for blacksmithing: outside its scope")
        assertEqual(builtOff({ "modules/Alerts.lua" }, function() A.CheckGap(swords); A.CheckSkillUp(smith) end), 0)
    end)
    NS.CurrencyData.Get, NS.Trainers.NextRank = real, trainers
    A.toast, NS.db.profile.alerts = toast, saved
    A.Reset()
    if not ok then error(err, 0) end
end)
