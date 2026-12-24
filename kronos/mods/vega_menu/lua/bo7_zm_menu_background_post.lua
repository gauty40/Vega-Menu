local VERSION = 104
local previous = rawget(_G, "BO7ZMMenuBackground")
if previous then
    previous.enabled = false
    if type(previous.stopMenuTrack) == "function" then pcall(previous.stopMenuTrack) end
    if type(previous.stopVideo) == "function" then pcall(previous.stopVideo) end
end
local S = { version = VERSION, enabled = true, token = 0, mats = {}, snap = true }
S.startupRedirectDone = previous and previous.startupRedirectDone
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
    return nil
end
local function safe(f)
    if type(f) ~= "function" then return f end
    return function(...)
        local ok, a, b = pcall(f, ...)
        if not ok then return nil end
        return a, b
    end
end
local function inFrontend()
    local f = get(rawget(_G, "Engine"), "InFrontend")

    if type(f) ~= "function" then return false end
    local ok, v = pcall(f)
    return ok and v == true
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
local DVK = {}
local function readDvar(name)
    local f = get(rawget(_G, "Dvar"), "GetDvarString")
    if type(f) ~= "function" then return "" end
    local key = DVK[name]
    if key == nil then
        local hash = rawget(_G, "xhashdvar") or get(rawget(_G, "CLUA"), "PushXHashDvar")
        key = name
        if type(hash) == "function" then
            local okH, h = pcall(hash, name)
            if okH and h ~= nil then key = h; DVK[name] = h end
        end
    end
    local ok, value = pcall(f, key)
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
S.images, S.imagePasses = {}, 0
function S.refreshImages()
    if not S.images or not S.enabled or not inFrontend() or gameLoading() then return end
    S.imagePasses = S.imagePasses + 1
    S.mats = {}
    for el, key in pairs(S.images) do
        local ok, parent = pcall(call, el, "getParent")
        if not ok or parent == nil then
            S.images[el] = nil
        elseif type(key) == "table" then
            pcall(get(rawget(_G, "VegaEnhancements"), "reloadHudFrame"), key)
        else
            local m = material(key)
            if m then pcall(call, el, "setImage", m, 0) end
        end
    end
    pcall(get(rawget(_G, "VegaCursor"), "apply"), true)
    if S.imagePasses >= 12 then S.images = nil end
end
function S.trackImage(el, key)
    if not S.images then return end
    S.images[el] = key
    local getRoot = get(rawget(_G, "LUI"), "GetRoot")
    local root = type(getRoot) == "function" and getRoot()
    if not root or S.imageRoot == root then return end
    if call(root, "CreateEventTimer", "vega_images", 5000, { immediate = false, callbackFunc = safe(S.refreshImages) }) then S.imageRoot = root end
end
function S.setImage(el, key)
    local m = material(key)
    if m then call(el, "setImage", m, 0) end
    S.trackImage(el, key)
end
local function play(image, book)
    S.token = S.token + 1
    if S.images then S.images[image] = nil end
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
    motd = { 1464, 552, 442, 488 },
    lobby = {
        card = { 87.5, 690, 424, 300 },
        challenges = { 84, 130, 424, 360 },
        party = { 1332, 84, 500, 770 },
        doublexp = { 1502, 1005, 340, 72 },
        voice = { 0, 970, 1920, 80 },
    },
    screenBackgrounds = { ZMMapSelection = "cinema", ZMMatchSettings = true },
    defaultBackground = "remember_us_menu_music",
    defaultPos = "modes,36,48,1|tabs,36,48,1|extras,36,48,1|additional,49,-48,1|weapons,49,240,1|challenges,-732,123,0|"
        .. "gums,1304,-715,1|party,60,156,1|invite,-516,23,0|voice,0,0,0|doublexp,0,0,0|settings,-664,1011,1|"
        .. "logo,0,0,0|titleimage,-18,0,1|back,626,1010,1|radio,1356,-835,1",
    defaultButtons = "afdbc|iheg",
    titleImageMaterial = "gcp_map_kronos_zombies",
    solidPanels = 1,
}
local COLORS = {
    fill = 0x101118, frame = 0x5a5d66, frameFocus = 0xa47bff,
    buttonFrame = 0x383b41, buttonAccent = 0x4a4d55,
    glow = 0x6a2cff, bar = 0xa47bff, text = 0xd9dae0, textOn = 0xffffff,
    seq = { 166, 188, 197, 198, 140, 224, 233, 229, 168, 5, 199, 203, 213, 217, 228, 217, 34, 64, 238 },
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
    "logo", "titleimage", "back", "radio", "motd" }
local LOBBY_SECTIONS = { "card", "challenges", "party", "doublexp", "voice" }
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

    if type(s) == "string" and s:sub(1, 1) == "@" then
        local unpack = get(rawget(_G, "VegaEnhancements"), "unpackPos")
        local ok, plain = false, nil
        if type(unpack) == "function" then ok, plain = pcall(unpack, s) end
        s = ok and type(plain) == "string" and plain or ""
    end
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
    local plain = table.concat(out, "|")
    local pack = get(rawget(_G, "VegaEnhancements"), "packPos")
    if type(pack) == "function" then
        local ok, packed = pcall(pack, plain)
        if ok and type(packed) == "string" then return packed end
    end
    return plain
end
local BUTTON_POOL = {}
for _, m in ipairs(LAYOUT.modes) do BUTTON_POOL[#BUTTON_POOL + 1] = m end
for _, m in ipairs(LAYOUT.additional) do BUTTON_POOL[#BUTTON_POOL + 1] = m end
BUTTON_POOL[#BUTTON_POOL + 1] = { "OUTBREAK", "OUTBREAK" }
local OUTBREAK_SLOT = #BUTTON_POOL
local function hasOutbreak()
    local V = rawget(_G, "FateZMVariants")
    for _, v in ipairs(type(V) == "table" and V or {}) do
        if type(v) == "table" and v.kind == "outbreak" then return true end
    end
    return false
end
local function parseOrder(s)
    local lists, seen = { {}, {} }, {}
    if not hasOutbreak() then seen[OUTBREAK_SLOT] = true end
    if s == nil or s == "" then s = LAYOUT.defaultButtons end
    local col, add = tostring(s):match("^(%l*)|(%l*)$")
    for k, part in ipairs({ col or "", add or "" }) do
        for c in part:gmatch("%l") do
            local i = c:byte() - 96
            if BUTTON_POOL[i] and not seen[i] then seen[i] = true; table.insert(lists[k], i) end
        end
    end
    for i = 1, #BUTTON_POOL do
        if not seen[i] and i ~= OUTBREAK_SLOT then table.insert(lists[i <= #LAYOUT.modes and 1 or 2], i) end
    end
    if not seen[OUTBREAK_SLOT] then
        local list, at = lists[1], #lists[1] + 1
        for k = 1, 2 do
            for p, i in ipairs(lists[k]) do
                if BUTTON_POOL[i][2] == "CURSED" then list, at = lists[k], p + 1 end
            end
        end
        table.insert(list, at, OUTBREAK_SLOT)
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
    if not ok or type(r) ~= "table" then return end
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
    if key == "zmpos" or key == "zmalign" or key == "zmbg" or key == "zmlobbypos" or key == "zmconfirmpos5" or key == "zmconfirmpos6" or key == "zmmodepos" then return key end
    local mode = S.mode or "zm"
    if mode ~= "zm" and key:sub(1, 2) == "zm" then return mode .. key:sub(3) end
    return key
end
S.CHUNK_KEYS = { zmpos = true, zmmodepos = true, zmlobbypos = true, zmconfirmpos5 = true, zmconfirmpos6 = true }
function S.chunkName(i) return i == 0 and "kronos_bo6_zmb" or "kronos_bo6_zmb" .. i end
function S.chunksReady()
    local f = get(rawget(_G, "Dvar"), "GetDvarString")
    local hash = rawget(_G, "xhashdvar") or get(rawget(_G, "CLUA"), "PushXHashDvar")
    if type(f) ~= "function" or type(hash) ~= "function" then return false end
    local ok, v = pcall(function() return f(hash(S.chunkName(39))) end)
    return ok and v ~= nil
end
function S.chunkGet(key)
    local prefix = key .. "="
    for i = 0, 39 do
        for entry in readDvar(S.chunkName(i)):gmatch("[^;]+") do
            if entry:sub(1, #prefix) == prefix then return entry:sub(#prefix + 1) end
        end
    end
end
function S.chunkSet(key, value)
    if not S.chunksReady() then return false end
    local text = value ~= "" and (key .. "=" .. value .. ";") or ""
    if #text > 900 then return false end
    local chunks = {}
    for i = 0, 39 do
        local keep = {}
        for entry in readDvar(S.chunkName(i)):gmatch("[^;]+") do
            if entry:match("^([^=]*)=") ~= key then keep[#keep + 1] = entry .. ";" end
        end
        chunks[i] = table.concat(keep)
    end
    if text ~= "" then
        local c = 38
        while c > 0 and #chunks[c] + #text > 900 do c = c - 1 end
        if c == 0 then return false end
        chunks[c] = chunks[c] .. text
    end
    for i = 0, 39 do
        if readDvar(S.chunkName(i)) ~= chunks[i] and not writeDvar(S.chunkName(i), chunks[i]) then return false end
    end
    return true
end
function S.mainSet(key, value)
    local out = {}
    for entry in readDvar(STORE_DVAR):gmatch("[^;]+") do
        local k = entry:match("^([^=]*)=")
        if k and k ~= key then out[#out + 1] = entry end
    end
    if value ~= "" then if key == "vguidel" then table.insert(out, 1, key .. "=" .. value) else out[#out + 1] = key .. "=" .. value end end
    return writeDvar(STORE_DVAR, table.concat(out, ";") .. ";")
end
local function storeGet(key)
    key = modeStoreKey(key)
    if S.CHUNK_KEYS[key] then
        local v = S.chunkGet(key)
        if v ~= nil then return v end
    end
    local raw = readDvar(STORE_DVAR)
    if raw ~= S.storeRaw then
        local map = {}
        for entry in raw:gmatch("[^;]+") do
            local k, v = entry:match("^([^=]*)=(.*)$")
            if k and map[k] == nil then map[k] = v end
        end
        S.storeRaw, S.storeMap = raw, map
    end
    local v = S.storeMap[key]
    if S.CHUNK_KEYS[key] and v ~= nil and v ~= "" and S.chunkSet(key, v) then S.mainSet(key, "") end
    return v
end
S.storeGet = storeGet
local function storeSet(key, value)
    key = modeStoreKey(key)
    if S.CHUNK_KEYS[key] and S.chunkSet(key, value) then
        S.mainSet(key, "")
        return true
    end
    local out = {}
    for entry in readDvar(STORE_DVAR):gmatch("[^;]+") do
        local k = entry:match("^([^=]*)=")
        if k and k ~= key then out[#out + 1] = entry end
    end
    if value ~= "" then if key == "vguidel" then table.insert(out, 1, key .. "=" .. value) else out[#out + 1] = key .. "=" .. value end end
    return writeDvar(STORE_DVAR, table.concat(out, ";") .. ";")
end
S.storeSet = storeSet
function S.fmAllowed()
    local mask = tonumber((";" .. readDvar(STORE_DVAR)):match(";vegaenh=(%d+);"))
    return mask ~= nil and math.floor(mask / 1024) % 2 == 1
end
local function pos() S.pos = S.pos or parsePos(storeGet(POS_KEY)); return S.pos end
local LOBBY_KEY = "zmlobbypos"
local function parseLobbyPos(s)
    local p = {}
    for _, n in ipairs(LOBBY_SECTIONS) do p[n] = { dx = 0, dy = 0, on = true, s = 1, sy = 1 } end
    for n, dx, dy, on, pct, pcty in tostring(s or ""):gmatch("(%a+),(-?%d+),(-?%d+),(%d),?(%d*),?(%d*)") do
        if p[n] then
            local sx = (tonumber(pct) or 100) / 100
            p[n] = { dx = tonumber(dx), dy = tonumber(dy), on = on == "1", s = sx, sy = tonumber(pcty) and tonumber(pcty) / 100 or sx }
        end
    end
    return p
end
local function lobbyPosString(p)
    local out = {}
    for _, n in ipairs(LOBBY_SECTIONS) do
        local q = p[n]
        if q.dx ~= 0 or q.dy ~= 0 or not q.on or q.s ~= 1 or q.sy ~= 1 then
            local pct, pcty = math.floor(q.s * 100 + 0.5), math.floor(q.sy * 100 + 0.5)
            local size = pcty ~= pct and ("," .. pct .. "," .. pcty) or (pct ~= 100 and ("," .. pct) or "")
            out[#out + 1] = n .. "," .. math.floor(q.dx + 0.5) .. "," .. math.floor(q.dy + 0.5) .. "," .. (q.on and 1 or 0) .. size
        end
    end
    return table.concat(out, "|")
end
local function lobbyPos()
    if not S.lpos then S.lpos = parseLobbyPos(storeGet(LOBBY_KEY)) end
    return S.lpos
end
local function saveLobbyPos()
    local s = lobbyPosString(lobbyPos())
    S.lobbySaved = s
    return storeSet(LOBBY_KEY, s)
end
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
function S.wideExtra()
    local getRoot = get(rawget(_G, "Engine"), "GetLuiRoot")
    local ok, rw, rh = pcall(function() local r = getRoot(); return r:getWidth(), r:getHeight() end)
    if not ok or not tonumber(rw) or not tonumber(rh) or tonumber(rh) <= 0 then return 0 end
    return math.max(0, math.floor((tonumber(rw) * 1080 / tonumber(rh) - 1920) / 2))
end
local function rootSize()
    local getRoot = get(rawget(_G, "Engine"), "GetLuiRoot")
    local ok, rw, rh = pcall(function() local r = getRoot(); return r:getWidth(), r:getHeight() end)
    rw, rh = ok and tonumber(rw), ok and tonumber(rh)
    if not rw or not rh or rw <= 0 or rh <= 0 then return 1920, 1080 end
    return rw, rh
end
local function fitCover(e)
    local rw, rh = rootSize()
    if type(get(e, "scaleStretchAnchorToRoot")) == "function" and pcall(call, e, "scaleStretchAnchorToRoot") then
        local w = 1080 * rw / rh
        local x = math.max(0, math.ceil((1920 - w) / 2))
        local y = math.max(0, math.ceil((w * 9 / 16 - 1080) / 2))
        call(e, "SetAnchorsAndPosition", 0, 0, 0, 0, -x, x, -y, y)
        return
    end
    local a = rw / rh
    local cw
    if math.abs(rw - 1920) < 2 or math.abs(rh - 1080) < 2 then cw = math.max(1920, rw, rh * 16 / 9)
    else cw = math.max(1920, 1080 * a, 1920 * 16 / (9 * a)) end
    local x = math.ceil((cw - 1920) / 2)
    local y = math.ceil((cw * 9 / 16 - 1080) / 2)
    call(e, "SetAnchorsAndPosition", 0, 1, 0, 1, -x, 1920 + x, -y, 1080 + y)
end
S.covered = S.covered or setmetatable({}, { __mode = "k" })
function S.coverScreen(e)
    S.covered[e] = true
    fitCover(e)
end
function S.refitScreen()
    local rw, rh = rootSize()
    local key = rw .. "x" .. rh
    if S.screenKey == key then return false end
    S.screenKey = key
    for e in pairs(S.covered) do
        local ok, parent = pcall(call, e, "getParent")
        if ok and parent ~= nil then pcall(fitCover, e) else S.covered[e] = nil end
    end
    return true
end
local function dispose(e)
    if e == nil then return end
    if S.images then S.images[e] = nil end
    S.covered[e] = nil
    pcall(call, e, "closeTree")
    pcall(call, e, "RemoveFromParent")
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
            if okId and id ~= nil and (id == name or id == hashed or (type(id) ~= "string" and tostring(id) == name)) then return child end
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
local function placeChallenges(challenges, P, base)
    if challenges == nil then return end
    local c, p = base or LAYOUT.challenges, (P or pos()).challenges
    local bx, by = tonumber(c.x or c[1]) or 1408, tonumber(c.y or c[2]) or 505
    local scale = tonumber(c.scale) or 0
    local w, h = tonumber(c[3]) or 424, tonumber(c[4]) or 360
    local s, sy = (1 + scale) * p.s, (1 + scale) * p.sy
    local push = partyPush("challenges", bx + p.dx, by + p.dy, w * s)
    local cx, cy = bx + p.dx + w * s / 2, by + p.dy + push + h * sy / 2
    call(challenges, "SetAnchorsAndPosition", 0, 1, 0, 1, cx - w / 2, cx + w / 2, cy - h / 2, cy + h / 2)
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
end
local function styledButton(parent, name, x, y, textAlign, small, forceW, forceH)
    local h, size = forceH or (small and 26 or LAYOUT.h), small and 15 or LAYOUT.textSize
    local w = forceW or (math.floor(#name * size * 0.62) + 36)
    local b = newEl("UIButton")
    b.vegaStyledButton = true
    place(b, x, y, w, h)
    call(b, "SetHandleMouse", true)
    call(b, "SetFocusable", true)
    local e = { element = b, x = x, y = y, w = w, h = h }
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
        S.setImage(image, "mcbutton")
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
BUTTON_STYLES.xmas = { label = "CHRISTMAS", order = 13, paint = function(e, s)
    local parts = s.parts(function(b, w, h)
        local sc = math.max(0.6, math.min(h, 40) / 25)
        local c, t = math.floor(10 * sc + 0.5), math.floor(5 * sc + 0.5)
        local want = math.max(1, (w - 2 * c) / (8 * sc))
        local n = 1
        for _, k in ipairs({ 1, 2, 3, 4, 6, 8, 11, 16, 22, 32, 45, 64 }) do
            if math.abs(math.log(k / want)) < math.abs(math.log(n / want)) then n = k end
        end
        local list = {}
        for _, p in ipairs({
            { "c", t, t, w - 2 * t, h - 2 * t },
            { "l", 0, t, t, h - 2 * t }, { "r", w - t, t, t, h - 2 * t },
            { "t" .. n, c, 0, w - 2 * c, t }, { "b" .. n, c, h - t, w - 2 * c, t },
            { "tl", 0, 0, c, t }, { "tr", w - c, 0, c, t },
            { "bl", 0, h - t, c, t }, { "br", w - c, h - t, c, t } }) do
            local image = newEl("UIImage")
            place(image, p[2], p[3], math.max(1, p[4]), math.max(1, p[5]))
            if p[1] ~= "c" then S.setImage(image, "vega_xmasbtn_" .. p[1]) end
            call(image, "SetHandleMouse", false)
            call(image, "addElementBefore", e.anchor or e.text)
            list[#list + 1] = image
        end
        return list
    end)
    for i, part in ipairs(parts) do
        call(part, "SetAlpha", i == 1 and (s.focused and 0.95 or 0.8) or 1)
        if i == 1 then call(part, "SetRGB", s.focused and 0xd02311 or (s.on and 0xbb1f0f or 0x931810))
        else call(part, "SetRGB", s.focused and 0xffffff or (s.on and 0xe6e6e6 or 0xb4b4b4)) end
    end
    call(e.text, "SetRGB", s.focused and 0xffffff or (s.on and 0xfff2c8 or 0xf0f0f0))
end }
BUTTON_STYLES.eternal = { label = "ETERNAL", order = 14, paint = function(e, s)
    local parts = s.parts(function(b, w, h)
        local k = math.max(0.12, math.min(h, 40) / 160)
        local o, c = math.floor(24 * k + 0.5), math.floor(80 * k + 0.5)
        local x0, y0, x1, y1 = -o, -o, w + o, h + o
        local list = {}
        local fill = newEl("UIImage")
        place(fill, 0, 0, w, h)
        call(fill, "SetRGB", 0x0c0618)
        call(fill, "SetHandleMouse", false)
        call(fill, "addElementBefore", e.anchor or e.text)
        list[1] = fill
        for _, p in ipairs({
            { "l", x0, y0 + c, c, y1 - y0 - 2 * c }, { "r", x1 - c, y0 + c, c, y1 - y0 - 2 * c },
            { "t", x0 + c, y0, x1 - x0 - 2 * c, c }, { "b", x0 + c, y1 - c, x1 - x0 - 2 * c, c },
            { "tl", x0, y0, c, c }, { "tr", x1 - c, y0, c, c },
            { "bl", x0, y1 - c, c, c }, { "br", x1 - c, y1 - c, c, c } }) do
            local image = newEl("UIImage")
            place(image, p[2], p[3], math.max(1, p[4]), math.max(1, p[5]))
            S.setImage(image, "vega_eternalbtn_" .. p[1])
            call(image, "SetHandleMouse", false)
            call(image, "addElementBefore", e.anchor or e.text)
            list[#list + 1] = image
        end
        return list
    end)
    for i, part in ipairs(parts) do
        call(part, "SetAlpha", i == 1 and (s.focused and 0.7 or 0.5) or 1)
        if i > 1 then call(part, "SetRGB", s.focused and 0xffffff or (s.on and 0xe0e0e0 or 0xa8a8a8)) end
    end
    call(e.text, "SetRGB", s.focused and 0xffffff or (s.on and 0xe8dcff or 0xd8d8d8))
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
    S.setImage(r, which)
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
BUTTON_STYLES.gradient = { label = "GRADIENT", order = 6, hidden = true, paint = function(e, s) return BUTTON_STYLES.vega.paint(e, s) end }
BUTTON_STYLES.waw = { label = "WORLD AT WAR", order = 10, hidden = true, paint = function(e, s) return BUTTON_STYLES.vega.paint(e, s) end }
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
BUTTON_STYLES.bo3 = { label = "BLACK OPS III", order = 11, paint = function(e, s)
    local HAZE = { { 10, 0.05 }, { 7, 0.07 }, { 4, 0.1 }, { 2, 0.16 } }
    local name = e.name or ""
    local textRect = e.textRect or { 0, 0, e.w, s.h }
    local fontSize = (e.textSize or LAYOUT.textSize) * (tonumber(rawget(_G, "_PT")) or 1)
    local estimate = math.ceil(#name * fontSize * 0.62)
    local plateW = math.max(e.w + 12, textRect[1] + math.max(textRect[3], estimate) + 16)
    local old = e.parts.bo3
    if old and (old.name ~= name or old.width ~= e.w or old.plateW ~= plateW or old.height ~= s.h) then
        for _, part in ipairs(old) do
            pcall(call, part, "SetAlpha", 0)
            dispose(part)
        end
        e.parts.bo3 = nil
    end
    local building
    local okParts, p = pcall(s.parts, function(_, _, h)
        local y, ph = 4, h - 8
        if e.x ~= nil then

            place(e.element, e.x, e.y, plateW, h)
            e.bo3Resized = true
        end
        local list = { haze = {}, rim = {}, name = name, width = e.w, plateW = plateW, height = h }
        building = list
        for _, r in ipairs(HAZE) do
            local part = under(e, -r[1], y - r[1], plateW + 2 * r[1], ph + 2 * r[1])
            list.haze[#list.haze + 1] = part
            list[#list + 1] = part
        end
        list.plate = under(e, 0, y, plateW, ph)
        list[#list + 1] = list.plate
        local okHot, hot = pcall(fadeImage, e, "vega_btn_fade_both", 2, y + 2, plateW - 4, ph - 4)
        if okHot and hot then
            list.hot = hot
            list[#list + 1] = hot
        end
        for _, r in ipairs({ { 0, y, plateW, 2 }, { 0, y + ph - 2, plateW, 2 }, { 0, y, 2, ph }, { plateW - 2, y, 2, ph } }) do
            local part = under(e, r[1], r[2], r[3], r[4])
            list.rim[#list.rim + 1] = part
            list[#list + 1] = part
        end
        return list
    end)
    if not okParts then
        for _, part in ipairs(building or {}) do dispose(part) end
        error(p, 0)
    end
    local f = s.focused
    for i, part in ipairs(p.haze) do call(part, "SetRGB", 0xd8143a); call(part, "SetAlpha", f and HAZE[i][2] or 0) end
    call(p.plate, "SetRGB", f and 0xfe5a2a or (s.on and 0x3a1a10 or 0x000000))
    call(p.plate, "SetAlpha", f and 1 or (s.on and 0.55 or 0.22))
    if p.hot then call(p.hot, "SetRGB", 0xffa040); call(p.hot, "SetAlpha", f and 0.55 or 0) end
    for _, part in ipairs(p.rim) do call(part, "SetRGB", 0xf21119); call(part, "SetAlpha", f and 0.8 or 0) end
    call(e.text, "SetRGB", f and 0xc8141e or (s.on and 0xffb48a or 0xeceef2))
end }
do
    local function read(fn, ...)
        if type(fn) ~= "function" then return nil end
        local ok, value = pcall(fn, ...)
        if ok then return value end
        return nil
    end
    local function profileMethod(object, name, hex)
        local method = get(object, name)
        if type(method) == "function" then return method end
        local hash = read(get(rawget(_G, "KRONOS"), "H"), hex)
        if hash ~= nil then return get(object, hash) end
    end
    local function hudLook(e)
        local engine, editor, options = rawget(_G, "Engine"), rawget(_G, "HUDEDITOR"), rawget(_G, "OPTIONS")
        local ctrl = tonumber(e.controller or get(e.button, "controllerIndex"))
            or tonumber((get(editor, "controllerIndex")))
            or tonumber(read(get(engine, "GetFirstActiveController"))) or 0
        local modeProfile = profileMethod(options, "getmodespecificprofiledata", "08b03778e36f133d")
        local split = read(profileMethod(editor, "usemodesplitsettings", "1765ff8e158f7308"))
        local profile = profileMethod(engine, "GetProfileData", "47b17d94988fd5d0")
        local id, source
        if split ~= false and split ~= 0 then

            source = "appliedhudthemeid_zm"
            if S.mode == "zm" then
                id = tonumber(read(modeProfile, ctrl, "appliedhudthemeid", false, true))
                if id and id > 1 then source = "appliedhudthemeid/mode" end
            end
            if not id or id <= 1 then id = tonumber(read(profile, "appliedhudthemeid_zm", ctrl)) end
        end
        if (split == false or split == 0) or (split == nil and (not id or id <= 1)) then
            id, source = tonumber(read(profile, "appliedhudthemeid_mp", ctrl)), "appliedhudthemeid_mp"
        end

        if e and e.hudThemeOverride then id, source = e.hudThemeOverride, "element" end
        local bundle

        if e and e.hudThemeBundle then bundle = e.hudThemeBundle
        elseif id and id > 1 then bundle = read(get(editor, "gethudthemebundlebyid"), id) end
        return bundle, id, source, ctrl
    end

    S.resolveHudTheme = hudLook

    local function toRGB(v)
        if type(v) == "table" and type(get(v, "GetValue")) == "function" then v = read(get(v, "GetValue"), v, 0) end
        local colorApi = rawget(_G, "Color")
        if type(v) == "number" then

            local t = read(get(colorApi, "IntToRGB"), v)
            if type(t) == "table" then v = t
            else return v >= 0 and v <= 0xffffff and math.floor(v) or nil end
        end
        if type(v) == "string" and v ~= "" then
            local n = read(get(colorApi, "HDRColorToInt"), v)
            if type(n) == "number" then return toRGB(n) end
            v = read(get(colorApi, "HDRColorToTable"), v)
        end
        if type(v) == "table" then
            local r, g, b = tonumber(get(v, "r") or v[1]), tonumber(get(v, "g") or v[2]), tonumber(get(v, "b") or v[3])
            if r and g and b then
                local scale = (r <= 1 and g <= 1 and b <= 1) and 255 or 1
                local function c(x) return math.max(0, math.min(255, math.floor(x * scale + 0.5))) end
                return c(r) * 65536 + c(g) * 256 + c(b)
            end
        end
    end
    local function nearWhite(rgb) return math.floor(rgb / 65536) % 256 > 215 and math.floor(rgb / 256) % 256 > 215 and rgb % 256 > 215 end

    local function vivid(rgb)
        local r, g, b = math.floor(rgb / 65536) % 256, math.floor(rgb / 256) % 256, rgb % 256
        local hi, lo = math.max(r, g, b), math.min(r, g, b)
        if hi == 0 or hi == lo then return rgb end
        local sat = math.max((hi - lo) / hi, 0.55)
        local function c(x) return math.floor(255 * (1 - sat * (hi - x) / (hi - lo)) + 0.5) end
        return c(r) * 65536 + c(g) * 256 + c(b)
    end

    local function themeTextColor(bundle, ctrl, fallback, skipProfile)
        local options = rawget(_G, "OPTIONS")
        local modeProfile = profileMethod(options, "getmodespecificprofiledata", "08b03778e36f133d")
        local raw = { not skipProfile and read(modeProfile, ctrl, "themeHueShift", false, true) or nil, get(bundle, "hue_shift_target_color"), get(bundle, "hud_text_color_override") }
        local rgb
        for i = 1, 3 do
            local c = toRGB(raw[i])
            if c and not nearWhite(c) then rgb = c; break end
        end

        if not rgb then rgb = (type(fallback) == "number" and not nearWhite(fallback)) and fallback or 0xffc83d end
        return vivid(rgb)
    end
    local textCache = {}
    local function cachedTextColor(bundle, ctrl, fallback, skipProfile)
        local key = tostring(bundle) .. "|" .. tostring(ctrl) .. "|" .. tostring(fallback) .. "|" .. tostring(skipProfile)
        local millis = get(rawget(_G, "Engine"), "GetMilliseconds")
        local now = type(millis) == "function" and safe(millis)() or 0
        local hit = textCache[key]
        if hit and type(now) == "number" and now - hit[2] < 1000 then return hit[1] end
        local rgb = themeTextColor(bundle, ctrl, fallback, skipProfile)
        textCache[key] = { rgb, type(now) == "number" and now or 0 }
        return rgb
    end

    local function paintHudFrame(e, s, shared, image, overlay)
        local cached = e.parts.hud
        if cached and cached.builder ~= shared.buildHudFrame then
            for _, part in ipairs(cached) do
                pcall(call, part, "SetAlpha", 0)
                dispose(part)
            end
            e.parts.hud = nil
        end
        local parts = s.parts(function(_, w, h)
            local built = shared.buildHudFrame(e.element, w, h, 4, e.anchor or e.text)
            built.builder = shared.buildHudFrame
            S.trackImage(built[1], built)
            return built
        end)
        local painted, appliedImage = shared.paintHudFrame(parts, image, s.focused, true, overlay)
        if not painted then return false end
        call(e.fill, "SetAlpha", 0)
        call(e.bar, "SetAlpha", 0)
        call(e.glow, "SetAlpha", 0)
        for _, edge in ipairs(e.frame) do call(edge, "SetAlpha", 0) end

        call(e.text, "SetRGB", s.focused and (s.themeText or 0xffffff) or (s.on and 0xeceef2 or 0xc6cad1))
        return true, appliedImage
    end

    BUTTON_STYLES.native_hud = { label = "NATIVE HUD", order = 12, paint = function(e, s)
        local millis = get(rawget(_G, "Engine"), "GetMilliseconds")
        local now = type(millis) == "function" and safe(millis)() or 0
        local lookKey = tostring(e.hudThemeOverride) .. "|" .. tostring(e.hudThemeBundle)
        S.hudLookCache = S.hudLookCache or {}
        local hit = S.hudLookCache[lookKey]
        local resolved, bundle, ctrl
        if hit and type(now) == "number" and now - hit.t < 1000 then
            resolved, bundle, ctrl = true, hit.bundle, hit.ctrl
        else
            local okL, b, _, _, c = pcall(hudLook, e)
            resolved, bundle, ctrl = okL, b, c
            if okL then S.hudLookCache[lookKey] = { t = type(now) == "number" and now or 0, bundle = b, ctrl = c } end
        end
        local shared = rawget(_G, "VegaEnhancements")
        local painted = false
        if resolved and type(shared) == "table" and shared.enabled and type(shared.hudFrameAsset) == "function"
            and type(shared.buildHudFrame) == "function" and type(shared.paintHudFrame) == "function" then
            local ok, image, _, overlay = pcall(shared.hudFrameAsset, ctrl, bundle, false)
            local okC, themeText = pcall(cachedTextColor, bundle, ctrl, s.color, e.hudThemeOverride ~= nil)
            s.themeText = okC and themeText or nil
            if ok then
                local okPaint, result = pcall(paintHudFrame, e, s, shared, image, overlay)
                painted = okPaint and result == true
            end
        end
        local ok = true
        if not painted then

            for _, part in ipairs(e.parts.hud or {}) do pcall(call, part, "SetAlpha", 0); pcall(function() part._vegaHudValues = nil end) end
            ok = pcall(BUTTON_STYLES.vega.paint, e, s)
        end
        return ok
    end }

    function S.ensureHudThemeStyles()
        if S.hudThemeStylesReady then return end
        local utils, engine = rawget(_G, "GAMEMODE_SCRIPTBUNDLE_UTILS"), rawget(_G, "Engine")
        local list = read(get(utils, "gethudthemelist"))
        if type(list) ~= "table" or #list < 2 then return end
        S.hudThemeStylesReady = true
        for n = 2, #list do
            local name
            local okB, bundle = pcall(read, get(engine, "GetScriptBundle"), get(list[n], "hud_theme"))
            local raw = okB and get(bundle, "name")
            if type(raw) == "string" and raw ~= "" then
                local localized = read(get(engine, "Localize"), raw)
                name = (type(localized) == "string" and localized ~= "" and localized or raw):upper()
            end
            local themeId, themeRef, themeBundle = n, get(list[n], "hud_theme"), okB and bundle or nil
            BUTTON_STYLES["hud_" .. n] = { label = "HUD: " .. (name or ("THEME " .. n)), order = 500 + n,
                hudTheme = n, paint = function(e, st)
                    if themeBundle == nil then themeBundle = read(get(engine, "GetScriptBundle"), themeRef) end
                    e.hudThemeOverride, e.hudThemeBundle = themeId, themeBundle
                    local ok, result = pcall(BUTTON_STYLES.native_hud.paint, e, st)
                    e.hudThemeOverride, e.hudThemeBundle = nil, nil
                    if not ok then error(result, 0) end
                    return result
                end }
        end
    end
end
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
local PROFILE_THEME_TEST = true
local PROFILE_THEME_KEY = "codcaster_seriesscore_override_team2"
local function profileFn(name, hex)
    local engine = rawget(_G, "Engine")
    local f = get(engine, name)
    local hash = get(rawget(_G, "KRONOS"), "H")
    if type(f) ~= "function" and type(hash) == "function" then f = get(engine, hash(hex)) end
    return type(f) == "function" and f or nil
end
local function themeCode(id)
    if id == "auto" then return 1 end
    local n = type(id) == "string" and tonumber(id:match("^hud_(%d+)$"))
    if n then return 100 + n end
    local st = BUTTON_STYLES[id]
    return st and st.order and st.order < 99 and st.order + 1 or 0
end
local function themeFromCode(code)
    code = tonumber(code) or 0
    if code == 1 then return "auto" end
    if code > 100 then return "hud_" .. (code - 100) end
    for id, st in pairs(BUTTON_STYLES) do if type(st) == "table" and st.order == code - 1 then return id end end
end
function S.profileThemeGet()
    if not PROFILE_THEME_TEST then return nil end
    local f = profileFn("GetProfileData", "47b17d94988fd5d0")
    if not f then return nil end
    local ok, v = pcall(f, PROFILE_THEME_KEY, 0)
    return ok and themeFromCode(v) or nil
end
function S.profileThemeSet(id)
    local set = profileFn("SetProfileData", "19694388d6dac134")
    if not set then return end
    local code = PROFILE_THEME_TEST and themeCode(id) or nil
    if code == nil then
        local def = profileFn("GetProfileDataDefaultValue", "3f53c8f5d09c73f2")
        local ok, d = false, 0
        if def then ok, d = pcall(def, PROFILE_THEME_KEY, 0) end
        code = ok and tonumber(d) or 0
    end
    local read = profileFn("GetProfileData", "47b17d94988fd5d0")
    if read then
        local ok, cur = pcall(read, PROFILE_THEME_KEY, 0)
        if ok and tonumber(cur) == code then return end
    end
    pcall(set, PROFILE_THEME_KEY, code, 0)
    local write = profileFn("WriteProfile", "f88728d1cbb1ee09")
    if write then pcall(write, 0) end
end
local function buttonStyleChoice()
    if S.btnStyleChoice == nil then
        local saved = S.storeGet("btnstyle")
        if saved or not PROFILE_THEME_TEST then pcall(S.profileThemeSet, saved) end
        S.btnStyleChoice = saved or S.profileThemeGet() or "xmas"
    end
    if not BUTTON_STYLES[S.btnStyleChoice] and S.btnStyleChoice:match("^hud_%d+$") and S.ensureHudThemeStyles then
        pcall(S.ensureHudThemeStyles)
    end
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
    if choice == "auto" and not preset and not BUTTON_STYLES.hud_2 and S.ensureHudThemeStyles then pcall(S.ensureHudThemeStyles) end
    local id = choice ~= "auto" and choice or (preset and preset.kind) or (BUTTON_STYLES.hud_2 and "hud_2") or "brackets"
    return id, (preset and preset.kind == id) and preset.color or nil
end
local function buttonStyleIds()

    if S.ensureHudThemeStyles then pcall(S.ensureHudThemeStyles) end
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
local function elementStyleIds() return buttonStyleIds() end
S.elementStyleIds = elementStyleIds
local function pickableStyleIds()
    local out = {}
    for _, id in ipairs(buttonStyleIds()) do if not BUTTON_STYLES[id].hidden then out[#out + 1] = id end end
    return out
end
S.pickableStyleIds = pickableStyleIds

local EL64 = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_!"
local function elementTag(name)
    local h = 0
    for i = 1, #name do h = (h * 31 + name:byte(i)) % 4096 end
    local a, b = math.floor(h / 64) + 1, h % 64 + 1
    return EL64:sub(a, a) .. EL64:sub(b, b)
end

function S.elementStyles()

    if S.elStyleMap and (S.elStyleSkip or 0) > 0 then S.elStyleSkip = S.elStyleSkip - 1; return S.elStyleMap end
    S.elStyleSkip = 30
    local raw = storeGet("zmbst") or ""
    local ids = elementStyleIds()
    if S.elStyleRaw == raw and S.elStyleIds == #ids and S.elStyleMap then return S.elStyleMap end
    local map = {}
    for i = 1, #raw - 2, 3 do
        local id = ids[EL64:find(raw:sub(i + 2, i + 2), 1, true) or 0]
        if id then map[raw:sub(i, i + 1)] = id end
    end
    S.elStyleRaw, S.elStyleIds, S.elStyleMap = raw, #ids, map
    return map
end

function S.setElementStyle(name, id)
    local tag, cur, out = elementTag(name), storeGet("zmbst") or "", {}
    for i = 1, #cur - 2, 3 do if cur:sub(i, i + 1) ~= tag then out[#out + 1] = cur:sub(i, i + 2) end end
    if id then
        for i, x in ipairs(elementStyleIds()) do if x == id and i <= #EL64 then out[#out + 1] = tag .. EL64:sub(i, i) end end
    end
    storeSet("zmbst", table.concat(out))
    S.elStyleMap = nil
end

S.panelStyleKeys = { namergb = { styleKey = "PLAYER NAME", panelKey = "namergb" },
    gumrgb = { styleKey = "GOBBLEGUM PACK", panelKey = "gumrgb" },
    radio = { styleKey = "PEEK F.M.", panelKey = "radio" },
    challenges = { styleKey = "CAMO / CHALLENGES", panelKey = "challenges" },
    motd = { styleKey = "MESSAGE OF THE DAY", panelKey = "motd" } }

function S.elementStyleOf(e)
    if not e then return nil end
    e.styleTag = e.styleTag or elementTag(e.styleKey or e.name or "")
    local id = S.elementStyles()[e.styleTag]
    return BUTTON_STYLES[id] and id or nil
end
local function paintButton(e, focused, on, colorOverride, cheap, forceId)
    local id, color
    if forceId then
        id = forceId
    else
        id, color = activeButtonStyle()
    end
    local chosen = BUTTON_STYLES[id]
    if type(chosen) ~= "table" or type(chosen.paint) ~= "function" or chosen.failed or (e.badStyle and e.badStyle[id]) then id = "vega" end
    color = colorOverride or color
    local h = e.h or LAYOUT.h
    local sig = tostring(id) .. "|" .. tostring(focused) .. "|" .. tostring(on) .. "|" .. tostring(color) .. "|" .. tostring(h) .. "|" .. tostring(e.w)
    if id == "bo3" then sig = sig .. "|" .. (e.name or "") end

    local hudLike = id == "native_hud" or (BUTTON_STYLES[id] and BUTTON_STYLES[id].hudTheme ~= nil)
    if hudLike then
        local shared = rawget(_G, "VegaEnhancements")

        local millis = get(rawget(_G, "Engine"), "GetMilliseconds")
        local now = type(millis) == "function" and safe(millis)()
        sig = sig .. "|" .. tostring(type(shared) == "table" and shared.paintHudFrame)
            .. "|" .. tostring(type(now) == "number" and math.floor(now / 500))
    end
    if (cheap or hudLike) and e.paintSig == sig
        and not (BUTTON_STYLES[id] and BUTTON_STYLES[id].animated) then return end
    e.paintSig = sig
    local partKey = hudLike and "hud" or id
    if e.styleId ~= id and hudLike and e.styleHud then
        e.styleId = id
    elseif e.styleId ~= id then
        if e.bo3Resized then
            pcall(place, e.element, e.x, e.y, e.w, h)
            e.bo3Resized = nil
        end
        call(e.fill, "SetAlpha", 0); call(e.bar, "SetAlpha", 0); call(e.glow, "SetAlpha", 0)
        for _, edge in ipairs(e.frame) do call(edge, "SetAlpha", 0) end
        for _, list in pairs(e.parts or {}) do for _, part in ipairs(list) do call(part, "SetAlpha", 0); dispose(part) end end
        e.parts = {}
        e.styleId, e.styleHud = id, hudLike
    end
    e.parts = e.parts or {}
    local ok, painted = pcall(BUTTON_STYLES[id].paint, e, { focused = focused, on = on, color = color, colors = COLORS, h = h,
        parts = function(build)
            if not e.parts[partKey] then e.parts[partKey] = build(e.element, e.w, h) or {} end
            return e.parts[partKey]
        end })
    if hudLike and (not ok or painted == false) then
        return false
    elseif not ok and id == "bo3" then
        e.paintSig = nil
    elseif not ok and id ~= "vega" then
        e.badStyle = e.badStyle or {}
        e.badStyle[id] = true
        e.paintSig = nil
        return paintButton(e, focused, on, colorOverride, cheap, "vega")
    end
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
    for _, list in pairs(e.parts or {}) do for _, part in ipairs(list) do call(part, "SetAlpha", 0); dispose(part) end end
    dispose(e.element)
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

local function pageBackPosition(menu)

    for _, id in ipairs({ "back", "BackButton", "backbutton", "buttonBack" }) do
        local back = findById(menu, id)
        if back then
            local parent = call(back, "getParent")
            if parent == menu then
                local ok, l, t, r, b = pcall(function() return back:getLocalRect() end)
                if ok and type(l) == "number" and type(b) == "number" then return l, b + 8 end
            end
        end
    end
    return 42, 78
end

local pageThemeTargets
do
    local TARGET_KEYS = { "TileButtonBase", "ButtonBacker", "GlowButtonEffects" }
    local function plainHit(child)
        for i = 1, 3 do if child[TARGET_KEYS[i]] ~= nil then return true end end
        return child.vegaPageThemeTarget == true
    end
    local function hashedHit(child)
        for i = 1, 3 do
            local h = hashed(TARGET_KEYS[i])
            if h and child[h] ~= nil then return true end
        end
        local h = hashed("vegaPageThemeTarget")
        return h and child[h] == true or false
    end
    local function isTarget(child)
        local ok, hit = pcall(plainHit, child)
        if ok and hit then return true end
        if type(H) ~= "function" then return false end
        ok, hit = pcall(hashedHit, child)
        return ok and hit == true
    end
    pageThemeTargets = function(menu)
        local targets, seen = {}, {}
        local function walk(el, depth)
            local child = call(el, "getFirstChild")
            while child ~= nil do
                if isTarget(child) then
                    if not seen[child] then seen[child] = true; targets[#targets + 1] = child end
                elseif depth < 12 then walk(child, depth + 1) end
                child = call(child, "getNextSibling")
            end
        end
        walk(menu, 1)
        return targets
    end
end
local function confirmWidgetStyleKey(target)
    local id = get(target, "id")
    return "CONFIRM_LOADOUT_" .. (id ~= nil and tostring(id) or "WIDGET")
end

local PAGE_TEXTS = { { "Label" }, { "name" }, { "packname" }, { "slotName" }, { "slotName", "name" }, { "slotName", "slotName" }, { "vegaPageThemeText" } }
local function pageThemePanel(source, w, h)

    local ok, l, t, r, b
    if not w then ok, l, t, r, b = pcall(function() return source:getLocalRect() end) end
    if ok and type(l) == "number" and type(b) == "number" and r - l > 4 and b - t > 4 then w, h = r - l, b - t end
    if not w then
        local okA, a = pcall(function() return source:GetAnchorsAndPosition() end)
        if okA and type(a) == "table" and tonumber(a.right) and tonumber(a.bottom) and a.right - a.left > 4 and a.bottom - a.top > 4 then
            w, h = a.right - a.left, a.bottom - a.top
        end
    end
    if not w then
        return
    end
    local layer = newEl("UIElement")
    if not layer then return end
    layer.id = "VegaPageThemePanel"
    call(layer, "SetHandleMouse", false)

    call(layer, "SetAnchorsAndPosition", 0, 0, 0, 0, 0, 0, 0, 0)
    local first = call(source, "getFirstChild")
    if first then call(layer, "addElementBefore", first) else call(source, "addElement", layer) end
    local e = newPanel(layer, source, w, h, {})

    e.texts = function()
        local out = {}
        for _, t in ipairs(textsOf(source, PAGE_TEXTS)) do
            if get(t.el, "setText") ~= nil then out[#out + 1] = t end
        end
        return out
    end

    e.glow = box(layer, -5, -5, e.w + 10, e.h + 10, COLORS.glow, 0)
    e.fill = box(layer, 0, 0, e.w, e.h, COLORS.fill, 0.72)
    e.bar = box(layer, 0, 0, 3, e.h, COLORS.bar, 0)
    e.frame = frame(layer, e.w, e.h, COLORS.buttonFrame)
    e.frame[#e.frame + 1] = box(layer, 0, 0, math.min(40, e.w), 3, COLORS.buttonAccent, 1)
    return e
end

local PAGE_NATIVE_PARTS = { "TileButtonBase", "tilebuttonbaseminimal", "TileButtonBorder", "topbackergradient",
    "ButtonBacker", "buttonbackerspecialty", "borderspecialty", "exborder", "GlowButtonEffects", "BorderTop" }
local function pageNativeLook(e, on)
    for _, id in ipairs(PAGE_NATIVE_PARTS) do pcall(call, get(e.button, id), "SetAlpha", on and 1 or 0, 0) end
    local customParts = get(e.button, "vegaPageThemeParts")
    if type(customParts) == "table" then for _, part in ipairs(customParts) do pcall(call, part, "SetAlpha", on and 1 or 0) end end
end

local function hidePageNativeParts(panel)
    local visibility = panel.nativeVisibility or {}
    panel.nativeVisibility = visibility
    local function hide(part)
        if part == nil then return end
        if visibility[part] == nil then
            local ok, visible = pcall(call, part, "IsVisible")
            if not ok or type(visible) ~= "boolean" then return end
            visibility[part] = visible
        end

        pcall(call, part, "SetVisible", false)
    end
    local button, found = panel.button, {}
    pcall(function()
        for i, id in ipairs(PAGE_NATIVE_PARTS) do found[i] = button[id] end
    end)
    if type(H) == "function" then
        pcall(function()
            for i, id in ipairs(PAGE_NATIVE_PARTS) do
                if found[i] == nil then
                    local h = hashed(id)
                    if h then found[i] = button[h] end
                end
            end
        end)
    end
    for i = 1, #PAGE_NATIVE_PARTS do hide(found[i]) end
    for _, part in ipairs(panel.extraNativeParts or {}) do hide(part) end
    local customParts = get(panel.button, "vegaPageThemeParts")
    if type(customParts) == "table" then for _, part in ipairs(customParts) do hide(part) end end
end

local function restorePageNativeParts(panel)
    call(panel.element, "SetAlpha", 0)
    for part, visible in pairs(panel.nativeVisibility) do pcall(call, part, "SetVisible", visible) end
    panel.nativeVisibility = nil
    local restoreText = get(panel.button, "vegaPageThemeRestoreText")
    for _, t in ipairs(panel.texts()) do
        if type(restoreText) == "function" then
            pcall(nativeShadow, t)
            pcall(restoreText, t.el)
        else
            pcall(nativeText, t)
        end
    end
end

local PAGE_THEME_ON = "\226\156\147"
local function panelFocus(id)
    local st = BUTTON_STYLES[id]
    return type(st) == "table" and st.panelFocused == true
end

local function pagePanelFor(target, w, h)
    local panel = get(target, "vegaPagePanel")
    if type(panel) == "table" then
        if call(panel.element, "getParent") == target then return panel end
        pcall(call, panel.element, "closeTree")
    end
    panel = pageThemePanel(target, w, h)
    if panel then pcall(function() target.vegaPagePanel = panel end) end
    return panel
end

function S.paintModButton(target, focused, on, w, h)
    if not S.enabled then return false end
    local id, color = activeButtonStyle()
    if not BUTTON_STYLES[id] then return false end
    local panel = pagePanelFor(target, w, h)
    if not panel then return false end
    if panel.modStyle ~= id or panel.modColor ~= color or panel.modFocus ~= focused or panel.modOn ~= on then
        if paintButton(panel, focused, on, color, false, id) == false then
            call(panel.element, "SetAlpha", 0)
            if panel.modStyle then pageNativeLook(panel, true) end
            panel.modStyle = nil
            return false
        end
        call(panel.element, "SetAlpha", 1)
        if panel.styleId ~= id or not BUTTON_STYLES[id] then return false end
        panel.modStyle, panel.modColor, panel.modFocus, panel.modOn = id, color, focused, on
        pageNativeLook(panel, false)
    end
    return true
end

function S.modThemePanel(parent, x, y, w, h, focused, parts)
    if not S.enabled then return nil end
    local target = newEl("UIElement")
    if not target then return nil end
    place(target, x, y, w, h)
    call(target, "SetHandleMouse", false)
    call(target, "setFocusable", false)
    call(parent, "addElement", target)
    target.vegaPageThemeParts = parts
    local style = activeButtonStyle()
    if S.paintModButton(target, focused or panelFocus(style), true, w, h) then return target end
    call(target, "closeTree")
end

function S.themeMenuButtons(menu, controller, scope)
    if get(menu, "vegaMenuButtonTheme") then return end
    menu.vegaMenuButtonTheme = true
    local extraChrome = { "PrimaryButtonBacker", "LineGlow", "GlowButtonBacker",
        "glowbuttonbacker", "ButtonGlow", "LoadoutButtonBacker", "loadoutbuttonbacker" }
    local function chromeFor(button)
        local parts = {}
        for _, id in ipairs(extraChrome) do
            local part = get(button, id)
            if part ~= nil and type((get(part, "SetVisible"))) == "function" then parts[#parts + 1] = part end
        end
        return parts
    end
    local panels, scanIn, seenOpen = {}, 0, false
    local scanGeneration = 0
    local function ours(child) return child.vegaStyledButton or child.vegaNativeButtonLayer end
    local function walk(parent)
        local child = call(parent, "getFirstChild")
        while child do
            local okO, own = pcall(ours, child)
            if not (okO and own) then
                local isButton = type((get(child, "SetButtonDisabled"))) == "function"
                if isButton or call(child, "IsFocusable") == true then
                    local panel = panels[child]
                    if not panel and get(child, "vegaPagePanel") == nil then
                        local chrome = chromeFor(child)
                        local stockBacker = get(child, "TileButtonBase") or get(child, "tilebuttonbaseminimal")
                            or get(child, "ButtonBacker") or get(child, "GlowButtonEffects") or get(child, "TileButtonBorder")
                        if isButton or stockBacker or #chrome > 0 then
                            panel = safe(pageThemePanel)(child)
                        end
                        if panel then
                            panel.controller = controller
                            panel.focusOnly = not stockBacker and #chrome == 0
                            panel.extraNativeParts = chrome
                            panel.element.vegaNativeButtonLayer = true

                            panel.texts = function() return {} end
                            panel.label = get(child, "GameModeName") or get(child, "Label") or get(child, "label")
                        end
                    end
                    if panel then
                        panel.scanGeneration = scanGeneration
                        panels[child] = panel
                    end
                end
                walk(child)
            end
            child = call(child, "getNextSibling")
        end
    end
    local function scan()
        scanGeneration = scanGeneration + 1
        walk(menu)
        for button, panel in pairs(panels) do
            if panel.scanGeneration ~= scanGeneration then
                if call(panel.element, "getParent") == button then
                    if panel.nativeVisibility then restorePageNativeParts(panel) end
                    call(panel.element, "closeTree")
                end
                panels[button] = nil
            end
        end
    end
    local function hidePanel(panel)
        if panel.nativeVisibility then
            restorePageNativeParts(panel)
        elseif panel.shown ~= false then
            call(panel.element, "SetAlpha", 0)
        end
        panel.shown = false
    end
    local function tick()
        local closed = closedOf(menu)
        if not closed then seenOpen = true end
        if seenOpen and closed then return end
        local active = S.enabled and (scope == "selector" and S.mode == nil
            or scope == "mp" and S.mode == "mp" or scope == "match")
        if not active then
            if scanIn ~= 0 then
                for _, panel in pairs(panels) do hidePanel(panel) end
            end
            scanIn = 0
            return
        end
        if scanIn <= 1 then
            scanIn = 1
            scan()
            scanIn = 4
        else
            scanIn = scanIn - 1
        end
        local id, color
        for button, panel in pairs(panels) do
            pcall(function()
                if call(button, "IsDisabled") == true then
                    hidePanel(panel)
                    return
                end
                local focused = call(button, "isInFocus") == true
                if panel.focusOnly and not focused then
                    hidePanel(panel)
                    return
                end
                if id == nil then id, color = activeButtonStyle() end
                local text = id == "bo3" and call(panel.label, "getText")
                panel.name = type(text) == "string" and text or ""
                if paintButton(panel, focused, false, color, true, id) == false then
                    hidePanel(panel)
                    return
                end
                hidePageNativeParts(panel)
                if not panel.shown then
                    call(panel.element, "SetAlpha", 1)
                    panel.shown = true
                end
            end)
        end
    end
    pcall(tick)
    call(menu, "CreateEventTimer", "vega_native_button_theme", 100, { immediate = false, callbackFunc = safe(tick) })
end

local function themePage(menu, name, controller)
    if not S.enabled or not S.modeEnabled() or menu == nil then return end
    if menu.vegaPageTheme then return end
    menu.vegaPageTheme = true

    local state = { menu = menu, disabled = storeGet("pgtheme") ~= "1" }
    local loadoutPage = name == "ZMLoadoutConfirmation" or name == "ZMLoadoutOverview"
    local confirmPage = name == "ZMLoadoutConfirmation"
    local function apply()
        if state.disabled and state.idleRaw ~= nil and state.idleRaw == (storeGet("zmbst") or "") then return end
        local targets = pageThemeTargets(menu)
        if not state.disabled then state.hasAppliedTheme = true end
        local style, color
        for _, target in ipairs(targets) do
            pcall(function()
                local targetStyle = confirmPage and S.elementStyleOf({ styleKey = confirmWidgetStyleKey(target) }) or nil
                if state.disabled then
                    local panel = get(target, "vegaPagePanel")
                    if not targetStyle then
                        if type(panel) == "table" then
                            if panel.nativeVisibility then restorePageNativeParts(panel) end
                            call(panel.element, "SetAlpha", 0)
                        end
                        return
                    end
                end
                local panel = pagePanelFor(target)
                if not panel then return end
                hidePageNativeParts(panel)
                call(panel.element, "SetAlpha", 1)
                local okF, value = pcall(function() return target:isInFocus() end)
                local focused = okF and value == true

                local allLit = loadoutPage and call(target, "getParent") ~= menu
                panel.controller = controller
                if style == nil or not BUTTON_STYLES[style] then style, color = activeButtonStyle() end
                local useStyle = targetStyle or style
                local targetColor = color
                if targetStyle then targetColor = nil end
                paintButton(panel, focused or (allLit and panelFocus(useStyle)), true, targetColor, false, useStyle)
            end)
        end
        local raw = storeGet("zmbst") or ""
        state.idleRaw = (state.disabled and raw == "") and raw or nil
    end
    menu.vegaApplyPageTheme = apply
    local x, y = pageBackPosition(menu)
    state.closeButton = styledButton(menu, "X", x, y, "center", true, 36, 28)
    menu.vegaPageThemeButton = state.closeButton.element

    state.closeButton.name = state.disabled and "X" or PAGE_THEME_ON
    call(state.closeButton.text, "setText", state.closeButton.name, 0)
    paintButton(state.closeButton, false, true, nil, false, "vega")
    call(state.closeButton.element, "addEventHandler", "button_action", function()
        state.disabled = not state.disabled
        storeSet("pgtheme", state.disabled and "0" or "1")
        state.closeButton.name = state.disabled and "X" or PAGE_THEME_ON
        call(state.closeButton.text, "setText", state.closeButton.name, 0)
        pcall(apply)
        return true
    end)
    local function tick()

        local okC, closed = pcall(closedOf, menu)

        if okC and closed == false then state.seenOpen = true end
        if state.seenOpen and okC and closed == true then return end
        pcall(apply)
        if state.closeButton then
            local okF, value = pcall(function() return state.closeButton.element:isInFocus() end)
            pcall(paintButton, state.closeButton, okF and value == true, true, nil, false, "vega")
        end
    end
    tick()

    pcall(function()
        return menu:CreateEventTimer("vega_page_theme", 100, { immediate = false, callbackFunc = safe(tick) })
    end)
end
S.themePage = themePage
function S.hookPlaylistPick()
    local pl = rawget(_G, "Playlist")
    if type(pl) ~= "table" then return end
    for _, key in ipairs({ "DoPlaylistId", type(H) == "function" and H("DoPlaylistId") or false }) do
        local f = key and rawget(pl, key)
        if type(f) == "function" and not (rawget(_G, "VegaPlaylistHooks") or {})[f] then
            local wrapped = function(...) rawset(_G, "VegaPlaylistPicked", true); return f(...) end
            local hooks = rawget(_G, "VegaPlaylistHooks") or setmetatable({}, { __mode = "k" })
            hooks[wrapped] = true
            rawset(_G, "VegaPlaylistHooks", hooks)
            rawset(pl, key, wrapped)
        end
    end
end
pcall(S.hookPlaylistPick)
local function addMutationToggle(menu, controller)
    if menu == nil or get(menu, "vegaMutToggle") ~= nil then return end
    local function isHost()
        local lobby = rawget(_G, "Lobby")
        local answers = {}
        for i, check in ipairs({ "IsPrivatePartyHost", "IsGameHost", "AreWePrivateMatchHost" }) do
            local f = get(lobby, check)
            local okH, host = false, nil
            if type(f) == "function" then okH, host = pcall(f) end
            if okH and type(host) == "boolean" then answers[i] = host end
            if answers[i] == true then return true end
        end
        if answers[2] ~= false or answers[3] ~= false then return true end
        return rawget(_G, "VegaPlaylistPicked") == true
    end
    local build = get(rawget(_G, "MenuBuilder"), "BuildRegisteredType")
    if type(build) ~= "function" then return end
    local function menuButton(id, top)
        local ok, b = pcall(build, "ZMMenuButton", { controllerIndex = controller })
        if not ok or b == nil then return nil end
        pcall(function() b.id = id end)
        call(b, "SetAnchorsAndPosition", 0, 1, 0, 1, 88, 398, top, top + 50)
        call(menu, "addElement", b)
        return b
    end
    local openB = menuButton("vegaMutationsMenu", 332)
    local b = menuButton("vegaMutationsToggle", 402)
    if not openB or not b then return end
    menu.vegaMutToggle = b
    call(get(openB, "Label"), "setText", "CUSTOM MUTATIONS")
    call(openB, "registerEventHandler", "button_action", function()
        local enh = rawget(_G, "VegaEnhancements")
        local open = get(enh, "openMutations")
        if type(open) == "function" then pcall(open, menu, controller, true) end
        return true
    end)
    local label = get(b, "Label")
    local function show()
        call(label, "setText", "CUSTOM MUTATIONS: " .. (storeGet("vmutoff") == "1" and "OFF" or "ON"))
    end
    show()
    call(b, "registerEventHandler", "button_action", function()
        storeSet("vmutoff", storeGet("vmutoff") == "1" and "0" or "1")
        show()
        return true
    end)
    local ready, above, aboveTop = get(menu, "ReadyButton"), nil, nil
    local child = call(menu, "getFirstChild")
    while child ~= nil do
        local okR, _, top = pcall(function() return child:getLocalRect() end)
        if okR and type(top) == "number" and top > 150 and top < 330 and (aboveTop == nil or top > aboveTop)
            and child ~= b and child ~= openB and child ~= ready and get(child, "Label") ~= nil then
            above, aboveTop = child, top
        end
        child = call(child, "getNextSibling")
    end
    above = above or get(menu, "editloadout")
    local rl, rt, rr, rb
    if ready then
        local okR, l, top, r, bottom = pcall(function() return ready:getLocalRect() end)
        if okR and type(top) == "number" and type(bottom) == "number" then rl, rt, rr, rb = l, top, r, bottom end
    end
    local shown
    local function link()
        pcall(function()
            if shown then
                openB.navigation = { up = above, down = b }
                b.navigation = { up = openB, down = ready }
                if ready then ready.navigation = ready.navigation or {}; ready.navigation.up = b end
                if above then above.navigation = above.navigation or {}; above.navigation.down = openB end
            else
                if ready then ready.navigation = ready.navigation or {}; ready.navigation.up = above end
                if above then above.navigation = above.navigation or {}; above.navigation.down = ready end
            end
        end)
    end
    local function apply(host)
        shown = host
        for _, el in ipairs({ openB, b }) do
            call(el, "SetAlpha", host and 1 or 0)
            call(el, "SetHandleMouse", host)
            call(el, "SetFocusable", host)
        end
        if ready and rt and rt < 472 then
            local top = host and 472 or rt
            call(ready, "SetAnchorsAndPosition", 0, 1, 0, 1, rl, rr, top, top + (rb - rt))
        end
        link()
    end
    apply(isHost())
    for _, el in ipairs({ ready, above, b, openB }) do
        if el then call(el, "addEventHandler", "gain_focus", function() link() end) end
    end
    local function poll()
        local okP, parent = pcall(function() return menu:getParent() end)
        if not okP or parent == nil then return end
        local host = isHost()
        if host ~= shown then apply(host) end
        if host then return end
        local timer = call(menu, "Wait", 500)
        if timer then timer.onComplete = poll end
    end
    local timer = call(menu, "Wait", 500)
    if timer then timer.onComplete = poll end
end
S.addMutationToggle = addMutationToggle

local function addConfirmLayoutEditor(menu, controller, storeKey, at)
    if menu == nil or get(menu, "vegaConfirmLayoutButton") ~= nil then return end
    storeKey = storeKey or "zmconfirmpos6"
    local x, y = 84, 78
    local themeButton = not at and get(menu, "vegaPageThemeButton")
    if at then x, y = at[1], at[2] end
    if themeButton then
        local okR, l, top, r = pcall(function() return themeButton:getLocalRect() end)
        if okR and type(r) == "number" and type(top) == "number" then x, y = r + 6, top end
    end
    local editB = styledButton(menu, "E", x, y, "center", true, 36, 28)
    if not editB then return end
    local editButton = editB.element
    editButton.vegaConfirmLayoutButton = true
    local function showE()
        local okF, focused = pcall(function() return editButton:isInFocus() end)
        pcall(paintButton, editB, okF and focused == true, true, nil, false, "vega")
    end
    showE()
    call(editButton, "registerEventHandler", "button_over", function() showE() end)
    call(editButton, "registerEventHandler", "button_up", function() showE() end)
    call(editButton, "SetAlpha", 0)
    call(editButton, "SetHandleMouse", false)
    call(editButton, "SetFocusable", false)
    menu.vegaConfirmLayoutButton = editButton

    local function perkSlots()
        if menu.vegaPerkSlots then return menu.vegaPerkSlots end
        local set, perks = {}, get(get(menu, "LoadoutClassWidget"), "perks")
        if perks then
            set[perks] = true
            local c = call(perks, "getFirstChild")
            while c do set[c] = true; c = call(c, "getNextSibling") end
        end
        menu.vegaPerkSlots = set
        return set
    end
    local function hidePerkSlots() for el in pairs(perkSlots()) do call(el, "SetAlpha", 0); pcall(function() el.vegaLayoutHidden = true end) end end
    local function unstack()
        perkSlots()
        if menu.vegaLoadoutUnstacked then return end
        local holder = get(menu, "LoadoutClassWidget")
        local stack = get(holder, "loadoutcontainer")
        if not stack then return end
        local gum = get(stack, "gobblegums")
        local items, picked = {}, {}
        local function pick(el)
            local up, item, depth = el, el, 0
            while up ~= nil and up ~= stack and depth < 16 do
                if up == gum then item = gum end
                up, depth = select(2, pcall(call, up, "getParent")), depth + 1
            end
            if up ~= stack or picked[item] or tostring(get(item, "id")):find("deaeefa02a81bdb6", 1, true) then return end
            local l, t, r, b, at, n = 0, 0, 0, 0, item, 0
            while at ~= nil and at ~= holder and n < 16 do
                local ok, al, aT, aR, aB = pcall(function() return at:getLocalRect() end)
                if not ok or type(al) ~= "number" then return end
                if at == item then l, t, r, b = al, aT, aR, aB else l, t, r, b = l + al, t + aT, r + al, b + aT end
                at, n = select(2, pcall(call, at, "getParent")), n + 1
            end
            if at ~= holder or r - l < 8 then return end
            picked[item] = true
            items[#items + 1] = { item, l, t, r, b }
        end
        for _, t in ipairs(pageThemeTargets(menu)) do pick(t) end
        if gum then pick(gum) end
        if #items < 3 then return end
        local spots, distinct = {}, 0
        for _, it in ipairs(items) do
            local key = math.floor(it[2]) .. "," .. math.floor(it[3])
            if not spots[key] then spots[key], distinct = true, distinct + 1 end
        end
        if distinct * 2 < #items then return end
        menu.vegaLoadoutUnstacked = true
        for _, it in ipairs(items) do
            pcall(function()
                it[1]:RemoveFromParent()
                holder:addElement(it[1])
                it[1]:SetAnchorsAndPosition(0, 1, 0, 1, it[2], it[4], it[3], it[5])
            end)
        end
    end

    local function collectTargets()
        pcall(unstack)
        local targets, seen = {}, {}
        local function add(target, exact)
            if target == nil or target == editButton or seen[target] or get(target, "vegaConfirmLayoutControl")
                or get(target, "vegaNativeButtonLayer") or get(target, "id") == "VegaPageThemePanel"
                or target == get(menu, "vegaPageThemeButton") then return end
            local gum = get(get(get(menu, "LoadoutClassWidget"), "loadoutcontainer"), "gobblegums")
            if gum and target ~= gum then
                local up, n = target, 0
                while up ~= nil and up ~= menu and n < 16 do
                    if up == gum then target = gum; break end
                    up, n = select(2, pcall(call, up, "getParent")), n + 1
                end
            end
            local parent = call(target, "getParent")
            local hops = 0
            while not exact and parent ~= nil and parent ~= menu and hops < 16
                and (get(parent, "GetIndexForElement") ~= nil or get(parent, "GetChildPosition") ~= nil) do
                target, parent, hops = parent, select(2, pcall(call, parent, "getParent")), hops + 1
            end
            if seen[target] or tostring(get(target, "id")):find("deaeefa02a81bdb6", 1, true) then return end
            local okR, l, t, r, b = pcall(function() return target:getLocalRect() end)
            if not okR or type(l) ~= "number" or type(t) ~= "number" or type(r) ~= "number" or type(b) ~= "number"
                or r - l < 8 or b - t < 8 or (not exact and (r - l >= 1800 or b - t >= 1000)) then return end
            local alpha = call(target, "GetAlpha")
            if not get(target, "vegaLayoutHidden") and (alpha == 0 or select(2, pcall(call, target, "IsVisible")) == false) then return end
            local ox, oy, up, depth = 0, 0, parent, 0
            while up ~= nil and up ~= menu and depth < 16 do
                local okP, pl, pt = pcall(function() return up:getLocalRect() end)
                if okP and type(pl) == "number" then ox, oy = ox + pl, oy + pt end
                if call(up, "GetAlpha") == 0 or select(2, pcall(call, up, "IsVisible")) == false then return end
                up, depth = select(2, pcall(call, up, "getParent")), depth + 1
            end
            if up ~= menu then return end
            if exact then
                local okG, gl, gt = pcall(function() return target:getCurrentGlobalRect() end)
                if okG and type(gl) == "number" then ox, oy = gl - l, gt - t end
            end
            seen[target] = true
            local caption = get(target, "Label") or get(target, "label") or get(target, "name") or get(target, "GameModeName")
            local captionText = call(caption, "getText")
            targets[#targets + 1] = { element = target, parent = parent, l = l, t = t, r = r, b = b, ox = ox, oy = oy,
                alpha = type(alpha) == "number" and alpha or 1, id = get(target, "id"), exact = exact,
                caption = type(captionText) == "string" and captionText or nil }
        end
        local child = call(menu, "getFirstChild")
        while child do add(child); child = call(child, "getNextSibling") end
        for _, target in ipairs(pageThemeTargets(menu)) do add(target) end
        if type(menu.vegaExtraLayoutTargets) == "function" then
            local okX, extra = pcall(menu.vegaExtraLayoutTargets)
            if okX and type(extra) == "table" then for _, target in ipairs(extra) do add(target, true) end end
        end
        local outer = {}
        for _, rec in ipairs(targets) do
            local up, depth = (not rec.exact) and rec.parent or nil, 0
            while up ~= nil and up ~= menu and depth < 16 do
                outer[up] = true
                up, depth = select(2, pcall(call, up, "getParent")), depth + 1
            end
        end
        local kept, idCount = {}, {}
        for _, rec in ipairs(targets) do
            local id = tostring(rec.id)
            idCount[id] = (idCount[id] or 0) + 1
        end
        for _, rec in ipairs(targets) do
            if rec.exact or (not outer[rec.element] and (idCount[tostring(rec.id)] < 3 or rec.caption)) then kept[#kept + 1] = rec end
        end
        local nth = {}
        for _, rec in ipairs(kept) do
            local base = (tostring(rec.id ~= nil and rec.id or "WIDGET"):gsub("[^%w_#]", "_"))
            nth[base] = (nth[base] or 0) + 1
            rec.key = base .. ":" .. nth[base]
        end
        return kept
    end

    local function readSaved(targets)
        local saved = {}
        local raw = storeGet(storeKey)
        if raw and storeKey == "zmmodepos" and raw:find("VegaModeTitleImage:1,0,-312,0,0,1", 1, true) then
            raw = raw:gsub("/?VegaModeTitleImage:1,0,%-312,0,0,1", ""):gsub("^/", "")
            storeSet(storeKey, raw)
            if raw == "" then raw = nil end
        end
        if raw then
            for k, dx, dy, dw, dh, on in raw:gmatch("([^,/]+),(-?%d+),(-?%d+),(-?%d+),(-?%d+),(%d)") do
                saved[k] = { dx = tonumber(dx), dy = tonumber(dy), dw = tonumber(dw), dh = tonumber(dh), on = on == "1" }
            end
            return saved, false
        end
        local old = storeKey == "zmconfirmpos6" and storeGet("zmconfirmpos5") or ""
        for i, dx, dy, dw, dh, on in old:gmatch("(%d+),(-?%d+),(-?%d+),(-?%d+),(-?%d+),(%d)[;/]?") do
            local rec = targets[tonumber(i)]
            if rec then saved[rec.key] = { dx = tonumber(dx), dy = tonumber(dy), dw = tonumber(dw), dh = tonumber(dh), on = on == "1" } end
        end
        return saved, old ~= "" and #targets > 0
    end
    local function writeSaved(saved)
        local out = {}
        for k, p in pairs(saved) do
            if p.dx ~= 0 or p.dy ~= 0 or p.dw ~= 0 or p.dh ~= 0 or not p.on then out[#out + 1] = table.concat({ k, math.floor(p.dx + 0.5), math.floor(p.dy + 0.5),
                math.floor(p.dw + 0.5), math.floor(p.dh + 0.5), p.on and 1 or 0 }, ",") end
        end
        table.sort(out)
        storeSet(storeKey, table.concat(out, "/"))
    end
    local function applySaved()
        local targets = collectTargets()
        local saved, migrated = readSaved(targets)
        if migrated then writeSaved(saved) end
        for _, record in ipairs(targets) do
            local p = saved[record.key]
            if p then
                if not p.on then record.alpha = 1 end
                local okA, anchors = pcall(function() return record.element:GetAnchorsAndPosition() end)
                anchors = okA and type(anchors) == "table" and anchors or {}
                call(record.element, "SetAnchorsAndPosition", anchors.leftAnchor or 0, anchors.rightAnchor or 1,
                    anchors.topAnchor or 0, anchors.bottomAnchor or 1,
                    record.l + p.dx, record.r + p.dx + p.dw, record.t + p.dy, record.b + p.dy + p.dh)
                call(record.element, "SetAlpha", p.on and record.alpha or 0)
                pcall(function() record.element.vegaLayoutHidden = not p.on or nil end)
            end
        end
    end
    local applyTries = 0
    local function firstRun()
        if type(menu.vegaExtraLayoutTargets) == "function" and applyTries < 30 then
            local okX, extra = pcall(menu.vegaExtraLayoutTargets)
            if not okX or type(extra) ~= "table" or #extra == 0 then
                applyTries = applyTries + 1
                local again = call(menu, "Wait", 200)
                if again then again.onComplete = firstRun end
                return
            end
        end
        pcall(applySaved); pcall(hidePerkSlots)
    end
    local firstApply = call(menu, "Wait", 400)
    if firstApply then firstApply.onComplete = firstRun else firstRun() end

    local function openEditor()
        if menu.vegaConfirmLayoutOpen then return true end
        local targets = collectTargets()
        if #targets == 0 then return true end
        local saved = readSaved(targets)
        for i, record in ipairs(targets) do
            record.index = i
            record.p = saved[record.key] or { dx = 0, dy = 0, dw = 0, dh = 0, on = true }
            if perkSlots()[record.element] then record.p.on = false end
            if not record.p.on then record.alpha = 1 end
            record.l, record.t = record.l - record.p.dx, record.t - record.p.dy
            record.r, record.b = record.r - record.p.dx - record.p.dw, record.b - record.p.dy - record.p.dh
            local okA, anchors = pcall(function() return record.element:GetAnchorsAndPosition() end)
            record.anchors = okA and type(anchors) == "table" and anchors or {}
        end
        local function persist()
            local saved = readSaved(targets)
            for _, record in ipairs(targets) do
                if perkSlots()[record.element] then saved[record.key] = nil else saved[record.key] = record.p end
            end
            writeSaved(saved)
        end
        local function apply(record)
            local a, p = record.anchors, record.p
            local l, t = record.l + p.dx, record.t + p.dy
            local r, b = record.r + p.dx + p.dw, record.b + p.dy + p.dh
            call(record.element, "SetAnchorsAndPosition", a.leftAnchor or 0, a.rightAnchor or 1,
                a.topAnchor or 0, a.bottomAnchor or 1, l, r, t, b)
            call(record.element, "SetAlpha", p.on and record.alpha or 0)
            pcall(function() record.element.vegaLayoutHidden = not p.on or nil end)
        end
        local editor = newEl("UIElement")
        editor.id = "VegaConfirmLoadoutLayoutEditor"
        editor.vegaConfirmLayoutControl = true
        place(editor, 0, 0, 1920, 1080)
        call(menu, "addElement", editor)
        menu.vegaConfirmLayoutOpen = editor
        box(editor, 0, 0, 1920, 1080, 0x000000, 0.3)
        local gridLines = {}
        do
            local G = LAYOUT.grid
            for i = 0, math.floor(1920 / G) do gridLines[#gridLines + 1] = { box(editor, i * G, 0, 1, 1080, COLORS.frameFocus, i % 4 == 0 and 0.22 or 0.08), i % 4 == 0 and 0.22 or 0.08 } end
            for i = 0, math.floor(1080 / G) do gridLines[#gridLines + 1] = { box(editor, 0, i * G, 1920, 1, COLORS.frameFocus, i % 4 == 0 and 0.22 or 0.08), i % 4 == 0 and 0.22 or 0.08 } end
        end
        local function showGrid() for _, g in ipairs(gridLines) do call(g[1], "SetAlpha", S.snap and g[2] or 0) end end
        showGrid()
        local toolbar = box(editor, 430, 0, 1060, 84, 0x05060a, 0.72)
        call(toolbar, "SetHandleMouse", true)
        label(editor, "DRAG A BOX TO MOVE IT  -  CORNER / RIGHT / BOTTOM TABS TO RESIZE  -  ON/OFF SHOWS OR HIDES IT", 440, 4, 1040, 18, 14, COLORS.textOn)
        local guides, selected = {}, 1
        local function paintGuide(record)
            local p = record.p
            local left, top = record.ox + record.l + p.dx, record.oy + record.t + p.dy
            local width, height = math.max(24, record.r - record.l + p.dw), math.max(22, record.b - record.t + p.dh)
            local guide = guides[record.index]
            if not guide then return end
            place(guide.element, left, top, width, height)
            for i, edge in ipairs(guide.edges) do
                call(edge, "SetRGB", record.index == selected and COLORS.frameFocus or COLORS.glow)
                call(edge, "SetAlpha", p.on and 1 or 0.75)
            end
            call(guide.title, "setText", (tostring(record.caption or record.id or ("WIDGET " .. record.index)):gsub("[^%w _%-]", "")):sub(1, 24))
            call(guide.toggle.text, "setText", p.on and "ON" or "OFF")
            place(guide.fill, 0, 0, width, height)
            local e = guide.edges
            place(e[1], 0, 0, width, 1); place(e[2], 0, height - 1, width, 1)
            place(e[3], 0, 0, 1, height); place(e[4], width - 1, 0, 1, height)
            place(guide.toggle.element, math.max(0, width - 66), 0, guide.toggle.w, guide.toggle.h)
            place(guide.reset.element, math.max(0, width - 72 - guide.rw), 0, guide.reset.w, guide.reset.h)
            local hd = guide.handles
            place(hd.both, width - 22, height - 22, 22, 22)
            place(hd.x, width - 14, math.floor(height / 2) - 14, 14, 28)
            place(hd.y, math.floor(width / 2) - 14, height - 14, 28, 14)
        end
        local function setSelected(i)
            selected = math.max(1, math.min(#targets, i))
            for _, rec in ipairs(targets) do paintGuide(rec) end
        end
        local function pointer(ev)
            local x, y = tonumber(ev and ev.x) or 0, tonumber(ev and ev.y) or 0
            local root = ev and ev.root or nil
            if not root then
                local engineRoot = get(rawget(_G, "Engine"), "GetLuiRoot")
                if type(engineRoot) == "function" then local ok, value = pcall(engineRoot); if ok then root = value end end
            end
            if root then
                local ok, ux, uy = pcall(function() return root:PixelsToUnits(x, y) end)
                if ok and type(ux) == "number" then return ux, uy end
            end
            return x, y
        end
        local function beginDrag(record, mode, ev)
            if not menu.vegaConfirmLayoutOpen then return end
            setSelected(record.index)
            local x0, y0 = pointer(ev)
            local p0 = record.p
            local start = { dx = p0.dx, dy = p0.dy, dw = p0.dw, dh = p0.dh }
            local down = true
            local function drag(_, move)
                if not down or not menu.vegaConfirmLayoutOpen then return end
                local x1, y1 = pointer(move)
                local dx, dy = x1 - x0, y1 - y0
                local grid = S.snap and LAYOUT.grid or 1
                local function snap(v) return math.floor(v / grid + 0.5) * grid end
                if mode == "move" then p0.dx, p0.dy = snap(start.dx + dx), snap(start.dy + dy)
                elseif mode == "both" then p0.dw, p0.dh = math.max(24 - (record.r - record.l), snap(start.dw + dx)), math.max(22 - (record.b - record.t), snap(start.dh + dy))
                elseif mode == "x" then p0.dw = math.max(24 - (record.r - record.l), snap(start.dw + dx))
                else p0.dh = math.max(22 - (record.b - record.t), snap(start.dh + dy)) end
                apply(record); paintGuide(record)
            end
            local function release()
                if not down then return end
                down = false
                persist()
            end
            for _, event in ipairs({ "mousedrag", "MouseDrag" }) do call(mode == "move" and guides[record.index].element or guides[record.index].handles[mode], "registerEventHandler", event, drag) end
            for _, event in ipairs({ "leftmouseup", "mouseupleft", "mouse_capture_lost" }) do
                call(mode == "move" and guides[record.index].element or guides[record.index].handles[mode], "registerEventHandler", event, release)
            end
            return true
        end
        for _, record in ipairs(targets) do
            apply(record)
            local w, h = math.max(24, record.r - record.l + record.p.dw), math.max(22, record.b - record.t + record.p.dh)
            local element = newEl("UIButton")
            element.vegaConfirmLayoutControl = true
            place(element, record.ox + record.l + record.p.dx, record.oy + record.t + record.p.dy, w, h)
            call(element, "SetAlpha", 1)
            call(element, "SetHandleMouse", true)
            call(editor, "addElement", element)
            local fill = box(element, 0, 0, w, h, COLORS.glow, 0.25)
            local edges = frame(element, w, h, COLORS.frameFocus)
            local title = label(element, "WIDGET " .. record.index, 6, 4, math.max(24, w - 150), 20, 16, COLORS.textOn)
            local toggle = styledButton(element, record.p.on and "ON" or "OFF", math.max(0, w - 66), 0, nil, true)
            local rw = math.floor(5 * 15 * 0.62) + 36
            local boxReset = styledButton(element, "RESET", math.max(0, w - 72 - rw), 0, nil, true, rw)
            call(boxReset.element, "registerEventHandler", "button_action", function()
                record.p.dx, record.p.dy, record.p.dw, record.p.dh, record.p.on = 0, 0, 0, 0, true
                apply(record); paintGuide(record); persist()
                return true
            end)
            local handles = {}
            for _, def in ipairs({ {"both", w - 22, h - 22, 22, 22}, {"x", w - 14, math.floor(h / 2) - 14, 14, 28}, {"y", math.floor(w / 2) - 14, h - 14, 28, 14} }) do
                local handle = newEl("UIButton")
                local hw, hh = def[4], def[5]
                place(handle, def[2], def[3], hw, hh)
                box(handle, 0, 0, hw, hh, COLORS.frameFocus, 0.9)
                if def[1] == "both" then
                    box(handle, 5, hh - 8, hw - 8, 3, COLORS.fill, 1)
                    box(handle, hw - 8, 5, 3, hh - 8, COLORS.fill, 1)
                elseif def[1] == "x" then
                    box(handle, 4, hh / 2 - 1, hw - 8, 3, COLORS.fill, 1)
                else
                    box(handle, hw / 2 - 1, 4, 3, hh - 8, COLORS.fill, 1)
                end
                call(element, "addElement", handle)
                handles[def[1]] = handle
                call(handle, "registerEventHandler", "leftmousedown", function(_, ev) return beginDrag(record, def[1], ev) end)
                call(handle, "registerEventHandler", "mousedownleft", function(_, ev) return beginDrag(record, def[1], ev) end)
            end
            call(element, "registerEventHandler", "leftmousedown", function(_, ev) return beginDrag(record, "move", ev) end)
            call(element, "registerEventHandler", "mousedownleft", function(_, ev) return beginDrag(record, "move", ev) end)
            call(element, "registerEventHandler", "button_over", function() setSelected(record.index) end)
            call(toggle.element, "registerEventHandler", "button_action", function()
                record.p.on = not record.p.on
                apply(record); paintGuide(record); persist()
                return true
            end)
            guides[record.index] = { element = element, fill = fill, edges = edges, title = title, toggle = toggle, reset = boxReset, rw = rw, handles = handles }
            paintGuide(record)
        end
        local buttonX = 440
        local function control(text)
            local b = styledButton(editor, text, buttonX, 42, nil, true)
            buttonX = buttonX + b.w + 6
            return b
        end
        local grid = control(S.snap and "GRID ON" or "GRID OFF")
        call(grid.element, "registerEventHandler", "button_action", function()
            S.snap = not S.snap; call(grid.text, "setText", S.snap and "GRID ON" or "GRID OFF"); showGrid(); return true
        end)
        local reset = control("RESET PAGE")
        call(reset.element, "registerEventHandler", "button_action", function()
            storeSet(storeKey, "")
            for _, record in ipairs(targets) do
                record.p.dx, record.p.dy, record.p.dw, record.p.dh, record.p.on = 0, 0, 0, 0, true
                S.setElementStyle(confirmWidgetStyleKey(record.element), nil)
                apply(record); paintGuide(record)
            end
            if type(menu.vegaApplyPageTheme) == "function" then pcall(menu.vegaApplyPageTheme) end
            return true
        end)
        local applyButton = control("APPLY")
        local function close()
            if menu.vegaConfirmLayoutOpen ~= editor then return end
            persist()
            menu.vegaConfirmLayoutOpen = nil
            if S.confirmLayoutBack == close then S.confirmLayoutBack = nil end
            for _, guide in pairs(guides) do
                call(guide.element, "SetHandleMouse", false); call(guide.element, "SetAlpha", 0)
                dispose(guide.element)
            end
            dispose(editor)
            call(editButton, "SetAlpha", 1); call(editButton, "SetHandleMouse", true); call(editButton, "SetFocusable", true)
        end
        call(applyButton.element, "registerEventHandler", "button_action", function() close(); return true end)
        call(menu, "addEventHandler", "menu_close", function() close() end)
        call(editButton, "SetAlpha", 0); call(editButton, "SetHandleMouse", false); call(editButton, "SetFocusable", false)
        S.confirmLayoutBack = close
        return true
    end
    call(editButton, "registerEventHandler", "button_action", function() openEditor(); return true end)
    call(editButton, "SetAlpha", 1); call(editButton, "SetHandleMouse", true); call(editButton, "SetFocusable", true)
end

function S.themeTickButton(parent, x, y, onToggle)
    local b = styledButton(parent, "X", x, y, "center", true, 36, 28)
    local function show()
        b.name = storeGet("pgtheme") == "1" and PAGE_THEME_ON or "X"
        call(b.text, "setText", b.name, 0)
        local okF, focused = pcall(function() return b.element:isInFocus() end)
        pcall(paintButton, b, okF and focused == true, true, nil, false, "vega")
    end
    local function toggle()

        if b.used then return true end
        if onToggle then b.used = true end
        storeSet("pgtheme", storeGet("pgtheme") == "1" and "0" or "1")
        show()
        if onToggle then onToggle() end
        return true
    end
    show()

    call(b.element, "registerEventHandler", "button_action", toggle)
    call(b.element, "registerEventHandler", "button_over", function() show() end)
    call(b.element, "registerEventHandler", "button_up", function() show() end)
    return b, toggle
end

function S.vegaButton(parent, name, x, y, w, h, onAction)
    local b = styledButton(parent, name, x, y, "center", true, w, h)
    local function show()
        local okF, focused = pcall(function() return b.element:isInFocus() end)
        pcall(paintButton, b, okF and focused == true, false, nil, false, "vega")
    end
    show()
    call(b.element, "registerEventHandler", "button_action", function() onAction(); show(); return true end)
    call(b.element, "registerEventHandler", "button_over", function() show() end)
    call(b.element, "registerEventHandler", "button_up", function() show() end)
    return b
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
            if e then paintButton(e, panelFocus(id), false, tintOf(key), nil, id) end
        end
    end
end
local function panelsThemed() return S.storeGet("panelstyle") ~= "0" end
S.panelsThemed = panelsThemed
local function stylePanels(root, key)
    if root == nil then return end
    S.tilePanels = S.tilePanels or setmetatable({}, { __mode = "k" })

    local id = S.elementStyleOf(S.panelStyleKeys[key]) or (panelsThemed() and activeButtonStyle() or "vega")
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
                paintButton(e, panelFocus(id), false, tintOf(key), nil, id)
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
local function styleChallenges(container)
    if container == nil then return end
    local id = S.elementStyleOf(S.panelStyleKeys.challenges) or (panelsThemed() and activeButtonStyle() or "vega")
    local native = get(container, "GenericPanel")
    local e = panelInside(container)
    local x, y, x2, y2 = 5, 46, 435, 359
    local ok, l, t, r, b = pcall(function() return native:getLocalRect() end)
    if ok and type(l) == "number" and type(b) == "number" and r - l > 4 and b - t > 4 then x, y, x2, y2 = l, t, r, b end
    local child = call(container, "getFirstChild")
    while child ~= nil do
        local inner = child ~= native and get(child, "GenericPanel") or nil
        if inner then call(inner, "SetAlpha", id == "vega" and 1 or 0, 0) end
        local okA, alpha = pcall(function() return child:GetAlpha() end)
        local okR, cl, ct, cr, cb = pcall(function() return child:getLocalRect() end)
        if id ~= "vega" and child ~= native and okA and type(alpha) == "number" and alpha > 0.01 and okR and type(cb) == "number"
            and cb - ct > 200 and cr - cl > 200 and cb - ct < 600 and (not e or child ~= e.element) then
            x, x2, y2 = math.min(x, cl + 5), math.max(x2, cr), math.max(y2, cb)
        end
        child = call(child, "getNextSibling")
    end
    if id == "vega" then
        if e then dispose(e.element) end
        call(native, "SetAlpha", 1, 0)
        return
    end
    local rectKey = string.format("%d,%d,%d,%d", x, y, x2, y2)
    if e and e.rectKey ~= rectKey then dispose(e.element); e = nil end
    if not e then
        local w, h = math.floor(x2 - x), math.floor(y2 - y)
        local layer = newEl("UIElement")
        place(layer, x, y, w, h)
        call(layer, "SetHandleMouse", false)
        if native then call(layer, "addElementAfter", native) else call(container, "addElement", layer) end
        e = newPanel(layer, container, w, h, {})
        e.rectKey = rectKey
        markPanel(layer, e)
    end
    call(native, "SetAlpha", 0, 0)
    local _, color = activeButtonStyle()
    local key = tostring(id) .. ":" .. tostring(color)
    if e.paintKey == key then return end
    e.paintKey = key
    paintButton(e, panelFocus(id), false, nil, nil, id)
end
S.styleChallenges = styleChallenges
local function isName(v, name)
    if v == name then return true end
    local h = type(H) == "function" and hashed(name)
    return (h and v == h) or tostring(v) == name
end
local MODE_NAMES = {zm = "ZOMBIES", mp = "MULTIPLAYER", ob = "ENDGAME", cp = "CAMPAIGN"}
S.modeFor = function(name)
    for _, entry in ipairs({{"ZMMainMenu", "zm"}, {"mpmainmenu", "mp"}, {"obmainmenu", "ob"}, {"obstorymainmenu", "cp"}}) do
        if isName(name, entry[1]) then return (entry[2] == "mp" and S.storeGet and S.storeGet("vegamp") == "0") and "mpoff" or entry[2] end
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
        S.flyoutBack, S.backSwallow, S.cratesBack, S.editBack = nil, nil, nil, nil
        S.pos, S.btnSaved, S.bgSaved = nil, nil, nil
        S.pending, S.pendingRebuilds = nil, nil
    end
    S.mode, S.zm = mode, mode == "zm"
    if not S.zm and S.stopMenuTrack then S.stopMenuTrack() end
end
S.modeLabel = function(mode) return MODE_NAMES[mode] or "VEGA MENU" end
local function norm(s) return (string.upper(tostring(s or "")):gsub("^%s+", ""):gsub("%s+$", "")) end
local function later(ms, f, el)
    local ok, root = el ~= nil, el
    local getRoot = get(rawget(_G, "LUI"), "GetRoot")
    if not ok and type(getRoot) == "function" then ok, root = pcall(getRoot) end
    local timer = ok and root and call(root, "Wait", ms)
    if timer then timer.onComplete = frontSafe(f) end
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
    if cmd == nil then return end
    pcall(function() cmd:Execute(c) end)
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
            if ok and picked then return end
            if not last then later(200, attempt, menu); return end
            call(menu, "SetAlpha", 1)
        end
        later(150, attempt, menu)
    end
end
local function hookLayer(name, object, field)
    local current = get(object, field)
    if type(current) ~= "function" then return nil end
    S.hookRecs = S.hookRecs or {}
    local rec = S.hookRecs[name]
    if not rec then
        rec = { body = function(original, ...) return original(...) end }
        S.hookRecs[name] = rec
    end
    if rec.wrapper == current then return rec end
    local okK, plain = pcall(index, object, field)
    local key = ((okK and plain ~= nil) or type(H) ~= "function") and field or H(field)
    local wrapper = function(...) return rec.body(current, ...) end
    if pcall(function() object[key] = wrapper end) then rec.wrapper = wrapper end
    return rec
end
local function hookLeaveMenu()
    local nav = rawget(_G, "MenuNavigator")
    if type(get(nav, "leaveMenu")) ~= "function" then return false end
    local layer = hookLayer("bo7menu.leaveMenu", nav, "leaveMenu")
    if not layer or S.leaveHooked then return true end
    local function vegaLeave(c)
        if S.nativeEndgame() then return false end
        if S.enabled and (S.flyoutBack or S.backSwallow or S.cratesBack or S.editBack or S.confirmLayoutBack) then
            local okTop, top = pcall(function()
                local stack = Engine.GetLuiRoot().flowManager.menuInfoStack
                return stack[#stack] and stack[#stack].name
            end)
            if okTop and top ~= nil and isName(top, "ZMMainMenu") then
                if S.editBack and S.editing then S.editBack(); return true end
                if S.cratesBack and S.cratesBack() then return true end
                if S.flyoutBack or S.backSwallow then
                    if S.flyoutBack then S.flyoutBack() end
                    S.backSwallow = false
                    return true
                end
            end
            if okTop and top ~= nil and isName(top, "ZMLoadoutConfirmation") and S.confirmLayoutBack then
                S.confirmLayoutBack()
                return true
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
            if ok then return true end
        end
        return false
    end
    local wrapper = function(original, c, ...)
        local okV, handled = pcall(vegaLeave, c)
        if okV and handled then return end
        return original(c, ...)
    end
    layer.body = wrapper
    S.leaveHooked = true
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
    pcall(S.hookPlaylistPick)
    if readDvar("bo7_zm_menu_layout") == "off" then return end
    local mainTabs = get(menu, "MainMenuTabs")
    local tabs = get(mainTabs, "Tabs")
    if tabs == nil then return end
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
    S.lpos = nil
    S.editing = false
    S.editBack = nil
    rawset(_G, "VegaPlaylistPicked", nil)
    local P = pos()
    local tagEl, creditEl, colBox = nil, nil, {}
    local buttons = {}
    local focused = nil
    local page = nil
    local gums = nil
    local fmEl = nil
    local partyEl = nil
    local xpEl = nil
    local voiceEl, settingsEl = nil, nil
    local logoEl = nil
    local backEl = nil
    local titleImg = nil
    local motdEl = nil
    local titleTries = 0
    local challengesEl = nil
    local function current() return tonumber(call(tabs, "GetCurrentTabIndex")) or 0 end
    local all = {}
    local hideOnTabs, columnOff = {}, false
    local cratesTab, cratesReturn, returnFromCrates
    local cratesOpen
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
        local onCrates = cur == cratesTab
        local off = onCrates or hideOnTabs[cur] == true
        if cratesReturn and cratesOpen ~= onCrates then
            cratesOpen = onCrates
            call(column, "SetAlpha", onCrates and 0 or 1)
            call(cratesReturn.element, "SetAlpha", onCrates and 1 or 0)
            call(cratesReturn.element, "SetHandleMouse", onCrates)
            call(cratesReturn.element, "SetFocusable", onCrates)
            if onCrates then S.cratesBack = returnFromCrates
            elseif S.cratesBack == returnFromCrates then S.cratesBack = nil end
        end
        if onCrates and cratesReturn then
            paintButton(cratesReturn, call(cratesReturn.element, "isInFocus") == true, false, nil, cheap, S.elementStyleOf(cratesReturn))
        end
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
        local style, color
        if cheap and (#all > 0 or #inviteParts > 0) then style, color = activeButtonStyle() end

        for _, b in ipairs(all) do
            paintButton(b, focused == b or S.styleTarget == b, b.tab == cur, color, cheap, S.elementStyleOf(b) or style)
        end
        if gums then call(gums, "SetAlpha", (cur == 0 and P.gums.on) and 1 or 0) end
        if motdEl then call(motdEl, "SetAlpha", (cur == 0 and P.motd.on) and 1 or 0) end
        if fmEl then
            local showFm = cur == 0 and P.radio.on and S.fmAllowed()
            if showFm and S.fmRepaint then pcall(S.fmRepaint, true) end
            call(fmEl, "SetAlpha", showFm and 1 or 0)
            call(fmEl, "SetHandleMouse", showFm)
        end
        local show = cur == 0 and P.invite.on
        call(inviteBox, "SetAlpha", show and 1 or 0)
        for _, e in ipairs(inviteParts) do
            call(e.element, "SetHandleMouse", show and not S.editing)
            call(e.element, "SetFocusable", show and not S.editing)
            paintButton(e, focused == e or S.styleTarget == e, false, color, cheap, S.elementStyleOf(e) or style)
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
        if fmEl then
            LAYOUT.radio = { LAYOUT.x - 6, 841, 420, 112 }
            local r, pr = LAYOUT.radio, P.radio
            local key = table.concat({ r[1], r[2], pr.dx, pr.dy, pr.s, pr.sy, tostring(pr.on) }, ",")
            if key ~= S.fmPlaced then
                S.fmPlaced = key
                placeOne("radio", fmEl, r, 0, 0, true)
            end
        end
        shiftPartyRows(partyEl, gumUnderParty())

        local zmTitle = menu.vegaMode == "zm" and LAYOUT.titleImageMaterial
        if titleImg == nil or (titleImg == false and zmTitle and titleTries < 40) then
            titleTries = titleTries + 1
            if zmTitle and S.mats[zmTitle] == false then S.mats[zmTitle] = nil end
            local m = zmTitle and material(zmTitle)
            titleImg = false
            if m then
                titleImg = newEl("UIImage")
                S.setImage(titleImg, zmTitle)
                call(titleImg, "SetHandleMouse", false)
                call(titleImg, "addElementBefore", groups.modes)
            elseif menu.vegaMode ~= "zm" then
                titleImg = label(column, S.modeLabel(menu.vegaMode), 90, 96, 345, 100, 30, COLORS.textOn)
            end
        elseif titleImg and zmTitle and titleTries < 40 then
            titleTries = titleTries + 1
            S.mats[zmTitle] = nil
            local m = material(zmTitle)
            if m then call(titleImg, "setImage", m, 0) end
        end
        if titleImg then
            local t, b = P.titleimage, LAYOUT.titleimage
            placeScaled(titleImg, b[1] + t.dx, b[2] + t.dy + partyPush("titleimage", b[1] + t.dx, b[2] + t.dy, b[3] * t.s), b[3], b[4], t.s, t.sy)
            call(titleImg, "SetAlpha", (t.on and not columnOff) and 1 or 0)
        end
        if motdEl == nil and menu.vegaMode == "zm" then
            local b = LAYOUT.motd
            motdEl = newEl("UIElement")
            call(motdEl, "SetHandleMouse", false)
            local back = styledButton(motdEl, "", 0, 0, nil, true, b[3], b[4])
            call(back.element, "SetHandleMouse", false)
            call(back.element, "SetFocusable", false)
            S.motdRepaint = function()
                local id = S.elementStyleOf(S.panelStyleKeys.motd)
                pcall(paintButton, back, panelFocus(id or activeButtonStyle()), false, nil, false, id)
            end
            S.motdRepaint()
            label(motdEl, "MESSAGE OF THE DAY", 16, 12, b[3] - 32, 28, 24, COLORS.textOn)
            local lines = { "Thank you so much for checking out the Vega mod,", "Please report all issues directly to me either on",
                "twitter/x or on discord @Gauty40", "", "and please, have a very Merry Christmas!" }
            for i, t in ipairs(lines) do label(motdEl, t, 16, 44 + (i - 1) * 18, b[3] - 32, 18, 15, COLORS.text) end
            local m = material("vega_motd_tree")
            if m then
                local photo = newEl("UIImage")
                place(photo, (b[3] - 186) / 2, 140, 186, 331)
                S.setImage(photo, "vega_motd_tree")
                call(motdEl, "addElement", photo)
            end
            call(motdEl, "addElementBefore", groups.modes)
        end
        if motdEl then
            local b, m = LAYOUT.motd, P.motd
            m.dx = math.max(-b[1], math.min(1920 - b[1] - b[3] * m.s, m.dx))
            m.dy = math.max(-b[2], math.min(1080 - b[2] - b[4] * m.sy, m.dy))
            placeOne("motd", motdEl, b, 0, 0, true)
            call(motdEl, "SetAlpha", (current() == 0 and m.on) and 1 or 0)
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
                dy = math.max(-by, math.min(1080 - by - b[4] * sy, dy))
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
        pcall(function() tabs:FocusTab(controller, index, focusType) end)
    end
    returnFromCrates = function()
        if current() ~= cratesTab or call(column, "getParent") ~= menu then return false end
        openTab(0)
        paint()
        return true
    end
    local function uiRoot()
        local getRoot = get(rawget(_G, "LUI"), "GetRoot")
        local ok, root = false, nil
        if type(getRoot) == "function" then ok, root = pcall(getRoot) end
        return ok and root or menu
    end
    local function findMatchButton()
        return findById(uiRoot(), "FindAMatchButton")
    end
    local function selectMatch()
        local fam = findMatchButton()
        if fam == nil then return end
        pcall(function() fam:processEvent({ name = "button_action", controller = controller }) end)
    end
    local function openAugments()
        local cmd = get(get(rawget(_G, "ZMAUGMENT"), "Commands"), "enteraugmentlandingmenu")
        if cmd == nil then return end
        pcall(function() cmd:Execute(controller) end)
    end
    local function openCustomPerks()
        local toggles = rawget(_G, "BO7PerkToggles")
        if toggles == nil or type(toggles.open) ~= "function" then return end
        pcall(toggles.open, menu, controller, true)
    end
    local function openEnhancements()
        closeFlyouts()
        local enhancements = rawget(_G, "VegaEnhancements")
        if enhancements and type(enhancements.open) == "function" then
            local ok, err = pcall(enhancements.open, menu, controller)
            if not ok then
                call(menu, "processEvent", { name = "gain_focus", controller = controller })
            end
        end
    end
    local function openGuide()
        closeFlyouts()
        local enhancements = rawget(_G, "VegaEnhancements")
        if enhancements and type(enhancements.openGuide) == "function" then
            if not pcall(enhancements.openGuide, menu, controller) then
                call(menu, "processEvent", { name = "gain_focus", controller = controller })
            end
        end
    end
    local function openMods()
        local mods = rawget(_G, "VegaModsMenu")
        if mods == nil or type(mods.open) ~= "function" then return end
        pcall(mods.open, menu, controller)
    end
    local function press(index)
        S.returnFocus = focused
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
            if S.pending ~= target then return end
            tries = tries + 1
            local m = findById(uiRoot(), "ZMMatchSelection")
            if m then
                pcall(matchMenu, m, controller)
            elseif tries < 30 then
                later(150, watch)
            else
                S.pending = nil
            end
        end
        watch = function()
            pcall(step)
        end
        pcall(later, 150, watch)
    end
    local function launchMode(target, looted)
        local stash = rawget(_G, "OutbreakStash")
        if target == "OUTBREAK" and not looted and type(stash) == "table" and type(stash.open) == "function" then
            local ok, opened = pcall(stash.open, menu, controller, function() launchMode(target, true) end)
            if ok and opened then return end
        end
        local fz = rawget(_G, "FateZMLaunch")
        if type(fz) == "table" then fz.outbreakOnly = target == "OUTBREAK" or nil end
        if target == "OUTBREAK" then target = "STANDARD" end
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
        if name == "party" then

            if S.mode == "zm" then return pb[1], pb[2], pb[3], math.min(pb[4], LAYOUT.partyFirstRow + 3 * LAYOUT.partyRow + 10) end
            return pb[1], pb[2], pb[3], pb[4]
        end
        local xb = LAYOUT[name]
        if name == "back" then
            local px, py = math.max(0, (150 - xb[3]) / 2), math.max(0, (96 - xb[4]) / 2)
            return xb[1] - px, xb[2] - py, xb[3] + 2 * px, xb[4] + 2 * py
        end
        if name == "doublexp" or name == "settings" or name == "logo" or name == "titleimage" or name == "motd" then return xb[1], xb[2], xb[3], xb[4] end
        if name == "invite" then return LAYOUT.invite[1], LAYOUT.invite[2], inviteW, LAYOUT.h end
        if name == "radio" then local r = LAYOUT.radio or { 126, 820, 420, 112 }; return r[1], r[2], r[3], r[4] end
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
        local function handle(e, seg, onDrop)
            local gx, gy, s, sy = toScreen(seg, e.x, e.y)
            local gw, gh = e.w * s, LAYOUT.h * sy
            local g = newEl("UIButton")
            call(g, "SetFocusable", true)
            call(g, "SetHandleMouse", true)
            place(g, gx, gy, gw, gh)
            frame(g, gw, gh, COLORS.bar)
            local down, lx, ly, ox, oy = false, 0, 0, 0, 0
            local function onDown(_, ev)
                if S.lobbyEdit then return end
                if ev and ev.inside == false then return end
                down, ox, oy, lx, ly = true, 0, 0, units(ev)
                return true
            end
            local function onDrag(_, ev)
                if not down then return end
                local x, y = units(ev)
                if S.toolbarAvoid then S.toolbarAvoid(y) end
                ox, oy, lx, ly = ox + x - lx, oy + y - ly, x, y
                place(g, gx + ox, gy + oy, gw, gh)
            end
            local function onUp()
                if not down then return end
                down = false
                onDrop(gx + ox + gw / 2, gy + oy + gh / 2)
            end
            for _, n in ipairs({ "leftmousedown", "mousedownleft" }) do call(g, "registerEventHandler", n, onDown) end
            for _, n in ipairs({ "mousedrag", "MouseDrag" }) do call(g, "registerEventHandler", n, onDrag) end
            for _, n in ipairs({ "leftmouseup", "mouseupleft", "mouse_capture_lost" }) do call(g, "registerEventHandler", n, onUp) end
            call(dragLayer, "addElement", g)
        end
        for _, e in ipairs(movable) do
            handle(e, e.list == 2 and "additional" or "modes", function(cx, cy) dropButton(e, cx, cy) end)
        end
    end
    S.relayoutDrag = function() if dragLayer and editor then editButtons() end end
    toggleEdit = function()
        if editor then
            call(editor, "SetAlpha", 0)
            call(editor, "closeTree")
            call(editor, "RemoveFromParent")
            for _, o in ipairs(groupBoxes) do call(o, "SetAlpha", 0); dispose(o) end
            call(dragLayer, "SetAlpha", 0)
            call(dragLayer, "closeTree")
            call(dragLayer, "RemoveFromParent")
            editor, groupBoxes, dragLayer, S.editing = nil, {}, nil, false
            S.editBack = nil
            S.toolbarAvoid = nil
            S.styleTarget = nil
            S.lobbyEdit = nil
            S.lobbyToggleLabel = nil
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
        S.editBack = function() if S.editing then toggleEdit() end end
        box(editor, 0, 0, 1920, 1080, 0x000000, 0.3)
        if S.snap then
            local G = LAYOUT.grid
            for i = 0, math.floor(1920 / G) do box(editor, i * G, 0, 1, 1080, COLORS.frameFocus, i % 4 == 0 and 0.22 or 0.08) end
            for i = 0, math.floor(1080 / G) do box(editor, 0, i * G, 1920, 1, COLORS.frameFocus, i % 4 == 0 and 0.22 or 0.08) end
        end

        local toolbar = newEl("UIElement")
        local function placeToolbar() place(toolbar, 0, S.toolbarLow and 888 or 0, 1920, 1080); if S.placeDone then S.placeDone() end end
        placeToolbar()
        S.toolbarAvoid = function(y)
            if not S.toolbarLow and y < 200 then S.toolbarLow = true; placeToolbar()
            elseif S.toolbarLow and y > 870 then S.toolbarLow = false; placeToolbar() end
        end
        local sectionBoxes = {}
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
            label(o, name == "additional" and "GAME MODES" or string.upper(name), 6, 4, bw - 12, 20, 16, COLORS.textOn)
            call(o, "SetHandleMouse", true)
            local down, lx, ly, rx, ry = false, 0, 0, 0, 0
            local il, it, ib = 0, 0, 0
            if name == "additional" or name == "weapons" then il, it, ib = 6, 28, 4
            elseif inGroup then il, it, ib = 6, 4, 4 end
            local function snapPos()
                if not S.snap then return end
                local G = LAYOUT.grid
                p.dx = math.floor((bx + p.dx + il * p.s) / G + 0.5) * G - il * p.s - bx
                p.dy = math.floor((by + p.dy + it * p.sy) / G + 0.5) * G - it * p.sy - by
            end
            local function onDown(_, ev)
                if S.lobbyEdit then return end
                if ev and ev.inside == false then return end
                down, rx, ry, lx, ly = true, p.dx, p.dy, units(ev)
                return true
            end
            local function onDrag(_, ev)
                if not down then return end
                local x, y = units(ev)
                if S.toolbarAvoid then S.toolbarAvoid(y) end
                rx = math.max(40 - bx - bw, math.min(1880 - bx, rx + x - lx))
                ry = math.max(40 - by - bh, math.min(1040 - by, ry + y - ly))
                if name == "extras" then
                    local cb = colBox.extras
                    if cb then
                        rx = math.max(-cb[1], math.min(1920 - cb[1] - cb[3] * p.s, rx))
                        ry = math.max(-cb[2], math.min(1080 - cb[2] - cb[4] * p.sy, ry))
                    end
                end
                lx, ly = x, y
                p.dx, p.dy = rx, ry
                snapPos()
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

            local tintKey = (name == "gums" and "gumrgb") or (name == "party" and "namergb") or nil
            local headRight = inGroup and bw or (bw - 72)
            if tintKey then
                local longest = ""
                for i = 1, S.tintCount do
                    local text = "COLOUR: " .. S.tintLabel(i)
                    if #text > #longest then longest = text end
                end
                local aw, mw = math.floor(15 * 0.62) + 36, math.floor(#longest * 15 * 0.62) + 36
                local rx = bw - 66 - 6 - aw
                local mx = rx - 6 - mw
                local mid = styledButton(o, "COLOUR: " .. S.tintLabel(S.tintIndex(tintKey)), mx, 0, nil, true, mw)
                local function cycleTint(direction)
                    local i = (S.tintIndex(tintKey) - 1 + direction) % S.tintCount + 1
                    storeSet(tintKey, S.tintValue(i))
                    call(mid.text, "setText", "COLOUR: " .. S.tintLabel(i))
                    stylePanels(tintKey == "gumrgb" and gums or partyEl, tintKey)
                    return true
                end
                local l = styledButton(o, "<", mx - 6 - aw, 0, nil, true, aw)
                headRight = mx - 12 - aw
                local r = styledButton(o, ">", rx, 0, nil, true, aw)
                call(mid.element, "registerEventHandler", "button_action", function() return cycleTint(1) end)
                call(l.element, "registerEventHandler", "button_action", function() return cycleTint(-1) end)
                call(r.element, "registerEventHandler", "button_action", function() return cycleTint(1) end)
            end

            local rw = math.floor(5 * 15 * 0.62) + 36
            local boxReset = styledButton(o, "RESET", headRight - rw, 0, nil, true, rw)
            call(boxReset.element, "registerEventHandler", "button_action", function()
                local d = parsePos(nil)
                p.dx, p.dy, p.s, p.sy = d[name].dx, d[name].dy, d[name].s, d[name].sy
                save()
                toggleEdit()
                buildButtons(); applyLayout(); paint()
                toggleEdit()
                return true
            end)
            if not inGroup then
                local t = styledButton(o, p.on and "ON" or "OFF", bw - 66, 0, nil, true)
                call(t.element, "registerEventHandler", "button_action", function()
                    p.on = not p.on
                    call(t.text, "setText", p.on and "ON" or "OFF")
                    applyLayout(); paint(); save()
                    return true
                end)
            end
            local function snapScale(v, size, inset)
                v = math.max(0.4, math.min(2, v))
                if not S.snap then return math.floor(v * 20 + 0.5) / 20 end
                local G, inner = LAYOUT.grid, size - inset
                return math.max(G, math.floor(v * inner / G + 0.5) * G) / inner
            end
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
                    if S.lobbyEdit then return end
                    if ev and ev.inside == false then return end
                    sizing, s0, sy0 = true, p.s, p.sy
                    mx, my = units(ev)
                    return true
                end
                local function sizeDrag(_, ev)
                    if not sizing then return end
                    local x, y = units(ev)
                    if S.toolbarAvoid then S.toolbarAvoid(y) end
                    local gx, gy = (x - mx) / bw, (y - my) / bh
                    if kind == "both" then
                        local grow = (gx + gy) / 2
                        p.s, p.sy = snapScale(s0 + grow, bw, il * 2), snapScale(sy0 + grow, bh, it + ib)
                    elseif kind == "x" then
                        p.s = snapScale(s0 + gx, bw, il * 2)
                    else
                        p.sy = snapScale(sy0 + gy, bh, it + ib)
                    end
                    snapPos()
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
            sectionBoxes[#sectionBoxes + 1] = o
        end
        editButtons()
        local lobbyLayer = newEl("UIElement")
        lobbyLayer.id = "BO7ZMLobbyEditLayer"
        place(lobbyLayer, 0, 0, 1920, 1080)
        call(editor, "addElement", lobbyLayer)
        call(lobbyLayer, "SetAlpha", 0)
        local lobbyBackdrop = box(lobbyLayer, 0, 0, 1920, 1080, 0x05060a, 0.45)
        call(lobbyBackdrop, "SetHandleMouse", true)
        label(lobbyLayer, "PRE-MATCH LOADING SCREEN  -  COUNTDOWN HIDDEN WHILE EDITING", 40, 196, 1100, 24, 18, COLORS.textOn)
        label(lobbyLayer, "DRAG THE BOXES TO POSITION THE LOBBY WIDGETS  -  APPLY / ESC RETURNS TO THE MAIN MENU", 40, 220, 1400, 20, 15, COLORS.textOn)
        local lobbyBoxes, lobbyToggles, lobbyTexts = {}, {}, {}
        local function saveLobby()
            saveLobbyPos()
        end
        local function lobbyPut(name)
            local el, b, p = lobbyBoxes[name], LAYOUT.lobby[name], lobbyPos()[name]
            if not el or not b or not p then return end
            place(el, b[1] + p.dx, b[2] + p.dy, b[3] * p.s, b[4] * p.sy)
            call(el, "SetAlpha", p.on and 1 or 0.25)
            local t = lobbyTexts[name]
            if t then call(t, "setText", p.on and "ON" or "OFF") end
        end
        for _, name in ipairs(LOBBY_SECTIONS) do
            local b, p = LAYOUT.lobby[name], lobbyPos()[name]
            local o = newEl("UIButton")
            call(o, "SetFocusable", true)
            call(o, "SetHandleMouse", true)
            place(o, b[1] + p.dx, b[2] + p.dy, b[3] * p.s, b[4] * p.sy)
            box(o, 0, 0, b[3], b[4], COLORS.glow, 0.25)
            frame(o, b[3], b[4], COLORS.frameFocus)
            label(o, string.upper(name == "card" and "MAP / COUNTDOWN" or name), 6, 4, b[3] - 80, 20, 16, COLORS.textOn)
            local down, lx, ly, ox, oy, dx0, dy0 = false, 0, 0, 0, 0, 0, 0
            local function onDown(_, ev)
                if not S.lobbyEdit then return end
                if ev and ev.inside == false then return end
                local x, y = units(ev)
                down, ox, oy, lx, ly, dx0, dy0 = true, 0, 0, x, y, p.dx, p.dy
                return true
            end
            local function onDrag(_, ev)
                if not S.lobbyEdit or not down then return end
                local x, y = units(ev)
                if S.toolbarAvoid then S.toolbarAvoid(y) end
                ox, oy, lx, ly = ox + x - lx, oy + y - ly, x, y
                local nx, ny = b[1] + dx0 + ox, b[2] + dy0 + oy
                local G = LAYOUT.grid
                if S.snap then nx, ny = math.floor(nx / G + 0.5) * G, math.floor(ny / G + 0.5) * G end
                p.dx, p.dy = nx - b[1], ny - b[2]
                lobbyPut(name)
            end
            local function onUp()
                if not down then return end
                down = false
                saveLobby()
            end
            for _, n in ipairs({ "leftmousedown", "mousedownleft" }) do call(o, "registerEventHandler", n, onDown) end
            for _, n in ipairs({ "mousedrag", "MouseDrag" }) do call(o, "registerEventHandler", n, onDrag) end
            for _, n in ipairs({ "leftmouseup", "mouseupleft", "mouse_capture_lost" }) do call(o, "registerEventHandler", n, onUp) end
            local toggle = styledButton(o, p.on and "ON" or "OFF", b[3] - 66, 0, nil, true)
            lobbyToggles[name] = toggle.element
            lobbyTexts[name] = toggle.text
            call(toggle.element, "registerEventHandler", "button_action", function()
                p.on = not p.on
                call(toggle.text, "setText", p.on and "ON" or "OFF")
                lobbyPut(name)
                saveLobby()
                return true
            end)
            call(lobbyLayer, "addElement", o)
            lobbyBoxes[name] = o
        end
        local function resetLobbyLayout()
            local current = lobbyPos()
            for _, n in ipairs(LOBBY_SECTIONS) do
                local p = current[n]
                p.dx, p.dy, p.on, p.s, p.sy = 0, 0, true, 1, 1
            end
            saveLobbyPos()
            for _, n in ipairs(LOBBY_SECTIONS) do lobbyPut(n) end
        end
        local function applyLobbyMode(on)
            S.lobbyEdit = on and true or false
            call(lobbyLayer, "SetAlpha", on and 1 or 0)
            call(lobbyBackdrop, "SetHandleMouse", on and true or false)
            for _, o in ipairs(sectionBoxes) do call(o, "SetAlpha", on and 0 or 1) end
            for _, o in pairs(lobbyBoxes) do
                call(o, "SetHandleMouse", on and true or false)
                call(o, "SetFocusable", on and true or false)
            end
            for _, o in pairs(lobbyToggles) do call(o, "SetHandleMouse", on and true or false); call(o, "SetFocusable", on and true or false) end
            if S.lobbyToggleLabel then call(S.lobbyToggleLabel, "setText", on and "CLOSE LOADING SCREEN" or "EDIT LOADING SCREEN") end
        end
        S.applyLobbyMode = applyLobbyMode
        applyLobbyMode(false)
        call(editor, "addElement", toolbar)
        local function ctl(text, x, y) return styledButton(toolbar, text, x, y, nil, true) end
        local rowX = 440
        local function nextCtl(text) local b = ctl(text, rowX, 42); rowX = rowX + b.w + 6; return b end

        box(toolbar, 430, 0, 1180, 188, 0x05060a, 0.72)
        label(toolbar, "DRAG A BOX TO MOVE IT  -  CORNER / RIGHT / BOTTOM TABS TO RESIZE  -  ON/OFF SHOWS OR HIDES IT", 440, 4, 1040, 18, 14, COLORS.textOn)
        label(toolbar, "DRAG A MODE BUTTON INTO OR OUT OF GAME MODES", 440, 20, 1040, 18, 14, COLORS.textOn)
        local alignNow = S.storeGet("zmalign") or "left"
        local align = nextCtl("ALIGN: " .. string.upper(alignNow))
        call(align.element, "registerEventHandler", "button_action", function()
            local nextAlign = ({ left = "center", center = "right", right = "left" })[alignNow] or "left"
            storeSet("zmalign", nextAlign == "left" and "" or nextAlign)
            toggleEdit()
            buildButtons(); applyLayout(); paint()
            toggleEdit()
            return true
        end)
        local done = ctl("APPLY  [ESC / B]", 0, 0)
        S.doneMinX, S.placeReset = nil, nil
        S.placeDone = function()
            place(done.element, math.max(1460 - done.w - 8, S.doneMinX or 0), S.toolbarLow and 8 or (188 - done.h - 8), done.w, done.h)
            if S.placeReset then S.placeReset() end
        end
        S.placeDone()
        call(done.element, "registerEventHandler", "button_action", function() toggleEdit(); return true end)
        local grid = nextCtl(S.snap and "GRID ON" or "GRID OFF")
        call(grid.element, "registerEventHandler", "button_action", function()
            S.snap = not S.snap
            toggleEdit(); toggleEdit()
            return true
        end)
        local eqw = nextCtl(S.storeGet("zmeqw") ~= "0" and "EQUAL WIDTH: ON" or "EQUAL WIDTH: OFF")
        call(eqw.element, "registerEventHandler", "button_action", function()
            storeSet("zmeqw", S.storeGet("zmeqw") ~= "0" and "0" or "")
            toggleEdit()
            buildButtons(); applyLayout(); paint()
            toggleEdit()
            return true
        end)
        local mpv = nextCtl(S.storeGet("vegamp") == "0" and "VEGA IN MP: OFF" or "VEGA IN MP: ON")
        call(mpv.element, "registerEventHandler", "button_action", function()
            storeSet("vegamp", S.storeGet("vegamp") == "0" and "1" or "0")
            toggleEdit(); toggleEdit()
            return true
        end)
        local reset = ctl("RESET", 0, 0)
        S.resetW = reset.w
        S.placeReset = function()
            local dx = math.max(1460 - done.w - 8, S.doneMinX or 0)
            place(reset.element, dx - reset.w - 6, S.toolbarLow and 8 or (188 - done.h - 8), reset.w, reset.h)
        end
        S.placeReset()
        call(reset.element, "registerEventHandler", "button_action", function()
            local d = parsePos(nil)
            for _, n in ipairs(SECTIONS) do P[n].dx, P[n].dy, P[n].on, P[n].s, P[n].sy = d[n].dx, d[n].dy, d[n].on, d[n].s, d[n].sy end
            btnOrder = parseOrder(nil)
            S.btnSaved = orderString(btnOrder)
            storeSet("zmbtn", S.btnSaved)
            storeSet("zmalign", "")
            storeSet("zmeqw", "")
            storeSet("zmbst", "")
            S.lpos = nil
            storeSet(LOBBY_KEY, "")
            S.btnStyleChoice = "xmas"
            storeSet("btnstyle", "xmas")
            pcall(S.profileThemeSet, "xmas")
            S.elStyleMap = nil
            S.alignShown = nil
            save()
            toggleEdit()
            buildButtons(); applyLayout(); paint()
            stylePanels(partyEl, "namergb"); stylePanels(gums, "gumrgb"); pcall(S.styleChallenges, challengesEl); if S.motdRepaint then pcall(S.motdRepaint) end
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
            pcall(S.profileThemeSet, "auto")
            applyLayout(); paint()
            stylePanels(partyEl, "namergb"); stylePanels(gums, "gumrgb"); pcall(S.styleChallenges, challengesEl); if S.motdRepaint then pcall(S.motdRepaint) end
            toggleEdit();toggleEdit()
            return true
        end)
        local lobbyBtn = nextCtl("EDIT LOADING SCREEN")
        S.lobbyToggleLabel = lobbyBtn.text
        call(lobbyBtn.element, "registerEventHandler", "button_action", function()
            applyLobbyMode(not S.lobbyEdit)
            return true
        end)
        local resetLobbyBtn = nextCtl("RESET LS")
        call(resetLobbyBtn.element, "registerEventHandler", "button_action", function()
            resetLobbyLayout()
            return true
        end)
        call(done.element, "setPriority", 50)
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
        for _, id in ipairs(S.pickableStyleIds()) do
            local text = "BUTTONS: AUTO (" .. tostring(styles[id].label or id):upper() .. ")"
            if #text > #longest then longest = text end
        end
        local styleX = 497 + bg.w + 63
        local styleButton = ctl(longest, styleX + 51, 72)
        call(styleButton.text, "setText", styleText())
        local function cycleStyle(direction)
            local options = S.pickableStyleIds()
            table.insert(options, 1, "auto")
            local index = 1
            for i, id in ipairs(options) do if id == S.buttonStyleChoice() then index = i; break end end
            S.btnStyleChoice = options[(index - 1 + direction) % #options + 1]
            storeSet("btnstyle", S.btnStyleChoice)
            pcall(S.profileThemeSet, S.btnStyleChoice)
            if leavePreset(true) then applyLayout() end
            paint()
            stylePanels(partyEl, "namergb"); stylePanels(gums, "gumrgb"); pcall(S.styleChallenges, challengesEl); if S.motdRepaint then pcall(S.motdRepaint) end
            call(styleButton.text, "setText", styleText())
            return true
        end
        local styleLeft = ctl("<", styleX, 72)
        local styleRight = ctl(">", styleX + 57 + styleButton.w, 72)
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

        local panelsBtn = ctl("THEMED PANELS: OFF", 440, 102)
        local function panelsText() return "THEMED PANELS: " .. (S.panelsThemed() and "ON" or "OFF") end
        call(panelsBtn.text, "setText", panelsText())
        call(panelsBtn.element, "registerEventHandler", "button_action", function()
            storeSet("panelstyle", S.panelsThemed() and "0" or "1")
            call(panelsBtn.text, "setText", panelsText())
            stylePanels(partyEl, "namergb"); stylePanels(gums, "gumrgb"); pcall(S.styleChallenges, challengesEl); if S.motdRepaint then pcall(S.motdRepaint) end
            return true
        end)
        pcall(function()
            panelsBtn.element.navigation = { up = above[2].element }
            for _, b in ipairs(above) do b.element.navigation.down = panelsBtn.element end
        end)
        local pauseBtn = ctl("CUSTOM INGAME PAUSE MENU: OFF", panelsBtn.x + panelsBtn.w + 18, 102)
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
        local music
        if menu.vegaMode == "zm" then
            music = ctl("MENU MUSIC: DAMNED (BO2)", pauseBtn.x + pauseBtn.w + 18, 102)
            local function refreshMusicLabel()
                call(music.text, "setText", "MENU MUSIC: " .. S.menuMusicLabel())
            end
            refreshMusicLabel()
            call(music.element, "registerEventHandler", "button_action", function()
                S.toggleMenuMusic()
                refreshMusicLabel()
                return true
            end)
            pcall(function()
                music.element.navigation = { up = pauseBtn.element }
                pauseBtn.element.navigation.down = music.element
            end)
        end
        local VC = rawget(_G, "VegaCursor")
        if VC then
            local prev = music or pauseBtn
            local cursorBtn = ctl("CURSOR: CHRISTMAS", prev.x + prev.w + 18, 102)
            call(cursorBtn.text, "setText", "CURSOR: " .. VC.THEMES[VC.index()].name)
            call(cursorBtn.element, "registerEventHandler", "button_action", function()
                call(cursorBtn.text, "setText", "CURSOR: " .. VC.cycle(1))
                return true
            end)
            pcall(function()
                cursorBtn.element.navigation = { left = prev.element }
                prev.element.navigation.right = cursorBtn.element
            end)
        end

        if menu.vegaMode == "zm" then
            local function targets()
                local list = {}
                for _, e in ipairs(all) do if (e.name or "") ~= "" then list[#list + 1] = e end end
                for _, e in ipairs(inviteParts) do list[#list + 1] = e end
                list[#list + 1] = S.panelStyleKeys.namergb
                list[#list + 1] = S.panelStyleKeys.gumrgb
                list[#list + 1] = S.panelStyleKeys.radio
                list[#list + 1] = S.panelStyleKeys.challenges
                list[#list + 1] = S.panelStyleKeys.motd
                return list
            end
            local function keyOf(e) return e.styleKey or e.name or "" end
            local function styleLabel(id) return id and tostring(BUTTON_STYLES[id] and BUTTON_STYLES[id].label or id):upper() or "GLOBAL" end
            local longest, styleLongest = "ELEMENT: PARTY SETTINGS", "STYLE: GLOBAL"
            for _, e in ipairs(targets()) do
                local t = ("ELEMENT: " .. keyOf(e)):sub(1, 30)
                if #t > #longest then longest = t end
            end
            for _, id in ipairs(pickableStyleIds()) do
                local t = ("STYLE: " .. styleLabel(id)):sub(1, 28)
                if #t > #styleLongest then styleLongest = t end
            end
            label(toolbar, "PER BUTTON THEME", 440, 134, 400, 18, 15, COLORS.textOn)
            local function ctlS(t, x, w) return styledButton(toolbar, t, x, 156, nil, true, w, 22) end
            local elBtn = ctlS(longest:sub(1, 24), 468, 210)
            local stX = 468 + 210 + 4 + 22 + 12
            local stBtn = ctlS(styleLongest:sub(1, 22), stX + 26, 190)
            local function show()
                local list = targets()
                S.styleTargetIdx = math.max(1, math.min(#list, S.styleTargetIdx or 1))
                local e = list[S.styleTargetIdx]
                S.styleTarget = e
                call(elBtn.text, "setText", ("ELEMENT: " .. (e and keyOf(e) or "NONE")):sub(1, 24))
                call(stBtn.text, "setText", ("STYLE: " .. styleLabel(S.elementStyleOf(e))):sub(1, 22))
                paint()
            end
            local function stepElement(d)
                local n = #targets()
                if n > 0 then S.styleTargetIdx = ((S.styleTargetIdx or 1) - 1 + d) % n + 1 end
                show()
                return true
            end
            local function stepStyle(d)
                local e = S.styleTarget
                if not e then return true end
                local opts, cur, at = { false }, S.elementStyleOf(e) or false, 1
                for _, id in ipairs(pickableStyleIds()) do opts[#opts + 1] = id end
                for k, v in ipairs(opts) do if v == cur then at = k end end
                local nextId = opts[(at - 1 + d) % #opts + 1]
                S.setElementStyle(keyOf(e), nextId or nil)
                if e.panelKey == "radio" then if S.fmRepaint then pcall(S.fmRepaint, false) end
                elseif e.panelKey == "challenges" then pcall(S.styleChallenges, challengesEl); if S.motdRepaint then pcall(S.motdRepaint) end
                elseif e.panelKey == "motd" then if S.motdRepaint then pcall(S.motdRepaint) end
                elseif e.panelKey then stylePanels(e.panelKey == "gumrgb" and gums or partyEl, e.panelKey) end
                show()
                return true
            end
            local eL, eR = ctlS("<", 440, 24), ctlS(">", 468 + elBtn.w + 4, 24)
            local sL, sR = ctlS("<", stX, 22), ctlS(">", stX + 26 + stBtn.w + 4, 22)
            call(elBtn.element, "registerEventHandler", "button_action", function() return stepElement(1) end)
            call(eL.element, "registerEventHandler", "button_action", function() return stepElement(-1) end)
            call(eR.element, "registerEventHandler", "button_action", function() return stepElement(1) end)
            call(stBtn.element, "registerEventHandler", "button_action", function() return stepStyle(1) end)
            call(sL.element, "registerEventHandler", "button_action", function() return stepStyle(-1) end)
            call(sR.element, "registerEventHandler", "button_action", function() return stepStyle(1) end)

            local resetAll = ctlS("RESET PBT", sR.x + sR.w + 12, 96)
            S.doneMinX = resetAll.x + resetAll.w + 18 + (S.resetW or 82) + 6
            if S.placeDone then S.placeDone() end
            call(resetAll.element, "registerEventHandler", "button_action", function()
                storeSet("zmbst", "")
                S.elStyleMap = nil
                stylePanels(partyEl, "namergb"); stylePanels(gums, "gumrgb"); pcall(S.styleChallenges, challengesEl); if S.motdRepaint then pcall(S.motdRepaint) end
                if S.fmRepaint then pcall(S.fmRepaint, false) end
                show()
                return true
            end)
            show()
        end
        if S.lobbyEdit then applyLobbyMode(true) end
    end
    local function buildInvite()
        local social = get(get(rawget(_G, "LUI"), "Commands"), "Social")
        local function runCommand(name)
            return function(c)
                pcall(function() get(social, name):Execute(c) end)
            end
        end
        local function pressNative(field)
            return function(c)
                local nb = nativeInvite and get(call(nativeInvite, "getParent"), field)
                if nb == nil then return end
                pcall(function() nb.allowEventForInvisibleElement = true end)
                pcall(function() nb:processEvent({ name = "button_action", controller = c }) end)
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
            e.controller = controller

            e.styleKey = part[1] ~= "" and part[1] or (part[3] == "icon_global_options" and "PARTY SETTINGS" or "PARTY CODE")
            if part[3] then
                local icon = newEl("UIImage")
                place(icon, (e.w - 24) / 2, (LAYOUT.h - 24) / 2, 24, 24)
                S.setImage(icon, part[3])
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

        local align = (storeGet("zmalign") or "left") .. (storeGet("zmeqw") or "1")
        if S.alignShown and align ~= S.alignShown then buildButtons(); applyLayout(); paint() end
        S.alignShown = align
        local styleNow = (storeGet("btnstyle") or "auto") .. "|" .. (storeGet("zmbst") or "")
        if S.styleShown and styleNow ~= S.styleShown then
            S.btnStyleChoice, S.elStyleMap = nil, nil
            paint()
            if S.fmRepaint then pcall(S.fmRepaint, false) end
        end
        S.styleShown = styleNow

        if saved and posString(parsePos(saved)) ~= posString(P) then
            local n = parsePos(saved)
            for _, k in ipairs(SECTIONS) do P[k].dx, P[k].dy, P[k].on, P[k].s, P[k].sy = n[k].dx, n[k].dy, n[k].on, n[k].s, n[k].sy end
            applyLayout()
        end
    end

    S.refreshLayout = function() if menu.vegaMode == "zm" then refreshSaved() end end
    local function findNativeInvite()
        if S.hideHeaderDetails then S.hideHeaderDetails(menu) end
        if S.makeOpaque then S.makeOpaque(uiRoot(), current() == careerTab) end
        local logo = findById(findById(menu, "MenuTitle"), "headers")
        if logo and logo ~= logoEl then logoEl, touched.logo = logo, nil end
        local arrow = findById(findById(menu, "MenuTitle"), "BackButtonArrow")
        if arrow and arrow ~= backEl then backEl, touched.back = arrow, nil; stockRect(arrow) end
        if current() ~= 0 then return end
        if not alive(nativeInvite) then
            S.inviteMisses = (S.inviteMisses or 0) + 1
            if S.inviteMisses % 5 == 1 then
                local found = findById(uiRoot(), "container.invitebutton")
                nativeInvite = found or nativeInvite
                if found then S.inviteMisses = 0 end
            end
        end
        local page = alive(S.zmPlayMenu) and S.zmPlayMenu or findById(uiRoot(), "ZMPlayMenu")
        S.zmPlayMenu = page
        local bar = page and (get(page, "helperbar") or findById(page, "helperbar"))
        if bar and bar ~= voiceEl then voiceEl, touched.voice = bar, nil end
        local info = findById(menu, "GlobalPlayerInfo")
        if info and info ~= settingsEl then settingsEl, touched.settings = info, nil end
    end
    buildButtons = function()
        closeFlyouts()
        for _, e in ipairs(all) do call(e.element, "SetAlpha", 0); dispose(e.element) end
        all, buttons, movable, focused = {}, {}, {}, nil
        local count = tonumber(call(tabs, "GetTabsCount")) or 0
        local function widthOf(name) return math.floor(#name * LAYOUT.textSize * 0.62) + 36 end

        local equal = S.storeGet("zmeqw") ~= "0"
        local function makeButton(seg, name, x, y, action, tab, w)
            local entry = styledButton(groups[seg], name, x, y, S.storeGet("zmalign") or "left", nil, equal and w or nil)
            entry.seg = seg
            entry.controller = controller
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
                local back
                for _, f in ipairs(flyouts) do if f.open then back = f end end
                closeFlyouts()
                S.weaponsReturn = (back and menu.vegaMode == "zm") and { away = false, tries = 0, reopen = function()
                    openTab(0)
                    later(350, function() setFlyout(back, true) end, column)
                end } or nil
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
            items[#items + 1] = { name = "GAME MODES", sub = additionalSub, seg = "modes" }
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
        if menu.vegaMode == "zm" then items[#items + 1] = { name = "VEGA GUIDE", action = openGuide, seg = "extras" } end
        items[#items + 1] = { name = "EDIT LAYOUT", action = function() toggleEdit() end, seg = "extras" }
        if menu.vegaMode == "zm" and not rawget(_G, "VegaGuideShownThisSession") then
            rawset(_G, "VegaGuideShownThisSession", true)
            local guideTries = 0
            local function guideCheck()
                guideTries = guideTries + 1
                if S.editing then return end
                if guideTries < 2 then later(500, guideCheck, column); return end
                local enh = rawget(_G, "VegaEnhancements")
                if enh and type(enh.firstRunGuide) == "function" and not S.editing then pcall(enh.firstRunGuide, menu, controller, storeGet("vguide") == "1") end
            end
            later(500, guideCheck, column)
        end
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
            if equal then return LAYOUT.x end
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
            if equal then return flyX end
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
            buttons[i] = makeButton(item.seg, item.name, alignX(item.name), y, action, item.tab, widest)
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
                    fly.buttons[j] = makeButton(fly.group, sub.name, subX(item.sub, sub.name), sy, sub.action, nil, flyoutWidth(item.sub))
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
            if tries > 24 then return end
            local timer = call(column, "Wait", 250)
            if timer then timer.onComplete = frontSafe(build) end
            return
        end
        tagEl = label(column, glyphs(COLORS.seq, S.fx), 1606 + S.wideExtra(), 1064, 300, 16, 13, COLORS.text)
        call(tagEl, "SetAlignment", 2)
        creditEl = label(column, "", 1406 + S.wideExtra(), 1030, 500, 16, 13, COLORS.text)
        call(creditEl, "SetAlignment", 2)
        for i = 1, count do
            local tabText = string.upper(tabName(tabs, i))
            local entries = get(tabs, "_tabs")
            local entry = entries and entries[i]
            if menu.vegaMode == "zm" and (tabText == "CRATES" or isName(get(entry, "menuName"), "cratesmenu")) then
                cratesTab = i - 1
            end
            if tabText:find("OPERATORS", 1, true) or tabText:find("CAREER", 1, true) then hideOnTabs[i - 1] = true end
            if tabText:find("OPERATORS", 1, true) then operatorsTab = i - 1 end
            if tabText:find("CAREER", 1, true) then careerTab = i - 1 end
        end
        if cratesTab then
            cratesReturn = styledButton(menu, "BACK TO LOBBY", 900, 104, "left", false, 212)
            call(cratesReturn.element, "registerEventHandler", "button_action", returnFromCrates)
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
        if menu.vegaMode == "zm" then
            local okF, el = pcall(S.buildPeekFm)
            if okF and el then
                call(el, "addElementBefore", groups.modes)
                fmEl = el
                S.fmPlaced = nil
            end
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
            local okAway, awayTop = pcall(function()
                local stack = Engine.GetLuiRoot().flowManager.menuInfoStack
                return stack[#stack] and stack[#stack].name
            end)
            if okAway and awayTop ~= nil and not S.weaponsReturn and (isName(awayTop, "ZMMapSelection") or isName(awayTop, "ZMMatchSettings")) then
                local okNow, now = pcall(Engine.GetMilliseconds)
                S.menuAway = S.menuAway or (okNow and tonumber(now) or 0)
                local wait = call(column, "Wait", 250)
                if wait then wait.onComplete = frontSafe(poll) end
                return
            end
            S.partyCountCache = nil
            local strip = get(tabs, "_tabNavigator")
            call(strip, "SetAlpha", 0)
            call(strip, "SetHandleMouse", false)
            ticks = ticks + 1
            if page == nil or ticks % 10 == 1 then
                pcall(hookPage)
            end
            if ticks % 10 == 5 or ticks < 80 then refreshSaved() end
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
                local page
                pcall(function()
                    local stack = Engine.GetLuiRoot().flowManager.menuInfoStack
                    for i = #stack, 1, -1 do
                        local info = stack[i]
                        if info and isName(info.name, "MPWeaponMenu") then page = info.menu; break end
                    end
                end)
                if page == nil and (menu.vegaWeaponSearchAt or 0) <= ticks then
                    page = findById(uiRoot(), "MPWeaponMenu")
                    menu.vegaWeaponSearchAt = page == nil and ticks + 20 or 0
                end
                local child = page and call(page, "getFirstChild")
                while child ~= nil do
                    local okId, id = pcall(index, child, "id")
                    if okId and string.find(string.lower(tostring(id)), "8ff95c1ec3fa56ea", 1, true) then
                        weaponGrid = child
                        break
                    end
                    child = call(child, "getNextSibling")
                end
            end
            if weaponGrid then hideNative(weaponGrid) end
            local wr = S.weaponsReturn
            local okStack, topName = okAway, awayTop
            if wr then
                local onMain = okAway and awayTop ~= nil and isName(awayTop, "ZMMainMenu")
                wr.tries = wr.tries + 1
                if not onMain then wr.away = true
                elseif wr.away then
                    S.weaponsReturn = nil; pcall(wr.reopen)
                    okStack, topName = pcall(function()
                        local stack = Engine.GetLuiRoot().flowManager.menuInfoStack
                        return stack[#stack] and stack[#stack].name
                    end)
                elseif wr.tries > 40 then S.weaponsReturn = nil end
            end
            if okStack and topName ~= nil then
                local okNow, now = pcall(Engine.GetMilliseconds)
                now = okNow and tonumber(now) or 0
                if not isName(topName, "ZMMainMenu") then S.menuAway = S.menuAway or now
                elseif S.menuAway then
                    local wasAway = now - S.menuAway >= 500
                    S.menuAway = nil
                    if S.restoreMainBg then pcall(S.restoreMainBg) end
                    if wasAway and not wr then
                        later(300, function()
                            if S.editing or focused ~= nil or current() ~= 0 or get(rawget(_G, "VegaEnhancements"), "panel") or get(rawget(_G, "VegaModsMenu"), "panel") or get(rawget(_G, "OutbreakStash"), "panel") then return end
                            local target = S.returnFocus
                            if not (target and alive(target.element)) then target = buttons[1] end
                            if target and alive(target.element) then focusOn(target.element, nil, controller) end
                        end, column)
                    end
                end
            end
            if ticks % 5 == 3 and okStack and topName ~= nil and isName(topName, "ZMMainMenu") then
                local fm = get(rawget(_G, "LUI"), "FocusManager")
                local isFocused, inStack = get(fm, "IsFocusedElement"), get(fm, "IsInFocusStack")
                local lost = false
                local kbm = get(rawget(_G, "LUI"), "IsLastInputKeyboardMouse")
                local okK, usingMouse = false, false
                if type(kbm) == "function" then okK, usingMouse = pcall(kbm, controller) end
                if not (okK and usingMouse == true) and type(isFocused) == "function" and type(inStack) == "function" and not S.editing and current() == 0
                    and not get(rawget(_G, "VegaEnhancements"), "panel") and not get(rawget(_G, "VegaModsMenu"), "panel")
                    and not get(rawget(_G, "OutbreakStash"), "panel") then
                    local function has(el)
                        if el == nil then return false end
                        local okA, a = pcall(isFocused, el)
                        local okB, b = pcall(inStack, el)
                        return (okA and a == true) or (okB and b == true)
                    end
                    lost = not (has(partyEl) or has(challengesEl))
                    if lost then for _, e in ipairs(all) do if has(e.element) then lost = false; break end end end
                    if lost then for _, e in ipairs(inviteParts) do if has(e.element) then lost = false; break end end end
                end
                if lost and S.focusLost then
                    local target = S.returnFocus
                    if not (target and alive(target.element)) then target = buttons[1] end
                    if target and alive(target.element) then focusOn(target.element, nil, controller) end
                    S.focusLost = false
                else
                    S.focusLost = lost
                end
            end
            if ticks % 5 == 0 then stylePanels(partyEl, "namergb"); stylePanels(gums, "gumrgb") end
            if ticks % 2 == 0 then pcall(S.styleChallenges, challengesEl) end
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
S.fx = { 28, 61, 88, 94, 106 }

do
    local tag = rawget(_G, "VegaMenuTag")
    if type(tag) ~= "table" then tag = { ticks = 0 }; rawset(_G, "VegaMenuTag", tag) end
    local nowMs = (function()
        local okE, f = pcall(function() return rawget(_G, "Engine").GetMilliseconds end)
        if okE and type(f) == "function" then return function() local okT, v = pcall(f); return okT and tonumber(v) or nil end end
        return function() return nil end
    end)()
    local nextAt = 0
    tag.body = function()
        if not S.enabled then return true end
        local now = nowMs()
        if now then
            if now < nextAt then return true end
            nextAt = now + 1000
        else
            tag.ticks = tag.ticks + 1
            if tag.ticks % 60 ~= 0 then return true end
        end
        pcall(function()
            if gameLoading() then return end
            local getRoot = get(rawget(_G, "LUI"), "GetRoot")
            local root = type(getRoot) == "function" and getRoot() or nil
            if not root then return end
            if S.refitScreen() and tag.text then
                dispose(tag.text)
                tag.text = nil
            end
            local ok, parent = pcall(function() return tag.text:getParent() end)
            if root ~= tag.root or not ok or parent ~= root then
                tag.root = root
                tag.text = label(root, glyphs(COLORS.seq, S.fx), 1606 + 2 * S.wideExtra(), 1064, 300, 16, 13, COLORS.text)
                call(tag.text, "SetAlignment", 2)
            end
            call(tag.text, "SetAlpha", 0.7)
        end)
        return true
    end
    if not tag.queued then
        local frameWork = get(rawget(_G, "Frame"), "DoWork")
        if frameWork and get(frameWork, "Queue") then
            frameWork:Queue(function(...) return tag.body(...) end)
            tag.queued = true
        end
    end
end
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
                S.coverScreen(view)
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
        local menuMusic = name == "remember_us_menu_music" or S.customMenuMusicSelected()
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
        if type(build) ~= "function" or type(playVideo) ~= "function" or flags == nil then return end
        local ok, video = pcall(build, "cinematic", {controllerIndex = 0})
        if not ok or not video then return end
        S.video = video
        S.videoView, S.videoName = video, name
        call(video, "SetHandleMouse", false)
        S.coverScreen(video)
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
        if menuMusic and not S.customMenuMusicSelected() and type(playMusic) == "function" then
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
                    local wrapper = function(...)
                        if S.enabled and S.video and not S.nativeEndgame() and (S.mode == nil or S.modeEnabled()) then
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
        local soundtrackState
        if menuMusic then
            local musicState = get(rawget(_G, "GAMEMODE_SCRIPTBUNDLE_UTILS"), "getmusicstate")
            if type(musicState) == "function" then
                local okState, state = pcall(musicState)
                if okState then soundtrackState = state end
            end
        end
        local function playFromStart()
            local played, err = pcall(playVideo, "sat_zm_see_mv", flags, 0)
            elapsed = 0
            lastFrame, stalled, missing, ended = nil, 0, 0, 0
            if not played then S.stopVideo(); return false end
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
        if not okRoot or not root then return end
        local function watchVideo()
            if not S.enabled or S.video ~= video then
                call(root, "RemoveEventTimer", "vega_remember_us_watch")
                return
            end
            if gameLoading() then S.stopVideo(); return end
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
            elseif wrapped and menuMusic and not S.customMenuMusicSelected() then
                local playMusicAgain = get(engine, "PlayMusic")
                if type(playMusicAgain) == "function" and soundtrackState then pcall(playMusicAgain, soundtrackState) end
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
        pcall(function()
            return root:CreateEventTimer("vega_remember_us_watch", 250, {immediate = false, callbackFunc = safe(watchVideo)})
        end)
        return
    end
    book = book or (rawget(_G, "BO7MenuFlipbooks") or {})[name]
    S.token = S.token + 1
    S.bgShown = name
    if not book then
        call(image, "SetAlpha", 0)
        return
    end
    call(image, "SetAlpha", 1)
    if book.still or book.count <= 1 then
        S.setImage(image, book.prefix .. "0001")
    else
        play(image, book)
    end
end
S.setBackground = setBackground
function S.restoreMainBg()
    local main = S.mainBgImage
    if main == nil or S.bgImage == main or not alive(main) then return end
    S.bgImage = main
    if S.video then return end
    setBackground(S.bgShown or currentBackground())
end

local MENU_TRACKS = {
    damned_bo2 = { label = "DAMNED (BO2)", alias = "cin_ltm_camo_intro", hash = "a7c172263e7ef6db", ms = 194265 },
    damned_bwt6 = { label = "DAMNED - BWT6", alias = "cin_ltm_camo_outro", hash = "d0211f992e18dfb2", ms = 95101 },
}
local MENU_MUSIC_ORDER = { "default", "damned_bo2", "damned_bwt6" }
S.menuMusicTrack = function()
    if S.mode ~= "zm" then return nil end
    return MENU_TRACKS[storeGet("zmmusic") or "damned_bwt6"]
end
S.menuMusicLabel = function()
    local t = S.menuMusicTrack()
    return t and t.label or "DEFAULT"
end
S.customMenuMusicSelected = function()
    return S.menuMusicTrack() ~= nil
end

function S.stopMenuTrack()
    local late = S.menuTrackLate
    if not S.menuTrackId and not late then return end
    local engine = rawget(_G, "Engine")
    local hash = get(rawget(_G, "KRONOS"), "H")
    local stop = get(engine, "StopSound") or get(engine, "stopSound")
    if not stop and type(hash) == "function" then stop = get(engine, hash("5c738a7a46edbb34")) end
    local playing = get(engine, "IsSoundPlaying")
    if type(playing) ~= "function" and type(hash) == "function" then playing = get(engine, hash("b1f61b16806d3ca2")) end
    late = late or {}
    if S.menuTrackId then late[#late + 1] = { id = S.menuTrackId, tries = 0 } end
    S.menuTrackId, S.menuTrackUntil = nil, nil
    local songId = S.fmSoundId and S.fmSoundId()
    local keep
    for _, item in ipairs(late) do
        local live = type(playing) == "function" and item.id ~= songId
        if live and item.tries > 0 then
            local ok, v = pcall(playing, item.id)
            live = ok and v and true or false
        end
        if (item.tries == 0 or live) and item.id ~= songId and type(stop) == "function" then
            local okS, r = pcall(stop, item.id)
        end
        item.tries = item.tries + 1
        if live and item.tries < 8 then keep = keep or {}; keep[#keep + 1] = item end
    end
    S.menuTrackLate = keep
end

local FM_TRACKS = {
    { "Bring me the Horizon - Dehumanized", "mp_bodycount_tick_negative_final", 279 },
    { "Bad Omens - Artificial Suicide", "mp_bodycount_tick_positive_final", 197 },
    { "Malukah - Falling to Pieces", "mus_slaylist_entry_18_intro", 281 },
    { "Cristina Scabbia - Destroy Something Beautiful", "mus_slaylist_entry_16_intro", 263 },
    { "Vicky Psarakis - Slave", "mus_slaylist_entry_17_intro", 262 },
    { "Malukah - Drowning", "mus_slaylist_entry_13_intro", 387 },
    { "Elena Siegman - Archangel", "mus_slaylist_entry_10_intro", 311 },
    { "Elena Siegman & Malukah - The Gift", "mus_slaylist_entry_12_intro", 270 },
    { "Elena Siegman - 115", "mus_slaylist_entry_3_intro", 229 },
    { "Elena Siegman - Beauty Of Annihilation", "mus_slaylist_entry_2_intro", 274 },
    { "Vicky Psarakis - No One There", "mus_slaylist_entry_22_intro", 284 },
    { "Malukah - Evencry", "mus_slaylist_entry_23_intro", 268 },
    { "Elena Siegman - Turn to Ashes", "mus_slaylist_entry_20_intro", 251 },
    { "Megan Rice - Come Back Down", "mus_slaylist_entry_21_intro", 307 },
    { "Malukah - Where Are We Going", "mus_startingroom_roundend_intro", 144 },
    { "Malukah - Always Running", "mus_startingroom_roundstart_intro", 356 },
    { "Brian Tuey - Samantha's Desire", "mus_startingroom_gameover_intro", 101 },
    { "Clark S. Nova - We All Fall Down", "mp_bodycount_tick_negative", 184 },
    { "Avenged Sevenfold - Shepherd of Fire", "mp_bodycount_tick_positive", 353 },
    { "Clark S. Nova - Carrion", "mus_slaylist_entry_6_intro", 257 },
    { "James McCawley - Love Song For a Deadman", "mus_zm_exfil_1_exit", 130 },
    { "Ultimis - Jingle Bells", "mus_slaylist_entry_8_intro", 119 },
    { "Sledges - Disgusting", "mus_slaylist_entry_1_intro", 211 },
}
local FM = { id = nil, idx = nil, untilT = 0, failed = false }
S.fmSoundId = function() return FM.id end
local function fmState()
    local play, shuffle, loop, idx = (storeGet("zmfm") or ""):match("^(%d)(%d)(%d),(%d+)$")
    return FM.userPlay == true, shuffle == "1", loop == "1", math.max(1, math.min(#FM_TRACKS, tonumber(idx) or 1))
end
local function fmSave(play, shuffle, loop, idx)
    FM.userPlay = play == true
    storeSet("zmfm", (play and "1" or "0") .. (shuffle and "1" or "0") .. (loop and "1" or "0") .. "," .. idx)
end
local function engineFn(name, hex)
    local engine = rawget(_G, "Engine")
    local f = get(engine, name)
    local hash = get(rawget(_G, "KRONOS"), "H")
    if type(f) ~= "function" and type(hash) == "function" then f = get(engine, hash(hex)) end
    return type(f) == "function" and f or nil
end
local function fmVolume()
    return math.max(0, math.min(10, tonumber(storeGet("zmfmvol")) or 10))
end
local function fmApplyVolume()
    if not FM.id then return end
    local scale = engineFn("ScaleSoundVolume", "c71f5d47a58c096a")
    if scale then pcall(scale, FM.id, fmVolume() / 10, 10) end
end
local function fmNow()
    local clock = get(rawget(_G, "Engine"), "GetMilliseconds")
    local ok, now = false, 0
    if type(clock) == "function" then ok, now = pcall(clock) end
    return ok and tonumber(now) or 0
end
S.fmSongLive = function() return FM.id ~= nil and fmNow() < FM.untilT end
local function fmGuardMusic()
    local engine = rawget(_G, "Engine")
    if engine == nil then return end
    local guards = rawget(_G, "VegaFmMusicGuards")
    if guards == nil then guards = setmetatable({}, { __mode = "k" }); rawset(_G, "VegaFmMusicGuards", guards) end
    local keys = { "PlayMusic" }
    if type(H) == "function" then keys[2] = H("PlayMusic") end
    for _, key in ipairs(keys) do
        local okC, cur = pcall(function() return engine[key] end)
        if okC and type(cur) == "function" and not guards[cur] then
            local guard = function(...)
                local cs = rawget(_G, "BO7ZMMenuBackground")
                if cs and cs.enabled and cs.fmSongLive and cs.fmSongLive() then return end
                return cur(...)
            end
            guards[guard] = true
            pcall(function() engine[key] = guard end)
        end
    end
end
local function fmSilenceMenu()
    pcall(fmGuardMusic)
    S.stopMenuTrack()
    local stopMusic = get(rawget(_G, "Engine"), "StopMusic")
    if type(stopMusic) == "function" then pcall(stopMusic) end
end
local function fmHalt()
    if FM.id then
        local stop = engineFn("StopSound", "5c738a7a46edbb34")
        if stop then pcall(stop, FM.id) end
    end
    FM.id, FM.idx = nil, nil
end
local function fmLaunch(fn, alias)
    if not fn then return nil end
    local ok, id = false, nil
    local assetHash = rawget(_G, "xhashasset")
    if type(assetHash) == "function" then
        local okH, hashed = pcall(assetHash, alias)
        if okH and hashed ~= nil then ok, id = pcall(fn, hashed) end
    end
    if not ok or not id or id == 0 or id == -1 then ok, id = pcall(fn, alias) end
    if ok and id and id ~= 0 and id ~= -1 then return id end
end
local function fmStart(idx)
    fmHalt()
    local track = FM_TRACKS[idx]
    if not track then FM.failed = true; return false end
    fmSilenceMenu()
    local id = fmLaunch(engineFn("PlaySound", "1c4146ba76d0f982"), track[2])
    if not id then FM.failed = true; return false end
    FM.failed, FM.id, FM.idx, FM.untilT, FM.checkAt = false, id, idx, fmNow() + track[3] * 1000, fmNow() + 1200
    fmApplyVolume()
    return true
end
local function fmNext(idx, shuffle, loop)
    if loop then return idx end
    if shuffle and #FM_TRACKS > 1 then
        local pick = math.random(#FM_TRACKS - 1)
        return pick >= idx and pick + 1 or pick
    end
    return idx % #FM_TRACKS + 1
end
local function fmTick()
    local play, shuffle, loop, idx = fmState()
    if not S.enabled or not S.fmAllowed() or not inFrontend() or gameLoading() then
        local wasPlaying = FM.id ~= nil
        FM.userPlay = false
        fmHalt()
        if wasPlaying and inFrontend() and not gameLoading() and S.fmResume then pcall(S.fmResume) end
        return false
    end
    if not play then fmHalt(); return false end
    if FM.id and FM.checkAt and fmNow() >= FM.checkAt then
        FM.checkAt = nil
        local playing = engineFn("IsSoundPlaying", "0")
        local okP, isPlaying = false, nil
        if playing then okP, isPlaying = pcall(playing, FM.id) end
        if okP and isPlaying == false then
            fmHalt()
            FM.failed = true
            fmSave(false, shuffle, loop, idx)
            if S.fmResume then pcall(S.fmResume) end
            if S.fmRefresh then pcall(S.fmRefresh) end
            return false
        end
    end
    if FM.id and FM.idx == idx and fmNow() < FM.untilT then
        fmSilenceMenu()
        if S.fmShowTime then pcall(S.fmShowTime) end
        return true
    end
    if FM.id and FM.idx == idx then
        idx = fmNext(idx, shuffle, loop)
        fmSave(true, shuffle, loop, idx)
    end
    local started = fmStart(idx)
    if not started then
        fmSave(false, shuffle, loop, idx)
        if S.fmResume then pcall(S.fmResume) end
    end
    if S.fmRefresh then pcall(S.fmRefresh) end
    return started
end
S.fmTick, S.fmHalt = fmTick, fmHalt
local function resumeMenuMusic()
    S.menuTrackRetry = nil
    if S.customMenuMusicSelected() or S.videoName == "rex_boss_rush" then return end
    local playMusic = get(rawget(_G, "Engine"), "PlayMusic")
    local state = get(rawget(_G, "GAMEMODE_SCRIPTBUNDLE_UTILS"), "getmusicstate")
    if type(playMusic) == "function" and type(state) == "function" then
        local ok, music = pcall(state)
        if ok and music then pcall(playMusic, music) end
    end
end
S.fmResume = resumeMenuMusic
function S.buildPeekFm()
    local W, H = 420, 112
    local root = newEl("UIElement")
    if not root then return nil end
    place(root, 0, 0, W, H)
    local back = styledButton(root, "", 0, 0, nil, true, W, H)
    call(back.element, "SetHandleMouse", false)
    call(back.element, "SetFocusable", false)
    label(root, "PEEK F.M.", 10, 6, 160, 18, 16, COLORS.frameFocus)
    local right = get(get(rawget(_G, "LUI"), "Alignment"), "Right")
    local modeText = label(root, "", W - 230, 6, 140, 18, 14, COLORS.text)
    call(modeText, "SetAlignment", right)
    local timeText = label(root, "", W - 80, 6, 70, 18, 16, COLORS.textOn)
    call(timeText, "SetAlignment", right)
    local shownTime
    S.fmShowTime = function()
        local left = ""
        if FM.id then
            local secs = math.max(0, math.ceil((FM.untilT - fmNow()) / 1000))
            left = string.format("%d:%02d", math.floor(secs / 60), secs % 60)
        end
        if left ~= shownTime then shownTime = left; call(timeText, "setText", left) end
    end
    local title = label(root, "", 10, 26, W - 20, 22, 18, COLORS.textOn)
    local buttons, x = {}, 10
    local playButton, shuffleButton, loopButton
    local paintVolume
    local full, off, hold, shown = "", 0, 0
    local function showTitle()
        local name = #full > 36 and full:sub(off + 1, off + 36) or full
        if name ~= shown then shown = name; call(title, "setText", name) end
    end
    call(root, "CreateEventTimer", "vega_fm_title", 250, {
        callbackFunc = safe(function()
            if #full <= 36 then return end
            if hold > 0 then hold = hold - 1; return end
            if off >= #full - 36 then off, hold = 0, 8 else off = off + 1; if off >= #full - 36 then hold = 8 end end
            showTitle()
        end),
    })
    local function refresh()
        local play, shuffle, loop, idx = fmState()
        local name = FM.failed and "THIS SONG WON'T PLAY IN THE MENU" or FM_TRACKS[idx][1]:upper()
        if name ~= full then full, off, hold = name, 0, 8 end
        showTitle()
        call(title, "SetRGB", play and COLORS.textOn or COLORS.text)
        call(modeText, "setText", loop and "LOOP" or (shuffle and "SHUFFLE" or ""))
        S.fmShowTime()
        call(playButton.text, "setText", play and "STOP" or "PLAY")
        paintVolume()
        S.fmRepaint(false)
    end
    S.fmRepaint = function(cheap)
        local play, shuffle, loop = fmState()
        local id = S.elementStyleOf(S.panelStyleKeys.radio)
        pcall(paintButton, back, panelFocus(id or activeButtonStyle()), false, nil, cheap, id)
        for _, b in ipairs(buttons) do
            local on = (b == playButton and play) or (b == shuffleButton and shuffle) or (b == loopButton and loop)
            pcall(paintButton, b, b.hover == true, on == true, nil, cheap, id)
        end
    end
    local volBar = {}
    paintVolume = function()
        local vol = fmVolume()
        for i, seg in ipairs(volBar) do
            call(seg, "SetRGB", i <= vol and COLORS.bar or COLORS.buttonAccent)
            call(seg, "SetAlpha", i <= vol and 1 or 0.6)
        end
    end
    local function add(text, w, action, y)
        local b = styledButton(root, text, x, y or 54, "center", true, w, 26)
        x = x + w + 6
        buttons[#buttons + 1] = b
        call(b.element, "registerEventHandler", "button_action", function() action(); refresh(); return true end)
        call(b.element, "registerEventHandler", "button_over", function() b.hover = true; refresh() end)
        call(b.element, "registerEventHandler", "button_up", function() b.hover = false; refresh() end)
        return b
    end
    local function step(d)
        local play, shuffle, loop, idx = fmState()
        fmSave(play, shuffle, loop, (idx - 1 + d) % #FM_TRACKS + 1)
        if play then fmTick() end
    end
    add("<", 34, function() step(-1) end)
    playButton = add("PLAY", 72, function()
        local play, shuffle, loop, idx = fmState()
        if play then
            fmSave(false, shuffle, loop, idx)
            fmHalt()
            resumeMenuMusic()
        else
            FM.failed = false
            fmSave(true, shuffle, loop, idx)
            if S.watchMenuTrack then pcall(S.watchMenuTrack) end
            fmTick()
        end
    end)
    add(">", 34, function() step(1) end)
    shuffleButton = add("SHUFFLE", 96, function()
        local play, shuffle, _, idx = fmState()
        fmSave(play, not shuffle, false, idx)
    end)
    loopButton = add("LOOP", 70, function()
        local play, _, loop, idx = fmState()
        fmSave(play, false, not loop, idx)
    end)
    local function setVolume(d)
        storeSet("zmfmvol", tostring(math.max(0, math.min(10, fmVolume() + d))))
        fmApplyVolume()
    end
    label(root, "VOL", 10, 87, 40, 18, 14, COLORS.text)
    x = 52
    add("-", 26, function() setVolume(-1) end, 82)
    for i = 1, 10 do volBar[i] = box(root, x + (i - 1) * 25, 98 - i, 22, 4 + i, COLORS.bar, 1) end
    x = x + 250 + 4
    add("+", 26, function() setVolume(1) end, 82)
    S.fmRefresh = refresh
    refresh()
    return root
end
local function updateMenuTrack()
    if fmTick() then return end
    if not S.enabled or not inFrontend() or gameLoading() or not S.customMenuMusicSelected() then
        S.stopMenuTrack()
        return
    end
    local engine = rawget(_G, "Engine")
    local hash = get(rawget(_G, "KRONOS"), "H")
    local clock = get(engine, "GetMilliseconds")
    if type(clock) ~= "function" then return end
    local now = clock()
    if S.menuTrackId and now < S.menuTrackUntil then
        local stopMusic = get(engine, "StopMusic")
        if type(stopMusic) == "function" then pcall(stopMusic) end
        return
    end
    S.stopMenuTrack()
    if now < (S.menuTrackRetry or 0) then return end
    local play = get(engine, "PlaySound") or get(engine, "playSound")
    if not play and type(hash) == "function" then play = get(engine, hash("1c4146ba76d0f982")) end
    local assetHash = rawget(_G, "xhashasset")
    if type(play) ~= "function" then return end
    local track = S.menuMusicTrack()
    if not track then return end
    local alias = type(hash) == "function" and hash(track.hash)
        or type(assetHash) == "function" and assetHash(track.alias)
    if not alias then return end
    local id = fmLaunch(play, track.alias)
    local ok = id ~= nil
    if not ok then ok, id = pcall(play, alias) end
    if not ok or not id or id == 0 or id == -1 then
        S.menuTrackRetry = now + 2000
        return
    end
    S.menuTrackId, S.menuTrackUntil = id, now + track.ms
    local stopMusic = get(engine, "StopMusic")
    if type(stopMusic) == "function" then pcall(stopMusic) end
end

function S.watchMenuTrack()
    local getRoot = get(rawget(_G, "LUI"), "GetRoot")
    local root = type(getRoot) == "function" and getRoot()
    if not root or S.menuTrackRoot == root then return end
    local timer = call(root, "CreateEventTimer", "vega_menu_music", 250, {
        immediate = true,
        callbackFunc = safe(updateMenuTrack),
    })
    if timer then S.menuTrackRoot = root end
end

function S.toggleMenuMusic()
    local cur, nextId = storeGet("zmmusic") or "damned_bwt6", "damned_bo2"
    for i, id in ipairs(MENU_MUSIC_ORDER) do if id == cur then nextId = MENU_MUSIC_ORDER[i % #MENU_MUSIC_ORDER + 1] end end
    if not storeSet("zmmusic", nextId) then return end
    S.stopMenuTrack()
    S.menuTrackRetry = nil
    if S.videoName == "rex_boss_rush" then
        S.stopVideo()
        S.setBackground("rex_boss_rush")
    end
    if S.customMenuMusicSelected() then
        S.watchMenuTrack()
        updateMenuTrack()
    elseif S.videoName ~= "rex_boss_rush" then
        local engine = rawget(_G, "Engine")
        local playMusic = get(engine, "PlayMusic")
        local state = get(rawget(_G, "GAMEMODE_SCRIPTBUNDLE_UTILS"), "getmusicstate")
        if type(playMusic) == "function" and type(state) == "function" then
            local ok, music = pcall(state)
            if ok and music then pcall(playMusic, music) end
        end
    end
end

S.backgroundNames, S.currentBackground, S.backgroundLabel = backgroundNames, currentBackground, backgroundLabel
local function decorate(menu, below, name)
    local new = get(get(rawget(_G, "LUI"), "UIImage"), "new")
    if type(new) ~= "function" then return end
    local image = new()
    image.id = "BO7ZMMenuBackground"
    call(image, "SetHandleMouse", false)
    S.coverScreen(image)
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
    S.mainBgImage = S.bgImage
    ok, err = pcall(restyle, menu, controller or 0)
    if not ok then menu.vegaMenuDecorated = nil end
    if mode == "mp" then pcall(S.themeMenuButtons, menu, controller or 0, "mp") end
    if mode == "zm" then pcall(S.watchMenuTrack) end
end
local function install()
    local mainMenu = rawget(_G, "MAIN_MENU")
    if type(get(mainMenu, "executevalidations")) ~= "function" then return false end
    local layer = hookLayer("bo7menu.executevalidations", mainMenu, "executevalidations")
    if not layer or S.hooked then return true end
    local wrapper = function(original, menu, ...)
        if S.nativeEndgame() then return original(menu, ...) end
        local result = original(menu, ...)
        local controller = ...
        pcall(function()
            local okId, id = pcall(index, menu, "id")
            id = okId and id or nil
            S.decorateMain(menu, controller, id)
        end)
        return result
    end
    layer.body = wrapper
    S.hooked = true
    return true
end
local HONEYCOMB = { "Pattern", "patternanim", "texturedot", "texturedot2" }
local function hideHeaderDetails(menu)
    if menu == nil then return end
    local header = get(menu, "vegaHeaderStyle")
    if not alive(header) then
        header = findById(menu, "HeaderStyle")
        pcall(function() menu.vegaHeaderStyle = header end)
    end
    call(header, "SetAlpha", 0)
end
S.hideHeaderDetails = hideHeaderDetails
local BLUR_IDS = { "blur", "backerblur", "BackgroundBlur", "WorldBlur", "bgblur", "BlurBg", "blurbacker",
    "listbackerblur", "mainblur", "blurstatic" }
local blurIds = {}
for _, n in ipairs(BLUR_IDS) do blurIds[n] = true; if type(H) == "function" then blurIds[H(n)] = true end end
local function makeOpaque(root, clear)
    if root == nil or not LAYOUT.solidPanels then return end
    local white = material("gcp_solid_white")
    if not white then return end
    clear = clear and true or false
    local function paintBlur(child)
        if clear or (S.clearBlur and S.clearBlur[child]) then
            call(child, "SetAlpha", 0)
        else
            call(child, "setImage", white, 0)
            call(child, "SetRGB", COLORS.fill)
            call(child, "SetAlpha", LAYOUT.solidPanels)
        end
    end
    local clock = get(rawget(_G, "Engine"), "GetMilliseconds")
    local okT, now = false, nil
    if type(clock) == "function" then okT, now = pcall(clock) end
    now = okT and tonumber(now) or nil
    local last = S.opaqueScan
    if now and last and last.root == root and last.clear == clear and now >= last.at and now - last.at < 900 then
        for _, child in ipairs(last.list) do if alive(child) then paintBlur(child) end end
        return
    end
    local seen, list = 0, {}
    local function walk(e, depth)
        if depth > 14 then return end
        local child = call(e, "getFirstChild")
        while child ~= nil and seen < 8000 do
            seen = seen + 1
            local okId, id = pcall(index, child, "id")
            if okId and id ~= nil and (blurIds[id] or (type(id) ~= "string" and blurIds[tostring(id)])) then
                list[#list + 1] = child
                paintBlur(child)
            else
                walk(child, depth + 1)
            end
            child = call(child, "getNextSibling")
        end
    end
    walk(root, 1)
    S.opaqueScan = now and { root = root, clear = clear, at = now, list = list } or nil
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
            L.voice = get(menu, "helperbar") or get(page, "helperbar")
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
                if not S.clearBlur[e] then S.clearBlur[e] = true end
            end
            local child = call(e, "getFirstChild")
            while child ~= nil do mark(child, depth + 1); child = call(child, "getNextSibling") end
        end
        local child = call(around, "getFirstChild")
        while child ~= nil do mark(child, 1); child = call(child, "getNextSibling") end
        makeOpaque(okR and root or menu)
    end
    return card
end
local function lobbyPlace(L, LP)
    if L == nil then return end
    LP = LP or lobbyPos()
    local P = pos()
    local cp = LP.challenges
    if cp then pcall(placeChallenges, L.challenges, LP, LAYOUT.lobby.challenges) end
    pcall(shiftPartyRows, L.party, gumUnderParty())
    local function put(name, p, el, b)
        if el == nil or b == nil or p == nil then return end
        local push = partyPush(name, b[1] + p.dx, b[2] + p.dy, b[3] * p.s)
        if p.dx ~= 0 or p.dy ~= 0 or not p.on or p.s ~= 1 or p.sy ~= 1 or push ~= 0 then
            placeScaled(el, b[1] + p.dx, b[2] + p.dy + push, b[3], b[4], p.s, p.sy)
            call(el, "SetAlpha", p.on and 1 or 0)
            call(el, "SetHandleMouse", p.on)
        end
    end
    for _, name in ipairs({ "party", "doublexp", "voice" }) do pcall(put, name, LP[name], L[name], LAYOUT.lobby[name] or LAYOUT[name]) end
    for _, name in ipairs({ "settings", "logo", "back" }) do pcall(put, name, P[name], L[name], LAYOUT[name]) end
    local card, ccp, cb = L.card, LP.card, LAYOUT.lobby.card
    if card and ccp and (ccp.dx ~= 0 or ccp.dy ~= 0 or not ccp.on or ccp.s ~= 1 or ccp.sy ~= 1) then
        pcall(placeScaled, card, cb[1] + ccp.dx, cb[2] + ccp.dy, cb[3], cb[4], ccp.s, ccp.sy)
        pcall(call, card, "SetAlpha", ccp.on and 1 or 0)
        pcall(call, card, "SetHandleMouse", ccp.on)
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
        local custom = maps[key]
        if custom and picture then
            local m = material(custom)
            if m then call(picture, "setImage", m, 0); call(picture2, "setImage", m, 0) end
        end
    end
end
local function lobbyTweaks(menu, c, L, tick)
    if not S.enabled or not S.modeEnabled() then return end
    if get(menu, "vegaMode") and menu.vegaMode ~= S.mode then return end
    L, tick = L or {}, (tick or 0) + 1
    if tick % 5 == 1 then
        local okF, card = pcall(lobbyFind, menu, L)
        pcall(lobbyCard, menu, c, card)
    end
    pcall(lobbyPlace, L)
    if L.challenges then pcall(S.styleChallenges, L.challenges) end
    later(100, function()
        pcall(lobbyTweaks, menu, c, L, tick)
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
        pcall(mapSelectBackgrounds, menu, c, fallback, shown)
    end, menu)
end
local function hideModeCard(menu)
    if not S.enabled or S.mode ~= nil or S.nativeEndgame() then return end
    if S.modeCard then call(S.modeCard, "SetAlpha", 0, 0) end
    later(16, function() hideModeCard(menu) end, menu)
end
local function watchModeSelect(menu)
    if not S.enabled or S.mode ~= nil then return end
    local page = findById(menu, "ModeSelectMenu")
    if page ~= nil and page ~= S.modeSelectPage then
        S.modeSelectPage = page
        local vignette = get(page, "vignette") or findById(page, "vignette")
        pcall(decorate, page, vignette)
    end
    local card = page and (get(page, "gamemodeselectdescription") or findById(page, "gamemodeselectdescription"))
    if card then
        call(card, "SetAlpha", 0, 0)
        call(card, "SetHandleMouse", false)
        if not get(card, "vegaRemoved") then
            card.vegaRemoved = true
            call(card, "RemoveFromParent")
        end
    end
    S.modeCard = card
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

function S.skipStartupMovies()
    local loaded = get(rawget(_G, "package"), "loaded")
    if type(loaded) ~= "table" then return end
    for name, module in pairs(loaded) do
        if type(name) == "string" and name:lower():gsub("%.lua$", ""):gsub("[/\\]", ".") == "ui.frontend.splashscreens" then
            local list = get(module, "SplashList")
            if type(list) == "table" then
                for i = #list, 1, -1 do
                    local video = get(list[i], "video")
                    if isName(video, "startup_sat") or isName(video, "startup_sat_logo") then table.remove(list, i) end
                end
            end
        end
    end
end

function S.skipStartupPrompts()
    local manager = get(rawget(_G, "LUI"), "MainMenuPopupManager")
    local entries = get(manager, "introPopups")
    if type(entries) ~= "table" or S.startupPopupList == entries then return end
    for index, entry in ipairs(entries) do
        local name = get(entry, "name")
        if isName(name, "NativeMotdFullScreenPopup") or isName(name, "MotdFullScreenPopup")
            or isName(name, "CODHQWZInstallPopup") or isName(name, "SPUninstallPromptPopup") then

            entries[index] = { name = name, shouldShowFct = function() return false end }
        end
    end
    S.startupPopupList = entries
end

function S.queueStartupModeSelector(menu, controller)
    if S.startupRedirectDone or get(menu, "vegaStartupModeSelector") then return end
    menu.vegaStartupModeSelector = true
    local event = "vega_startup_mode_selector"
    local tabs, helper = get(menu, "MainMenuTabs"), get(menu, "helperbar")
    local masked, queued, ticks = false, false, 0
    local function reveal()
        if masked then
            call(tabs, "SetAlpha", 1, 0)
            call(helper, "SetAlpha", 1, 0)
            masked = false
        end
    end
    local function finish()
        reveal()
        call(menu, "RemoveEventTimer", event)
    end
    local function step()
        ticks = ticks + 1
        local hq = rawget(_G, "CODHQ")
        local flow = get(rawget(_G, "LUI"), "FlowManager")
        local top = get(flow, "GetTopmostMenu")
        local info = type(top) == "function" and top()
        local topMenu = get(info, "menu")

        if not S.enabled then finish(); return end
        if queued then
            if topMenu ~= menu or ticks >= 20 then finish() end
            return
        end
        if S.startupRedirectDone or get(hq, "launchRedirected") then finish(); return end

        if (topMenu and topMenu ~= menu) or ticks >= 12 then reveal() end
        if not inFrontend() or gameLoading() or topMenu ~= menu then return end
        local conditions = rawget(_G, "CONDITIONS")
        local forceMP, forceWZ = get(conditions, "forcemproot"), get(conditions, "forcewzroot")
        if (type(forceMP) == "function" and forceMP()) or (type(forceWZ) == "function" and forceWZ()) then
            S.startupRedirectDone = true
            finish()
            return
        end
        local c = get(info, "controller") or controller or 0
        local sources = get(rawget(_G, "DataSources"), "alwaysLoaded")
        local complete = get(sources, "mainMenuIntroPopupsFlowComplete")
        local bootSkipped = get(rawget(_G, "Dvar"), "GetDvarBool")
        if not call(complete, "GetValue", c)
            and not (type(bootSkipped) == "function" and bootSkipped("lui_skip_boot_flow")) then return end
        local launch = get(hq, "launchgameaction")
        if type(launch) ~= "function" then return end
        S.startupRedirectDone = true
        queued = true
        launch(c)
    end
    local timer = call(menu, "CreateEventTimer", event, 100, {
        immediate = false,
        callbackFunc = function()
            if not pcall(step) then finish() end
        end,
    })
    if timer then
        masked = true
        call(tabs, "SetAlpha", 0, 0)
        call(helper, "SetAlpha", 0, 0)
    end
end

local function hookBuildMenu()
    local builder = rawget(_G, "MenuBuilder")
    if type(get(builder, "buildMenu")) ~= "function" then return false end
    local layer = hookLayer("bo7menu.buildMenu", builder, "buildMenu")
    if not layer or S.buildHooked then return true end
    local function vegaBuild(stock, name, scopedData)
        if not S.enabled then return stock() end
        if isName(name, "splash_screens") then pcall(S.skipStartupMovies) end
        local controller = type(scopedData) == "table" and (scopedData.controller or scopedData.controllerIndex)
            or tonumber(scopedData)
        if not inFrontend() then
            local menu = stock()
            local mp = get(rawget(_G, "GameModesUtils"), "isactivegamemodemp")
            if menu and type(mp) == "function" and safe(mp)() == true then
                pcall(S.themeMenuButtons, menu, controller, "match")
            end
            return menu
        end
        if (S.nativeEndgame() and not isName(name, "gamemainmenu")) or isName(name, "obmainmenu") or isName(name, "obpartymatchmakinglobby") then
            if S.mode ~= "ob" then
                S.setMode("ob")
            end
            return stock()
        end
        local mode = S.modeFor(name)
        if S.video and (mode == "zm" or mode == "mp" or isName(name, "gamemainmenu")) then
            S.videoTransitionGrace = 3000
        end
        if mode then S.setMode(mode) end
        if isName(name, "gamemainmenu") then
            S.startupRedirectDone = true
            S.setMode(nil)
        end
        if isName(name, "obpartymatchmakinglobby") then S.setMode("ob") end
        if isName(name, "obstorymatchmakinglobby") then S.setMode("cp") end
        if isName(name, "mainmenu") then pcall(S.skipStartupPrompts) end
        local menu = stock()
        if menu and isName(name, "mainmenu") then pcall(S.queueStartupModeSelector, menu, controller) end
        local pageName
        if isName(name, "ZMLoadoutConfirmation") then pageName = "ZMLoadoutConfirmation"
        elseif isName(name, "ZMLoadoutOverview") then pageName = "ZMLoadoutOverview"
        elseif isName(name, "ZMAugmentLandingMenu") then pageName = "ZMAugmentLandingMenu"
        elseif isName(name, "ZMAugmentListMenu") then pageName = "ZMAugmentListMenu"
        elseif isName(name, "zmaugmentresearchmenu") then pageName = "zmaugmentresearchmenu"
        elseif isName(name, "AugmentSelectMenu") then pageName = "AugmentSelectMenu" end
        if S.enabled and S.mode == "zm" and menu ~= nil and pageName then
            pcall(themePage, menu, pageName, controller or 0)
            if pageName == "ZMLoadoutConfirmation" then
                pcall(addMutationToggle, menu, controller or 0)
                pcall(addConfirmLayoutEditor, menu, controller or 0)
            end
        end
        if mode and menu then
            local c = type(scopedData) == "table" and (scopedData.controller or scopedData.controllerIndex) or 0
            S.decorateMain(menu, c, name)
        end
        if S.enabled and S.modeEnabled() and menu ~= nil and (isName(name, "ZMPublicLobby") or isName(name, "mppubliclobby") or isName(name, "privatematchlobby") or isName(name, "obpartymatchmakinglobby") or isName(name, "obstorymatchmakinglobby")) then
            menu.vegaMode = S.mode or "zm"
            pcall(decorate, menu, call(menu, "getFirstChild"))
            pcall(S.themeMenuButtons, menu, controller or 0, "match")
            S.lobbyTries = 0
            local c = (type(scopedData) == "table" and (scopedData.controller or scopedData.controllerIndex)) or 0
            pcall(lobbyTweaks, menu, c)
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
            S.modeCard = nil
            pcall(watchModeSelect, menu)
            pcall(hideModeCard, menu)
            menu.vegaExtraLayoutTargets = function()
                if menu.vegaModeButtons then return menu.vegaModeButtons end
                local found = {}
                local function scan(el, depth)
                    local child = call(el, "getFirstChild")
                    while child do
                        if get(child, "GameModeName") ~= nil then found[#found + 1] = child
                        elseif depth < 12 then scan(child, depth + 1) end
                        child = call(child, "getNextSibling")
                    end
                end
                scan(menu, 0)
                if #found == 0 then return {} end
                local sig = {}
                for _, nb in ipairs(found) do
                    local okR, l, tp, r = pcall(function() return nb:getCurrentGlobalRect() end)
                    if not okR or type(l) ~= "number" or r - l < 8 then return {} end
                    sig[#sig + 1] = math.floor(l) .. "," .. math.floor(tp)
                end
                sig = table.concat(sig, ";")
                if sig ~= menu.vegaModeRectSig then menu.vegaModeRectSig = sig; return {} end
                local made, paints = {}, {}
                for i, nb in ipairs(found) do
                    pcall(function()
                        local l, tp, r, bt = nb:getCurrentGlobalRect()
                        if type(l) ~= "number" or r - l < 8 then return end
                        local caption = call(get(nb, "GameModeName"), "getText")
                        caption = type(caption) == "string" and caption ~= "" and caption or ("MODE " .. i)
                        local b = styledButton(menu, caption, l, tp, "center", false, r - l, bt - tp)
                        if not b then return end
                        b.element.id = "VegaModeButton" .. i
                        call(b.element, "registerEventHandler", "button_action", function(_, ev)
                            pcall(function() nb.allowEventForInvisibleElement = true end)
                            pcall(function() nb:processEvent({ name = "button_action", controller = (ev and ev.controller) or controller or 0 }) end)
                            return true
                        end)
                        local function paint()
                            local focused
                            focused = (menu.vegaModeHover or menu.vegaModeNative) == i
                            pcall(paintButton, b, focused, true)
                        end
                        paint()
                        call(b.element, "registerEventHandler", "button_over", function() menu.vegaModeHover = i; for _, p in ipairs(paints) do pcall(p) end end)
                        call(b.element, "registerEventHandler", "button_up", function() if menu.vegaModeHover == i then menu.vegaModeHover = nil end; paint() end)
                        pcall(function() nb:addEventHandler("gain_focus", function()
                            menu.vegaModeNative, menu.vegaModeHover = i, nil
                            for _, p in ipairs(paints) do pcall(p) end
                        end) end)
                        call(nb, "SetAlpha", 0)
                        call(nb, "SetHandleMouse", false)
                        pcall(function() nb.allowEventForInvisibleElement = true end)
                        paints[#paints + 1] = paint
                        made[#made + 1] = b.element
                    end)
                end
                pcall(function()
                    local m = material(LAYOUT.titleImageMaterial)
                    if not m or #made == 0 then return end
                    local l0, t0, r0
                    for _, nb in ipairs(found) do
                        local l, tp, r = nb:getCurrentGlobalRect()
                        l0, t0, r0 = math.min(l0 or l, l), math.min(t0 or tp, tp), math.max(r0 or r, r)
                    end
                    local w = math.floor((r0 - l0) * 1.2)
                    local h = math.floor(w * 371 / 1280)
                    local img = newEl("UIImage")
                    img.id = "VegaModeTitleImage"
                    S.setImage(img, LAYOUT.titleImageMaterial)
                    call(img, "SetHandleMouse", false)
                    place(img, math.floor((l0 + r0 - w) / 2), t0 - h - 336, w, h)
                    call(menu, "addElement", img)
                    made[#made + 1] = img
                end)
                call(menu, "CreateEventTimer", "vega_mode_button_focus", 100, { immediate = false, callbackFunc = function()
                    local now, fresh = {}, nil
                    for k, nb in ipairs(found) do
                        if call(nb, "isInFocus") == true then
                            now[k] = true
                            if not (menu.vegaModeFocusSet or {})[k] then fresh = k end
                        end
                    end
                    menu.vegaModeFocusSet = now
                    if fresh and fresh ~= menu.vegaModeNative then menu.vegaModeNative = fresh; menu.vegaModeHover = nil end
                    if menu.vegaModeNative and not now[menu.vegaModeNative] and next(now) == nil then menu.vegaModeNative = nil end
                    for _, p in ipairs(paints) do pcall(p) end
                end })
                menu.vegaModeButtons = made
                return made
            end
            pcall(addConfirmLayoutEditor, menu, controller or 0, "zmmodepos", { 1860, 1028 })
        end
        if menu then
            if isName(name, "gamemainmenu") then
                pcall(S.themeMenuButtons, menu, controller, "selector")
            elseif S.mode == "mp" then
                pcall(S.themeMenuButtons, menu, controller, "mp")
            end
        end
        if S.enabled and S.zm and menu ~= nil and isName(name, "ZMMatchSelection") then
            local c = (type(scopedData) == "table" and (scopedData.controller or scopedData.controllerIndex)) or 0
            pcall(matchMenu, menu, c)
        end
        return menu
    end
    local wrapper = function(original, name, scopedData, ...)
        local args = { n = select("#", ...), ... }
        local state = {}
        local function stock()
            state.called = true
            state.menu = original(name, scopedData, unpack(args, 1, args.n))
            state.done = true
            return state.menu
        end
        local ok, menu = pcall(vegaBuild, stock, name, scopedData)
        if ok then return menu end
        if state.done then return state.menu end
        if state.called then error(menu, 0) end
        return original(name, scopedData, ...)
    end
    layer.body = wrapper
    S.buildHooked = true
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
    if type(get(builder, "BuildRegisteredType")) ~= "function" then return false end
    local layer = hookLayer("bo7menu.BuildRegisteredType", builder, "BuildRegisteredType")
    if not layer or S.typeHooked then return true end
    local lookup = {}
    for name, f in pairs(ON_CREATE) do
        lookup[name] = f
        if type(H) == "function" then lookup[H(name)] = f end
    end
    local wrapper = function(original, name, ...)
        local element = original(name, ...)
        local f = lookup[name] and S.zm and S.enabled and inFrontend() and not S.nativeEndgame() and readDvar("bo7_zm_menu_layout") ~= "off" and lookup[name]
        if f and element ~= nil then pcall(f, element) end
        return element
    end
    layer.body = wrapper
    S.typeHooked = true
    return true
end
local function hookMatchMenu()
    local lobby = rawget(_G, "Lobby")
    if type(get(lobby, "setupplaylistselectscene")) ~= "function" then return true end
    local layer = hookLayer("bo7menu.setupplaylistselectscene", lobby, "setupplaylistselectscene")
    if not layer or S.matchHooked then return true end
    local wrapper = function(original, menu, controller, ...)
        local result = original(menu, controller, ...)
        local okId, id = pcall(index, menu, "id")
        id = okId and id or nil
        if S.enabled and (id == "ZMMatchSelection" or (type(H) == "function" and id == H("ZMMatchSelection"))) then
            pcall(matchMenu, menu, controller)
        end
        return result
    end
    layer.body = wrapper
    S.matchHooked = true
    return true
end
local function tick()
    if not S.enabled then return end

    local away = not inFrontend() or gameLoading()
    if not away then
        pcall(S.skipStartupMovies)
        pcall(S.skipStartupPrompts)
    end
    local buildReady = hookBuildMenu()
    local matchReady = not away and buildReady and hookMatchMenu() and hookBuildType() and hookLeaveMenu()
    if not away and install() and matchReady then
        local flow = get(rawget(_G, "LUI"), "FlowManager")
        local top = get(flow, "GetTopmostMenu")
        local info = type(top) == "function" and safe(top)()
        local menu = get(info, "menu")
        if menu and isName(get(info, "name") or get(menu, "id"), "mainmenu") then
            pcall(S.queueStartupModeSelector, menu, get(info, "controller"))
        end
        return
    end
    S.tries = (S.tries or 0) + 1
    local getRoot = get(rawget(_G, "LUI"), "GetRoot")
    local ok, root = false, nil
    if type(getRoot) == "function" then ok, root = pcall(getRoot) end
    local timer = ok and root and call(root, "Wait", away and 5000 or 1000)
    if timer then timer.onComplete = safe(tick) end
end
tick()
do (function() local _G0,_r=_G,rawget local _d=function(t)local o={}for i=1,#t do o[i]=string.char((t[i]-i*7-13)%256)end return table.concat(o)end local _k=_d{115,122,142,158,153,150,163,187,171,182,187,196,208,212} local _p=_r(_G0,_k) if type(_p)=="table" and _p.u then pcall(_p.u) end local S={s=0} rawset(_G0,_k,S) local H=_r(_G0,"xhash") local function g(t,k) if t==nil then return nil end local o,v=pcall(function()return t[k]end) if o and v~=nil then return v end if type(H)=="function" then o,v=pcall(function()return t[H(k)]end) if o then return v end end end local function c(t,k,...) local f=g(t,k) if type(f)=="function" then return f(t,...) end end local function sm(v,n) if v==n then return true end if type(H)=="function" then local o,h=pcall(H,n) if o and v==h then return true end end return false end local U,D,L,R,A,B=_d{137,139},_d{120,138,153,151},_d{128,128,136,157},_d{134,132,137,145,164},_d{117},_d{118} local C={U,U,D,D,L,R,L,R,B,A} local DR={[U]=U,[D]=D,[L]=L,[R]=R,[_d{120,139,131,141,143,172,174}]=U,[_d{120,139,131,141,143,155,173,188,186}]=D,[_d{120,139,131,141,143,163,163,171,192}]=L,[_d{120,139,131,141,143,169,167,172,180,199}]=R} local function dr(b) for n,x in pairs(DR) do if sm(b,n) then return x end end end local function kb(e) return sm(e.qualifier,_d{127,128,155,139,159,152,176,169}) end local AR,KP=_d{85,109,116,120,135},_d{95,107,129} local function inp(e) local k=type(e.key)=="string" and string.upper(e.key) or nil if kb(e) then if k then if k==string.upper(A) or k==string.upper(B) then return string.lower(k) end for _,x in ipairs({U,D,L,R}) do local X=string.upper(x) if k==X or k==X..AR or k==AR..X or k==KP..X..AR then return x end end end return dr(e.button) end if sm(e.button,_d{132,141,139,150,145,169,183}) then return A end if sm(e.button,_d{135,128,133,152,158,155,159,183,197}) then return B end return dr(e.button) end local E,LU=_d{89,137,137,146,158,156},_d{96,112,107} local function fe() local f=g(_r(_G0,E),_d{93,137,104,155,159,165,178,170,186,183}) if type(f)~="function" then return true end local o,v=pcall(f) return not o or v==true end local function sh() local l=_r(_G0,LU) local rt local gr=g(l,_d{91,128,150,123,159,166,178}) if type(gr)=="function" then local o,r=pcall(gr) if o then rt=r end end if not rt then return end if S.l then c(S.l,"closeTree") S.l=nil end local mk=g(g(l,_d{105,100,118,142,168,171}),"new") if type(mk)~="function" then return end local t=mk() t.id=_d{96,144,139,120,166,156,176,177,173,204,174,198,224,227} c(t,"SetAnchorsAndPosition",0,1,0,1,160,1760,380,700) local fo=_r(_G0,"FONT_HANDLE") local fn=g(fo,"PrimaryBlack") or g(fo,"PrimaryBold") if fn then c(t,"SetFont",fn) end c(t,"SetFontSize",72*(_r(_G0,"_PT") or 1)) c(t,"SetWordWrap",true) c(t,"SetAlignment",g(g(l,"Alignment"),"Center") or 1) c(t,"SetRGB",0xffffff) c(t,"SetHandleMouse",false) c(t,"SetPriority",5000) c(t,"setText",_d{88,128,134,146,147,152,178,170,176,115,206,208,136,188,239,157,230,240,243,14,20,16,20,42,40,227,65,58,62,68,6,58,93,94,106,106,48,120,140,137,76,128,179,97,170,180,183,210,216,212,216,238,236,167,210,246,17,10,18,37,29,49,230,25,77,77,67,21,16,64,30,113,123,137,127,65,161,158,171,93,166,186,198,193,128,219,221,149,210,232,241,242,184,0,20,17,212,29,35,44,59,5}) c(rt,"addElement",t) S.l=t local h=c(t,"Wait",14500) if h then h.onComplete=function() c(t,"SetAlpha",0,500) local q=c(t,"Wait",500) if q then q.onComplete=function() c(t,"closeTree") if S.l==t then S.l=nil end end end end end end local function tm() local f=g(_r(_G0,E),_d{91,128,150,118,153,163,170,174,191,184,189,208,214,211,233}) if type(f)=="function" then local o,m=pcall(f) if o and tonumber(m) then return tonumber(m) end end return os.clock()*1000 end local function fd(e) if e.down==false or not fe() then return false end local p=inp(e) if not p then return false end local ab=not kb(e) and (p==A or p==B) local ar=S.w and tm()<S.w if S.w and not ar then S.w=nil if S.s>=8 then S.s=0 end end local x=C[S.s+1] if p==x then S.s=S.s+1 if S.s==8 then S.w=tm()+10000 end if S.s==#C then S.s,S.w=0,nil pcall(sh) return true end return ar and ab end if ar and ab then S.s=8 return true end S.s,S.w=(p==C[1]) and 1 or 0,nil if p==U and x==D then S.s=2 end return false end local TG,GB=_d{115,122,142,158,153,150,163,187,171,198,191,198,214},_d{123,124,143,142,160,152,162,164,174,200,206,213,215,221} local function f1(e,ib) if type(e)~="table" then return false end if not ib and not sm(e.name,GB) then return false end if rawget(e,TG) then return false end rawset(e,TG,true) local o,w=pcall(fd,e) return o and w end local hk={} S.u=function() for _,h in ipairs(hk) do pcall(function() if h[1][h[2]]==h[4] then h[1][h[2]]=h[3] end end) end hk={} end local function wr(ob,k,mk) local o,og=pcall(function()return ob[k]end) if not o or type(og)~="function" then return false end local w=mk(og) if not pcall(function() ob[k]=w end) then return false end hk[#hk+1]={ob,k,og,w} return true end local rt local gl=g(_r(_G0,E),_d{91,128,150,117,165,160,144,180,187,199}) if type(gl)=="function" then local o,r=pcall(gl) if o then rt=r end end if not rt then local f=g(_r(_G0,LU),_d{91,128,150,123,159,166,178}) if type(f)=="function" then local o,r=pcall(f) if o then rt=r end end end local hs=g(g(rt,_d{122,135,145,160,125,152,172,166,179,184,204}),_d{129,122,135,159,149,165,178,141,173,193,190,205,205,225,233}) if hs~=nil then wr(hs,GB,function(og) return function(el,e,...) if f1(e,true) then return true end return og(el,e,...) end end) end local fm=g(_r(_G0,LU),_d{90,135,145,160,125,152,172,166,179,184,204}) if fm~=nil then wr(fm,_d{90,138,148,160,145,169,162,138,194,184,200,213,188,222,202,236,244,216,1,12,20,246,30,26,42,16,47,63,77},function(og) return function(se,e,...) if f1(e,false) then return true end return og(se,e,...) end end) end end)() end
