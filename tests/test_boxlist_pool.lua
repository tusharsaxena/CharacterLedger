-- tests/test_boxlist_pool.lua — the boxed lists on LibKa0s-Widgets-1.0's pooled reorder list (FU-CL-BOX of
-- Ka0sAddonsCommonTasks docs/2026-12-22-IR_FOLLOWUPS, the owner's call C6: option A, the same rows pooled).
-- settings/BoxList.lua keeps one ReorderPool per page and list (the Rows page's eight tabs share one), its
-- heading and caption lines as `fixed` kinds, its rows holding this addon's own AceGUI widgets, parented by
-- frame and built once. What the player sees does not move: a 28 px row, a 4 px gap, the name at the list's
-- relative width after an 8 px lead (a 30 px handle gutter where the list drags), each mark an action
-- column wide; headings unboxed, rows boxed, a handle only where a row drags (Block order and Pins).
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local List, H, L = NS.OptionsList, NS.Helpers, NS.L

local function aceGUI() return M.__libs["AceGUI-3.0"] end

local function fire(panel)
    panel:Show()
    panel:__fire("OnShow")
    M.__fireTimers()
end

local function hide(panel)
    panel:Hide()
    panel:__fire("OnHide")
    M.__fireTimers()
end

--- Open `title`'s page on `tabKey`; answer the panel and the page's ctx.
local function open(title, pageKey, tabKey)
    local panel = M.__subcategories[title]
    assertTrue(panel ~= nil, title .. " is registered")
    fire(panel)
    assertTrue(H.SelectTab(pageKey, tabKey), title .. ": the tab is selected")
    M.__fireTimers()
    return panel, H.__panelFor(pageKey)
end

local function clearHidden()
    NS.db.profile.skills.hidden, NS.db.profile.stats.hidden = {}, {}
    NS.db.profile.broker.tooltip.hiddenSkills, NS.db.profile.broker.tooltip.hiddenStats = {}, {}
end

local function created(from, wtype)
    local n, list = 0, aceGUI().__created
    for i = from + 1, #list do
        if list[i].type == wtype then n = n + 1 end
    end
    return n
end

local function withPage(title, pageKey, tabKey, fn)
    local panel, ctx = open(title, pageKey, tabKey)
    local ok, err = pcall(fn, ctx, panel)
    hide(panel)
    if not ok then error(err, 0) end
end

test("boxlist pool: a Rows tab is one pooled list, its caption and heading fixed rows over boxed rows at today's stride", function()
    -- red under: the ReorderList controller per render (no pool kept on the page), or a heading boxed
    clearHidden()
    local id = NS.BLOCKS[1]
    withPage(L["Rows"], "rows", NS.OptionsRows.TabKey(id), function(ctx)
        local list = List.For(ctx, "rows")
        assertTrue(list ~= nil and list.pool ~= nil, "the Rows page keeps a pooled list")
        local rl = list.pool
        local g = NS.OptionsRows.Group(id)
        local shown = List.Shown(list)
        assertEqual(#shown, 2 + #g.rows, "the caption line, the heading line and one row per entry")
        assertEqual(shown[1].kind, "caption")
        assertEqual(shown[2].kind, "head")
        for i = 3, #shown do assertEqual(shown[i].kind, "row", "entry " .. i) end
        for i, s in ipairs(shown) do
            assertEqual(rl.ys[i], (i - 1) * List.STRIDE, "entry " .. i .. " sits one stride under the last")
            assertEqual(rl.hs[i], List.ROW_H, "entry " .. i .. " is a row high")
            local boxed = s.row.box ~= nil and s.row.box:IsShown()
            assertEqual(boxed, i > 2, "entry " .. i .. (i > 2 and " is boxed" or " is not boxed"))
            local handle = s.row.handle ~= nil and s.row.handle:IsShown()
            assertFalse(handle, "entry " .. i .. ": the Rows page does not drag")
        end
        assertEqual(list.holder.height, rl:Height() + List.ROW_GAP, "the holder keeps the last row's gap")
        assertEqual(rl:Height() + List.ROW_GAP, #shown * List.STRIDE, "what the rows and spacers summed to")
    end)
end)

test("boxlist pool: a row's widgets are built once and bound again, never AddChild'd to the page", function()
    -- red under: a render that creates a label per row, or a label inside the scroll's children
    clearHidden()
    local first, second = NS.OptionsRows.TabKey(NS.BLOCKS[1]), NS.OptionsRows.TabKey(NS.BLOCKS[2])
    withPage(L["Rows"], "rows", first, function(ctx)
        local rl = List.For(ctx, "rows").pool
        assertTrue(H.SelectTab("rows", second), "the second tab")
        M.__fireTimers()
        assertTrue(H.SelectTab("rows", first), "and back")
        M.__fireTimers()
        local built, from = rl:Stats().built, #aceGUI().__created
        H.RefreshPanel(ctx, true)
        M.__fireTimers()
        assertEqual(rl:Stats().built, built, "a repaint makes no row")
        assertEqual(created(from, "CharacterLedgerListLabel"), 0, "and no label")
        assertEqual(created(from, "Icon"), 0, "and no mark")
        local s = List.Shown(List.For(ctx, "rows"))[3]
        for _, kid in ipairs(ctx.scroll.children) do
            assertTrue(kid ~= s.label, "the label is the row's, not the page's")
        end
        assertFalse(s.label.__released, "the kept label is live")
    end)
end)

test("boxlist pool: the name sits after the lead at the list's width, each mark an action column wide after it", function()
    -- red under: a label anchored anywhere but the lead, or marks off the Flow positions the rows had
    clearHidden()
    withPage(L["Rows"], "rows", NS.OptionsRows.TabKey(NS.BLOCKS[1]), function(ctx)
        local list = List.For(ctx, "rows")
        local s = List.Shown(list)[3]
        local at = {}
        local function spy(w)
            rawset(w.frame, "SetPoint", function(_, point, rel, relPoint, x, y)
                at[w] = { point, rel, relPoint, x, y }
            end)
        end
        spy(s.label)
        for _, c in ipairs(s.cells) do spy(c) end
        List.Layout(list, 600)
        assertEqual(at[s.label][4], List.LEAD_W, "the 8 px lead")
        assertEqual(at[s.label][2], s.row, "on its own row")
        assertEqual(s.label.width, 600 * NS.OptionsRows.LABEL_W, "the name at the list's 0.62")
        local x = List.LEAD_W + 600 * NS.OptionsRows.LABEL_W
        for j, c in ipairs(s.cells) do
            assertEqual(at[c][4], x + (j - 1) * NS.OptionsRows.COLUMN_W, "mark " .. j .. "'s column")
            assertEqual(c.width, NS.OptionsRows.COLUMN_W, "mark " .. j .. " is a column wide")
        end
        for _, w in ipairs({ s.label, s.cells[1], s.cells[2] }) do rawset(w.frame, "SetPoint", nil) end
    end)
end)

test("boxlist pool: Block order drags its pooled rows and a drop moves the block; a hidden block's row is dimmed", function()
    -- red under: Block order left without a handle, or onMove reaching the blocks with list indexes
    local B = NS.Blocks
    local saved = {}
    for _, id in ipairs(NS.BLOCKS) do saved[id] = { order = B.Settings(id).order, shown = B.Settings(id).shown } end
    withPage(L["Layout"], "layout", L["All windows"], function(ctx)
        local list = List.For(ctx, "order")
        assertTrue(list ~= nil and list.pool ~= nil, "Block order keeps a pooled list")
        local shown = List.Shown(list)
        local ordered = B.Ordered()
        assertEqual(#shown, #ordered, "one row per block, no heading")
        for i, s in ipairs(shown) do
            assertEqual(s.label.text, NS.BlockDefs[ordered[i]].title, "row " .. i)
            assertTrue(s.row.handle:IsShown(), "row " .. i .. " has its handle")
        end
        local second = ordered[2]
        list.pool.onMove(2, 1)
        M.__fireTimers()
        assertEqual(B.Ordered()[1], second, "the drop moved the block to the top")
        local s = List.Shown(List.For(ctx, "order"))[1]
        assertEqual(s.label.text, NS.BlockDefs[second].title, "the page drew the new order on the same pool")
        s.cells[1].callbacks.OnClick()
        M.__fireTimers()
        assertFalse(B.Settings(second).shown, "the eye hid it")
        s = List.Shown(List.For(ctx, "order"))[1]
        assertTrue(s.label.color ~= nil and s.label.color.r ~= nil, "its name is muted")
        assertEqual(s.row.box.__fillColor, list.pool.boxColors.FILL_DIM, "its box is dimmed")
    end)
    for id, v in pairs(saved) do
        NS.db.profile.layout.blocks[id].order, NS.db.profile.layout.blocks[id].shown = v.order, v.shown
    end
    M.__fireTimers()
end)

test("boxlist pool: the page's beforeRender parks every pooled list off its holder and keeps its widgets", function()
    -- red under: a Cancel that leaves the list on a holder the scroll is about to give back to AceGUI
    clearHidden()
    withPage(L["Rows"], "rows", NS.OptionsRows.TabKey(NS.BLOCKS[1]), function(ctx)
        local list = List.For(ctx, "rows")
        local rl = list.pool
        assertTrue(rl.parent ~= nil, "attached to its holder")
        local s = List.Shown(list)[3]
        List.Cancel(ctx)
        assertTrue(rl.parent == nil, "parked")
        assertTrue(list.holder == nil, "and the holder forgotten")
        assertFalse(s.label.__released, "the row's label kept")
        H.RefreshPanel(ctx, true)
        M.__fireTimers()
        assertTrue(rl.parent ~= nil, "attached again on the next render")
        assertEqual(List.For(ctx, "rows").pool, rl, "the same list")
    end)
end)

test("boxlist pool: a row that changes shape gives its old marks back and builds the new ones", function()
    -- red under: a pooled row reused with another number of marks keeping the old ones
    local AceGUI = aceGUI()
    local scroll = AceGUI:Create("SimpleGroup")
    local ctx = {}
    local list = List.Begin(ctx, { key = "shape" })
    List.Row(scroll, list, { text = "A", actions = { { image = "x", title = "one" }, { image = "x", title = "two" } } })
    List.Finish(list, scroll)
    local s = List.Shown(list)[1]
    assertEqual(#s.cells, 2)
    local old = s.cells[2]
    List.Cancel(ctx)
    list = List.Begin(ctx, { key = "shape" })
    List.Row(scroll, list, { text = "A", actions = { { image = "x", title = "one" } } })
    List.Finish(list, scroll)
    s = List.Shown(list)[1]
    assertEqual(#s.cells, 1, "one mark now")
    assertTrue(old.__released, "the other given back")
    list.pool:Destroy()
    assertTrue(s.label.__released, "Destroy gives the label back")
end)

-- FU-CL-REV (the review of FU-CL-BOX): a click on the page's tab strip goes through OptionsTabbed's
-- selectTab, ClearScroll and a render, never the renderer's beforeRender, so only the holder's own
-- release can park the list. The harness's ReleaseChildren forgets the children; the client's releases
-- each one, so the case releases the holder the click took off the page as AceGUI would.

--- Click the strip's tab labeled `label` on `ctx`'s page, as the player does (its button's OnClick).
local function clickTab(ctx, label)
    for _, b in ipairs(ctx.__tabLayout and ctx.__tabLayout.buttons or {}) do
        if b.__ka0sTabTipLabel == label then
            b:__fire("OnClick")
            M.__fireTimers()
            return true
        end
    end
    return false
end

local function onScroll(ctx, w)
    for _, kid in ipairs(ctx.scroll.children) do
        if kid == w then return true end
    end
    return false
end

local function leaveByStrip(title, pageKey, tabKey, listKey, toLabel)
    withPage(title, pageKey, tabKey, function(ctx)
        local list = List.For(ctx, listKey)
        local holder = list and list.holder
        assertTrue(holder ~= nil and list.pool.parent == (holder.content or holder.frame), "on its holder")
        assertTrue(clickTab(ctx, toLabel), "the strip's " .. toLabel .. " tab clicked")
        assertFalse(onScroll(ctx, holder), "the click took the holder off the page")
        if not holder.__released then aceGUI():Release(holder) end
        assertTrue(list.pool.parent == nil, "the list parked off the holder AceGUI took back")
        assertTrue(list.holder == nil, "and the holder forgotten")
        local s = List.Shown(list)[1]
        assertTrue(s == nil or not s.label.__released, "its widgets kept")
    end)
end

test("boxlist pool: leaving Broker > Pins by the strip parks the pin list off its released holder", function()
    -- red under: a list parked only by beforeRender, left on the SimpleGroup AceGUI hands out next
    leaveByStrip(L["Broker"], "broker", NS.OptionsBrokerPins.KEY, "pins", L["Feed"])
end)

test("boxlist pool: leaving Layout > All windows by the strip parks Block order off its released holder", function()
    -- red under: the same, for the 11 Block order rows
    leaveByStrip(L["Layout"], "layout", L["All windows"], "order", L["Detached windows"])
end)

test("boxlist pool: a Rows tab clicked in the strip keeps the shared list on the new tab's holder", function()
    -- red under: an old holder's release that parks the list the next tab already re-attached
    clearHidden()
    local first, second = NS.OptionsRows.TabKey(NS.BLOCKS[1]), NS.OptionsRows.TabKey(NS.BLOCKS[2])
    withPage(L["Rows"], "rows", first, function(ctx)
        local list = List.For(ctx, "rows")
        local old = list.holder
        assertTrue(clickTab(ctx, second), "the strip's second tab clicked")
        local now = list.holder
        assertTrue(now ~= nil and now ~= old and onScroll(ctx, now), "a new holder on the page")
        if not old.__released then aceGUI():Release(old) end
        assertTrue(list.pool.parent == (now.content or now.frame), "the list stays on the new holder")
        assertEqual(list.holder, now, "and the page's holder is the new one")
    end)
end)
