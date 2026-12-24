local old = rawget(_G, "VegaBO1MapSelect")
if old then
    old.enabled = false
    for _, hook in ipairs(old.hooks or {}) do
        if hook.object[hook.key] == hook.wrapper then pcall(function() hook.object[hook.key] = hook.original end) end
    end
end
local S = {enabled = true, building = false}
rawset(_G, "VegaBO1MapSelect", S)
local function index(t, k) return t[k] end
local HK = {}
local function hindex(t, h, k)
    local hk = HK[k]
    if hk == nil then hk = h(k); if type(k) == "string" then HK[k] = hk end end
    return t[hk]
end
local function get(t, k)
    if not t then return end
    local ok, v = pcall(index, t, k)
    if ok and v ~= nil then return v end
    local h = rawget(_G, "xhash")
    if type(h) == "function" then
        ok, v = pcall(hindex, t, h, k)
        if ok then return v end
    end
end
local function call(t, k, ...)
    local f = get(t, k)
    if type(f) == "function" then return f(t, ...) end
end
local function inFrontend()
    local f = get(rawget(_G, "Engine"), "InFrontend")
    if type(f) ~= "function" then return false end
    local ok, result = pcall(f)
    return ok and result == true
end
local function gameLoading()
    local f = get(get(rawget(_G, "LUI"), "LoadingScreenManager"), "IsGameLoading")
    if type(f) ~= "function" then return false end
    local ok, result = pcall(f)
    return ok and result == true
end
local function active() return S.enabled and inFrontend() and not gameLoading() end
local function safe(f)
    return function(...)
        local ok, result = pcall(f, ...)
        return ok and result or nil
    end
end
local function nativeEndgame()
    local check = get(rawget(_G, "GameModesUtils"), "isactivegamemodeob")
    if type(check) ~= "function" then return false end
    local ok, active = pcall(check)
    return ok and active == true
end
local NAMES = {}
local function isName(v, n)
    local k = NAMES[n]
    if k == nil then
        local h = rawget(_G, "xhash")
        k = { low = n:lower() }
        if type(h) == "function" then k.h1, k.h2 = h(n), h(k.low) end
        NAMES[n] = k
    end
    if v == n then return true end
    if k.h1 ~= nil and (v == k.h1 or v == k.h2) then return true end
    return tostring(v):lower() == k.low
end
local function pos(e, x, y, w, h)
    call(e, "SetAnchorsAndPosition", 0, 1, 0, 1, x, x+w, y, y+h)
end
local function make(kind)
    local f = get(get(rawget(_G, "LUI"), kind), "new")
    if type(f) == "function" then return f() end
end
local function value(node, c) local result = call(node, "GetValue", c); return result end
local function localized(v)
    if v == nil then return "" end
    local f = get(rawget(_G, "Engine"), "Localize")
    if type(f) == "function" then local ok, r = pcall(f, v); if ok and r then return tostring(r) end end
    return tostring(v)
end
local materials = {}
local function material(name)
    if name == nil or name == "" then return end
    if materials[name] then return materials[name] end
    local register, hash = rawget(_G, "RegisterMaterial"), rawget(_G, "xhashasset")
    if type(register) ~= "function" then return end
    local result = register(type(name)=="string" and type(hash)=="function" and hash(name) or name)
    if result then materials[name] = result end
    return result
end
local function image(e, name)
    if name == nil or name == "" then call(e, "SetAlpha", 0); return end
    local mat = material(name)
    if mat then call(e, "setImage", mat, 0) else call(e, "setImageByName", name) end
    call(e, "SetAlpha", 1)
end
local function text(menu, id, x, y, w, h, size, align)
    local e = make("UIText")
    if not e then return end
    e.id = id
    pos(e, x, y, w, h)
    local fonts = rawget(_G, "FONT_HANDLE")
    local font = get(fonts, "PrimaryRegular") or get(fonts, "Primary")
    if font then call(e, "SetFont", font) end
    call(e, "SetFontSize", size * (rawget(_G, "_PT") or 1))
    call(e, "SetRGB", 0xffffff)
    call(e, "SetAlignment", align or 0)
    call(e, "SetWordWrap", true)
    call(e, "SetHandleMouse", false)
    call(e, "setPriority", 202)
    call(menu, "addElement", e)
    return e
end
local THEMES = {
    {id="blue", label="MAIN BACKGROUND", image="vega_bo1_map_select_blue", color=0x9c65ff},
}
local PANEL_COLOURS = {
    {id="original", label="ORIGINAL"},
    {id="purple", label="PURPLE", hue=0.75, rgb=0x9c65ff},
    {id="blue", label="BLUE", hue=0.62, rgb=0x5b8fff},
    {id="cyan", label="CYAN", hue=0.50, rgb=0x49dbe8},
    {id="green", label="GREEN", hue=0.33, rgb=0x68df88},
    {id="orange", label="ORANGE", hue=0.08, rgb=0xffa252},
    {id="red", label="RED", hue=0.00, rgb=0xee5f63},
}
local function panelColour()
    local read = get(rawget(_G, "BO7ZMMenuBackground"), "storeGet")
    local saved = type(read)=="function" and read("mapselectcolour") or S.colourId
    for _, colour in ipairs(PANEL_COLOURS) do if colour.id==saved then return colour end end
    return PANEL_COLOURS[1]
end
local function theme()
    local vega = rawget(_G, "BO7ZMMenuBackground")
    local read = get(vega, "storeGet")
    local saved = type(read)=="function" and read("mapselecttheme") or S.themeId
    for _, item in ipairs(THEMES) do if item.id==saved then return item end end
    return THEMES[1]
end
local function styleButton(button)
    local label = get(button, "Label")
    if not label then return end
    for _, id in ipairs({"TileButtonBase", "TileButtonBorder", "DisabledFocus", "lockedmessage", "lockedmessageicon"}) do
        call(get(button, id), "SetAlpha", 0)
    end
    call(label, "SetAlpha", 1)
    if button.vegaBO1Rgb ~= S.rowRgb and get(button, "vegaBO1Highlight") then
        button.vegaBO1Rgb = S.rowRgb
        call(button.vegaBO1Highlight, "SetRGB", S.rowRgb or theme().color)
    end
    if button.vegaBO1Styled then return end
    button.vegaBO1Styled = true
    call(button, "SetAnchorsAndPosition", 0, 0, 0, 1, 0, 0, 0, 34)
    if call(label, "getParent") == button then
        local child, count = call(button, "getFirstChild"), 0
        while child and count < 40 do
            if child ~= label then call(child, "SetAlpha", 0) end
            child = call(child, "getNextSibling"); count = count + 1
        end
    end
    call(label, "SetAnchorsAndPosition", 0, 0, 0, 0, 24, -12, 3, -3)
    call(label, "SetFontSize", 28 * (rawget(_G, "_PT") or 1))
    call(label, "SetMinFontSize", 20 * (rawget(_G, "_PT") or 1))
    call(label, "SetRGB", 0xffffff)
    call(label, "SetWordWrap", false)
    local bar = make("UIImage")
    if bar then
        bar.id = "VegaMapRowBar"
        call(bar, "SetAnchorsAndPosition", 0, 0, 0, 0, 0, 0, 0, 0)
        call(bar, "SetRGB", 0x07070f)
        call(bar, "SetAlpha", 0.6)
        call(bar, "SetHandleMouse", false)
        call(bar, "addElementBefore", label)
    end
    if not get(button, "vegaBO1Highlight") then
        local strip = make("UIImage")
        if strip then
            strip.id = "VegaMapRowHighlight"
            call(strip, "SetAnchorsAndPosition", 0, 0, 0, 0, 0, 0, 0, 0)
            call(strip, "SetRGB", panelColour().rgb or theme().color)
            call(strip, "SetAlpha", 0)
            call(strip, "SetHandleMouse", false)
            call(strip, "addElementBefore", label)
            button.vegaBO1Highlight = strip
            local function focus(on)
                return safe(function()
                    if not S.enabled or nativeEndgame() then return end
                    button.vegaBO1Focused = on
                    call(strip, "SetAlpha", on and 0.55 or 0)
                end)
            end
            call(button, "addEventHandler", "button_over", focus(true))
            call(button, "addEventHandler", "active", focus(true))
            call(button, "addEventHandler", "button_up", focus(false))
            call(button, "addEventHandler", "inactive", focus(false))
        end
    end
end
local function walk(node, depth)
    if not node or depth > 7 then return end
    if isName(get(node, "id"), "ZMMenuButton") or isName(get(node, "id"), "MapSelectionButton") or (depth > 0 and get(node, "Label")) then styleButton(node); return end
    local child = call(node, "getFirstChild")
    local count = 0
    while child and count < 100 do walk(child, depth+1); child = call(child, "getNextSibling"); count = count+1 end
end
local function partySlots(node, grid, index, depth)
    if not node or depth > 8 then return index end
    if get(node, "Label") then
        local parent = call(node, "getParent")
        local offset, steps = 0, 0
        while parent and parent ~= grid and steps < 8 do
            local rect = call(parent, "GetAnchorsAndPosition")
            if type(rect)=="table" then offset = offset + (tonumber(rect.top) or 0) end
            parent = call(parent, "getParent")
            steps = steps + 1
        end
        pos(node, 0, index * 42 - offset, 449, 34)
        return index + 1
    end
    local child = call(node, "getFirstChild")
    local visited = 0
    while child and visited < 32 do
        index = partySlots(child, grid, index, depth+1)
        child = call(child, "getNextSibling")
        visited = visited + 1
    end
    return index
end
local MAP_IDS = {
    ["ASTRA MALORUM"]="zm_sat_ruby", ["ASHES OF THE DAMNED"]="zm_sat_firefly",
    ["PARADOX JUNCTION"]="zm_sat_mantis", ["TOTENREICH"]="zm_sat_locust",
    ["KOWAKUJO"]="zm_sat_hornet", ["KOWAKUJ\197\140"]="zm_sat_hornet",
    ["KOWAKUJ\197\141"]="zm_sat_hornet", ["REX INFERNUS"]="zm_sat_scarab",
}
local SURVIVAL_IMAGES = {
    FARM="sat_ui_menu_loading_firefly_farm_bg",
    EXIT115="sat_ui_menu_loading_firefly_exit115_bg",
    ZARYA="sat_ui_menu_loading_firefly_launchpad_bg",
    COSMODROME="sat_ui_menu_loading_firefly_launchpad_bg",
    LAUNCHPAD="sat_ui_menu_loading_firefly_launchpad_bg",
    ASHWOOD="sat_ui_menu_loading_firefly_ashwood_bg",
    MARS="sat_ui_menu_loading_ruby_temple_bg",
    NUKETOWN="sat_ui_menu_loading_mantis_future_bg",
    FUTURE="sat_ui_menu_loading_mantis_future_bg",
    EIDSKALLEN="sat_ui_menu_loading_locust_lighthouse_bg",
    LIGHTHOUSE="sat_ui_menu_loading_locust_lighthouse_bg",
    TENSHU="sat_ui_menu_loading_hornet_tenshu_bg",
}
local function survivalPreview(title)
    if MAP_IDS[title:upper()] then return end
    local key = title:upper():gsub("[^%w]", "")
    for token, name in pairs(SURVIVAL_IMAGES) do
        if key:find(token, 1, true) then return name end
    end
end
local function previewFor(title, row, c)
    local maps = rawget(_G, "BO7MenuMapImages") or {}
    if maps[title:upper()] then return maps[title:upper()] end
    local survival = survivalPreview(title)
    if survival then return survival end
    local panelMaps = get(row, "info_panel_maps")
    local count = math.min(tonumber(value(get(panelMaps, "count"), c)) or 0, 16)
    for i=1,count do
        local entry = get(panelMaps, i)
        local entryName = localized(value(get(entry, "name"), c)):upper()
        if count == 1 or entryName == title:upper() then
            local result = value(get(entry, "image"), c)
            local hash = tostring(result or ""):lower()
            if result and result ~= "" and not hash:find("0000000000000000", 1, true) then return result end
        end
    end
    local ref = value(get(row, "map_ref"), c)
    if not ref or ref == "" then ref = MAP_IDS[title:upper()] end
    if not ref or ref == "" then return end
    local bundleLookup = get(rawget(_G, "Game"), "getmapinfobundle")
    if type(bundleLookup)=="function" then
        local ok, bundle = pcall(bundleLookup, ref)
        if ok and bundle then
            local result = get(bundle, "previewimage") or get(bundle, "loadingimagename")
            if result and result ~= "" then return result end
        end
    end
    local lookup = get(rawget(_G, "MapInfo"), "getloadingimagename")
    if type(lookup) == "function" then
        local ok, result = pcall(lookup, ref, "")
        if ok and result ~= nil and result ~= "" then return result end
    end
    local lookupMP = get(rawget(_G, "MP"), "getmapimage")
    if type(lookupMP) == "function" then
        local ok, result = pcall(lookupMP, ref, false)
        if ok and result ~= nil and result ~= "" and result ~= "loading_mp_generic_bg" then return result end
    end
end
local refresh
local function update(menu, c)
    if not active() or nativeEndgame() then return end
    local data = get(menu, "vegaBO1Map")
    if not data or data.pocActive then return end
    for _, id in ipairs({"MenuTitle", "gradient", "Darkener", "subheaderline", "subheader", "breadcrumb", "clockicon", "playlistchallenges", "helperbar", "infoPanel"}) do
        call(get(menu, id), "SetAlpha", 0)
        call(get(menu, id), "SetHandleMouse", false)
    end
    if data.isParty then
        local helper = get(menu, "helperbar")
        pos(helper, 90, 1036, 1740, 42)
        call(helper, "setPriority", 205)
        call(helper, "SetAlpha", 1)
        call(helper, "SetHandleMouse", true)
        local grid = get(menu, "PartyGrid")
        pos(grid, 353, 258, 449, 466)
        call(grid, "setUseStencil", false)
        if grid then
            local hash = rawget(_G, "xhash")
            for key, v in pairs({_rowHeight=64, _columnWidth=449, _spacingY=-22}) do
                grid[key] = v
                if type(hash)=="function" then grid[hash(key)] = v end
            end
            if data.partySpacingGrid ~= grid then
                call(grid, "SetRowSpacing", -22)
                data.partySpacingGrid = grid
            end
        end
        call(grid, "setPriority", 201)
        walk(grid, 0)
        partySlots(grid, grid, 0, 0)
    end
    local list = get(menu, "MapList")
    if list then
        local grid = get(list, "MapList")
        if data.placedList ~= list then
            data.placedList = list
            pos(list, 353, 258, 449, 466)
            call(list, "setPriority", 201)
            pos(grid, 0, 0, 449, 466)
        end
        call(get(list, "maplistscrollbar"), "SetAlpha", 0)
        call(get(list, "mapscounter"), "SetAlpha", 0)
        walk(grid, 0)
    end
    refresh(menu, c)
end
refresh = function(menu, c, focusedRow, focusedMapRow)
    if not S.enabled or nativeEndgame() then return end
    local data = get(menu, "vegaBO1Map")
    if not data then return end
    local lobby = get(get(rawget(_G, "_DataSources"), "frontend"), "LOBBY")
    local row = focusedRow or value(get(lobby, "playlist_buttons_focus_item"), c)
    local mapRow = not data.isParty and (focusedMapRow or value(get(lobby, "maplist_buttons_focus_item"), c)) or nil
    local title = localized(value(get(mapRow, "Label"), c))
    if title == "" then title = localized(value(get(row, "Label"), c)) end
    title = title:gsub("^[^%w]+", "")
    local description = localized(value(get(row, "description"), c))
    if data.previewShown and title == data.lastTitle and description == data.lastDescription then return end
    data.lastTitle, data.lastDescription = title, description
    call(data.title, "setText", title)
    call(data.description, "setText", description)
    call(menu, "RemoveEventTimer", "vega_bo1_map_preview")
    call(menu, "CreateEventTimer", "vega_bo1_map_preview", 180, {immediate=false, callbackFunc=safe(function()
        call(menu, "RemoveEventTimer", "vega_bo1_map_preview")
        if not S.enabled then return end
        local preview
        if data.isParty then
            preview = value(get(row, "background"), c) or value(get(row, "image"), c)
        else preview = previewFor(title, row, c) end
        local key = tostring(title) .. ":" .. tostring(preview)
        if key == data.previewKey then return end
        data.previewKey = key
        data.streamNames = data.streamNames or {}
        if preview and not data.streamNames[preview] then
            data.streamNames[preview] = true
            local mats = {}
            for name in pairs(data.streamNames) do local mat = material(name); if mat then mats[#mats+1]=mat end end
            call(data.streamer, "SetupImageTableStreamer", mats, false, false)
        end
        image(data.preview, preview)
        data.previewShown = preview ~= nil
    end)})
end
function S.decorate(menu, c)
    if not active() or nativeEndgame() or get(menu, "vegaBO1Map") then return end
    local background = make("UIImage")
    if not background then return end
    background.id = "VegaBO1MapBackground"
    call(background, "SetAnchorsAndPosition", 0, 0, 0, 0, 0, 0, 0, 0)
    call(background, "setPriority", 200)
    call(background, "SetHandleMouse", false)
    image(background, "vega_bo1_map_select_blue")
    call(menu, "addElement", background)
    local data = {background = background, isParty = isName(get(menu, "id"), "ZMMatchSettings")}
    menu.vegaBO1Map = data
    data.title = text(menu, "VegaMapTitle", 928, 262, 603, 48, 32, 1)
    data.preview = make("UIImage")
    if data.preview then
        data.preview.id = "VegaMapPreview"
        pos(data.preview, 928, 332, 603, 437)
        call(data.preview, "SetFixedAspectRatioImage", true)
        local fitting = get(get(rawget(_G, "Enum"), "luiimagefittingtype"), "Fit")
        if fitting ~= nil then call(data.preview, "SetAspectRatioType", fitting) end
        call(data.preview, "SetFixedAspectRatioImageNoTile", true)
        call(data.preview, "SetHandleMouse", false)
        call(data.preview, "setPriority", 202)
        call(menu, "addElement", data.preview)
        call(data.preview, "SetAlpha", 0)
    end
    data.description = text(menu, "VegaMapDescription", 928, 790, 603, 110, 25, 1)
    local button = make("UIButton")
    if button then
        button.id = "VegaMapBack"
        pos(button, 353, 975, 74, 44)
        call(button, "setPriority", 203)
        call(button, "registerEventHandler", "button_action", safe(function()
            local leave = get(rawget(_G, "MenuNavigator"), "leaveMenu")
            if type(leave) == "function" then leave(c) end
            local pop = get(rawget(_G, "Lobby"), "popbreadcrumbinfo")
            if type(pop) == "function" then pop() end
            return true
        end))
        call(menu, "addElement", button)
        data.back = button
    end
    data.streamer = make("UIElement")
    if data.streamer then
        data.streamer.id = "VegaMapPreviewStreamer"
        call(menu, "addElement", data.streamer)
    end
    data.streamNames = {}
    local warm = safe(function()
        for _, name in pairs(SURVIVAL_IMAGES) do data.streamNames[name] = true end
        for title in pairs(MAP_IDS) do
            local name = previewFor(title, nil, c)
            if name then data.streamNames[name] = true end
        end
        local lobby = get(get(rawget(_G, "_DataSources"), "frontend"), "LOBBY")
        local rows = get(lobby, "playlist_buttons")
        local count = math.min(tonumber(value(get(rows, "count"), c)) or 0, 128)
        for i=1,count do
            local row = get(rows, i)
            local title = localized(value(get(row, "Label"), c)):gsub("^[^%w]+", "")
            local name = previewFor(title, row, c)
            if name then data.streamNames[name] = true end
        end
        local mats = {}
        for name in pairs(data.streamNames) do local mat = material(name); if mat then mats[#mats+1]=mat end end
        call(data.streamer, "SetupImageTableStreamer", mats, false, false)
    end)
    warm()
    local lobby = get(get(rawget(_G, "_DataSources"), "frontend"), "LOBBY")
    if not data.isParty then
        local panel = get(menu, "breadcrumb")
        local stub = make("UIElement")
        if panel and stub then
            call(panel, "closeTree"); call(panel, "RemoveFromParent")
            stub.id = "breadcrumb"
            call(menu, "addElement", stub)
            menu.breadcrumb = stub
            local h = rawget(_G, "xhash")
            if type(h)=="function" then pcall(function() menu[h("breadcrumb")] = stub end) end
        end
    end
    call(get(lobby, "playlist_buttons_focus_item"), "AddSubscriber", menu, c, safe(function() refresh(menu, c) end))
    call(get(lobby, data.isParty and "playlist_buttons_focus_index" or "maplist_buttons_focus_index"), "AddSubscriber", menu, c, safe(function(index)
        refresh(menu, c, get(get(lobby, data.isParty and "playlist_party_buttons" or "playlist_buttons"), index), not data.isParty and get(get(lobby, "maplist_buttons"), index) or nil)
    end))
    call(get(get(lobby, "playlist_buttons"), "count"), "AddSubscriber", menu, c, warm)
    local function applyTheme()
        local chosen = theme()
        local colour = panelColour()
        S.rowRgb = colour.rgb or chosen.color
        image(data.background, colour.rgb and "vega_bo1_map_select_black" or chosen.image)
        call(data.background, "SetHueShift", false)
        call(data.background, "SetHueValue", 0)
        call(data.background, "SetRGB", colour.rgb or 0xffffff)
        call(data.colourLabel, "setText", "PANEL COLOUR: " .. colour.label .. "  [RB]")
        call(data.backLabel, "SetAlpha", (chosen.id~="classic" or colour.rgb ~= nil) and 1 or 0)
        safe(update)(menu, c)
    end
    local function cycleColour(delta)
        local current, index = panelColour(), 1
        for i, colour in ipairs(PANEL_COLOURS) do if colour.id==current.id then index=i; break end end
        local chosen = PANEL_COLOURS[((index - 1 + (delta or 1)) % #PANEL_COLOURS)+1]
        S.colourId = chosen.id
        local save = get(rawget(_G, "BO7ZMMenuBackground"), "storeSet")
        if type(save)=="function" then save("mapselectcolour", chosen.id) end
        applyTheme()
    end
    local function themeButton(id, x, width, label, action)
        local e = make("UIButton")
        if not e then return end
        e.id = id
        pos(e, x, 988, width, 44)
        call(e, "setPriority", 203)
        local fill = make("UIImage")
        if fill then
            call(fill, "SetAnchorsAndPosition", 0, 0, 0, 0, 0, 0, 0, 0)
            call(fill, "SetRGB", 0x17121e); call(fill, "SetAlpha", 0.9)
            call(fill, "SetHandleMouse", false); call(e, "addElement", fill)
        end
        local function edge(ex, ey, ew, eh, rgb)
            local img = make("UIImage")
            if not img then return end
            pos(img, ex, ey, ew, eh)
            call(img, "SetRGB", rgb); call(img, "SetHandleMouse", false); call(e, "addElement", img)
        end
        edge(0, 0, width, 1, 0x383b41); edge(0, 43, width, 1, 0x383b41)
        edge(0, 0, 1, 44, 0x383b41); edge(width - 1, 0, 1, 44, 0x383b41)
        edge(0, 0, math.min(40, width), 3, 0x4a4d55)
        call(e, "registerEventHandler", "button_action", safe(function() action(); return true end))
        call(menu, "addElement", e)
        local caption = text(menu, id.."Label", x+6, 993, width-12, 28, 20, 1)
        call(caption, "setPriority", 204); call(caption, "setText", label)
        return caption
    end
    themeButton("VegaMapColourPrevious", 1108, 44, "<", function() cycleColour(-1) end)
    data.colourLabel = themeButton("VegaMapPanelColour", 1156, 404, "", function() cycleColour(1) end)
    themeButton("VegaMapColourNext", 1564, 44, ">", function() cycleColour(1) end)
    call(menu, "AddGamepadEventCallback", "button_shoulderr", safe(function() cycleColour(1); return true end))
    data.backLabel = text(menu, "VegaMapBackLabel", 353, 980, 74, 36, 26, 1)
    call(data.backLabel, "setText", "Back")
    call(menu, "CreateEventTimer", "vega_bo1_map_watch", 250, {immediate=false, callbackFunc=safe(function()
        if not active() then call(menu, "RemoveEventTimer", "vega_bo1_map_watch"); return end
        update(menu, c)
    end)})
    safe(update)(menu, c)
    safe(applyTheme)()
    local presets=rawget(_G,"VegaPresets")
    if presets then presets.decorateMap(menu,c,data)end
end
local builder = rawget(_G, "MenuBuilder")
local original = get(builder, "buildMenu")
if type(original) == "function" then
    local wrapper = function(name, options, ...)
        if not active() then return original(name, options, ...) end
        if nativeEndgame() then return original(name, options, ...) end
        local target = S.enabled and (isName(name, "ZMMapSelection") or isName(name, "ZMMatchSettings"))
        if target then S.building = true; S.buildingParty = isName(name, "ZMMatchSettings") end
        local okBuild, menu = pcall(original, name, options, ...)
        S.building = false; S.buildingParty = false
        if not okBuild then error(menu, 0) end
        if target and menu then safe(S.decorate)(menu, type(options)=="table" and (options.controller or options.controllerIndex) or 0) end
        return menu
    end
    builder.buildMenu = wrapper
    S.hooks = S.hooks or {}
    S.hooks[#S.hooks + 1] = {object=builder, key="buildMenu", original=original, wrapper=wrapper}
    local h = rawget(_G, "xhash")
    if type(h)=="function" then
        local key = h("buildMenu")
        builder[key] = wrapper
        if key ~= "buildMenu" then S.hooks[#S.hooks + 1] = {object=builder, key=key, original=original, wrapper=wrapper} end
    end
end
local grid = get(rawget(_G, "LUI"), "uigrid2")
local new = get(grid, "new")
if type(new) == "function" then
    local wrapper = function(parent, config, ...)
        if active() and not nativeEndgame() and S.building and type(config)=="table" and type(config.layoutdata)=="table" then
            local copy, layout = {}, {}
            for k,v in pairs(config) do copy[k]=v end
            for k,v in pairs(config.layoutdata) do layout[k]=v end
            layout.elementCount, layout.childspacing = 11, 8
            copy.layoutdata = layout
            config = copy
        end
        return new(parent, config, ...)
    end
    grid.new = wrapper
    S.hooks = S.hooks or {}
    S.hooks[#S.hooks + 1] = {object=grid, key="new", original=new, wrapper=wrapper}
    local h = rawget(_G, "xhash")
    if type(h)=="function" then
        local key = h("new")
        grid[key]=wrapper
        if key ~= "new" then S.hooks[#S.hooks + 1] = {object=grid, key=key, original=new, wrapper=wrapper} end
    end
end
