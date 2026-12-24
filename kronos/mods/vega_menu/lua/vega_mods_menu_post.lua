local previous = rawget(_G, "VegaModsMenu")
if previous and previous.panel then pcall(function() previous.panel:closeTree() end) end
if previous and previous.hidden then for _, h in ipairs(previous.hidden) do pcall(function() h[1]:SetAlpha(h[2]) end) end end
local S = { page = 1 }
rawset(_G, "VegaModsMenu", S)
local H = rawget(_G, "xhash")
local function index(t, k) return t[k] end
local function hindex(t, k) return t[H(k)] end
local function get(t, key)
    if t == nil then return nil end
    local ok, value = pcall(index, t, key)
    if ok and value ~= nil then return value end
    if type(H) == "function" then
        ok, value = pcall(hindex, t, key)
        if ok then return value end
    end
end
local function call(t, key, ...)
    local f = get(t, key)
    if type(f) == "function" then return f(t, ...) end
end
local function active()
    local frontend = get(rawget(_G, "Engine"), "InFrontend")
    if type(frontend) ~= "function" then return false end
    local ok, result = pcall(frontend)
    if not ok or result ~= true then return false end
    local loading = get(get(rawget(_G, "LUI"), "LoadingScreenManager"), "IsGameLoading")
    if type(loading) == "function" then
        local okLoading, isLoading = pcall(loading)
        if okLoading and isLoading == true then return false end
    end
    return true
end
local function make(kind) return get(get(rawget(_G, "LUI"), kind), "new")() end
local function screenWidth()
    local engine = rawget(_G, "Engine")
    local getRoot = get(engine, "GetLuiRoot")
    if type(getRoot) == "function" then
        local okR, rw, rh = pcall(function() local r = getRoot(); return r:getWidth(), r:getHeight() end)
        if okR and tonumber(rw) and tonumber(rh) and tonumber(rh) > 0 then return math.floor(tonumber(rw) * 1080 / tonumber(rh) + 0.5) end
    end
    local ratio, getAspect = nil, get(engine, "GetAspectRatio")
    if type(getAspect) == "function" then
        local ok, value = pcall(getAspect)
        if ok then ratio = tonumber(value) end
    end
    if not ratio then
        local getW, getH = get(engine, "GetDisplayWidth"), get(engine, "GetDisplayHeight")
        if type(getW) == "function" and type(getH) == "function" then
            local okW, w = pcall(getW)
            local okH, h = pcall(getH)
            if okW and okH and tonumber(w) and tonumber(h) and tonumber(h) > 0 then ratio = tonumber(w) / tonumber(h) end
        end
    end
    if not ratio or ratio < 1 or ratio > 5 then ratio = 16 / 9 end
    return math.floor(1080 * ratio + 0.5)
end
local function position(e, x, y, w, h) call(e, "SetAnchorsAndPosition", 0, 1, 0, 1, x, x + w, y, y + h) end
local PT = function(size) return size * (rawget(_G, "_PT") or 1) end
local function text(parent, value, x, y, w, h)
    local t = make("UIText")
    position(t, x, y, w, h)
    call(t, "setText", value)
    call(t, "SetRGB", 0xffffff)
    call(parent, "addElement", t)
    return t
end
local function rect(parent, x, y, w, h, color, alpha)
    local image = make("UIImage")
    position(image, x, y, w, h)
    call(image, "SetRGB", color)
    call(image, "SetAlpha", alpha or 1)
    call(parent, "addElement", image)
    return image
end
local SKIN = { fill = 0x101118, fillAlpha = 0.72, frame = 0x383b41, accent = 0x4a4d55, frameFocus = 0xa47bff, glow = 0x6a2cff,
               bar = 0xa47bff, text = 0xd9dae0, textOn = 0xffffff, off = 0x96999f, warn = 0xffc24a }

local USE_SELECTED_BUTTON_THEME = false
local function gameButton(controller)
    if not USE_SELECTED_BUTTON_THEME then
        local builder = rawget(_G, "MenuBuilder")
        local build = get(builder, "BuildRegisteredType")
        if type(build) == "function" then
            local ok, button = pcall(build, "genericbutton", { controllerIndex = controller })
            if ok and button then return button, true, get(button, "text") end
        end
    end
    return make("UIButton"), false, nil
end
local function skin(button, w, h, native)
    if native then return { element = button, w = w, h = h, native = true } end
    local s = { element = button, w = w, h = h, parts = {}, glow = rect(button, -5, -5, w + 10, h + 10, SKIN.glow, 0) }
    s.fill = rect(button, 0, 0, w, h, SKIN.fill, SKIN.fillAlpha)
    s.bar = rect(button, 0, 0, 3, h, SKIN.bar, 0)
    s.edges = { rect(button, 0, 0, w, 1, SKIN.frame), rect(button, 0, h - 1, w, 1, SKIN.frame),
                rect(button, 0, 0, 1, h, SKIN.frame), rect(button, w - 1, 0, 1, h, SKIN.frame) }
    s.accent = rect(button, 0, 0, math.min(40, w), 3, SKIN.accent)
    s.frame = { s.edges[1], s.edges[2], s.edges[3], s.edges[4], s.accent }
    return s
end
local function paintSkin(s, focused, on, label)
    if s.native then return end
    local theme = rawget(_G, "BO7ZMMenuBackground")
    local paint = get(theme, "paintButton")
    if type(paint) == "function" and label then
        s.text = label
        s.anchor = label
        if pcall(paint, s, focused, on, nil, false) then return end
    end
    call(s.glow, "SetAlpha", focused and 0.35 or 0)
    call(s.bar, "SetAlpha", on and 1 or 0)
    for _, edge in ipairs(s.edges) do call(edge, "SetRGB", focused and SKIN.frameFocus or SKIN.frame) end
    call(s.accent, "SetRGB", focused and SKIN.frameFocus or SKIN.accent)
    if label then call(label, "SetRGB", (focused or on) and SKIN.textOn or SKIN.text) end
end
local function centerText(t) call(t, "SetAlignment", get(get(rawget(_G, "LUI"), "Alignment"), "Center")) end
local function bold(t)
    local fonts = rawget(_G, "FONT_HANDLE")
    local font = get(fonts, "PrimaryBlack") or get(fonts, "PrimaryBold")
    if font then call(t, "SetFont", font) end
    return t
end
local function truthy(v) return v == true or v == 1 or v == "1" or v == "true" or v == "on" or v == "yes" end
local function decodeJson(s)
    local pos = 1
    local value
    local function ws() pos = s:find("[^ \t\r\n]", pos) or #s + 1 end
    local function str()
        local out, i = {}, pos + 1
        while i <= #s do
            local c = s:sub(i, i)
            if c == '"' then pos = i + 1; return table.concat(out) end
            if c == "\\" then
                local n = s:sub(i + 1, i + 1)
                if n == "u" then
                    local code = tonumber(s:sub(i + 2, i + 5), 16) or 63
                    out[#out + 1] = code < 128 and string.char(code) or "?"
                    i = i + 6
                else
                    out[#out + 1] = ({ n = "\n", t = "\t", r = "\r", b = "\b", f = "\f" })[n] or n
                    i = i + 2
                end
            else
                out[#out + 1] = c
                i = i + 1
            end
        end
        error("unterminated string")
    end
    value = function()
        ws()
        local c = s:sub(pos, pos)
        if c == "{" then
            local t = {}
            pos = pos + 1; ws()
            if s:sub(pos, pos) == "}" then pos = pos + 1; return t end
            while true do
                ws()
                if s:sub(pos, pos) ~= '"' then error("key expected at " .. pos) end
                local k = str(); ws()
                if s:sub(pos, pos) ~= ":" then error(": expected at " .. pos) end
                pos = pos + 1
                t[k] = value(); ws()
                local d = s:sub(pos, pos); pos = pos + 1
                if d == "}" then return t end
                if d ~= "," then error(", expected at " .. pos) end
            end
        elseif c == "[" then
            local t = {}
            pos = pos + 1; ws()
            if s:sub(pos, pos) == "]" then pos = pos + 1; return t end
            while true do
                t[#t + 1] = value(); ws()
                local d = s:sub(pos, pos); pos = pos + 1
                if d == "]" then return t end
                if d ~= "," then error(", expected at " .. pos) end
            end
        elseif c == '"' then return str()
        elseif s:sub(pos, pos + 3) == "true" then pos = pos + 4; return true
        elseif s:sub(pos, pos + 4) == "false" then pos = pos + 5; return false
        elseif s:sub(pos, pos + 3) == "null" then pos = pos + 4; return nil
        else
            local num = s:match("^-?[%d%.eE+-]+", pos)
            if not num then error("bad value at " .. pos) end
            pos = pos + #num
            return tonumber(num)
        end
    end
    return value()
end
local function decodePlain(s)
    local t, n = {}, 0
    for line in s:gmatch("[^\r\n]+") do
        local id, name, flag = line:match("^([^\t]+)\t([^\t]*)\t%s*(%w+)%s*$")
        if id then t[#t + 1] = { id = id, name = name ~= "" and name or id, enabled = flag }; n = n + 1 end
    end
    if n > 0 then return t end
    for entry in s:gmatch("[^;,\r\n]+") do
        local name, flag = entry:match("^%s*([%w_%-%.]+)%s*[=:| ]%s*(%w+)%s*$")
        if name then t[name] = flag; n = n + 1 end
    end
    return n > 0 and t or nil
end
local function readMods()
    local f = get(rawget(_G, "CLUA"), "GetMods")
    if type(f) ~= "function" then return nil, "CLUA.GetMods is missing" end
    local ok, raw = pcall(f)
    if not ok then return nil, "GetMods failed: " .. tostring(raw) end
    if type(raw) == "string" then
        local text = raw
        S.rawText = text
        local good, decoded = pcall(decodeJson, text)
        raw = (good and type(decoded) == "table") and decoded or decodePlain(text)
        if raw == nil then return nil, "Unknown mod list format: " .. text:sub(1, 90) end
    end
    local wrapped = get(raw, "mods")
    if type(wrapped) == "table" then raw = wrapped end
    wrapped = get(raw, "enabled")
    if type(wrapped) == "table" then raw = wrapped end
    if type(raw) ~= "table" then return nil, "GetMods returned " .. type(raw) end
    local list = {}
    for k, v in pairs(raw) do
        local m
        if type(v) == "table" then
            local id = get(v, "id") or get(v, "folder") or get(v, "dir") or get(v, "key") or (type(k) == "string" and k) or get(v, "name")
            m = { id = tostring(id), name = tostring(get(v, "name") or get(v, "title") or id),
                  on = truthy(get(v, "enabled")) or truthy(get(v, "on")) or truthy(get(v, "active")),
                  author = get(v, "author"), version = get(v, "version"), desc = get(v, "description") }
        elseif type(k) == "string" then
            m = { id = k, name = k, on = truthy(v) }
        else
            m = { id = tostring(v), name = tostring(v), on = false }
        end
        list[#list + 1] = m
    end
    table.sort(list, function(a, b) return string.lower(a.name) < string.lower(b.name) end)
    return list
end
local function isOn(id)
    local list = readMods()
    for _, m in ipairs(list or {}) do if m.id == id then return m.on end end
end
local function setMod(id, on)
    local clua = rawget(_G, "CLUA")
    local f = get(clua, "SetModEnabled")
    if type(f) ~= "function" then return false, "CLUA.SetModEnabled is missing" end
    local forms = {
        function() return f(id, on) end,
        function() return f(id, on and 1 or 0) end,
        function() return f(id, on and "1" or "0") end,
        function() return f(id, on and "true" or "false") end,
        function() return f(clua, id, on) end,
        function() return f(clua, id, on and 1 or 0) end,
    }
    local order = {}
    if S.form then order[1] = S.form end
    for i = 1, #forms do if i ~= S.form then order[#order + 1] = i end end
    for _, i in ipairs(order) do
        local ok, result = pcall(forms[i])
        local now = isOn(id)
        if now == on then S.form = i; return true end
    end
    return false, "the loader did not save it"
end
local function hideMenuUI(menu)
    local bg = rawget(_G, "BO7ZMMenuBackground") or {}
    local keep = {}
    for _, e in ipairs({ bg.bgImage or false, bg.videoView or false, bg.video or false, get(menu, "topdarkener") or false }) do
        local node, steps = e, 0
        while node and node ~= menu and steps < 8 do
            keep[node] = true
            local ok, up = pcall(function() return node:getParent() end)
            node = ok and up or nil
            steps = steps + 1
        end
    end
    local hidden = {}
    local ok, child = pcall(function() return menu:getFirstChild() end)
    while ok and child ~= nil do
        if not keep[child] then
            local okA, alpha = pcall(function() return child:GetAlpha() end)
            if okA and type(alpha) == "number" and alpha > 0 then
                hidden[#hidden + 1] = { child, alpha }
                call(child, "SetAlpha", 0)
            end
        end
        ok, child = pcall(function() return child:getNextSibling() end)
    end
    return hidden
end
local function restoreMenuUI(hidden)
    for _, h in ipairs(hidden or {}) do call(h[1], "SetAlpha", h[2]) end
end
local PER_PAGE, COLS, ROWS = 16, 2, 8
local open
open = function(parent, controller)
    if not active() then return false end
    if S.panel then call(S.panel, "closeTree"); S.panel = nil end
    local mods, err = readMods()
    mods = mods or {}
    if not err and #mods == 0 then err = "No mods found in: " .. tostring(S.rawText or ""):sub(1, 90) end
    S.boot = S.boot or {}
    for _, m in ipairs(mods) do
        if S.boot[m.id] == nil then S.boot[m.id] = m.on end
    end
    local pageCount = math.max(1, math.ceil(#mods / PER_PAGE))
    local page = math.min(math.max(tonumber(S.page) or 1, 1), pageCount)
    S.page = page
    if S.hidden and S.hiddenParent ~= parent then S.hidden = nil end
    if not S.hidden then S.hidden, S.hiddenParent = hideMenuUI(parent), parent end
    local sw = screenWidth()
    local backdrop = make("UIElement")
    local okG, left = pcall(function() return parent:getCurrentGlobalRect() end)
    left = okG and tonumber(left)
    local okW, pw = pcall(function() return parent:getWidth() end)
    pw = okW and tonumber(pw)
    local shift = (left and left > 0 and left <= sw / 2) and -math.floor(left)
        or ((pw and sw > 1920 and math.abs(pw - 1920) < 4) and -math.floor((sw - 1920) / 2) or 0)
    position(backdrop, shift, 0, sw, 1080)
    call(backdrop, "SetPriority", 1000)
    rect(backdrop, 0, 0, sw, 1080, 0x000000, 0.35)
    rect(backdrop, 0, 0, sw, 80, 0x15171b, 0.85)
    local panel = make("UIVerticalNavigator")
    panel.id = "VegaModsMenu"
    position(panel, math.max(0, (sw - 1920) / 2), 0, 1920, 1080)
    call(panel, "SetPriority", 1000)
    call(text(panel, "MODS", 280, 30, 450, 36), "SetFontSize", PT(28))
    text(panel, "INSTALLED MODS  /  " .. page .. " OF " .. pageCount, 96, 112, 700, 28)
    local detailName = bold(text(panel, "", 1372, 150, 448, 40))
    call(detailName, "SetFontSize", PT(26))
    local detailBy = text(panel, "", 1372, 200, 448, 26)
    local detailState = text(panel, "", 1372, 236, 448, 28)
    local detailDesc = text(panel, "", 1372, 300, 448, 300)
    call(detailDesc, "SetFontSize", PT(18))
    call(detailDesc, "SetWordWrap", true)
    local status = text(panel, err or "Press a mod to turn it on or off.", 96, 884, 1184, 28)
    local notice = text(panel, "Any mods that add custom images to the game require a game restart to load the images when enabling them.", 96, 922, 1184, 24)
    call(notice, "SetFontSize", PT(18))
    call(notice, "SetRGB", SKIN.warn)
    local first = (page - 1) * PER_PAGE
    local shown = {}
    for i = first + 1, math.min(first + PER_PAGE, #mods) do shown[#shown + 1] = mods[i] end
    local buttons, skins, labels, states = {}, {}, {}, {}
    local selected, footer = 1, nil
    local footerButtons, footerSkins, footerLabels = {}, {}, {}
    local function stateText(m)
        local changed = S.boot[m.id] ~= nil and S.boot[m.id] ~= m.on
        return (m.on and "ON" or "OFF") .. (changed and "  (CHANGED)" or ""), changed
    end
    local function details()
        local m = shown[selected]
        if not m then return end
        call(detailName, "setText", m.name)
        local by = {}
        if m.author then by[#by + 1] = "By " .. tostring(m.author) end
        if m.version then by[#by + 1] = "v" .. tostring(m.version) end
        call(detailBy, "setText", table.concat(by, "   ") .. (m.name ~= m.id and ("   [" .. m.id .. "]") or ""))
        local s, changed = stateText(m)
        call(detailState, "setText", changed and (m.on and "ENABLED ON APPLY" or "DISABLED ON APPLY") or (m.on and "ENABLED" or "DISABLED"))
        call(detailState, "SetRGB", changed and SKIN.warn or (m.on and SKIN.frameFocus or SKIN.off))
        call(detailDesc, "setText", m.desc and tostring(m.desc) or "")
    end
    local function paint()
        for i, m in ipairs(shown) do
            paintSkin(skins[i], footer == nil and i == selected, m.on, labels[i])
            local s, changed = stateText(m)
            call(states[i], "setText", s)
            call(states[i], "SetRGB", changed and SKIN.warn or (m.on and SKIN.frameFocus or SKIN.off))
        end
        for i, s in ipairs(footerSkins) do paintSkin(s, footer == i, false, footerLabels[i]) end
        details()
    end
    local function focusOn(button) call(button, "processEvent", { name = "gain_focus", controller = controller }) end
    local function close()
        call(backdrop, "closeTree")
        S.panel = nil
        restoreMenuUI(S.hidden)
        S.hidden = nil
        call(parent, "processEvent", { name = "gain_focus", controller = controller })
    end
    local function apply()
        local changed = false
        for _, m in ipairs(mods) do if S.boot[m.id] ~= nil and S.boot[m.id] ~= m.on then changed = true end end
        if not changed then call(status, "setText", "Nothing to apply."); return end
        local engine = rawget(_G, "Engine")
        local exec = get(engine, "Exec") or get(engine, "ExecNow")
        if type(exec) ~= "function" then call(status, "setText", "Could not reload the UI. Type luireload in the console."); return end
        call(status, "setText", "Applying...")
        pcall(exec, "luireload", 0)
    end
    for i, m in ipairs(shown) do
        local index = i
        local col, row = math.floor((i - 1) / ROWS), (i - 1) % ROWS
        local button, native, nativeLabel = gameButton(controller)
        button.id = "VegaMod_" .. m.id
        position(button, 96 + col * 600, 176 + row * 86, 584, 74)
        call(button, "setHandleMouse", true)
        call(button, "setFocusable", true)
        skins[i] = skin(button, 584, 74, native)
        labels[i] = nativeLabel or bold(text(button, string.upper(m.name), 16, 18, 380, 30))
        position(labels[i], 16, 18, 380, 30)
        bold(labels[i])
        call(labels[i], "setText", string.upper(m.name))
        call(labels[i], "SetFontSize", PT(20))
        skins[i].name = string.upper(m.name)
        skins[i].textRect = { 16, 18, 380, 30 }
        skins[i].textSize = 20
        skins[i].align = 0
        states[i] = text(button, "", 380, 20, 188, 28)
        call(states[i], "SetFontSize", PT(18))
        call(states[i], "SetAlignment", 2)
        call(button, "registerEventHandler", "button_action", function()
            selected, footer = index, nil
            local saved, why = setMod(m.id, not m.on)
            if saved then
                m.on = not m.on
                call(status, "setText", m.name .. (m.on and " enabled" or " disabled") .. ". Press APPLY to load the change.")
            else
                call(status, "setText", "Could not change " .. m.name .. ": " .. tostring(why) .. ". See the console.")
            end
            paint()
            return true
        end)
        call(button, "registerEventHandler", "button_over", function() selected, footer = index, nil; paint() end)
        call(panel, "addElement", button)
        buttons[i] = button
    end
    local function footerButton(label, x, w, action)
        local button, native, nativeLabel = gameButton(controller)
        local index = #footerButtons + 1
        position(button, x, 967, w, 50)
        footerSkins[index] = skin(button, w, 50, native)
        call(button, "setFocusable", true)
        call(button, "setHandleMouse", true)
        footerLabels[index] = nativeLabel or bold(text(button, label, 0, 5, w, 34))
        position(footerLabels[index], 0, 5, w, 34)
        bold(footerLabels[index])
        call(footerLabels[index], "setText", label)
        call(footerLabels[index], "SetFontSize", PT(18))
        centerText(footerLabels[index])
        footerSkins[index].name = label
        footerSkins[index].textRect = { 0, 5, w, 34 }
        footerSkins[index].textSize = 18
        footerSkins[index].align = 2
        call(button, "registerEventHandler", "button_action", function() action(); return true end)
        call(button, "registerEventHandler", "button_over", function() footer = index; paint() end)
        call(panel, "addElement", button)
        footerButtons[index] = button
    end
    footerButton("BACK", 96, 140, close)
    footerButton("APPLY", 248, 160, apply)
    if pageCount > 1 then
        footerButton("PREVIOUS", 420, 170, function() S.page = (page - 2) % pageCount + 1; open(parent, controller) end)
        footerButton("NEXT", 602, 140, function() S.page = page % pageCount + 1; open(parent, controller) end)
    end
    call(panel, "registerEventHandler", "gamepad_button", function(_, event)
        if not event or event.down == false then return end
        local b = event.button
        if b == "secondary" then close(); return true end
        if footer then
            if b == "up" and #buttons > 0 then footer = nil; focusOn(buttons[selected])
            elseif b == "left" and footer > 1 then footer = footer - 1; focusOn(footerButtons[footer])
            elseif b == "right" and footer < #footerButtons then footer = footer + 1; focusOn(footerButtons[footer])
            else return end
            paint()
            return true
        end
        local col, row = math.floor((selected - 1) / ROWS), (selected - 1) % ROWS
        local nextIndex = selected
        if b == "up" then if row > 0 then nextIndex = selected - 1 end
        elseif b == "down" then
            if row == ROWS - 1 or selected == #buttons then footer = 1; focusOn(footerButtons[1]); paint(); return true end
            nextIndex = selected + 1
        elseif b == "left" then if col > 0 then nextIndex = selected - ROWS end
        elseif b == "right" then if selected + ROWS <= #buttons then nextIndex = selected + ROWS end
        else return end
        selected = nextIndex
        focusOn(buttons[selected])
        paint()
        return true
    end)
    call(backdrop, "addElement", panel)
    call(parent, "addElement", backdrop)
    S.panel = backdrop
    if #buttons > 0 then focusOn(buttons[1]) else footer = 1; focusOn(footerButtons[1]) end
    paint()
end
S.open = open
