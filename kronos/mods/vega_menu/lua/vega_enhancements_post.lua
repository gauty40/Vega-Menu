local previous = rawget(_G, "VegaEnhancements")
if previous then
    previous.enabled = false
    if previous.closeSongPicker then pcall(previous.closeSongPicker, 0) end
    if previous.panel then pcall(function() previous.panel:closeTree() end) end
    if previous.hud then pcall(function() previous.hud:closeTree() end) end
    if previous.peekRadio then pcall(function() previous.peekRadio:closeTree() end) end
    if previous.peek then pcall(function() previous.peek:closeTree() end) end
    if previous.hidden then
        for _, item in ipairs(previous.hidden) do pcall(function() item[1]:SetAlpha(item[2]) end) end
    end
end
local S = { enabled = true }
rawset(_G, "VegaEnhancements", S)
S.hooks = rawget(_G, "VegaEnhancementsHooks") or {}
rawset(_G, "VegaEnhancementsHooks", S.hooks)
function S.hookOriginal(name, current)
    local h = S.hooks[name]
    if h and current == h.wrap then return h.orig end
    return current
end
function S.hookSet(name, orig, wrap) S.hooks[name] = { orig = orig, wrap = wrap } end
function S.pack(...) return { n = select("#", ...), ... } end
function S.unpack(t) return (rawget(_G, "unpack") or table.unpack)(t, 1, t.n) end
local PH = rawget(_G, "PMUHook")
if type(PH) ~= "table" then
    PH = { orig = setmetatable({}, { __mode = "k" }), stock = setmetatable({}, { __mode = "k" }) }
    function PH.has(f, w)
        for _ = 1, 64 do
            if f == nil then return false end
            if f == w or (type(w) == "table" and w[f]) then return true end
            f = PH.orig[f]
        end
        return false
    end
    function PH.wrap(tbl, name, original, wrapper)
        local stocks = PH.stock[tbl] or {}
        PH.stock[tbl] = stocks
        if stocks[name] == nil and PH.orig[original] == nil then stocks[name] = original end
        local depth, guarded = 0, nil
        local function finish(ok, ...)
            depth = depth - 1
            if not ok then error((...), 0) end
            return ...
        end
        guarded = function(...)
            if depth > 0 then
                local stock = stocks[name]
                if stock ~= nil and stock ~= guarded and not PH.has(stock, guarded) then return stock(...) end
                return
            end
            depth = depth + 1
            return finish(pcall(wrapper, ...))
        end
        PH.orig[guarded] = original
        return guarded
    end
    rawset(_G, "PMUHook", PH)
end
local H = rawget(_G, "xhash")
local function index(t, k) return t[k] end
local function hindex(t, k) return t[H(k)] end
local function get(t, key)
    if t == nil then return nil end
    local ok, value = pcall(index, t, key)
    if ok and value ~= nil then return value end
    H = rawget(_G, "xhash") or rawget(_G, "PushXHash") or H
    if type(H) == "function" then
        ok, value = pcall(hindex, t, key)
        if ok then return value end
    end
end
local function call(t, key, ...)
    local f = get(t, key)
    if type(f) == "function" then return f(t, ...) end
end

local function setIfChanged(e, field, value, ...)
    if e == nil then return end
    local cache = get(e, "_vegaHudValues")
    if cache == nil then cache = {}; pcall(function() e._vegaHudValues = cache end) end
    if cache[field] == value then return end
    cache[field] = value
    call(e, field, value, ...)
end

local function uleb(n) local t = {} repeat local b = n % 128; n = math.floor(n / 128); if n > 0 then b = b + 128 end; t[#t + 1] = string.char(b) until n == 0; return table.concat(t) end
local XHC = {}
local function XH(hex, kind)
    kind = kind or 0
    local ck = hex .. ":" .. kind
    if XHC[ck] then return XHC[ck] end
    local h = hex:gsub("^0*", ""); h = string.rep("0", 16 - #h) .. h
    local b8 = {}
    for i = 8, 1, -1 do b8[#b8 + 1] = string.char(tonumber(h:sub(i * 2 - 1, i * 2), 16)) end
    local body = string.char(0, 0, 2, 0) .. uleb(1) .. uleb(0) .. uleb(2) .. string.char(0x28, 0, 0, 0) .. string.char(0x4d, 0, 2, 0) .. string.char(4, kind) .. table.concat(b8)
    XHC[ck] = assert(load(string.char(27) .. "LJ" .. string.char(0x84) .. uleb(0x1a) .. uleb(#body) .. body .. string.char(0)))()
    return XHC[ck]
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
    local t = make("UIStyledText")
    position(t, x, y, w, h)
    call(t, "setText", value)
    call(t, "SetRGB", 0xffffff)
    local font = get(rawget(_G, "FONT_HANDLE"), "PrimaryBold")
    if font then call(t, "SetFont", font) end
    call(t, "SetFontSize", PT(22))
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
local function gameButton(controller)

    if not S.themedButtons() then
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
    if type(theme) == "table" and theme.enabled and type(paint) == "function" and label then
        s.text = label
        s.anchor = label
        local ok, painted = pcall(paint, s, focused, on, nil, false)
        if ok and painted ~= false then return end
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

local function dvarKey(name)
    local hash = rawget(_G, "xhashdvar") or get(rawget(_G, "CLUA"), "PushXHashDvar")
    return type(hash) == "function" and hash(name) or name
end
local function read(name)
    local f = get(rawget(_G, "Dvar"), "GetDvarString")
    if type(f) ~= "function" then return "" end
    local ok, value = pcall(f, dvarKey(name))
    return ok and value ~= nil and tostring(value) or ""
end
local function write(name, value)
    local f = get(rawget(_G, "Dvar"), "SetDvarString")
    if type(f) == "function" then pcall(f, dvarKey(name), value) end
    if read(name) ~= value then
        local exec = get(rawget(_G, "Engine"), "ExecNow")
        if type(exec) == "function" then pcall(exec, 'set ' .. name .. ' "' .. value .. '"\n', 0) end
    end
    return read(name) == value
end
local function loadMask()
    local value = tonumber((";" .. read("kronos_bo6_var")):match(";vegaenh=(%d+);"))

    return value and value >= 0 and value <= 32767 and (value % 4096 + math.floor(value / 8192) * 8192) or 0
end
local function saveMask(mask)
    local parts = {}
    for entry in read("kronos_bo6_var"):gmatch("[^;]+") do
        if not entry:match("^vegaenh=") then parts[#parts + 1] = entry end
    end
    parts[#parts + 1] = "vegaenh=" .. tostring(mask)
    return write("kronos_bo6_var", table.concat(parts, ";") .. ";")
end

function S.themedButtons() return (";" .. read("kronos_bo6_var")):match(";pgtheme=1;") ~= nil end
local function on(mask, bit) return math.floor(mask / bit) % 2 == 1 end
function S.optOn(mask, option)
    if type(option[2]) ~= "string" then return on(mask, option[2]) end
    return (";" .. read("kronos_bo6_var") .. ";"):find(";" .. option[2] .. "=0;", 1, true) == nil
end
function S.optSave(mask, option)
    local bit = option[2]
    if type(bit) ~= "string" then return saveMask(mask + (on(mask, bit) and -bit or bit)) end
    local value = S.optOn(mask, option) and "0" or "1"
    local parts = {}
    for entry in read("kronos_bo6_var"):gmatch("[^;]+") do
        if entry:sub(1, #bit + 1) ~= bit .. "=" then parts[#parts + 1] = entry end
    end
    parts[#parts + 1] = bit .. "=" .. value
    return write("kronos_bo6_var", table.concat(parts, ";") .. ";")
end
local function hideMenuUI(menu)
    local bg = rawget(_G, "BO7ZMMenuBackground") or {}
    local keep = {}
    for _, element in ipairs({ bg.bgImage or false, bg.videoView or false, bg.video or false, get(menu, "topdarkener") or false }) do
        local node, steps = element, 0
        while node and node ~= menu and steps < 8 do
            keep[node] = true
            local ok, parent = pcall(function() return node:getParent() end)
            node = ok and parent or nil
            steps = steps + 1
        end
    end
    local hidden = {}
    local ok, child = pcall(function() return menu:getFirstChild() end)
    while ok and child ~= nil do
        if not keep[child] then
            local okAlpha, alpha = pcall(function() return child:GetAlpha() end)
            if okAlpha and type(alpha) == "number" and alpha > 0 then
                hidden[#hidden + 1] = { child, alpha }
                call(child, "SetAlpha", 0)
            end
        end
        ok, child = pcall(function() return child:getNextSibling() end)
    end
    return hidden
end
local function restoreMenuUI(hidden)
    for _, item in ipairs(hidden or {}) do call(item[1], "SetAlpha", item[2]) end
end
local OPTIONS = {
    { "ZOMBIE COUNTER", 1, "a counter of all enimies that count towards progressing the round. per player setting." },
    { "DROP POINTS", 2, "D-Pad down or L drops 500 essence or 1000 while aiming down sights. Host setting." },
    { "GAMBLER", 4, "A machine at spawn, costs 1k essence, interact with it once per round to trigger a random effect. host setting." },
    { "BANK", 8, "a Bo2 Style bank with a set spawn on all standard maps; interact desposits 1k points, aim and interact to withdraw. Needs a mode with perks; in co-op the balance is saved on the host's PC. Host setting." },
    { "WEAPON LOCKER", 16, "a Bo2 style weapon locker with set spawns on all maps that allows you to store one weapon across matches; interact to store, aim and interact to withdraw. Needs a mode with perks; in co-op the weapon is saved on the host's PC. Host setting." },
    { "GOLD ARMOR", 32, "enables golden armor in all modes. Host setting." },
    { "ULTRA RARITY", 64, "Enables Ultra rarity in all modes. host setting." },
    { "PAP 4", 128, "enables pap 4 in all modes. host setting." },
    { "CLASSIC PACK-A-PUNCH", 256, "Uses the \"classic\" pap mechanic from mr peeks mayhem. host setting." },
    { "Cut Killstreaks!", 512, "Adds most Multiplayer killstreaks to Zombies through the Crafting Table. This feature is still early in development. per Player Setting." },
    { "93.5 PEEKS F.M.", 1024, "Places the map's music easter egg trigger at spawn; interact with it to play the map's easter egg song. Host setting." },
    { "Peek Package!", 2048, "A care package drops at a random spot on the map using logic similar to Cursed Mr. Peeks spawns. It serves as an alternative to Mr. Peeks spawns in non-Cursed modes. Host setting." },
    { "PARADOXICAL WINTER", 8192, "Paradox Junction only. You spawn in the past version of the map against purple TEDD trial zombies worth 10 points each. Round 1 never ends, zombie health goes up by a round every 10 seconds and they keep getting faster. Use the rift at spawn to set off a nuke, then you are sent to the destroyed version of the map and the match starts like normal. A timer shows how long you have survived. Host setting." },
    { "CHRISTMAS", 16384, "Holiday Cheer stays active for every player the whole match, so zombies wear festive decorations. Host setting." },
    { "THUNDERWALL", "vegatw", "Adds Thunderwall, a new ammo mod, to the Arsenal's ammo mod tab. Shots can send out a wall of air that kills and throws the zombies in front of you; special and elite zombies take heavy damage. Equip its augments in the Augments menu (Ammo Mods, Thunderwall). The host needs Vega too. per player setting." },
    { "RING OF FIRE", "vegarof", "Adds the Ring of Fire Field Upgrade from Black ops Cold war to the game" },
    { "EXTRA EQUIPMENT", "vegaeq", "Adds five lethals to the Crafting Table's lethal tab (Thermite, Claymore, Anti-Tank Mine, Guided Dart, Drill Charge) and a Smoke Grenade to the tactical tab. Zombies lose track of players standing in the smoke. The host needs Vega too. Host setting." },
}

function S.fingerprint(fns, seed)
    local h = 0
    for i = 1, #seed do h = (h * 31 + seed:byte(i)) % 4093 end
    local dump = get(rawget(_G, "string"), "dump")
    for _, fn in ipairs(fns) do
        local ok, d = pcall(dump, fn, true)
        if ok and type(d) == "string" then for i = 1, #d do h = (h * 31 + d:byte(i)) % 4093 end end
    end
    return h
end

local MUT = {
    { "ZOMBIE SPEED", "How fast every zombie moves. Mixed gives each zombie a random walk, run or sprint.", choices = { "DEFAULT", "WALK", "RUN", "SPRINT", "SUPER SPRINT", "MIXED" } },
    { "ZOMBIE HEALTH", "Zombie health as a % of the game's own for the round (1-2000). Bosses are not changed.", num = { 100, 1, 2000, "%", { 100, 50, 75, 150, 200, 300, 500 } } },
    { "ZOMBIE DAMAGE", "Damage zombies deal to players, as a % (0-1000; 0 = none).", num = { 100, 0, 1000, "%", { 100, 0, 50, 75, 150, 200, 300 } } },
    { "SPAWN DELAY", "Time between zombie spawns as a % of the game's (10-500). Lower spawns faster.", num = { 100, 10, 500, "%", { 100, 50, 25, 150, 200 } } },
    { "MAX ZOMBIES ALIVE", "How many zombies can be alive at once (1-64). High values can cost frame rate.", num = { 0, 1, 64, "", { 0, 6, 12, 18, 24, 32, 48 } } },
    { "STARTING POINTS", "Essence each player has when they first spawn (0-1000000).", num = { 0, 0, 1000000, "", { 0, 1000, 2500, 5000, 10000, 25000, 50000 } } },
    { "STARTING ROUND", "The match skips straight to this round once round 1 starts (1-999).", num = { 1, 1, 999, "", { 1, 5, 10, 15, 20, 25, 30, 40, 50 } } },
    { "PLAYER HEALTH", "Players' maximum health as a % (10-1000).", num = { 100, 10, 1000, "%", { 100, 50, 150, 200, 300 } } },
    { "ARMOR", "Off: players spawn without armor.", choices = { "ON", "OFF" } },
    { "POWER-UPS", "Off: zombies drop no power-ups.", choices = { "ON", "OFF" } },
    { "POWER-UP DROPS", "Power-up drop chance and per-round drop limit as a % (0-1000).", num = { 100, 0, 1000, "%", { 100, 50, 200, 300 } } },
    { "MYSTERY BOX", "Off: the Mystery Box can't be used.", choices = { "ON", "OFF" } },
    { "BOX PRICE", "Cost of a Mystery Box spin (0-100000). Fire Sale still makes it cheap.", num = { -1, 0, 100000, "", { -1, 10, 500, 950, 1500, 2500 } } },
    { "WALL-BUY PRICES", "Wall-buy weapon prices as a % (0-1000; 0 = free).", num = { 100, 0, 1000, "%", { 100, 0, 50, 150, 200 } } },
    { "PACK-A-PUNCH PRICE", "Pack-a-Punch prices as a % (0-1000; 0 = free).", num = { 100, 0, 1000, "%", { 100, 0, 50, 150, 200 } } },
    { "KILL RULE", "Player damage only counts when it matches the rule.", choices = { "NORMAL", "HEADSHOTS ONLY", "MELEE ONLY", "EXPLOSIVES ONLY" } },
    { "STARTING SALVAGE", "Salvage each player has when they first spawn (0-100000).", num = { 0, 0, 100000, "", { 0, 250, 500, 1000, 2500, 5000, 10000 } } },
    { "DRUID STONE", "On: going down without a self revive kills you straight away, like the Druid Stone relic.", choices = { "OFF", "ON" } },
    { "NO ROUND BREAK", "On: there is no break between rounds. The next round starts the moment the last zombie dies, so zombies never stop spawning.", choices = { "OFF", "ON" } },
    { "AMMO BOXES", "Off: every ammo box on the map is switched off and can't be used.", choices = { "ON", "OFF" } },
    { "NO HEALTH CAP", "Remove the health cap for all regular enemies, doesn't affect elites, specials or bosses.", choices = { "OFF", "ON" } },
    { "ARSENAL", "Off: every Arsenal machine is switched off for the whole match, like the Cursed relic that disables it.", choices = { "ON", "OFF" } },
    { "SPECIALS & ELITES", "Off: special and elite enemies never spawn. Rounds that would be special rounds send regular zombies instead.", choices = { "ON", "OFF" } },
}
local function mutDefault(m) return m.num and m.num[1] or 0 end

local function mutCheck(m, v)
    v = tonumber(v)
    if not v or v ~= math.floor(v) then return nil end
    if m.num then return (v == m.num[1] or (v >= m.num[2] and v <= m.num[3])) and v or nil end
    return (v >= 0 and v < #m.choices) and v or nil
end
local function mutLabel(m, v)
    if m.choices then return m.choices[v + 1] end
    return v == m.num[1] and "DEFAULT" or (tostring(v) .. m.num[4])
end

local function mutStep(m, v, dir)
    if m.choices then return (v + dir) % #m.choices end
    local presets = m.num[5]
    for i, p in ipairs(presets) do if p == v then return presets[(i - 1 + dir) % #presets + 1] end end
    return presets[1]
end

local function mutParse(raw)
    local vals, n = {}, 0
    for v in tostring(raw or ""):gmatch("[^,]+") do n = n + 1; vals[n] = v end
    for i, m in ipairs(MUT) do vals[i] = mutCheck(m, vals[i]) or mutDefault(m) end
    return vals
end
function S.loadMutations() return mutParse((";" .. read("kronos_bo6_var")):match(";vmut=([^;]*)")) end
function S.saveMutations(vals)
    local parts, changed = {}, false
    for entry in read("kronos_bo6_var"):gmatch("[^;]+") do
        if not (entry:match("^vmut=") or entry:match("^vegamut=")) then parts[#parts + 1] = entry end
    end
    for i, m in ipairs(MUT) do if vals[i] ~= mutDefault(m) then changed = true end end
    parts[#parts + 1] = "vmut=" .. (changed and table.concat(vals, ",", 1, #MUT) or "")
    return write("kronos_bo6_var", table.concat(parts, ";") .. ";")
end

function S.mutationCode(vals) return "VMUT1:" .. table.concat(vals or S.loadMutations(), ",", 1, #MUT) end
function S.mutationImport(code)
    local body = tostring(code or ""):gsub("^%s+", ""):gsub("%s+$", ""):match("^VMUT1:([%d,%-]*)$")
    if not body then return nil, "not a mutations code" end
    return mutParse(body)
end

local function makeEditor(panel, controller)
    local box = make("UIButton")
    local ok, edit = pcall(get(rawget(_G, "MenuBuilder"), "BuildRegisteredType"), "uitextedit", {
        alwaysSendTypingEvents = false, disableAfterEdit = true, useAutoAlign = true,
        controllerIndex = controller, maxLength = 1000 })
    if not ok or not edit then return nil end
    local shade = make("UIImage")
    call(shade, "SetAnchorsAndPosition", 0, 0, 0, 0, 0, 0, 0, 0)
    call(shade, "SetRGB", 0x05060a)
    call(shade, "SetAlpha", 0.95)
    call(box, "addElement", shade)
    call(edit, "SetAnchorsAndPosition", 0, 0, 0, 0, 8, -8, 4, -4)
    call(edit, "SetAlignment", 0)
    call(box, "addElement", edit)
    call(box, "SetAsEditBoxHandler", true)

    local function hide() call(box, "SetAlpha", 0); position(box, 0, 0, 0, 0); call(box, "SetHandleMouse", false) end
    hide()
    call(panel, "addElement", box)
    local E, pending = {}, nil
    call(box, "addEventHandler", "text_edit_complete", function(_, ev)
        hide()
        local done = pending
        pending = nil
        if done then done((type(ev) == "table" and not ev.cancelled) and tostring(ev.text or "") or nil) end
        return true
    end)
    function E.open(x, y, w, h, value, done)
        pending = done
        position(box, x, y, w, h)
        call(box, "SetHandleMouse", true)
        call(box, "SetAlpha", 1)
        call(edit, "setTextEditActive")
        call(edit, "setTextEditText", value)
    end
    return E
end

local function codeBar(backdrop, panel, title, hint, onCopy, onPaste, onField)
    call(bold(text(panel, title, 96, 938, 600, 30)), "SetFontSize", PT(20))
    local vegaButton = get(rawget(_G, "BO7ZMMenuBackground"), "vegaButton")
    local hintText = text(panel, hint, 96, 1026, 1240, 26)
    local B = { rows = {} }
    for row = 1, 2 do
        local y = row == 1 and 974 or 1022
        local R = { parts = {}, rect = { 96, y, 1240, 40 } }
        local function part(e) R.parts[#R.parts + 1] = e; return e end
        R.field = part(rect(panel, 96, y, 1240, 40, 0x05060a, 0.85))
        R.edges = { part(rect(panel, 96, y, 1240, 1, SKIN.frame)), part(rect(panel, 96, y + 39, 1240, 1, SKIN.frame)),
                    part(rect(panel, 96, y, 1, 40, SKIN.frame)), part(rect(panel, 1335, y, 1, 40, SKIN.frame)) }
        R.shown = part(text(panel, "", 108, y + 7, 1216, 28))
        call(R.shown, "SetFontSize", PT(18))
        R.buttons = {}
        for _, spec in ipairs({ { "COPY", 1352, onCopy }, { "PASTE", 1482, onPaste } }) do
            local ok, built = false, nil
            if type(vegaButton) == "function" then ok, built = pcall(vegaButton, panel, spec[1], spec[2], y, 120, 40, function() spec[3](row) end) end
            local el = ok and type(built) == "table" and built.element or nil
            if not el then
                el = make("UIButton")
                position(el, spec[2], y, 120, 40)
                rect(el, 0, 0, 120, 40, 0x05060a, 0.85)
                centerText(bold(text(el, spec[1], 0, 6, 120, 28)))
                call(el, "registerEventHandler", "button_action", function() spec[3](row); return true end)
                call(panel, "addElement", el)
            end
            call(el, "SetHandleMouse", true)
            R.buttons[#R.buttons + 1] = part(el)
        end
        R.button = make("UIButton")
        position(R.button, 96, y, 1240, 40)
        call(R.button, "SetHandleMouse", true)
        call(R.button, "setFocusable", true)
        if onField then call(R.button, "registerEventHandler", "button_action", function() onField(row); return true end) end
        call(panel, "addElement", R.button)
        B.rows[row] = R
    end
    B.button, B.rect = B.rows[1].button, B.rows[1].rect
    local function setRow(R, visible)
        for _, e in ipairs(R.parts) do call(e, "SetAlpha", visible and 1 or 0) end
        for _, e in ipairs(R.buttons) do call(e, "SetHandleMouse", visible) end
        call(R.button, "SetHandleMouse", visible)
    end

    function B.index(row)
        if row ~= 2 then return 1 end
        return B.page or 2
    end
    function B.show(parts)
        if type(parts) ~= "table" then parts = { parts } end
        B.count = #parts
        if not B.page or B.page < 2 or B.page > #parts then B.page = 2 end
        for row, R in ipairs(B.rows) do
            local v = parts[B.index(row)]
            if v then call(R.shown, "setText", #v > 96 and (v:sub(1, 96) .. "...") or v) end
            if row > 1 then setRow(R, v ~= nil) end
        end
        call(hintText, "SetAlpha", #parts > 1 and 0 or 1)
    end
    function B.paint(focused)
        local R = B.rows[1]
        call(R.field, "SetRGB", focused and 0x1b1630 or 0x05060a)
        for _, e in ipairs(R.edges) do call(e, "SetRGB", focused and SKIN.frameFocus or SKIN.frame) end
    end
    function B.editing(on, row) call(B.rows[row or 1].shown, "SetAlpha", on and 0 or 1) end
    return B
end
local function copyText(value)
    local set = get(rawget(_G, "Engine"), "SetClipboardText")
    return type(set) == "function" and pcall(set, value) or false
end
local function clipboardText()
    local f = get(rawget(_G, "Engine"), "GetClipboardText")
    if type(f) ~= "function" then return nil end
    local ok, v = pcall(f)
    return ok and type(v) == "string" and v ~= "" and v or nil
end

local function takeFocus(target, controller)
    local swap = get(get(rawget(_G, "LUI"), "FocusManager"), "SwapFocusedElement")
    local codegate = get(rawget(_G, "Game"), "getcodegate")
    local refactor = false
    if type(codegate) == "function" then local ok, v = pcall(codegate, "focus_refactor"); refactor = ok and v end
    if refactor and type(swap) == "function" then
        pcall(swap, target, { controller = controller, focusType = get(rawget(_G, "FocusType"), "Gamepad") })
    else
        call(target, "processEvent", { name = "gain_focus", controller = controller })
    end
end
local function gridMove(pos, cur, dir, lastCol)
    local c = pos[cur]
    local best, bestScore
    for i, p in ipairs(pos) do
        if i ~= cur then
            local pc, cc = p.col or c.col or lastCol, c.col or p.col or lastCol
            local dr, dc = p.row - c.row, pc - cc
            local ok
            if dir == "up" then ok = dr < 0 and dc == 0
            elseif dir == "down" then ok = dr > 0 and dc == 0
            elseif dir == "left" then ok = dc < 0 and p.col ~= nil
            elseif dir == "right" then ok = dc > 0 and p.col ~= nil end
            if ok then
                local score = (dir == "up" or dir == "down") and math.abs(dr) or (math.abs(dc) * 100 + math.abs(dr))
                if p.col ~= nil and p.col ~= lastCol then score = score + 0.5 end
                if not bestScore or score < bestScore then best, bestScore = i, score end
            end
        end
    end
    return best or cur
end
local function frameShift(parent, sw)
    local okG, left = pcall(function() return parent:getCurrentGlobalRect() end)
    left = okG and tonumber(left)
    if left and left > 0 and left <= sw / 2 then return -math.floor(left) end
    local ok, pw = pcall(function() return parent:getWidth() end)
    pw = ok and tonumber(pw)
    if pw and sw > 1920 and math.abs(pw - 1920) < 4 then return -math.floor((sw - 1920) / 2) end
    return 0
end
local function pageShell(parent)
    local sw = screenWidth()
    local backdrop = make("UIElement")
    position(backdrop, frameShift(parent, sw), 0, sw, 1080)
    call(backdrop, "SetPriority", 1100)

    rect(backdrop, 0, 0, sw, 1080, 0x000000, 0.35)
    rect(backdrop, 0, 0, sw, 80, 0x15171b, 0.85)

    rect(backdrop, 0, 930, sw, 150, 0x15171b, 0.9)
    local root = make("UIVerticalNavigator")
    position(root, 0, 0, sw, 1080)
    call(root, "SetPriority", 1101)
    call(backdrop, "addElement", root)
    S.panel = backdrop
    local panel = make("UIElement")
    position(panel, math.max(0, (sw - 1920) / 2), 0, 1920, 1080)
    call(root, "addElement", panel)
    return backdrop, root, panel
end

local function backArrow(panel, controller, onBack)
    local build = get(rawget(_G, "MenuBuilder"), "BuildRegisteredType")
    local ok, arrow = pcall(build, "HeaderBackArrowLarge", { controllerIndex = controller })
    if not (ok and arrow) then
        local require = rawget(_G, "requireUnlessHotload")
        if type(require) == "function" then pcall(require, "ui.generated.widgets.frontend.headerbackarrowlarge", "HeaderBackArrowLarge") end
        ok, arrow = pcall(build, "HeaderBackArrowLarge", { controllerIndex = controller })
    end
    if not (ok and arrow) then
        arrow = make("UIButton")
        rect(arrow, 0, 0, 44, 44, 0x05060a, 0.85)
        for _, e in ipairs({ { 0, 0, 44, 1 }, { 0, 43, 44, 1 }, { 0, 0, 1, 44 }, { 43, 0, 1, 44 } }) do rect(arrow, e[1], e[2], e[3], e[4], SKIN.frame) end
        centerText(bold(text(arrow, "<", 0, 6, 44, 32)))
        call(arrow, "setHandleMouse", true)
    end
    position(arrow, 40, 104, 44, 44)
    call(arrow, "registerEventHandler", "button_action", function() onBack(); return true end)
    call(panel, "addElement", arrow)
    return arrow
end

local function themeToggle(panel, reopen)
    local tick = get(rawget(_G, "BO7ZMMenuBackground"), "themeTickButton")
    if type(tick) ~= "function" then return function() return true end end
    local ok, _, toggle = pcall(tick, panel, 44, 158, reopen)
    return ok and toggle or function() return true end
end
local MUT_ROWS, MUT_PITCH, MUT_H = 12, 58, 52
function S.openMutations(parent, controller, standalone)
    if S.panel then call(S.panel, "closeTree") end
    if not S.hidden then S.hidden = hideMenuUI(parent) end
    local backdrop, root, panel = pageShell(parent)
    call(bold(text(panel, "CUSTOM MUTATIONS", 96, 86, 1200, 56)), "SetFontSize", PT(38))
    local detailName = bold(text(panel, "", 1380, 150, 440, 40))
    call(detailName, "SetFontSize", PT(26))
    local detailState = text(panel, "", 1380, 200, 440, 28)
    local detailDesc = text(panel, "", 1380, 260, 440, 330)
    call(detailDesc, "SetFontSize", PT(18))
    call(detailDesc, "SetWordWrap", true)
    local status = text(panel, "", 1380, 620, 440, 120)
    call(status, "SetFontSize", PT(18))
    call(status, "SetWordWrap", true)
    text(panel, "HOST SETTING, applies from the next match. < > (or LB / RB) step through presets; press a number to type a value.", 96, 872, 1240, 30)
    local copyCode, pasteCode
    local bar = codeBar(backdrop, panel, "MUTATIONS CODE", "COPY puts your mutations code on the clipboard; PASTE (or the box) takes a friend's.",
        function() copyCode() end, function() pasteCode() end)
    local buttons, labels, values, skins, pos = {}, {}, {}, {}, {}
    local reset, codeItem = #MUT + 1, #MUT + 2
    local selected, lastCol = 1, 0
    local vals = S.loadMutations()
    local editor
    local function close()
        if not standalone then S.open(parent, controller); return end
        call(backdrop, "closeTree")
        S.panel = nil
        restoreMenuUI(S.hidden)
        S.hidden = nil
        call(parent, "processEvent", { name = "gain_focus", controller = controller })
    end
    backArrow(panel, controller, close)
    local toggleTheme = themeToggle(panel, function() S.openMutations(parent, controller, standalone) end)
    local function paint()
        for i, m in ipairs(MUT) do
            local changed = vals[i] ~= mutDefault(m)
            call(values[i], "setText", mutLabel(m, vals[i]))
            call(values[i], "SetRGB", changed and SKIN.frameFocus or SKIN.off)
            paintSkin(skins[i], selected == i, changed, labels[i])
        end
        paintSkin(skins[reset], selected == reset, false, labels[reset])
        bar.paint(selected == codeItem)
        bar.show(S.mutationCode(vals))
        local m = MUT[selected]
        if m then
            call(detailName, "setText", m[1])
            call(detailState, "setText", mutLabel(m, vals[selected]) .. (vals[selected] == mutDefault(m) and "  (GAME DEFAULT)" or ""))
            call(detailState, "SetRGB", vals[selected] ~= mutDefault(m) and SKIN.frameFocus or SKIN.off)
            call(detailDesc, "setText", m[2])
        else
            call(detailName, "setText", selected == reset and "RESET ALL" or "MUTATIONS CODE")
            call(detailState, "setText", "")
            call(detailDesc, "setText", selected == reset and "Put every mutation back to the game's default."
                or "Your mutations as a code, separate from the Vega settings code. Copy it with Ctrl+A, Ctrl+C; to use a friend's, paste it with Ctrl+V and press Enter.")
        end
    end
    local function save(message)
        call(status, "setText", S.saveMutations(vals) and (message or "Saved. Applies from the next match.") or "Could not save.")
        paint()
    end
    local function applyCode(typed)
        if not typed or typed == S.mutationCode(vals) then call(status, "setText", typed and "Code unchanged." or "Code box closed."); return end
        local incoming, why = S.mutationImport(typed)
        if not incoming then call(status, "setText", "Not imported: " .. why .. "."); return end
        vals = incoming
        save("Mutations code imported. Applies from the next match.")
    end
    local function openCode(prefill)
        if not editor then call(status, "setText", "Text box unavailable in this menu."); return end
        bar.editing(true)
        local r = bar.rect
        editor.open(r[1], r[2], r[3], r[4], prefill, function(typed) bar.editing(false); applyCode(typed) end)
    end
    copyCode = function()
        call(status, "setText", copyText(S.mutationCode(vals)) and "Mutations code copied to the clipboard." or "Copy unavailable here: select the box and press Ctrl+A, Ctrl+C.")
    end
    pasteCode = function()
        local clip = clipboardText()
        if clip then applyCode(clip) return end
        openCode("")
        call(status, "setText", "Press Ctrl+V, then Enter.")
    end
    local function action(index)
        if index == reset then
            for n, m in ipairs(MUT) do vals[n] = mutDefault(m) end
            save("Reset. Applies from the next match.")
        elseif index == codeItem then
            openCode(S.mutationCode(vals))
        elseif MUT[index].num and editor then
            local m = MUT[index]
            local col, row = pos[index].col, pos[index].row
            editor.open(96 + col * 600 + 584 - 232, 152 + row * MUT_PITCH + (MUT_H - 42) / 2, 182, 42, vals[index] == m.num[1] and "" or tostring(vals[index]), function(typed)
                if not typed then return end
                local v = typed:gsub("[%s%%,]", "")
                if v == "" or v:lower() == "default" then v = m.num[1] end
                local checked = mutCheck(m, v)
                if not checked then call(status, "setText", m[1] .. ": enter a whole number from " .. m.num[2] .. " to " .. m.num[3] .. ", or leave it blank for the default."); return end
                vals[index] = checked
                save()
            end)
        else
            vals[index] = mutStep(MUT[index], vals[index], 1)
            save()
        end
    end
    local function step(index, dir)
        if not MUT[index] then return end
        selected = index
        vals[index] = mutStep(MUT[index], vals[index], dir)
        save()
    end

    local function rowArrows(index, x, y)
        local vegaButton = get(rawget(_G, "BO7ZMMenuBackground"), "vegaButton")
        for _, a in ipairs({ { 584 - 266, "<", -1 }, { 584 - 46, ">", 1 } }) do
            local built = type(vegaButton) == "function" and pcall(vegaButton, panel, a[2], x + a[1], y + 6, 30, 40, function() step(index, a[3]) end)
            if not built then
                local arrow = make("UIButton")
                position(arrow, x + a[1], y + 6, 30, 40)
                rect(arrow, 0, 0, 30, 40, 0x05060a, 0.7)
                for _, e in ipairs({ { 0, 0, 30, 1 }, { 0, 39, 30, 1 }, { 0, 0, 1, 40 }, { 29, 0, 1, 40 } }) do rect(arrow, e[1], e[2], e[3], e[4], SKIN.frame) end
                centerText(bold(text(arrow, a[2], 0, 5, 30, 30)))
                call(arrow, "SetHandleMouse", true)
                call(arrow, "SetFocusable", true)
                call(arrow, "registerEventHandler", "button_action", function() step(index, a[3]); return true end)
                call(panel, "addElement", arrow)
            end
        end
    end
    for i = 1, reset do
        local index = i
        local col, row = math.floor((i - 1) / MUT_ROWS), (i - 1) % MUT_ROWS
        pos[i] = { col = col, row = row }
        local button, native, nativeLabel = gameButton(controller)
        position(button, 96 + col * 600, 152 + row * MUT_PITCH, 584, MUT_H)
        buttons[i] = button
        skins[i] = skin(button, 584, MUT_H, native)
        local name = i == reset and "RESET ALL" or MUT[i][1]
        labels[i] = nativeLabel or bold(text(button, name, 16, 11, 330, 30))
        position(labels[i], 16, 11, 330, 30)
        bold(labels[i])
        call(labels[i], "setText", name)
        call(labels[i], "SetFontSize", PT(21))
        skins[i].name = name
        skins[i].textRect = { 16, 11, 330, 30 }
        skins[i].textSize = 21
        skins[i].align = 0
        if MUT[i] then
            values[i] = text(button, "", 584 - 232, 11, 182, 30)
            call(values[i], "SetFontSize", PT(19))
            centerText(values[i])
        end
        call(button, "setHandleMouse", true)
        call(button, "setFocusable", true)
        call(button, "registerEventHandler", "button_over", function() selected = index; lastCol = col; paint() end)
        call(button, "registerEventHandler", "button_action", function() selected = index; action(index); return true end)
        call(panel, "addElement", button)
    end
    for i, p in ipairs(pos) do if MUT[i] then rowArrows(i, 96 + p.col * 600, 152 + p.row * MUT_PITCH) end end
    buttons[codeItem] = bar.button
    pos[codeItem] = { row = MUT_ROWS }
    call(bar.button, "registerEventHandler", "button_over", function() selected = codeItem; paint() end)
    call(bar.button, "registerEventHandler", "button_action", function() action(codeItem); return true end)
    editor = makeEditor(panel, controller)
    call(root, "registerEventHandler", "button_secondary", function() close(); return true end)
    call(root, "registerEventHandler", "gamepad_button", function(_, event)
        if not event or event.down == false then return end
        if event.button == "secondary" then close(); return true end
        if event.button == "alt2" then return toggleTheme() end
        if event.button == "alt1" or event.button == "shoulderr" then step(selected, 1); return true end
        if event.button == "shoulderl" then step(selected, -1); return true end
        if not (event.button == "up" or event.button == "down" or event.button == "left" or event.button == "right") then return end
        selected = gridMove(pos, selected, event.button, lastCol)
        if pos[selected].col then lastCol = pos[selected].col end
        call(buttons[selected], "processEvent", { name = "gain_focus", controller = controller })
        paint()
        return true
    end)
    call(parent, "addElement", backdrop)
    call(buttons[1], "processEvent", { name = "gain_focus", controller = controller })
    paint()
end

local GUIDE = {
    { "WELCOME", "The Vega mod restyles the in-game menus and adds an in-game HUD editor, quality of life features, in-game enhancements and Custom Mutations.\n\nPick a topic on the left to learn more about it. This guide opens by itself only once, the first time you open the Zombies menu. After that, open it any time with the VEGA GUIDE button in the Zombies menu or the GUIDE button in the Enhancements menu." },
    { "EDIT LAYOUT", "Choose the EDIT LAYOUT button in the Zombies menu to enter the layout editor. The editor allows you to move, resize and hide menu widgets and buttons.\n\nThe black toolbar allows you to change the current background, button themes and more! You can also edit the theme of each individual button. Press the APPLY button to save your changes; your layout sticks between launches." },
    { "BACKGROUNDS", "You can change between the default included backgrounds or add your own.\n\nTo add your own:\n1. Put an image in \"vega_menu\\backgrounds\", or for a video put the video into a folder inside it, e.g. \"vega_menu\\backgrounds\\yourfolderhere\". Videos require ffmpeg to be installed and can cause some frame drops. The video takes its fps from the folder name, i.e. \"background_30\" will run at 30fps.\n2. Launch Refresh Backgrounds.bat in the vega_menu folder to add your images/videos to the backgrounds list.\n3. Restart the game and the new options will appear in the layout editor.\n\nDisclaimer: video backgrounds are experimental and may cause issues, use at your own risk." },
    { "BUTTON STYLES", "Change the STYLE option in the layout editor to change the theme of all buttons. THEMED PANELS makes Vega specific pages use the themes as well (such as this page)." },
    { "HUD EDITOR", "In a match, open the pause menu and choose Edit HUD (BETA) to enter the HUD editor, which allows you to drag and drop HUD elements in a similar way to the menu editor." },
    { "ENHANCEMENTS", "The Enhancements tab allows you to enable a variety of in-game changes such as specific Cursed rewards in all modes, cut killstreaks, an in-game music player and more!" },
    { "CUSTOM MUTATIONS", "Before a match starts the host can pick a variety of in-game changes like player health, zombie health, zombie speed, etc. similar to the BO4 mode." },
    { "KILLSTREAKS", "This is an Enhancement option that adds many of the Multiplayer killstreaks into Zombies. They are obtainable via the crafting table and function nearly identically to the normal Zombies streaks.\n\nThis is still in early development and may still contain a lot of bugs." },
    { "93.5 PEEKS F.M.", "This enhancement adds a radio at spawn that can be interacted with to choose a song that will then play for all players. It can also be used via an option in the pause menu.\n\nThis player is also available in the menus." },
    { "SHARE CODES", "The Enhancements menu has a share settings box at the bottom with two options that allow you to share your own custom menu styles/layouts. One option shares the layout (where buttons are on screen) and the other shares the style of the buttons.\n\nCustom Mutations also have their own share codes on their own page." },
    { "ONE WINDOW", "You can select the One Window Challenge map from the Survival map list. This will spawn you into Rex Infernus and teleport you shortly afterwards to the challenge map.\n\nYou are walled into a room with perks, GobbleGums, a box, armor, ammo and the Rampage Inducer with a single zombie spawn. Good luck." },
    { "CO-OP", "It is important that every player has the same version of Vega installed to prevent any possible issues. You can see your version in the bottom right of the screen." },
    { "INFO", "This mod has been made over the course of a couple of weeks at this point. There will likely be bugs that I have missed despite a lot of testing, and there may also be incompatibilities with other mods.\n\nPlease report all bugs to me either in the Kronos Discord, a DM on Discord or on Twitter/X @gauty40. Feel free to send me footage and show off your own creations using the mod.\n\nA huge thank you to Mar, Tresop, Clavey, Mal and everyone else who helped with testing and development of the mod! Shout out to Beware The Six for the \"Damned BWT6\" menu music theme.\n\nA special shoutout to Mar for co-developing features and fixes for the 1.1.1 update." },
}
local GUIDE_ROWS = #GUIDE
local function guideSeen()
    local cur = ";" .. read("kronos_bo6_var")
    return cur:find(";vguide=1;", 1, true) ~= nil or cur:sub(-9) == ";vguide=1"
end
local function guideLaunchSet(value)
    local out = {}
    for entry in read("kronos_bo6_var"):gmatch("[^;]+") do if not entry:match("^vguide=") then out[#out + 1] = entry end end
    out[#out + 1] = "vguide=" .. value
    return write("kronos_bo6_var", table.concat(out, ";") .. ";")
end
local function markGuideSeen()
    if guideSeen() or (";" .. read("kronos_bo6_var")):find(";vguide=", 1, true) then return end
    local cur = read("kronos_bo6_var")
    if cur ~= "" and cur:sub(-1) ~= ";" then cur = cur .. ";" end
    write("kronos_bo6_var", cur .. "vguide=1;")
end
function S.openGuide(parent, controller, onClose)
    markGuideSeen()
    if S.panel then call(S.panel, "closeTree") end
    if not S.hidden then S.hidden = hideMenuUI(parent) end
    local backdrop, root, panel = pageShell(parent)
    call(bold(text(panel, "VEGA GUIDE", 96, 86, 1200, 56)), "SetFontSize", PT(38))
    local detailName = bold(text(panel, "", 760, 152, 1060, 44))
    call(detailName, "SetFontSize", PT(30))
    local detailDesc = text(panel, "", 760, 216, 1060, 640)
    call(detailDesc, "SetFontSize", PT(22))
    call(detailDesc, "SetWordWrap", true)
    text(panel, "Up / down to pick a topic. Y / Triangle: show on launch. Back to close.", 96, 872, 1240, 30)
    local toggleLaunch
    local launchTick = get(rawget(_G, "BO7ZMMenuBackground"), "vegaButton")
    if type(launchTick) == "function" then
        local tick
        local function tickText() return guideSeen() and "" or "\226\156\147" end
        local lastToggle = -1000
        toggleLaunch = function()
            local ms = get(rawget(_G, "Engine"), "GetMilliseconds")
            local now = type(ms) == "function" and ms() or 0
            if now - lastToggle < 350 then return true end
            lastToggle = now
            guideLaunchSet(guideSeen() and "0" or "1")
            if tick then call(tick.text, "setText", tickText()) end
            return true
        end
        local okT, built = pcall(launchTick, panel, tickText(), 44, 24, 36, 32, toggleLaunch)
        if okT and type(built) == "table" then
            tick = built
            text(panel, "SHOW ON LAUNCH", 92, 28, 300, 28)
        end
    end
    local buttons, labels, skins = {}, {}, {}
    local selected = 1
    local function close()
        call(backdrop, "closeTree")
        S.panel = nil
        if onClose then onClose(); return end
        restoreMenuUI(S.hidden)
        S.hidden = nil
        call(parent, "processEvent", { name = "gain_focus", controller = controller })
    end
    backArrow(panel, controller, close)
    local painted
    local function paint()
        if painted == selected then return end
        for i in ipairs(GUIDE) do
            if painted == nil or i == painted or i == selected then paintSkin(skins[i], selected == i, false, labels[i]) end
        end
        painted = selected
        call(detailName, "setText", GUIDE[selected][1])
        call(detailDesc, "setText", GUIDE[selected][2])
    end
    for i, topic in ipairs(GUIDE) do
        local index = i
        local button, native, nativeLabel = gameButton(controller)
        position(button, 96, 152 + (i - 1) * (704 / GUIDE_ROWS), 584, 48)
        buttons[i] = button
        skins[i] = skin(button, 584, 48, native)
        labels[i] = nativeLabel or bold(text(button, topic[1], 16, 10, 540, 30))
        position(labels[i], 16, 10, 540, 30)
        bold(labels[i])
        call(labels[i], "setText", topic[1])
        call(labels[i], "SetFontSize", PT(21))
        skins[i].name = topic[1]
        skins[i].textRect = { 16, 10, 540, 30 }
        skins[i].textSize = 21
        skins[i].align = 0
        call(button, "setHandleMouse", true)
        call(button, "setFocusable", true)
        call(button, "registerEventHandler", "button_over", function() selected = index; paint() end)
        call(button, "registerEventHandler", "button_action", function() selected = index; paint(); return true end)
        call(panel, "addElement", button)
    end
    call(root, "registerEventHandler", "button_secondary", function() close(); return true end)
    call(root, "registerEventHandler", "gamepad_button", function(_, event)
        if not event or event.down == false then return end
        if event.button == "secondary" then close(); return true end
        if event.button == "alt2" and toggleLaunch then return toggleLaunch() end
        if event.button ~= "up" and event.button ~= "down" then return end
        selected = (selected - 1 + (event.button == "down" and 1 or -1)) % #GUIDE + 1
        takeFocus(buttons[selected], controller)
        paint()
        return true
    end)
    call(parent, "addElement", backdrop)
    takeFocus(buttons[1], controller)
    paint()
end
function S.firstRunGuide(parent, controller, seenHere, tries)
    if S.panel or read("vega_guide_session") == "1" then return end
    tries = tries or 0
    local raw = read("kronos_bo6_var")
    if guideSeen() or seenHere then
        local cur = read("kronos_bo6_var")
        if not cur:match("vguide=1;$") or (";" .. cur):find(";vguidel=", 1, true) then
            local out = {}
            for entry in cur:gmatch("[^;]+") do if entry ~= "vguide=1" and not entry:match("^vguidel=") then out[#out + 1] = entry end end
            out[#out + 1] = "vguide=1"
            write("kronos_bo6_var", table.concat(out, ";") .. ";")
        end
        write("vega_guide_session", "1")
        return
    end
    if not (";" .. raw):find(";vguide=", 1, true) and tries < 30 then
        local timer = call(parent, "Wait", 500)
        if timer then timer.onComplete = function() pcall(S.firstRunGuide, parent, controller, nil, tries + 1) end end
        return
    end
    write("vega_guide_session", "1")
    S.openGuide(parent, controller)
end

local function optionScope(option) return option[3]:lower():find("per player", 1, true) and "PLAYER" or "HOST" end

local SHARE_KEYS = { zmpos = true, zmalign = true, zmbg = true, zmbtn = true, zmmusic = true, btnstyle = true,
    panelstyle = true, pausemenu = true, pgtheme = true, vega_custom_background = true, vegapreset = true,
    namergb = true, gumrgb = true, mapselecttheme = true, mapselectcolour = true, zmhud = true, vegaenh = true,
    zmbst = true, zmeqw = true }

local LAYOUT_DEFAULTS = { { "zmpos", "" }, { "zmalign", "left" }, { "zmbtn", "" }, { "zmbst", "" }, { "zmeqw", "1" } }
local function shareKey(k) return SHARE_KEYS[k] or (#k > 2 and (k:sub(3) == "btn" or k:sub(3) == "music")) end

local SHARE_ALIAS = { zmpos = "p", zmalign = "a", zmbg = "g", zmbtn = "b", zmmusic = "m", btnstyle = "s",
    panelstyle = "l", pausemenu = "u", pgtheme = "t", vega_custom_background = "c", vegapreset = "r",
    namergb = "n", gumrgb = "q", mapselecttheme = "x", mapselectcolour = "o", zmhud = "h", vegaenh = "e" }
local SHARE_FULL = {}
for k, a in pairs(SHARE_ALIAS) do SHARE_FULL[a] = k end

local function shareCheck(body)
    local h = 0
    for i = 1, #body do h = (h * 31 + body:byte(i)) % 46656 end
    local digits, out = "0123456789abcdefghijklmnopqrstuvwxyz", ""
    for _ = 1, 3 do out = digits:sub(h % 36 + 1, h % 36 + 1) .. out; h = math.floor(h / 36) end
    return out
end

local B64 = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_!"
local function enc64(n, width)
    n = math.max(0, math.floor(tonumber(n) or 0))
    local out = ""
    repeat out = B64:sub(n % 64 + 1, n % 64 + 1) .. out; n = math.floor(n / 64) until n == 0 and (not width or #out >= width)
    return out
end
local function dec64(s)
    local n = 0
    for i = 1, #s do
        local d = B64:find(s:sub(i, i), 1, true)
        if not d then return nil end
        n = n * 64 + d - 1
    end
    return n
end
local function nameTag(name)
    local h = 0
    for i = 1, #name do h = (h * 31 + name:byte(i)) % 4096 end
    return enc64(h, 2)
end
local function listCodec(list)
    return function(v) for i, x in ipairs(list) do if x == v then return B64:sub(i, i) end end; return "~" .. v end,
        function(v) if v:sub(1, 1) == "~" then return v:sub(2) end; return list[(dec64(v) or -1) + 1] end
end

local function tagCodec(names)
    local function has(v) for _, x in ipairs(names()) do if x == v then return true end end end
    return function(v) return has(v) and nameTag(v) or ("~" .. v) end,
        function(v)
            if v:sub(1, 1) == "~" then return v:sub(2) end
            for _, x in ipairs(names()) do if nameTag(x) == v then return x end end
        end
end
local function bgApi(name)
    local f = get(rawget(_G, "BO7ZMMenuBackground"), name)
    if type(f) ~= "function" then return {} end
    local ok, list = pcall(f)
    return ok and type(list) == "table" and list or {}
end
local function styleNames() local l = { "auto" }; for _, id in ipairs(bgApi("buttonStyleIds")) do l[#l + 1] = id end; return l end
local function presetNames()
    local f = get(rawget(_G, "VegaPresets"), "list")
    local ok, list = false, nil
    if type(f) == "function" then ok, list = pcall(f) end
    return ok and type(list) == "table" and list or { "custom" }
end
local tintEnc, tintDec = listCodec({ "default", "ffffff", "a47bff", "ff7a2a", "f5c328", "ff4a4a", "5ee07a", "4aa8ff", "3cf0ff", "ff6ad5" })
local musicEnc, musicDec = listCodec({ "default", "damned_bo2", "damned_bwt6" })
local alignEnc, alignDec = listCodec({ "left", "right", "center" })
local themeEnc, themeDec = listCodec({ "blue", "black" })
local colourEnc, colourDec = listCodec({ "original", "purple", "blue", "cyan", "green", "orange", "red" })
local bgEnc, bgDec = tagCodec(function() return bgApi("backgroundNames") end)
local _, styleTagDec = tagCodec(styleNames)
local function styleText(id)
    local st = get(rawget(_G, "VegaButtonStyles"), id)
    if tostring(id):match("^hud_%d+$") and type(st) == "table" and st.label then return "@" .. st.label end
    return id
end
local function styleFromText(text)
    if text:sub(1, 1) ~= "@" then return text end
    for _, id in ipairs(styleNames()) do
        local st = get(rawget(_G, "VegaButtonStyles"), id)
        if type(st) == "table" and st.label == text:sub(2) then return id end
    end
end
local function styleEnc(v) return "~" .. styleText(v) end
local function styleDec(v)
    if v:sub(1, 1) == "~" then return styleFromText(v:sub(2)) end
    return styleTagDec(v)
end
local EL64 = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_!"
local function elStyleEnc(v)
    local ids, out = bgApi("elementStyleIds"), {}
    for i = 1, #v - 2, 3 do
        local id = ids[EL64:find(v:sub(i + 2, i + 2), 1, true) or 0]
        if id then out[#out + 1] = v:sub(i, i + 1) .. ":" .. styleText(id) end
    end
    return "!" .. table.concat(out, ",")
end
local function elStyleDec(v)
    if v:sub(1, 1) ~= "!" then return v end
    local ids, out = bgApi("elementStyleIds"), {}
    for tag, text in v:sub(2):gmatch("(..):([^,]+)") do
        local id = styleFromText(text)
        for i, x in ipairs(ids) do if x == id and i <= #EL64 then out[#out + 1] = tag .. EL64:sub(i, i) end end
    end
    return table.concat(out)
end
local presetEnc, presetDec = tagCodec(presetNames)
local POS_SECTIONS = { "modes", "tabs", "extras", "additional", "weapons", "challenges", "gums", "party", "invite",
    "voice", "doublexp", "settings", "logo", "titleimage", "back", "radio" }
local POS_INDEX = {}
for i, n in ipairs(POS_SECTIONS) do POS_INDEX[n] = i - 1 end

local function posEnc(v)
    if v:sub(1, 1) == "@" then return v:sub(2) end
    local out, lastX, lastY = {}, nil, nil
    for item in v:gmatch("[^|]+") do
        local n, dx, dy, on, pct, pcty = item:match("^(%a+),(-?%d+),(-?%d+),(%d),?(%d*),?(%d*)$")
        dx, dy, pct = tonumber(dx), tonumber(dy), tonumber(pct) or 100
        pcty = tonumber(pcty) or pct
        if not n or not POS_INDEX[n] or math.abs(dx) > 2047 or math.abs(dy) > 2047 or pct > 4095 or pcty > 4095 then return "~" .. v end
        local scaled = pct ~= 100 or pcty ~= 100
        out[#out + 1] = B64:sub(POS_INDEX[n] + (on == "1" and 16 or 0) + (scaled and 32 or 0) + 1, POS_INDEX[n] + (on == "1" and 16 or 0) + (scaled and 32 or 0) + 1)

            .. ((dx == lastX and dy == lastY) and "." or (enc64(dx + 2048, 2) .. enc64(dy + 2048, 2))) .. (scaled and (enc64(pct, 2) .. enc64(pcty, 2)) or "")
        lastX, lastY = dx, dy
    end
    return table.concat(out)
end
local function posDec(v)
    if v:sub(1, 1) == "~" then return v:sub(2) end
    local out, i, lastX, lastY = {}, 1, nil, nil
    while i <= #v do
        local head = dec64(v:sub(i, i))
        if not head then return nil end
        local scaled = head >= 32
        local s = POS_SECTIONS[head % 16 + 1]
        local dx, dy
        if v:sub(i + 1, i + 1) == "." then
            dx, dy = lastX, lastY
            i = i + 2
        else
            dx, dy = dec64(v:sub(i + 1, i + 2)), dec64(v:sub(i + 3, i + 4))
            i = i + 5
        end
        if not dx or not dy then return nil end
        lastX, lastY = dx, dy
        local item = s .. "," .. (dx - 2048) .. "," .. (dy - 2048) .. "," .. (math.floor(head / 16) % 2)
        if scaled then
            item = item .. "," .. (dec64(v:sub(i, i + 1)) or 100) .. "," .. (dec64(v:sub(i + 2, i + 3)) or 100)
            i = i + 4
        end
        out[#out + 1] = item
    end
    return table.concat(out, "|")
end

function S.packPos(plain)
    if plain == "" then return "" end
    local packed = posEnc(plain)
    return packed:sub(1, 1) == "~" and plain or ("@" .. packed)
end
function S.unpackPos(s)
    if s:sub(1, 1) == "@" then return posDec(s:sub(2)) or "" end
    return s
end
local function codecFor(k)
    if k == "namergb" or k == "gumrgb" then return tintEnc, tintDec end
    if k:sub(3) == "music" then return musicEnc, musicDec end
    if k == "zmalign" then return alignEnc, alignDec end
    if k == "zmpos" then return posEnc, posDec end
    if k == "zmbg" or k == "vega_custom_background" then return bgEnc, bgDec end
    if k == "btnstyle" then return styleEnc, styleDec end
    if k == "zmbst" then return elStyleEnc, elStyleDec end
    if k == "vegapreset" then return presetEnc, presetDec end
    if k == "mapselecttheme" then return themeEnc, themeDec end
    if k == "mapselectcolour" then return colourEnc, colourDec end
    if k == "vegaenh" then return enc64, function(v) local n = dec64(v); return n and tostring(n) end end
end

local V4_ORDER = { "zmpos", "zmbtn", "zmalign", "zmbg", "vega_custom_background", "zmmusic", "btnstyle",
    "panelstyle", "pausemenu", "pgtheme", "vegapreset", "namergb", "gumrgb", "mapselecttheme", "mapselectcolour",
    "zmhud", "vegaenh", "zmbst", "zmeqw" }
local SETTINGS_ORDER = { "zmbg", "vega_custom_background", "zmmusic", "btnstyle", "panelstyle", "pausemenu",
    "pgtheme", "vegapreset", "namergb", "gumrgb", "mapselecttheme", "mapselectcolour", "zmhud", "vegaenh" }
local LAYOUT_ORDER = { "zmpos", "zmbtn", "zmalign", "zmeqw", "zmbst" }
local LAYOUT_KEY, LAYOUT_DEFAULT = {}, {}
for _, k in ipairs(LAYOUT_ORDER) do LAYOUT_KEY[k] = true end
for _, d in ipairs(LAYOUT_DEFAULTS) do LAYOUT_DEFAULT[d[1]] = d[2] end
local function slotsOf(order) local t = {} for i, k in ipairs(order) do t[k] = i end return t end
local function sharedStore()
    local store = {}
    for entry in read("kronos_bo6_var"):gmatch("[^;]+") do
        local k, v = entry:match("^([^=]+)=(.*)$")
        if k and shareKey(k) and store[k] == nil then store[k] = v end
    end
    local bgGet = get(rawget(_G, "BO7ZMMenuBackground"), "storeGet")
    if store.zmpos == nil and type(bgGet) == "function" then
        local ok, v = pcall(bgGet, "zmpos")
        if ok and v ~= nil then store.zmpos = v end
    end
    for _, d in ipairs(LAYOUT_DEFAULTS) do if store[d[1]] == nil then store[d[1]] = d[2] end end
    if store.btnstyle == nil then store.btnstyle = "auto" end
    return store
end
local function buildCode(prefix, order, extras)
    local store, slot, fields = sharedStore(), slotsOf(order), {}

    if store.vega_custom_background == store.zmbg then store.vega_custom_background = nil end
    for i, k in ipairs(order) do
        local v, enc = store[k] or "", codecFor(k)
        fields[i] = (enc and v ~= "") and enc(v) or v
    end
    if extras then
        for k, v in pairs(store) do
            if not slot[k] and not LAYOUT_KEY[k] and v ~= "" then
                local enc = codecFor(k)
                fields[#fields + 1] = k .. "=" .. (enc and enc(v) or v)
            end
        end
    end
    local body = table.concat(fields, ";")
    return prefix .. body .. "#" .. shareCheck(body)
end
function S.exportCode() return buildCode("V5:", SETTINGS_ORDER, true) end
function S.exportLayoutCode() return buildCode("L1:", LAYOUT_ORDER, false) end

local function readFields(body, order)
    local incoming, i = {}, 0
    for field in (body .. ";"):gmatch("([^;]*);") do
        i = i + 1
        local k, v = order[i], field
        if not k then k, v = field:match("^([^=]+)=(.*)$") end
        local layoutSlot = k and order[i] == k and LAYOUT_KEY[k]
        if k and shareKey(k) and (v ~= "" or layoutSlot) then
            if v == "" then
                v = LAYOUT_DEFAULT[k] or ""
            else
                local _, dec = codecFor(k)

                if dec then v = dec(v) end
            end
            if v ~= nil then incoming[k] = v end
        end
    end
    if incoming.zmbg and not incoming.vega_custom_background then incoming.vega_custom_background = incoming.zmbg end
    return incoming
end

local PART = 145
function S.shareParts(code)
    if #code <= 150 then return { code } end
    local n = math.ceil(#code / PART)
    local parts = {}
    for i = 1, n do parts[i] = "VP" .. i .. n .. ":" .. code:sub((i - 1) * PART + 1, i * PART) end
    return parts
end

function S.collectPart(text)
    local i, n, piece = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", ""):match("^VP(%d)(%d):(.*)$")
    if not i then return text end
    i, n = tonumber(i), tonumber(n)
    if not S.partBuf or S.partBuf.n ~= n then S.partBuf = { n = n, got = {} } end
    S.partBuf.got[i] = piece
    local have = 0
    for k = 1, n do if S.partBuf.got[k] then have = have + 1 end end
    if have < n then return nil, "Got part " .. i .. " of " .. n .. ". Paste the other part" .. (n - have > 1 and "s" or "") .. "." end
    local whole = table.concat(S.partBuf.got, "", 1, n)
    S.partBuf = nil
    return whole
end

function S.importCode(code)
    code = tostring(code or ""):gsub("^%s+", ""):gsub("%s+$", "")
    local version, body, check = code:match("^([VL]%d):(.*)#(%w%w%w)$")
    local orders = { V4 = V4_ORDER, V5 = SETTINGS_ORDER, L1 = LAYOUT_ORDER }
    if body and orders[version] and shareCheck(body) == check then return S.storeShared(readFields(body, orders[version])) end
    if body and shareCheck(body) ~= check then body = nil end
    if not body and (code:match("^V[2-5]:") or code:match("^L%d:")) then
        return nil, "the code is incomplete (" .. #code .. " characters arrived); copy it again with COPY"
    end
    local legacy = not body
    if legacy then body = code:match("^VEGA1:(.*)$") end
    if not body then return nil, "not a Vega settings code" end
    local incoming, n = {}, 0
    for entry in body:gmatch("[^;]+") do
        local k, v = entry:match("^([^=]+)=([^=]*)$")
        if k and not legacy then k = SHARE_FULL[k] or k end
        if k and shareKey(k) and not incoming[k] then incoming[k] = v; n = n + 1 end
    end
    if incoming.vega_custom_background == "^" then incoming.vega_custom_background = incoming.zmbg end

    if legacy and #code >= 150 then return nil, "this old code was cut off by the text box; copy a new one with COPY" end
    if n == 0 then return nil, "no Vega settings in that code" end
    return S.storeShared(incoming)
end

function S.storeShared(incoming)
    local n = 0
    for _ in pairs(incoming) do n = n + 1 end
    if n == 0 then return nil, "no Vega settings in that code" end
    local bgSet = get(rawget(_G, "BO7ZMMenuBackground"), "storeSet")
    if incoming.zmpos ~= nil and type(bgSet) == "function" then
        local ok, saved = pcall(bgSet, "zmpos", incoming.zmpos)
        if ok and saved then incoming.zmpos = nil end
    end
    local out = {}
    for entry in read("kronos_bo6_var"):gmatch("[^;]+") do
        local k = entry:match("^([^=]+)=")
        if not (k and incoming[k]) then out[#out + 1] = entry end
    end
    for k, v in pairs(incoming) do out[#out + 1] = k .. "=" .. v end
    if not write("kronos_bo6_var", table.concat(out, ";") .. ";") then return nil, "could not save" end
    return n
end
assert(shareKey("zmbtn") and shareKey("mpmusic") and shareKey("vegaenh") and not shareKey("vmut") and not shareKey("bo7cp") and not shareKey("melee") and not shareKey("btn"), "share key filter")
local ENH_ROWS = 8
function S.open(parent, controller)
    if S.ensureScheduler then S.ensureScheduler() end
    if S.panel then call(S.panel, "closeTree") end
    if S.hidden then restoreMenuUI(S.hidden) end
    S.hidden = hideMenuUI(parent)
    local backdrop, root, panel = pageShell(parent)
    call(bold(text(panel, "ENHANCEMENTS", 96, 96, 1200, 56)), "SetFontSize", PT(38))
    local detailName = bold(text(panel, "", 1372, 150, 448, 40))
    call(detailName, "SetFontSize", PT(26))
    local detailState = text(panel, "", 1372, 200, 448, 28)
    local detailDesc = text(panel, "", 1372, 260, 448, 330)
    call(detailDesc, "SetFontSize", PT(18))
    call(detailDesc, "SetWordWrap", true)
    local status = text(panel, "", 1372, 620, 448, 120)
    call(status, "SetFontSize", PT(18))
    call(status, "SetWordWrap", true)
    text(panel, "Selections save automatically. HOST options follow the host's setting in co-op; PLAYER options are your own. GUIDE (or X / Square) explains every Vega feature.", 96, 872, 1240, 30)
    local copyCode, pasteCode, openShare

    local function shownCode() return S.shareKind == "layout" and S.exportLayoutCode() or S.exportCode() end
    local bar = codeBar(backdrop, panel, "SHARE SETTINGS", "COPY puts your settings code on the clipboard; PASTE (or the box) takes a friend's.",
        function(row) copyCode(row) end, function(row) pasteCode(row) end, function(row) openShare(nil, row) end)

    local kindButton
    local function kindText() return S.shareKind == "layout" and "SHOWING: LAYOUT CODE" or "SHOWING: SETTINGS CODE" end
    local vegaButton = get(rawget(_G, "BO7ZMMenuBackground"), "vegaButton")
    if type(vegaButton) == "function" then
        local okK, built = pcall(vegaButton, panel, kindText(), 330, 936, 300, 32, function()
            S.shareKind = S.shareKind == "layout" and "settings" or "layout"
            if kindButton then call(kindButton.text, "setText", kindText()) end
            call(status, "setText", S.shareKind == "layout" and "Layout code: menu positions, sizes, button order, alignment, widths and per-button styles."
                or "Settings code: background, button style, colours, music, toggles, HUD layout and enhancements.")
            bar.show(S.shareParts(shownCode()))
        end)
        if okK then kindButton = built end
    end
    local buttons, labels, states, skins, pos = {}, {}, {}, {}, {}

    local share = #OPTIONS + 1
    local selected, lastCol = 1, 0
    local editor
    local fmPopup, paint
    local function applyOption(index)
        if S.optSave(loadMask(), OPTIONS[index]) then
            call(status, "setText", "Saved.")
            S.sendIn = 0
            paint()
        else call(status, "setText", "Could not save the setting.") end
    end
    local function closeFmPopup()
        if fmPopup then call(fmPopup, "closeTree"); fmPopup = nil end
    end
    local function acceptFmPopup(index)
        closeFmPopup()
        if not on(loadMask(), 1024) then applyOption(index) end
        call(buttons[index], "processEvent", { name = "gain_focus", controller = controller })
        return true
    end
    local function showFmPopup(index)
        closeFmPopup()
        local box = make("UIElement")
        position(box, 560, 330, 800, 330)
        call(box, "SetPriority", 1200)
        rect(box, 0, 0, 800, 330, SKIN.fill, 0.97)
        for _, e in ipairs({ { 0, 0, 800, 2 }, { 0, 328, 800, 2 }, { 0, 0, 2, 330 }, { 798, 0, 2, 330 } }) do rect(box, e[1], e[2], e[3], e[4], SKIN.frameFocus) end
        local title = bold(text(box, "ATTENTION!", 0, 28, 800, 50))
        call(title, "SetFontSize", PT(38))
        call(title, "SetRGB", SKIN.warn)
        centerText(title)
        local body = text(box, "The music player WILL NOT WORK unless you move the audio files from inside kronos/mods/vega_menu into kronos/assets/Audio", 60, 100, 680, 120)
        call(body, "SetFontSize", PT(24))
        call(body, "SetWordWrap", true)
        centerText(body)
        call(panel, "addElement", box)
        fmPopup = box
        local vb = get(rawget(_G, "BO7ZMMenuBackground"), "vegaButton")
        if type(vb) == "function" then
            local okA, accept = pcall(vb, box, "ACCEPT", 300, 250, 200, 44, function() acceptFmPopup(index) end)
            if okA and type(accept) == "table" then call(accept.element, "processEvent", { name = "gain_focus", controller = controller }) end
        end
    end
    local function close()
        call(backdrop, "closeTree")
        S.panel = nil
        restoreMenuUI(S.hidden)
        S.hidden = nil
        call(parent, "processEvent", { name = "gain_focus", controller = controller })
    end
    backArrow(panel, controller, close)
    local toggleTheme = themeToggle(panel, function() S.open(parent, controller) end)
    local function openGuide() S.openGuide(parent, controller, function() S.open(parent, controller) end) end
    local guideButton
    if type(vegaButton) == "function" then
        local okG, built = pcall(vegaButton, panel, "GUIDE", 1640, 104, 180, 40, openGuide)
        if okG and type(built) == "table" then guideButton = built end
    end
    paint = function()
        local mask = loadMask()
        for i, option in ipairs(OPTIONS) do
            local enabled = S.optOn(mask, option)
            call(labels[i], "setText", option[1])
            call(states[i], "setText", enabled and "ON" or "OFF")
            call(states[i], "SetRGB", enabled and SKIN.frameFocus or SKIN.off)
            skins[i].name = option[1]
            paintSkin(skins[i], selected == i, enabled, labels[i])
        end

        bar.paint(selected == share)
        if guideButton then call(guideButton.text, "SetRGB", selected == share + 1 and SKIN.frameFocus or 0xffffff) end
        bar.show(S.shareParts(shownCode()))
        local option = OPTIONS[selected]
        if guideButton and selected == share + 1 then
            call(detailName, "setText", "VEGA GUIDE")
            call(detailState, "setText", "")
            call(detailDesc, "setText", "Open the Vega Guide, which explains every Vega feature.")
        elseif selected == share then
            call(detailName, "setText", "SHARE SETTINGS")
            call(detailState, "setText", "")
            call(detailDesc, "setText", "Your Vega settings code (menu, HUD layout, button style, backgrounds and enhancements; not other mods' settings or mutations, which have their own code). Copy it with Ctrl+A, Ctrl+C to share. To use a friend's code, paste it with Ctrl+V and press Enter. Reopen the menus (or luireload) to see every change.")
        elseif option then
            local enabled = S.optOn(mask, option)
            call(detailName, "setText", option[1])
            local storageOff = (option[2] == 8 or option[2] == 16) and read("vega_storage_status") == "off_no_perks"
            call(detailState, "setText", (enabled and "ENABLED" or "DISABLED") .. "  |  " .. optionScope(option) .. " SETTING"
                .. (storageOff and "  |  OFF LAST MATCH: NO PERKS" or ""))
            call(detailState, "SetRGB", enabled and SKIN.frameFocus or SKIN.off)
            call(detailDesc, "setText", option[3])
        else
            call(detailName, "setText", "BACK")
            call(detailState, "setText", "")
            call(detailDesc, "setText", "Return to the previous menu.")
        end
    end
    local function applyShare(code)
        if not code then call(status, "setText", "Share box closed."); return end
        local whole, progress = S.collectPart(code)
        if not whole then call(status, "setText", progress); return end
        code = whole
        if code == S.exportCode() or code == S.exportLayoutCode() then call(status, "setText", "Code unchanged."); return end
        local n, why = S.importCode(code)
        call(status, "setText", n and ("Imported " .. n .. " settings. Layout changes show on the main menu; reopen menus (or luireload) for the rest.") or ("Not imported: " .. tostring(why) .. "."))
        if n then
            local refresh = get(rawget(_G, "BO7ZMMenuBackground"), "refreshLayout")
            if type(refresh) == "function" then pcall(refresh) end
        end
        S.sendIn = 0
        paint()
    end

    openShare = function(prefill, row)
        if not editor then call(status, "setText", "Text box unavailable in this menu."); return end
        row = row or 1
        bar.editing(true, row)
        local r = bar.rows[row].rect
        editor.open(r[1], r[2], r[3], r[4], prefill or S.shareParts(shownCode())[bar.index(row)] or "", function(code)
            bar.editing(false, row)
            applyShare(code)
        end)
    end
    copyCode = function(row)
        local parts = S.shareParts(shownCode())
        local at = bar.index(row)
        local ok = parts[at] and copyText(parts[at])
        if not ok then call(status, "setText", "Copy failed."); return end
        call(status, "setText", #parts == 1 and ((S.shareKind == "layout" and "Layout" or "Settings") .. " code copied to the clipboard.")
            or ("Copied part " .. at .. " of " .. #parts .. ". A friend pastes each part into either box, in any order."
                .. (#parts > 2 and row == 2 and " The second box now shows the next part." or "")))
        if #parts > 2 and row == 2 then
            bar.page = at >= #parts and 2 or at + 1
            bar.show(parts)
        end
    end
    pasteCode = function(row)
        local clip = clipboardText()
        if clip then applyShare(clip) return end
        openShare("", row)
        call(status, "setText", "Press Ctrl+V, then Enter." .. (S.partBuf and " Then paste the other box." or ""))
    end
    for i = 1, #OPTIONS do
        local index = i
        local col, row = math.floor((i - 1) / ENH_ROWS), (i - 1) % ENH_ROWS
        pos[i] = { col = col, row = row }
        local button, native, nativeLabel = gameButton(controller)
        position(button, 96 + col * 600, 176 + row * 86, 584, 74)
        buttons[i] = button
        skins[i] = skin(button, 584, 74, native)
        local name = OPTIONS[i][1]

        local textY = OPTIONS[i] and 10 or 18
        labels[i] = nativeLabel or bold(text(button, name, 16, textY, 420, 30))
        position(labels[i], 16, textY, 420, 30)
        bold(labels[i])
        call(labels[i], "setText", name)
        call(labels[i], "SetFontSize", PT(22))
        skins[i].name = name
        skins[i].textRect = { 16, textY, 420, 30 }
        skins[i].textSize = 22
        skins[i].align = 0
        if OPTIONS[i] then
            states[i] = text(button, "", 584 - 116, 18, 100, 30)
            call(states[i], "SetFontSize", PT(20))
            call(states[i], "SetAlignment", 2)
            local scope = text(button, optionScope(OPTIONS[i]), 16, 42, 200, 20)
            call(scope, "SetFontSize", PT(14))
            call(scope, "SetRGB", SKIN.off)
        end
        call(button, "setHandleMouse", true)
        call(button, "setFocusable", true)
        call(button, "registerEventHandler", "button_over", function() selected = index; lastCol = col; paint() end)
        call(button, "registerEventHandler", "button_action", function()
            if fmPopup then return true end
            if OPTIONS[index][2] == 1024 and not on(loadMask(), 1024) then showFmPopup(index); return true end
            applyOption(index)
            return true
        end)
        call(panel, "addElement", button)
    end
    buttons[share] = bar.button
    pos[share] = { row = ENH_ROWS }
    call(bar.button, "registerEventHandler", "button_over", function() selected = share; paint() end)
    if guideButton then
        buttons[share + 1] = guideButton.element
        pos[share + 1] = { col = 1, row = -1 }
        call(guideButton.element, "addEventHandler", "button_over", function() selected = share + 1; lastCol = 1; paint() end)
    end

    editor = makeEditor(panel, controller)
    call(root, "registerEventHandler", "button_secondary", function() if fmPopup then closeFmPopup() else close() end; return true end)
    call(root, "registerEventHandler", "gamepad_button", function(_, event)
        if not event or event.down == false then return end
        if fmPopup then
            if event.button == "primary" then
                for i, option in ipairs(OPTIONS) do if option[2] == 1024 then return acceptFmPopup(i) end end
            end
            if event.button == "secondary" then closeFmPopup() end
            return true
        end
        if event.button == "secondary" then close(); return true end
        if event.button == "alt2" then return toggleTheme() end
        if event.button == "alt1" then openGuide(); return true end
        if event.button == "primary" and guideButton and selected == share + 1 then openGuide(); return true end
        if not (event.button == "up" or event.button == "down" or event.button == "left" or event.button == "right") then return end
        selected = gridMove(pos, selected, event.button, lastCol)
        if pos[selected].col then lastCol = pos[selected].col end
        call(buttons[selected], "processEvent", { name = "gain_focus", controller = controller })
        paint()
        return true
    end)
    call(parent, "addElement", backdrop)
    call(buttons[1], "processEvent", { name = "gain_focus", controller = controller })
    paint()
end
S.MENU_NAMES = { "ZMArsenalMenu", "zmarsenalmenu", "ZMCraftingMenu" }
local function menuOpen()
    local check = get(get(rawget(_G, "LUI"), "FlowManager"), "IsInStack")
    if type(check) ~= "function" then return false end
    for _, name in ipairs(S.MENU_NAMES) do
        local ok, open = pcall(check, name)
        if ok and (open == true or open == 1) then return true end
    end
    local pause = get(rawget(_G, "CoD"), "GetPauseMenuFromCurrentContext")
    if type(pause) == "function" then
        local ok, name = pcall(pause)
        if ok and name then local good, open = pcall(check, name); if good and (open == true or open == 1) then return true end end
    end
    return false
end
local function rootForHud()
    local lui = rawget(_G, "LUI")
    local f = get(get(lui, "UIRoot"), "GetRootForControllerIndex")
    if type(f) == "function" then local ok, root = pcall(f, 0); if ok and root then return root end end
    f = get(lui, "GetRoot")
    if type(f) == "function" then local ok, root = pcall(f); if ok then return root end end
end
local SONG_CATALOGS = {
    { "Magic", "Pareidolia Instrumental", "Pareidolia" },
    { "All We Are", "Sam's Dream" },
    { "Sam's Dream" },
    { "Elena Siegman - Turn to Ashes" },
    { "Vicky Psarakis - No One There" },
    { "Malukah - Evencry" },
    { "Megan Rice - Come Back Down" },
    { "HEADPHONE SONG" },
    {},
}

local CUSTOM_SONGS = {
    { "Bring me the Horizon - Dehumanized" },
    { "Bad Omens - Artificial Suicide" },
    { "Malukah - Falling to Pieces" },
    { "Cristina Scabbia - Destroy Something Beautiful" },
    { "Vicky Psarakis - Slave" },
    { "Malukah - Drowning" },
    { "Elena Siegman - Archangel" },
    { "Elena Siegman & Malukah - The Gift" },
    { "Elena Siegman - 115" },
    { "Elena Siegman - Beauty Of Annihilation" },
    { "Vicky Psarakis - No One There", 5 },
    { "Malukah - Evencry", 6 },
    { "Elena Siegman - Turn to Ashes", 4 },
    { "Megan Rice - Come Back Down", 7 },
    { "Malukah - Where Are We Going" },
    { "Malukah - Always Running" },
    { "Brian Tuey - Samantha's Desire" },
    { "Clark S. Nova - We All Fall Down" },
    { "Avenged Sevenfold - Shepherd of Fire" },
    { "Clark S. Nova - Carrion" },
    { "James McCawley - Love Song For a Deadman" },
    { "Ultimis - Jingle Bells" },
    { "Sledges - Disgusting" },
}
for catalog, songs in ipairs(SONG_CATALOGS) do
    for _, track in ipairs(CUSTOM_SONGS) do
        if track[2] ~= catalog then songs[#songs + 1] = track[1] end
    end
end

local function pickerState()
    local omnvar = get(rawget(_G, "Game"), "getomnvar")
    local ok, code = false, 0
    if type(omnvar) == "function" then ok, code = pcall(omnvar, 0, "ui_killcam_killedby_attachment1") end
    code = ok and tonumber(code) or 0
    if code == 1 or (code >= 2000 and code < 2100) then return "ready" end
    if code >= 2 and code < 2000 then return math.floor((code - 2) / 16) .. "|" .. ((code - 2) % 16) end
    return read("vega_peekfm_picker")
end

local function pauseCatalog()
    local omnvar = get(rawget(_G, "Game"), "getomnvar")
    local ok, code = false, 0
    if type(omnvar) == "function" then ok, code = pcall(omnvar, 0, "ui_killcam_killedby_attachment1") end
    code = ok and tonumber(code) or 0
    if code >= 2000 and code < 2100 then return code - 2000 end
end

local function sendSongPicker(ticket, action)
    local notify = get(rawget(_G, "Engine"), "NotifyServer")
    if ticket == "P" then
        if action < 2 or type(notify) ~= "function" then return false end
        return pcall(notify, "perk_choice_purchase", 32100 + action - 1)
    end
    if type(notify) == "function" then
        return pcall(notify, "perk_choice_purchase", 30000 + ticket * 32 + action)
    end
end

local function songPickerMenuOpen()
    if menuOpen() then return true end
    local panel = get(rawget(_G, "GLOBAL_PANEL"), "MENU_NAME")
    local inStack = get(get(rawget(_G, "LUI"), "FlowManager"), "IsInStack")
    if panel and type(inStack) == "function" then
        local ok, open = pcall(inStack, panel)
        return ok and (open == true or open == 1)
    end
    return false
end

function S.closeSongPicker(action, treeClosing)
    local picker = S.songPicker
    if not picker then return end
    S.songPicker = nil
    if action ~= nil then
        S.songDismissed = picker.ticket
        sendSongPicker(picker.ticket, action)
    end
    if picker.rootClass.ProcessEventNow == picker.inputHandler then
        picker.rootClass.ProcessEventNow = picker.previousInput
    end
    if picker.hudInput and get(picker.hudInput, "TrapsInput") == picker.trapInput then
        picker.hudInput.TrapsInput = picker.previousTrap
    end
    pcall(picker.keycatch, picker.element, picker.controller, false)
    if not treeClosing then call(picker.element, "closeTree") end
end

local function selectSong(picker, choice)
    picker.choice = choice
    picker.first = math.floor((choice - 1) / #picker.labels) * #picker.labels
    for i, label in ipairs(picker.labels) do
        local index = picker.first + i
        local selected = index == choice
        local title = picker.songs[index]
        call(label, "setText", title and ((selected and ">  " or "    ") .. title) or "")
        call(label, "SetRGB", selected and 0xffffff or 0xd9dae0)
        call(picker.rows[i], "SetAlpha", selected and 0.14 or 0)
    end
end

local SONG_UP = { up = true, up_arrow = true, uparrow = true, forward = true, move_forward = true }
local SONG_DOWN = { down = true, down_arrow = true, downarrow = true, back = true, move_back = true }
local SONG_PLAY = { primary = true, enter = true, kp_enter = true, space = true, gostand = true }
local SONG_CLOSE = { secondary = true, escape = true }

local SONG_INPUT_EVENTS = {
    gamepad_button = true, gamepad_sticks = true, mousedown = true, mouseup = true,
}
local function songInputName(picker, event)
    local controller = event.controller or event.controllerIndex
    if controller ~= nil and controller ~= picker.controller then return end
    local name = event.name
    if SONG_INPUT_EVENTS[name] then return name end
    return picker.inputNames[name]
end

local function songPickerInput(picker, event, name)
    local function move(delta)
        selectSong(picker, (picker.choice - 1 + delta) % #picker.songs + 1)
    end
    local function play(choice)
        if sendSongPicker(picker.ticket, choice + 1) then
            picker.finishing = true
            if picker.ticket == "P" then S.closeSongPicker() end
        end
    end
    if name == "gamepad_button" then
        local button = picker.inputButtons[event.button] or event.button
        local key = type(event.key) == "string" and event.key:upper() or event.key
        if key == "ENTER" or key == "KP_ENTER" then button = "enter"
        elseif key == "ESCAPE" then button = "escape" end
        if button == "options" then
            if event.down then S.closeSongPicker(0) end
            return false
        end
        if SONG_CLOSE[button] then
            if not event.down then S.closeSongPicker(0) end
        elseif not picker.finishing then
            if SONG_PLAY[button] then
                if event.down then picker.confirm = button
                elseif picker.confirm == button then
                    picker.confirm = nil
                    play(picker.choice)
                end
            elseif event.down then
                if SONG_UP[button] or event.bind == "forward" or key == "UPARROW" or key == "MWHEELUP" then move(-1)
                elseif SONG_DOWN[button] or event.bind == "back" or key == "DOWNARROW" or key == "MWHEELDOWN" then move(1) end
            end
        end
        return true
    elseif name == "gamepad_sticks" then
        local left, right = event.leftStickPitch or 0, event.rightStickPitch or 0
        local pitch = math.abs(left) >= math.abs(right) and left or right
        if math.abs(pitch) < 0.3 then
            picker.stickReady = true
        elseif math.abs(pitch) >= 0.55 and picker.stickReady and not picker.finishing then
            picker.stickReady = false
            move(pitch > 0 and -1 or 1)
        end
        return true
    elseif name == "mousedown" or name == "mouseup" then
        if not picker.finishing and name == "mouseup" then
            local button = picker.inputButtons[event.button] or event.button
            if button == "right" then S.closeSongPicker(0)
            elseif button == "left" and event.x and event.y then
                for i, row in ipairs(picker.rows) do
                    local choice = picker.first + i
                    if picker.songs[choice] and call(row, "IsPositionInside", event.x, event.y) then
                        selectSong(picker, choice)
                        play(choice)
                        break
                    end
                end
            end
        end
        return true
    end
end

local function showSongPicker(root, ticket, songs)
    local rootClass = get(rawget(_G, "LUI"), "UIRoot")
    local previousInput = get(rootClass, "ProcessEventNow")
    local keycatch = get(rootClass, "SetLuiLayerKeycatch")
    if type(previousInput) ~= "function" or type(keycatch) ~= "function" then return end
    local view = make("UIElement")
    if not view then return end
    local sw = screenWidth()
    position(view, 0, 0, sw, 1080)
    call(view, "SetPriority", 1300)
    call(view, "SetHandleMouse", false)
    view.id = "VegaPeekFMSongPicker"
    local w, rowHeight = 540, 46
    local rowCount = math.min(6, #songs)
    local h = 137 + rowHeight * rowCount
    local panel = make("UIElement")
    position(panel, math.max(0, (sw - w) / 2), 325, w, h)
    call(view, "addElement", panel)
    local ok, frame = pcall(S.buildHudFrame, panel, w, h, 5)
    if not ok or not frame then
        frame = nil
        rect(panel, 0, 0, w, h, 0x101118, 0.96)
    end

    local heading = bold(text(panel, "93.5 PEEKS F.M.", 26, 20, 488, 36))
    call(heading, "SetWordWrap", false)
    local labels, rows = {}, {}
    for i = 1, rowCount do
        local y = 66 + (i - 1) * rowHeight
        rows[i] = rect(panel, 22, y, 496, 38, 0xffffff, 0)
        labels[i] = text(panel, "", 34, y + 3, 472, 32)
        call(labels[i], "SetFontSize", PT(19))
        call(labels[i], "SetWordWrap", false)
    end
    local footerY = h - 61
    rect(panel, 26, footerY - 3, 488, 1, 0xffffff, 0.25)
    for i, hint in ipairs({ "D-pad / Sticks / Arrows / Wheel   Browse", "A / Enter / Left Click   Play     B / Esc / Right Click   Close" }) do
        local label = text(panel, hint, 26, footerY + 5 + (i - 1) * 23, 488, 25)
        call(label, "SetFontSize", PT(15))
        call(label, "SetWordWrap", false)
        call(label, "SetRGB", 0xd9dae0)
    end
    local picker = {
        element = view, ticket = ticket, songs = songs, labels = labels, rows = rows, frame = frame,
        ticks = 0, stickReady = true, controller = call(root, "GetControllerIndex") or get(root, "_controllerIndex") or 0,
        rootClass = rootClass, previousInput = previousInput, keycatch = keycatch,
        inputNames = {}, inputButtons = {},
    }
    local hash = rawget(_G, "xhash") or rawget(_G, "PushXHash") or H
    if type(hash) == "function" then
        for name in pairs(SONG_INPUT_EVENTS) do picker.inputNames[hash(name)] = name end
        for _, buttons in ipairs({ SONG_UP, SONG_DOWN, SONG_PLAY, SONG_CLOSE, { left = true, right = true, options = true } }) do
            for name in pairs(buttons) do picker.inputButtons[hash(name)] = name end
        end
    end
    picker.inputHandler = function(inputRoot, event)
        if S.songPicker == picker and inputRoot == root then
            local name = songInputName(picker, event)
            if name and songPickerInput(picker, event, name) then return true end
        end
        return previousInput(inputRoot, event)
    end
    local function onClose()
        if S.songPicker == picker then S.closeSongPicker(0, true) end
    end
    call(view, "registerEventHandler", type(hash) == "function" and hash("on_close") or "on_close", onClose)
    call(root, "addElement", view)
    selectSong(picker, 1)
    S.songPicker = picker
    rootClass.ProcessEventNow = picker.inputHandler

    local hudInput = get(root, "HUDInputLayer")
    local previousTrap = get(hudInput, "TrapsInput")
    if type(previousTrap) == "function" then
        picker.hudInput, picker.previousTrap = hudInput, previousTrap
        picker.trapInput = function(layer, event, dispatch)
            if not dispatch and S.songPicker == picker and songInputName(picker, event) then return true end
            return previousTrap(layer, event, dispatch)
        end
        hudInput.TrapsInput = picker.trapInput
    end
    if not pcall(keycatch, view, picker.controller, true) then S.closeSongPicker(0) end
end

function S.openPauseSongPicker()
    local catalog = pauseCatalog()
    local songs = catalog and SONG_CATALOGS[catalog]
    if not S.enabled or not songs or #songs == 0 then return false end
    local getRoot = get(rawget(_G, "LUI"), "GetRoot")
    local ok, root = false, nil
    if type(getRoot) == "function" then ok, root = pcall(getRoot) end
    if not ok or not root then return false end
    if S.songPicker then S.closeSongPicker(0) end
    S.songDismissed = nil
    showSongPicker(root, "P", songs)
    return S.songPicker ~= nil
end

local function syncSongPicker(root, hidden)
    if S.songPicker and S.songPicker.ticket == "P" then return end
    local ticket, catalog = pickerState():match("^(%d+)|(%d+)$")
    if not ticket then
        S.closeSongPicker()
        S.songDismissed = nil
        return
    end
    ticket = tonumber(ticket)
    local songs = SONG_CATALOGS[tonumber(catalog)]
    if ticket == S.songDismissed then return end
    if S.songPicker and S.songPicker.ticket ~= ticket then S.closeSongPicker() end
    if hidden or not songs then
        if S.songPicker then S.closeSongPicker(0)
        else S.songDismissed = ticket; sendSongPicker(ticket, 0) end
        return
    end
    if not S.songPicker then showSongPicker(root, ticket, songs) end
    local picker = S.songPicker
    if not picker then
        if S.songDismissed ~= ticket then
            S.songDismissed = ticket
            sendSongPicker(ticket, 0)
        end
        return
    end
    if picker.finishing then return end
    picker.ticks = picker.ticks + 1
    if picker.ticks >= 20 then
        picker.ticks = 0
        sendSongPicker(ticket, 1)
    end
end

local STORAGE_NOTICES = { "BANK: Not enough stored Essence", "BANK: Withdrew 1000 Essence", "BANK: Full", "BANK: You need 1000 Essence", "BANK: Deposited 1000 Essence", "LOCKER: Retrieve the stored weapon first", "LOCKER: Keep another primary weapon before storing", "LOCKER: Special and melee weapons cannot be stored", "LOCKER: Weapon stored for a later match", "LOCKER: Empty", "LOCKER: Invalid saved weapon; nothing changed", "LOCKER: Weapon unavailable on this map", "LOCKER: You already carry this weapon", "LOCKER: Hold a primary weapon to replace", "LOCKER: Retrieval cancelled; weapon remains stored", "LOCKER: Could not give weapon; still stored", "LOCKER: Weapon retrieved", "BANK: Could not save; nothing changed", "BANK: Could not save; Essence returned", "LOCKER: Could not save; weapon kept", "LOCKER: Weapon retrieved, but the locker could not be saved", "BANK: Essence at maximum; nothing changed" }
local GAMBLER_RESULTS = { "+3000 ESSENCE", "+5000 ESSENCE", "AMMO REFILLED", "RANDOM PERK", "LOST HALF YOUR ESSENCE", "NOTHING THIS TIME", "NOT ENOUGH ESSENCE (1000 REQUIRED)" }

local KS_CRAFT = {
    { ref = "precision_airstrike", name = "PRECISION AIRSTRIKE", cost = 1000 },
    { ref = "napalm_strike", name = "NAPALM STRIKE", cost = 1250 },
    { ref = "multi_airstrike", name = "MULTI AIRSTRIKE", cost = 1500 },
    { ref = "gas_strike", name = "GAS STRIKE", cost = 1500 },
    { ref = "missile_turret", name = "SAM TURRET", cost = 1250 },
    { ref = "remote_robot", name = "REMOTE ROBOT", cost = 1500 },
    { ref = "sniper_drone", name = "SNIPER DRONE", cost = 1750 },
    { ref = "hellstorm_missile", name = "HELLSTORM", cost = 1750 },
    { ref = "drone_formation_swarm", name = "IRON LEGION", cost = 2000 },
    { ref = "vtol_warship", name = "VTOL", cost = 2500 },
    { ref = "skybreak", name = "IRON RAIN", cost = 2500 },
    { ref = "gunship", name = "DREADNOUGHT", cost = 3000 },
    { ref = "nuke", name = "NUKE", cost = 5000 },

    { ref = "zm_minj", name = "MUTANT INJECTION", cost = 2500 },
    { ref = "airdrop_escort", name = "ESCORT HELO", cost = 3000 },
    { ref = "valkyrie_rocket", name = "VALKYRIE", cost = 1750 },
    { ref = "sniper_briefcase", name = "SNIPER BRIEFCASE", cost = 1500 },
    { ref = "auto_drone", name = "STRATEGIC BOMBER", cost = 2250 },
    { ref = "skewer", name = "SKEWER", cost = 1500 },
    { ref = "mega_death_machine_gun", name = "MEGA DEATH MACHINE", cost = 3000 }
}
local KS_ICON = {
    precision_airstrike = "hud_icon_killstreak_airstrike",

    multi_airstrike = "hud_icon_killstreak_airstrike",
    napalm_strike = "sat_ui_icon_scorestreak_napalm_strike",

    gas_strike = "hud_icon_killstreak_airstrike",
    air_patrol = "sat_ui_icon_scorestreak_air_patrol",

    remote_robot = "sat_ui_icon_scorestreak_juggerbot",
    sniper_drone = "sat_ui_icon_scorestreak_drone_sniper",
    nuke = "sat_ui_icon_scorestreak_nuke_radiation",
    zm_minj = "sat_ui_icon_zm_support_injector_purple",
    airdrop_escort = "sat_ui_icon_scorestreak_escort_chopper",
    missile_turret = "sat_ui_icon_scorestreak_sam_turret",
    hellstorm_missile = "sat_ui_icon_scorestreak_hellstorm",
    drone_formation_swarm = "sat_ui_icon_scorestreak_drone_swarm",
    vtol_warship = "sat_ui_icon_scorestreak_vtol_buzzard",
    skybreak = "sat_ui_icon_scorestreak_drone_skybreak",
    gunship = "sat_ui_icon_scorestreak_gunship_dreadnought",
    valkyrie_rocket = "sat_ui_icon_scorestreak_valkyrie",
    sniper_briefcase = "sat_ui_icon_scorestreak_sniper_suitcase",
    auto_drone = "sat_ui_icon_scorestreak_stealth",
    skewer = "sat_ui_icon_scorestreak_skewer",
    mega_death_machine_gun = "sat_ui_icon_scorestreak_death_machine"
}
local function interactPrompt()
    local el = S.ksPromptEl
    if el then
        local ok, parent = pcall(call, el, "getParent")
        if ok and parent ~= nil then return el end
        S.ksPromptEl = nil
    end
    if (S.ksPromptRetry or 0) > 0 then S.ksPromptRetry = S.ksPromptRetry - 1; return end
    S.ksPromptRetry = 10
    local root = rootForHud()
    if not root then return end
    local key = type(H) == "function" and H("zminteractiveobjectbutton")
    local queue, i = { root }, 1
    while queue[i] and i < 4000 do
        local node = queue[i]
        local id = get(node, "id")
        if id == "zminteractiveobjectbutton" or (key and id == key) then S.ksPromptEl = node; return node end
        local child = call(node, "getFirstChild")
        while child ~= nil do queue[#queue + 1] = child; child = call(child, "getNextSibling") end
        i = i + 1
    end
end
local function hintSource(name)
    return get(get(get(get(get(rawget(_G, "_DataSources"), "cg"), "hud"), "hints"), "interactiveObject"), name)
end
local function hintValue(name)
    local source = hintSource(name)
    local fn = get(source, "GetValue")
    if type(fn) ~= "function" then return nil end
    local ok, value = pcall(fn, source, 0)
    return ok and value or nil
end
local function cardSource(name)
    return get(get(get(get(get(rawget(_G, "_DataSources"), "in_game"), "hud"), "loot_card"), "item"), name)
end
local function forceSource(source, value)
    local set = get(source, "SetValue")
    if type(set) ~= "function" then return end
    local read = get(source, "GetValue")
    if type(read) == "function" then
        local ok, current = pcall(read, source, 0)
        if ok and current == value then return end
    end
    pcall(set, source, 0, value)
end
local function lootCards()
    local cards = S.ksCards
    if cards and cards[1] then
        local ok, parent = pcall(call, cards[1], "getParent")
        if ok and parent ~= nil then return cards end
    end
    S.ksCards = nil
    if (S.ksCardRetry or 0) > 0 then S.ksCardRetry = S.ksCardRetry - 1; return end
    S.ksCardRetry = 10
    local root = rootForHud()
    if not root then return end
    local key = type(H) == "function" and H("zminteractivelootcard")
    local found, queue, i = {}, { root }, 1
    while queue[i] and i < 6000 do
        local node = queue[i]
        local id = get(node, "id")
        if id == "zminteractivelootcard" or (key and id == key) then found[#found + 1] = node
        else
            local child = call(node, "getFirstChild")
            while child ~= nil do queue[#queue + 1] = child; child = call(child, "getNextSibling") end
        end
        i = i + 1
    end
    if found[1] then S.ksCards = found end
    return S.ksCards
end
local function renameStreakPrompt(index)
    local streak = KS_CRAFT[index + 1]
    if not streak then return end
    local iconName = KS_ICON[streak.ref]
    local mat = iconName and S.ksIconMats and S.ksIconMats[iconName]
    if iconName and mat == nil then
        local register = rawget(_G, "RegisterMaterial")
        local ok, m = false, nil
        if type(register) == "function" then ok, m = pcall(register, iconName) end
        S.ksIconMats = S.ksIconMats or {}
        S.ksIconMats[iconName] = ok and m or false
        mat = S.ksIconMats[iconName]
    end
    for _, card in ipairs(lootCards() or {}) do
        local header = get(card, "header")
        if header then call(header, "setText", streak.name) end
        local icon = mat and get(card, "LootIcon")
        if icon then call(icon, "setImage", mat) end
    end
    forceSource(cardSource("name"), streak.name)
    forceSource(cardSource("item_description"), "Swap your killstreak for " .. streak.name .. ".")
    if KS_ICON[streak.ref] then forceSource(cardSource("icon"), KS_ICON[streak.ref]) end
    local title = hintValue("title")
    local shown = type(title) == "string" and title:upper() or ""
    local loot = tonumber(hintValue("loot_id")) or 0
    if shown == "" or not (shown == streak.name or loot > 0 or shown:find("SENTRY", 1, true) or shown:find("TURRET", 1, true)) then return end
    forceSource(hintSource("title"), streak.name)
    local el = interactPrompt()
    local text = el and get(el, "text")
    if text and S.ksPromptName ~= streak.name .. tostring(title) then
        S.ksPromptName = streak.name .. tostring(title)
        call(text, "setText", streak.name)
    end
end
local function setCraftRowField(row, key, value)
    row[key] = value
    if type(H) == "function" then row[H(key)] = value end
end
local function clearCraftRowField(row, key)
    row[key] = nil
    if type(H) == "function" then row[H(key)] = nil end
end
local function craftSupportTab(tab)
    if type(tab) ~= "table" or tab.vegaKillstreaksAdded then return tab end
    if not on(loadMask(), 512) then return tab end
    if get(tab, "category") ~= "support" then return tab end
    local items = get(tab, "items")
    local donor = type(items) == "table" and items[1]
    if type(donor) ~= "table" then return tab end

    for i = 1, #KS_CRAFT do
        local streak = KS_CRAFT[i]
        local row = {}
        for k, v in pairs(donor) do row[k] = v end
        setCraftRowField(row, "displayname", streak.name)
        setCraftRowField(row, "shortdisplayname", streak.name)
        setCraftRowField(row, "description", "Craft and use " .. streak.name .. ".")
        setCraftRowField(row, "cost", streak.cost)
        setCraftRowField(row, "dynamiccost", streak.cost)

        setCraftRowField(row, "itemref", "death_machine_gun")
        setCraftRowField(row, "vegaKillstreakRef", streak.ref)
        setCraftRowField(row, "image", KS_ICON[streak.ref] or "ui_default_white")

        setCraftRowField(row, "purchasenotify", "perk_choice_purchase")

        setCraftRowField(row, "CanAfford", true)

        clearCraftRowField(row, "omnvaritem")
        clearCraftRowField(row, "loottype")
        clearCraftRowField(row, "unlockitemref")
        clearCraftRowField(row, "progressiongating")
        clearCraftRowField(row, "purchaselimit")
        clearCraftRowField(row, "itempurchasecountomnvar")
        clearCraftRowField(row, "itempurchasestockomnvar")
        clearCraftRowField(row, "count")
        clearCraftRowField(row, "equippeditem")
        setCraftRowField(row, "haspurchaselimit", false)
        setCraftRowField(row, "tabitemindex", 1)
        setCraftRowField(row, "menuitemindex", 29500 + i)
        setCraftRowField(row, "showtail", true)
        table.insert(items, row)
    end
    tab.vegaKillstreaksAdded = true
    return tab
end
local function installKillstreakCraftingUI()
    if S.craftUIInstalled then return end
    local utils = rawget(_G, "PurchaseMenuUtils")
    if not utils then
        local req = rawget(_G, "require")
        if type(req) == "function" then
            local ok, loaded = pcall(req, "ui.utils.purchasemenuutils")
            if ok and type(loaded) == "table" then utils = loaded end
            if not utils then utils = rawget(_G, "PurchaseMenuUtils") end
        end
    end
    if not utils then
        local package = rawget(_G, "package")
        local loaded = package and package.loaded
        if type(loaded) == "table" then
            utils = loaded["ui.utils.purchasemenuutils"] or loaded["purchasemenuutils"]
        end
    end
    local original = utils and S.hookOriginal("setuptabinfostruct", utils.setuptabinfostruct)
    local originalMenu = utils and S.hookOriginal("setupmenutabinfo", utils.setupmenutabinfo)
    if type(original) ~= "function" and type(originalMenu) ~= "function" then
        return
    end
    if type(original) == "function" then
        local wrap = function(...)
            local res = S.pack(original(...))
            if S.enabled then pcall(craftSupportTab, res[1]) end
            return S.unpack(res)
        end
        wrap = PH.wrap(utils, "setuptabinfostruct", original, wrap)
        utils.setuptabinfostruct = wrap
        S.hookSet("setuptabinfostruct", original, wrap)
    end
    if type(originalMenu) == "function" then
        local wrap = function(...)
            local res = S.pack(originalMenu(...))
            if S.enabled then pcall(function() for _, tab in ipairs(res[1] or {}) do craftSupportTab(tab) end end) end
            return S.unpack(res)
        end
        wrap = PH.wrap(utils, "setupmenutabinfo", originalMenu, wrap)
        utils.setupmenutabinfo = wrap
        S.hookSet("setupmenutabinfo", originalMenu, wrap)
    end
    S.craftUIInstalled = true
end

local function installCraftVisibility()
    if S.craftVisInstalled then return end
    local utils = rawget(_G, "PurchaseMenuUtils")
    local original = S.hookOriginal("updatetabitemvisibility", get(utils, "updatetabitemvisibility"))
    if type(original) ~= "function" then return end
    local body = function(controller, tab, ...)
        if type(tab) == "table" and not get(tab, "vegaKillstreaksAdded") then pcall(craftSupportTab, tab) end
        if type(tab) ~= "table" or not get(tab, "vegaKillstreaksAdded") then return false end

        tab.visibleitems = nil
        if type(H) == "function" then pcall(function() tab[H("visibleitems")] = nil end) end
        local res = S.pack(pcall(original, controller, tab, ...))
        local all = get(tab, "items")
        if type(all) ~= "table" then return true, res end
        local ours, visible = {}, {}
        for i, item in ipairs(all) do
            if type(item) == "table" and get(item, "vegaKillstreakRef") then
                ours[i] = true

                clearCraftRowField(item, "count")
            end
        end
        for _, index in ipairs(get(tab, "visibleitems") or {}) do
            if not ours[index] then visible[#visible + 1] = index end
        end
        for i = 1, #all do if ours[i] then visible[#visible + 1] = i end end

        tab.visibleitems = visible
        if type(H) == "function" then pcall(function() tab[H("visibleitems")] = visible end) end
        return true, res
    end
    local wrapped = function(controller, tab, ...)
        if S.enabled then
            local ok, handled, res = pcall(body, controller, tab, ...)
            if ok and handled then
                if res[1] then return (rawget(_G, "unpack") or table.unpack)(res, 2, res.n) end
                return
            end
        end
        return original(controller, tab, ...)
    end
    wrapped = PH.wrap(utils, "updatetabitemvisibility", original, wrapped)
    utils.updatetabitemvisibility = wrapped
    if type(H) == "function" then pcall(function() utils[H("updatetabitemvisibility")] = wrapped end) end
    S.hookSet("updatetabitemvisibility", original, wrapped)
    S.craftVisInstalled = true
end

local function installHeldStreakIcon()
    if S.heldIconInstalled then return end
    local streak = rawget(_G, "STREAK")
    local origDpad, byIndex = S.hookOriginal("GetDPadIcon", get(streak, "GetDPadIcon")), get(streak, "getbundlebyindex")
    if type(origDpad) ~= "function" or type(byIndex) ~= "function" then return end
    local body = function(icon)
        local custom = S.enabled and KS_ICON[S.held or ""]
        if not custom then return icon end
        local getOmnvar = get(rawget(_G, "Game"), "getomnvar")
        local okS, slotIndex = pcall(getOmnvar, 0, "ui_score_streak_index_1")
        if not okS or not slotIndex then return icon end
        local okB, slotBundle = pcall(byIndex, slotIndex)
        if okB and slotBundle and origDpad(slotBundle) == icon then return custom end
        return icon
    end
    local wDpad = function(...)
        local res = S.pack(origDpad(...))
        if S.enabled then
            local ok, icon = pcall(body, res[1])
            if ok and icon ~= nil then res[1] = icon end
        end
        return S.unpack(res)
    end
    streak.GetDPadIcon = wDpad
    if type(H) == "function" then pcall(function() streak[H("GetDPadIcon")] = wDpad end) end
    S.hookSet("GetDPadIcon", origDpad, wDpad)
    S.heldIconInstalled = true
end
local function findArsenalMenu(root, findLegendary)
    local pending, seen = {root}, {[root] = true}
    local key = H and H("zmarsenalmenu")
    local i = 1
    while pending[i] do
        local node = pending[i]
        local id = get(node, "id")
        if findLegendary then
            local ok, data = pcall(call,node,"getbuttondata")
            if ok and tonumber(get(data,"tier")) == 4 then return node end
        elseif tostring(id):lower() == "zmarsenalmenu" or (key and id == key) then return node end
        local child = call(node, "getFirstChild")
        while child and not seen[child] do
            seen[child] = true
            pending[#pending + 1] = child
            child = call(child, "getNextSibling")
        end
        i = i + 1
    end
end

local function findRoundCounter(root)
    local pending, seen = {root}, {[root] = true}
    local key = H and H("roundnumbercontainer")
    local i = 1
    while pending[i] and i < 6000 do
        local node = pending[i]
        local id = get(node, "id")
        if tostring(id):lower() == "roundnumbercontainer" or (key and id == key) then return node end
        local child = call(node, "getFirstChild")
        while child and not seen[child] do
            seen[child] = true
            pending[#pending + 1] = child
            child = call(child, "getNextSibling")
        end
        i = i + 1
    end
end

local function stackMenu(wantedId)
    local routes = get(get(rawget(_G, "HUD_INPUT"), "routingtable"), 1)
    if type(routes) ~= "table" then return end
    local key = H and H(wantedId)
    for menu in pairs(routes) do
        local id = get(menu, "id")
        if id ~= nil and (tostring(id):lower() == wantedId or (key and id == key)) then return menu end
    end
end
local function injectCraftingRowsDirect()
    if not on(loadMask(), 512) then return end

    local menu = stackMenu("zmcraftingtablemenu")
    local widget = get(menu, "activeTabWidget")
    if not widget then return end
    local tab = get(widget, "_tabdata")
    if type(tab) ~= "table" or get(tab, "category") ~= "support" or get(tab, "vegaKillstreaksAdded") then return end
    local items = get(tab, "items")
    if type(items) ~= "table" or type(items[1]) ~= "table" then return end
    local donor = items[1]

    for i = 1, #KS_CRAFT do
        local streak = KS_CRAFT[i]
        local row = {}
        for k, v in pairs(donor) do row[k] = v end
        setCraftRowField(row, "displayname", streak.name)
        setCraftRowField(row, "shortdisplayname", streak.name)
        setCraftRowField(row, "description", "Craft and use " .. streak.name .. ".")
        setCraftRowField(row, "cost", streak.cost)
        setCraftRowField(row, "dynamiccost", streak.cost)

        setCraftRowField(row, "itemref", "death_machine_gun")
        setCraftRowField(row, "vegaKillstreakRef", streak.ref)
        setCraftRowField(row, "image", KS_ICON[streak.ref] or "ui_default_white")
        setCraftRowField(row, "purchasenotify", "perk_choice_purchase")
        setCraftRowField(row, "CanAfford", true)
        clearCraftRowField(row, "omnvaritem")
        clearCraftRowField(row, "loottype")
        clearCraftRowField(row, "unlockitemref")
        clearCraftRowField(row, "progressiongating")
        clearCraftRowField(row, "purchaselimit")
        clearCraftRowField(row, "itempurchasecountomnvar")
        clearCraftRowField(row, "itempurchasestockomnvar")
        clearCraftRowField(row, "count")
        clearCraftRowField(row, "equippeditem")
        setCraftRowField(row, "haspurchaselimit", false)
        setCraftRowField(row, "tabitemindex", 1)
        setCraftRowField(row, "menuitemindex", 29500 + i)
        setCraftRowField(row, "showtail", true)
        table.insert(items, row)
    end
    tab.vegaKillstreaksAdded = true

    local utils = rawget(_G, "PurchaseMenuUtils")
    local controller = get(widget, "_controllerIndex") or 0
    pcall(get(utils, "updatetabitemvisibility"), controller, tab)
    local okC, count = pcall(get(utils, "gettabitemvisibilitycount"), tab)
    local grid = get(widget, "craftinggridlayout")
    if grid then
        pcall(call, grid, "SetNumChildren", okC and count or #items)
        pcall(call, grid, "RefreshContent")

        local child = call(grid, "getFirstChild")
        while child do
            local content = get(child, "itemcontent")
            local data = content and call(content, "getbuttondata")
            if type(data) == "table" and get(data, "vegaKillstreakRef") then
                pcall(call, child, "SetDisabled", false)
                pcall(call, content, "SetDisabled", false)
                pcall(call, content, "setFocusable", true)
            end
            child = call(child, "getNextSibling")
        end
    end
end
local function installDropKey()
    local rootType = get(rawget(_G, "LUI"), "UIRoot")
    local current = get(rootType, "QueueInput")
    if type(current) ~= "function" or current == S.dropKeyWrapper then return end
    local original = S.hookOriginal("QueueInput", current)
    local body = function(...)
        local _, controller, _, down, button, _, _, _, _, reset, key = ...
        local keyName = tostring(key):lower()
        local buttonName = tostring(button):lower()
        local isL = keyName == "l" or buttonName == "l"
        if (tonumber(controller) or 0) == 0 and isL then
            if down == true and not S.dropLHeld then
                S.dropLHeld = true
                local engine = rawget(_G, "Engine")
                local inFrontend = get(engine, "InFrontend")
                local ok, front = false, true
                if type(inFrontend) == "function" then ok, front = pcall(inFrontend) end
                if ok and front == false then
                    local notify = get(engine, "NotifyServer")
                    if type(notify) == "function" then pcall(notify, "perk_choice_purchase", 29400) end
                end
            elseif down == false or reset == true or reset == 1 then
                S.dropLHeld = false
            end
        end
    end
    local wrapped = function(...)
        if not S.enabled then return original(...) end
        pcall(body, ...)
        return original(...)
    end
    S.dropKeyWrapper = wrapped
    rootType.QueueInput = wrapped
    if type(H) == "function" then rootType[H("QueueInput")] = wrapped end
    S.hookSet("QueueInput", original, wrapped)
end

local PEEK_TYPE = "zminteractiveobjectbutton"
local PEEK_MODULE = "ui.generated.widgets.ingame.zm.sat.zminteractiveobjectbutton"
local PEEK_SHOWN = { "BlurMask", "blur", "BACKER", "iconbacker", "icon", "icontext", "text", "description", "buttoncallout" }
local PEEK_UNUSED = { "circlecentericon", "ProgressBar", "zminteractiveobjectsecondbuttontemp", "gobbleguminteractiveobjectamount", "warningbanner" }
local PEEK_ICON = "jup_ui_map_icon_mr_peeks"
local PEEK_FRAME_FALLBACK = "vega_peeksfm_border"
local function peekThemeValue(value, controller)
    local getter = get(value, "GetValue")
    if type(getter) == "function" then
        local ok, result = pcall(getter, value, controller)
        if ok then return result end
    end
    return value
end
local function canReadHudThemeModel()
    local ok, frontend = pcall(get(rawget(_G, "Engine"), "InFrontend"))
    return ok and (frontend == false or frontend == 0)
end
local function themeFrameLayer(bundle, hex, controller)
    local ok, key = pcall(XH, hex, 0)
    if ok then
        local image = peekThemeValue(get(bundle, key), controller)
        if image ~= nil and tostring(image) ~= "" then return image end
    end
end
local function themeFrameAssets(bundle, controller)
    local image = peekThemeValue(get(bundle, "minimap_backer_image"), controller)
    if image == nil or tostring(image) == "" then return nil end

    local overlay = themeFrameLayer(bundle, "77a2300d52e1ff62", controller)
        or themeFrameLayer(bundle, "4996263986907027", controller)

    if not overlay and (image == "ui_hud_minimap_theme_swiss_steel"
        or tonumber(peekThemeValue(get(bundle, "lootid"), controller)) == 139094) then
        overlay = "ui_hud_minimap_theme_swiss_glow"
    end
    return image, overlay
end
local function resolvePeekFrameAsset(controller, bundle, preferModel, readModel)
    local applied, appliedOverlay = themeFrameAssets(bundle, controller)
    if not preferModel and applied then return applied, "applied bundle", appliedOverlay end
    if readModel then
        local dataSources = rawget(_G, "_DataSources") or rawget(_G, "DataSources")
        local hudEditor = get(dataSources, "hud_editor")
        local current = peekThemeValue(get(hudEditor, "current_theme_bundle"), controller)
        local image, overlay = themeFrameAssets(current, controller)
        if image then
            if overlay == nil and image == applied then overlay = appliedOverlay end
            return image, "HUD model", overlay
        end
    end
    if applied then return applied, "applied bundle", appliedOverlay end
    return PEEK_FRAME_FALLBACK, "Peek FM fallback image"
end
local function peekFrameAsset(controller, bundle, preferModel)
    return resolvePeekFrameAsset(controller, bundle, preferModel, canReadHudThemeModel())
end
local function buildPeekFrame(parent, w, h, inset, anchor)
    local frame, panel = make("UIImage"), make("UIImage")
    local fallback, overlay = make("UIImage"), make("UIImage")
    position(overlay, 0, 0, w, h)
    position(frame, 0, 0, w, h)
    position(fallback, 0, 0, w, h)
    local x, y = math.min(inset, w / 4), math.min(inset, h / 4)
    position(panel, x, y, w - 2 * x, h - 2 * y)
    for _, part in ipairs({ fallback, panel, frame, overlay }) do
        call(part, "SetHandleMouse", false)
        call(part, "SetAlpha", 0)
        if anchor then call(part, "addElementBefore", anchor) else call(parent, "addElement", part) end
    end
    call(frame, "SetRGB", 0xffffff)
    call(fallback, "SetRGB", 0xffffff)
    call(panel, "SetRGB", 0x101118)
    pcall(call, overlay, "SetRGB", 0xffffff)
    pcall(call, overlay, "SetHueShift", true)
    pcall(call, frame, "SetHueShift", true)
    if canReadHudThemeModel() then
        pcall(get(rawget(_G, "HUDEDITOR"), "subscribetohueshiftoverride"), frame)
    end
    return { frame, panel, fallback, overlay }
end
local function setPeekFrameImage(frame, image)
    local register = rawget(_G, "RegisterMaterial")
    local hash = rawget(_G, "xhashasset")
    if type(register) == "function" then
        local ok, asset = pcall(register, image)
        if (not ok or not asset) and type(hash) == "function" and type(image) == "string" then
            local hashed, key = pcall(hash, image)
            if hashed and key ~= nil then ok, asset = pcall(register, key) end
        end
        local set = get(frame, "setImage")
        if ok and asset and type(set) == "function" then
            local applied, result = pcall(set, frame, asset, 0)
            if applied and result ~= false then return true end
        end
    end
    local setByName = get(frame, "setImageByName")
    if type(setByName) == "function" then
        local ok, value = pcall(setByName, frame, image)
        return ok and value ~= false
    end
end
local function setSlicedFrameImage(part, image)
    local ok, result = pcall(get(part, "setImageByName"), part, image)
    if not ok or result == false then
        if not setPeekFrameImage(part, image) then return false end
    end

    local sliced, value = pcall(get(part, "Setup9SliceImage"), part, 16, 16, 0.3, 0.3)
    return sliced and value ~= false
end
local function paintPeekFrame(parts, image, focused, button, overlayImage)
    local frame, panel, fallback, overlay = parts[1], parts[2], parts[3], parts[4]
    local imageKey, overlayKey = tostring(image), tostring(overlayImage)
    if parts.requestedImage ~= imageKey then
        parts.requestedImage, parts.frameFailed = imageKey, nil
        local applied = image
        if image == PEEK_FRAME_FALLBACK or not setSlicedFrameImage(frame, image) then
            applied = PEEK_FRAME_FALLBACK
            if not parts.fallbackReady then
                if not setSlicedFrameImage(fallback, applied) then parts.frameFailed = true; return false end
                parts.fallbackReady = true
            end
        end
        parts.appliedImage = applied
    end
    if parts.frameFailed then return false end
    if parts.requestedOverlay ~= overlayKey then
        parts.overlayReady = overlayImage ~= nil and setSlicedFrameImage(overlay, overlayImage)
        parts.requestedOverlay, parts.overlayImage = overlayKey, overlayImage
    end
    local alpha = (not button or focused) and 1 or 0.72
    local useFallback = parts.appliedImage == PEEK_FRAME_FALLBACK
    setIfChanged(frame, "SetAlpha", useFallback and 0 or alpha)
    setIfChanged(fallback, "SetAlpha", useFallback and alpha or 0)
    setIfChanged(overlay, "SetAlpha", not useFallback and parts.overlayReady and alpha or 0)
    setIfChanged(panel, "SetAlpha", focused and 0.48 or 0.72)
    return true, parts.appliedImage
end
S.reloadHudFrame = function(parts)
    if parts.appliedImage ~= nil then
        setSlicedFrameImage(parts.appliedImage == PEEK_FRAME_FALLBACK and parts[3] or parts[1], parts.appliedImage)
    end
    if parts.overlayReady then setSlicedFrameImage(parts[4], parts.overlayImage) end
end
S.hudFrameAsset, S.buildHudFrame, S.paintHudFrame = peekFrameAsset, buildPeekFrame, paintPeekFrame
local function applyPeekFrameTheme()
    local activeController = get(rawget(_G, "Engine"), "GetFirstActiveController")
    local ok, controller = pcall(activeController)
    controller = ok and tonumber(controller) or 0
    local resolver = get(rawget(_G, "BO7ZMMenuBackground"), "resolveHudTheme")
    local resolved, bundle = pcall(resolver, { controller = controller })
    local editing = get(rawget(_G, "VegaHudEditor"), "editing") == true
    local image, _, overlay = peekFrameAsset(controller, resolved and bundle or nil, editing)
    if S.peekRadioFrame then pcall(paintPeekFrame, S.peekRadioFrame, image, nil, nil, overlay) end
    if S.counterFrame then pcall(paintPeekFrame, S.counterFrame, image, nil, nil, overlay) end
    if S.songPicker and S.songPicker.frame then
        pcall(paintPeekFrame, S.songPicker.frame, image, nil, nil, overlay)
    end
end
local function peekLocalize(key, fallback)
    local f = get(rawget(_G, "Engine"), "Localize")
    if type(f) == "function" then
        local ok, r = pcall(f, key)
        if ok and type(r) == "string" and r ~= "" and r ~= key then return r end
    end
    return fallback
end
local function peekBuild()
    local build = get(rawget(_G, "MenuBuilder"), "BuildRegisteredType")
    if type(build) ~= "function" then return nil end
    local function try(name)
        if name == nil then return nil end
        local ok, w = pcall(build, name, { controllerIndex = 0 })
        if ok then return w end
    end
    local hashed = type(H) == "function" and H(PEEK_TYPE) or nil
    local w = try(PEEK_TYPE) or try(hashed)
    if not w then
        local req = rawget(_G, "requireUnlessHotload")
        if type(req) == "function" then pcall(req, PEEK_MODULE, PEEK_TYPE) end
        w = try(PEEK_TYPE) or try(hashed)
    end
    local getRoot = get(rawget(_G, "LUI"), "GetRoot")
    if not w or type(getRoot) ~= "function" then return nil end
    local okR, root = pcall(getRoot)
    if not okR or not root then return nil end
    call(w, "SetAlpha", 0, 0)
    call(root, "addElement", w)
    return w
end
local function peekText(e, s)
    if e and call(e, "setText", s) == nil then call(e, "SetText", s) end
end

local PROMPTS = {
    [1] = { title = "GAMBLER", ready = true, cost = 1000, desc = function() return "Random reward or penalty. Once per round." end },
    [2] = { title = "GAMBLER", ready = false, desc = function() return "Used this round. Come back next round." end },
    [3] = { title = "BANK", ready = true, desc = function(n) return "Balance: " .. n .. " / 250000. Interact: deposit 1000. Aim + Interact: withdraw 1000." end },
    [4] = { title = "WEAPON LOCKER", ready = true, desc = function() return "Empty. Interact: store your weapon." end },
    [5] = { title = "WEAPON LOCKER", ready = true, desc = function() return "Occupied. Interact: store. Aim + Interact: retrieve." end },
    [8] = { title = "93.5 PEEKS F.M.", ready = true, peeks = true, desc = function(catalog) return catalog > 0 and "Choose a song." or "Play this map's music easter egg song." end },
    [9] = { title = "93.5 PEEKS F.M.", ready = true, peeks = true, desc = function(n) return "Playing (" .. n .. "s left). Interact to choose a song." end },
    [10] = { title = "PEEK PACKAGE!", ready = true, peeks = true, desc = function() return "Open it for Mr. Peeks egg loot." end },
    [12] = { title = "", ready = true, desc = function() return "" end },
    [13] = { title = "PORTAL", ready = true, desc = function(i)
        local n = 0
        for part in (read("vega_owc_ptxt") .. "|"):gmatch("([^|]*)|") do if n == i then return (part:gsub("~.*$", "")) end n = n + 1 end
        return ""
    end },
}
local OWC_PERKS = {
    { "JUGGER-NOG", "ui_icon_perks_zm_juggernaut" }, { "QUICK REVIVE", "ui_icon_perks_zm_quickrevive" },
    { "SPEED COLA", "ui_icon_perks_zm_speedloader" }, { "STAMIN-UP", "ui_icon_perks_zm_staminup" },
    { "DEADSHOT DAIQUIRI", "ui_icon_perks_zm_deadshot" }, { "ELEMENTAL POP", "ui_icon_perks_zm_elemental_pop" },
    { "PHD FLOPPER", "ui_icon_perks_zm_phdslider" }, { "DEATH PERCEPTION", "ui_icon_perks_zm_deathperception" },
    { "VULTURE AID", "ui_icon_perks_vulture_aid" }, { "MELEE MACCHIATO", "ui_icon_perks_melee_macchiato" },
    { "DOUBLE TAP", "ui_icon_perks_double_tap" }, { "WISP TEA", "ui_icon_perks_wisp_tea" },
    { "WIDOW'S WINE", "ui_icon_perks_widows_wine_cooldown" }, { "MULE KICK", "ui_icon_perks_zm_mulekick" },
}

local function lockerWeaponMaterial()
    local ref = read("vega_locker_weapon")
    if ref == "" then return nil end
    S.lockerMats = S.lockerMats or {}
    if S.lockerMats[ref] ~= nil then return S.lockerMats[ref] or nil end
    local mat = false
    local W = rawget(_G, "WEAPON")
    local register = rawget(_G, "RegisterMaterial")

    local refs = { ref }
    local base = ref:gsub("_[mz][pm]$", "")
    if base ~= ref then refs[#refs + 1] = base end
    for _, r in ipairs(refs) do
        for _, fn in ipairs({ "getimage", "GetIconByRefAndVariant", "getbwimage" }) do
            local f = get(W, fn)
            if not mat and type(f) == "function" and type(register) == "function" then
                local okI, image = pcall(f, r)
                if okI and type(image) == "string" and image ~= "" and image ~= "white" and image ~= "$white" then
                    local okM, m = pcall(register, image)
                    if okM and m ~= nil then mat = m end
                end
            end
        end
    end
    S.lockerMats[ref] = mat
    return mat or nil
end

local function peekShow(kind, secs)

    if not S.peek then
        S.peekRetry = (S.peekRetry or 0) - 1
        if S.peekRetry <= 0 then
            local ok, w = pcall(peekBuild)
            if ok and w then S.peek = w
            else
                S.peekRetry = 20
            end
        end
    end
    local w = S.peek
    if not w then return false end
    call(w, "SetSnapToLocation", false)
    call(w, "SetAnchorsAndPosition", 0.5, 0.5, 0.5, 0.5, -225, -185, 165, 205)
    for _, name in ipairs(PEEK_SHOWN) do local e = get(w, name); call(e, "SetVisible", true); call(e, "SetAlpha", 1, 0) end
    for _, name in ipairs(PEEK_UNUSED) do call(get(w, name), "SetVisible", false) end
    if not S.peekMat then
        local hashAsset = rawget(_G, "xhashasset") or get(rawget(_G, "CLUA"), "PushXHashAsset")
        local asset = PEEK_ICON
        if type(hashAsset) == "function" then local ok, v = pcall(hashAsset, PEEK_ICON); if ok and v ~= nil then asset = v end end
        local register = rawget(_G, "RegisterMaterial")
        if type(register) == "function" then local ok, m = pcall(register, asset); if ok then S.peekMat = m end end
    end
    local p = PROMPTS[kind]
    if not p then return false end
    local perkMat
    if kind == 12 then
        local perk = OWC_PERKS[secs % 16 + 1] or OWC_PERKS[1]
        local state, cost = math.floor(secs / 16) % 4, math.floor(secs / 64) * 10
        p = { title = perk[1], ready = state == 0, cost = state ~= 1 and cost or nil,
            desc = function() return state == 1 and "Already owned." or state == 2 and "Not enough Essence." or "Buy this perk." end }
        S.owcPerkMats = S.owcPerkMats or {}
        if S.owcPerkMats[perk[2]] == nil then
            local ok, m = pcall(RegisterMaterial, perk[2])
            S.owcPerkMats[perk[2]] = ok and m or false
        end
        perkMat = S.owcPerkMats[perk[2]] or nil
    end

    local icon = get(w, "icon")
    local mat = perkMat or (p.peeks and S.peekMat or nil)
    if kind == 5 then mat = lockerWeaponMaterial() end
    if kind == 13 then
        local n, icon = 0, ""
        for part in (read("vega_owc_ptxt") .. "|"):gmatch("([^|]*)|") do if n == secs then icon = part:match("~(.*)$") or "" end n = n + 1 end
        S.portalMats = S.portalMats or {}
        if icon ~= "" and S.portalMats[icon] == nil then
            local ok, m = pcall(RegisterMaterial, icon)
            S.portalMats[icon] = ok and m or false
        end
        mat = icon ~= "" and S.portalMats[icon] or nil
    end
    if kind == 3 then
        if not S.bankMat then
            local ok, image = pcall(RegisterMaterial, "v_ui_icons_zombies_essence")
            if ok then S.bankMat = image end
        end
        mat = S.bankMat
    end
    call(icon, "SetRGB", kind == 3 and 0xffcf45 or 0xffffff, 0)
    if mat then call(icon, "setImage", mat, 0); call(icon, "SetAlpha", 1, 0)
    else call(icon, "SetAlpha", 0, 0) end
    local ready = p.ready
    peekText(get(w, "text"), p.title)
    peekText(get(w, "description"), p.desc(secs))
    peekText(get(w, "icontext"), p.cost and peekLocalize("shared_hintstrings/cost_essence", "Cost ^B&&1"):gsub("&&1", tostring(p.cost)) or "")
    peekText(get(w, "buttoncallout"), ready and peekLocalize("shared_hintstrings/use", "^BUSE") or "")

    local glyph = get(w, "InteractiveObjectButtonIcon")
    call(glyph, "SetVisible", false)
    call(glyph, "SetAlpha", 0, 0)
    call(get(w, "kbmprogress"), "SetVisible", false)
    if S.peekKind ~= kind then
        S.peekKind = kind
        pcall(function() w:AnimateSequence("inRange") end)
        if ready then pcall(function() w:AnimateSequence("operable") end) end
    end
    call(w, "SetAlpha", 1, 0)
    return true
end
local function peekHide()
    S.peekKind = nil
    if S.peek then call(S.peek, "SetAlpha", 0, 0) end
end

local function nativeHudRect(element, originX, originY)
    if not element or call(element, "IsVisible") == false or call(element, "IsHidden") == true then return end
    local ok, l, t, r, b = pcall(call, element, "getCurrentGlobalRect")
    if ok and type(l) == "number" and type(t) == "number"
        and type(r) == "number" and type(b) == "number" and r > l and b > t then
        return { l - originX, t - originY, r - originX, b - originY }
    end
end

local function placeHudWidget(widget, editor, x, y, w, h, originX, originY)
    x, y = math.floor(x + 0.5), math.floor(y + 0.5)
    local previous = widget.vegaLayoutPosition
    if previous and previous[1] == x and previous[2] == y then return end
    widget.vegaLayoutPosition = { x, y }
    local rebase = get(editor, "rebaseWidget")
    if type(rebase) ~= "function" or not rebase(widget, x, y, w, h) then
        position(widget, x, y, w, h)
    end
    widget.vegaBaseRect = { originX + x, originY + y, originX + x + w, originY + y + h }
end

local function clearHudSpace(x, y, w, h, direction, obstacles)
    local gap = 8
    for _ = 1, #obstacles do
        local nextY = y
        for _, rect in ipairs(obstacles) do
            if x < rect[3] and x + w > rect[1] and y < rect[4] + gap and y + h > rect[2] - gap then
                if direction > 0 then nextY = math.max(nextY, rect[4] + gap)
                else nextY = math.min(nextY, rect[2] - h - gap) end
            end
        end
        if nextY == y then break end
        y = nextY
    end
    return y >= 2 and y + h <= 1078 and y or nil
end

local function cursedMode()
    if S.cursedHud ~= nil then return S.cursedHud end
    local f = get(rawget(_G, "Game"), "getgametype")
    local ok, gt = false, nil
    if type(f) == "function" then ok, gt = pcall(f) end
    if not ok or gt == nil then return false end
    local h = rawget(_G, "xhash")
    local cursed = false
    for _, name in ipairs({ "zm_rb_r_mod", "zm_rb_r_mod_survival" }) do
        if gt == name then cursed = true end
        if type(h) == "function" then local okh, v = pcall(h, name); if okh and v ~= nil and gt == v then cursed = true end end
        local ha = rawget(_G, "xhashasset") or get(rawget(_G, "CLUA"), "PushXHashAsset")
        if type(ha) == "function" then local oka, v = pcall(ha, name); if oka and v ~= nil and (gt == v or tostring(gt) == tostring(v)) then cursed = true end end
    end
    S.cursedHud = cursed
    return cursed
end

local function updateNativeHudPositions(root, sw, radioActive)
    local editor = rawget(_G, "VegaHudEditor")
    if get(editor, "editing") then return end
    local activeHud = get(get(root, "hudManager"), "activeHud")
    local space = nativeHudRect(root, 0, 0) or nativeHudRect(S.hud, 0, 0)
    if not activeHud or not space then return end
    local ox, oy = space[1], space[2]
    local minimap = nativeHudRect(get(activeHud, "minimap"), ox, oy)
    local compassWidget = get(activeHud, "compass")
    local compass = nativeHudRect(compassWidget, ox, oy)
    if compass then
        local bar = nativeHudRect(get(compassWidget, "NavBarHUD"), ox, oy)
        if bar then
            compass = bar
            compass[4] = compass[4] + 16
        end
    end
    local gums = get(get(root, "GobbleGumLayer"), "gobblegumlist")
    local gumGrid = nativeHudRect(get(gums, "itemList"), ox, oy)
    local obstacles = {}
    local function reserve(rect)
        if rect then obstacles[#obstacles + 1] = rect end
    end
    reserve(minimap)
    reserve(compass)
    reserve(gumGrid)
    for _, name in ipairs({ "zmquesttracker", "roundnumbercontainer", "zmsquadinfocontainer", "zmhudloadoutwidget" }) do
        reserve(nativeHudRect(get(activeHud, name), ox, oy))
    end

    local mapX = minimap and (minimap[1] + minimap[3]) / 2 or 192
    local lowMap = minimap and (minimap[2] + minimap[4]) / 2 > 540
    local radioX = math.max(8, math.min(sw - 262, mapX - 127))
    local radioBelow = minimap and minimap[4] + 8 or 302
    local radioAbove = minimap and minimap[2] - 88 or radioBelow

    if lowMap and not gumGrid and math.abs(mapX - sw / 2) < sw * 0.14 then radioAbove = radioAbove - 54 end
    local radioY
    if lowMap then
        radioY = clearHudSpace(radioX, radioAbove, 254, 80, -1, obstacles)
            or clearHudSpace(radioX, radioBelow, 254, 80, 1, obstacles)
    else
        radioY = clearHudSpace(radioX, radioBelow, 254, 80, 1, obstacles)
            or clearHudSpace(radioX, radioAbove, 254, 80, -1, obstacles)
    end
    radioY = radioY or 302
    if cursedMode() then radioX, radioY, mapX = 8, 8, 0 end
    placeHudWidget(S.peekRadio, editor, radioX, radioY, 254, 80, ox, oy)
    if radioActive then reserve({ radioX, radioY, radioX + 254, radioY + 80 }) end

    local side = mapX < sw * 0.36 and -1 or (mapX > sw * 0.64 and 1 or 0)
    setIfChanged(S.peekRadioPanel, "SetYRotation", side * 12, 0)
    setIfChanged(S.peekRadioPanel, "SetZRotation", side * (lowMap and -3 or 3), 0)

    local compassX = compass and (compass[1] + compass[3]) / 2 or sw / 2
    local counterX = math.max(8, math.min(sw - 136, compassX - 64))
    local counterAbove = compass and compass[2] - 42 or 2
    local counterBelow = compass and compass[4] + 12 or 2
    local counterY = clearHudSpace(counterX, counterAbove, 128, 34, -1, obstacles)
        or clearHudSpace(counterX, counterBelow, 128, 34, 1, obstacles)
        or 2
    placeHudWidget(S.counter, editor, counterX, counterY, 128, 34, ox, oy)
end

local function step()
    installDropKey()
    installCraftVisibility()
    installHeldStreakIcon()

    S.held = read("vega_ks_held")
    local engine = rawget(_G, "Engine")
    local frontend = get(engine, "InFrontend")
    local ok, front = false, true
    if type(frontend) == "function" then ok, front = pcall(frontend) end
    local isZm = get(rawget(_G, "GameModesUtils"), "isactivegamemodezm")
    local modeOk, zombies = false, false
    if type(isZm) == "function" then modeOk, zombies = pcall(isZm) end
    if not ok or (front ~= false and front ~= 0) or (modeOk and (zombies == false or zombies == 0)) then
        S.closeSongPicker(0)
        S.songDismissed = nil
        if S.hud then call(S.hud, "SetAlpha", 0) end
        peekHide()
        S.inGame = false
        S.sendIn = 0
        return
    end

    installKillstreakCraftingUI()
    if not S.inGame then
        S.inGame = true
        S.lastSentMask = nil
        S.maskSendAttempts = 0
        S.sendIn = 0
        S.fpTries, S.fpIn = 0, 30
    end

    S.fpIn = (S.fpIn or 30) - 1
    if S.fpIn <= 0 and (S.fpTries or 0) < 3 then
        if not S.fp then S.fp = S.fingerprint({ step, S.open, S.importCode }, "vega 1.0") end
        local notify = get(engine, "NotifyServer")
        if type(notify) == "function" then pcall(notify, "perk_choice_purchase", 40000 + S.fp) end
        S.fpTries, S.fpIn = (S.fpTries or 0) + 1, 100
    end
    local currentMask = loadMask()
    if S.lastSentMask ~= currentMask then
        S.lastSentMask = currentMask
        S.maskSendAttempts = 0
        S.sendIn = 0
    end
    S.sendIn = (S.sendIn or 0) - 1
    if S.sendIn <= 0 and (S.maskSendAttempts or 0) < 3 then
        local notify = get(engine, "NotifyServer")

        if type(notify) == "function" then pcall(notify, "perk_choice_purchase", 28000 + currentMask % 1024) end
        S.maskSendAttempts = (S.maskSendAttempts or 0) + 1

        S.sendIn = 100
    end

    local pend = rawget(_G, "VegaRampagePending")
    if type(pend) == "table" and not menuOpen() then
        if pend.before == nil then pend.before = read("vega_rampage_status") end
        if pend.tries > 0 and (read("vega_rampage_status") ~= pend.before or read("vega_rampage_status") == "host_only") then
            rawset(_G, "VegaRampagePending", nil)
        else
            if pend.tries % 5 == 0 then
                local notify = get(engine, "NotifyServer")
                if type(notify) == "function" then pcall(notify, "perk_choice_purchase", pend.value) end
            end
            pend.tries = pend.tries + 1
            if pend.tries >= 15 then rawset(_G, "VegaRampagePending", nil) end
        end
    end
    local root = rootForHud()
    local pausePicker = S.songPicker and S.songPicker.ticket == "P"
    if not root then if not pausePicker then S.closeSongPicker(0) end; return end
    if S.songPickerRoot and S.songPickerRoot ~= root and not pausePicker then S.closeSongPicker(0) end
    S.songPickerRoot = root
    local pickerHidden = songPickerMenuOpen() or get(rawget(_G, "VegaHudEditor"), "editing") == true
    syncSongPicker(root, pickerHidden)
    local getOmnvar = get(rawget(_G,"Game"), "getomnvar")
    local active = getOmnvar and tonumber(getOmnvar(0, "ui_purchasemenu_id"))
    if active and active > 0 then
        if S.menuKey ~= active then S.menuKey, S.menuTicks = active, 0 end
        S.menuTicks = S.menuTicks + 1
        if not S.craftVisInstalled then injectCraftingRowsDirect() end
    elseif S.menuKey then
        S.menuKey, S.menuTicks = nil, 0
        S.arsenalMenu, S.arsenalAttached = nil, false
        S.ultraTab, S.ultraTile, S.ultraLegendary = nil, nil, nil
    end
    local sw = screenWidth()
    if root ~= S.root or sw ~= S.hudWidth then
        if S.hud then pcall(function() S.hud:closeTree() end) end
        if S.peekRadio then pcall(function() S.peekRadio:closeTree() end) end
        S.root, S.hudWidth = root, sw
        S.cursedHud = nil
        S.hud = make("UIElement")
        position(S.hud, 0, 0, sw, 1080)
        call(S.hud, "setHandleMouse", false)
        call(S.hud, "SetPriority", 100)
        S.counter = make("UIElement")

        S.counter.id = "vegazombiecounter"

        position(S.counter, (sw - 128) / 2, 2, 128, 34)
        local counterFrameOK, counterFrame = pcall(buildPeekFrame, S.counter, 128, 34, 4)
        S.counterFrame = counterFrameOK and counterFrame or nil
        applyPeekFrameTheme()
        S.counterText = text(S.counter, "", 4, 4, 120, 26)
        call(S.counterText, "SetFontSize", PT(16))

        call(S.counterText, "SetAlignment", 1)
        call(S.counterText, "SetVerticalAlignment", 1)
        call(S.hud, "addElement", S.counter)
        S.gambler = text(S.hud, "", (sw - 1100) / 2, 750, 1100, 64)
        S.storage = text(S.hud, "", (sw - 1300) / 2, 690, 1300, 50)
        S.refund = text(S.hud, "", (sw - 1100) / 2, 830, 1100, 40)
        S.pwTimer = text(S.hud, "", (sw - 300) / 2, 40, 300, 34)
        call(S.pwTimer, "SetFontSize", PT(20))
        call(S.pwTimer, "SetAlignment", 1)
        S.peekRadio = make("UIElement")

        S.peekRadio.id = "vegapeekradio"

        position(S.peekRadio, 32 + 33, 302, 254, 80)

        local radioPanel = make("UIElement")
        S.peekRadioPanel = radioPanel
        call(radioPanel, "SetAnchorsAndPosition", 0, 0, 0, 0, 0, 0, 0, 0)
        call(radioPanel, "SetUsePerspectiveProjection", true)
        call(radioPanel, "SetYRotation", -12, 0)
        call(radioPanel, "SetZRotation", -3, 0)
        call(S.peekRadio, "addElement", radioPanel)

        local frameOK, peekRadioFrame = pcall(buildPeekFrame, radioPanel, 254, 80, 5)
        S.peekRadioFrame = frameOK and peekRadioFrame or nil
        applyPeekFrameTheme()
        S.peekRadioName = text(radioPanel, "", 12, 4, 230, 17)
        call(S.peekRadioName, "SetFontSize", PT(14))
        S.peekRadioTrack = text(radioPanel, "", 12, 23, 230, 34)
        call(S.peekRadioTrack, "SetFontSize", PT(13))
        call(S.peekRadioTrack, "SetWordWrap", true)
        S.peekRadioTime = text(radioPanel, "", 12, 59, 230, 17)
        call(S.peekRadioTime, "SetFontSize", PT(13))
        call(S.peekRadio, "SetAlpha", 0)

        call(S.hud, "addElement", S.peekRadio)
        call(root, "addElement", S.hud)
    end
    if active and active > 0 and not S.arsenalAttached and read("vega_ultra_row") ~= "" then
        local menu = stackMenu("zmarsenalmenu")
        if menu then S.arsenalMenu, S.arsenalState = menu, "found"
        else S.arsenalState = "searching" end
    end
    if S.arsenalMenu and S.attachUltra and not S.arsenalAttached then
        S.attachUltra(S.arsenalMenu)
    end
    if S.arsenalAttached and active and active > 0 then

        local tab = get(S.arsenalMenu, "activeTabWidget")
        local newTab = tab ~= S.ultraTab
        if newTab then S.ultraTab, S.ultraTile, S.ultraLegendary = tab, nil, nil end

        if tab and (newTab or S.menuTicks % 5 == 0) then
            local grid = get(tab, "tiergridlayout")
            S.ultraLegendary = (grid and findArsenalMenu(grid, true)) or findArsenalMenu(tab, true)
        end
        local legendary = S.ultraLegendary
        if tab and legendary and not S.ultraTile and S.buildUltraTile then
            local okB, tile = pcall(S.buildUltraTile, tab, legendary)
            if okB then S.ultraTile = tile or false else S.ultraTile = false end
        end
        local tile = S.ultraTile
        if tile then

            if legendary then
                tile.veLegendary = legendary
                S.watchLegendary(tile, legendary)
            end
            pcall(S.refreshUltra, tile)
        end
    end
    local hidden = menuOpen() or rawget(_G, "ChaosHideHud") == true

    local editingHud = get(rawget(_G, "VegaHudEditor"), "editing") == true
    setIfChanged(S.hud, "SetAlpha", (hidden and not editingHud) and 0 or 1)
    local omnvar = get(rawget(_G, "Game"), "getomnvar")
    local okO, packed = false, 0
    if type(omnvar) == "function" then okO, packed = pcall(omnvar, 0, "ui_killcam_killedby_operator_weapon_loot_id") end
    packed = okO and tonumber(packed) or 0
    if packed < 0 then packed = 0 end
    local kind, payload, count = packed % 16, math.floor(packed / 16) % 262144, math.floor(packed / 4194304)

    local counterActive = on(currentMask, 1) or editingHud
    setIfChanged(S.counterText, "setText", counterActive and ("ZOMBIES: " .. count) or "")

    setIfChanged(S.counter, "SetAlpha", counterActive and 1 or 0)
    local okT, pw = false, 0
    if type(omnvar) == "function" then okT, pw = pcall(omnvar, 0, "ui_game_type_kill_value") end
    pw = okT and tonumber(pw) or 0
    local loadingFn = get(get(rawget(_G, "LUI"), "LoadingScreenManager"), "IsGameLoading")
    local okL, loading = false, false
    if type(loadingFn) == "function" then okL, loading = pcall(loadingFn) end
    if okL and loading == true then pw = 0 end
    local pwOn = pw >= 500000
    local pwCount = pwOn and math.floor((pw - 500000) / 80000) or 0
    if S.pwTimer then
        local secs = pwOn and (pw - 500000) % 80000 or 0
        setIfChanged(S.pwTimer, "setText", (pwOn and not hidden) and string.format("%d:%02d", math.floor(secs / 60), secs % 60) or "")
    end
    if pwCount > 0 and not S.pwChalk and S.hud then
        local build = get(rawget(_G, "MenuBuilder"), "BuildRegisteredType")
        local okC, chalk = false, nil
        if type(build) == "function" then okC, chalk = pcall(build, "RoundChalkmark", { controllerIndex = 0 }) end
        if okC and chalk then
            position(chalk, (sw - 200) / 2, 340, 200, 200)
            call(S.hud, "addElement", chalk)
            S.pwChalk = chalk
        end
    end
    if S.pwChalk and pwCount ~= S.pwChalkCount then
        S.pwChalkCount = pwCount
        if pwCount > 0 then
            local animate = get(rawget(_G, "ACTIONS"), "AnimateSequence")
            if type(animate) == "function" then pcall(animate, S.pwChalk, "chalkmark" .. math.min(pwCount, 5) .. "_idle") end
        end
    end
    if S.pwChalk then setIfChanged(S.pwChalk, "SetAlpha", (pwCount > 0 and not hidden) and 1 or 0) end
    local roundWidget = S.pwRoundWidget
    S.pwFindWait = (S.pwFindWait or 0) - 1
    if pwOn and (not roundWidget or not nativeHudRect(roundWidget, 0, 0)) and S.pwFindWait <= 0 then
        S.pwFindWait = 20
        local okR, found = pcall(findRoundCounter, root)
        roundWidget = okR and found or roundWidget
        S.pwRoundWidget = roundWidget
    end
    if pwOn and not S.pwInfImage and S.hud then
        local okI, img = pcall(make, "UIImage")
        if okI and img then
            setPeekFrameImage(img, "vega_pw_infinity")
            call(img, "SetAlpha", 0)
            call(S.hud, "addElement", img)
            S.pwInfImage = img
        end
    end
    if roundWidget then
        if pwOn then
            if not S.pwInfinity then
                local okA, alpha = pcall(call, roundWidget, "GetAlpha")
                S.pwRoundAlpha = okA and tonumber(alpha) or 1
            end
            call(roundWidget, "SetAlpha", 0)
        elseif S.pwInfinity then
            call(roundWidget, "SetAlpha", S.pwRoundAlpha or 1)
        end
    end
    if S.pwInfImage then
        local origin = nativeHudRect(S.hud, 0, 0)
        local rect = pwOn and origin and roundWidget and nativeHudRect(get(roundWidget, "roundnumber") or roundWidget, origin[1], origin[2])
        if rect then
            local w = math.floor((rect[3] - rect[1]) * 0.45)
            local h = math.floor(w * 76 / 131)
            local x = math.floor(rect[1] + (rect[3] - rect[1] - w) / 2)
            local y = math.floor(rect[2] + (rect[4] - rect[2] - h) / 2)
            local key = x .. ":" .. y .. ":" .. w
            if key ~= S.pwInfKey then
                S.pwInfKey = key
                position(S.pwInfImage, x, y, w, h)
            end
        end
        setIfChanged(S.pwInfImage, "SetAlpha", (pwOn and rect and not hidden) and 1 or 0)
    end
    S.pwInfinity = pwOn
    local storageText, gamblerText = "", ""

    local prompted = PROMPTS[kind] ~= nil
    if S.songPicker or (prompted and hidden) then peekHide()
    elseif prompted and peekShow(kind, payload) then
    elseif kind == 1 then gamblerText = "GAMBLER - Press Interact: 1000 Essence | Random reward or penalty"
    elseif kind == 2 then gamblerText = "GAMBLER - Used this round. Come back next round."
    elseif kind == 3 then storageText = "BANK: " .. payload .. " / 250000 | Interact: deposit 1000 | Aim + Interact: withdraw 1000"
    elseif kind == 4 then storageText = "WEAPON LOCKER: EMPTY | Interact: store | Aim + Interact: retrieve"
    elseif kind == 5 then storageText = "WEAPON LOCKER: OCCUPIED | Interact: store | Aim + Interact: retrieve"
    elseif kind == 6 then storageText = STORAGE_NOTICES[payload + 1] or ""
    elseif kind == 7 then gamblerText = "GAMBLER: " .. (GAMBLER_RESULTS[payload + 1] or "")
    elseif kind == 8 then gamblerText = "93.5 PEEKS F.M. - Press Interact to choose a song"
    elseif kind == 9 then gamblerText = "93.5 PEEKS F.M. - Press Interact to change the song"
    elseif kind == 10 then gamblerText = "PEEK PACKAGE! - Press Interact to open"
    elseif kind == 11 then renameStreakPrompt(payload) end
    if kind ~= 11 then S.ksPromptName = nil end
    if not prompted and S.peekKind then peekHide() end
    setIfChanged(S.storage, "setText", storageText)
    local peekLeft, peekName = read("vega_peekfm_status"):match("^(%d+)|(.+)$")
    peekLeft = tonumber(peekLeft) or 0
    local okF, fm = false, 0
    if type(omnvar) == "function" then okF, fm = pcall(omnvar, 0, "ui_killcam_killedby_progress") end
    fm = okF and tonumber(fm) or 0
    if fm > 0 then
        local songs = SONG_CATALOGS[math.floor(fm / 65536)]
        local name = songs and songs[math.floor(fm / 1024) % 64]
        if name then peekLeft, peekName = fm % 1024, name end
    end
    local peekActive = peekLeft > 0 and peekName ~= nil
    pcall(cursedMode)
    S.owcLogIn = (S.owcLogIn or 0) - 1
    if S.owcLogIn <= 0 then S.owcLogIn = 10; pcall(function()
        local K = rawget(_G, "KRONOS")
        local parts = {}
        for i = 0, 11 do parts[#parts + 1] = read(i == 0 and "owc_sizes" or ("owc_sizes" .. i)) end
        local sizes = table.concat(parts)
        if sizes ~= "" and sizes ~= S.owcSizes and type(K) == "table" and type(K.log) == "function" then S.owcSizes = sizes; K.log("owc sizes: " .. sizes) end
        local sp = {}
        for i = 0, 63 do sp[#sp + 1] = read("owc_stock" .. i) end
        local stock = table.concat(sp)
        if stock ~= "" and stock ~= S.owcStock and type(K) == "table" and type(K.log) == "function" then S.owcStock = stock; K.log("owc stock: " .. stock) end
    end) end
    updateNativeHudPositions(root, sw, peekActive)
    if (S.counterFrame and counterActive and (not hidden or editingHud))
        or (S.peekRadioFrame and peekActive and not hidden)
        or (S.songPicker and S.songPicker.frame) then
        applyPeekFrameTheme()
    end
    if S.peekRadio then

        if peekName == "Headphone Song" then peekName = SONG_CATALOGS[1][1]
        elseif peekName == "Turret Song" then peekName = SONG_CATALOGS[1][2] end
        setIfChanged(S.peekRadioName, "setText", peekActive and "Peek F.M. Now Playing:" or "")
        setIfChanged(S.peekRadioTrack, "setText", peekActive and peekName or "")
        setIfChanged(S.peekRadioTime, "setText", peekActive and (peekLeft .. "s LEFT") or "")
        setIfChanged(S.peekRadio, "SetAlpha", (not hidden and peekActive) and 1 or 0)
    end
    local refund = read("bo7_cp_refund_status")
    if refund ~= S.lastRefund then
        if refund:match("^refunded:") then S.refundText = "PERK REFUNDED: 60% OF PRICE"; S.refundTicks = 40
        elseif refund:match("^failed:") then S.refundText = "PERK COULD NOT BE REMOVED - NO REFUND GIVEN"; S.refundTicks = 40
        elseif refund:match("^eternal:") then S.refundText = "ETERNAL PERKS CANNOT BE REFUNDED"; S.refundTicks = 40 end
        S.lastRefund = refund
    end
    S.refundTicks = (S.refundTicks or 0) - 1
    setIfChanged(S.refund, "setText", S.refundTicks > 0 and S.refundText or read("bo7_cp_refund_hint"))
    setIfChanged(S.gambler, "setText", gamblerText)
end
local function tick()
    if not S.enabled then return false end
    local ok, err = pcall(step)
    if not ok and err ~= S.lastError then
        S.lastError = err
    end
    return true
end
local ensureScheduler
local timerTick
timerTick = function()
    if not tick() then return end
    local root = rootForHud()
    local ok, timer = pcall(function() return root:Wait(100) end)
    if ok and timer then timer.onComplete = timerTick
    else
        S.scheduled = false
    end
end
ensureScheduler = function()
    if not S.enabled or S.scheduled then return end
    local dw = get(rawget(_G, "Frame"), "DoWork")
    local queue = get(dw, "Queue") or get(dw, "queue")
    if type(queue) == "function" then
        local frames, nextAt = 0, 0
        local eng = rawget(_G, "Engine")
        local okMs, msFn = pcall(function() return eng.GetMilliseconds end)
        if not okMs or type(msFn) ~= "function" then msFn = nil end
        local ok, err = pcall(queue, dw, function()
            if not S.enabled then S.scheduled = false; return false end
            if msFn then
                local okT, now = pcall(msFn)
                now = okT and tonumber(now)
                if now then
                    if now >= nextAt then nextAt = now + 100; tick() end
                    return true
                end
            end
            frames = frames + 1
            if frames % 6 == 0 then tick() end
            return true
        end)
        if ok then
            S.scheduled = true
            return
        end
    end
    if rootForHud() then
        S.scheduled = true
        timerTick()
    end
end
S.ensureScheduler = ensureScheduler
local kronos = rawget(_G, "kronos") or rawget(_G, "KRONOS")
local onRequire = get(kronos, "onRequire")
if type(onRequire) == "function" then
    pcall(onRequire, function()
        installKillstreakCraftingUI()
        ensureScheduler()
    end)
end
ensureScheduler()

function S.tidyStore(raw)
    local out, changed, hasCap = {}, false, false
    for item in raw:gmatch("[^;]+") do
        local entry = item
        local k, v = entry:match("^([^=]+)=(.*)$")

        if k == "zmconfirmpos5" then
            local kept = {}
            for g in v:gmatch("[^/]+") do if not g:match("^%d+,0,0,0,0,1$") then kept[#kept + 1] = g end end
            if #kept == 0 then v = "" elseif table.concat(kept, "/") ~= v then entry, v, changed = "zmconfirmpos5=" .. table.concat(kept, "/"), table.concat(kept, "/"), true end
        end
        if not k or k == "enhbtntheme" or k == "vegamut" or k == "zmnudge" or (v == "" and (k == "zmconfirmpos5" or k == "zmlobbypos" or k == "zmbst")) then
            changed = true
        else
            if k == "cap" then hasCap = true end
            if k == "zmpos" and v ~= "" and v:sub(1, 1) ~= "@" then
                local packed = S.packPos(v)
                if packed ~= v then entry, changed = "zmpos=" .. packed, true end
            end
            if k and k:sub(3) == "music" and v == "damned_bo" then entry, changed = k .. "=damned_bo2", true end
            out[#out + 1] = entry
        end
    end
    if not hasCap then table.insert(out, 1, "cap=1000"); changed = true end
    return changed and (table.concat(out, ";") .. ";") or nil
end
do
    local tidy = S.tidyStore(read("kronos_bo6_var"))
    if tidy then write("kronos_bo6_var", tidy) end
end

local function findUltraItem()
    local bundle = get(Engine, "GetScriptBundle")
    if type(bundle) ~= "function" then return end
    local list, listKind
    for kind = 0, 15 do
        local ok, value = pcall(bundle, XH("32cf05ca6b147e9f", kind))
        if ok and value ~= nil and get(value, "purchasemenus") then list, listKind = value, kind; break end
    end
    if not list then return end
    local rarityRef = XH("2a699cbbf39ea43b", 0)
    local function open(t, field)
        local ref = get(t, field)
        if ref == nil then return nil end
        local ok, value = pcall(bundle, ref)
        return ok and value or nil
    end

    for _, menu in ipairs(get(list, "purchasemenus") or {}) do
        local tabs = open(open(menu, "purchasemenu"), "purchaseitemstablistasset")
        for _, row in ipairs(get(tabs, "purchasetabitems") or {}) do
            local tab = open(row, "purchasetabitem")
            if get(tab, "ref") == rarityRef then
                for _, entry in ipairs(get(open(tab, "purchaseitemsasset"), "purchaseitems") or {}) do
                    local item = open(entry, "purchaseitem")
                    if tonumber(get(item, "tier")) == 5 then
                        return item
                    end
                end
            end
        end
    end
end

local function put(t, k, v)
    t[k] = v
    local xh = rawget(_G, "xhash")
    if type(xh) == "function" then pcall(function() t[xh(k)] = v end) end
end

local function ultraData(card, controller)
    local data = {}
    local okB, base = pcall(call, card.veLegendary, "getbuttondata")
    if okB and type(base) == "table" then for k, v in pairs(base) do data[k] = v end end
    local item = S.ultraItem or nil
    local cost = tonumber(get(item, "cost")) or card.veBaseCost or 0
    local current = tonumber(get(data, "CurrentTier")) or 0
    local total = cost

    local sent, rarity = read("vega_ultra_price"):match("^(%d+),(%d+)$")
    if sent then
        total, current = tonumber(sent), tonumber(rarity)
    elseif current < 4 then
        total = total + (tonumber(get(data, "dynamiccost")) or tonumber(get(data, "cost")) or 0)
    end
    put(data, "tier", 5)
    put(data, "CurrentTier", current)
    put(data, "cost", cost)
    put(data, "dynamiccost", total)
    for _, field in ipairs({ "displayname", "shortdisplayname", "description", "lockedText" }) do
        if get(item, field) ~= nil then put(data, field, get(item, field)) end
    end

    put(data, "image", get(item, "icon") or "vega_ultra_rarity")
    if get(item, "tiericon") ~= nil then put(data, "tiericon", get(item, "tiericon")) end
    if get(item, "toplineicon") ~= nil then put(data, "toplineimage", get(item, "toplineicon")) end
    local can
    local currency = get(get(data, "currencydata"), "currencyname")
    local afford = get(rawget(_G, "CurrencyUtils"), "CanAfford")
    if currency and type(afford) == "function" then
        local okA, value = pcall(afford, controller, currency, total)
        if okA then can = value end
    end
    put(data, "CanAfford", can)
    return data
end

local function usable(s) return type(s) == "string" and s ~= "" and not s:find("#x", 1, true) end

local function showUltraInfo(card, controller)
    local tab = get(S.arsenalMenu, "activeTabWidget")
    local info = get(tab, "UpgradeItemInfo")
    if not info then return end
    local data = ultraData(card, controller)
    local engine = rawget(_G, "Engine")
    local localize, mark = get(engine, "Localize"), get(engine, "MarkLocalized")
    local word, desc
    pcall(function() word = localize(get(data, "displayname")) end)
    if not usable(word) then word = mark("^1ULTRA^7") end
    pcall(function() desc = localize(get(data, "description")) end)
    if not usable(desc) then desc = "Ultra | Tier 6 Damage" end
    local owned = (tonumber(get(data, "CurrentTier")) or 0) >= 5
    local canAfford = get(data, "CanAfford")
    local currencyName = get(get(data, "currencydata"), "namestring")

    local rawWeapon, route
    local candidates = {
        { "_DataSources", "cg", "player", "currentWeapon", "displayname" },
        { "_DataSources", "cg", "player", "currentWeapon", "displayName" },
        { "DataSources", "alwaysLoaded", "player", "currentWeapon", "displayName" },
    }
    for i, path in ipairs(candidates) do
        local node = get(_G, path[1])
        for n = 2, #path do node = get(node, path[n]) end
        local okV, value = pcall(call, node, "GetValue", controller)
        if okV and value ~= nil and value ~= "" then rawWeapon, route = value, i; break end
    end
    if rawWeapon == nil then
        if not S.weaponNameSource then
            local ctor = get(get(rawget(_G, "LUI"), "DataSourceInControllerModel"), "new")
            if type(ctor) == "function" then
                local okS, src = pcall(ctor, "cg.player.currentWeapon.displayName")
                if okS and src then S.weaponNameSource = src end
            end
        end
        local okV, value = pcall(call, S.weaponNameSource, "GetValue", controller)
        if okV and value ~= nil and value ~= "" then rawWeapon, route = value, 4 end
    end

    local suffix, plainSuffix
    if owned then
        local tabdata = get(tab, "_tabdata")
        local maxed = get(data, "maxpurchasederrorstring") or get(tabdata, "maxpurchasederrorstring")
        pcall(function() suffix = localize(maxed) end)
        plainSuffix = "ALREADY PURCHASED"
    elseif canAfford == false then
        pcall(function() suffix = localize(XH("75cef9845eb246c6", 3), currencyName) end)
        plainSuffix = "NOT ENOUGH SALVAGE"
    end
    local name
    pcall(function()
        name = localize(XH("11fcbe31ea172ae6", 3), word, rawWeapon)
        if plainSuffix then
            if not usable(suffix) then suffix = mark(plainSuffix) end
            name = localize(XH("761ade126ec34aae", 3), name, suffix)
        end
    end)
    if not usable(name) or not name:upper():find("ULTRA", 1, true) then
        local weapon = ""
        pcall(function() weapon = localize(rawWeapon) end)
        name = "^1ULTRA^7 TIER UPGRADE FOR " .. tostring(weapon):upper()
        if plainSuffix then name = name .. " - ^1" .. plainSuffix .. "^7" end
    end
    call(get(info, "name"), "setText", name)
    call(get(info, "description"), "setText", desc)
end

S.refreshUltra = function(card)
    local controller = card.veController or 0
    if card.veTile then
        local data = ultraData(card, controller)
        local key = tostring(data.CurrentTier) .. ":" .. tostring(data.dynamiccost) .. ":" .. tostring(data.CanAfford)
        key = key .. ":" .. tostring(data.image)
        if key ~= card.veTileKey then
            local setup = get(card.veTile, "setupweapontierupgradebutton")
            local ok, err = true, nil
            if type(setup) == "function" then
                ok, err = pcall(setup, card.veTile, controller, data, get(get(S.arsenalMenu, "activeTabWidget"), "_tabdata"))
            end
            if ok then

                local engine = rawget(_G, "Engine")
                pcall(function() call(get(card.veTile, "itemimage"), "setImage", RegisterMaterial(data.image)) end)
                pcall(function()
                    call(get(card.veTile, "cost"), "setText", get(engine, "Localize")(get(get(data, "currencydata"), "iconstringcountref"), data.dynamiccost))
                end)
                card.veTileKey = key
                if not card.veTileShown then
                    card.veTileShown = true
                    call(card.veTile, "SetAlpha", 1)
                    for _, own in ipairs(card.veOwn) do call(own[1], "SetAlpha", 0) end
                    card.vePaint(card.veFocus)
                end
            else

                call(card.veTile, "SetAlpha", 0)
                card.veTile = nil
                card.veTileShown = false
                for _, own in ipairs(card.veOwn) do call(own[1], "SetAlpha", own[2]) end
                card.vePaint(card.veFocus)
            end
        end
    end
    if card.veFocus then pcall(showUltraInfo, card, controller) end
end

S.attachUltra = function(result)
    if not read("vega_ultra_row"):match("^(%d+),(%d+)$") then return end
    S.arsenalAttached = true
    S.arsenalState = "attached"

    call(result, "addEventHandler", "gamepad_button", function(_, event)
        local tile = S.ultraTile
        if not tile or not event or event.down == false then return end
        local grid = get(S.ultraTab, "tiergridlayout")
        local controller = event.controller or 0
        if event.button == "right" and not tile.veFocus and S.legendaryFocused then
            pcall(call, grid, "processEvent", { name = "lose_focus", controller = controller })
            pcall(call, tile, "processEvent", { name = "gain_focus", controller = controller })
            return true
        elseif event.button == "left" and tile.veFocus then
            pcall(call, tile, "processEvent", { name = "lose_focus", controller = controller })
            pcall(call, grid, "processEvent", { name = "gain_focus", controller = controller })
            return true
        end
    end)
end

local function watchLegendary(tile, legendary)
    if not legendary or tile.veWatched == legendary then return end
    tile.veWatched = legendary
    S.legendaryFocused = false
    local okF, inFocus = pcall(call, legendary, "isInFocus")
    if okF and inFocus == true then S.legendaryFocused = true end
    call(legendary, "addEventHandler", "gain_focus", function()
        if tile.veWatched == legendary then S.legendaryFocused = true end
    end)
    call(legendary, "addEventHandler", "lose_focus", function()
        if tile.veWatched == legendary then S.legendaryFocused = false end
    end)
end
S.watchLegendary = watchLegendary

S.buildUltraTile = function(tab, legendary)
    local index, baseCost = read("vega_ultra_row"):match("^(%d+),(%d+)$")
    if not index then return end
    if S.ultraItem == nil then S.ultraItem = findUltraItem() or false end
    local tile = get(rawget(_G, "MenuBuilder"), "BuildRegisteredType")("upgradesequenceitem", { controllerIndex = 0 })
    if not tile then return end
    tile.id = "vega_arsenal_ultra"

    call(tile, "SetAnchorsAndPosition", 0.5, 0.5, 1, 0, 250, 350, -175, -55)
    call(tile, "SetAlpha", 0)
    tile.veTile = tile
    tile.veOwn = {}
    tile.veLegendary = legendary
    tile.veBaseCost = tonumber(baseCost)
    tile.vePaint = function(focused)
        local animate = get(rawget(_G, "ACTIONS"), "AnimateSequence")
        if type(animate) == "function" then pcall(animate, tile, focused and "onFocus" or "offfocus") end
    end
    local function setFocus(focused, controller)
        if controller then tile.veController = controller end
        if tile.veFocus == focused then return end
        tile.veFocus = focused
        tile.vePaint(focused)
        if focused then pcall(showUltraInfo, tile, tile.veController or 0) end
    end
    local function purchase()
        local notify = get(rawget(_G, "Engine"), "NotifyServer")
        if notify then notify("arsenal_tierupgrade_purchase", tonumber(index)) end
        return true
    end

    call(tile, "addEventHandler", "gain_focus", function(_, event) setFocus(true, event and event.controller) end)
    call(tile, "addEventHandler", "lose_focus", function() setFocus(false) end)
    call(tile, "addEventHandler", "button_over", function(_, event) setFocus(true, event and event.controller) end)
    call(tile, "addEventHandler", "button_up", function() setFocus(false) end)
    call(tile, "addEventHandler", "button_action", purchase)
    call(tab, "addElement", tile)
    S.arsenalState = "tile"
    return tile
end
