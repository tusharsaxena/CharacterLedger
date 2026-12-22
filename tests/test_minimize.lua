-- tests/test_minimize.lua — MIN-CL of Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md
-- (WowAddonStandards v2.132.0, standalone-windows, *The minimize mark*; LibKa0s#139): every titled window
-- this addon owns folds to its title bar through the library's stock minimize mark. The six family windows
-- and the Journal fold through one Fold each, their folded state in the profile like Lock; the family
-- windows host the crafting rows' secure overlays, so theirs is refused in combat. A detached block's
-- collapse chevron and a merged window's Collapse all take the mark's two faces and keep their own fold
-- (ruling D1, B). The waypoint arrow and the toasts are carved out.
--
-- The first cases characterize the windows before the change: what an expanded window shows, and that
-- showing, rendering and hiding one writes no geometry. The TS-6 cases at the end (docs/test-sim/2026-12-14/)
-- pin the fold's marker in a session, on the Journal and on a collapsed detached or merged window.
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local D, G, J = NS.Detached, NS.Groups, NS.Journal

local function copy(t)
    if type(t) ~= "table" then return t end
    local out = {}
    for k, v in pairs(t) do out[k] = copy(v) end
    return out
end

local function same(a, b)
    if type(a) ~= type(b) then return false end
    if type(a) ~= "table" then return a == b end
    for k, v in pairs(a) do if not same(v, b[k]) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end

--- Family window `fid` shown and rendered, `fn(W, frame)`; hidden again after.
local function withWindow(fid, fn)
    local W = NS.Windows.Get(fid)
    W.Show()
    W.Render()
    local ok, err = pcall(fn, W, W.Frame())
    W.Hide()
    if not ok then error(err, 0) end
end

test("min characterization: an expanded family window shows its body, its footer and, unlocked, its grip", function()
    for _, fid in ipairs(NS.FAMILY_ORDER) do
        withWindow(fid, function(_, f)
            assertTrue(f.scroll:IsShown(), fid .. ": the body")
            assertTrue(f.legend:IsShown(), fid .. ": the footer")
            assertTrue(f.resizeGrip:IsShown(), fid .. ": the grip while unlocked")
        end)
    end
end)

test("min characterization: showing, rendering and hiding a family window writes no size or position", function()
    local before = copy(NS.db.profile.windows)
    for _, fid in ipairs(NS.FAMILY_ORDER) do
        withWindow(fid, function(W) W.Refresh(true) end)
    end
    assertTrue(same(before, NS.db.profile.windows), "every window's stored settings as they were")
end)

test("min characterization: an expanded Journal shows its tabs and panel and, unlocked, its grip; no size is written", function()
    local before = copy(NS.db.profile.journal)
    J.Show()
    local f = J.Frame()
    assertTrue(f.tabs.log:IsShown() and f.tabs.alts:IsShown(), "the tabs")
    assertTrue(f.logPanel:IsShown(), "the Log panel")
    assertTrue(f.resizeGrip:IsShown(), "the grip while unlocked")
    J.Render()
    J.Hide()
    assertTrue(same(before, NS.db.profile.journal), "the Journal's stored point and size as they were")
end)

--- A detached block and a merged window open, `fn(band, merged)`; everything docked again after.
local function withBands(fn)
    NS.Blocks:Detach("weapon")
    M.__fireTimers()
    local b = NS.db.profile.layout.blocks
    b.primary.docked, b.other.docked = false, false
    D.Refresh()
    local gid = G.Merge("primary", "other", "bottom")
    M.__fireTimers()
    local ok, err = pcall(fn, D.Frame("weapon"), G.Frame(gid), gid)
    for _, id in ipairs(NS.BLOCKS) do
        local s = NS.db.profile.layout.blocks[id]
        s.filter, s.docked, s.collapsed = "all", true, false
    end
    NS.db.profile.layout.groups = {}
    D.Refresh()
    M.__fireTimers()
    if not ok then error(err, 0) end
end

local function click(b) b:GetScript("OnClick")(b, "LeftButton") end

test("min characterization: a detached block's collapse control folds the block to its band and back", function()
    withBands(function(band)
        local s = NS.db.profile.layout.blocks.weapon
        assertFalse(s.collapsed == true, "expanded")
        click(band.collapse)
        M.__fireTimers()
        assertTrue(s.collapsed == true, "one click: the block's own collapse is stored")
        assertEqual(#D.Rows("weapon"), 0, "no rows while collapsed")
        click(band.collapse)
        M.__fireTimers()
        assertFalse(s.collapsed == true, "a second click: expanded")
    end)
end)

test("min characterization: a merged window's Collapse all folds every section, then opens them all", function()
    withBands(function(_, merged)
        local b = NS.db.profile.layout.blocks
        click(merged.collapseAll)
        M.__fireTimers()
        assertTrue(b.primary.collapsed == true and b.other.collapsed == true, "every section collapsed")
        click(merged.collapseAll)
        M.__fireTimers()
        assertFalse(b.primary.collapsed == true or b.other.collapsed == true, "every section open again")
    end)
end)

-- ── the fold (MIN-CL) ────────────────────────────────────────────────────────────────────────

--- `fn` with `frame`'s SetHeight recorded (`frame.__h`), and GetLeft/GetTop answering a place on screen.
local function spyFrame(frame, fn)
    rawset(frame, "SetHeight", function(self, v) rawset(self, "__h", v) end)
    rawset(frame, "GetLeft", function() return 300 end)
    rawset(frame, "GetTop", function() return 700 end)
    local ok, err = pcall(fn)
    for _, k in ipairs({ "SetHeight", "GetLeft", "GetTop", "__h" }) do rawset(frame, k, nil) end
    if not ok then error(err, 0) end
end

local function folded(fid) return NS.db.profile.windows[fid].minimized == true end

local function expandAll()
    for _, fid in ipairs(NS.FAMILY_ORDER) do
        local W = NS.Windows.Get(fid)
        if W.IsFolded() then W.Fold().fold:Set(false) end
        NS.db.profile.windows[fid].minimized = false
    end
end

test("min: every family window carries the stock minimize mark, inward of settings, folded off on a new profile", function()
    for _, fid in ipairs(NS.FAMILY_ORDER) do
        assertEqual(NS.defaults.profile.windows[fid].minimized, false, fid .. ": the default, expanded")
        withWindow(fid, function(W, f)
            local hb = f.headerButtons
            assertTrue(hb.minimize ~= nil and hb.minimize == f.minimizeButton, fid .. ": the stock mark")
            assertEqual(table.concat(hb.order, ","), "lock,journal,toggleAll,minimize,settings,close", fid .. ": its place")
            assertFalse(W.IsFolded(), fid .. ": expanded")
            assertEqual(hb.minimize:GetArt(), "minimise", fid .. ": the minimize face")
            assertEqual(hb.minimize.__tip, NS.L["Minimize window"], fid .. ": its words")
        end)
    end
end)

test("min: a family window folds to its title bar and back; the state is the profile's, the geometry untouched", function()
    local before = copy(NS.db.profile.windows)
    withWindow("professions", function(W, f)
        spyFrame(f, function()
            click(f.minimizeButton)
            assertTrue(W.IsFolded() and folded("professions"), "folded, and stored")
            assertFalse(f.scroll:IsShown(), "the body hides")
            assertFalse(f.legend:IsShown(), "the footer hides")
            assertFalse(f.resizeGrip:IsShown(), "the grip hides")
            assertTrue(f:IsShown(), "the window stays")
            assertEqual(f.__h, NS.WindowFold.HeaderHeight(f), "the title bar's height")
            assertEqual(f.minimizeButton:GetArt(), "expand", "the expand face")
            assertEqual(f.minimizeButton.__tip, NS.L["Expand window"], "its words")
            click(f.minimizeButton)
            assertFalse(W.IsFolded() or folded("professions"), "expanded, and stored")
            assertTrue(f.scroll:IsShown() and f.legend:IsShown() and f.resizeGrip:IsShown(), "body, footer and grip back")
            assertEqual(f.__h, math.max(120, NS.db.profile.windows.professions.maxHeight), "its Window height back")
        end)
    end)
    expandAll()
    assertTrue(same(before, NS.db.profile.windows), "no size or position written by a fold and an expand")
end)

test("min: a fold pins the window by its top-left where it stands, so the title bar never moves", function()
    withWindow("skills", function(_, f)
        local points = {}
        rawset(f, "SetPoint", function(_, ...) points[#points + 1] = { ... } end)
        spyFrame(f, function() click(f.minimizeButton) end)
        rawset(f, "SetPoint", nil)
        local pin = points[#points]
        assertTrue(pin and pin[1] == "TOPLEFT" and pin[3] == "BOTTOMLEFT" and pin[4] == 300 and pin[5] == 700,
            "pinned TOPLEFT where it stood")
        assertTrue(NS.db.profile.windows.skills.point == false, "and no drop point saved")
    end)
    expandAll()
end)

-- red under: a folded drag saving the client's own anchor (the folded frame's BOTTOMLEFT), which fold:Place
-- then reads at the expanded height, so the title bar jumps up by the body's height on the next show (CL-M6REV)
test("min: a folded window dragged saves its drop point by its top-left, so the next show keeps its title bar", function()
    local function dragFolded(f)
        local point   -- the frame's one anchor, as the client keeps it
        rawset(f, "ClearAllPoints", function() point = nil end)
        rawset(f, "SetPoint", function(_, ...) point = { ... } end)
        rawset(f, "GetPoint", function() if point then return unpack(point) end end)
        local ok, err = pcall(spyFrame, f, function()
            click(f.minimizeButton)
            -- the client re-anchors a dragged frame by the corner nearest it: the folded frame's bottom-left
            point = { "BOTTOMLEFT", M.UIParent, "BOTTOMLEFT", 300, 670 }
            f:GetScript("OnDragStop")(f)
        end)
        for _, k in ipairs({ "ClearAllPoints", "SetPoint", "GetPoint" }) do rawset(f, k, nil) end
        if not ok then error(err, 0) end
    end
    withWindow("currencies", function(_, f)
        dragFolded(f)
        local p = NS.db.profile.windows.currencies.point
        assertTrue(type(p) == "table" and p.point == "TOPLEFT" and p.relPoint == "BOTTOMLEFT" and p.x == 300 and p.y == 700,
            "the family window's point, by its top-left")
    end)
    expandAll()
    NS.db.profile.windows.currencies.point = false
    J.Show()
    local f = J.Frame()
    dragFolded(f)
    local p = NS.db.profile.journal.point
    assertTrue(type(p) == "table" and p.point == "TOPLEFT" and p.relPoint == "BOTTOMLEFT" and p.x == 300 and p.y == 700,
        "the Journal's point, by its top-left")
    J.Fold().fold:Set(false)
    J.Hide()
    NS.db.profile.journal.point, NS.db.profile.journal.minimized = false, false
end)

test("min: a folded family window comes back folded, and a profile's expanded state expands it", function()
    withWindow("stats", function(W, f)
        NS.db.profile.windows.stats.minimized = true   -- as a /reload or a profile switch finds it
        W.ApplySettings()
        assertTrue(W.IsFolded(), "laid out folded from the profile")
        assertFalse(f.scroll:IsShown(), "its body hidden")
        NS.db.profile.windows.stats.minimized = false
        W.ApplySettings()
        assertFalse(W.IsFolded(), "laid out expanded")
        assertTrue(f.scroll:IsShown(), "its body back")
    end)
    expandAll()
end)

test("min: a family window hosts secure overlays, so a fold or an expand is refused in combat with one line", function()
    withWindow("professions", function(W, f)
        local saved, n = M.InCombatLockdown, #M.__printed()
        M.InCombatLockdown = function() return true end
        local ok, err = pcall(function()
            click(f.minimizeButton)
            assertFalse(W.IsFolded() or folded("professions"), "nothing changes")
            assertTrue(f.scroll:IsShown(), "the body stays")
            local lines = M.__printed()
            assertEqual(#lines, n + 1, "one line")
            assertTrue(tostring(lines[#lines]):find(NS.L["Can't minimize or expand this window in combat."], 1, true) ~= nil,
                "naming the refusal")
        end)
        M.InCombatLockdown = saved
        if not ok then error(err, 0) end
        click(f.minimizeButton)
        assertTrue(W.IsFolded(), "out of combat: it folds")
    end)
    expandAll()
end)

test("min: a fold disarms the overlays of the rows it hides, and a folded window offers none", function()
    withWindow("professions", function(W, f)
        local SO, syncs = NS.SecureOverlay, 0
        local real = SO.Sync
        SO.Sync = function(...) syncs = syncs + 1 return real(...) end
        local ok, err = pcall(function()
            click(f.minimizeButton)
            assertTrue(syncs >= 1, "the overlays synced on the fold")
            local shown = false
            for _, w in ipairs(NS.Windows.Shown()) do if w == W then shown = true end end
            assertTrue(shown and W.IsFolded(), "shown, folded: SecureOverlay's scan skips it (W.IsFolded)")
        end)
        SO.Sync = real
        if not ok then error(err, 0) end
    end)
    expandAll()
end)

-- FF-3: the word is the fold's marker (WidgetsHeader 6, spec.marker), after the plain title in the strip's color.
test("min: folded in test mode, a family window shows no strip and its marker says the mode", function()
    if not NS.IsTestMode() then NS.ToggleTestMode() end
    M.__fireTimers()
    local ok, err = pcall(withWindow, "professions", function(W, f)
        click(f.minimizeButton)
        assertFalse(f.strip:IsShown(), "no strip")
        assertTrue(W.Fold():MarkerShown(), "the fold's marker shows")
        assertEqual(W.Fold():Marker():GetText(), NS.L["Test mode"], "it names test mode")
        assertEqual(f.title:GetText(), NS.Families.professions.title, "after the plain title")
        click(f.minimizeButton)
        assertTrue(f.strip:IsShown(), "expanded: the strip back")
        assertFalse(W.Fold():MarkerShown(), "and no marker")
        assertEqual(f.title:GetText(), NS.Families.professions.title, "and the plain title")
    end)
    if NS.IsTestMode() then NS.ToggleTestMode() end
    M.__fireTimers()
    expandAll()
    if not ok then error(err, 0) end
end)

-- red under: renderTitle (modules/Window.lua) not refreshing the fold's marker, so a mode started or ended while
-- the window is folded leaves the marker stale (FF-3)
test("min FF-3: a mode started or ended while a family window is folded shows or hides its marker", function()
    local ok, err = pcall(withWindow, "skills", function(W, f)
        click(f.minimizeButton)
        assertFalse(W.Fold():MarkerShown(), "folded, no mode: no marker")
        NS.ToggleTestMode()
        M.__fireTimers()
        W.Render()
        assertTrue(W.Fold():MarkerShown() and W.Fold():Marker():GetText() == NS.L["Test mode"], "test mode: the marker")
        assertFalse(f.strip:IsShown(), "and still no strip")
        NS.ToggleTestMode()
        M.__fireTimers()
        W.Render()
        assertFalse(W.Fold():MarkerShown(), "test mode off: the marker goes")
        click(f.minimizeButton)
    end)
    if NS.IsTestMode() then NS.ToggleTestMode() end
    M.__fireTimers()
    expandAll()
    if not ok then error(err, 0) end
end)

test("min: the Journal folds to its title bar and back, in combat too, never writing its size", function()
    NS.db.profile.journal.size = { w = 900, h = 500 }
    local before = copy(NS.db.profile.journal)
    J.Show()
    local f = J.Frame()
    assertEqual(table.concat(f.headerButtons.order, ","), "lock,minimize,settings,close", "the stock mark, inward of settings")
    local saved = M.InCombatLockdown
    M.InCombatLockdown = function() return true end   -- no secure child: it folds in combat
    local ok, err = pcall(spyFrame, f, function()
        click(f.minimizeButton)
        assertTrue(J.IsFolded() and NS.db.profile.journal.minimized == true, "folded, and stored")
        assertFalse(f.logPanel:IsShown() or f.tabs.log:IsShown(), "the tabs and the panel hide")
        assertFalse(f.resizeGrip:IsShown(), "the grip hides")
        assertEqual(f.__h, NS.WindowFold.HeaderHeight(f), "the title bar's height")
        J.ApplyGeometry()   -- a profile switch while folded keeps it folded
        assertEqual(f.__h, NS.WindowFold.HeaderHeight(f), "still the title bar's height")
        click(f.minimizeButton)
        assertFalse(J.IsFolded(), "expanded")
        assertTrue(f.logPanel:IsShown() and f.resizeGrip:IsShown(), "panel and grip back")
        assertEqual(f.__h, 500, "its saved height back")
    end)
    M.InCombatLockdown = saved
    J.Hide()
    NS.db.profile.journal.minimized = false
    local after = copy(NS.db.profile.journal)
    NS.db.profile.journal.size = false
    if not ok then error(err, 0) end
    assertTrue(same(before, after), "the stored point and size as they were")
end)

test("min: a detached block's and a merged window's fold is their own behind the stock mark (ruling D1, B)", function()
    withBands(function(band, merged, gid)
        assertTrue(band.minimize == band.headerButtons.minimize and band.collapse == band.minimize, "the band's stock mark")
        click(band.minimize)
        M.__fireTimers()
        assertTrue(NS.db.profile.layout.blocks.weapon.collapsed == true, "the block's own collapse")
        assertEqual(band.minimize:GetArt(), "expand", "the expand face")
        assertEqual(band.minimize.__tip, NS.L["Expand window"], "its words")
        click(band.minimize)
        M.__fireTimers()
        assertEqual(band.minimize:GetArt(), "minimise", "the minimize face")
        assertTrue(merged.minimize == merged.headerButtons.minimize and merged.collapseAll == merged.minimize,
            "the merged band's stock mark")
        click(merged.minimize)
        M.__fireTimers()
        assertTrue(G.AllCollapsed(gid), "Collapse all, its own fold")
        assertEqual(merged.minimize:GetArt(), "expand", "the expand face")
    end)
end)

local loadDegraded = dofile("tests/degraded_env.lua")

test("min degraded: without LibKa0s the windows build a minimize mark of this addon's own that folds them", function()
    local NS2 = loadDegraded()
    NS2.addon:OnInitialize()
    NS2.addon:OnEnable()
    NS2.MainWindow.Show()
    local f = NS2.MainWindow.Frame()
    local b = f.headerButtons.minimize
    assertTrue(b ~= nil and b == f.minimizeButton, "the mark")
    assertFalse(b:GetMinimized(), "expanded")
    b:GetScript("OnClick")(b, "LeftButton")
    assertTrue(NS2.Windows.Get("professions").IsFolded() and NS2.db.profile.windows.professions.minimized == true,
        "folded, and stored")
    assertFalse(f.scroll:IsShown(), "the body hides")
    assertTrue(b:GetMinimized() and b.tip == NS2.L["Expand window"], "the expand face and words")
    b:GetScript("OnClick")(b, "LeftButton")
    assertFalse(NS2.Windows.Get("professions").IsFolded(), "expanded")
    NS2.MainWindow.Hide()
end)

-- ── TB-CL (owner ruling D3): the title bar can no longer be hidden ──────────────────────────

-- red under: no schemaVersion 22 step (a stored "never" or "hover" left in the profile)
test("TB-CL: schemaVersion 22 drops a stored Title band, whatever it holds", function()
    local sv = rawget(_G, "CharacterLedgerDB")
    sv.profiles = sv.profiles or {}
    sv.profiles["TB-Never"] = { layout = { detached = { titleBand = "never", scale = 1.5 } } }
    sv.profiles["TB-Hover"] = { layout = { detached = { titleBand = "hover" } } }
    sv.profiles["TB-Always"] = { layout = { detached = { titleBand = "always" } } }
    sv.profiles["TB-None"] = { layout = { detached = 7 } }
    local saved = NS.db.global.schemaVersion
    NS.db.global.schemaVersion = 21
    NS:RunMigrations()
    assertTrue(NS.SCHEMA_VERSION >= 22, "the ladder reaches 22")
    assertEqual(NS.db.global.schemaVersion, NS.SCHEMA_VERSION, "the runner reaches the ladder's end")
    assertTrue(sv.profiles["TB-Never"].layout.detached.titleBand == nil, "never goes: the band shows")
    assertEqual(sv.profiles["TB-Never"].layout.detached.scale, 1.5, "the rest of the style stays")
    assertTrue(sv.profiles["TB-Hover"].layout.detached.titleBand == nil, "hover goes")
    assertTrue(sv.profiles["TB-Always"].layout.detached.titleBand == nil, "always goes too")
    assertEqual(sv.profiles["TB-None"].layout.detached, 7, "a malformed store is left alone, no error")
    assertTrue(NS.db.profile.layout.detached.titleBand == nil, "the live profile reads no Title band")
    NS.db.global.schemaVersion = 21
    NS:RunMigrations()   -- idempotent
    assertTrue(sv.profiles["TB-Never"].layout.detached.titleBand == nil, "a second run changes nothing")
    for _, k in ipairs({ "TB-Never", "TB-Hover", "TB-Always", "TB-None" }) do sv.profiles[k] = nil end
    NS.db.global.schemaVersion = saved
end)

-- red under: the Title band row, its default or its strings still shipped
test("TB-CL: no Title band row, default or locale string is left", function()
    for _, row in ipairs(NS.Schema) do
        assertTrue(row.path ~= "layout.detached.titleBand", "no Title band row")
    end
    assertTrue(NS.defaults.profile.layout.detached.titleBand == nil, "no default")
    assertTrue(rawget(NS.L, "Title band") == nil and rawget(NS.L, "On hover") == nil, "its strings are gone")
end)

-- ── TS-6 of docs/test-sim/2026-12-14/: the fold's marker in a session, on the Journal and on the bands ──────

local function startSession()
    assertTrue(NS.Sim:Start({ scenario = NS.SimHost.SCENARIO }), "a session runs")
    M.__fireTimers()
end

local function stopModes()
    if NS.Sim:IsActive() then NS.Sim:Stop("stop") end
    NS.Sim:HidePanel()
    if NS.IsTestMode() then NS.ToggleTestMode() end
    M.__fireTimers()
end

-- red under: the fold's marker (modules/WindowFold.lua spec.marker) dropping the sim word, or the cyan strip
-- left showing while folded
test("min TS-6: folded during a session, a family window shows no strip and its marker says Simulation", function()
    local L, title = NS.L, NS.Families.professions.title
    local ok, err = pcall(function()
        startSession()
        withWindow("professions", function(W, f)
            assertTrue(f.simStrip ~= nil and f.simStrip:IsShown(), "expanded: the cyan strip")
            click(f.minimizeButton)
            assertFalse(f.simStrip:IsShown() or f.strip:IsShown(), "folded: no strip")
            assertTrue(W.Fold():MarkerShown(), "the fold's marker shows")
            assertEqual(W.Fold():Marker():GetText(), L["Simulation"], "it names the session")
            assertEqual(f.title:GetText(), title, "after the plain title")
            click(f.minimizeButton)
            assertTrue(f.simStrip:IsShown(), "expanded: the cyan strip back")
            assertFalse(W.Fold():MarkerShown(), "no marker")
            assertEqual(f.title:GetText(), title, "and the plain title")
        end)
    end)
    stopModes()
    expandAll()
    if not ok then error(err, 0) end
end)

-- red under: the Journal's fold marker not naming the mode while folded, or its strips painted while folded
test("min TS-6: the Journal folded in test mode or a session hides its strip and its marker names the mode", function()
    local L = NS.L
    local plain = L["Character Ledger \194\183 Journal"]
    J.Show()
    local f = J.Frame()
    local ok, err = pcall(function()
        for _, mode in ipairs({ { "Test mode", "strip" }, { "Simulation", "simStrip" } }) do
            if mode[1] == "Test mode" then NS.ToggleTestMode() else startSession() end
            J.Render()
            local strip = f[mode[2]]
            assertTrue(strip:IsShown(), mode[1] .. ": expanded, its strip")
            click(f.minimizeButton)
            assertFalse(f.strip:IsShown() or f.simStrip:IsShown(), mode[1] .. ": folded, no strip")
            assertTrue(J.Fold():MarkerShown(), mode[1] .. ": the fold's marker shows")
            assertEqual(J.Fold():Marker():GetText(), L[mode[1]], mode[1] .. ": it names the mode")
            assertEqual(f.title:GetText(), plain, mode[1] .. ": after the plain title")
            click(f.minimizeButton)
            assertTrue(strip:IsShown(), mode[1] .. ": expanded, its strip back")
            assertFalse(J.Fold():MarkerShown(), mode[1] .. ": no marker")
            assertEqual(f.title:GetText(), plain, mode[1] .. ": the plain title")
            stopModes()
        end
    end)
    stopModes()
    J.Hide()
    NS.db.profile.journal.minimized = false
    if not ok then error(err, 0) end
end)

-- red under: D.PlaceStrips skipped while a block is collapsed (modules/Detached.lua), or the merged window's
-- PaintModeStrips skipped with every section collapsed (modules/Groups.lua)
test("min TS-6: a collapsed detached block and an all-collapsed merged window keep their amber or cyan strip", function()
    local ok, err = pcall(withBands, function(band, merged, gid)
        click(band.minimize)
        click(merged.minimize)
        M.__fireTimers()
        assertTrue(NS.db.profile.layout.blocks.weapon.collapsed == true and G.AllCollapsed(gid), "both folded")
        for _, mode in ipairs({ { "test", "strip" }, { "sim", "simStrip" } }) do
            if mode[1] == "test" then NS.ToggleTestMode() else startSession() end
            D.Refresh()
            M.__fireTimers()
            assertTrue(band[mode[2]]:IsShown(), mode[1] .. ": the collapsed block's strip under its band")
            assertTrue(merged[mode[2]]:IsShown(), mode[1] .. ": the all-collapsed merged window's strip")
            stopModes()
            assertFalse(band[mode[2]]:IsShown() or merged[mode[2]]:IsShown(), mode[1] .. ": gone with the mode")
        end
    end)
    stopModes()
    if not ok then error(err, 0) end
end)
