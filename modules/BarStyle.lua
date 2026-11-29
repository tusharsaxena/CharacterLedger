local addonName, NS = ...
-- modules/BarStyle.lua — Character Ledger's settings for its data bars, resolved into a style for
-- LibKa0s-Widgets-1.0's Bar (LibKa0s#80, AD-80-SM). The bar itself is the library's: the skill and
-- stat rows, the detached blocks, the row tooltip, the Journal and the broker tooltip draw
-- `NS.Widgets.Bar(parent, NS.BarStyle.Opts(styleKey))` (or `AcquireBar` / `ReleaseBars` from a pool).
-- What stays here is what the library leaves to its host: the profile reads (Bars page), the class
-- color, the threshold switches and the tooltip line heights.
--
-- Per-surface looks (GitHub issue #1): two axes. The kind (styleKey "row" | "compact" | "tooltip" |
-- "mini") decides the geometry, the height and showText; the surface ("main" | "detached" |
-- "rowTooltip" | "broker" | "journal") decides the look table, through NS.Look. A surface left out
-- defaults to the kind's (Look.KIND_SURFACE), or to "main" where there is no kind, so a caller not
-- yet passing one draws as before. Sizes and bars.markersTooltip are always profile.bars'.
--
-- Interface:
--   NS.Look.SURFACES / .KIND_SURFACE             the five surfaces; a kind's default surface
--   NS.Look.Linked(surface) -> bool              true for main, nil or an unknown surface, else the
--                                                surface's Link to Main window (`linked ~= false`)
--   NS.Look.Bars(surface) / .Icons(surface)      the look table the surface draws with: main's
--                                                (profile.bars / .icons) while linked, its own
--                                                (profile.surfaces[s].bars / .icons) otherwise
--   NS.BarStyle.Resolve(styleKey, surface) -> style   a W.BarStyle table
--   NS.BarStyle.Opts(styleKey, surface) -> opts  { owner = this addon, style = Resolve(...) }
--   NS.BarStyle.Color(v) -> color                a style slot (a token name or a color) as a color
--   NS.BarStyle.PlayerColor(key, token, surface) / .Swatch(key, token, classKey, surface) -> color
--   NS.BarStyle.ShowMarkers(styleKey, surface) / .TooltipRowHeight(styleKey)
--   NS.BarStyle.TierColors(surface) -> bool / .TierColor(category, tier, surface) -> color | nil
--
-- The colors that follow the skin are handed over as token NAMES (`cl.barFill`, `cl.bonusTemp`, ...),
-- so the widget resolves them against this addon's skin owner at paint time and a skin switch
-- repaints every bar with no call from here. The player's own picks (a swatch off its skin
-- companion, a class color) are handed over as colors. The bonus slots are remapped onto this
-- addon's owner tokens: `bonusTemp = "cl.bonusTemp"`, `bonusPerm = "cl.bonusPerm"`.

NS.Look = {}
local Look = NS.Look
Look.SURFACES     = { "main", "detached", "rowTooltip", "broker", "journal" }
Look.KIND_SURFACE = { row = "main", compact = "detached", tooltip = "rowTooltip", mini = "broker" }

local function prof() return (NS.db and NS.db.profile) or NS.defaults.profile end

--- true for "main", nil or an unknown surface; else the surface's switch (`~= false`).
function Look.Linked(s)
    if s == nil or s == "main" then return true end
    local all = prof().surfaces
    local t = type(all) == "table" and all[s]
    return not (type(t) == "table" and t.linked == false)
end

--- The look table the surface draws with: main's while linked, the surface's own otherwise. A whole
--- table, never a per-key merge: AceDB's defaults make the surface's table complete.
function Look.Bars(s)
    if Look.Linked(s) then return prof().bars end
    return prof().surfaces[s].bars
end

--- The icons look: the surface's own while unlinked; rowTooltip and journal have none, so main's.
function Look.Icons(s)
    local own = not Look.Linked(s) and prof().surfaces[s].icons
    return own or prof().icons
end

NS.BarStyle = {}
local BS = NS.BarStyle

-- The sizes (and bars.markersTooltip), never a look key: always the profile's own bars.
local function profileBars() return prof().bars end

--- A style slot as a color: a table as given, a token name through the skin (NS.SkinColor).
function BS.Color(v)
    if type(v) == "table" then return v end
    if type(v) == "string" then return NS.SkinColor(v) end
    return nil
end

--- A player color (the surface's colors[key], main's for none) unless the colors follow the skin,
--- then `token`'s color.
function BS.PlayerColor(key, token, surface)
    local colors = Look.Bars(surface or "main").colors
    if colors.fromSkin or type(colors[key]) ~= "table" then return NS.SkinColor(token) end
    return colors[key]
end

--- A composed swatch (options-ui-§16/§17): the class color while `classKey` is on, else the skin's
--- `token` while `<key>FromSkin` is on, else the stored `key` (FB-SM-02: class first). Read off the
--- surface's look (main's for none).
function BS.Swatch(key, token, classKey, surface)
    local p = Look.Bars(surface or "main")
    local class = NS.ClassFirst(p[key], p[classKey])
    if class then return class end
    if p[key .. "FromSkin"] ~= false or type(p[key]) ~= "table" then return NS.SkinColor(token) end
    return NS.WithClassColor(p[key], p[classKey])
end

-- The same two, for the widget's style: the token NAME while the slot follows the skin. `p` is the
-- resolved look table (Look.Bars), threaded through by Resolve.
local function playerSlot(p, key, token)
    local colors = p.colors
    if colors.fromSkin or type(colors[key]) ~= "table" then return token end
    return colors[key]
end

local function swatchSlot(p, key, token, classKey)
    local class = NS.ClassFirst(p[key], p[classKey])
    if class then return class end
    if p[key .. "FromSkin"] ~= false or type(p[key]) ~= "table" then return token end
    return NS.WithClassColor(p[key], p[classKey])
end

--- What the border draws: show, style, size, through the skin's bar border while its companion is
--- on (S.BarBorder), else the stored three. skinning-§6: a skin that states a real bar border style
--- wins over Show border while the companion is on, and the host never gates the stored toggle
--- ahead of the call (nor after it). Under a skin's None (Ka0s Default, WoW Forever) Show border
--- off is off; under a real style the companion off hands it back (feedback round 2, FB-10). The
--- style companion defaults OFF here (the owner's named override, skinning-§9), so Show border off
--- is off under every skin until the player opts into the skin's border.
local function border(p)
    local show, style, size = p.border == true, p.borderStyle or "Solid", tonumber(p.borderSize) or 1
    local S = NS.Skin
    if S.IsEnabled() and S.BarBorder then
        local st, sh, sz = S.BarBorder(style, show, size, p.borderStyleFromSkin == true)
        if st ~= nil then style, show, size = st, sh, sz end
    end
    if style == "None" or (tonumber(size) or 0) <= 0 then show = false end
    return { show = show and true or false, style = style, size = tonumber(size) or 1,
             color = swatchSlot(p, "borderColor", "cl.barBorder", "useClassColorBorder") }
end

local function font(p)
    return {
        size = p.fontSize, flags = p.fontFlags, shadow = p.fontShadow,
        shadowFromSkin = p.fontShadowFromSkin ~= false,
        face = p.fontFromSkin == false and NS.Chrome.Media("font", p.font) or nil,
        fromSkin = p.fontFromSkin ~= false,
    }
end

-- A detached block's compact bar is as tall as the main window's (the owner's ruling, feedback
-- round 2: no separate Detached bar height). The Journal's mini bars have their own height (#1,
-- schemaVersion 20); every other mini bar is the LDB tooltip's.
local HEIGHT_KEY = { row = "height", compact = "height", tooltip = "tooltipHeight", mini = "miniHeight" }
local function heightKey(styleKey, surface)
    if styleKey == "mini" and surface == "journal" then return "journalHeight" end
    return HEIGHT_KEY[styleKey]
end

--- The height of one tooltip line carrying a bar: the stored row height `rowKey`, never shorter
--- than the bar `barKey` it carries. "tooltip" (the row tooltip) or "mini" (the LDB tooltip).
local ROW_KEY = { tooltip = { "tooltipRowHeight", "tooltipHeight" }, mini = { "brokerRowHeight", "miniHeight" } }
function BS.TooltipRowHeight(styleKey)
    local k, p = ROW_KEY[styleKey] or ROW_KEY.mini, profileBars()
    return math.max(tonumber(p[k[1]]) or 14, tonumber(p[k[2]]) or 0)
end

--- Whether a `styleKey` bar draws a stat's threshold markers (owner feedback round 6, R6-4): the row
--- tooltip's bar follows Bars > Main window > Marks > Thresholds in the row tooltip (on by default) whatever its
--- switch says, every other bar its surface's Thresholds in the window (off by default).
function BS.ShowMarkers(styleKey, surface)
    surface = surface or Look.KIND_SURFACE[styleKey] or "main"
    if surface == "rowTooltip" then return profileBars().markersTooltip ~= false end
    return Look.Bars(surface).markersWindow == true
end

--- Whether Rank tier colors draws (a Bars tab's Marks, on, and Color mode By category, feedback round 2):
--- the bars' tier segments, and the trainer popup's rank headings (GitHub issue #4, I4a). Read off
--- the surface's look (main's for none).
function BS.TierColors(surface)
    local p = Look.Bars(surface or "main")
    return p.tierColors == true and (p.colorMode or "category") == "category"
end

--- Rank tier `tier`'s shade of `category`'s color (the bar segment's: W.BarShade over the category
--- color, the player's palette or the skin's cl.cat.<category>), or nil while Rank tier colors does
--- not draw. Read at call time, so it follows a Bars-page write and a skin switch.
function BS.TierColor(category, tier, surface)
    if not BS.TierColors(surface) or type(tier) ~= "number" then return nil end
    local base = BS.PlayerColor(category, "cl.cat." .. category, surface)
    return type(base) == "table" and NS.Widgets.BarShade(base, tier) or nil
end

--- The style one kind of bar draws with on `surface` (the kind's default surface for none): the
--- profile's sizes, the surface's look (switches, media and colors, NS.Look), each following the
--- skin where its companion says so, as a W.BarStyle table (it carries `key`, so
--- `bar:ApplyStyle` takes it whole). The border is decided here, so `border` is false while none
--- draws (false: the widget's own default would be `bar.border`); `borderFromSkin` stays off for the widget, which would only decide it again.
function BS.Resolve(styleKey, surface)
    styleKey = HEIGHT_KEY[styleKey] and styleKey or "row"
    surface = surface or Look.KIND_SURFACE[styleKey]
    local sizes, p = profileBars(), Look.Bars(surface)
    local edge = border(p)
    return NS.Widgets.BarStyle(styleKey, {
        height = sizes[heightKey(styleKey, surface)] or sizes.height,
        fill = "cl.barFill",
        bg = swatchSlot(p, "bgColor", "cl.barBg", "useClassColorBg"),
        border = edge.show and edge.color or false, borderShow = edge.show,
        borderStyle = edge.style, borderSize = edge.size, borderFromSkin = false,
        marker = "cl.marker", spark = p.spark and "cl.spark" or false,
        -- Rank tier colors works under Color mode By category alone (feedback round 2): the
        -- widget's segments, one shade per rank tier (W.BAR.SHADE).
        segmented = BS.TierColors(surface),
        text = swatchSlot(p, "fontColor", "cl.barText", "useClassColorFont"), timer = "cl.timer",
        bonusTemp = playerSlot(p, "bonusTemp", "cl.bonusTemp"),
        bonusPerm = playerSlot(p, "bonusPerm", "cl.bonusPerm"),
        -- The LibSharedMedia key: the widget fetches it, and an unknown one draws the skin's texture.
        texture = p.barTextureFromSkin == false and p.barTexture or nil,
        alpha = tonumber(p.barAlpha) or 1,
        font = font(p), fontSize = p.fontSize, textAnchor = p.textAnchor or "CENTER",
        reverse = p.fillDirection == "RIGHT",   -- fills from the right edge (Bars > Fill direction)
        template = p.textTemplate,
        showText = styleKey ~= "mini" and styleKey ~= "tooltip",
        showMarkers = BS.ShowMarkers(styleKey, surface), showTimer = p.timer ~= false,
    })
end

--- The widget's opts for one kind of bar on `surface`: this addon's skin owner and the resolved style.
function BS.Opts(styleKey, surface) return { owner = addonName, style = BS.Resolve(styleKey, surface) } end
