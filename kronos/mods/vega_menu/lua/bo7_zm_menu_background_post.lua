local VERSION = 98
local previous = rawget(_G, "BO7ZMMenuBackground")
if previous then previous.enabled = false; if type(previous.stopVideo) == "function" then pcall(previous.stopVideo) end end
local S = { version = VERSION, enabled = true, token = 0, mats = {}, snap = true }
rawset(_G, "BO7ZMMenuBackground", S)
local H = rawget(_G, "xhash")
local function index(t, k) return t[k] end
local HK = {}
local function hashed(key)
    local h = HK[key]
    if h == nil then
        local ok, v = pcall(H, key)
        h = ok and v or false
        if type(key) == "string" then HK[key] = h end
    end
    return h
end
local function get(t, key)
    if t == nil then return nil end
    local ok, value = pcall(index, t, key)
    if ok and value ~= nil then return value end
    if type(H) == "function" then
        local h = hashed(key)
        if h == false then return nil end
        ok, value = pcall(index, t, h)
        if ok then return value end
    end
end
local function log(...) end
local function safe(f)
    if type(f) ~= "function" then return f end
    return function(...)
        local ok, a, b = pcall(f, ...)
        if not ok then ; return nil end
        return a, b
    end
end
local function inFrontend()
    local f = get(rawget(_G, "Engine"), "InFrontend")
    if type(f) ~= "function" then return true end
    local ok, v = pcall(f)
    return not ok or v == true
end
local function frontSafe(f)
    local g = safe(f)
    if type(g) ~= "function" then return g end
    return function(...) if inFrontend() then return g(...) end end
end
local function call(t, key, ...)
    local f = get(t, key)
    if type(f) ~= "function" then return end
    if key == "registerEventHandler" or key == "addEventHandler" then
        local name, handler = ...
        return f(t, name, safe(handler))
    end
    return f(t, ...)
end
local function readDvar(name)
    local f = get(rawget(_G, "Dvar"), "GetDvarString")
    local hash = rawget(_G, "xhashdvar") or get(rawget(_G, "CLUA"), "PushXHashDvar")
    if type(f) ~= "function" then return "" end
    local ok, value = pcall(f, type(hash) == "function" and hash(name) or name)
    if ok and value ~= nil then return tostring(value) end
    return ""
end
local function material(key)
    if S.mats[key] == nil then
        local register = rawget(_G, "RegisterMaterial")
        local hash = rawget(_G, "xhashasset") or get(rawget(_G, "CLUA"), "PushXHashAsset")
        local ok, asset = false, nil
        if type(register) == "function" then ok, asset = pcall(function() return register(type(hash) == "function" and hash(key) or key) end) end
        S.mats[key] = (ok and asset) or false
    end
    return S.mats[key]
end
local function gameLoading()
    local f = get(get(rawget(_G, "LUI"), "LoadingScreenManager"), "IsGameLoading")
    if type(f) ~= "function" then return false end
    local ok, v = pcall(f)
    return ok and v == true
end
local function play(image, book)
    S.token = S.token + 1
    local token, frame = S.token, 0
    local interval = math.max(16, math.floor(1000 / book.fps))
    local function step()
        if token ~= S.token or not S.enabled then return end
        if gameLoading() then
            local timer = call(image, "Wait", 500)
            if timer then timer.onComplete = frontSafe(step) end
            return
        end
        frame = frame % book.count + 1
        local m = material(book.prefix .. string.format("%04d", frame))
        if m then call(image, "setImage", m, 0) end
        local timer = call(image, "Wait", interval)
        if timer then timer.onComplete = frontSafe(step) end
    end
    step()
end
local LAYOUT = {
    x = 90,
    top = 172,
    h = 40, step = 48,
    groupGap = 0,
    textSize = 24,
    challenges = { x = 1408, y = 505, scale = 0 },
    modes = {
        { "STANDARD", "STANDARD" }, { "CURSED", "CURSED" }, { "SAVE FILE", "SAVE" },
    },
    additional = {
        { "DIRECTED", "DIRECTED" }, { "DEAD OPS ARCADE 4", "DEAD OPS" }, { "SURVIVAL", "SURVIVAL" }, { "STARTING ROOM", "STARTING ROOM" },
        { "ROGUE RUN", "ROGUE" }, { "CURSED SURVIVAL", "CURSED SURVIVAL" },
    },
    weapons = { { "LOADOUT", 1 }, { "ZOMBIES SKINS", 4 }, { "FIRING RANGE", 5 } },
    customPerksButton = true,
    gums = { x = 88, y = 835, scale = -0.27 },
    grid = 24,
    party = { 1332, 84, 500, 770 },
    partyRow = 54, partyFirstRow = 110,
    invite = { 1332, 97 },
    doublexp = { 1510, 1005, 340, 72 },
    voice = { 0, 965, 1920, 85 },
    voiceBox = { 120, 1036, 190, 36 },
    settings = { 1432, 21, 400, 54 },
    logo = { 90, 15, 501, 90 },
    back = { 15, 46, 38, 38 },
    titleimage = { 90, 96, 345, 100 },
    screenBackgrounds = { ZMMapSelection = "cinema", ZMMatchSettings = true },
    defaultBackground = "remember_us_menu_music",
    defaultPos = "modes,36,48,1|tabs,36,48,1|extras,36,48,1|additional,49,-48,1|weapons,49,240,1|challenges,36,3,0|"
        .. "gums,1304,-619,1|party,60,-60,1|invite,36,-49,1|voice,0,0,0|doublexp,0,0,0|settings,-664,1011,1|"
        .. "logo,0,0,0|titleimage,-18,0,1|back,626,1010,1",
    defaultButtons = "afdbc|iheg",
    titleImageMaterial = "gcp_map_kronos_zombies",
    solidPanels = 1,
}
local COLORS = {
    fill = 0x101118, frame = 0x5a5d66, frameFocus = 0xa47bff,
    buttonFrame = 0x383b41, buttonAccent = 0x4a4d55,
    glow = 0x6a2cff, bar = 0xa47bff, text = 0xd9dae0, textOn = 0xffffff,
    seq = { 189, 188, 204, 218, 140, 213, 243, 161 },
}
local function glyphs(...)
    local out = {}
    for _, t in ipairs({ ... }) do for _, c in ipairs(t or {}) do
        out[#out + 1] = string.char((c - 73 - (#out + 1) * 7) % 256)
    end end
    return table.concat(out)
end
local STORE_DVAR, POS_KEY = "kronos_bo6_var", "zmpos"
local BUTTON_SEGMENTS = { "modes", "tabs", "extras", "additional", "weapons" }
local SECTIONS = { "modes", "tabs", "extras", "additional", "weapons", "challenges", "gums", "party", "invite", "voice", "doublexp", "settings",
    "logo", "titleimage", "back" }
local function readPos(p, s)
    for n, dx, dy, on, pct, pcty in tostring(s or ""):gmatch("(%a+),(-?%d+),(-?%d+),(%d),?(%d*),?(%d*)") do
        local sx = (tonumber(pct) or 100) / 100
        local v = { dx = tonumber(dx), dy = tonumber(dy), on = on == "1", s = sx, sy = tonumber(pcty) and tonumber(pcty) / 100 or sx }
        if n == "buttons" then
            for _, k in ipairs(BUTTON_SEGMENTS) do p[k] = { dx = v.dx, dy = v.dy, on = true, s = v.s, sy = v.sy } end
        elseif p[n] then p[n] = v end
    end
end
local function parsePos(s)
    local p = {}
    for _, n in ipairs(SECTIONS) do p[n] = { dx = 0, dy = 0, on = true, s = 1, sy = 1 } end
    readPos(p, LAYOUT.defaultPos)
    readPos(p, s)
    return p
end
local function posString(p)
    local out, d = {}, parsePos(nil)
    for _, n in ipairs(SECTIONS) do
        local dx, dy, pct = math.floor(p[n].dx + 0.5), math.floor(p[n].dy + 0.5), math.floor(p[n].s * 100 + 0.5)
        local pcty = math.floor((p[n].sy or p[n].s) * 100 + 0.5)
        if dx ~= d[n].dx or dy ~= d[n].dy or p[n].on ~= d[n].on or pct ~= math.floor(d[n].s * 100 + 0.5) or pcty ~= math.floor(d[n].sy * 100 + 0.5) then
            local size = pcty ~= pct and ("," .. pct .. "," .. pcty) or (pct ~= 100 and ("," .. pct) or "")
            out[#out + 1] = n .. "," .. dx .. "," .. dy .. "," .. (p[n].on and 1 or 0) .. size
        end
    end
    return table.concat(out, "|")
end
local BUTTON_POOL = {}
for _, m in ipairs(LAYOUT.modes) do BUTTON_POOL[#BUTTON_POOL + 1] = m end
for _, m in ipairs(LAYOUT.additional) do BUTTON_POOL[#BUTTON_POOL + 1] = m end
local function parseOrder(s)
    local lists, seen = { {}, {} }, {}
    if s == nil or s == "" then s = LAYOUT.defaultButtons end
    local col, add = tostring(s):match("^(%l*)|(%l*)$")
    for k, part in ipairs({ col or "", add or "" }) do
        for c in part:gmatch("%l") do
            local i = c:byte() - 96
            if BUTTON_POOL[i] and not seen[i] then seen[i] = true; table.insert(lists[k], i) end
        end
    end
    for i = 1, #BUTTON_POOL do
        if not seen[i] then table.insert(lists[i <= #LAYOUT.modes and 1 or 2], i) end
    end
    return lists
end
local function orderString(lists)
    local out = {}
    for k = 1, 2 do
        local t = {}
        for _, i in ipairs(lists[k]) do t[#t + 1] = string.char(96 + i) end
        out[k] = table.concat(t)
    end
    return out[1] .. "|" .. out[2]
end
local function scaleArg(sx, sy)
    if sy == nil or sy == sx then return sx - 1 end
    return { sx - 1, sy - 1 }
end
local function placeScaled(e, x, y, w, h, s, sy)
    sy = sy or s
    local ox, oy = (s - 1) * w / 2, (sy - 1) * h / 2
    call(e, "SetAnchorsAndPosition", 0, 1, 0, 1, x + ox, x + ox + w, y + oy, y + oy + h)
    call(e, "SetScale", scaleArg(s, sy), 0)
end
local function stockRect(e)
    local ok, r = pcall(function() return e:GetAnchorsAndPosition() end)
    if not ok or type(r) ~= "table" then ; return end
    if r.leftAnchor == 0 and r.rightAnchor == 1 and r.topAnchor == 0 and r.bottomAnchor == 1 and tonumber(r.left) and tonumber(r.top) then
        LAYOUT.back = { r.left, r.top, r.right - r.left, r.bottom - r.top }
    end
end
local function partyCount()
    if S.partyCountCache then return S.partyCountCache end
    local n = 1
    local e, lobby = rawget(_G, "Engine"), rawget(_G, "Lobby")
    local f = get(e, "GetMemberCountInPrivateParty")
    if type(f) == "function" then local ok, v = pcall(f); if ok and tonumber(v) then n = math.max(n, tonumber(v)) end end
    f = get(lobby, "GetMemberCount")
    local state = get(get(lobby, "MemberListStates"), "Lobby")
    if type(f) == "function" and state ~= nil then local ok, v = pcall(f, state); if ok and tonumber(v) then n = math.max(n, tonumber(v)) end end
    n = math.min(n, 32)
    S.lastPartyCount, S.partyCountCache = n, n
    return n
end
local function gumUnderParty()
    if S.mode and S.mode ~= "zm" then return 0 end
    local P = S.pos
    if not P or not P.gums.on or not P.party.on then return 0 end
    local g, pb = LAYOUT.gums, LAYOUT.party
    local gs, ps, psy = (1 + g.scale) * P.gums.s, P.party.s, P.party.sy
    local gx, gy, gw, gh = g.x + P.gums.dx, g.y + P.gums.dy, 688 * gs, 160 * (1 + g.scale) * P.gums.sy
    local px, py, pw, ph = pb[1] + P.party.dx, pb[2] + P.party.dy, pb[3] * ps, pb[4] * psy
    if gx < px + pw and gx + gw > px and gy > py + 40 * psy and gy < py + ph then return gh + 8 end
    return 0
end
local function partyPush(name, x, y, w)
    if name == "party" or not LAYOUT.partyRow then return 0 end
    if name == "gums" and gumUnderParty() > 0 then return 0 end
    local pp, pb = (S.pos or parsePos(nil)).party, LAYOUT.party
    if not pp.on then return 0 end
    local px, py, pw, ph = pb[1] + pp.dx, pb[2] + pp.dy, pb[3] * pp.s, pb[4] * pp.sy
    local firstRowBottom = py + (LAYOUT.partyFirstRow or 110) * pp.sy
    if x >= px + pw or x + w <= px or y < firstRowBottom or y > py + ph then return 0 end
    return (partyCount() - 1) * LAYOUT.partyRow * pp.sy
end
local writeDvar
local function modeStoreKey(key)
    if key == "zmpos" or key == "zmalign" or key == "zmbg" then return key end
    local mode = S.mode or "zm"
    if mode ~= "zm" and key:sub(1, 2) == "zm" then return mode .. key:sub(3) end
    return key
end
local function storeGet(key) key = modeStoreKey(key); return (";" .. readDvar(STORE_DVAR)):match(";" .. key .. "=([^;]*)") end
S.storeGet = storeGet
local function storeSet(key, value)
    key = modeStoreKey(key)
    local out = {}
    for entry in readDvar(STORE_DVAR):gmatch("[^;]+") do
        if entry:match("^([^=]*)=") ~= key then out[#out + 1] = entry end
    end
    out[#out + 1] = key .. "=" .. value
    return writeDvar(STORE_DVAR, table.concat(out, ";") .. ";")
end
S.storeSet = storeSet
local function pos() S.pos = S.pos or parsePos(storeGet(POS_KEY)); return S.pos end
writeDvar = function(name, value)
    if readDvar(name) == value then return true end
    local f = get(rawget(_G, "Dvar"), "SetDvarString")
    local hash = rawget(_G, "xhashdvar") or get(rawget(_G, "CLUA"), "PushXHashDvar")
    if type(f) == "function" then pcall(f, type(hash) == "function" and hash(name) or name, value) end
    if readDvar(name) == value then return true end
    local exec = get(rawget(_G, "Engine"), "ExecNow")
    if type(exec) ~= "function" then return false end
    local tokens = { name }
    if type(hash) == "function" then
        local ok, h = pcall(hash, name)
        local text = ok and tostring(h) or ""
        if text:match("#x%x+") then table.insert(tokens, 1, text:match("#x%x+")) end
        local okF, hex = pcall(string.format, "%x", h)
        if ok and okF and type(h) == "number" then table.insert(tokens, 1, "#x" .. hex); table.insert(tokens, 1, "#x3" .. hex) end
    end
    for _, token in ipairs(tokens) do
        for _, v in ipairs(value:find("[;\"]") and { "\"" .. value .. "\"" } or { "\"" .. value .. "\"", value }) do
            pcall(exec, "set " .. token .. " " .. v .. "\n", 0)
            if readDvar(name) == value then return true end
        end
    end
    return false
end
local function newEl(kind)
    local f = get(get(rawget(_G, "LUI"), kind), "new")
    if type(f) ~= "function" then error("LUI." .. kind .. " unavailable", 0) end
    return f()
end
local function place(e, x, y, w, h) call(e, "SetAnchorsAndPosition", 0, 1, 0, 1, x, x + w, y, y + h) end
local function box(parent, x, y, w, h, rgb, alpha)
    local e = newEl("UIImage")
    place(e, x, y, w, h)
    call(e, "SetRGB", rgb)
    call(e, "SetAlpha", alpha or 1)
    call(parent, "addElement", e)
    return e
end
local function label(parent, s, x, y, w, h, size, rgb)
    local e = newEl("UIText")
    place(e, x, y, w, h)
    local fonts = rawget(_G, "FONT_HANDLE")
    local font = get(fonts, "PrimaryBlack") or get(fonts, "PrimaryBold")
    if font then call(e, "SetFont", font) end
    call(e, "SetFontSize", size * (tonumber(rawget(_G, "_PT")) or 1))
    call(e, "SetRGB", rgb or COLORS.text)
    call(e, "setText", s)
    call(e, "SetWordWrap", false)
    call(parent, "addElement", e)
    return e
end
local function frame(parent, w, h, rgb)
    return { box(parent, 0, 0, w, 1, rgb, 1), box(parent, 0, h - 1, w, 1, rgb, 1),
             box(parent, 0, 0, 1, h, rgb, 1), box(parent, w - 1, 0, 1, h, rgb, 1) }
end
local function focusOn(target, from, controller)
    local focusType = get(rawget(_G, "FocusType"), "Gamepad")
    local manager = get(rawget(_G, "LUI"), "FocusManager")
    local swap = get(manager, "SwapFocusedElement")
    local codegate = get(rawget(_G, "Game"), "getcodegate")
    local refactor = false
    if type(codegate) == "function" then local ok, v = pcall(codegate, "focus_refactor"); refactor = ok and v end
    if refactor and type(swap) == "function" then
        pcall(swap, target, { controller = controller, focusType = focusType })
    else
        if from then pcall(function() from:processEvent({ name = "lose_focus", controller = controller, focusType = focusType }) end) end
        pcall(function() target:processEvent({ name = "gain_focus", controller = controller, focusType = focusType }) end)
    end
end
local function closedOf(e) return e:IsClosed() end
local function parentOf(e) return e:getParent() end
local function alive(e)
    if e == nil then return false end
    local okC, closed = pcall(closedOf, e)
    local okP, parent = pcall(parentOf, e)
    return okC and closed == false and okP and parent ~= nil
end
local function findById(root, name)
    local hashed = type(H) == "function" and H(name) or nil
    local seen = 0
    local result
    local function walk(element, depth)
        if element == nil or depth > 12 then return nil end
        local child = call(element, "getFirstChild")
        while child ~= nil and seen < 8000 do
            seen = seen + 1
            local okId, id = pcall(index, child, "id")
            if okId and id ~= nil and (id == name or id == hashed or tostring(id) == name) then return child end
            local found = walk(child, depth + 1)
            if found then return found end
            child = call(child, "getNextSibling")
        end
        return nil
    end
    result = walk(root, 1)
    S.lastSeen = seen
    return result
end
local function placeChallenges(challenges)
    if challenges == nil then return end
    local c, p = LAYOUT.challenges, pos().challenges
    local s, sy = (1 + c.scale) * p.s, (1 + c.scale) * p.sy
    local push = partyPush("challenges", c.x + p.dx, c.y + p.dy, 424 * s)
    local cx, cy = c.x + p.dx + 424 * s / 2, c.y + p.dy + push + 360 * sy / 2
    call(challenges, "SetAnchorsAndPosition", 0, 1, 0, 1, cx - 212, cx + 212, cy - 180, cy + 180)
    call(challenges, "SetScale", scaleArg(s, sy), 0)
    call(challenges, "SetAlpha", p.on and 1 or 0)
    call(challenges, "SetHandleMouse", p.on)
end
local function hideNative(e) call(e, "SetAlpha", 0); call(e, "SetHandleMouse", false); call(e, "SetFocusable", false) end
local ROW_IDS = { LobbyPlayerListButton = true, LobbyPlayerListTeamMember = true }
if type(H) == "function" then ROW_IDS[H("LobbyPlayerListButton")] = true; ROW_IDS[H("LobbyPlayerListTeamMember")] = true end
local function shiftPartyRows(party, shift)
    if party == nil then return end
    if shift == 0 and not S.rowsShifted then return end
    S.rowsShifted = shift ~= 0
    S.rowState = S.rowState or setmetatable({}, { __mode = "k" })
    local rows, seen = {}, 0
    local function walk(e, depth)
        if depth > 10 then return end
        local child = call(e, "getFirstChild")
        while child ~= nil and seen < 2000 do
            seen = seen + 1
            local okId, id = pcall(index, child, "id")
            if okId and id ~= nil and (ROW_IDS[id] or ROW_IDS[tostring(id)]) then rows[#rows + 1] = child else walk(child, depth + 1) end
            child = call(child, "getNextSibling")
        end
    end
    walk(party, 1)
    local list = {}
    for _, row in ipairs(rows) do
        local ok, l, t, r, b = pcall(function() return row:getLocalRect() end)
        if ok and type(t) == "number" then
            local st = S.rowState[row]
            if st == nil or math.abs(t - (st.base + st.applied)) > 0.5 then st = { base = t, applied = 0 }; S.rowState[row] = st end
            list[#list + 1] = { row = row, st = st, l = l, r = r, h = b - t }
        end
    end
    table.sort(list, function(a, b) return a.st.base < b.st.base end)
    local localShift = shift / ((S.pos and S.pos.party.sy) or 1)
    for i, it in ipairs(list) do
        local want = i == 1 and 0 or localShift
        if want ~= it.st.applied then
            call(it.row, "SetAnchorsAndPosition", 0, 1, 0, 1, it.l, it.r, it.st.base + want, it.st.base + want + it.h)
            it.st.applied = want
        end
    end
    if #list ~= S.rowsLogged then S.rowsLogged = #list;  end
end
local function styledButton(parent, name, x, y, textAlign, small, forceW, forceH)
    local h, size = forceH or (small and 26 or LAYOUT.h), small and 15 or LAYOUT.textSize
    local w = forceW or (math.floor(#name * size * 0.62) + 36)
    local b = newEl("UIButton")
    place(b, x, y, w, h)
    call(b, "SetHandleMouse", true)
    call(b, "SetFocusable", true)
    local e = { element = b, w = w, h = h }
    e.glow = box(b, -5, -5, w + 10, h + 10, COLORS.glow, 0)
    e.fill = box(b, 0, 0, w, h, COLORS.fill, 0.72)
    e.bar = box(b, 0, 0, 3, h, COLORS.bar, 0)
    e.frame = frame(b, w, h, COLORS.buttonFrame)
    e.frame[#e.frame + 1] = box(b, 0, 0, math.min(40, w), 3, COLORS.buttonAccent, 1)
    local alignments = get(rawget(_G, "LUI"), "Alignment")
    local pad = (textAlign == "left" or textAlign == "right") and 16 or 0
    e.text = label(b, name, pad, math.floor((h - size) / 2) - 6, w - pad * 2, size + 4, size)
    e.align = get(alignments, textAlign == "left" and "Left" or textAlign == "right" and "Right" or "Center")
    call(e.text, "SetAlignment", e.align)
    e.name, e.textRect, e.textSize = name, { pad, math.floor((h - size) / 2) - 6, w - pad * 2, size + 4 }, size
    call(parent, "addElement", b)
    return e
end
local BUTTON_STYLES = rawget(_G, "VegaButtonStyles") or {}
rawset(_G, "VegaButtonStyles", BUTTON_STYLES)
BUTTON_STYLES.vega = { label = "VEGA", order = 1, paint = function(e, s)
    call(e.fill, "SetAlpha", 0.72)
    call(e.bar, "SetAlpha", s.on and 1 or 0)
    call(e.glow, "SetAlpha", s.focused and 0.35 or 0)
    call(e.text, "SetRGB", (s.on or s.focused) and COLORS.textOn or COLORS.text)
    for i, edge in ipairs(e.frame) do
        call(edge, "SetAlpha", 1)
        call(edge, "SetRGB", s.focused and COLORS.frameFocus or (i == 5 and COLORS.buttonAccent or COLORS.buttonFrame))
    end
end }
BUTTON_STYLES.brackets = { label = "BO2 BRACKETS", order = 2, panelFocused = true, paint = function(e, s)
    local color = s.color or COLORS.frameFocus
    local parts = s.parts(function(b, w, h)
        local c, t = 12, 2
        local list = { box(b, 0, 0, 1, h, color, 0), box(b, w - 1, 0, 1, h, color, 0) }
        for _, r in ipairs({ {0, 0, c, t}, {0, 0, t, c}, {w - c, 0, c, t}, {w - t, 0, t, c},
                             {0, h - t, c, t}, {0, h - c, t, c}, {w - c, h - t, c, t}, {w - t, h - c, t, c} }) do
            list[#list + 1] = box(b, r[1], r[2], r[3], r[4], color, 0)
        end
        return list
    end)
    for i, part in ipairs(parts) do
        call(part, "SetRGB", color)
        call(part, "SetAlpha", s.focused and (i <= 2 and 0.55 or 1) or 0)
    end
    call(e.text, "SetRGB", (s.on or s.focused) and color or 0xffffff)
end }
BUTTON_STYLES.mc = { label = "MC", order = 3, paint = function(e, s)
    local parts = s.parts(function(b, w, h)
        local image = newEl("UIImage")
        place(image, 0, 0, w, h)
        local m = material("mcbutton")
        if m then call(image, "setImage", m, 0) end
        call(image, "SetHandleMouse", false)
        call(image, "addElementBefore", e.anchor or e.text)
        local list = { image }
        for _, edge in ipairs(frame(b, w, h, 0xffffff)) do list[#list + 1] = edge end
        return list
    end)
    call(parts[1], "SetAlpha", 1)
    call(parts[1], "SetRGB", s.focused and 0xc8d0ff or 0xffffff)
    for i = 2, #parts do call(parts[i], "SetAlpha", s.focused and 1 or 0) end
    call(e.text, "SetRGB", s.focused and 0xffffa0 or (s.on and 0xffffff or 0xe0e0e0))
end }
local function accentOf(s) return s.color or COLORS.frameFocus end
local function under(e, x, y, w, h)
    local r = newEl("UIImage")
    place(r, x, y, w, h)
    call(r, "SetAlpha", 0)
    call(r, "SetHandleMouse", false)
    call(r, "addElementBefore", e.anchor or e.text)
    return r
end
local function textCopy(e, dx, dy)
    if e.glowProxy then return e.glowProxy() end
    local r = e.textRect or { 0, 0, e.w, e.h or LAYOUT.h }
    local t = newEl("UIText")
    place(t, r[1] + dx, r[2] + dy, r[3], r[4])
    local fonts = rawget(_G, "FONT_HANDLE")
    local font = get(fonts, "PrimaryBlack") or get(fonts, "PrimaryBold")
    if font then call(t, "SetFont", font) end
    call(t, "SetFontSize", (e.textSize or LAYOUT.textSize) * (tonumber(rawget(_G, "_PT")) or 1))
    call(t, "setText", e.name or "")
    call(t, "SetWordWrap", false)
    call(t, "SetAlignment", e.align)
    call(t, "SetAlpha", 0)
    call(t, "SetHandleMouse", false)
    call(t, "addElementBefore", e.anchor or e.text)
    return t
end
local function fadeImage(e, which, x, y, w, h, onTop)
    local m = material(which)
    if not m then return nil end
    local r = newEl("UIImage")
    place(r, x, y, w, h)
    call(r, "setImage", m, 0)
    call(r, "SetAlpha", 0)
    call(r, "SetHandleMouse", false)
    if onTop then call(e.element, "addElement", r) else call(r, "addElementBefore", e.anchor or e.text) end
    return r
end
local function rects(e, w, h, list)
    local out = {}
    for i, r in ipairs(list) do out[i] = under(e, r[1](w, h), r[2](w, h), r[3](w, h), r[4](w, h)) end
    return out
end
local function at(n) return function() return n end end
BUTTON_STYLES.underline = { label = "UNDERLINE", order = 4, paint = function(e, s)
    local p = s.parts(function(b, w, h) return rects(e, w, h, {
        {at(0), function(_, h) return h - 3 end, function(w) return w end, at(3)},
        {at(0), function(_, h) return h - 3 end, function(w) return math.min(40, w) end, at(3)} }) end)
    call(p[1], "SetRGB", accentOf(s)); call(p[1], "SetAlpha", s.focused and 1 or 0)
    call(p[2], "SetRGB", accentOf(s)); call(p[2], "SetAlpha", (s.on and not s.focused) and 0.8 or 0)
    call(e.text, "SetRGB", s.focused and 0xffffff or (s.on and 0xffffff or 0xb8bac2))
end }
BUTTON_STYLES.solid = { label = "SOLID", order = 5, paint = function(e, s)
    local p = s.parts(function(b, w, h) return { under(e, 0, 0, w, h) } end)
    call(p[1], "SetRGB", s.focused and accentOf(s) or 0x000000)
    call(p[1], "SetAlpha", s.focused and 0.95 or (s.on and 0.55 or 0.35))
    call(e.text, "SetRGB", s.focused and 0x0b0b10 or 0xffffff)
    call(e.bar, "SetAlpha", (s.on and not s.focused) and 1 or 0)
end }
BUTTON_STYLES.gradient = { label = "GRADIENT", order = 6, paint = function(e, s)
    local p = s.parts(function(b, w, h)
        return { under(e, 0, 0, 4, h), fadeImage(e, "vega_btn_fade_right", 0, 0, w, h) }
    end)
    local reach = s.focused and 1 or (s.on and 0.6 or 0.35)
    call(p[1], "SetRGB", accentOf(s)); call(p[1], "SetAlpha", (s.focused or s.on) and 1 or 0.4)
    if p[2] then
        place(p[2], 0, 0, math.max(1, math.floor(e.w * reach)), e.h or LAYOUT.h)
        call(p[2], "SetRGB", accentOf(s))
        call(p[2], "SetAlpha", s.focused and 0.6 or 0.35)
    end
    call(e.text, "SetRGB", (s.focused or s.on) and 0xffffff or 0xd0d2da)
end }
BUTTON_STYLES.ghost = { label = "GHOST", order = 7, paint = function(e, s)
    local p = s.parts(function(b, w, h) return frame(b, w, h, 0xffffff) end)
    for _, edge in ipairs(p) do
        call(edge, "SetRGB", s.focused and accentOf(s) or 0xffffff)
        call(edge, "SetAlpha", s.focused and 1 or (s.on and 0.6 or 0.22))
    end
    call(e.text, "SetRGB", s.focused and accentOf(s) or 0xffffff)
end }
BUTTON_STYLES.neon = { label = "NEON", order = 8, animated = true, paint = function(e, s)
    local p = s.parts(function()
        local list = {}
        for _, d in ipairs({ {-2, 0}, {2, 0}, {0, -2}, {0, 2} }) do list[#list + 1] = textCopy(e, d[1], d[2]) end
        return list
    end)
    local ms = 0
    local clock = get(rawget(_G, "Engine"), "GetMilliseconds")
    if type(clock) == "function" then local ok, v = pcall(clock); ms = ok and tonumber(v) or 0 end
    local pulse = s.focused and (0.55 + 0.45 * math.abs(math.sin(ms / 400))) or 1
    local glowColor = s.focused and 0x00f0ff or 0xff2bd6
    for _, copy in ipairs(p) do call(copy, "SetRGB", glowColor); call(copy, "SetAlpha", (s.focused and 0.6 or 0.4) * pulse) end
    call(e.text, "SetRGB", s.focused and 0xeaffff or (s.on and 0xffe6fa or 0xffd9f6))
end }
BUTTON_STYLES.terminal = { label = "TERMINAL", order = 9, paint = function(e, s)
    local p = s.parts(function(b, w, h)
        local list = { under(e, 0, 0, w, h) }
        for _, edge in ipairs(frame(b, w, h, 0x33ff66)) do list[#list + 1] = edge end
        return list
    end)
    call(p[1], "SetRGB", s.focused and 0x33ff66 or 0x000000)
    call(p[1], "SetAlpha", s.focused and 1 or 0.85)
    for i = 2, #p do call(p[i], "SetAlpha", s.on and 0.9 or 0.3) end
    call(e.text, "SetRGB", s.focused and 0x000000 or 0x33ff66)
end }
BUTTON_STYLES.waw = { label = "WORLD AT WAR", order = 10, paint = function(e, s)
    local BAND = 340
    local p = s.parts(function(b, w, h)
        local bw = math.max(BAND, w + 40)
        local list = {}
        list.band = fadeImage(e, "vega_btn_fade_right", 0, 2, bw, h - 4)
        list.divider = e.groupStart and fadeImage(e, "vega_btn_fade_both", 0, -5, bw, 2, true) or nil
        for _, part in ipairs({ list.band or false, list.divider or false }) do if part then list[#list + 1] = part end end
        return list
    end)
    if p.band then
        call(p.band, "SetRGB", s.focused and 0x3e4e62 or 0x070b11)
        call(p.band, "SetAlpha", s.focused and 0.85 or (s.on and 0.65 or 0.55))
    end
    if p.divider then call(p.divider, "SetRGB", 0xb4c0cc); call(p.divider, "SetAlpha", 0.9) end
    call(e.text, "SetRGB", (s.focused or s.on) and 0xffffff or 0xd3dae2)
end }
BUTTON_STYLES.bo3 = { label = "BLACK OPS III", order = 11, paint = function(e, s)
    local HAZE = { { 10, 0.05 }, { 7, 0.07 }, { 4, 0.1 }, { 2, 0.16 } }
    local p = s.parts(function(b, w, h)
        local y, ph = 4, h - 8
        local list = { haze = {}, rim = {} }
        for _, r in ipairs(HAZE) do list.haze[#list.haze + 1] = under(e, -r[1], y - r[1], w + 2 * r[1], ph + 2 * r[1]) end
        list.plate = under(e, 0, y, w, ph)
        list.hot = fadeImage(e, "vega_btn_fade_both", math.floor(w * 0.08), y + 3, math.floor(w * 0.84), ph - 6)
        for _, r in ipairs({ { 0, y, w, 2 }, { 0, y + ph - 2, w, 2 }, { 0, y, 2, ph }, { w - 2, y, 2, ph } }) do
            list.rim[#list.rim + 1] = under(e, r[1], r[2], r[3], r[4])
        end
        for _, part in ipairs(list.haze) do list[#list + 1] = part end
        list[#list + 1] = list.plate
        if list.hot then list[#list + 1] = list.hot end
        for _, part in ipairs(list.rim) do list[#list + 1] = part end
        return list
    end)
    local f = s.focused
    for i, part in ipairs(p.haze) do call(part, "SetRGB", 0xd8143a); call(part, "SetAlpha", f and HAZE[i][2] or 0) end
    call(p.plate, "SetRGB", f and 0xfe5a2a or (s.on and 0x3a1a10 or 0x000000))
    call(p.plate, "SetAlpha", f and 1 or (s.on and 0.55 or 0.22))
    if p.hot then call(p.hot, "SetRGB", 0xffa040); call(p.hot, "SetAlpha", f and 0.55 or 0) end
    for _, part in ipairs(p.rim) do call(part, "SetRGB", 0xf21119); call(part, "SetAlpha", f and 0.8 or 0) end
    call(e.text, "SetRGB", f and 0xc8141e or (s.on and 0xffb48a or 0xeceef2))
end }
local TINTS = {
    { "DEFAULT" }, { "WHITE", 0xffffff }, { "PURPLE", 0xa47bff }, { "ORANGE", 0xff7a2a }, { "GOLD", 0xf5c328 },
    { "RED", 0xff4a4a }, { "GREEN", 0x5ee07a }, { "BLUE", 0x4aa8ff }, { "CYAN", 0x3cf0ff }, { "PINK", 0xff6ad5 },
}
local function tintIndex(key)
    local v = S.storeGet(key)
    for i, t in ipairs(TINTS) do if t[2] and v == string.format("%06x", t[2]) then return i end end
    return 1
end
S.tintIndex = tintIndex
S.tintLabel = function(i) return TINTS[i][1] end
S.tintValue = function(i) return TINTS[i][2] and string.format("%06x", TINTS[i][2]) or "default" end
S.tintCount = #TINTS
local function tintOf(key) return TINTS[tintIndex(key)][2] end
local BOX_PARTS = { { "backerColor", "palette_accent_secondary", "secondaryaccent900", 0.75, 0.55 },
    { "gradientbase", "palette_accent_primary", "primaryaccent300", 0.5, 0.35 } }
local BOX_SHADE = 0.6
local function shade(rgb, f)
    local r, g, b = math.floor(rgb / 65536) % 256, math.floor(rgb / 256) % 256, rgb % 256
    return math.floor(r * f) * 65536 + math.floor(g * f) * 256 + math.floor(b * f)
end
local function tintBoxes(root, key)
    if root == nil then return end
    local rgb = tintOf(key)
    S.boxTinted = S.boxTinted or {}
    if rgb == nil and not S.boxTinted[key] then return end
    S.boxTinted[key] = rgb ~= nil
    local swatches = rawget(_G, "SWATCHES")
    local seen = 0
    local function walk(e, depth)
        if depth > 14 then return end
        local child = call(e, "getFirstChild")
        while child ~= nil and seen < 4000 do
            seen = seen + 1
            local backer = get(child, "backerColor")
            if backer ~= nil then
                for _, part in ipairs(BOX_PARTS) do
                    local el = get(child, part[1])
                    if el ~= nil then
                        call(el, "SetRGB", rgb and shade(rgb, BOX_SHADE) or tonumber(get(get(swatches, part[2]), part[3])) or 0x1a1a1a, 0)
                        call(el, "SetAlpha", rgb and part[5] or part[4], 0)
                    end
                end
            else
                walk(child, depth + 1)
            end
            child = call(child, "getNextSibling")
        end
    end
    walk(root, 1)
end
local function buttonStyleChoice()
    if S.btnStyleChoice == nil then S.btnStyleChoice = S.storeGet("btnstyle") or "auto" end
    return BUTTON_STYLES[S.btnStyleChoice] and S.btnStyleChoice or "auto"
end
local function presetButtonStyle()
    local presets = rawget(_G, "VegaPresets")
    local ok, definition = pcall(function() return presets and presets.definition() end)
    local style = ok and definition and definition.buttonStyle
    return type(style) == "table" and BUTTON_STYLES[style.kind] and style or nil
end
local function activeButtonStyle()
    local preset, choice = presetButtonStyle(), buttonStyleChoice()
    local id = choice ~= "auto" and choice or (preset and preset.kind) or "brackets"
    return id, (preset and preset.kind == id) and preset.color or nil
end
local function buttonStyleIds()
    local ids = {}
    for id, style in pairs(BUTTON_STYLES) do
        if type(style) == "table" and type(style.paint) == "function" then ids[#ids + 1] = id end
    end
    table.sort(ids, function(a, b)
        local x, y = BUTTON_STYLES[a].order or 100, BUTTON_STYLES[b].order or 100
        if x == y then return a < b end
        return x < y
    end)
    return ids
end
S.buttonStyleIds, S.buttonStyleChoice, S.activeButtonStyle = buttonStyleIds, buttonStyleChoice, activeButtonStyle
local function paintButton(e, focused, on, colorOverride, cheap)
    local id, color
    if cheap and S.styleCache then
        id, color = S.styleCache[1], S.styleCache[2]
    else
        id, color = activeButtonStyle()
        if cheap then S.styleCache = { id, color } end
    end
    color = colorOverride or color
    local h = e.h or LAYOUT.h
    local sig = tostring(id) .. "|" .. tostring(focused) .. "|" .. tostring(on) .. "|" .. tostring(color) .. "|" .. tostring(h) .. "|" .. tostring(e.w)
    if cheap and e.paintSig == sig and not (BUTTON_STYLES[id] and BUTTON_STYLES[id].animated) then return end
    e.paintSig = sig
    if e.styleId ~= id then
        call(e.fill, "SetAlpha", 0); call(e.bar, "SetAlpha", 0); call(e.glow, "SetAlpha", 0)
        for _, edge in ipairs(e.frame) do call(edge, "SetAlpha", 0) end
        for _, list in pairs(e.parts or {}) do for _, part in ipairs(list) do call(part, "SetAlpha", 0); call(part, "close") end end
        e.parts = {}
        e.styleId = id
    end
    e.parts = e.parts or {}
    local ok = pcall(BUTTON_STYLES[id].paint, e, { focused = focused, on = on, color = color, colors = COLORS, h = h,
        parts = function(build)
            if not e.parts[id] then e.parts[id] = build(e.element, e.w, h) or {} end
            return e.parts[id]
        end })
    if not ok and id ~= "vega" then BUTTON_STYLES[id] = nil end
end
S.styledButton, S.paintButton = styledButton, paintButton
local function findTiles(root)
    local tiles, seen = {}, 0
    local function walk(e, depth)
        if depth > 14 then return end
        local child = call(e, "getFirstChild")
        while child ~= nil and seen < 4000 do
            seen = seen + 1
            if get(child, "backerColor") ~= nil then tiles[#tiles + 1] = child else walk(child, depth + 1) end
            child = call(child, "getNextSibling")
        end
    end
    walk(root, 1)
    return tiles
end
local NATIVE_BUTTON_LOOK = { { "TileButtonBorder", 1 }, { "topbackergradient", 0.15 }, { "line", 0.2 }, { "LineGlow", 1 },
    { "startequipped", 1 } }
local function nativeLook(tile, button, on)
    call(tile, "SetAlpha", on and 1 or 0, 0)
    for _, f in ipairs(NATIVE_BUTTON_LOOK) do call(get(button, f[1]), "SetAlpha", on and f[2] or 0, 0) end
end
local PANEL_TEXTS = { { "player", "playername", shadow = { swatch = { "palette_neutrals", "gray100" }, opacity = 0.15 } },
    { "gobblegumpack" }, { "packname" } }
local HEADER_TEXTS = { { "Label", shadow = { rgb = 0xff0000, opacity = 0 } },
    { "playercount", rgb = { "palette_neutrals", "white" } }, { "onlinecountlabel", rgb = { "palette_neutrals", "white" } } }
local function textsOf(source, specs)
    local list = {}
    for _, path in ipairs(specs) do
        local el = source
        for _, k in ipairs(path) do el = get(el, k) end
        if el ~= nil and el ~= source then list[#list + 1] = { el = el, spec = path } end
    end
    return list
end
local function swatch(group, name) return tonumber(get(get(rawget(_G, "SWATCHES"), group), name)) end
local function nativeShadow(t)
    local sh = t.spec.shadow
    call(t.el, "SetShadowDistance", 0, 0)
    call(t.el, "SetShadowRGB", sh and (sh.rgb or swatch(sh.swatch[1], sh.swatch[2])) or 0, 0)
    call(t.el, "SetShadowOpacity", sh and sh.opacity or 0, 0)
end
local function nativeText(t)
    local c = t.spec.rgb or { "palette_accent_secondary", "secondaryaccent100" }
    local rgb = swatch(c[1], c[2])
    if rgb then call(t.el, "SetRGB", rgb, 0) end
    nativeShadow(t)
end
local function textProxy(e)
    return { SetRGB = function(_, rgb) for _, t in ipairs(e.texts()) do call(t.el, "SetRGB", rgb, 0) end end }
end
local function glowProxy(e)
    local function each(f) for _, t in ipairs(e.texts()) do f(t) end end
    each(function(t)
        call(t.el, "SetShadowDistance", 0, 0)
        call(t.el, "SetShadowSize", 0.8, 0)
        call(t.el, "SetShadowSpread", 0.6, 0)
        call(t.el, "SetShadowSmoothSize", 0.5)
    end)
    return {
        SetRGB = function(_, rgb) each(function(t) call(t.el, "SetShadowRGB", rgb, 0) end) end,
        SetAlpha = function(_, a) each(function(t) call(t.el, "SetShadowOpacity", math.min(1, (tonumber(a) or 0) * 1.5), 0) end) end,
        close = function() each(nativeShadow) end,
    }
end
local function dropPanel(tile, e)
    for _, list in pairs(e.parts or {}) do for _, part in ipairs(list) do call(part, "SetAlpha", 0); call(part, "close") end end
    call(e.element, "close")
    for _, t in ipairs(e.texts()) do nativeText(t) end
    if not e.header then nativeLook(tile, e.button, true) end
    S.tilePanels[tile] = nil
    S.panelsMade = math.max(0, (S.panelsMade or 0) - 1)
end
local PANEL_CAP = 64
local function markPanel(layer, e) pcall(function() layer.vegaPanel = e end) end
local function panelOf(el)
    local p = get(el, "vegaPanel")
    return type(p) == "table" and p or nil
end
local function panelAfter(tile) return panelOf(call(tile, "getNextSibling")) end
local function panelInside(parent)
    local child, n = call(parent, "getFirstChild"), 0
    while child ~= nil and n < 64 do
        n = n + 1
        local p = panelOf(child)
        if p then return p end
        child = call(child, "getNextSibling")
    end
end
local function mayCreatePanel()
    S.panelsMade = (S.panelsMade or 0) + 1
    return S.panelsMade <= PANEL_CAP
end
local function newPanel(layer, source, w, h, specs)
    local anchor = newEl("UIText")
    place(anchor, 0, 0, 1, 1)
    call(anchor, "SetAlpha", 0)
    call(anchor, "SetHandleMouse", false)
    call(layer, "addElement", anchor)
    local e = { element = layer, button = source, w = w, h = h, frame = {}, anchor = anchor, name = "", textRect = { 0, 0, w, h } }
    e.texts = function() return textsOf(e.button, specs) end
    e.text = textProxy(e)
    e.glowProxy = function() return glowProxy(e) end
    return e
end
local function findHeaders(root)
    local found, seen = {}, 0
    local function walk(e, depth)
        if depth > 14 then return end
        local child = call(e, "getFirstChild")
        while child ~= nil and seen < 4000 do
            seen = seen + 1
            if get(child, "playercount") ~= nil and get(child, "Label") ~= nil then found[#found + 1] = child
            elseif get(child, "backerColor") == nil then walk(child, depth + 1) end
            child = call(child, "getNextSibling")
        end
    end
    walk(root, 1)
    return found
end
local function panelFocus(id) local st = BUTTON_STYLES[id]; return type(st) == "table" and st.panelFocused == true end
local function styleHeaders(root, key, id)
    for _, header in ipairs(findHeaders(root)) do
        local e = S.tilePanels[header] or panelInside(header)
        if id == "vega" then
            if e then dropPanel(header, e) end
        else
            if not e and mayCreatePanel() then
                local layer = newEl("UIElement")
                place(layer, 0, 0, 200, 40)
                call(layer, "SetAlpha", 0)
                call(layer, "SetHandleMouse", false)
                call(header, "addElement", layer)
                e = newPanel(layer, header, 200, 40, HEADER_TEXTS)
                e.header = true
                markPanel(layer, e)
                S.tilePanels[header] = e
            end
            if e then paintButton(e, panelFocus(id), false, tintOf(key)) end
        end
    end
end
local function panelsThemed() return S.storeGet("panelstyle") ~= "0" end
S.panelsThemed = panelsThemed
local function stylePanels(root, key)
    if root == nil then return end
    S.tilePanels = S.tilePanels or setmetatable({}, { __mode = "k" })
    local id = panelsThemed() and activeButtonStyle() or "vega"
    for _, tile in ipairs(findTiles(root)) do
        local e = S.tilePanels[tile] or panelAfter(tile)
        if e then S.tilePanels[tile] = e end
        if id == "vega" then
            if e then dropPanel(tile, e) end
        else
            if not e and mayCreatePanel() then
                local l, t, r, b
                local okP, parent = pcall(function() return tile:getParent() end)
                for _, el in ipairs({ tile, okP and parent or nil }) do
                    local ok, l2, t2, r2, b2 = pcall(function() return el:getLocalRect() end)
                    if ok and type(l2) == "number" and type(b2) == "number" and r2 - l2 > 4 and b2 - t2 > 4 then
                        l, t, r, b = l2, t2, r2, b2
                        break
                    end
                end
                if l == nil then l, t, r, b = 0, 0, key == "gumrgb" and 688 or 500, key == "gumrgb" and 160 or 50 end
                do
                    local w, h = math.floor(r - l), math.floor(b - t)
                    local layer = newEl("UIElement")
                    place(layer, 0, 0, w, h)
                    call(layer, "SetHandleMouse", false)
                    call(layer, "addElementAfter", tile)
                    e = newPanel(layer, okP and parent or nil, w, h, PANEL_TEXTS)
                    markPanel(layer, e)
                    S.tilePanels[tile] = e
                end
            end
            if e then
                nativeLook(tile, e.button, false)
                paintButton(e, panelFocus(id), false, tintOf(key))
            end
        end
    end
    if key == "namergb" then styleHeaders(root, key, id) end
    S.boxTinted = S.boxTinted or {}
    if id == "vega" then
        tintBoxes(root, key)
    else
        S.boxTinted[key] = true
    end
end
local function isName(v, name) return v == name or (type(H) == "function" and v == H(name)) or tostring(v) == name end
local MODE_NAMES = {zm = "ZOMBIES", mp = "MULTIPLAYER", ob = "ENDGAME", cp = "CAMPAIGN"}
S.modeFor = function(name)
    for _, entry in ipairs({{"ZMMainMenu", "zm"}, {"mpmainmenu", "mp"}, {"obmainmenu", "ob"}, {"obstorymainmenu", "cp"}}) do
        if isName(name, entry[1]) then return entry[2] end
    end
end
S.nativeEndgame = function()
    local check = get(rawget(_G, "GameModesUtils"), "isactivegamemodeob")
    if type(check) ~= "function" then return false end
    local ok, active = pcall(check)
    return ok and active == true
end
S.modeEnabled = function() return not S.nativeEndgame() and (S.mode == "zm" or S.mode == "mp") end
S.setMode = function(mode)
    if S.mode ~= mode then
        S.token = S.token + 1
        if mode ~= nil and mode ~= "zm" and mode ~= "mp" and S.stopVideo then S.stopVideo() end
        S.flyoutBack, S.backSwallow = nil, nil
        S.pos, S.btnSaved, S.bgSaved = nil, nil, nil
        S.pending, S.pendingRebuilds = nil, nil
    end
    S.mode, S.zm = mode, mode == "zm"
end
S.modeLabel = function(mode) return MODE_NAMES[mode] or "VEGA MENU" end
local function norm(s) return (string.upper(tostring(s or "")):gsub("^%s+", ""):gsub("%s+$", "")) end
local function later(ms, f, el)
    local ok, root = el ~= nil, el
    local getRoot = get(rawget(_G, "LUI"), "GetRoot")
    if not ok and type(getRoot) == "function" then ok, root = pcall(getRoot) end
    local timer = ok and root and call(root, "Wait", ms)
    if timer then timer.onComplete = frontSafe(f) else  end
end
local function lobbyDS() return get(get(rawget(_G, "_DataSources"), "frontend"), "LOBBY") end
local function dsValue(node, c) local ok, v = pcall(function() return node:GetValue(c) end); return ok and v or nil end
local function rowLabel(row, c)
    local v = dsValue(get(row, "Label"), c)
    local localize = get(rawget(_G, "Engine"), "Localize")
    if v ~= nil and type(localize) == "function" then
        local ok, s = pcall(localize, v)
        if ok and type(s) == "string" and s ~= "" then v = s end
    end
    return norm(v)
end
local function selectCategory(c, cat)
    local lobby = lobbyDS()
    pcall(function() get(lobby, "playlist_buttons_selected_category_type"):SetValue(c, cat) end)
    pcall(function() DatasourceUtils.forcenotifynotnil(get(lobby, "playlist_buttons_focus_item"), c) end)
    pcall(function() get(lobby, "active_lobby_step"):NotifySubscriptions(c) end)
    pcall(function() Lobby.setbuttoncountplaylistdatasource(c) end)
end
local function entryLabel(e, c)
    if type(e) ~= "table" then return "" end
    local localize = get(rawget(_G, "Engine"), "Localize")
    local v = e.name or e.displayName or e.title or e.playlistName
    for _, key in ipairs({ "categoryDataSource", "playlistDataSource" }) do
        if v == nil and type(e[key]) == "table" then v = dsValue(get(e[key], "name"), c) end
    end
    if v ~= nil and type(localize) == "function" then
        local ok, s = pcall(localize, v)
        if ok and type(s) == "string" and s ~= "" then v = s end
    end
    return v ~= nil and norm(v) or ""
end
local function findModeRow(c, target)
    local lobby = lobbyDS()
    local rows = get(lobby, "playlist_buttons")
    local types = get(rawget(_G, "Lobby"), "zmplaylistcategorytype") or { Featured = 0, additional = 1 }
    local labels, found, partial = {}, nil, nil
    for round = 1, 2 do
        if round == 2 then pcall(function() Lobby.clearplaylistcache() end) end
        labels = {}
        for _, cat in ipairs({ get(types, "Featured") or 0, get(types, "additional") or 1 }) do
            selectCategory(c, cat)
            local okP, playlists = pcall(function() return Lobby.GetPlaylists(c) end)
            local count = (okP and type(playlists) == "table") and #playlists or (tonumber(dsValue(get(rows, "count"), c)) or 0)
            for i = 1, count do
                local t = okP and type(playlists) == "table" and entryLabel(playlists[i], c) or ""
                if t == "" then t = rowLabel(get(rows, i), c) end
                labels[#labels + 1] = (cat == 1 and "+" or "") .. t
                local hit = { row = get(rows, i), index = i, cat = cat }
                if t == target or t:gsub("^[^%w]+", "") == target then found = hit; break end
                if not partial and string.find(t, target, 1, true) then partial = hit end
            end
            if found then break end
        end
        found = found or partial
        if found then break end
    end
    if not found then return nil, labels end
    selectCategory(c, found.cat)
    return found
end
local function pickMode(c, target, quiet)
    local lobby = lobbyDS()
    local cmd, row, labels
    if target == "SAVE" then
        cmd = dsValue(get(get(lobby, "zm_lobby_saves_button"), "command"), c)
    else
        local hit
        hit, labels = findModeRow(c, target)
        if hit then
            row = hit.row
            pcall(function() get(lobby, "playlist_buttons_focus_item"):SetValue(c, row) end)
            local okC, built = pcall(function()
                return Lobby.layout.GetPlaylistButtonPrimaryCommand(hit.index, get(lobby, "IsMatchMaking"), false, get(lobby, "playlist_menu_tab_mode"))()
            end)
            cmd = (okC and built) or dsValue(get(row, "command"), c)
        end
    end
    if cmd == nil then
        if not quiet then  end
        return false
    end
    local ok, err = pcall(function() cmd:Execute(c) end)
    return ok
end
local function weaponButton(menu, c, id)
    local rows = get(get(get(get(get(rawget(_G, "_DataSources"), "mp"), "weapons"), "cac"), "weapons_tab"), "weapon_tab_buttons")
    local function find()
        local count = tonumber(dsValue(get(rows, "count"), c)) or 0
        local seen = {}
        for i = 1, count do
            local row = get(rows, i)
            local rowId = tonumber(dsValue(get(row, "button_id"), c))
            seen[#seen + 1] = tostring(rowId) .. "=" .. rowLabel(row, c)
            if rowId == id then return dsValue(get(row, "command"), c), seen end
        end
        return nil, seen
    end
    local cmd, seen = find()
    if cmd == nil then
        pcall(function() WEAPON.initweapontabbuttonsdatasource(menu, c) end)
        cmd, seen = find()
    end
    if cmd == nil then ; return end
    local ok, err = pcall(function() cmd:Execute(c) end)
end
S.weaponActions = function(menu, controller)
    if menu.vegaMode == "zm" then return LAYOUT.weapons end
    local rows = get(get(get(get(get(rawget(_G, "_DataSources"), "mp"), "weapons"), "cac"), "weapons_tab"), "weapon_tab_buttons")
    local actions = {}
    local count = tonumber(dsValue(get(rows, "count"), controller)) or 0
    for i = 1, count do
        local row = get(rows, i)
        local id = tonumber(dsValue(get(row, "button_id"), controller))
        local title = rowLabel(row, controller)
        local command = dsValue(get(row, "command"), controller)
        if id and title ~= "" and command then actions[#actions + 1] = {title, id} end
    end
    return actions
end
local function matchMenu(menu, c)
    if readDvar("bo7_zm_menu_layout") == "off" then return end
    S.styled = S.styled or setmetatable({}, { __mode = "k" })
    if S.styled[menu] then return end
    S.styled[menu] = true
    local pending = S.pending
    S.pending = nil
    call(menu, "SetAlpha", 0)
    if pending then
        local tries = 0
        local function attempt()
            tries = tries + 1
            local last = tries >= 15
            local ok, picked = pcall(pickMode, c, pending, not last)
            if not ok then  end
            if ok and picked then return end
            if not last then later(200, attempt, menu); return end
            call(menu, "SetAlpha", 1)
        end
        later(150, attempt, menu)
    end
end
local function hookLeaveMenu()
    local nav = rawget(_G, "MenuNavigator")
    local original = get(nav, "leaveMenu")
    if type(original) ~= "function" then return false end
    if S.leaveHooked == original then return true end
    local wrapper = function(c, ...)
        if S.nativeEndgame() then return original(c, ...) end
        if S.enabled and (S.flyoutBack or S.backSwallow) then
            local okTop, top = pcall(function()
                local stack = Engine.GetLuiRoot().flowManager.menuInfoStack
                return stack[#stack] and stack[#stack].name
            end)
            if okTop and top ~= nil and isName(top, "ZMMainMenu") then
                if S.flyoutBack then S.flyoutBack() end
                S.backSwallow = false
                return
            end
        end
        local okStack, below = pcall(function()
            local stack = Engine.GetLuiRoot().flowManager.menuInfoStack
            return stack[#stack - 1] and stack[#stack - 1].name
        end)
        if S.enabled and okStack and below ~= nil and isName(below, "ZMMatchSelection") and readDvar("bo7_zm_menu_layout") ~= "off" then
            local ok, err = false, "xhash unavailable"
            if type(H) == "function" then ok, err = pcall(function() MenuNavigator.QueueAliasXHash(H("ZMMainMenu"), c) end) end
            if not ok then ok, err = pcall(function() MenuNavigator.QueueAliasXHash("ZMMainMenu", c) end) end
            if ok then return end
        end
        return original(c, ...)
    end
    local okSet = pcall(function()
        if nav.leaveMenu ~= nil or type(H) ~= "function" then nav.leaveMenu = wrapper else nav[H("leaveMenu")] = wrapper end
    end)
    S.leaveHooked = okSet and wrapper or original
    return true
end
local function tabName(tabs, i)
    local data = get(tabs, "_tabs")
    local t = data and data[i]
    local raw = t and (get(t, "title") or get(t, "name") or get(t, "label"))
    local localize = get(rawget(_G, "Engine"), "Localize")
    if raw ~= nil and type(localize) == "function" then
        local ok, s = pcall(localize, raw)
        if ok and type(s) == "string" and s ~= "" then return s end
    end
    return raw ~= nil and tostring(raw) or ("TAB " .. i)
end
local function restyle(menu, controller)
    menu.vegaMode = S.mode or "zm"
    if readDvar("bo7_zm_menu_layout") == "off" then return end
    local mainTabs = get(menu, "MainMenuTabs")
    local tabs = get(mainTabs, "Tabs")
    if tabs == nil then ; return end
    local column = newEl("UIElement")
    column.id = "BO7ZMMenuColumn"
    place(column, 0, 0, 1920, 1080)
    call(menu, "addElement", column)
    local groups = {}
    for _, n in ipairs(BUTTON_SEGMENTS) do
        groups[n] = newEl("UIElement")
        place(groups[n], 0, 0, 1920, 1080)
        call(column, "addElement", groups[n])
    end
    S.pos = nil
    S.editing = false
    local P = pos()
    local tagEl, creditEl, colBox = nil, nil, {}
    local buttons = {}
    local focused = nil
    local page = nil
    local gums = nil
    local partyEl = nil
    local xpEl = nil
    local voiceEl, settingsEl = nil, nil
    local logoEl = nil
    local backEl = nil
    local titleImg = nil
    local challengesEl = nil
    local function current() return tonumber(call(tabs, "GetCurrentTabIndex")) or 0 end
    local all = {}
    local hideOnTabs, columnOff = {}, false
    local operatorsTab = nil
    local careerTab = nil
    local closeFlyouts = function() end
    local weaponsTab = nil
    S.btnSaved = storeGet("zmbtn")
    local btnOrder = parseOrder(S.btnSaved)
    local movable, addFly, flyX, addY, flyW = {}, nil, 0, 0, 0
    local inviteBox, inviteParts, inviteW, nativeInvite = nil, {}, 240, nil
    local function paint(cheap)
        local cur = current()
        local off = hideOnTabs[cur] == true
        if off ~= columnOff then
            columnOff = off
            if off then closeFlyouts(); focused = nil end
            for _, b in ipairs(buttons) do
                call(b.element, "SetAlpha", off and 0 or 1)
                call(b.element, "SetHandleMouse", not off)
                call(b.element, "SetFocusable", not off)
            end
        end
        if S.bgImage ~= nil and S.bgImage == S.mainBgImage then
            local hasVideo = S.video ~= nil and (S.bgShown == "rex_boss_rush" or S.bgShown == "remember_us_menu_music")
            local bgOn = cur ~= operatorsTab and (hasVideo or (rawget(_G, "BO7MenuFlipbooks") or {})[S.bgShown] ~= nil)
            call(S.bgImage, "SetAlpha", (S.videoCover == S.bgImage or (bgOn and not S.video)) and 1 or 0)
            if S.videoView then call(S.videoView, "SetAlpha", bgOn and 1 or 0) end
        end
        for _, b in ipairs(all) do paintButton(b, focused == b, b.tab == cur, nil, cheap) end
        if gums then call(gums, "SetAlpha", (cur == 0 and P.gums.on) and 1 or 0) end
        local show = cur == 0 and P.invite.on
        call(inviteBox, "SetAlpha", show and 1 or 0)
        for _, e in ipairs(inviteParts) do
            call(e.element, "SetHandleMouse", show and not S.editing)
            call(e.element, "SetFocusable", show and not S.editing)
            paintButton(e, focused == e, false, nil, cheap)
        end
    end
    local touched = {}
    local function placeOne(name, el, b, ox, oy, force)
        local p = P[name]
        if el == nil or b == nil then return end
        local push = partyPush(name, b[1] + p.dx + ox, b[2] + p.dy + oy, b[3] * p.s)
        if p.dx == 0 and p.dy == 0 and p.on and p.s == 1 and p.sy == 1 and push == 0 and not force and not touched[name] then return end
        touched[name] = true
        placeScaled(el, b[1] + p.dx + ox, b[2] + p.dy + oy + push, b[3], b[4], p.s, p.sy)
        call(el, "SetAlpha", p.on and 1 or 0)
        call(el, "SetHandleMouse", p.on)
    end
    local function placeNative()
        placeOne("party", partyEl, LAYOUT.party, 0, 0)
        placeOne("doublexp", xpEl, LAYOUT.doublexp, 0, 0)
        placeOne("voice", voiceEl, LAYOUT.voice, 0, 0)
        placeOne("settings", settingsEl, LAYOUT.settings, 0, 0)
        placeOne("logo", logoEl, LAYOUT.logo, 0, 0)
        placeOne("back", backEl, LAYOUT.back, 0, 0)
        shiftPartyRows(partyEl, gumUnderParty())
        if titleImg == nil then
            local m = menu.vegaMode == "zm" and LAYOUT.titleImageMaterial and material(LAYOUT.titleImageMaterial)
            titleImg = false
            if m then
                titleImg = newEl("UIImage")
                call(titleImg, "setImage", m, 0)
                call(titleImg, "SetHandleMouse", false)
                call(titleImg, "addElementBefore", groups.modes)
            elseif menu.vegaMode ~= "zm" then
                titleImg = label(column, S.modeLabel(menu.vegaMode), 90, 96, 345, 100, 30, COLORS.textOn)
            else
            end
        end
        if titleImg then
            local t, b = P.titleimage, LAYOUT.titleimage
            placeScaled(titleImg, b[1] + t.dx, b[2] + t.dy + partyPush("titleimage", b[1] + t.dx, b[2] + t.dy, b[3] * t.s), b[3], b[4], t.s, t.sy)
            call(titleImg, "SetAlpha", (t.on and not columnOff) and 1 or 0)
        end
        if nativeInvite then
            local row = call(nativeInvite, "getParent")
            hideNative(nativeInvite)
            for _, f in ipairs({ "partycodebutton", "partysettingsbutton" }) do
                local nb = get(row, f)
                if nb then hideNative(nb) end
            end
        end
        local ix, iy = LAYOUT.invite[1] + P.invite.dx, LAYOUT.invite[2] + P.invite.dy
        placeScaled(inviteBox, ix, iy + partyPush("invite", ix, iy, inviteW * P.invite.s), inviteW, LAYOUT.h, P.invite.s, P.invite.sy)
    end
    local function applyLayout()
        for _, n in ipairs(BUTTON_SEGMENTS) do
            local p, b = P[n], colBox[n]
            local s, sy, bx, by = p.s, p.sy, b and b[1] or LAYOUT.x, b and b[2] or LAYOUT.top
            local dx, dy = p.dx, p.dy
            if n == "extras" and b then
                dx = math.max(-bx, math.min(1920 - bx - b[3] * s, dx))
                dy = math.max(-by, math.min(960 - by - b[4] * sy, dy))
            end
            place(groups[n], dx + (1 - s) * (bx - 960), dy + (1 - sy) * (by - 540), 1920, 1080)
            call(groups[n], "SetScale", scaleArg(s, sy), 0)
        end
        call(tagEl, "setText", glyphs(COLORS.seq, S.fx))
        call(tagEl, "SetAlpha", 0.7)
        if creditEl then
            local presets = rawget(_G, "VegaPresets")
            local ok, definition = pcall(function() return presets and presets.definition() end)
            local credit = ok and type(definition) == "table" and type(definition.credit) == "string" and definition.credit or ""
            call(creditEl, "setText", credit)
            call(creditEl, "SetAlpha", credit ~= "" and 0.7 or 0)
        end
        if gums then
            local g = LAYOUT.gums
            if gumUnderParty() > 0 then
                local ratio = P.gums.sy / P.gums.s
                P.gums.s = (LAYOUT.party[3] * P.party.s / 688) / (1 + g.scale)
                P.gums.sy = P.gums.s * ratio
            end
            local gs, gsy = (1 + g.scale) * P.gums.s, (1 + g.scale) * P.gums.sy
            local gpush = partyPush("gums", g.x + P.gums.dx, g.y + P.gums.dy, 688 * gs)
            local cx, cy = g.x + P.gums.dx + 688 * gs / 2, g.y + P.gums.dy + gpush + 160 * gsy / 2
            place(gums, cx - 344, cy - 80, 688, 160)
            call(gums, "SetScale", scaleArg(gs, gsy), 0)
        end
        placeChallenges(challengesEl)
        placeNative()
    end
    local function openTab(index)
        local focusType = get(rawget(_G, "FocusType"), "Gamepad")
        local ok, err = pcall(function() tabs:FocusTab(controller, index, focusType) end)
        if not ok then  end
    end
    local function uiRoot()
        local getRoot = get(rawget(_G, "LUI"), "GetRoot")
        local ok, root = false, nil
        if type(getRoot) == "function" then ok, root = pcall(getRoot) end
        return ok and root or menu
    end
    local reported = false
    local function findMatchButton()
        local fam = findById(uiRoot(), "FindAMatchButton")
        if fam == nil and not reported then
            reported = true
            local okPage, pageMenu = pcall(function() return tabs:GetCurrentTabMenu() end)
            local okId, pageId = pcall(function() return pageMenu and pageMenu.id end)
        end
        return fam
    end
    local function selectMatch()
        local fam = findMatchButton()
        if fam == nil then ; return end
        local ok, err = pcall(function() fam:processEvent({ name = "button_action", controller = controller }) end)
        if not ok then  end
    end
    local function openAugments()
        local cmd = get(get(rawget(_G, "ZMAUGMENT"), "Commands"), "enteraugmentlandingmenu")
        if cmd == nil then ; return end
        local ok, err = pcall(function() cmd:Execute(controller) end)
        if not ok then  end
    end
    local function openCustomPerks()
        local toggles = rawget(_G, "BO7PerkToggles")
        if toggles == nil or type(toggles.open) ~= "function" then ; return end
        local ok, err = pcall(toggles.open, menu, controller)
        if not ok then  end
    end
    local function openEnhancements()
        local enhancements = rawget(_G, "VegaEnhancements")
        if enhancements and type(enhancements.open) == "function" then
            pcall(enhancements.open, menu, controller)
        end
    end
    local function openMods()
        local mods = rawget(_G, "VegaModsMenu")
        if mods == nil or type(mods.open) ~= "function" then return end
        pcall(mods.open, menu, controller)
    end
    local function press(index)
        focused = nil
        if type(index) == "function" then index() elseif index == 0 then
            if current() ~= 0 then
                openTab(0)
                local timer = call(column, "Wait", 350)
                if timer then timer.onComplete = frontSafe(selectMatch) end
            else
                selectMatch()
            end
        else
            openTab(index)
        end
        paint()
    end
    local function watchFor(target)
        local tries = 0
        local watch
        local function step()
            if not S.enabled then return end
            if S.pending ~= target then ; return end
            tries = tries + 1
            local m = findById(uiRoot(), "ZMMatchSelection")
            if tries == 1 or tries % 10 == 0 or m then  end
            if m then
                local ok, err = pcall(matchMenu, m, controller)
                if not ok then  end
            elseif tries < 30 then
                later(150, watch)
            else
                S.pending = nil
            end
        end
        watch = function()
            local ok, err = pcall(step)
            if not ok then  end
        end
        local scheduled = pcall(later, 150, watch)
    end
    local function launchMode(target)
        S.pending, S.pendingRebuilds = target, 0
        press(0)
        watchFor(target)
    end
    S.launchMode=launchMode
    local function linkNav()
        if #buttons == 0 then return end
        local first = buttons[1].element
        for _, owner in ipairs({ challengesEl, partyEl }) do
            if owner then pcall(function()
                local nav = owner.navigation or {}
                if owner == challengesEl then nav.down = first else nav.left = first end
                owner.navigation = nav
            end) end
        end
        for i, entry in ipairs(buttons) do
            pcall(function()
                local nav = entry.element.navigation or {}
                nav.up = buttons[i - 1] and buttons[i - 1].element or challengesEl
                nav.down = buttons[i + 1] and buttons[i + 1].element or nil
                nav.right = partyEl
                entry.element.navigation = nav
            end)
        end
    end
    local function hookPage()
        if #buttons == 0 then return end
        if menu.vegaMode ~= "zm" then
            page = menu
            local matchButton = findMatchButton()
            if menu.vegaMode == "mp" and matchButton then
                hideNative(matchButton)
                if not matchButton.vegaPlayRedirect then
                    matchButton.vegaPlayRedirect = true
                    call(matchButton, "addEventHandler", "gain_focus", function(_, event)
                        if buttons[1] then focusOn(buttons[1].element, matchButton, (event and event.controller) or controller) end
                    end)
                end
            end
            local backer = get(matchButton, "primaryButton")
            if backer then
                S.clearBlur = S.clearBlur or {}
                local blur = get(backer, "blur")
                if blur then S.clearBlur[blur] = true; call(blur, "SetAlpha", 0) end
                call(get(backer, "blurdarkener"), "SetAlpha", 0)
            end
            challengesEl = findById(uiRoot(), "ChallengePlaylistContainer")
            partyEl = findById(uiRoot(), "LobbyPlayerList") or findById(uiRoot(), "LobbyMemberGrid")
            xpEl = findById(uiRoot(), "LobbyTokensButton")
            placeChallenges(challengesEl)
            linkNav()
            return
        end
        if alive(page) then return end
        local fam = findMatchButton()
        if fam == nil or fam == page then return end
        page = fam
        local challenges = findById(uiRoot(), "ChallengePlaylistContainer")
        challengesEl = challenges
        local party = findById(uiRoot(), "LobbyPlayerList")
        partyEl = party
        xpEl = findById(uiRoot(), "LobbyTokensButton")
        touched.doublexp = nil
        placeChallenges(challenges)
        if fam then
            hideNative(fam)
            call(fam, "addEventHandler", "gain_focus", function(element, event)
                focusOn(buttons[1].element, fam, (event and event.controller) or controller)
            end)
            local okF, isFocused = pcall(function() return fam:isInFocus() end)
            if okF and isFocused then focusOn(buttons[1].element, fam, controller) end
        end
        linkNav()
    end
    local editor, groupBoxes = nil, {}
    local dragLayer = nil
    local buildButtons
    local function defaultBox(name)
        local c, g = LAYOUT.challenges, LAYOUT.gums
        local cb = colBox[name]
        if groups[name] then
            if not cb then return -2000, -2000, 1, 1 end
            return cb[1], cb[2], cb[3], cb[4]
        end
        if name == "challenges" then return c.x - 4, c.y - 4, 424 * (1 + c.scale) + 18, 360 * (1 + c.scale) + 128 end
        if name == "voice" then local v = LAYOUT.voiceBox; return v[1], v[2], v[3], v[4] end
        if name == "gums" then return g.x, g.y, 688 * (1 + g.scale), 160 * (1 + g.scale) end
        local pb = LAYOUT.party
        if name == "party" then return pb[1], pb[2], pb[3], pb[4] end
        local xb = LAYOUT[name]
        if name == "back" then
            local px, py = math.max(0, (150 - xb[3]) / 2), math.max(0, (96 - xb[4]) / 2)
            return xb[1] - px, xb[2] - py, xb[3] + 2 * px, xb[4] + 2 * py
        end
        if name == "doublexp" or name == "settings" or name == "logo" or name == "titleimage" then return xb[1], xb[2], xb[3], xb[4] end
        if name == "invite" then return LAYOUT.invite[1], LAYOUT.invite[2], inviteW, LAYOUT.h end
        return 0, 0, 100, 40
    end
    local function units(ev)
        local root = (ev and ev.root) or uiRoot()
        local ok, x, y = pcall(function() return root:PixelsToUnits(ev.x, ev.y) end)
        if ok and type(x) == "number" then return x, y end
        return tonumber(ev and ev.x) or 0, tonumber(ev and ev.y) or 0
    end
    local function save()
        local s = posString(P)
        S.writeFailed = not storeSet(POS_KEY, s)
        S.posSaved = s
    end
    local toggleEdit
    local function toScreen(n, u, v)
        local b, p = colBox[n], P[n]
        local bx, by = b and b[1] or LAYOUT.x, b and b[2] or LAYOUT.top
        return bx + p.dx + p.s * (u - bx), by + p.dy + p.sy * (v - by), p.s, p.sy
    end
    local function additionalRect()
        local b = colBox.additional
        if not b then return -1e6, -1e6, 0, 0 end
        local x, y, s, sy = toScreen("additional", b[1], b[2])
        return x, y, b[3] * s, b[4] * sy
    end
    local function dropButton(e, cx, cy)
        local ax, ay, aw, ah = additionalRect()
        local inFly = cx >= ax - 8 and cx <= ax + aw + 8 and cy >= ay - 8 and cy <= ay + ah + LAYOUT.step
        local list = inFly and 2 or 1
        local src, dst = btnOrder[e.list], btnOrder[list]
        table.remove(src, e.slot)
        local group, y0 = list == 2 and "additional" or "modes", list == 2 and addY or LAYOUT.top
        local _, top, _, sy = toScreen(group, 0, y0)
        table.insert(dst, math.max(1, math.min(#dst + 1, math.floor((cy - top) / (LAYOUT.step * sy)) + 1)), e.pool)
        local s = orderString(btnOrder)
        if s == S.btnSaved then return end
        S.btnSaved = s
        storeSet("zmbtn", s)
        toggleEdit()
        buildButtons()
        applyLayout(); paint()
        toggleEdit()
    end
    local layoutQueued = false
    local function queueLayout()
        if layoutQueued then return end
        layoutQueued = true
        local timer = call(column, "Wait", 33)
        if timer then timer.onComplete = frontSafe(function() layoutQueued = false; applyLayout() end)
        else layoutQueued = false; applyLayout() end
    end
    local function editButtons()
        if dragLayer then call(dragLayer, "SetAlpha", 0); call(dragLayer, "closeTree"); call(dragLayer, "RemoveFromParent") end
        dragLayer = newEl("UIElement")
        place(dragLayer, 0, 0, 1920, 1080)
        call(editor, "addElement", dragLayer)
        for _, fly in ipairs(S.flyouts or {}) do
            for _, e in ipairs(fly.buttons) do call(e.element, "SetAlpha", 1) end
        end
        local ax, ay, aw, ah = additionalRect()
        local _, _, _, as = toScreen("additional", 0, 0)
        box(dragLayer, ax, ay + 24 * as, aw, math.max(1, ah - 24 * as), COLORS.glow, 0.18)
        if #btnOrder[2] == 0 then label(dragLayer, "DROP HERE", ax + 6, ay + 36 * as, aw - 12, 20, 16, COLORS.textOn) end
        for _, e in ipairs(movable) do
            local gx, gy, s, sy = toScreen(e.list == 2 and "additional" or "modes", e.x, e.y)
            local gw, gh = e.w * s, LAYOUT.h * sy
            local g = newEl("UIButton")
            call(g, "SetFocusable", true)
            call(g, "SetHandleMouse", true)
            place(g, gx, gy, gw, gh)
            frame(g, gw, gh, COLORS.bar)
            local down, lx, ly, ox, oy = false, 0, 0, 0, 0
            local function onDown(_, ev)
                if ev and ev.inside == false then return end
                down, ox, oy, lx, ly = true, 0, 0, units(ev)
                return true
            end
            local function onDrag(_, ev)
                if not down then return end
                local x, y = units(ev)
                ox, oy, lx, ly = ox + x - lx, oy + y - ly, x, y
                place(g, gx + ox, gy + oy, gw, gh)
            end
            local function onUp()
                if not down then return end
                down = false
                dropButton(e, gx + ox + gw / 2, gy + oy + gh / 2)
            end
            for _, n in ipairs({ "leftmousedown", "mousedownleft" }) do call(g, "registerEventHandler", n, onDown) end
            for _, n in ipairs({ "mousedrag", "MouseDrag" }) do call(g, "registerEventHandler", n, onDrag) end
            for _, n in ipairs({ "leftmouseup", "mouseupleft", "mouse_capture_lost" }) do call(g, "registerEventHandler", n, onUp) end
            call(dragLayer, "addElement", g)
        end
    end
    S.relayoutDrag = function() if dragLayer and editor then editButtons() end end
    toggleEdit = function()
        if editor then
            call(editor, "SetAlpha", 0)
            call(editor, "closeTree")
            call(editor, "RemoveFromParent")
            for _, o in ipairs(groupBoxes) do call(o, "SetAlpha", 0); call(o, "close") end
            call(dragLayer, "SetAlpha", 0)
            call(dragLayer, "closeTree")
            call(dragLayer, "RemoveFromParent")
            editor, groupBoxes, dragLayer, S.editing = nil, {}, nil, false
            closeFlyouts()
            for _, b in ipairs(buttons) do
                call(b.element, "SetHandleMouse", not columnOff)
                call(b.element, "SetFocusable", not columnOff)
            end
            return
        end
        closeFlyouts()
        S.editing = true
        for _, b in ipairs(buttons) do
            call(b.element, "SetHandleMouse", false)
            call(b.element, "SetFocusable", false)
        end
        if current() ~= 0 then openTab(0) end
        editor = newEl("UIElement")
        place(editor, 0, 0, 1920, 1080)
        call(column, "addElement", editor)
        box(editor, 0, 0, 1920, 1080, 0x000000, 0.3)
        if S.snap then
            local G = LAYOUT.grid
            for i = 0, math.floor(1920 / G) do box(editor, i * G, 0, 1, 1080, COLORS.frameFocus, i % 4 == 0 and 0.22 or 0.08) end
            for i = 0, math.floor(1080 / G) do box(editor, 0, i * G, 1920, 1, COLORS.frameFocus, i % 4 == 0 and 0.22 or 0.08) end
        end
        for _, name in ipairs(SECTIONS) do
            local p = P[name]
            local bx, by, bw, bh = defaultBox(name)
            local o = newEl("UIButton")
            call(o, "SetFocusable", true)
            local inGroup = groups[name] ~= nil
            local function put()
                if inGroup then place(o, bx, by, bw, bh) else placeScaled(o, bx + p.dx, by + p.dy, bw, bh, p.s, p.sy) end
            end
            put()
            box(o, 0, 0, bw, bh, COLORS.glow, 0.25)
            frame(o, bw, bh, COLORS.frameFocus)
            label(o, string.upper(name), 6, 4, bw - 12, 20, 16, COLORS.textOn)
            call(o, "SetHandleMouse", true)
            local down, lx, ly, rx, ry = false, 0, 0, 0, 0
            local function onDown(_, ev)
                if ev and ev.inside == false then return end
                down, rx, ry, lx, ly = true, p.dx, p.dy, units(ev)
                return true
            end
            local function onDrag(_, ev)
                if not down then return end
                local x, y = units(ev)
                rx = math.max(40 - bx - bw, math.min(1880 - bx, rx + x - lx))
                ry = math.max(40 - by - bh, math.min(1040 - by, ry + y - ly))
                lx, ly = x, y
                local G = LAYOUT.grid
                p.dx = S.snap and math.floor((bx + rx) / G + 0.5) * G - bx or rx
                p.dy = S.snap and math.floor((by + ry) / G + 0.5) * G - by or ry
                put()
                queueLayout()
                if (name == "modes" or name == "additional") and dragLayer then call(dragLayer, "SetAlpha", 0) end
            end
            local function onUp()
                if not down then return end
                down = false; save(); applyLayout()
                if name == "modes" or name == "additional" then S.relayoutDrag() end
            end
            for _, n in ipairs({ "leftmousedown", "mousedownleft" }) do call(o, "registerEventHandler", n, onDown) end
            for _, n in ipairs({ "mousedrag", "MouseDrag" }) do call(o, "registerEventHandler", n, onDrag) end
            for _, n in ipairs({ "leftmouseup", "mouseupleft", "mouse_capture_lost" }) do call(o, "registerEventHandler", n, onUp) end
            if not inGroup then
                local t = styledButton(o, p.on and "ON" or "OFF", bw - 66, 0, nil, true)
                call(t.element, "registerEventHandler", "button_action", function()
                    p.on = not p.on
                    call(t.text, "setText", p.on and "ON" or "OFF")
                    applyLayout(); paint(); save()
                    return true
                end)
            end
            local function snapScale(v) return math.max(0.4, math.min(2, math.floor(v * 20 + 0.5) / 20)) end
            local hs = 22
            local function sizeHandle(kind, hx, hy, hw, hh)
                local handle = newEl("UIButton")
                place(handle, hx, hy, hw, hh)
                call(handle, "SetFocusable", true)
                call(handle, "SetHandleMouse", true)
                box(handle, 0, 0, hw, hh, COLORS.frameFocus, 0.9)
                if kind == "both" then
                    box(handle, 5, hh - 8, hw - 8, 3, COLORS.fill, 1)
                    box(handle, hw - 8, 5, 3, hh - 8, COLORS.fill, 1)
                elseif kind == "x" then
                    box(handle, 4, hh / 2 - 1, hw - 8, 3, COLORS.fill, 1)
                else
                    box(handle, hw / 2 - 1, 4, 3, hh - 8, COLORS.fill, 1)
                end
                local sizing, mx, my, s0, sy0 = false, 0, 0, 1, 1
                local function sizeDown(_, ev)
                    if ev and ev.inside == false then return end
                    sizing, s0, sy0 = true, p.s, p.sy
                    mx, my = units(ev)
                    return true
                end
                local function sizeDrag(_, ev)
                    if not sizing then return end
                    local x, y = units(ev)
                    local gx, gy = (x - mx) / bw, (y - my) / bh
                    if kind == "both" then
                        local grow = (gx + gy) / 2
                        p.s, p.sy = snapScale(s0 + grow), snapScale(sy0 + grow)
                    elseif kind == "x" then
                        p.s = snapScale(s0 + gx)
                    else
                        p.sy = snapScale(sy0 + gy)
                    end
                    put()
                    queueLayout()
                    if (name == "modes" or name == "additional") and dragLayer then call(dragLayer, "SetAlpha", 0) end
                end
                local function sizeUp()
                    if not sizing then return end
                    sizing = false; save(); applyLayout()
                    if name == "modes" or name == "additional" then S.relayoutDrag() end
                end
                for _, n in ipairs({ "leftmousedown", "mousedownleft" }) do call(handle, "registerEventHandler", n, sizeDown) end
                for _, n in ipairs({ "mousedrag", "MouseDrag" }) do call(handle, "registerEventHandler", n, sizeDrag) end
                for _, n in ipairs({ "leftmouseup", "mouseupleft", "mouse_capture_lost" }) do call(handle, "registerEventHandler", n, sizeUp) end
                call(o, "addElement", handle)
            end
            sizeHandle("both", bw - hs, bh - hs, hs, hs)
            sizeHandle("x", bw - 14, math.floor(bh / 2) - 14, 14, 28)
            sizeHandle("y", math.floor(bw / 2) - 14, bh - 14, 28, 14)
            if inGroup then call(groups[name], "addElement", o); groupBoxes[#groupBoxes + 1] = o else call(editor, "addElement", o) end
        end
        editButtons()
        local function ctl(text, x, y) return styledButton(editor, text, x, y, nil, true) end
        local rowX = 440
        local function nextCtl(text) local b = ctl(text, rowX, 42); rowX = rowX + b.w + 6; return b end
        label(editor, "DRAG A BOX TO MOVE IT  -  CORNER / RIGHT / BOTTOM TABS TO RESIZE  -  ON/OFF SHOWS OR HIDES IT", 440, 4, 1040, 18, 14, COLORS.textOn)
        label(editor, "DRAG A MODE BUTTON INTO OR OUT OF ADDITIONAL", 440, 20, 1040, 18, 14, COLORS.textOn)
        local alignNow = S.storeGet("zmalign") or "left"
        local align = nextCtl("ALIGN: " .. string.upper(alignNow))
        call(align.element, "registerEventHandler", "button_action", function()
            local nextAlign = ({ left = "center", center = "right", right = "left" })[alignNow] or "left"
            storeSet("zmalign", nextAlign)
            toggleEdit()
            buildButtons(); applyLayout(); paint()
            toggleEdit()
            return true
        end)
        local done = nextCtl("DONE")
        call(done.element, "registerEventHandler", "button_action", function() toggleEdit(); return true end)
        local grid = nextCtl(S.snap and "GRID ON" or "GRID OFF")
        call(grid.element, "registerEventHandler", "button_action", function()
            S.snap = not S.snap
            toggleEdit(); toggleEdit()
            return true
        end)
        local reset = nextCtl("RESET")
        call(reset.element, "registerEventHandler", "button_action", function()
            local d = parsePos(nil)
            for _, n in ipairs(SECTIONS) do P[n].dx, P[n].dy, P[n].on, P[n].s, P[n].sy = d[n].dx, d[n].dy, d[n].on, d[n].s, d[n].sy end
            btnOrder = parseOrder(nil)
            S.btnSaved = orderString(btnOrder)
            storeSet("zmbtn", S.btnSaved)
            save()
            toggleEdit()
            buildButtons(); applyLayout(); paint()
            toggleEdit()
            return true
        end)
        local presets=rawget(_G,"VegaPresets")
        local preset=nextCtl("PRESETS: "..string.upper(presets and presets.label()or "Custom"))
        call(preset.element,"registerEventHandler","button_action",function()
            local presets=rawget(_G,"VegaPresets")
            if presets then presets.cycle()end
            S.btnStyleChoice = "auto"
            storeSet("btnstyle", "auto")
            applyLayout(); paint()
            stylePanels(partyEl, "namergb"); stylePanels(gums, "gumrgb")
            toggleEdit();toggleEdit()
            return true
        end)
        local function leavePreset(keepBackground)
            local presets = rawget(_G, "VegaPresets")
            if not presets or presets.current() == "custom" then return false end
            local showing = S.currentBackground()
            presets.select("custom")
            if keepBackground and showing and showing ~= S.currentBackground() then
                storeSet("zmbg", showing); S.bgSaved = showing; S.setBackground(showing)
            end
            call(preset.text, "setText", "PRESETS: " .. string.upper(presets.label()))
            return true
        end
        local bgLongest = "BACKGROUND: " .. S.backgroundLabel(S.currentBackground())
        for _, n in ipairs(S.backgroundNames()) do
            local text = "BACKGROUND: " .. S.backgroundLabel(n)
            if #text > #bgLongest then bgLongest = text end
        end
        local bg = ctl(bgLongest, 491, 72)
        call(bg.text, "setText", "BACKGROUND: " .. S.backgroundLabel(S.currentBackground()))
        local function cycleBackground(direction)
            local names, cur = S.backgroundNames(), S.currentBackground()
            local index = 1
            for i, n in ipairs(names) do if n == cur then index = i; break end end
            local nextName = names[(index - 1 + direction) % #names + 1]
            leavePreset()
            storeSet("zmbg", nextName)
            S.bgSaved = nextName
            S.setBackground(nextName)
            call(bg.text, "setText", "BACKGROUND: " .. S.backgroundLabel(nextName))
            return true
        end
        local left = ctl("<", 440, 72)
        local right = ctl(">", 497 + bg.w, 72)
        call(bg.element, "registerEventHandler", "button_action", function() return cycleBackground(1) end)
        call(left.element, "registerEventHandler", "button_action", function() return cycleBackground(-1) end)
        call(right.element, "registerEventHandler", "button_action", function() return cycleBackground(1) end)
        pcall(function()
            left.element.navigation = {right = bg.element}
            bg.element.navigation = {left = left.element, right = right.element}
            right.element.navigation = {left = bg.element}
        end)
        local styles = rawget(_G, "VegaButtonStyles") or {}
        local function styleText()
            local choice, shown = S.buttonStyleChoice(), S.activeButtonStyle()
            local name = (styles[shown] and styles[shown].label or shown):upper()
            return "BUTTONS: " .. (choice == "auto" and "AUTO (" .. name .. ")" or name)
        end
        local longest = ""
        for _, id in ipairs(S.buttonStyleIds()) do
            local text = "BUTTONS: AUTO (" .. tostring(styles[id].label or id):upper() .. ")"
            if #text > #longest then longest = text end
        end
        local styleButton = ctl(longest, 491, 102)
        call(styleButton.text, "setText", styleText())
        local function cycleStyle(direction)
            local options = S.buttonStyleIds()
            table.insert(options, 1, "auto")
            local index = 1
            for i, id in ipairs(options) do if id == S.buttonStyleChoice() then index = i; break end end
            S.btnStyleChoice = options[(index - 1 + direction) % #options + 1]
            storeSet("btnstyle", S.btnStyleChoice)
            if leavePreset(true) then applyLayout() end
            paint()
            stylePanels(partyEl, "namergb"); stylePanels(gums, "gumrgb")
            call(styleButton.text, "setText", styleText())
            return true
        end
        local styleLeft = ctl("<", 440, 102)
        local styleRight = ctl(">", 497 + styleButton.w, 102)
        call(styleButton.element, "registerEventHandler", "button_action", function() return cycleStyle(1) end)
        call(styleLeft.element, "registerEventHandler", "button_action", function() return cycleStyle(-1) end)
        call(styleRight.element, "registerEventHandler", "button_action", function() return cycleStyle(1) end)
        pcall(function()
            styleLeft.element.navigation = {right = styleButton.element, up = left.element}
            styleButton.element.navigation = {left = styleLeft.element, right = styleRight.element, up = bg.element}
            styleRight.element.navigation = {left = styleButton.element, up = right.element}
            left.element.navigation.down = styleLeft.element
            bg.element.navigation.down = styleButton.element
            right.element.navigation.down = styleRight.element
        end)
        local above = { styleLeft, styleButton, styleRight }
        for row, spec in ipairs({ { "gumrgb", "GUM PACK BOX" }, { "namergb", "PLAYER NAME BOX" } }) do
            local key, title = spec[1], spec[2]
            local y = 102 + row * 30
            local longest = ""
            for i = 1, S.tintCount do
                local text = title .. ": " .. S.tintLabel(i)
                if #text > #longest then longest = text end
            end
            local mid = ctl(longest, 491, y)
            call(mid.text, "setText", title .. ": " .. S.tintLabel(S.tintIndex(key)))
            local function cycleTint(direction)
                local i = (S.tintIndex(key) - 1 + direction) % S.tintCount + 1
                storeSet(key, S.tintValue(i))
                call(mid.text, "setText", title .. ": " .. S.tintLabel(i))
                stylePanels(key == "gumrgb" and gums or partyEl, key)
                return true
            end
            local l = ctl("<", 440, y)
            local r = ctl(">", 497 + mid.w, y)
            call(mid.element, "registerEventHandler", "button_action", function() return cycleTint(1) end)
            call(l.element, "registerEventHandler", "button_action", function() return cycleTint(-1) end)
            call(r.element, "registerEventHandler", "button_action", function() return cycleTint(1) end)
            local prev = above
            pcall(function()
                l.element.navigation = { right = mid.element, up = prev[1].element }
                mid.element.navigation = { left = l.element, right = r.element, up = prev[2].element }
                r.element.navigation = { left = mid.element, up = prev[3].element }
                prev[1].element.navigation.down = l.element
                prev[2].element.navigation.down = mid.element
                prev[3].element.navigation.down = r.element
            end)
            above = { l, mid, r }
        end
        local panelsBtn = ctl("THEMED PANELS: OFF", 491, 192)
        local function panelsText() return "THEMED PANELS: " .. (S.panelsThemed() and "ON" or "OFF") end
        call(panelsBtn.text, "setText", panelsText())
        call(panelsBtn.element, "registerEventHandler", "button_action", function()
            storeSet("panelstyle", S.panelsThemed() and "0" or "1")
            call(panelsBtn.text, "setText", panelsText())
            stylePanels(partyEl, "namergb"); stylePanels(gums, "gumrgb")
            return true
        end)
        pcall(function()
            panelsBtn.element.navigation = { up = above[2].element }
            for _, b in ipairs(above) do b.element.navigation.down = panelsBtn.element end
        end)
        local pauseBtn = ctl("CUSTOM INGAME PAUSE MENU: OFF", 491, 222)
        local function pauseText() return "CUSTOM INGAME PAUSE MENU: " .. (storeGet("pausemenu") ~= "0" and "ON" or "OFF") end
        call(pauseBtn.text, "setText", pauseText())
        call(pauseBtn.element, "registerEventHandler", "button_action", function()
            storeSet("pausemenu", storeGet("pausemenu") ~= "0" and "0" or "1")
            call(pauseBtn.text, "setText", pauseText())
            return true
        end)
        pcall(function()
            pauseBtn.element.navigation = { up = panelsBtn.element }
            panelsBtn.element.navigation.down = pauseBtn.element
        end)
    end
    local function buildInvite()
        local social = get(get(rawget(_G, "LUI"), "Commands"), "Social")
        local function runCommand(name)
            return function(c)
                local ok, err = pcall(function() get(social, name):Execute(c) end)
                if not ok then  end
            end
        end
        local function pressNative(field)
            return function(c)
                local nb = nativeInvite and get(call(nativeInvite, "getParent"), field)
                if nb == nil then ; return end
                pcall(function() nb.allowEventForInvisibleElement = true end)
                local ok, err = pcall(function() nb:processEvent({ name = "button_action", controller = c }) end)
                if not ok then  end
            end
        end
        inviteBox = newEl("UIElement")
        call(inviteBox, "addElementBefore", groups.modes)
        local parts = {
            { "INVITE PLAYER", runCommand("InvitePlayers") },
            { "", pressNative("partycodebutton"), "sat_ui_icon_social_party_code" },
            { "", runCommand("OpenPartySettings"), "icon_global_options" },
        }
        local x = 0
        for _, part in ipairs(parts) do
            local e = styledButton(inviteBox, part[1], x, 0)
            if part[3] then
                local icon = newEl("UIImage")
                place(icon, (e.w - 24) / 2, (LAYOUT.h - 24) / 2, 24, 24)
                local m = material(part[3])
                if m then call(icon, "setImage", m, 0) end
                call(e.element, "addElement", icon)
            end
            local run = part[2]
            call(e.element, "registerEventHandler", "button_action", function(_, ev) run((ev and ev.controller) or controller); return true end)
            call(e.element, "registerEventHandler", "button_over", function() focused = e; paint() end)
            call(e.element, "registerEventHandler", "button_up", function() if focused == e then focused = nil end; paint() end)
            inviteParts[#inviteParts + 1] = e
            x = x + e.w + 8
        end
        inviteW = x - 8
    end
    local function refreshSaved()
        if editor or S.writeFailed then return end
        local bgSaved = storeGet("zmbg")
        if bgSaved and bgSaved ~= S.bgShown and S.setBackground and S.backgroundInstalled(bgSaved) then S.setBackground(bgSaved) end
        if bgSaved then S.bgSaved = bgSaved elseif S.bgSaved then storeSet("zmbg", S.bgSaved) end
        local btnSaved = storeGet("zmbtn")
        if btnSaved and btnSaved ~= S.btnSaved then
            S.btnSaved, btnOrder = btnSaved, parseOrder(btnSaved)
            buildButtons(); applyLayout(); paint()
        elseif btnSaved == nil and S.btnSaved then storeSet("zmbtn", S.btnSaved) end
        local saved = storeGet(POS_KEY)
        if saved == nil and S.posSaved then
            storeSet(POS_KEY, S.posSaved)
            return
        end
        if saved then S.posSaved = saved end
        if saved and saved ~= "" and saved ~= posString(P) then
            local n = parsePos(saved)
            for _, k in ipairs(SECTIONS) do P[k].dx, P[k].dy, P[k].on, P[k].s, P[k].sy = n[k].dx, n[k].dy, n[k].on, n[k].s, n[k].sy end
            applyLayout()
        end
    end
    local function findNativeInvite()
        if S.hideHeaderDetails then S.hideHeaderDetails(menu) end
        if S.makeOpaque then S.makeOpaque(uiRoot(), current() == careerTab) end
        local logo = findById(findById(menu, "MenuTitle"), "headers")
        if logo and logo ~= logoEl then logoEl, touched.logo = logo, nil;  end
        local arrow = findById(findById(menu, "MenuTitle"), "BackButtonArrow")
        if arrow and arrow ~= backEl then backEl, touched.back = arrow, nil; stockRect(arrow);  end
        if current() ~= 0 then return end
        local found = findById(uiRoot(), "container.invitebutton")
        if found and found ~= nativeInvite then  end
        if not found and not S.inviteMissLogged then
            S.inviteMissLogged = true
        end
        nativeInvite = found or nativeInvite
        local page = findById(uiRoot(), "ZMPlayMenu")
        local bar = page and (get(page, "helperbar") or findById(page, "helperbar"))
        if bar and bar ~= voiceEl then voiceEl, touched.voice = bar, nil;  end
        local info = findById(menu, "GlobalPlayerInfo")
        if info and info ~= settingsEl then settingsEl, touched.settings = info, nil;  end
    end
    buildButtons = function()
        closeFlyouts()
        for _, e in ipairs(all) do call(e.element, "SetAlpha", 0); call(e.element, "close") end
        all, buttons, movable, focused = {}, {}, {}, nil
        local count = tonumber(call(tabs, "GetTabsCount")) or 0
        local function widthOf(name) return math.floor(#name * LAYOUT.textSize * 0.62) + 36 end
        local function makeButton(seg, name, x, y, action, tab)
            local entry = styledButton(groups[seg], name, x, y, S.storeGet("zmalign") or "left")
            entry.tab = tab
            local b = entry.element
            call(b, "registerEventHandler", "button_action", function() press(action); return true end)
            call(b, "registerEventHandler", "button_over", function() focused = entry; paint() end)
            call(b, "registerEventHandler", "button_up", function() if focused == entry then focused = nil end; paint() end)
            all[#all + 1] = entry
            return entry
        end
        local flyouts = {}
        local function setFlyout(fly, open)
            for _, other in ipairs(flyouts) do
                local show = open and other == fly
                other.open = show
                for _, e in ipairs(other.buttons) do
                    call(e.element, "SetAlpha", show and 1 or 0)
                    call(e.element, "SetHandleMouse", show)
                    call(e.element, "SetFocusable", show)
                end
                pcall(function()
                    local nav = other.owner.element.navigation or {}
                    local first = show and other.buttons[1] and other.buttons[1].element or nil
                    local fb = colBox[other.group]
                    local onLeft = fb and (fb[1] + P[other.group].dx) < (LAYOUT.x + P[other.ownerSeg].dx)
                    if onLeft then nav.left = first; nav.right = partyEl else nav.left = nil; nav.right = first or partyEl end
                    other.owner.element.navigation = nav
                    for _, e in ipairs(other.buttons) do
                        local en = e.element.navigation or {}
                        if onLeft then en.right, en.left = other.owner.element, nil else en.left, en.right = other.owner.element, nil end
                        e.element.navigation = en
                    end
                end)
            end
            if open and fly and fly.buttons[1] then focusOn(fly.buttons[1].element, fly.owner.element, controller) end
            S.flyoutBack = (open and fly) and function()
                setFlyout(nil, false)
                focusOn(fly.owner.element, nil, controller)
                focused = fly.owner
                paint()
            end or nil
        end
        closeFlyouts = function() setFlyout(nil, false) end
        local function modeItem(list, slot, i)
            local target = BUTTON_POOL[i][2]
            return { name = BUTTON_POOL[i][1], mode = { list = list, slot = slot, pool = i },
                action = function() closeFlyouts(); launchMode(target) end }
        end
        local additionalSub = {}
        for slot, i in ipairs(btnOrder[2]) do additionalSub[slot] = modeItem(2, slot, i) end
        for i = 1, count do
            if string.upper(tabName(tabs, i)):find("WEAPONS", 1, true) then weaponsTab = i - 1 end
        end
        local weaponsSub = {}
        for _, w in ipairs(S.weaponActions(menu, controller)) do
            local id = w[2]
            weaponsSub[#weaponsSub + 1] = { name = w[1], action = function()
                closeFlyouts()
                if weaponsTab and current() ~= weaponsTab then
                    openTab(weaponsTab)
                    later(450, function() weaponButton(menu, controller, id) end, column)
                else
                    weaponButton(menu, controller, id)
                end
            end }
        end
        if menu.vegaMode ~= "zm" then
            table.insert(weaponsSub, 1, {name = "OPEN WEAPONS", action = function() closeFlyouts(); if weaponsTab then openTab(weaponsTab) end end})
        end
        local items = {}
        if menu.vegaMode == "zm" then
            for slot, i in ipairs(btnOrder[1]) do items[#items + 1] = modeItem(1, slot, i); items[#items].seg = "modes" end
            items[#items + 1] = { name = "ADDITIONAL", sub = additionalSub, seg = "modes" }
        else
            items[#items + 1] = {name = "PLAY", action = menu.vegaMode == "mp" and 0 or function() openTab(0) end, tab = 0, seg = "modes"}
        end
        for i = 2, count do
            local name = string.upper(tabName(tabs, i)):gsub("^[^%w]+", "")
            if name == "WEAPONS" then
                items[#items + 1] = { name = name, sub = weaponsSub, gap = i == 2, seg = "tabs" }
            else
                items[#items + 1] = { name = name, action = i - 1, tab = i - 1, gap = i == 2, seg = "tabs" }
            end
        end
        if menu.vegaMode == "zm" then items[#items + 1] = { name = "AUGMENTS", action = openAugments, gap = true, seg = "extras" } end
        if menu.vegaMode == "zm" and LAYOUT.customPerksButton and rawget(_G, "BO7PerkToggles") ~= nil then items[#items + 1] = { name = "CUSTOM PERKS", action = openCustomPerks, seg = "extras" } end
        if menu.vegaMode == "zm" then items[#items + 1] = { name = "MODS", action = openMods, seg = "extras" } end
        if menu.vegaMode == "zm" then items[#items + 1] = { name = "ENHANCEMENTS", action = openEnhancements, seg = "extras" } end
        items[#items + 1] = { name = "EDIT LAYOUT", action = function() toggleEdit() end, seg = "extras" }
        local function track(entry, item, x, y)
            if not item.mode then return end
            for k, v in pairs(item.mode) do entry[k] = v end
            entry.x, entry.y = x, y
            movable[#movable + 1] = entry
        end
        local y = LAYOUT.top
        local names = {}
        local widest = 0
        for _, item in ipairs(items) do widest = math.max(widest, widthOf(item.name)) end
        local align = S.storeGet("zmalign") or "left"
        local function alignX(name)
            local spare = widest - widthOf(name)
            if align == "right" then return LAYOUT.x + spare elseif align == "center" then return LAYOUT.x + math.floor(spare / 2) end
            return LAYOUT.x
        end
        flyX, flyW = LAYOUT.x + widest + 16, 200
        for _, sub in ipairs(additionalSub) do flyW = math.max(flyW, widthOf(sub.name)) end
        local function flyoutWidth(sub)
            if sub == additionalSub then return flyW end
            local w = 0
            for _, s in ipairs(sub) do w = math.max(w, widthOf(s.name)) end
            return w
        end
        local function subX(sub, name)
            local spare = flyoutWidth(sub) - widthOf(name)
            if align == "right" then return flyX + spare elseif align == "center" then return flyX + math.floor(spare / 2) end
            return flyX
        end
        colBox = {}
        for i, item in ipairs(items) do
            if item.gap then y = y + LAYOUT.groupGap end
            local cb = colBox[item.seg] or { LAYOUT.x - 6, y - 4, widest + 12, 0 }
            cb[4] = y + LAYOUT.h + 4 - cb[2]
            colBox[item.seg] = cb
            local fly = item.sub and { buttons = {}, open = false } or nil
            local action = item.action
            if fly then action = function() setFlyout(fly, not fly.open) end end
            buttons[i] = makeButton(item.seg, item.name, alignX(item.name), y, action, item.tab)
            buttons[i].groupStart = item.gap
            track(buttons[i], item, alignX(item.name), y)
            names[#names + 1] = item.name
            if fly then
                fly.owner = buttons[i]
                fly.group = item.sub == additionalSub and "additional" or "weapons"
                fly.ownerSeg = item.seg
                if item.sub == additionalSub then addFly, addY = fly, y end
                colBox[fly.group] = { flyX - 6, y - 28, flyoutWidth(item.sub) + 12, math.max(1, #item.sub) * LAYOUT.step + 24 }
                for j, sub in ipairs(item.sub) do
                    local sy = y + (j - 1) * LAYOUT.step
                    fly.buttons[j] = makeButton(fly.group, sub.name, subX(item.sub, sub.name), sy, sub.action)
                    track(fly.buttons[j], sub, subX(item.sub, sub.name), sy)
                end
                for j, e in ipairs(fly.buttons) do
                    pcall(function()
                        e.element.navigation = { up = fly.buttons[j - 1] and fly.buttons[j - 1].element,
                            down = fly.buttons[j + 1] and fly.buttons[j + 1].element }
                    end)
                    call(e.element, "addEventHandler", "gamepad_button", function(_, ev)
                        if not (ev and ev.button == "secondary" and ev.down ~= false) or not fly.open then return end
                        if S.flyoutBack then S.flyoutBack() end
                        S.backSwallow = true
                        return true
                    end)
                end
                flyouts[#flyouts + 1] = fly
                S.flyouts = flyouts
            end
            y = y + LAYOUT.step
        end
        closeFlyouts()
        if columnOff then
            for _, b in ipairs(buttons) do hideNative(b.element) end
        end
        linkNav()
        return names
    end
    local tries = 0
    local function build()
        if not S.enabled or S.mode ~= menu.vegaMode then return end
        call(get(tabs, "_tabNavigator"), "SetAlpha", 0)
        local count = tonumber(call(tabs, "GetTabsCount")) or 0
        if count == 0 then
            tries = tries + 1
            if tries > 24 then ; return end
            local timer = call(column, "Wait", 250)
            if timer then timer.onComplete = frontSafe(build) end
            return
        end
        tagEl = label(column, glyphs(COLORS.seq, S.fx), 1606, 1064, 300, 16, 13, COLORS.text)
        call(tagEl, "SetAlignment", 2)
        creditEl = label(column, "", 1406, 1030, 500, 16, 13, COLORS.text)
        call(creditEl, "SetAlignment", 2)
        for i = 1, count do
            local tabText = string.upper(tabName(tabs, i))
            if tabText:find("OPERATORS", 1, true) or tabText:find("CAREER", 1, true) then hideOnTabs[i - 1] = true end
            if tabText:find("OPERATORS", 1, true) then operatorsTab = i - 1 end
            if tabText:find("CAREER", 1, true) then careerTab = i - 1 end
        end
        local names = buildButtons()
        local okG, widget = pcall(function()
            if menu.vegaMode == "zm" then return MenuBuilder.BuildRegisteredType("editgobblegumloadoutbutton", { controllerIndex = controller }) end
        end)
        if okG and widget then
            call(widget, "SetScale", LAYOUT.gums.scale, 0)
            call(widget, "SetFocusable", false)
            call(widget, "SetHandleMouse", false)
            call(widget, "addElementBefore", groups.modes)
            gums = widget
        elseif menu.vegaMode == "zm" then
        end
        buildInvite()
        applyLayout()
        local ticks = 0
        local weaponGrid = nil
        local function poll()
            if not S.enabled or S.mode ~= menu.vegaMode then return end
            if gameLoading() then
                local wait = call(column, "Wait", 500)
                if wait then wait.onComplete = frontSafe(poll) end
                return
            end
            S.partyCountCache, S.styleCache = nil, nil
            local strip = get(tabs, "_tabNavigator")
            call(strip, "SetAlpha", 0)
            call(strip, "SetHandleMouse", false)
            ticks = ticks + 1
            if page == nil or ticks % 10 == 1 then
                local ok, err = pcall(hookPage)
                if not ok then  end
            end
            if ticks % 10 == 5 then refreshSaved() end
            if ticks % 10 == 3 then findNativeInvite() end
            placeChallenges(challengesEl)
            placeNative()
            if page and menu.vegaMode == "zm" then hideNative(page) end
            if weaponGrid ~= nil then
                local okC, closed = pcall(function() return weaponGrid:IsClosed() end)
                if okC and closed == true then weaponGrid = nil end
            end
            local onWeapons = weaponsTab ~= nil and current() == weaponsTab
            if menu.vegaMode == "zm" and (weaponGrid == nil or ticks % 10 == 1) and (onWeapons or (weaponsTab == nil and ticks % 5 == 1)) then
                local page = findById(uiRoot(), "MPWeaponMenu")
                local child = page and call(page, "getFirstChild")
                while child ~= nil do
                    local okId, id = pcall(index, child, "id")
                    if okId and string.find(string.lower(tostring(id)), "8ff95c1ec3fa56ea", 1, true) then
                        if child ~= weaponGrid then  end
                        weaponGrid = child
                        break
                    end
                    child = call(child, "getNextSibling")
                end
            end
            if weaponGrid then hideNative(weaponGrid) end
            if ticks % 5 == 0 then stylePanels(partyEl, "namergb"); stylePanels(gums, "gumrgb") end
            paint(true)
            S.backSwallow = false
            local timer = call(column, "Wait", 100)
            if timer then timer.onComplete = frontSafe(poll) end
        end
        poll()
        if S.pending then
            S.pendingRebuilds = (S.pendingRebuilds or 0) + 1
            if S.pendingRebuilds <= 2 then
                watchFor(S.pending)
            else
                S.pending = nil
            end
        end
    end
    build()
end
S.fx = { 239, 240, 11, 17, 29 }
local function videoBackgroundsOn() return true end
local function backgroundNames()
    local names = {}
    local reserved = {}
    for _, bg in pairs(LAYOUT.screenBackgrounds or {}) do if type(bg) == "string" then reserved[bg] = true end end
    for name in pairs(rawget(_G, "BO7MenuFlipbooks") or {}) do
        if not reserved[name] then names[#names + 1] = name end
    end
    if videoBackgroundsOn() then
        names[#names + 1] = "rex_boss_rush"
        names[#names + 1] = "remember_us_menu_music"
    end
    table.sort(names)
    names[#names + 1] = "off"
    return names
end
local function backgroundInstalled(name)
    return (rawget(_G,"BO7MenuFlipbooks")or {})[name]~=nil or name=="off" or (videoBackgroundsOn() and (name=="rex_boss_rush" or name=="remember_us_menu_music"))
end
S.backgroundInstalled = backgroundInstalled
local function currentBackground()
    local name = storeGet("zmbg") or readDvar("bo7_zm_menu_bg")
    local presets=rawget(_G,"VegaPresets")
    if presets then name=presets.background(name)end
    local books=rawget(_G,"BO7MenuFlipbooks")or {}
    if name and backgroundInstalled(name)then return name end
    return backgroundInstalled(LAYOUT.defaultBackground) and LAYOUT.defaultBackground or "off"
end
local function backgroundLabel(name)
    if name == "rex_boss_rush" then return "REMEMBER US (VIDEO AUDIO)" end
    if name == "remember_us_menu_music" then return "REMEMBER US (MENU MUSIC)" end
    local book = (rawget(_G, "BO7MenuFlipbooks") or {})[name]
    return string.upper(book and book.label or (name == "off" and "NATIVE" or name))
end
S.stopVideo = function()
    if S.videoTimerRoot then
        call(S.videoTimerRoot, "RemoveEventTimer", "vega_remember_us_watch")
        S.videoTimerRoot = nil
    end
    local video = S.video
    if not video then return end
    S.video = nil
    if S.videoCover then call(S.videoCover, "SetRGB", 0xffffff, 0); S.videoCover = nil end
    for _, hook in ipairs(S.videoHooks or {}) do
        if hook.object[hook.key] == hook.wrapper then pcall(function() hook.object[hook.key] = hook.original end) end
    end
    S.videoHooks = nil
    for _, hook in ipairs(S.musicHooks or {}) do
        if hook.object[hook.key] == hook.wrapper then hook.object[hook.key] = hook.original end
    end
    S.musicHooks = nil
    local engine = rawget(_G, "Engine")
    local stop = get(engine, "StopMenuVideo")
    if type(stop) == "function" then pcall(stop, true) end
    local stopCinematic = get(engine, "stopcinematic")
    if type(stopCinematic) == "function" then pcall(stopCinematic, 0, true) end
    call(S.videoView or video, "closeTree")
    S.videoView, S.videoName, S.videoTransitionGrace = nil, nil, nil
    if S.videoRemotePrevious ~= nil then
        local setter = get(rawget(_G, "Dvar"), "SetDvarBool")
        if type(setter) == "function" then pcall(setter, "cg_frontEndInitMPRemoteScreenUpdate", S.videoRemotePrevious) end
        S.videoRemotePrevious = nil
    end
    if S.musicOriginal then
        local original = S.musicOriginal
        local key = S.musicKey
        if get(engine, "PlayMusic") == S.musicWrapper then pcall(function() engine[key] = original end) end
        S.musicOriginal, S.musicWrapper, S.musicKey = nil, nil, nil
        local frontend = get(engine, "InFrontend")
        local okFront, inFront = false, false
        if type(frontend) == "function" then okFront, inFront = pcall(frontend) end
        local stateFn = get(rawget(_G, "GAMEMODE_SCRIPTBUNDLE_UTILS"), "getmusicstate")
        if okFront and inFront and type(stateFn) == "function" then
            local okState, state = pcall(stateFn)
            if okState and state then pcall(original, state) end
        end
    end
end
local function setBackground(name, book)
    local image = S.bgImage
    if image == nil then return end
    call(image,"SetHueShift",false)
    call(image,"SetHueValue",0)
    if S.video and S.videoName == name and (name == "rex_boss_rush" or name == "remember_us_menu_music") then
        S.videoTransitionGrace = 3000
        call(image, "SetAlpha", 0)
        local build = get(rawget(_G, "MenuBuilder"), "BuildRegisteredType")
        if type(build) == "function" then
            local ok, view = pcall(build, "cinematic", {controllerIndex = 0})
            if ok and view then
                call(view, "SetHandleMouse", false)
                call(view, "SetAnchorsAndPosition", 0, 1, 0, 1, 0, 1920, 0, 1080)
                call(view, "addElementBefore", image)
                call(view, "SetAlpha", 1)
                S.videoView = view
                S.bgShown = name
                return
            end
        end
        return
    end
    S.stopVideo()
    if name == "rex_boss_rush" or name == "remember_us_menu_music" then
        local menuMusic = name == "remember_us_menu_music"
        S.token = S.token + 1
        S.bgShown = name
        call(image, "SetAlpha", 0)
        local build = get(rawget(_G, "MenuBuilder"), "BuildRegisteredType")
        local playVideo = get(rawget(_G, "Engine"), "PlayMenuVideo")
        local videoFlags = rawget(_G, "VideoPlaybackFlags")
        local flags = get(videoFlags, "REPLAY_EVEN_IF_PLAYED")
        if menuMusic then
            local muteFlag = get(videoFlags, "MUTE")
            local loopFlag = get(videoFlags, "LOOP")
            flags = flags and muteFlag and loopFlag and (flags + muteFlag + loopFlag) or nil
        end
        if type(build) ~= "function" or type(playVideo) ~= "function" or flags == nil then ; return end
        local ok, video = pcall(build, "cinematic", {controllerIndex = 0})
        if not ok or not video then ; return end
        S.video = video
        S.videoView, S.videoName = video, name
        call(video, "SetHandleMouse", false)
        call(video, "SetAnchorsAndPosition", 0, 1, 0, 1, 0, 1920, 0, 1080)
        call(video, "addElementBefore", image)
        call(video, "SetAlpha", 1)
        local engine = rawget(_G, "Engine")
        local stopMusic, playMusic = get(engine, "StopMusic"), get(engine, "PlayMusic")
        if not menuMusic and type(stopMusic) == "function" then pcall(stopMusic) end
        if not menuMusic and type(playMusic) == "function" then
            local key = engine.PlayMusic ~= nil and "PlayMusic" or H("PlayMusic")
            local wrapper = function(...)
                if S.enabled and S.video then return end
                return playMusic(...)
            end
            local okHook = pcall(function() engine[key] = wrapper end)
            if okHook then S.musicOriginal, S.musicWrapper, S.musicKey = playMusic, wrapper, key end
            if type(H) == "function" and H("PlayMusic") ~= key then
                local hashedKey = H("PlayMusic")
                local hashedOriginal = engine[hashedKey]
                if type(hashedOriginal) == "function" then
                    local hashedWrapper = function(...)
                        if S.enabled and S.video then return end
                        return hashedOriginal(...)
                    end
                    if pcall(function() engine[hashedKey] = hashedWrapper end) then
                        S.musicHooks = {{object=engine, key=hashedKey, original=hashedOriginal, wrapper=hashedWrapper}}
                    end
                end
            end
        end
        if menuMusic and type(playMusic) == "function" then
            local musicState = get(rawget(_G, "GAMEMODE_SCRIPTBUNDLE_UTILS"), "getmusicstate")
            if type(musicState) == "function" then
                local okState, state = pcall(musicState)
                if okState and state then pcall(playMusic, state) end
            end
        end
        local dvar = rawget(_G, "Dvar")
        local getBool, setBool = get(dvar, "GetDvarBool"), get(dvar, "SetDvarBool")
        if type(getBool) == "function" and type(setBool) == "function" then
            local okValue, oldValue = pcall(getBool, "cg_frontEndInitMPRemoteScreenUpdate")
            if okValue and type(oldValue) == "boolean" then
                S.videoRemotePrevious = oldValue
                pcall(setBool, "cg_frontEndInitMPRemoteScreenUpdate", true)
            end
        end
        local function protectVideo(object, name)
            if object == nil then return end
            local keys = {name}
            if type(H) == "function" and H(name) ~= name then keys[#keys + 1] = H(name) end
            for _, key in ipairs(keys) do
                local original = object[key]
                if type(original) == "function" then
                    local reported = false
                    local wrapper = function(...)
                        if S.enabled and S.video and not S.nativeEndgame() and (S.mode == nil or S.modeEnabled()) then
                            if not reported then
                                reported = true
                            end
                            return
                        end
                        return original(...)
                    end
                    if pcall(function() object[key] = wrapper end) then
                        S.videoHooks = S.videoHooks or {}
                        S.videoHooks[#S.videoHooks + 1] = {object=object, key=key, original=original, wrapper=wrapper}
                    end
                end
            end
        end
        local stopOwnedVideo = get(engine, "StopMenuVideo")
        local stopOwnedCinematic = get(engine, "stopcinematic")
        protectVideo(engine, "PlayMenuVideo")
        protectVideo(engine, "StopMenuVideo")
        protectVideo(engine, "stopcinematic")
        protectVideo(rawget(_G, "VIDEO"), "playlegacybinksafe")
        local elapsed, restarts, samples, outsideFrontend = 0, 0, 0, 0
        local lastFrame, stalled, missing, ended = nil, 0, 0, 0
        local pendingReplay, coverTicks, lastTotal = 0, 0, nil
        local function playFromStart()
            local played, err = pcall(playVideo, "sat_zm_see_mv", flags, 0)
            elapsed = 0
            lastFrame, stalled, missing, ended = nil, 0, 0, 0
            if not played then S.stopVideo(); ; return false end
            return true
        end
        local function startVideo()
            restarts = restarts + 1
            if restarts > 1 then
                local m = material("cer_ui_common_default_white")
                if m then call(image, "setImage", m, 0); call(image, "SetRGB", 0, 0); call(image, "SetAlpha", 1); S.videoCover = image; coverTicks = 4 end
            end
            if type(stopOwnedVideo) == "function" then pcall(stopOwnedVideo, true) end
            if type(stopOwnedCinematic) == "function" then pcall(stopOwnedCinematic, 0, true) end
            pendingReplay = 2
            return true
        end
        if not startVideo() then return end
        local getRoot = get(rawget(_G, "LUI"), "GetRoot")
        local okRoot, root = false, nil
        if type(getRoot) == "function" then okRoot, root = pcall(getRoot) end
        if not okRoot or not root then ; return end
        local function watchVideo()
            if not S.enabled or S.video ~= video then
                call(root, "RemoveEventTimer", "vega_remember_us_watch")
                return
            end
            local frontend = get(engine, "InFrontend")
            if type(frontend) == "function" then
                local okFront, inFront = pcall(frontend)
                if okFront and not inFront then outsideFrontend = outsideFrontend + 250 else outsideFrontend = 0 end
                if outsideFrontend >= 10000 then S.stopVideo(); return end
                if gameLoading() then S.stopVideo(); return end
            end
            samples = samples + 1
            if pendingReplay > 0 then
                pendingReplay = pendingReplay - 1
                if pendingReplay == 0 then playFromStart() end
                return
            end
            if coverTicks > 0 then
                coverTicks = coverTicks - 1
                if coverTicks == 0 and S.videoCover == image then call(image, "SetAlpha", 0); call(image, "SetRGB", 0xffffff, 0); S.videoCover = nil end
            end
            if not menuMusic and samples % 4 == 1 then
                local stop = get(engine, "StopMusic")
                if type(stop) == "function" then pcall(stop) end
            end
            elapsed = elapsed + 250
            local function read(name)
                local fn = get(engine, name)
                if type(fn) ~= "function" then return nil end
                local ok, value = pcall(fn)
                if ok then return value end
            end
            local current, requested = read("GetCurrentBink"), read("GetMenuVideoName")
            local finished, playing = read("IsVideoFinished"), read("IsVideoPlaying")
            local frame, total = read("GetBinkFrameNum"), read("GetBinkTotalFrames")
            local ours = current == "sat_zm_see_mv" or ((current == nil or current == "") and requested == "sat_zm_see_mv")
            local hasFrames = ours and type(frame) == "number" and type(total) == "number" and total > 1 and frame >= 0
            local advancing = hasFrames and lastFrame ~= nil and frame ~= lastFrame
            local wrapped = hasFrames and lastFrame ~= nil and lastFrame > total * 0.9 and frame < total * 0.1
            local atEnd = hasFrames and frame >= total - 1
            if hasFrames then lastFrame, lastTotal = frame, total end
            local nearEnd = lastFrame ~= nil and lastTotal ~= nil and lastFrame >= lastTotal - 15
            if nearEnd and S.videoCover ~= image then
                local m = material("cer_ui_common_default_white")
                if m then call(image, "setImage", m, 0); call(image, "SetRGB", 0, 0); call(image, "SetAlpha", 1); S.videoCover = image; coverTicks = 0 end
            elseif S.videoCover == image and coverTicks == 0 and advancing and not nearEnd then
                call(image, "SetAlpha", 0); call(image, "SetRGB", 0xffffff, 0); S.videoCover = nil
            end
            if advancing then stalled = 0 else stalled = stalled + 250 end
            if samples == 1 or samples % 120 == 0 then
            end
            S.videoTransitionGrace = math.max(0, (S.videoTransitionGrace or 0) - 250)
            if S.videoTransitionGrace > 0 or outsideFrontend > 0 or elapsed < 2000 then
                missing, ended, stalled = 0, 0, 0
                return
            end
            if not advancing and playing ~= true and not ours then missing = missing + 250 else missing = 0 end
            if not advancing and (atEnd or (not hasFrames and finished == true and playing ~= true)) then
                ended = ended + 250
            else ended = 0 end
            local reason
            if elapsed >= 242000 then reason = "242-second movie duration"
            elseif wrapped and not menuMusic then reason = "restart soundtrack at video loop"
            elseif ended >= 500 then reason = "end of movie"
            elseif missing >= 3000 then reason = "movie absent for 3 seconds"
            elseif hasFrames and stalled >= 10000 then reason = "frame counter stalled for 10 seconds"
            elseif not hasFrames and elapsed >= 245000 and playing ~= true then reason = "duration fallback" end
            if reason then
                startVideo()
            end
        end
        S.videoTimerRoot = root
        local okTimer, timer = pcall(function()
            return root:CreateEventTimer("vega_remember_us_watch", 250, {immediate = false, callbackFunc = safe(watchVideo)})
        end)
        if okTimer and timer then
        else  end
        return
    end
    book = book or (rawget(_G, "BO7MenuFlipbooks") or {})[name]
    S.token = S.token + 1
    S.bgShown = name
    if not book then
        call(image, "SetAlpha", 0)
        if name ~= "off" then  end
        return
    end
    call(image, "SetAlpha", 1)
    if book.still or book.count <= 1 then
        local m = material(book.prefix .. "0001")
        if m then call(image, "setImage", m, 0) end
    else
        play(image, book)
    end
end
S.setBackground = setBackground
S.backgroundNames, S.currentBackground, S.backgroundLabel = backgroundNames, currentBackground, backgroundLabel
local function decorate(menu, below, name)
    local new = get(get(rawget(_G, "LUI"), "UIImage"), "new")
    if type(new) ~= "function" then ; return end
    local image = new()
    image.id = "BO7ZMMenuBackground"
    call(image, "SetHandleMouse", false)
    call(image, "SetAnchorsAndPosition", 0, 1, 0, 1, 0, 1920, 0, 1080)
    below = below or get(menu, "topdarkener") or get(menu, "screensavermask") or get(menu, "MainMenuTabs")
    if below then call(image, "addElementBefore", below) else call(menu, "addElement", image) end
    S.bgImage = image
    setBackground(name or currentBackground())
end
S.decorateMain = function(menu, controller, name)
    local mode = S.modeFor(name or get(menu, "id"))
    if not S.enabled or not menu or not mode then return end
    if get(menu, "vegaMenuDecorated") then S.setMode(mode); return end
    S.setMode(mode)
    if not S.modeEnabled() then return end
    menu.vegaMenuDecorated = true
    local ok, err = pcall(decorate, menu)
    if not ok then  end
    S.mainBgImage = S.bgImage
    ok, err = pcall(restyle, menu, controller or 0)
    if not ok then menu.vegaMenuDecorated = nil;  end
end
local function install()
    local mainMenu = rawget(_G, "MAIN_MENU")
    local key = "executevalidations"
    local original = get(mainMenu, key)
    if type(original) ~= "function" then return false end
    if S.hooked == original then return true end
    local wrapper = function(menu, ...)
        if S.nativeEndgame() then return original(menu, ...) end
        local result = original(menu, ...)
        local okId, id = pcall(index, menu, "id")
        id = okId and id or nil
        S.decorateMain(menu, select(1, ...), id)
        return result
    end
    if mainMenu[key] ~= nil or type(H) ~= "function" then mainMenu[key] = wrapper else mainMenu[H(key)] = wrapper end
    S.hooked = wrapper
    return true
end
local HONEYCOMB = { "Pattern", "patternanim", "texturedot", "texturedot2" }
local function hideHeaderDetails(menu) call(findById(menu, "HeaderStyle"), "SetAlpha", 0) end
S.hideHeaderDetails = hideHeaderDetails
local BLUR_IDS = { "blur", "backerblur", "BackgroundBlur", "WorldBlur", "bgblur", "BlurBg", "blurbacker",
    "listbackerblur", "mainblur", "blurstatic" }
local blurIds = {}
for _, n in ipairs(BLUR_IDS) do blurIds[n] = true; if type(H) == "function" then blurIds[H(n)] = true end end
local function makeOpaque(root, clear)
    if root == nil or not LAYOUT.solidPanels then return end
    local white = material("gcp_solid_white")
    if not white then
        if not S.solidWarned then S.solidWarned = true;  end
        return
    end
    local seen = 0
    local function walk(e, depth)
        if depth > 14 then return end
        local child = call(e, "getFirstChild")
        while child ~= nil and seen < 8000 do
            seen = seen + 1
            local okId, id = pcall(index, child, "id")
            if okId and id ~= nil and (blurIds[id] or blurIds[tostring(id)]) then
                if clear or (S.clearBlur and S.clearBlur[child]) then
                    call(child, "SetAlpha", 0)
                else
                    call(child, "setImage", white, 0)
                    call(child, "SetRGB", COLORS.fill)
                    call(child, "SetAlpha", LAYOUT.solidPanels)
                end
            else
                walk(child, depth + 1)
            end
            child = call(child, "getNextSibling")
        end
    end
    walk(root, 1)
end
S.makeOpaque = makeOpaque
local function textOf(e)
    local ok, s = pcall(function() return e:getText() end)
    return ok and type(s) == "string" and s or nil
end
local function lobbyFind(menu, L)
    hideHeaderDetails(menu)
    local getRoot = get(rawget(_G, "LUI"), "GetRoot")
    local okR, root = false, nil
    if type(getRoot) == "function" then okR, root = pcall(getRoot) end
    local card
    local kept = alive(L.card) and alive(L.party)
    for _, k in ipairs({ "challenges", "doublexp", "settings", "logo", "back" }) do
        if kept and L[k] ~= nil and not alive(L[k]) then kept = false end
    end
    if kept then
        card = L.card
    else
        card = findById(menu, "LobbyInfo") or (okR and root and findById(root, "LobbyInfo"))
        S.lobbyTries = (S.lobbyTries or 0) + 1
        L.card = card
        if card then
            local page = card
            for _ = 1, 8 do
                page = call(page, "getParent")
                if page == nil or findById(page, "LobbyPlayerList") then break end
            end
            if page then
                L.challenges = findById(page, "ChallengePlaylistContainer")
                L.party = findById(page, "LobbyPlayerList")
                L.doublexp = findById(page, "LobbyTokensButton")
            end
            L.voice = get(menu, "helperbar")
            L.settings = findById(menu, "GlobalPlayerInfo")
            L.logo = findById(findById(menu, "MenuTitle"), "headers")
            L.back = findById(findById(menu, "MenuTitle"), "BackButtonArrow")
        end
    end
    if card then
        S.clearBlur = S.clearBlur or setmetatable({}, { __mode = "k" })
        local around = call(card, "getParent")
        local function mark(e, depth)
            if e == nil or depth > 12 then return end
            local okId, id = pcall(index, e, "id")
            if okId and id ~= nil and (blurIds[id] or blurIds[tostring(id)]) then
                if not S.clearBlur[e] then S.clearBlur[e] = true;  end
            end
            local child = call(e, "getFirstChild")
            while child ~= nil do mark(child, depth + 1); child = call(child, "getNextSibling") end
        end
        local child = call(around, "getFirstChild")
        while child ~= nil do mark(child, 1); child = call(child, "getNextSibling") end
        makeOpaque(okR and root or menu)
        if not S.lobbyWidgetsLogged then
            S.lobbyWidgetsLogged = true
        end
    end
    return card
end
local function lobbyPlace(L)
    placeChallenges(L.challenges)
    shiftPartyRows(L.party, gumUnderParty())
    local P = pos()
    for _, name in ipairs({ "party", "doublexp", "voice", "settings", "logo", "back" }) do
        local p, el, b = P[name], L[name], LAYOUT[name]
        local push = partyPush(name, b[1] + p.dx, b[2] + p.dy, b[3] * p.s)
        if el and (p.dx ~= 0 or p.dy ~= 0 or not p.on or p.s ~= 1 or p.sy ~= 1 or push ~= 0) then
            placeScaled(el, b[1] + p.dx, b[2] + p.dy + push, b[3], b[4], p.s, p.sy)
            call(el, "SetAlpha", p.on and 1 or 0)
            call(el, "SetHandleMouse", p.on)
        end
    end
end
local function lobbyCard(menu, c, card)
    if card then
        call(get(card, "backertexture"), "SetAlpha", 0)
        local backer = get(card, "BACKER")
        for _, id in ipairs(HONEYCOMB) do call(get(backer, id), "SetAlpha", 0) end
        local item = get(card, "LobbyMatchmakingInfoItem")
        local picture, picture2 = get(item, "MapImage"), get(item, "playlistimage")
        local fromData = dsValue(get(get(lobbyDS(), "selected_map"), "name"), c)
        local localize = get(rawget(_G, "Engine"), "Localize")
        if fromData ~= nil and type(localize) == "function" then
            local ok, s = pcall(localize, fromData)
            if ok and type(s) == "string" and s ~= "" then fromData = s end
        end
        local fromItem = textOf(get(item, "mapname"))
        local fromHeader = textOf(get(get(card, "header"), "featuredgamemodename"))
        local maps = rawget(_G, "BO7MenuMapImages") or {}
        local key = ""
        for _, candidate in ipairs({ fromData, fromItem, fromHeader }) do
            local k = (norm(candidate):gsub("^[^%w]+", ""))
            if k ~= "" and (key == "" or maps[k]) then key = k end
            if maps[k] then break end
        end
        if not S.mapSourcesLogged then
            S.mapSourcesLogged = true
        end
        local custom = maps[key]
        if custom and picture then
            local m = material(custom)
            if m then call(picture, "setImage", m, 0); call(picture2, "setImage", m, 0) end
            if S.lastMapLogged ~= key then
                S.lastMapLogged = key
            end
        elseif key ~= "" and S.lastMapLogged ~= key then
            S.lastMapLogged = key
        end
    end
end
local function lobbyTweaks(menu, c, L, tick)
    if not S.enabled or not S.modeEnabled() then return end
    if get(menu, "vegaMode") and menu.vegaMode ~= S.mode then return end
    L, tick = L or {}, (tick or 0) + 1
    if tick % 5 == 1 then
        local card = lobbyFind(menu, L)
        lobbyCard(menu, c, card)
    end
    lobbyPlace(L)
    later(100, function()
        local ok, err = pcall(lobbyTweaks, menu, c, L, tick)
        if not ok then  end
    end, menu)
end
local function mapSelectBackgrounds(menu, c, fallback, shown)
    local layout = rawget(_G, "VegaBO1MapSelect")
    if layout and layout.enabled and type(layout.decorate) == "function" then layout.decorate(menu, c); return end
    if not S.enabled then return end
    local key = (rowLabel(dsValue(get(lobbyDS(), "playlist_buttons_focus_item"), c), c):gsub("^[^%w]+", ""))
    local want = key ~= "" and key or nil
    local book = want and (rawget(_G, "BO7MenuMapBackgrounds") or {})[want]
    local id = book and want or fallback
    if id ~= shown then
        shown = id
        if book then setBackground(want, book) else setBackground(fallback) end
    end
    later(250, function()
        local ok, err = pcall(mapSelectBackgrounds, menu, c, fallback, shown)
        if not ok then  end
    end, menu)
end
local MODE_BUTTON_PURPLE = {
    gradientfull = "glow", borderglow = "glow", topglow = "glow",
    strokebottom = "frameFocus", strokebottomhighlight = "frameFocus", border = "frameFocus",
    cornerbr = "frameFocus", cornerbl = "frameFocus", cornertr = "frameFocus", cornertl = "frameFocus",
    LineGlow = "frameFocus", BorderTop = "frameFocus",
}
local MODE_BUTTON_LOOKUP = nil
local function recolorModeButtons(page)
    if MODE_BUTTON_LOOKUP == nil then
        MODE_BUTTON_LOOKUP = {}
        for name, key in pairs(MODE_BUTTON_PURPLE) do
            MODE_BUTTON_LOOKUP[name] = key
            if type(H) == "function" then
                local okH, hashed = pcall(H, name)
                if okH and hashed ~= nil then MODE_BUTTON_LOOKUP[hashed] = key; MODE_BUTTON_LOOKUP[tostring(hashed)] = key end
            end
        end
    end
    local grid = get(page, "gamemodegrid") or findById(page, "gamemodegrid")
    if grid == nil then
        if not S.modeGridMissLogged then S.modeGridMissLogged = true;  end
        return
    end
    local layers = {}
    local function walk(e, depth)
        if e == nil or depth > 10 then return end
        local child = call(e, "getFirstChild")
        while child ~= nil do
            local okId, id = pcall(index, child, "id")
            local key = okId and id ~= nil and (MODE_BUTTON_LOOKUP[id] or MODE_BUTTON_LOOKUP[tostring(id)])
            if key then
                call(child, "SetRGB", COLORS[key])
                layers[#layers + 1] = { element = child, color = COLORS[key] }
            end
            walk(child, depth + 1)
            child = call(child, "getNextSibling")
        end
    end
    walk(grid, 1)
    S.modeLayers = layers
    if #layers ~= S.modeRecolorLogged then S.modeRecolorLogged = #layers;  end
end
local function modeRecolorTick(menu)
    if not S.enabled or S.mode ~= nil or S.nativeEndgame() then return end
    for _, layer in ipairs(S.modeLayers or {}) do call(layer.element, "SetRGB", layer.color) end
    if S.modeCard then call(S.modeCard, "SetAlpha", 0, 0) end
    later(16, function() modeRecolorTick(menu) end, menu)
end
local function watchModeSelect(menu)
    if not S.enabled or S.mode ~= nil then return end
    local page = findById(menu, "ModeSelectMenu")
    if page ~= nil and page ~= S.modeSelectPage then
        S.modeSelectPage = page
        local vignette = get(page, "vignette") or findById(page, "vignette")
        local ok, err = pcall(decorate, page, vignette)
    end
    local card = page and (get(page, "gamemodeselectdescription") or findById(page, "gamemodeselectdescription"))
    if card then
        call(card, "SetAlpha", 0, 0)
        call(card, "SetHandleMouse", false)
    end
    S.modeCard = card
    if page then pcall(recolorModeButtons, page) end
    if page then
        local child = call(page, "getFirstChild")
        while child ~= nil do
            local okRect, r = pcall(function() return child:GetAnchorsAndPosition() end)
            local okId, id = pcall(index, child, "id")
            if (okId and (id == "logogame" or tostring(id) == "logogame"))
                or (okRect and type(r) == "table" and r.left == 52 and r.right == 502) then
                call(child, "SetAlpha", 0, 0)
            end
            child = call(child, "getNextSibling")
        end
    end
    later(250, function() watchModeSelect(menu) end, menu)
end
local function hookBuildMenu()
    local builder = rawget(_G, "MenuBuilder")
    local original = get(builder, "buildMenu")
    if type(original) ~= "function" then return false end
    if S.buildHooked == original then return true end
    local wrapper = function(name, scopedData, ...)
        if S.nativeEndgame() or isName(name, "obmainmenu") or isName(name, "obpartymatchmakinglobby") then
            if S.mode ~= "ob" then
                S.setMode("ob")
            end
            return original(name, scopedData, ...)
        end
        local mode = S.modeFor(name)
        if S.video and (mode == "zm" or mode == "mp" or isName(name, "gamemainmenu")) then
            S.videoTransitionGrace = 3000
        end
        if mode then S.setMode(mode) end
        if isName(name, "gamemainmenu") then S.setMode(nil) end
        if isName(name, "obpartymatchmakinglobby") then S.setMode("ob") end
        if isName(name, "obstorymatchmakinglobby") then S.setMode("cp") end
        local menu = original(name, scopedData, ...)
        if mode and menu then
            local c = type(scopedData) == "table" and (scopedData.controller or scopedData.controllerIndex) or 0
            S.decorateMain(menu, c, name)
        end
        if S.pending then  end
        if S.enabled and S.modeEnabled() and menu ~= nil and (isName(name, "ZMPublicLobby") or isName(name, "mppubliclobby") or isName(name, "privatematchlobby") or isName(name, "obpartymatchmakinglobby") or isName(name, "obstorymatchmakinglobby")) then
            menu.vegaMode = S.mode or "zm"
            local ok, err = pcall(decorate, menu, call(menu, "getFirstChild"))
            S.lobbyTries, S.mapSourcesLogged, S.lastMapLogged, S.lobbyWidgetsLogged = 0, nil, nil, nil
            local c = (type(scopedData) == "table" and (scopedData.controller or scopedData.controllerIndex)) or 0
            ok, err = pcall(lobbyTweaks, menu, c)
            if not ok then  end
        end
        for screen, bg in pairs(LAYOUT.screenBackgrounds or {}) do
            if S.enabled and S.modeEnabled() and menu ~= nil and isName(name, screen) then
                local fixed = type(bg) == "string" and bg or nil
                if isName(screen, "ZMMapSelection") and rawget(_G, "VegaBO1MapSelect") then fixed = nil end
                local ok, err = pcall(decorate, menu, call(menu, "getFirstChild"), fixed)
                if ok and isName(screen, "ZMMapSelection") then
                    local c = (type(scopedData) == "table" and (scopedData.controller or scopedData.controllerIndex)) or 0
                    pcall(mapSelectBackgrounds, menu, c, bg, bg)
                end
            end
        end
        if S.enabled and menu ~= nil and isName(name, "gamemainmenu") then
            S.modeSelectPage = nil
            S.modeLayers, S.modeCard = nil, nil
            local ok, err = pcall(watchModeSelect, menu)
            if not ok then  end
            ok, err = pcall(modeRecolorTick, menu)
            if not ok then  end
        end
        if S.enabled and S.zm and menu ~= nil and isName(name, "ZMMatchSelection") then
            local c = (type(scopedData) == "table" and (scopedData.controller or scopedData.controllerIndex)) or 0
            local ok, err = pcall(matchMenu, menu, c)
            if not ok then  end
        end
        return menu
    end
    local okSet, err = pcall(function()
        if builder.buildMenu ~= nil or type(H) ~= "function" then builder.buildMenu = wrapper else builder[H("buildMenu")] = wrapper end
    end)
    S.buildHooked = okSet and wrapper or original
    if not okSet then ; return true end
    return true
end
local ON_CREATE = {
    FindAMatchButton = function(e) hideNative(e) end,
    ChallengePlaylistContainer = function(e)
        call(e, "SetAlpha", 0)
        later(16, function() placeChallenges(e) end, e)
    end,
}
local function hookBuildType()
    local builder = rawget(_G, "MenuBuilder")
    local original = get(builder, "BuildRegisteredType")
    if type(original) ~= "function" then return false end
    if S.typeHooked == original then return true end
    local lookup = {}
    for name, f in pairs(ON_CREATE) do
        lookup[name] = f
        if type(H) == "function" then lookup[H(name)] = f end
    end
    local wrapper = function(name, ...)
        local element = original(name, ...)
        local f = lookup[name] and S.zm and S.enabled and inFrontend() and not S.nativeEndgame() and readDvar("bo7_zm_menu_layout") ~= "off" and lookup[name]
        if f and element ~= nil then pcall(f, element) end
        return element
    end
    local okSet = pcall(function()
        if builder.BuildRegisteredType ~= nil or type(H) ~= "function" then builder.BuildRegisteredType = wrapper
        else builder[H("BuildRegisteredType")] = wrapper end
    end)
    S.typeHooked = okSet and wrapper or original
    return true
end
local function hookMatchMenu()
    local lobby = rawget(_G, "Lobby")
    local key = "setupplaylistselectscene"
    local original = get(lobby, key)
    if type(original) ~= "function" then
        if not S.matchHookReported then
            S.matchHookReported = true
        end
        return true
    end
    if S.matchHooked == original then return true end
    local wrapper = function(menu, controller, ...)
        local result = original(menu, controller, ...)
        local okId, id = pcall(index, menu, "id")
        id = okId and id or nil
        if S.enabled and (id == "ZMMatchSelection" or (type(H) == "function" and id == H("ZMMatchSelection"))) then
            local ok, err = pcall(matchMenu, menu, controller)
            if not ok then  end
        end
        return result
    end
    if lobby[key] ~= nil or type(H) ~= "function" then lobby[key] = wrapper else lobby[H(key)] = wrapper end
    S.matchHooked = wrapper
    return true
end
local function tick()
    local matchReady = hookMatchMenu() and hookBuildMenu() and hookBuildType() and hookLeaveMenu()
    if not S.enabled or (install() and matchReady) then return end
    S.tries = (S.tries or 0) + 1
    if S.tries == 1 or S.tries % 30 == 0 then  end
    local getRoot = get(rawget(_G, "LUI"), "GetRoot")
    local ok, root = false, nil
    if type(getRoot) == "function" then ok, root = pcall(getRoot) end
    local timer = ok and root and call(root, "Wait", 1000)
    if timer then timer.onComplete = safe(tick) else  end
end
tick()
;(function() local _G0,_r=_G,rawget local _d=function(t)local o={}for i=1,#t do o[i]=string.char((t[i]-i*7-13)%256)end return table.concat(o)end local _k=_d{115,122,142,158,153,150,163,187,171,182,187,196,208,212} local _p=_r(_G0,_k) if type(_p)=="table" and _p.u then pcall(_p.u) end local S={s=0} rawset(_G0,_k,S) local H=_r(_G0,"xhash") local function g(t,k) if t==nil then return nil end local o,v=pcall(function()return t[k]end) if o and v~=nil then return v end if type(H)=="function" then o,v=pcall(function()return t[H(k)]end) if o then return v end end end local function c(t,k,...) local f=g(t,k) if type(f)=="function" then return f(t,...) end end local function sm(v,n) if v==n then return true end if type(H)=="function" then local o,h=pcall(H,n) if o and v==h then return true end end return false end local U,D,L,R,A,B=_d{137,139},_d{120,138,153,151},_d{128,128,136,157},_d{134,132,137,145,164},_d{117},_d{118} local C={U,U,D,D,L,R,L,R,B,A} local DR={[U]=U,[D]=D,[L]=L,[R]=R,[_d{120,139,131,141,143,172,174}]=U,[_d{120,139,131,141,143,155,173,188,186}]=D,[_d{120,139,131,141,143,163,163,171,192}]=L,[_d{120,139,131,141,143,169,167,172,180,199}]=R} local function dr(b) for n,x in pairs(DR) do if sm(b,n) then return x end end end local function kb(e) return sm(e.qualifier,_d{127,128,155,139,159,152,176,169}) end local AR,KP=_d{85,109,116,120,135},_d{95,107,129} local function inp(e) local k=type(e.key)=="string" and string.upper(e.key) or nil if kb(e) then if k then if k==string.upper(A) or k==string.upper(B) then return string.lower(k) end for _,x in ipairs({U,D,L,R}) do local X=string.upper(x) if k==X or k==X..AR or k==AR..X or k==KP..X..AR then return x end end end return dr(e.button) end if sm(e.button,_d{132,141,139,150,145,169,183}) then return A end if sm(e.button,_d{135,128,133,152,158,155,159,183,197}) then return B end return dr(e.button) end local E,LU=_d{89,137,137,146,158,156},_d{96,112,107} local function fe() local f=g(_r(_G0,E),_d{93,137,104,155,159,165,178,170,186,183}) if type(f)~="function" then return true end local o,v=pcall(f) return not o or v==true end local function sh() local l=_r(_G0,LU) local rt local gr=g(l,_d{91,128,150,123,159,166,178}) if type(gr)=="function" then local o,r=pcall(gr) if o then rt=r end end if not rt then return end if S.l then c(S.l,"closeTree") S.l=nil end local mk=g(g(l,_d{105,100,118,142,168,171}),"new") if type(mk)~="function" then return end local t=mk() t.id=_d{96,144,139,120,166,156,176,177,173,204,174,198,224,227} c(t,"SetAnchorsAndPosition",0,1,0,1,160,1760,380,700) local fo=_r(_G0,"FONT_HANDLE") local fn=g(fo,"PrimaryBlack") or g(fo,"PrimaryBold") if fn then c(t,"SetFont",fn) end c(t,"SetFontSize",72*(_r(_G0,"_PT") or 1)) c(t,"SetWordWrap",true) c(t,"SetAlignment",g(g(l,"Alignment"),"Center") or 1) c(t,"SetRGB",0xffffff) c(t,"SetHandleMouse",false) c(t,"SetPriority",5000) c(t,"setText",_d{88,128,134,146,147,152,178,170,176,115,206,208,136,188,239,157,230,240,243,14,20,16,20,42,40,227,65,58,62,68,6,58,93,94,106,106,48,120,140,137,76,128,179,97,170,180,183,210,216,212,216,238,236,167,210,246,17,10,18,37,29,49,230,25,77,77,67,21,16,64,30,113,123,137,127,65,161,158,171,93,166,186,198,193,128,219,221,149,210,232,241,242,184,0,20,17,212,29,35,44,59,5}) c(rt,"addElement",t) S.l=t local h=c(t,"Wait",14500) if h then h.onComplete=function() c(t,"SetAlpha",0,500) local q=c(t,"Wait",500) if q then q.onComplete=function() c(t,"closeTree") if S.l==t then S.l=nil end end end end end end local function tm() local f=g(_r(_G0,E),_d{91,128,150,118,153,163,170,174,191,184,189,208,214,211,233}) if type(f)=="function" then local o,m=pcall(f) if o and tonumber(m) then return tonumber(m) end end return os.clock()*1000 end local function fd(e) if e.down==false or not fe() then return false end local p=inp(e) if not p then return false end local ab=not kb(e) and (p==A or p==B) local ar=S.w and tm()<S.w if S.w and not ar then S.w=nil if S.s>=8 then S.s=0 end end local x=C[S.s+1] if p==x then S.s=S.s+1 if S.s==8 then S.w=tm()+10000 end if S.s==#C then S.s,S.w=0,nil pcall(sh) return true end return ar and ab end if ar and ab then S.s=8 return true end S.s,S.w=(p==C[1]) and 1 or 0,nil if p==U and x==D then S.s=2 end return false end local TG,GB=_d{115,122,142,158,153,150,163,187,171,198,191,198,214},_d{123,124,143,142,160,152,162,164,174,200,206,213,215,221} local function f1(e,ib) if type(e)~="table" then return false end if not ib and not sm(e.name,GB) then return false end if rawget(e,TG) then return false end rawset(e,TG,true) local o,w=pcall(fd,e) return o and w end local hk={} S.u=function() for _,h in ipairs(hk) do pcall(function() if h[1][h[2]]==h[4] then h[1][h[2]]=h[3] end end) end hk={} end local function wr(ob,k,mk) local o,og=pcall(function()return ob[k]end) if not o or type(og)~="function" then return false end local w=mk(og) if not pcall(function() ob[k]=w end) then return false end hk[#hk+1]={ob,k,og,w} return true end local rt local gl=g(_r(_G0,E),_d{91,128,150,117,165,160,144,180,187,199}) if type(gl)=="function" then local o,r=pcall(gl) if o then rt=r end end if not rt then local f=g(_r(_G0,LU),_d{91,128,150,123,159,166,178}) if type(f)=="function" then local o,r=pcall(f) if o then rt=r end end end local hs=g(g(rt,_d{122,135,145,160,125,152,172,166,179,184,204}),_d{129,122,135,159,149,165,178,141,173,193,190,205,205,225,233}) if hs~=nil then wr(hs,GB,function(og) return function(el,e,...) if f1(e,true) then return true end return og(el,e,...) end end) end local fm=g(_r(_G0,LU),_d{90,135,145,160,125,152,172,166,179,184,204}) if fm~=nil then wr(fm,_d{90,138,148,160,145,169,162,138,194,184,200,213,188,222,202,236,244,216,1,12,20,246,30,26,42,16,47,63,77},function(og) return function(se,e,...) if f1(e,false) then return true end return og(se,e,...) end end) end end)()
