do
    local mb, oldPause, oldHud = rawget(_G, "MenuBuilder"), rawget(_G, "VegaPauseMenu"), rawget(_G, "VegaHudEditor")
    local function unwind(field, owner, wrapperKey, originalKey)
        if type(mb) ~= "table" or type(owner) ~= "table" or owner[wrapperKey] == nil or type(owner[originalKey]) ~= "function" then return end
        pcall(function() if mb[field] == owner[wrapperKey] then mb[field] = owner[originalKey]; owner[wrapperKey] = nil end end)
    end
    unwind("BuildRegisteredType", oldPause, "typeWrapper", "typeOriginal")
    unwind("buildMenu", oldPause, "menuWrapper", "menuOriginal")
    unwind("BuildRegisteredType", oldHud, "buildWrapper", "buildOriginal")
    unwind("buildMenu", oldHud, "menuWrapper", "menuOriginal")
end
local ENABLE_HUD_EDITOR = true
local previous = rawget(_G, "VegaHudEditor")
if previous then previous.enabled = false end
local S = { enabled = ENABLE_HUD_EDITOR, applied = setmetatable({}, { __mode = "k" }) }
rawset(_G, "VegaHudEditor", S)
if not ENABLE_HUD_EDITOR then return end
local STORE_DVAR, KEY = "kronos_bo6_var", "zmhud"
local SW, SH = 1920, 1080
local GRID = 24
local COL = { frame = 0x5a5d66, focus = 0xa47bff, glow = 0x6a2cff, fill = 0x101118, text = 0xd9dae0, on = 0xffffff }
local function index(t, k) return t[k] end
local HK = {}
local function get(t, k)
    if t == nil then return nil end
    local ok, v = pcall(index, t, k)
    if ok and v ~= nil then return v end
    if type(k) ~= "string" then return nil end
    local hk = HK[k]
    if hk == nil then
        local h = rawget(_G, "xhash")
        local okH, hv = false, nil
        if type(h) == "function" then okH, hv = pcall(h, k) end
        hk = (okH and hv ~= nil) and hv or false
        HK[k] = hk
    end
    if hk ~= false then
        ok, v = pcall(index, t, hk)
        if ok then return v end
    end
end
local function call(t, k, ...)
    local f = get(t, k)
    if type(f) == "function" then return pcall(f, t, ...) end
    return false
end
local HASHES = {}
local function isName(name, wanted)
    if name == wanted then return true end
    local v = HASHES[wanted]
    if v == nil then
        local h = rawget(_G, "xhash")
        local ok, hv = false, nil
        if type(h) == "function" then ok, hv = pcall(h, wanted) end
        v = (ok and hv ~= nil) and hv or false
        HASHES[wanted] = v
    end
    return v ~= false and name == v
end
local function frontend()
    local f = get(rawget(_G, "Engine"), "InFrontend")
    if type(f) ~= "function" then return true end
    local ok, v = pcall(f)
    return not ok or v == true
end
local function relf(e, m) return e[m](e) end
local function rel(e, m) local ok, v = pcall(relf, e, m); return ok and v or nil end
local function children(e)
    local out, c = {}, rel(e, "getFirstChild")
    while c ~= nil and #out < 600 do out[#out + 1] = c; c = rel(c, "getNextSibling") end
    return out
end
local function root()
    local f = get(rawget(_G, "LUI"), "GetRoot")
    if type(f) ~= "function" then return nil end
    local ok, r = pcall(f)
    return ok and r or nil
end
local function scriptedContainers()
    local out = {}
    pcall(function()
        local layer = LUI.ScriptedWidgetLayer.GetInstance(nil, 0)
        for _, k in ipairs({ "ScriptedWidgetContainer", "ScriptedWidgetUnderHudContainer" }) do
            local c = layer and layer[k]
            if c then out[#out + 1] = c end
        end
    end)
    return out
end
local function findById(el, id, depth)
    if el == nil or depth > 16 then return nil end
    for _, c in ipairs(children(el)) do
        if isName(get(c, "id"), id) then return c end
        local hit = findById(c, id, depth + 1)
        if hit then return hit end
    end
end
local function dvarKey(name)
    local f = rawget(_G, "xhashdvar") or get(rawget(_G, "CLUA"), "PushXHashDvar")
    if type(f) == "function" then local ok, h = pcall(f, name); if ok then return h end end
    return name
end
local function readDvar(name)
    local f = get(rawget(_G, "Dvar"), "GetDvarString")
    if type(f) ~= "function" then return "" end
    local ok, v = pcall(f, dvarKey(name))
    return ok and v ~= nil and tostring(v) or ""
end
local function writeDvar(name, value)
    local f = get(rawget(_G, "Dvar"), "SetDvarString")
    if type(f) == "function" then pcall(f, dvarKey(name), value) end
    return readDvar(name) == value
end
local function hudMode()
    local menu = rawget(_G, "BO7ZMMenuBackground")
    local mode = menu and menu.mode
    if mode ~= "zm" and mode ~= "mp" and mode ~= "ob" and mode ~= "cp" then
        local utils = rawget(_G, "GameModesUtils")
        local zm = get(utils, "isactivegamemodezm")
        local sp = get(utils, "isactivegamemodesp")
        if type(zm) == "function" and zm() then mode = "zm"
        elseif type(sp) == "function" and sp() then mode = "cp"
        else mode = "mp" end
    end
    return mode
end
local function hudStoreKey() return "zmhud" end
local function storeGet() KEY = hudStoreKey(); return (";" .. readDvar(STORE_DVAR)):match(";" .. KEY .. "=([^;]*)") end
local function storeSet(value)
    KEY = hudStoreKey()
    local out = {}
    for e in readDvar(STORE_DVAR):gmatch("[^;]+") do
        if e:match("^([^=]*)=") ~= KEY then out[#out + 1] = e end
    end
    out[#out + 1] = KEY .. "=" .. value
    local ok = writeDvar(STORE_DVAR, table.concat(out, ";") .. ";")
    if S.hint and S.editor then call(S.hint, "setText", ok and (S.hintText or "") or "COULD NOT SAVE THE HUD LAYOUT") end
    return ok
end
local function keepAtEnd()
    local cur = readDvar(STORE_DVAR)
    local out, ours = {}, {}
    for e in cur:gmatch("[^;]+") do
        local k = e:match("^([^=]*)=")
        if k == "zmhud" or k == "zmhudp1" or k == "zmhudp2" or k == "zmhudp3" then ours[#ours + 1] = e else out[#out + 1] = e end
    end
    if #ours == 0 then return true end
    for _, e in ipairs(ours) do out[#out + 1] = e end
    local s = table.concat(out, ";") .. ";"
    if s == cur then return true end
    return writeDvar(STORE_DVAR, s)
end
local function parse(s)
    local t = {}
    for k, dx, dy, size, on, color, skin, theme in tostring(s or ""):gmatch("(%w+):(%-?%d+):(%-?%d+):?(%d*):?(%d*):?(%d*):?(%d*):?(%d*)") do
        t[k] = { tonumber(dx), tonumber(dy), tonumber(size) or 100, on ~= "0", tonumber(color) or 0, tonumber(skin) or 0, tonumber(theme) or 0 }
    end
    return t
end
local DEFAULTS = { 0, 0, 100, 1, 0, 0, 0 }
local function fieldsOf(v) return { v[1] or 0, v[2] or 0, v[3] or 100, v[4] == false and 0 or 1, v[5] or 0, v[6] or 0, v[7] or 0 } end

local DEFAULT_PART_OFFSETS = { QUEST = { 0, 96, 100, true, 0, 0, 0 } }
local function defaultPartOffset(name)
    local d = DEFAULT_PART_OFFSETS[name]
    if d then return { d[1], d[2], d[3], d[4], d[5], d[6], d[7] } end
end
local PART_DEFAULT_BY_KEY = {}
local function serialize(t)
    local keys = {}
    for k, v in pairs(t) do
        local f = fieldsOf(v)
        local d = PART_DEFAULT_BY_KEY[k] and fieldsOf(PART_DEFAULT_BY_KEY[k]) or DEFAULTS
        for i = 1, #DEFAULTS do if f[i] ~= d[i] then keys[#keys + 1] = k; break end end
    end
    table.sort(keys)
    local out = {}
    for _, k in ipairs(keys) do
        local f = fieldsOf(t[k])
        local last = 2
        for i = 3, #DEFAULTS do if f[i] ~= DEFAULTS[i] then last = i end end
        local s = k
        for i = 1, last do s = s .. ":" .. f[i] end
        out[#out + 1] = s
    end
    return table.concat(out, ".")
end
local B36 = "0123456789abcdefghijklmnopqrstuvwxyz"
local function shortKey(s)
    local h = 5381
    for i = 1, #s do h = (h * 33 + s:byte(i)) % 2176782336 end
    local out = ""
    for _ = 1, 6 do local d = h % 36; out = B36:sub(d + 1, d + 1) .. out; h = math.floor(h / 36) end
    return out
end
local function stableId(name)
    local h = 5381
    for i = 1, #name do h = (h * 33 + name:byte(i)) % 2176782336 end
    return 1000 + h % 999000
end
local function rectOf(e)
    local ok, x1, y1, x2, y2 = pcall(function() return e:getCurrentGlobalRect() end)
    if ok and type(x1) == "number" and type(y2) == "number" then return x1, y1, x2, y2 end
end
local function alphaOf(e)
    local ok, a = pcall(function() return e:GetAlpha() end)
    return ok and tonumber(a) or 1
end
local function hidden(e)
    local okV, v = pcall(function() return e:IsVisible() end)
    if okV and v == false then return true end
    local okH, h = pcall(function() return e:IsHidden() end)
    return okH and h == true
end
local function bounds(e, depth, acc)
    acc = acc or { n = 0 }
    if depth > 7 or acc.n > 400 or alphaOf(e) < 0.01 or hidden(e) then return acc end
    acc.n = acc.n + 1
    local kids = children(e)
    if #kids == 0 then
        local x1, y1, x2, y2 = rectOf(e)
        if x1 and x2 - x1 > 1 and y2 - y1 > 1 and not (x2 - x1 >= SW * 0.85 and y2 - y1 >= SH * 0.85) then
            acc.x1, acc.y1 = math.min(acc.x1 or x1, x1), math.min(acc.y1 or y1, y1)
            acc.x2, acc.y2 = math.max(acc.x2 or x2, x2), math.max(acc.y2 or y2, y2)
        end
    end
    for _, c in ipairs(kids) do bounds(c, depth + 1, acc) end
    return acc
end
local PARTS = {
    { "minimap", "MINIMAP" }, { "compass", "COMPASS" },
    { "ammocounter", "AMMO" }, { "ammocounterpanel", "AMMO" }, { "healthbar", "HEALTH" },
    { "squadinfocontainer", "SQUAD" }, { "killstreakcontainer", "KILLSTREAKS" },
    { "missiontracker", "MISSION" }, { "objectivecontainer", "OBJECTIVES" },
    { "zmquesttracker", "QUEST", "zmquestsplash" }, { "zmsquadinfocontainer", "SQUAD / POINTS" },
    { "perkcontainer", "PERKS" }, { "bo7customperkicons", "CUSTOM PERKS", key = "v2" },
    { "zmammocounterpanelclassic", "AMMO" }, { "zmhudloadoutwidget", "WEAPON" },
    { "roundnumbercontainer", "ROUND" }, { "gobblegumlist", "GOBBLEGUMS", key = "v3", wrap = true },
    { "scriptedwidgetpoweruptimerscontainer0", "POWERUPS", "scriptedwidgetpoweruptimerscontainer1", wrap = true },

    { "vegazombiecounter", "ZOMBIE COUNTER" },

    { "vegapeekradio", "PEEKS F.M." },
}
for _, p in ipairs(PARTS) do
    if DEFAULT_PART_OFFSETS[p[2]] then PART_DEFAULT_BY_KEY[shortKey("part/" .. p[1] .. (p.key or ""))] = DEFAULT_PART_OFFSETS[p[2]] end
end
local MEASURE = {

    vegazombiecounter = function(el)
        local st = S.applied[el]
        local base = el.vegaBaseRect
        if not base or not st then
            local x1, y1, x2, y2 = rectOf(el)
            if not x1 then return nil end
            if not st then el.vegaBaseRect = { x1, y1, x2, y2 }; return x1, y1, x2, y2 end
            local ox, oy = (st.lx or 0) * st.k, (st.ly or 0) * st.k
            base = { x1 - ox, y1 - oy, x1 - ox + (x2 - x1) / (st.size or 1), y1 - oy + (y2 - y1) / (st.size or 1) }
            el.vegaBaseRect = base
        end
        local ox, oy, k = (st.lx or 0) * st.k, (st.ly or 0) * st.k, st.size or 1
        return base[1] + ox, base[2] + oy, base[1] + ox + (base[3] - base[1]) * k, base[2] + oy + (base[4] - base[2]) * k
    end,

    vegapeekradio = function(el)

        local st = S.applied[el]
        local base = el.vegaBaseRect
        if not base or not st then
            local x1, y1, x2, y2 = rectOf(el)
            if not x1 then return nil end
            if not st then el.vegaBaseRect = { x1, y1, x2, y2 }; return x1, y1, x2, y2 end

            local ox, oy = (st.lx or 0) * st.k, (st.ly or 0) * st.k
            base = { x1 - ox, y1 - oy, x1 - ox + (x2 - x1) / (st.size or 1), y1 - oy + (y2 - y1) / (st.size or 1) }
            el.vegaBaseRect = base
        end
        local ox, oy, k = (st.lx or 0) * st.k, (st.ly or 0) * st.k, st.size or 1
        return base[1] + ox, base[2] + oy, base[1] + ox + (base[3] - base[1]) * k, base[2] + oy + (base[4] - base[2]) * k
    end,
    compass = function(el)
        local x1, y1, x2, y2 = rectOf(el)
        if not x1 then return nil end
        local cx, w = (x1 + x2) / 2, (x2 - x1) * 0.58
        return cx - w / 2, y1, cx + w / 2, y2 + 64
    end,
}
local function moveInto(box, e, c)
    if not pcall(function() c:RemoveFromParent() end) then pcall(function() e:RemoveElement(c) end) end
    box:addElement(c)
end
local function refreshWrap(w, e)
    local c = rel(e, "getFirstChild")
    while c ~= nil do
        local nextC = rel(c, "getNextSibling")
        if c ~= w then pcall(moveInto, w, e, c) end
        c = nextC
    end
end
local function hasWrap(e)
    local w = get(e, "vegaHudWrap")
    return w and rel(w, "getParent") == e and w or nil
end
local function wrapperOf(e)
    local w = hasWrap(e)
    if w then refreshWrap(w, e); return w end
    local kids = children(e)
    local ok, made = pcall(function()
        local box = LUI.UIElement.new()
        box.id = "vegahudwrap"
        box:SetAnchorsAndPosition(0, 0, 0, 0, 0, 0, 0, 0)
        for _, c in ipairs(kids) do moveInto(box, e, c) end
        e:addElement(box)
        e.vegaHudWrap = box
        box.vegaWrapOwner = e
        return box
    end)
    if ok and made then  return made end
end
local function partOf(e)
    local id = get(e, "id")
    if id == nil then return nil end
    local low = type(id) == "string" and id:lower()
    for _, p in ipairs(PARTS) do
        if isName(id, p[1]) or (p[3] and isName(id, p[3])) then return p end
        if p.prefix and low and (low:sub(1, #p[1]) == p[1] or (p[3] and low:sub(1, #p[3]) == p[3])) then return p end
    end
end
local setPos
local skinFor, closeUnusedSkins, addedEntries, addedPiece, savedIndex
local function collect(container)
    local found, order, used = {}, {}, {}
    local function walk(el, depth, maxDepth, skip)
        for _, c in ipairs(children(el)) do
            if c ~= S.editor and c ~= skip and not used[c] then
                local p = partOf(c)
                if p then
                    used[c] = true
                    if not found[p[1]] then found[p[1]] = { p = p, els = {} }; order[#order + 1] = p[1] end
                    local list = found[p[1]].els
                    list[#list + 1] = c
                elseif depth < maxDepth then
                    walk(c, depth + 1, maxDepth, skip)
                end
            end
        end
    end
    walk(container, 0, 8)
    local r = root()
    if r then walk(r, 0, 4, container) end
    for _, sc in ipairs(scriptedContainers()) do walk(sc, 0, 3) end
    local parts = {}
    local function measure(mname, els, key, label, added, stock)
        local acc = { n = 0 }
        local m = mname and MEASURE[mname]
        if m then
            local x1, y1, x2, y2 = m(els[1])
            if x1 then acc.x1, acc.y1, acc.x2, acc.y2 = x1, y1, x2, y2 end
        else
            local sizeK = 1
            for _, e in ipairs(els) do
                local st = S.applied[e]
                local scaled = st and st.size and st.size ~= 1
                if scaled then
                    sizeK = st.size
                    call(e, "SetScale", 0, 0)
                    setPos(e, st.base, st.dx / st.k, st.dy / st.k)
                end
                if st and st.hid then call(e, "SetAlpha", 1, 0) end
                bounds(e, 0, acc)
                if st and st.hid then call(e, "SetAlpha", 0, 0) end
                if scaled then
                    call(e, "SetScale", st.size - 1, 0)
                    setPos(e, st.base, st.lx, st.ly)
                end
            end
            if acc.x1 and sizeK ~= 1 then
                acc.x2 = acc.x1 + (acc.x2 - acc.x1) * sizeK
                acc.y2 = acc.y1 + (acc.y2 - acc.y1) * sizeK
            end
        end
        S.lastBox = S.lastBox or {}
        if acc.x1 then
            S.lastBox[key] = { acc.x1, acc.y1, acc.x2, acc.y2 }
        elseif S.lastBox[key] then
            local lb = S.lastBox[key]
            acc.x1, acc.y1, acc.x2, acc.y2 = lb[1], lb[2], lb[3], lb[4]
        end
        if acc.x1 then
            parts[#parts + 1] = { els = els, key = key, name = label, added = added, stock = stock, x1 = acc.x1, y1 = acc.y1, x2 = acc.x2, y2 = acc.y2 }
        end
    end
    for _, name in ipairs(order) do
        local f = found[name]
        local skinKey = shortKey("part/" .. name .. (f.p.key or ""))
        local so = S.offsets and S.offsets[skinKey]
        if f.p.wrap then
            local want = S.editing or so ~= nil
            local wrapped = {}
            for i, e in ipairs(f.els) do wrapped[i] = (want or hasWrap(e)) and wrapperOf(e) or e end
            f.els = wrapped
        end
        local piece = skinFor(savedIndex("skin", so and so[6] or 0), f.p[2], container)
        for _, e in ipairs(f.els) do
            if piece then
                call(e, "SetAlpha", 0, 0); e.vegaSkinHidden = true
            elseif get(e, "vegaSkinHidden") then
                call(e, "SetAlpha", 1, 0); e.vegaSkinHidden = nil
            end
        end
        local stock
        if piece then stock, f.els = f.els, { piece } end
        measure(name, f.els, skinKey, f.p[2], nil, stock)
    end
    if addedEntries then
        for _, e in ipairs(addedEntries(container)) do
            local piece = addedPiece(e, container)
            if piece then measure(nil, { piece }, e.key, e.label, true) end
        end
    end
    pcall(closeUnusedSkins)
    return parts
end
local function hudContainer()
    local r = root()
    if not r then return nil end
    local z = S.zmhud
    if z and rel(z, "getParent") ~= nil then return rel(z, "getParent") or z end
    for _, name in ipairs({"zmhud", "mphud", "obhud", "sphud", "bmhud", "mprhud"}) do
        z = findById(r, name, 0)
        if z then break end
    end
    S.zmhud = z
    return z and (rel(z, "getParent") or z) or nil
end
local function anchorsOf(e)
    local ok, a = pcall(function() return e:GetAnchorsAndPosition() end)
    if ok and type(a) == "table" and a.left ~= nil then return a end
end
setPos = function(e, a, dx, dy)
    pcall(function()
        e:SetAnchorsAndPosition(a.leftAnchor or 0, a.rightAnchor or 0, a.topAnchor or 0, a.bottomAnchor or 0,
            a.left + dx, a.right + dx, a.top + dy, a.bottom + dy)
    end)
end
local function same(a, b, dx, dy)
    return a and b and math.abs(a.left - (b.left + dx)) < 0.01 and math.abs(a.top - (b.top + dy)) < 0.01
        and math.abs(a.right - (b.right + dx)) < 0.01 and math.abs(a.bottom - (b.bottom + dy)) < 0.01
end
local function scaleOf(e, a)
    local x1, _, x2 = rectOf(e)
    local w = a and (a.right - a.left)
    if x1 and w and math.abs(w) > 1 and a.leftAnchor == a.rightAnchor then
        local s = (x2 - x1) / w
        if s > 0.05 and s < 20 then return s end
    end
    return 1
end
local function applyOffset(e, dx, dy, size, on, boxX, boxY)
    size = size or 1
    local st = S.applied[e]
    local cur = anchorsOf(e)
    if not cur then return end
    if not st then
        local cx, cy = SW / 2, SH / 2
        local x1, y1, x2, y2 = rectOf(e)
        if x1 then cx, cy = (x1 + x2) / 2, (y1 + y2) / 2 end
        st = { base = cur, k = scaleOf(e, cur), lx = 0, ly = 0, size = 1,
            rx = (boxX or cx) - cx, ry = (boxY or cy) - cy }
        S.applied[e] = st
    elseif not get(e, "vegaLayoutPosition") and not same(cur, st.base, st.lx, st.ly) then
        st.base = cur
    end
    if size ~= st.size then
        call(e, "SetScale", size - 1, 0)
        st.size = size
    end
    st.lx = (dx + (1 - size) * st.rx) / st.k
    st.ly = (dy + (1 - size) * st.ry) / st.k
    st.dx, st.dy = dx, dy
    local b = st.base
    if not (same(cur, b, st.lx, st.ly) and (cur.leftAnchor or 0) == (b.leftAnchor or 0) and (cur.rightAnchor or 0) == (b.rightAnchor or 0)
        and (cur.topAnchor or 0) == (b.topAnchor or 0) and (cur.bottomAnchor or 0) == (b.bottomAnchor or 0)) then
        setPos(e, b, st.lx, st.ly)
    end
    if on == false then
        call(e, "SetAlpha", 0, 0)
        st.hid = true
    elseif st.hid then
        call(e, "SetAlpha", 1, 0)
        st.hid = false
    end
end
function S.rebaseWidget(e, x, y, w, h)
    local st = S.applied[e]
    if not st then return false end
    st.base = {
        leftAnchor = 0, rightAnchor = 1, topAnchor = 0, bottomAnchor = 1,
        left = x, right = x + w, top = y, bottom = y + h,
    }
    setPos(e, st.base, st.lx, st.ly)
    return true
end
local TINTS = {
    { "CYAN", 0x6fe3ff }, { "BLUE", 0x4f8cff }, { "PURPLE", 0xa47bff }, { "PINK", 0xff6ad5 }, { "RED", 0xff4b3e },
    { "ORANGE", 0xffa53a }, { "GOLD", 0xffd23c }, { "GREEN", 0x6dff8a }, { "GREY", 0x9a9da6 },
}
local function tintName(i) return (i and i > 0 and TINTS[i]) and TINTS[i][1] or "DEFAULT" end
local function tintOne(e, idx)
    local t = idx and idx > 0 and TINTS[idx]
    if t then
        call(e, "SetRGB", t[2], 0)
        e.vegaTinted = true
    elseif get(e, "vegaTinted") then
        call(e, "SetRGB", 0xffffff, 0)
        e.vegaTinted = nil
    end
end
local function applyColor(els, idx)
    for _, e in ipairs(els) do tintOne(e, idx) end
end
local FRAME_FIELDS = { compass = "compass_backer_image", minimap = "minimap_backer_image",
    hudloadoutwidgetbacker = "loadout_backer_image", ekghealth = "health_backer_image" }
local PLAYER_INFO_FRAME = "9636017987a7a82f"
local PLAYER_INFO_FRAME2, PLAYER_INFO_FIELD2 = "51f975de386ab232", "3c6c7a76cf281120"
local function hashOf(hex)
    S.hexHashes = S.hexHashes or {}
    local h = S.hexHashes[hex]
    if h == nil then
        local ok, v = pcall(function() return KRONOS.H(hex) end)
        h = ok and v or false
        S.hexHashes[hex] = h
    end
    return h ~= false and h or nil
end
local function isHash(id, hex) local h = hashOf(hex); return h ~= nil and id == h end
local function themeHue(canShift, color)
    if not canShift or color == nil then return { H = 0, S = 0, L = 0 } end
    local Col, U = rawget(_G, "Color"), rawget(_G, "COLORS_UTILS")
    if type(color) == "string" then color = Col.HDRColorToTable(color)
    elseif type(color) == "number" then color = Col.IntToRGB(color) end
    local a = U.hsbtohsl(U.rgbtohsb(U.srgbtolinear(color)))
    local r = U.hsbtohsl(U.rgbtohsb({ r = 1, g = 0, b = 0 }))
    return { H = a.H - r.H, S = a.S - r.S, L = a.L - r.L }
end
local function setHue(el, canShift, color)
    local ok, h = pcall(themeHue, canShift, color)
    if not ok then return end
    call(el, "SetHueValue", math.max(-1, math.min(1, h.H / 360)))
    call(el, "SetHueSaturation", h.S)
    call(el, "SetHueLuminance", h.L)
end
local function officialThemes()
    if S.officialThemes then return S.officialThemes end
    local list = {}
    local ok, err = pcall(function()
        local raw = get(rawget(_G, "GAMEMODE_SCRIPTBUNDLE_UTILS"), "gethudthemelist")()
        local getBundle = get(rawget(_G, "Engine"), "GetScriptBundle")
        local localize = get(rawget(_G, "Engine"), "Localize")
        local custom = {}
        for _, t in pairs(get(get(rawget(_G, "KRONOS"), "hud"), "themes") or {}) do
            if type(t) == "table" and rawget(t, "id") ~= nil then custom[tostring(rawget(t, "id"))] = true end
            if type(t) == "table" and type(rawget(t, "name")) == "string" then custom["name:" .. string.upper(t.name)] = true end
        end
        if rawget(_G, "HaloUI") then custom["name:HALO UI"] = true end
        if rawget(_G, "BO4HUDPost") then custom["name:BLACK OPS 4"] = true end
        local kId = hashOf("3db314f9e32f3485")
        for i = 1, 128 do
            local entry = get(raw, i)
            if entry == nil then break end
            local tid = kId and type(entry) == "table" and rawget(entry, kId)
            local okB, bundle = pcall(getBundle, get(entry, "hud_theme"))
            if tid ~= nil and tid ~= false and custom[tostring(tid)] then
            elseif okB and bundle then
                local label = "THEME " .. i
                local okL, txt = pcall(localize, get(bundle, "name"))
                if okL and type(txt) == "string" and txt:find("%S") then label = txt end
                label = string.upper(label)
                local isCustom = false
                for k in pairs(custom) do
                    if k:sub(1, 5) == "name:" and label:find(k:sub(6), 1, true) then isCustom = true end
                end
                if not isCustom then list[#list + 1] = { bundle = bundle, label = label } end
            end
        end
    end)
    S.officialThemes = list
    return list
end
local function themeFrames(root)
    local out = {}
    local function walk(e, depth, field)
        if depth > 12 then return end
        for _, c in ipairs(children(e)) do
            local id = get(c, "id")
            local f = field
            for w, fld in pairs(FRAME_FIELDS) do if isName(id, w) then f = fld end end
            if isName(id, "themeframe") and f then out[#out + 1] = { el = c, field = f }
            elseif isHash(id, PLAYER_INFO_FRAME) then out[#out + 1] = { el = c, field = "player_info_backer_image" }
            elseif isHash(id, PLAYER_INFO_FRAME2) and hashOf(PLAYER_INFO_FIELD2) then
                out[#out + 1] = { el = c, field = hashOf(PLAYER_INFO_FIELD2) }
            else walk(c, depth + 1, f) end
        end
    end
    local rid = get(root, "id")
    local f0
    for w, fld in pairs(FRAME_FIELDS) do if isName(rid, w) then f0 = fld end end
    walk(root, 0, f0)
    return out
end
local function streamImages(names, hud)
    S.streamAll = S.streamAll or {}
    for _, n in ipairs(names) do S.streamAll[n] = true end
    names = {}
    for n in pairs(S.streamAll) do names[#names + 1] = n end
    local keys = {}
    for i, n in ipairs(names) do keys[i] = tostring(n) end
    table.sort(keys)
    local key = table.concat(keys, "|")
    if key == S.streamedKey then return end
    S.streamedKey = key
    if not S.themeStreamer or rel(S.themeStreamer, "getParent") == nil then
        local okS, st = pcall(function() local e = LUI.UIElement.new(); e.id = "vegathemestreamer"; hud:addElement(e); return e end)
        S.themeStreamer = okS and st or nil
    end
    if not S.themeStreamer then return end
    local mats = {}
    for _, n in ipairs(names) do
        local okM, m = pcall(RegisterMaterial, n)
        if okM and m then mats[#mats + 1] = m end
    end
    local ok, err = pcall(function() S.themeStreamer:SetupImageTableStreamer(mats, false) end)
end
local function themeStates(e, theme, depth)
    if depth > 6 then return end
    local conds = get(e, "__stateConditions")
    if type(conds) == "table" then
        local orig = get(e, "vegaOrigStates") or conds
        local swapped = {}
        local hasTheme = false
        for i, c in ipairs(orig) do
            local name = type(c) == "table" and c.statename
            if theme and type(name) == "string" and name:find("^theme") then
                hasTheme = true
                swapped[i] = { statename = name, condition = function()
                    return string.lower(tostring(get(theme.bundle, "widget_state_override_name") or "")) == name
                end }
            else swapped[i] = c end
        end
        if hasTheme and get(e, "vegaThemeState") ~= theme.label then
            e.vegaOrigStates = orig; e.__stateConditions = swapped; e.vegaThemeState = theme.label
            call(e, "UpdateAnimationState")
        elseif not theme and get(e, "vegaOrigStates") then
            e.__stateConditions = orig; e.vegaOrigStates = nil; e.vegaThemeState = nil
            call(e, "UpdateAnimationState")
        end
    end
    for _, c in ipairs(children(e)) do themeStates(c, theme, depth + 1) end
end
local function applyOfficialTheme(els, idx, hud)
    local theme = idx and idx > 0 and officialThemes()[idx]
    for _, e in ipairs(els) do
        pcall(themeStates, e, theme or nil, 0)
        for _, fr in ipairs(themeFrames(e)) do
            if theme then
                local img = get(theme.bundle, fr.field)
                if img ~= nil and img ~= "" then
                    S.wantedImages = S.wantedImages or {}
                    S.wantedImages[#S.wantedImages + 1] = img
                    if get(fr.el, "vegaImg") ~= img then
                        local okSet = pcall(function() fr.el:setImage(RegisterMaterial(img), 0) end)
                        if not okSet then pcall(function() fr.el:setImageByName(img) end) end
                        fr.el.vegaImg = img
                    end
                    setHue(fr.el, get(theme.bundle, "can_hue_shift"), get(theme.bundle, "hue_shift_target_color"))
                    call(fr.el, "SetVisible", true)
                else
                    call(fr.el, "SetVisible", false)
                end
                fr.el.vegaOfficial = true
            elseif get(fr.el, "vegaOfficial") then
                local hudEd = get(rawget(_G, "_DataSources"), "hud_editor")
                local okI, img = pcall(function() return get(get(hudEd, "current_theme_bundle"), fr.field):GetValue(0) end)
                local okU, using = pcall(function() return get(hudEd, "is_using_theme"):GetValue(0) end)
                if okI and img then pcall(function() fr.el:setImageByName(img) end) end
                fr.el.vegaImg = nil
                call(fr.el, "SetVisible", not okU or using == true)
                local okH, hue = pcall(function() return get(hudEd, "hue_shift_override"):GetValue(0) end)
                local okC, can = pcall(function() return get(get(hudEd, "current_theme_bundle"), "can_hue_shift"):GetValue(0) end)
                if okH and okC then setHue(fr.el, can, hue) end
                fr.el.vegaOfficial = nil
            end
        end
    end
end
local THEME_PARTS = { ["WEAPON"] = true, ["SQUAD / POINTS"] = true, ["COMPASS"] = true, ["MINIMAP"] = true }
local function skinDefs()
    if S.skinDefs then return S.skinDefs end
    local list, seen = {}, {}
    local function scan(t, depth)
        if type(t) ~= "table" or depth > 2 then return end
        for k, v in pairs(t) do
            if type(v) == "table" then
                local build, name = rawget(v, "build"), rawget(v, "name")
                if type(build) == "function" and type(name) == "string" then
                    local id = tonumber(rawget(v, "id")) or 0
                    if not seen[name] then seen[name] = true; list[#list + 1] = { name = name, id = id, build = build } end
                else
                    scan(v, depth + 1)
                end
            end
        end
    end
    scan(get(get(rawget(_G, "KRONOS"), "hud"), "themes"), 0)
    table.sort(list, function(a, b) if a.id ~= b.id then return a.id < b.id end return a.name < b.name end)
    for _, r in ipairs({ { g = "HaloUI", name = "HALO UI" }, { g = "BO4HUDPost", name = "BLACK OPS 4" } }) do
        local B = get(rawget(_G, r.g), "hud")
        if type(B) == "table" and not seen[r.name] then
            seen[r.name] = true
            list[#list + 1] = { name = r.name, id = 0, parts = {
                ["WEAPON"] = rawget(B, "build"), ["SQUAD / POINTS"] = rawget(B, "score"), ["ROUND"] = rawget(B, "round") } }
        end
    end
    S.skinDefs = list
    return list
end
local function idName(kind, d) return kind == "skin" and d.name or d.label end
savedIndex = function(kind, v)
    v = tonumber(v) or 0
    if v < 1000 then return v end
    local list = kind == "skin" and skinDefs() or officialThemes()
    S.idCache = S.idCache or {}
    local c = S.idCache[kind]
    if not c or c.list ~= list then c = { list = list }; S.idCache[kind] = c end
    if c[v] == nil then
        c[v] = 0
        for i, d in ipairs(list) do if stableId(idName(kind, d)) == v then c[v] = i; break end end
    end
    return c[v]
end
local function savedId(kind, i)
    if not i or i <= 0 then return 0 end
    local d = (kind == "skin" and skinDefs() or officialThemes())[i]
    return d and stableId(idName(kind, d)) or i
end
local SKIN_PARTS = { ["WEAPON"] = true, ["ROUND"] = true, ["SQUAD / POINTS"] = true }
local function skinPiece(def, panel, partName)
    local kids = children(panel)
    local function child(i, j) local c = kids[i]; return c and (j and children(c)[j] or c) end
    if def.name:upper():find("SPARTAN", 1, true) then
        if partName == "WEAPON" then return child(3, 1) end
        if partName == "SQUAD / POINTS" then return child(4, 2) end
        return nil
    end
    if partName == "WEAPON" then return child(2, 1) end
    if partName == "ROUND" then return child(1, 1) end
    if partName == "SQUAD / POINTS" then return child(1, 2) end
end
local function hideUnusedPieces(sp)
    for _, scaler in ipairs(children(sp.panel)) do
        for _, c in ipairs(children(scaler)) do
            local used = false
            for _, k in pairs(sp.keep) do if k == c then used = true end end
            if not used then call(c, "SetAlpha", 0, 0) end
        end
    end
end
skinFor = function(idx, partName, hud)
    if not idx or idx <= 0 or not SKIN_PARTS[partName] or not hud then return nil end
    local def = skinDefs()[idx]
    if not def then return nil end
    S.skinPanels = S.skinPanels or {}
    S.skinUsed = S.skinUsed or {}
    if def.parts then
        local fn = def.parts[partName]
        if type(fn) ~= "function" then return nil end
        local key = tostring(idx) .. ":" .. partName
        S.skinUsed[key] = true
        local sp = S.skinPanels[key]
        if sp and rel(sp.panel, "getParent") == nil then sp = nil end
        if not sp then
            local ok, w = pcall(fn, 0, "vegaskin" .. key:gsub("%W", ""))
            if not ok or not w then
                return nil
            end
            call(hud, "addElement", w)
            sp = { panel = w, single = true, keep = {} }
            S.skinPanels[key] = sp
        end
        return sp.panel
    end
    S.skinUsed[idx] = true
    local sp = S.skinPanels[idx]
    if sp and rel(sp.panel, "getParent") == nil then sp = nil end
    if not sp then
        local ok, panel = pcall(def.build, 0, def.id)
        if not ok or not panel then
            return nil
        end
        call(hud, "addElement", panel)
        sp = { panel = panel, keep = {} }
        S.skinPanels[idx] = sp
    end
    local piece = sp.keep[partName]
    if not piece or rel(piece, "getParent") == nil then
        piece = skinPiece(def, sp.panel, partName)
        sp.keep[partName] = piece
        if piece then call(piece, "SetAlpha", 1, 0) end
    end
    sp.wanted = sp.wanted or {}
    sp.wanted[partName] = true
    hideUnusedPieces(sp)
    return piece
end
closeUnusedSkins = function()
    for idx, sp in pairs(S.skinPanels or {}) do
        if not (S.skinUsed and S.skinUsed[idx]) then
            if sp.single then call(sp.panel, "close") end
            call(sp.panel, "closeTree")
            S.skinPanels[idx] = nil
        elseif not sp.single then
            for partName in pairs(sp.keep) do
                if not (sp.wanted and sp.wanted[partName]) then sp.keep[partName] = nil end
            end
            hideUnusedPieces(sp)
            sp.wanted = {}
        end
    end
    S.skinUsed = {}
end
local ADDED = 1
local function addedPanel(key, build, hud, single)
    S.skinPanels = S.skinPanels or {}
    S.skinUsed = S.skinUsed or {}
    S.skinUsed[key] = true
    local sp = S.skinPanels[key]
    if sp and rel(sp.panel, "getParent") == nil then sp = nil end
    if not sp then
        local ok, p = pcall(build)
        if not ok or not p then return nil end
        call(hud, "addElement", p)
        sp = { panel = p, keep = {}, single = single }
        S.skinPanels[key] = sp
        if not single then hideUnusedPieces(sp) end
    end
    sp.wanted = sp.wanted or {}
    return sp
end
local function widgetCatalog(hud)
    if S.catalog then return S.catalog end
    local list = {}
    for idx, def in ipairs(skinDefs()) do
        local tname = string.upper(def.name)
        if def.parts then
            for _, pn in ipairs({ "WEAPON", "SQUAD / POINTS", "ROUND" }) do
                if type(def.parts[pn]) == "function" then
                    list[#list + 1] = { idx = idx, pn = pn, label = tname .. ": " .. pn, key = shortKey("add/" .. def.name .. "/" .. pn) }
                end
            end
        else
            local sp = addedPanel("add:" .. idx, function() return def.build(0, def.id) end, hud)
            for ci, corner in ipairs(sp and children(sp.panel) or {}) do
                for pi, piece in ipairs(children(corner)) do
                    local id = get(piece, "id")
                    local nm = (type(id) == "string" and id ~= "") and (" (" .. string.upper(id) .. ")") or ""
                    list[#list + 1] = { idx = idx, ci = ci, pi = pi, label = tname .. ": PIECE " .. ci .. "." .. pi .. nm,
                        key = shortKey("add/" .. def.name .. "/" .. ci .. "." .. pi) }
                end
            end
        end
    end
    S.catalog = list
    return list
end
addedEntries = function(hud)
    local saved = S.offsets or {}
    if not S.catalog then
        local stock = {}
        for _, p in ipairs(PARTS) do stock[shortKey("part/" .. p[1] .. (p.key or ""))] = true end
        local any = false
        for k, o in pairs(saved) do if not stock[k] and o[6] == ADDED then any = true end end
        if not any then return {} end
    end
    local out = {}
    for _, e in ipairs(widgetCatalog(hud)) do
        local o = saved[e.key]
        if o and o[6] == ADDED then out[#out + 1] = e end
    end
    return out
end
addedPiece = function(e, hud)
    local def = skinDefs()[e.idx]
    if not def or not hud then return nil end
    if e.pn then
        local sp = addedPanel("add:" .. e.idx .. ":" .. e.pn, function() return def.parts[e.pn](0, "vegaadd" .. e.key) end, hud, true)
        return sp and sp.panel
    end
    local sp = addedPanel("add:" .. e.idx, function() return def.build(0, def.id) end, hud)
    if not sp then return nil end
    local k = e.ci .. "." .. e.pi
    local piece = sp.keep[k]
    if not piece or rel(piece, "getParent") == nil then
        local corner = children(sp.panel)[e.ci]
        piece = corner and children(corner)[e.pi]
        sp.keep[k] = piece
        if piece then call(piece, "SetAlpha", 1, 0) end
    end
    sp.wanted[k] = true
    hideUnusedPieces(sp)
    return piece
end
local function stateOf(o)
    if not o then return 0, 0, 1, true end
    return o[1] or 0, o[2] or 0, (o[3] or 100) / 100, o[4] ~= false
end
local function applySaved()
    if not S.keptAtEnd then S.keptAtEnd = true; pcall(keepAtEnd) end
    local stored = storeGet() or ""
    if S.saved ~= stored then
        S.saved = stored
        S.offsets = parse(stored)
    end
    local saved = S.offsets or parse(stored)
    S.offsets = saved
    local hud = hudContainer()
    if not hud then return end
    S.scanAge = (S.scanAge or 0) + 1
    if next(saved) == nil and S.scanParts and S.scanHud == hud and S.scanSaved == stored and S.quietScan then
        local any = false
        for _, p in ipairs(S.scanParts) do
            local o = DEFAULT_PART_OFFSETS[p.name]
            if o then
                for _, el in ipairs(p.els) do
                    if rel(el, "getParent") ~= nil then
                        any = true
                        local dx, dy, size, on = stateOf(o)
                        applyOffset(el, dx, dy, size, on, p.x1, p.y1)
                    end
                end
            end
        end
        if any or S.scanAge < 80 then return end
    end
    if S.scanHud ~= hud or S.scanSaved ~= stored or S.scanAge >= 20 or not S.scanParts then
        S.scanParts, S.scanHud, S.scanSaved, S.scanAge = collect(hud), hud, stored, 0
    end
    local fullPass = S.scanAge == 0
    S.wantedImages = {}
    S.themedParts = S.themedParts or {}
    local quiet = next(saved) == nil and next(S.themedParts) == nil and next(S.skinPanels or {}) == nil
    for _, p in ipairs(S.scanParts) do
        local o = saved[p.key] or DEFAULT_PART_OFFSETS[p.name]
        local themeIdx = savedIndex("theme", o and o[7] or 0)
        if S.scanAge % 4 == 0 and THEME_PARTS[p.name] and (themeIdx > 0 or S.themedParts[p.key]) then
            applyOfficialTheme(p.els, themeIdx, hud)
            S.themedParts[p.key] = themeIdx > 0 or nil
        end
        for _, e in ipairs(p.stock or {}) do
            if alphaOf(e) > 0.01 then call(e, "SetAlpha", 0, 0) end
        end
        for _, el in ipairs(p.els) do
            local st = S.applied[el]
            if o then
                local dx, dy, size, on = stateOf(o)
                applyOffset(el, dx, dy, size, on, p.x1, p.y1)
                tintOne(el, o[5] or 0)
            elseif st and (st.dx ~= 0 or st.dy ~= 0 or st.size ~= 1 or st.hid) then
                applyOffset(el, 0, 0, 1, true)
                quiet = false
            else
                tintOne(el, 0)
            end
        end
    end
    S.quietScan = fullPass and quiet or (S.quietScan and quiet)
    if fullPass then streamImages(S.wantedImages, hud) end
end
local function make(kind) local f = get(get(rawget(_G, "LUI"), kind), "new"); return f and f() or nil end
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
local function place(e, x, y, w, h) call(e, "SetAnchorsAndPosition", 0, 1, 0, 1, x, x + w, y, y + h) end
local function rect(p, x, y, w, h, rgb, a)
    local e = make("UIImage")
    place(e, x, y, w, h); call(e, "SetRGB", rgb, 0); call(e, "SetAlpha", a or 1, 0)
    call(p, "addElement", e)
    return e
end
local function frame(p, w, h, rgb, a)
    local t = 2
    return { rect(p, 0, 0, w, t, rgb, a), rect(p, 0, h - t, w, t, rgb, a), rect(p, 0, 0, t, h, rgb, a), rect(p, w - t, 0, t, h, rgb, a) }
end
local function label(p, s, x, y, w, h, size, rgb, align)
    local e = make("UIText")
    place(e, x, y, w, h)
    local fonts = rawget(_G, "FONT_HANDLE")
    local font = get(fonts, "PrimaryBold")
    if font then call(e, "SetFont", font) end
    call(e, "SetFontSize", size * (rawget(_G, "_PT") or 1))
    call(e, "SetAlignment", align or 0)
    call(e, "setText", s)
    call(e, "SetRGB", rgb or COL.text, 0)
    call(p, "addElement", e)
    return e
end
local function units(ev)
    local r = (ev and ev.root) or root()
    local ok, x, y = pcall(function() return r:PixelsToUnits(ev.x, ev.y) end)
    if ok and type(x) == "number" then return x, y end
    return tonumber(ev and ev.x) or 0, tonumber(ev and ev.y) or 0
end
local function onMouse(e, down, drag, up)
    for _, n in ipairs({ "leftmousedown", "mousedownleft" }) do call(e, "registerEventHandler", n, down) end
    for _, n in ipairs({ "mousedrag", "MouseDrag" }) do call(e, "registerEventHandler", n, drag) end
    for _, n in ipairs({ "leftmouseup", "mouseupleft", "mouse_capture_lost" }) do call(e, "registerEventHandler", n, up) end
end
local function button(p, text, x, y, w, h, fn)
    local b = make("UIButton")
    place(b, x, y, w, h)
    call(b, "setFocusable", true); call(b, "setHandleMouse", true)
    rect(b, 0, 0, w, h, COL.fill, 0.85)
    local fr = frame(b, w, h, COL.frame, 1)
    local t = label(b, text, 0, (h - 22) / 2, w, 22, 20, COL.text, 1)
    b.vegaLabel = t
    local function paint(on)
        for _, e in ipairs(fr) do call(e, "SetRGB", on and COL.focus or COL.frame, 0) end
        call(t, "SetRGB", on and COL.on or COL.text, 0)
    end
    call(b, "registerEventHandler", "button_over", function() paint(true) end)
    call(b, "registerEventHandler", "button_up", function() paint(false) end)
    call(b, "registerEventHandler", "button_action", function() pcall(fn); return true end)
    call(p, "addElement", b)
    return b
end
local function flowGet(name)
    local f = get(get(rawget(_G, "LUI"), "FlowManager"), name)
    if type(f) ~= "function" then return nil end
    local ok, v = pcall(f)
    return ok and v or nil
end
local function exemptHudConditions()
    local vc = rawget(_G, "VISIBILITY_CONDITIONS")
    for _, cname in ipairs({ "IsMenuOpen", "HideHud" }) do
        local cond = get(vc, cname)
        local original = get(cond, "conditionFunc")
        if type(original) == "function" and not (S.wrapped and S.wrapped[cname]) then
            S.wrapped = S.wrapped or {}
            S.wrapped[cname] = true
            local ok = pcall(function()
                cond.conditionFunc = function(...)
                    if S.editing then return false end
                    return original(...)
                end
            end)
        end
    end
end
local function refreshHud()
    local z = S.zmhud
    if not z then return end
    local ok, err = pcall(function() z:UpdateWidgetsVisibility() end)
end
local function hideAround(menu, hud)
    local hidden = {}
    local function hide(e)
        if e == nil or e == S.editor then return end
        local pos = anchorsOf(e)
        hidden[#hidden + 1] = { e = e, a = alphaOf(e), pos = pos }
        call(e, "SetAlpha", 0, 0)
        if pos then setPos(e, pos, 5000, 0) end
    end
    local keep = {}
    local h = hud
    while h ~= nil do keep[h] = true; h = rel(h, "getParent") end
    local m = menu
    while m ~= nil do keep[m] = true; m = rel(m, "getParent") end
    for _, c in ipairs(children(menu)) do if not keep[c] then hide(c) end end
    local r = root()
    m = menu
    while m ~= nil do
        local parent = rel(m, "getParent")
        if parent and parent ~= r then for _, c in ipairs(children(parent)) do if not keep[c] then hide(c) end end end
        m = parent
    end
    local pm = S.pauseMenu
    if pm and not keep[pm] and rel(pm, "getParent") ~= nil then hide(pm) end
    return hidden
end
local function restore()
    for _, r in ipairs(S.hidden or {}) do
        if r.pos then setPos(r.e, r.pos, 0, 0) end
        call(r.e, "SetAlpha", r.a, 0)
    end
    S.hidden = nil
end
local KNOWN = { "mphud", "obhud", "sphud", "bmhud", "mprhud", "ammocounter", "healthbar", "squadinfocontainer", "missiontracker", "zmhud", "GobbleGumLayer", "gobblegumlist", "zmgobblegummodallist", "zmgobblegummodalhuditem", "itemList",
    "promptdesc", "topgradient", "bottomgradient", "zmhudloadoutwidget", "zmammocounterpanelclassic", "zmsquadinfocontainer",
    "perkcontainer", "compass", "minimap", "Objectives", "zmquesttracker", "zmquestsplash", "roundnumbercontainer",
    "MemoryManagedWidgetContainer", "bo7customperkicons", "HudManager", "WeaponImage", "FieldUpgradeRound",
    "equipmentPrimary", "equipmentSecondary", "zmessencesquadmemberclassiclist", "packapunchlevel", "ammomod" }
local function nameOf(e, i)
    local id = get(e, "id")
    if id == nil then return "#" .. tostring(i or "?") end
    for _, n in ipairs(KNOWN) do if isName(id, n) then return n end end
    return tostring(id)
end
local function pickAt(px, py)
    local hits = {}
    local function visit(el, depth, chain)
        if depth > 14 or #hits >= 10 or el == S.editor then return end
        if alphaOf(el) < 0.01 or hidden(el) then return end
        local kids = children(el)
        if #kids == 0 then
            local x1, y1, x2, y2 = rectOf(el)
            if x1 and px >= x1 and px <= x2 and py >= y1 and py <= y2 and not (x2 - x1 >= SW * 0.85 and y2 - y1 >= SH * 0.85) then
                hits[#hits + 1] = string.format("%s  [%dx%d]", chain, x2 - x1, y2 - y1)
            end
            return
        end
        for i, c in ipairs(kids) do visit(c, depth + 1, chain .. " > " .. nameOf(c, i)) end
    end
    local r = root()
    for i, c in ipairs(children(r)) do
        if c ~= S.editMenu then visit(c, 0, nameOf(c, i)) end
    end
    for _, sc in ipairs(scriptedContainers()) do visit(sc, 0, "[scripted] " .. nameOf(sc)) end
    return hits
end
local closeEditor
local function buildBoxes()
    if S.boxLayer then call(S.boxLayer, "closeTree") end
    local layer = make("UIElement")
    call(layer, "SetAnchorsAndPosition", 0, 0, 0, 0, 0, 0, 0, 0)
    call(S.boxRoot or S.editor, "addElement", layer)
    S.boxLayer = layer
    local hud = hudContainer()
    if not hud then return end
    local parts = collect(hud)
    if S.snap ~= false then
        for i = 0, math.floor(SW / GRID) do rect(layer, i * GRID, 0, 1, SH, COL.focus, i % 4 == 0 and 0.22 or 0.08) end
        for i = 0, math.floor(SH / GRID) do rect(layer, 0, i * GRID, SW, 1, COL.focus, i % 4 == 0 and 0.22 or 0.08) end
    end
    local function saveAndRemeasure()
        local s = serialize(S.offsets)
        storeSet(s)
        local ed = S.editor
        local w = ed and select(2, call(ed, "Wait", 120))
        if w then w.onComplete = function() if S.editor == ed then pcall(buildBoxes) end end end
    end
    for _, part in ipairs(parts) do
        local x, y, w, h = part.x1, part.y1, math.max(96, part.x2 - part.x1), math.max(48, part.y2 - part.y1)
        local o = S.offsets[part.key] or defaultPartOffset(part.name) or { 0, 0, 100, true }
        S.offsets[part.key] = o
        o[3], o[4] = o[3] or 100, o[4] ~= false
        local function apply(moveOnly)
            local dx, dy, size, on = stateOf(o)
            for _, el in ipairs(part.els) do applyOffset(el, dx, dy, size, on, part.x1, part.y1) end
            applyColor(part.els, o[5] or 0)
            if THEME_PARTS[part.name] and not moveOnly then
                local hud = hudContainer()
                S.wantedImages = {}
                applyOfficialTheme(part.els, savedIndex("theme", o[7] or 0), hud)
                if hud then streamImages(S.wantedImages, hud) end
                S.themedParts = S.themedParts or {}
                S.themedParts[part.key] = (o[7] or 0) > 0 or nil
            end
        end
        local b = make("UIButton")
        call(b, "setFocusable", true); call(b, "setHandleMouse", true)
        place(b, x, y, w, h)
        local fill = rect(b, 0, 0, w, h, COL.glow, o[4] and 0.10 or 0.04)
        local fr = frame(b, w, h, o[4] and COL.focus or COL.frame, 0.9)
        local title = label(b, "", 4, 2, math.max(60, w - 8), 16, 14, COL.on, 0)
        local function setTitle() call(title, "setText", part.name .. (o[3] ~= 100 and ("  " .. o[3] .. "%") or "") .. (o[4] and "" or "  (HIDDEN)")) end
        setTitle()
        local down, lx, ly, mx, my, dx0, dy0 = false, 0, 0, 0, 0, 0, 0
        onMouse(b, function(_, ev)
            if ev and ev.inside == false then return end
            down, mx, my, dx0, dy0 = true, 0, 0, o[1], o[2]
            lx, ly = units(ev)
            call(fill, "SetAlpha", 0.25, 0)
            return true
        end, function(_, ev)
            if not down then return end
            local nx, ny = units(ev)
            mx, my, lx, ly = mx + nx - lx, my + ny - ly, nx, ny
            local bx = math.max(40 - w, math.min(SW - 40, x + mx))
            local by = math.max(40 - h, math.min(SH - 40, y + my))
            if S.snap ~= false then bx, by = math.floor(bx / GRID + 0.5) * GRID, math.floor(by / GRID + 0.5) * GRID end
            o[1], o[2] = math.floor(dx0 + bx - x + 0.5), math.floor(dy0 + by - y + 0.5)
            place(b, bx, by, w, h)
            apply(true)
        end, function()
            if not down then return end
            down = false
            call(fill, "SetAlpha", o[4] and 0.10 or 0.04, 0)
            saveAndRemeasure()
        end)
        call(b, "registerEventHandler", "button_over", function() for _, e in ipairs(fr) do call(e, "SetRGB", COL.on, 0) end end)
        call(b, "registerEventHandler", "button_up", function() for _, e in ipairs(fr) do call(e, "SetRGB", o[4] and COL.focus or COL.frame, 0) end end)
        local hs = 22
        local handle = make("UIButton")
        place(handle, w - hs, h - hs, hs, hs)
        call(handle, "setFocusable", true); call(handle, "setHandleMouse", true)
        rect(handle, 0, 0, hs, hs, COL.focus, 0.9)
        rect(handle, 5, hs - 8, hs - 8, 3, COL.fill, 1)
        rect(handle, hs - 8, 5, 3, hs - 8, COL.fill, 1)
        local sizing, sx, sy, s0 = false, 0, 0, 100
        onMouse(handle, function(_, ev)
            if ev and ev.inside == false then return end
            sizing, s0 = true, o[3]
            sx, sy = units(ev)
            return true
        end, function(_, ev)
            if not sizing then return end
            local nx, ny = units(ev)
            local grow = ((nx - sx) / w + (ny - sy) / h) / 2
            o[3] = math.max(40, math.min(200, math.floor((s0 * (1 + grow)) / 5 + 0.5) * 5))
            place(b, x, y, w * o[3] / s0, h * o[3] / s0)
            setTitle()
            apply(true)
        end, function()
            if not sizing then return end
            sizing = false
            saveAndRemeasure()
        end)
        call(b, "addElement", handle)
        local tw = 56
        local toggle = make("UIButton")
        place(toggle, w - tw, 0, tw, 20)
        call(toggle, "setFocusable", true); call(toggle, "setHandleMouse", true)
        rect(toggle, 0, 0, tw, 20, COL.fill, 0.9)
        local tt = label(toggle, o[4] and "ON" or "OFF", 0, 1, tw, 18, 14, o[4] and COL.on or COL.text, 1)
        call(toggle, "registerEventHandler", "button_action", function()
            o[4] = not o[4]
            call(tt, "setText", o[4] and "ON" or "OFF")
            apply()
            saveAndRemeasure()
            return true
        end)
        call(b, "addElement", toggle)
        if part.added then
            local rw = 28
            local rm = make("UIButton")
            place(rm, w - tw - rw - 4, 0, rw, 20)
            call(rm, "setFocusable", true); call(rm, "setHandleMouse", true)
            rect(rm, 0, 0, rw, 20, COL.fill, 0.9)
            label(rm, "X", 0, 1, rw, 18, 14, COL.on, 1)
            call(rm, "registerEventHandler", "button_action", function()
                for _, el in ipairs(part.els) do applyOffset(el, 0, 0, 1, false) end
                S.offsets[part.key] = nil
                saveAndRemeasure()
                return true
            end)
            call(b, "addElement", rm)
        end
        if THEME_PARTS[part.name] or SKIN_PARTS[part.name] then
            local opts = { { label = "EQUIPPED", t = 0, s = 0 } }
            if THEME_PARTS[part.name] then
                for i, t in ipairs(officialThemes()) do opts[#opts + 1] = { label = t.label, t = i, s = 0 } end
            end
            if SKIN_PARTS[part.name] then
                for i, d in ipairs(skinDefs()) do opts[#opts + 1] = { label = string.upper(d.name), t = 0, s = i } end
            end
            local function current()
                local t, s = savedIndex("theme", o[7] or 0), savedIndex("skin", o[6] or 0)
                for i, op in ipairs(opts) do if op.t == t and op.s == s then return i end end
                return 1
            end
            local tw2 = math.min(w - 28, 260)
            local aw = 22
            local function themeText() return "THEME: " .. opts[current()].label end
            local thText
            local function step(dir)
                if #opts == 1 then return true end
                local op = opts[(current() - 1 + dir) % #opts + 1]
                local skinChanged = op.s ~= savedIndex("skin", o[6] or 0)
                o[7], o[6] = savedId("theme", op.t), savedId("skin", op.s)
                if skinChanged then
                    for _, el in ipairs(part.els) do applyOffset(el, 0, 0, 1, o[4] ~= false) end
                    o[1], o[2], o[3] = 0, 0, 100
                end
                call(thText, "setText", themeText())
                apply()
                saveAndRemeasure()
                return true
            end
            local function arrowBtn(x, text, dir)
                local a = make("UIButton")
                place(a, x, h - 42, aw, 20)
                call(a, "setFocusable", true); call(a, "setHandleMouse", true)
                rect(a, 0, 0, aw, 20, COL.focus, 0.9)
                label(a, text, 0, 1, aw, 18, 14, COL.fill, 1)
                call(a, "registerEventHandler", "button_action", function() return step(dir) end)
                call(b, "addElement", a)
            end
            arrowBtn(0, "<", -1)
            local themeBtn = make("UIButton")
            place(themeBtn, aw + 2, h - 42, tw2 - 2 * aw - 4, 20)
            call(themeBtn, "setFocusable", true); call(themeBtn, "setHandleMouse", true)
            rect(themeBtn, 0, 0, tw2 - 2 * aw - 4, 20, COL.fill, 0.9)
            thText = label(themeBtn, themeText(), 6, 1, tw2 - 2 * aw - 16, 18, 14, COL.on, 0)
            call(themeBtn, "registerEventHandler", "button_action", function() return step(1) end)
            call(b, "addElement", themeBtn)
            arrowBtn(tw2 - aw, ">", 1)
        end
        do
            local cw = math.min(w - 28, 150)
            local colorBtn = make("UIButton")
            place(colorBtn, 0, h - 20, cw, 20)
            call(colorBtn, "setFocusable", true); call(colorBtn, "setHandleMouse", true)
            rect(colorBtn, 0, 0, cw, 20, COL.fill, 0.9)
            local swatch = rect(colorBtn, cw - 16, 4, 12, 12, 0xffffff, 1)
            local function refresh()
                local i = o[5] or 0
                call(swatch, "SetRGB", (TINTS[i] and TINTS[i][2]) or 0xffffff, 0)
                return "COLOR: " .. tintName(i)
            end
            local cText = label(colorBtn, refresh(), 6, 1, cw - 26, 18, 14, COL.on, 0)
            call(colorBtn, "registerEventHandler", "button_action", function()
                o[5] = ((o[5] or 0) + 1) % (#TINTS + 1)
                call(cText, "setText", refresh())
                apply()
                saveAndRemeasure()
                return true
            end)
            call(b, "addElement", colorBtn)
        end
        call(layer, "addElement", b)
    end
end
local function gumLayer() return get(root(), "GobbleGumLayer") end
local function showGums(on)
    local class = get(rawget(_G, "LUI"), "GobbleGumLayer")
    local original = get(class, "ShouldBeVisible")
    if type(original) == "function" and not S.gumWrapped then
        S.gumWrapped = true
        pcall(function()
            class.ShouldBeVisible = function(...)
                if S.editing then return true end
                return original(...)
            end
        end)
    end
    local layer = gumLayer()
    if not layer then return end
    if on then
        local okV, v = pcall(function() return layer:IsVisible() end)
        S.gumWasVisible = not okV or v ~= false
        S.gumWasAlpha = alphaOf(layer)
        call(layer, "SetVisible", true); call(layer, "SetAlpha", 1, 0)
    elseif S.gumWasVisible ~= nil then
        call(layer, "SetVisible", S.gumWasVisible); call(layer, "SetAlpha", S.gumWasAlpha or 1, 0)
        S.gumWasVisible, S.gumWasAlpha = nil, nil
    end
end
local function openEditor(source)
    if S.editor then pcall(closeEditor) end
    local hud = hudContainer()
    if not hud then return end
    local menu = flowGet("GetVisibleMenu")
    if not menu then
        local top, guard = source, 0
        while rel(top, "getParent") ~= nil and rel(rel(top, "getParent"), "getParent") ~= nil and guard < 30 do top, guard = rel(top, "getParent"), guard + 1 end
        menu = top
    end
    if not menu then return end
    SW = screenWidth()
    S.offsets = parse(storeGet())
    local ed = make("UIElement")
    call(ed, "SetAnchorsAndPosition", 0, 0, 0, 0, 0, 0, 0, 0)
    S.editor, S.editMenu = ed, menu
    call(menu, "addElement", ed)
    S.hidden = hideAround(menu, hud)
    S.editing = true
    exemptHudConditions()
    refreshHud()
    pcall(showGums, true)
    local function refreshPerks()
        local cp = rawget(_G, "BO7CustomPerks")
        local f = type(cp) == "table" and rawget(cp, "refreshPerkHud")
        if type(f) == "function" then pcall(f) end
    end
    refreshPerks()
    local boxRoot = make("UIElement")
    call(boxRoot, "SetAnchorsAndPosition", 0, 0, 0, 0, 0, 0, 0, 0)
    call(ed, "addElement", boxRoot)
    S.boxRoot = boxRoot
    local pickLayer
    local function setPicking(on)
        if pickLayer then call(pickLayer, "closeTree"); pickLayer = nil end
        if not on then return end
        pickLayer = make("UIButton")
        call(pickLayer, "SetAnchorsAndPosition", 0, 0, 0, 0, 0, 0, 64, 0)
        rect(pickLayer, 0, 0, SW, SH, COL.glow, 0.12)
        call(pickLayer, "setFocusable", true); call(pickLayer, "setHandleMouse", true)
        call(ed, "addElement", pickLayer)
        onMouse(pickLayer, function(_, ev)
            local px, py = units(ev)
            local layer = pickLayer
            pickLayer = nil
            local ok, hits = pcall(pickAt, px, py)
            local shown = ok and type(hits) == "table" and hits[1]
            if shown and #shown > 110 then shown = "..." .. shown:sub(-107) end
            call(S.hint, "setText", "PICK: " .. (shown or "NOTHING UNDER THE CURSOR") .. ((ok and type(hits) == "table" and #hits > 1) and ("  (+" .. (#hits - 1) .. ")") or ""))
            local w = select(2, call(ed, "Wait", 50))
            if w then w.onComplete = function() call(layer, "closeTree") end else call(layer, "closeTree") end
            return true
        end, function() end, function() end)
    end
    rect(ed, 0, 0, SW, 64, COL.fill, 0.8)
    S.hintText = "DRAG TO MOVE  -  CORNER TO RESIZE  -  ON/OFF HIDES"
    S.hint = label(ed, S.hintText, 32, 22, 1040, 22, 20, COL.on, 0)
    local gridButton
    local addList
    local function closeAddList() if addList then call(addList, "closeTree"); addList = nil end end
    local function openAddList(page)
        closeAddList()
        local hud = hudContainer()
        if not hud then return end
        if page == nil then S.skinDefs, S.catalog = nil, nil end
        local list = widgetCatalog(hud)
        local per, lw = 12, 760
        local pages = math.max(1, math.ceil(#list / per))
        page = math.max(1, math.min(pages, page or 1))
        local lx, ly = (SW - lw) / 2, 96
        addList = make("UIElement")
        call(addList, "SetAnchorsAndPosition", 0, 0, 0, 0, 0, 0, 0, 0)
        call(ed, "addElement", addList)
        rect(addList, lx - 16, ly - 16, lw + 32, 60 + per * 44 + 76, COL.fill, 0.94)
        local bx = make("UIElement"); place(bx, lx - 16, ly - 16, lw + 32, 60 + per * 44 + 76); call(addList, "addElement", bx)
        frame(bx, lw + 32, 60 + per * 44 + 76, COL.focus, 1)
        label(addList, string.format("ADD A CUSTOM HUD WIDGET  -  %d FOUND  -  PAGE %d/%d", #list, page, pages), lx, ly, lw, 28, 20, COL.on, 0)
        if #list == 0 then label(addList, "NO CUSTOM HUD THEMES INSTALLED", lx, ly + 60, lw, 24, 18, COL.text, 0) end
        for i = 1, per do
            local e = list[(page - 1) * per + i]
            if not e then break end
            local o = S.offsets[e.key]
            local added = o and o[6] == ADDED
            button(addList, (added and "[ADDED]  " or "[ + ]  ") .. e.label, lx, ly + 44 + (i - 1) * 44, lw, 38, function()
                if added then
                    S.offsets[e.key] = nil
                else
                    S.offsets[e.key] = { 0, 0, 100, true, 0, ADDED, 0 }
                end
                storeSet(serialize(S.offsets))
                openAddList(page)
                local w = select(2, call(ed, "Wait", 120))
                if w then w.onComplete = function() if S.editor == ed then pcall(buildBoxes) end end end
            end)
        end
        local by = ly + 44 + per * 44 + 8
        if page > 1 then button(addList, "PREV", lx, by, 160, 44, function() openAddList(page - 1) end) end
        if page < pages then button(addList, "NEXT", lx + 180, by, 160, 44, function() openAddList(page + 1) end) end
        button(addList, "CLOSE", lx + lw - 160, by, 160, 44, closeAddList)
    end

    local presetList
    local function closePresets() if presetList then call(presetList, "closeTree"); presetList = nil end end
    local function slotGet(n) return (";" .. readDvar(STORE_DVAR)):match(";zmhudp" .. n .. "=([^;]*)") or "" end
    local function slotSet(n, value)
        local out, key = {}, "zmhudp" .. n
        for e in readDvar(STORE_DVAR):gmatch("[^;]+") do
            if e:match("^([^=]*)=") ~= key then out[#out + 1] = e end
        end
        if value ~= "" then out[#out + 1] = key .. "=" .. value end
        return writeDvar(STORE_DVAR, table.concat(out, ";") .. ";")
    end
    local function openPresets(msg)
        closePresets()
        closeAddList()
        local lw = 600
        local lx, ly = (SW - lw) / 2, 96
        local h = 60 + 3 * 52 + 76
        presetList = make("UIElement")
        call(presetList, "SetAnchorsAndPosition", 0, 0, 0, 0, 0, 0, 0, 0)
        call(ed, "addElement", presetList)
        rect(presetList, lx - 16, ly - 16, lw + 32, h, COL.fill, 0.94)
        local bx = make("UIElement"); place(bx, lx - 16, ly - 16, lw + 32, h); call(presetList, "addElement", bx)
        frame(bx, lw + 32, h, COL.focus, 1)
        label(presetList, msg or "HUD LAYOUT PRESETS", lx, ly, lw, 28, 20, COL.on, 0)
        for n = 1, 3 do
            local saved = slotGet(n)
            local y = ly + 44 + (n - 1) * 52
            label(presetList, "SLOT " .. n .. (saved == "" and "  (EMPTY)" or ""), lx, y + 10, 220, 24, 18, COL.text, 0)
            button(presetList, "SAVE", lx + 240, y, 160, 44, function()
                if slotSet(n, serialize(S.offsets or {})) then openPresets("SAVED THE CURRENT LAYOUT TO SLOT " .. n)
                else openPresets("COULD NOT SAVE SLOT " .. n) end
            end)
            if saved ~= "" then
                button(presetList, "LOAD", lx + 420, y, 160, 44, function()
                    S.offsets = parse(saved)
                    storeSet(saved)
                    pcall(applySaved)
                    openPresets("LOADED SLOT " .. n)
                    local w = select(2, call(ed, "Wait", 150))
                    if w then w.onComplete = function() if S.editor == ed then pcall(buildBoxes) end end end
                end)
            end
        end
        button(presetList, "CLOSE", lx + lw - 160, ly + 44 + 3 * 52 + 8, 160, 44, closePresets)
    end
    button(ed, "PRESETS", SW - 1220, 10, 180, 44, function() if presetList then closePresets() else openPresets() end end)
    button(ed, "ADD WIDGET", SW - 1020, 10, 180, 44, function() closePresets(); if addList then closeAddList() else openAddList() end end)
    button(ed, "PICK", SW - 820, 10, 180, 44, function() setPicking(true) end)
    gridButton = button(ed, S.snap ~= false and "GRID ON" or "GRID OFF", SW - 620, 10, 180, 44, function()
        S.snap = S.snap == false
        local t = get(gridButton, "vegaLabel")
        if t then call(t, "setText", S.snap and "GRID ON" or "GRID OFF") end
        pcall(buildBoxes)
    end)
    button(ed, "RESET ALL", SW - 420, 10, 180, 44, function()
        S.offsets = {}
        storeSet("")
        local moved = {}
        for el in pairs(S.applied) do moved[#moved + 1] = el end
        for _, el in ipairs(moved) do applyOffset(el, 0, 0, 1, true) end
        local w = select(2, call(ed, "Wait", 150))
        if w then w.onComplete = function() pcall(buildBoxes) end else buildBoxes() end
    end)
    button(ed, "DONE", SW - 220, 10, 180, 44, function() closeEditor() end)
    for _, ms in ipairs({ 400, 1300 }) do
        local t = select(2, call(ed, "Wait", ms))
        if t then t.onComplete = function()
            if S.editor ~= ed then return end
            refreshPerks()
            local ok, err = pcall(buildBoxes)
        end end
    end
end
closeEditor = function()
    local ed = S.editor
    S.editor, S.boxLayer, S.editMenu, S.boxRoot = nil, nil, nil, nil
    S.editing = false
    if ed then call(ed, "closeTree") end
    restore()
    pcall(showGums, false)
    refreshHud()
end
local function pauseButton(controller, id, caption)
    local builder = rawget(_G, "MenuBuilder")
    local okB, b = pcall(function() return get(builder, "BuildRegisteredType")("genericbutton", { controllerIndex = controller }) end)
    local text = okB and b and get(b, "text")
    if not text then
        b = make("UIButton")
        call(b, "setFocusable", true); call(b, "setHandleMouse", true)
        rect(b, 0, 0, 500, 51, COL.fill, 0.72)
        text = label(b, "", 52, 12, 440, 28, 20, COL.text, 0)
    else
        call(text, "SetLeft", 52, 0)
    end
    b.id = id
    call(b, "SetAnchorsAndPosition", 0, 0, 0, 1, 0, 0, 0, 51)
    call(text, "setText", caption)
    return b, text
end
local function rampageActive()
    local ok, v = pcall(function() return Game.getomnvar(0, "ui_zm_rampage_inducer_active") end)
    return ok and (v == true or v == 1)
end
local function attachRampageButton(list, controller, after)
    if hudMode() ~= "zm" or get(list, "vegaRampageButton") then return end
    local b, text = pauseButton(controller, "vegaRampageButton", "")

    local function chosen()
        local pend = rawget(_G, "VegaRampagePending")
        if type(pend) == "table" then return pend.value == 9100 end
        return rampageActive()
    end
    local function show(caption) call(text, "setText", caption or ("RAMPAGE INDUCER: " .. (chosen() and "ON" or "OFF"))) end
    show()
    call(b, "registerEventHandler", "button_action", function()
        local turnOn = not chosen()
        local notify = get(rawget(_G, "Engine"), "NotifyServer")
        local ok, err = false, "Engine.NotifyServer unavailable"
        writeDvar("vega_rampage_status", "")
        b.vegaRampageAsked = true
        if type(notify) == "function" then ok, err = pcall(notify, "perk_choice_purchase", turnOn and 9100 or 9101) end
        if not ok then
            show("RAMPAGE INDUCER: COULD NOT SEND")
            return true
        end

        rawset(_G, "VegaRampagePending", { value = turnOn and 9100 or 9101, tries = 0 })
        show()
        return true
    end)
    local function poll()
        if rel(b, "getParent") == nil then return end
        local was = get(b, "vegaRampageState")
        local now = rampageActive()
        if was ~= now then b.vegaRampageState = now; show() end
        if get(b, "vegaRampageAsked") and readDvar("vega_rampage_status") == "host_only" then
            b.vegaRampageAsked = false
            show("RAMPAGE INDUCER: HOST ONLY")
        end
        local t = select(2, call(b, "Wait", 500))
        if t then t.onComplete = poll end
    end
    b.vegaRampageState = rampageActive()
    poll()
    local placed = after and pcall(function() b:addElementAfter(after) end)
    if not placed then call(list, "addElement", b) end
    list.vegaRampageButton = b
end
local function attachMusicButton(list, controller, after)
    if hudMode() ~= "zm" or get(list, "vegaMusicButton") then return end
    local b, text = pauseButton(controller, "vegaMusicButton", "PEEKS F.M. MUSIC")
    call(b, "registerEventHandler", "button_action", function()
        local open = get(rawget(_G, "VegaEnhancements"), "openPauseSongPicker")
        local ok, shown = false, false
        if type(open) == "function" then ok, shown = pcall(open) end
        if not (ok and shown) then
            call(text, "setText", "PEEKS F.M. UNAVAILABLE")
        end
        return true
    end)
    local placed = after and pcall(function() b:addElementAfter(after) end)
    if not placed then call(list, "addElement", b) end
    list.vegaMusicButton = b
end
local function attachButton(list, controller)
    local pause = rawget(_G, "VegaPauseMenu")
    if pause and type(pause.watch) == "function" and list and not get(list, "vegaHudStandalone") then pause.watch(list) end
    if pause then pause.onList = function(l) attachButton(l, 0) end end
    if (hudMode() ~= "zm" and hudMode() ~= "mp") or frontend() or not list or get(list, "vegaHudEditButton") then return end
    local b = pauseButton(controller, "vegaHudEditButton", "Edit Hud (BETA)")
    if get(list, "vegaHudStandalone") then
        call(b, "SetAnchorsAndPosition", 0, 1, 0, 1, 84, 584, 840, 891)
    end
    call(b, "registerEventHandler", "button_action", function()
        local ok, err = pcall(openEditor, b)
        if not ok then
            pcall(closeEditor)
        end
        return true
    end)
    local anchor = get(list, "LeaveGameButton")
    local nextOne = anchor and rel(anchor, "getNextSibling")
    if nextOne and nextOne ~= rel(list, "getLastChild") then anchor = nextOne end
    local placed = anchor and pcall(function() b:addElementAfter(anchor) end)
    if not placed then call(list, "addElement", b) end
    list.vegaHudEditButton = b
    if not get(list, "vegaHudStandalone") then S.listEditButton = b end
    if get(list, "vegaHudStandalone") then
        pcall(function() local nav = list.navigation or {}; nav.down = b; list.navigation = nav end)
    else
        local ok, err = pcall(attachRampageButton, list, controller, b)
        local musicOk, musicErr = pcall(attachMusicButton, list, controller, get(list, "vegaRampageButton") or b)
    end
end

local VTOL_SKIP = { "BlurMask", "WorldBlur", "Darkener", "patterngrid", "LowFuelWarning", "damagecrackoverlay", "missilewarningoverlay",
    "warningdestruct", "flash", "Overlay", "TextBackerMask", "MeterMask", "compassmask", "bootuptext",
    "bg", "vignette", "criticaldamagewarning", "black", "white", "LockedByEnemyWarning" }
local VTOL_FRAMES = { { "StreakHealthBar", "health_backer_image" }, { "KillstreakFuelMeter", "health_backer_image" },
    { "HealthBar", "health_backer_image" }, { "FuelMeter", "health_backer_image" } }
local function hudThemeSource(field)
    return get(get(get(rawget(_G, "_DataSources"), "hud_editor"), "current_theme_bundle"), field)
end
local function sourceValue(src)
    local ok, v = pcall(function() return src:GetValue(0) end)
    if ok then return v end
    return nil
end
local function toRGB(v)
    local rgb
    if type(v) == "number" then rgb = v
    elseif type(v) == "string" and v ~= "" then
        local ok, c = pcall(function() return rawget(_G, "Color").HDRColorToTable(v) end)
        if not ok or type(c) ~= "table" or type(c.r) ~= "number" then return nil end
        local function byte(x) return math.floor(math.max(0, math.min(1, x)) * 255 + 0.5) end
        rgb = byte(c.r) * 65536 + byte(c.g) * 256 + byte(c.b)
    end
    if type(rgb) ~= "number" or rgb <= 0 or rgb > 0xffffff then return nil end
    local r, g, b = math.floor(rgb / 65536) % 256, math.floor(rgb / 256) % 256, rgb % 256
    if r > 220 and g > 220 and b > 220 then return nil end
    return rgb
end
local function profileValue(name)
    local opts = rawget(_G, "OPTIONS")
    local fn = get(opts, "getmodespecificprofiledata")
    if type(fn) ~= "function" then
        local key = hashOf("08b03778e36f133d")
        if key ~= nil then pcall(function() fn = opts[key] end) end
    end
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, 0, name, false, true)
    if ok then return v end
    return nil
end
local function vtolBundle()
    local id = profileValue("appliedhudthemeid")
    local byId = get(rawget(_G, "HUDEDITOR"), "gethudthemebundlebyid")
    if id == nil or type(byId) ~= "function" then return nil end
    local ok, b = pcall(byId, id)
    if ok then return b end
    return nil
end
local function bundleValue(bundle, field)
    if bundle == nil then return nil end
    local ok, v = pcall(function() return get(bundle, field) end)
    if ok then return v end
    return nil
end
local function vtolColor()
    local bundle = vtolBundle()
    local hudEd = get(rawget(_G, "_DataSources"), "hud_editor")
    for _, v in ipairs({ profileValue("themeHueShift"), bundleValue(bundle, "hue_shift_target_color"), bundleValue(bundle, "hud_text_color_override"),
        sourceValue(get(hudEd, "hue_shift_override")), sourceValue(hudThemeSource("hud_text_color_override")), sourceValue(hudThemeSource("hue_shift_target_color")) }) do
        local rgb = toRGB(v)
        if rgb then return rgb end
    end
    return 0xa47bff
end
local function vtolSoft(rgb)
    local function mix(c) return math.floor(255 - (255 - c) * 0.5 + 0.5) end
    return mix(math.floor(rgb / 65536) % 256) * 65536 + mix(math.floor(rgb / 256) % 256) * 256 + mix(rgb % 256)
end
local function vtolSkip(id)
    for _, n in ipairs(VTOL_SKIP) do if isName(id, n) then return true end end
    return false
end
local function vtolTint(e, rgb, textOnly, depth)
    if depth > 12 then return end
    for _, c in ipairs(children(e)) do
        local id = get(c, "id")
        if not vtolSkip(id) and not get(c, "vegaVtolFrame") then
            local isText = get(c, "setText") ~= nil
            if isText or (not textOnly and get(c, "setImage") ~= nil) then call(c, "SetRGB", rgb, 0) end
            vtolTint(c, rgb, textOnly or (type(id) == "string" and id:find("^instruction") ~= nil), depth + 1)
        end
    end
end
local function vtolFind(e, wanted, depth)
    if depth > 8 then return nil end
    for _, c in ipairs(children(e)) do
        if isName(get(c, "id"), wanted) then return c end
        local hit = vtolFind(c, wanted, depth + 1)
        if hit then return hit end
    end
end
local function vtolFrames(w)
    local bundle = vtolBundle()
    local using = sourceValue(get(get(rawget(_G, "_DataSources"), "hud_editor"), "is_using_theme"))
    local can = bundleValue(bundle, "can_hue_shift")
    if can == nil then can = sourceValue(hudThemeSource("can_hue_shift")) end
    local hue = profileValue("themeHueShift") or bundleValue(bundle, "hue_shift_target_color") or sourceValue(get(get(rawget(_G, "_DataSources"), "hud_editor"), "hue_shift_override"))
    local names = {}
    for _, f in ipairs(VTOL_FRAMES) do
        local panel = vtolFind(w, f[1], 0)
        local img = bundleValue(bundle, f[2])
        if (type(img) ~= "string" or img == "") and using ~= false then img = sourceValue(hudThemeSource(f[2])) end
        if panel and type(img) == "string" and img ~= "" then
            names[#names + 1] = img
            local frame = get(panel, "vegaVtolFrameEl")
            if not frame then
                local first = children(panel)[1]
                frame = LUI.UIImage.new()
                frame.vegaVtolFrame = true
                frame:SetAnchorsAndPosition(0, 0, 0, 0, -14, 14, -8, 8)
                if first then pcall(function() frame:addElementBefore(first) end) else panel:addElement(frame) end
                panel.vegaVtolFrameEl = frame
            end
            if get(frame, "vegaImg") ~= img then
                if not pcall(function() frame:setImage(RegisterMaterial(img), 0) end) then pcall(function() frame:setImageByName(img) end) end
                frame.vegaImg = img
            end
            call(frame, "SetAlpha", 0.9, 0)
            setHue(frame, can, hue)
        end
    end
    local missiles = vtolFind(w, "vtolwarshipmissiles", 0)
    local old = missiles and get(missiles, "vegaVtolFrameEl")
    if old then call(old, "SetAlpha", 0, 0) end
    if #names > 0 then pcall(streamImages, names, w) end
end
local function themeVtol(w)
    if get(w, "vegaVtolThemed") == S then return end
    w.vegaVtolThemed = S
    rawset(_G, "VegaVtolHud", w)
    pcall(function() w:RemoveEventTimer("vegavtoltheme") end)
    local function apply()
        if rel(w, "getParent") == nil then return end
        pcall(vtolFrames, w)
        pcall(vtolTint, w, vtolSoft(vtolColor()), false, 0)
    end
    apply()
    pcall(function() w:CreateEventTimer("vegavtoltheme", 1000, { immediate = false, callbackFunc = apply }) end)
end
local STREAK_HUDS = { "VtolWarshipControls", "SatGunshipBaseControls", "JupGunshipControls", "GunshipControls" }
local STREAK_HUDS_LOW = {}
for i, n in ipairs(STREAK_HUDS) do STREAK_HUDS_LOW[i] = n:lower() end
local function isVtolHud(name)
    local low = type(name) == "string" and name:lower()
    for i, n in ipairs(STREAK_HUDS) do
        local nl = STREAK_HUDS_LOW[i]
        if (low and low == nl) or isName(name, n) or isName(name, nl) then return true end
    end
    return false
end
local function hook()
    local builder = rawget(_G, "MenuBuilder")
    if not builder then return end
    if not S.buildHooked then
        local original = get(builder, "BuildRegisteredType")
        if previous and original ~= nil and original == previous.buildWrapper and type(previous.buildOriginal) == "function" then original = previous.buildOriginal end
        if type(original) == "function" then
            S.buildHooked = true
            local wrapper = function(name, options, ...)
                local w = original(name, options, ...)
                if S.enabled and w ~= nil and isVtolHud(name) then pcall(themeVtol, w) end
                if S.enabled and w ~= nil and (isName(name, "zmpausemenubuttons") or isName(name, "brpausemenubuttons") or isName(name, "mppausemenubuttons") or isName(name, "sppausemenubuttons")) then
                    local ok, err = pcall(attachButton, w, type(options) == "table" and options.controllerIndex or 0)
                end
                return w
            end
            S.buildOriginal, S.buildWrapper = original, wrapper
            pcall(function() builder.BuildRegisteredType = wrapper end)
        end
    end
    if not S.menuHooked then
        local original = get(builder, "buildMenu")
        if previous and original ~= nil and original == previous.menuWrapper and type(previous.menuOriginal) == "function" then original = previous.menuOriginal end
        if type(original) == "function" then
            S.menuHooked = true
            local wrapper = function(name, ...)
                local menu = original(name, ...)
                if S.enabled and menu ~= nil and not frontend() and (isName(name, "mppausemenu") or isName(name, "sppausemenu")) then
                    S.pauseMenu = menu
                    local tries = 0
                    local function attempt()
                        tries = tries + 1
                        local found = false
                        pcall(function()
                            local top, guard = menu, 0
                            while rel(top, "getParent") ~= nil and guard < 30 do top, guard = rel(top, "getParent"), guard + 1 end
                            local list
                            for _, listName in ipairs({"zmpausemenubuttons", "brpausemenubuttons", "mppausemenubuttons", "sppausemenubuttons"}) do
                                local r = root()
                                list = findById(top, listName, 0) or (r ~= top and findById(r, listName, 0)) or nil
                                if list then break end
                            end
                            if not list then
                                local leave = findById(top, "LeaveGameButton", 0)
                                list = leave and rel(leave, "getParent")
                            end

                            if not list and tries >= 60 and S.listEditButton and rel(S.listEditButton, "getParent") ~= nil then
                                found = true
                            elseif not list and tries >= 60 then
                                list = menu
                                menu.vegaHudStandalone = true
                            end
                            if list then
                                found = true
                                if not get(list, "vegaHudEditButton") then attachButton(list, 0) end
                            end
                        end)
                        if not found and tries < 60 then
                            local t = select(2, call(menu, "Wait", 16))
                            if t then t.onComplete = attempt end
                        end
                    end
                    local t = select(2, call(menu, "Wait", 16))
                    if t then t.onComplete = attempt end
                end
                return menu
            end
            S.menuOriginal, S.menuWrapper = original, wrapper
            pcall(function() builder.buildMenu = wrapper end)
        end
    end
end
local ticks = 0
local function tick()
    if not S.enabled then return end
    ticks = ticks + 1
    pcall(hook)
    local vtolHud = rawget(_G, "VegaVtolHud")
    if vtolHud and get(vtolHud, "vegaVtolThemed") ~= S and rel(vtolHud, "getParent") ~= nil then pcall(themeVtol, vtolHud) end

    if S.editor and (rel(S.editor, "getParent") == nil or (S.editMenu and rel(S.editMenu, "getParent") == nil)) then
        S.editor, S.boxLayer, S.editMenu, S.boxRoot = nil, nil, nil, nil
        S.editing = false
        restore()
        refreshHud()
        pcall(showGums, false)
    end
    local modeKey, inMenu = hudMode(), frontend()
    if (modeKey == "zm" or modeKey == "mp") and not inMenu and not S.editor then
        local ok, err = pcall(applySaved)
    end
    if inMenu then S.zmhud, S.offsets, S.keptAtEnd = nil, nil, nil end
    if S.modeKey ~= modeKey then S.modeKey = modeKey; S.zmhud, S.offsets, S.saved = nil, nil, nil end
    local r = root()
    if r and S.tickTimerRoot and S.tickTimerRoot ~= r then
        call(S.tickTimerRoot, "RemoveEventTimer", "vega_hud_layout_watch")
        S.tickTimerRoot = nil
    end
    if r and not S.tickTimerRoot then
        if previous and previous.tickTimerRoot then
            call(previous.tickTimerRoot, "RemoveEventTimer", "vega_hud_layout_watch")
            previous.tickTimerRoot = nil
        end
        call(r, "RemoveEventTimer", "vega_hud_layout_watch")
        local okTimer = call(r, "CreateEventTimer", "vega_hud_layout_watch", 250, {
            immediate = false,
            callbackFunc = function()
                if not S.enabled then
                    call(r, "RemoveEventTimer", "vega_hud_layout_watch")
                    return
                end
                local okTick, errTick = pcall(tick)
            end,
        })
        if okTimer then
            S.tickTimerRoot = r
        end
    end
    if S.tickTimerRoot then return end
    if not r or S.tickWaitRoot == r then return end
    local ok, t = pcall(function() return r:Wait(250) end)
    if ok and t then
        S.tickWaitRoot = r
        t.onComplete = function() S.tickWaitRoot = nil; tick() end
    end
end
tick()
do
    local frames = 0
    local nowMs = (function()
            local okE, f = pcall(function() return rawget(_G, "Engine").GetMilliseconds end)
            if okE and type(f) == "function" then return function() local okT, v = pcall(f); return okT and tonumber(v) or nil end end
            return function() return nil end
        end)()
    local nextAt = 0
    local work = get(rawget(_G, "Frame"), "DoWork")
    if work ~= nil and type(get(work, "Queue")) == "function" then
        pcall(function() work:Queue(function()
            if not S.enabled then return false end
            local now = nowMs()
            local due
            if now then due = now >= nextAt; if due then nextAt = now + 1000 end
            else frames = frames + 1; due = frames % 60 == 0 end
            if due and root() ~= S.tickTimerRoot then pcall(tick) end
            return true
        end) end)
    end
end
do
local function vegaPauseMenuModule()
local previous = rawget(_G, "VegaPauseMenu")
if previous then previous.enabled = false end
local S = { enabled = true }
rawset(_G, "VegaPauseMenu", S)
local H = rawget(_G, "xhash")
local function index(t, k) return t[k] end
local HK = {}
local function hashOf(k)
    local h = HK[k]
    if h == nil then
        local ok, v = false, nil
        if type(H) == "function" then ok, v = pcall(H, k) end
        h = (ok and v ~= nil) and v or false
        if type(k) == "string" then HK[k] = h end
    end
    return h
end
local function get(t, k)
    if t == nil then return nil end
    local ok, v = pcall(index, t, k)
    if ok and v ~= nil then return v end
    local h = hashOf(k)
    if h ~= false then
        ok, v = pcall(index, t, h)
        if ok then return v end
    end
end
local function method(e, m, ...)
    local f = get(e, m)
    if type(f) ~= "function" then return nil end
    local ok, a = pcall(f, e, ...)
    if ok then return a end
end
local function isName(v, name)
    if v == nil then return false end
    if v == name or tostring(v) == name then return true end
    local h = hashOf(name)
    return h ~= false and v == h
end
local function frontend()
    local f = get(rawget(_G, "Engine"), "InFrontend")
    if type(f) ~= "function" then return true end
    local ok, v = pcall(f)
    return not ok or v == true
end
local function alive(e)
    if e == nil then return false end
    return method(e, "IsClosed") ~= true and method(e, "getParent") ~= nil
end
local function newEl(kind, ...)
    local f = get(get(rawget(_G, "LUI"), kind), "new")
    if type(f) ~= "function" then return nil end
    local ok, e = pcall(f, ...)
    return ok and e or nil
end
local function hide(e) method(e, "SetAlpha", 0, 0); method(e, "SetVisible", false) end
local function place(e, x, y, w, h) method(e, "SetAnchorsAndPosition", 0, 1, 0, 1, x, x + w, y, y + h) end
local function box(parent, rgb)
    local e = newEl("UIImage")
    if not e then return nil end
    method(e, "SetRGB", rgb)
    method(e, "SetAlpha", 0)
    method(e, "SetHandleMouse", false)
    method(parent, "addElement", e)
    return e
end
local TEXT_SIZE, BUTTON_H, LIST_W = 17, 43, 496
local LABEL_INSET, PAIR_GAP, ROW_H = 16, 16, 51
local WHITE, GREY, PURPLE = 0xffffff, 0x7a7a80, 0xa47bff
local function accent()
    local menu = rawget(_G, "BO7ZMMenuBackground")
    if menu and type(menu.activeButtonStyle) == "function" then
        local ok, _, color = pcall(menu.activeButtonStyle)
        if ok and type(color) == "number" then return color end
    end
    return PURPLE
end
local NATIVE_PARTS = { "SecondaryButtonBase", "codhqgenericbuttonbackground", "GamepadPrimaryButton", "lock", "text" }
local function stylePauseLabel(label, y, width)
    local font = get(rawget(_G, "FONT_HANDLE"), "PrimaryRegular")
    if font then method(label, "SetFont", font) end
    method(label, "SetFontSize", TEXT_SIZE * (tonumber(rawget(_G, "_PT")) or 1))
    method(label, "SetAlignment", get(get(rawget(_G, "LUI"), "Alignment"), "Left"))
    method(label, "SetHandleMouse", false)
    place(label, LABEL_INSET, y, width - LABEL_INSET * 2, TEXT_SIZE + 4)
end
local function skin(button, width)
    local sk = get(button, "vegaPauseSkin")
    if sk and sk.width == width then return sk end
    local h = BUTTON_H
    local ok, l, t, r, b = pcall(function() return button:getLocalRect() end)
    if ok and type(t) == "number" and type(b) == "number" and b - t > 10 then h = b - t end
    if not sk then
        sk = { parts = {} }
        sk.label = newEl("UIText")
        if not sk.label then return nil end
        method(button, "addElement", sk.label)
        for i = 1, 10 do sk.parts[i] = box(button, PURPLE) end
    end
    sk.h, sk.width, sk.text = h, width, nil
    stylePauseLabel(sk.label, math.floor((h - TEXT_SIZE) / 2) - 4, width)
    button.vegaPauseSkin = sk
    return sk
end
local function bracketRects(parts, x, w, h)
    local c, t = 12, 2
    local rects = { { 0, 0, 1, h }, { w - 1, 0, 1, h },
        { 0, 0, c, t }, { 0, 0, t, c }, { w - c, 0, c, t }, { w - t, 0, t, c },
        { 0, h - t, c, t }, { 0, h - c, t, c }, { w - c, h - t, c, t }, { w - t, h - c, t, c } }
    for i, r in ipairs(rects) do
        if parts[i] then place(parts[i], x + r[1], r[2], r[3], r[4]) end
    end
end
local TAB_NATIVE = { "bg", "secondarytabunfocus", "ButtonFocusGlow" }
local function findTabs(tabs)
    local out = {}
    local function walk(e, depth)
        if depth > 5 or #out >= 12 then return end
        local c, n = method(e, "getFirstChild"), 0
        while c ~= nil and n < 60 do
            n = n + 1
            if get(c, "icon") ~= nil and get(c, "bg") ~= nil then out[#out + 1] = c else walk(c, depth + 1) end
            c = method(c, "getNextSibling")
        end
    end
    walk(tabs, 1)
    return out
end
local function menuApi()
    local m = rawget(_G, "BO7ZMMenuBackground")
    if m and type(m.styledButton) == "function" and type(m.paintButton) == "function" then return m end
end
local function tabSize(tab)
    local ok, l, t, r, b = pcall(function() return tab:getLocalRect() end)
    if ok and type(l) == "number" and type(b) == "number" and r - l > 10 and b - t > 10 then return r - l, b - t end
    return 96, 60
end
local function themedTab(tab, m)
    local e = get(tab, "vegaPauseTabTheme")
    if e then return e end
    local w, h = tabSize(tab)
    local ok, rec = pcall(m.styledButton, nil, "", 0, 0, "center", false, w, h)
    if not ok or type(rec) ~= "table" or not rec.element then return nil end
    method(rec.element, "SetHandleMouse", false)
    method(rec.element, "SetFocusable", false)
    local icon = get(tab, "icon")
    if not (icon and pcall(function() rec.element:addElementBefore(icon) end)) then method(tab, "addElement", rec.element) end
    tab.vegaPauseTabTheme = rec
    return rec
end
local function paintTab(tab, color)
    local active = get(tab, "focused") == true
    local m = menuApi()
    local e = m and themedTab(tab, m)
    if e then
        for _, n in ipairs(TAB_NATIVE) do hide(get(tab, n)) end
        pcall(m.paintButton, e, active, false, nil, true)
        method(get(tab, "icon"), "SetRGB", active and color or WHITE, 0)
        return
    end
    local sk = get(tab, "vegaPauseTab")
    if not sk then
        local w, h = tabSize(tab)
        sk = { parts = {} }
        for i = 1, 10 do sk.parts[i] = box(tab, PURPLE) end
        bracketRects(sk.parts, 0, w, h)
        tab.vegaPauseTab = sk
    end
    for _, n in ipairs(TAB_NATIVE) do hide(get(tab, n)) end
    local state = (active and "a" or "") .. tostring(color)
    if state == sk.state then return end
    sk.state = state
    method(get(tab, "icon"), "SetRGB", active and color or WHITE, 0)
    for i, part in ipairs(sk.parts) do
        method(part, "SetRGB", color)
        method(part, "SetAlpha", (i <= 2 and 0.55 or 1) * (active and 1 or 0.4))
    end
end
local function themed(button, text, m, width)
    local th = get(button, "vegaPauseTheme")
    if th and th.width == width and th.text == text then return th end
    if th then
        local old = th.e.element
        method(old, "SetAlpha", 0)
        if get(old, "closeTree") ~= nil then method(old, "closeTree") else method(old, "close") end
        if get(old, "RemoveFromParent") ~= nil then method(old, "RemoveFromParent") end
    end
    local ok, e = pcall(m.styledButton, button, text, 0, 0, "left", false, width, BUTTON_H)
    if not ok or type(e) ~= "table" or not e.element then return nil end
    method(e.element, "SetHandleMouse", false)
    method(e.element, "SetFocusable", false)
    local h = BUTTON_H
    local okR, l, t, r, b = pcall(function() return button:getLocalRect() end)
    if okR and type(t) == "number" and type(b) == "number" and b - t > 10 then h = b - t end
    e.y = math.floor((h - BUTTON_H) / 2)
    place(e.element, 0, e.y, width, BUTTON_H)
    local labelY = math.floor((BUTTON_H - TEXT_SIZE) / 2) - 4
    e.textSize, e.textRect = TEXT_SIZE, { LABEL_INSET, labelY, width - LABEL_INSET * 2, TEXT_SIZE + 4 }
    stylePauseLabel(e.text, labelY, width)
    th = { e = e, text = text, width = width }
    button.vegaPauseTheme = th
    return th
end
local function paint(button, color, width)
    for _, n in ipairs(NATIVE_PARTS) do hide(get(button, n)) end
    local text = tostring(method(get(button, "text"), "getText") or "")
    local m = menuApi()
    local th = m and themed(button, text, m, width)
    if th then
        local disabled = method(button, "IsDisabled") == true
        pcall(m.paintButton, th.e, method(button, "isInFocus") == true, false, nil, true)
        if disabled then method(th.e.text, "SetRGB", GREY) end
        return
    end
    local sk = skin(button, width)
    if not sk then return end
    if text ~= sk.text then
        sk.text = text
        method(sk.label, "setText", text)
        bracketRects(sk.parts, 0, width, sk.h)
    end
    local focused = method(button, "isInFocus") == true
    local disabled = method(button, "IsDisabled") == true
    local state = (focused and "f" or "") .. (disabled and "d" or "") .. tostring(color)
    if state == sk.state then return end
    sk.state = state
    method(sk.label, "SetRGB", disabled and GREY or (focused and color or WHITE))
    for i, part in ipairs(sk.parts) do
        method(part, "SetRGB", color)
        method(part, "SetAlpha", focused and (i <= 2 and 0.55 or 1) or 0)
    end
end
local function isButton(e) return get(e, "text") ~= nil and type(get(e, "isInFocus")) == "function" end
local PAUSE_PAIRS = {
    { "AchievementsButton", "socialbutton" },
    { "quittodesktopbutton", "LeaveGameButton" },
    { "vegaHudEditButton", "vegaRampageButton" },
}
local function makePausePair(left, right)
    if not isButton(left) or not isButton(right) then return end
    if method(left, "IsVisible") == false or method(right, "IsVisible") == false then return end
    local leftId, rightId = get(left, "id"), get(right, "id")
    local matched = false
    for _, pair in ipairs(PAUSE_PAIRS) do
        if isName(leftId, pair[1]) and isName(rightId, pair[2]) then matched = true; break end
    end
    if not matched then return end
    local row = newEl("UIHorizontalList", { controllerIndex = get(left, "controllerIndex") or 0 })
    if not row then return end
    row.id = tostring(leftId) .. "Row"
    place(row, 0, 0, LIST_W, ROW_H)
    method(row, "SetSpacing", PAIR_GAP)
    if not pcall(function() row:addElementBefore(left) end) or not method(row, "getParent") then return end
    row.vegaPausePair = { left, right }

    for _, button in ipairs(row.vegaPausePair) do
        method(button, "RemoveFromParent")
        method(row, "addElement", button)
    end
    return row
end
local function paintPausePair(pair, color)
    local left, right = pair[1], pair[2]
    local both = method(left, "IsVisible") ~= false and method(right, "IsVisible") ~= false
    local width = both and (LIST_W - PAIR_GAP) / 2 or LIST_W
    if pair.width ~= width then
        place(left, 0, 0, width, ROW_H)
        place(right, both and width + PAIR_GAP or 0, 0, width, ROW_H)
        pair.width = width
    end
    paint(left, color, width)
    paint(right, color, width)
    return method(left, "IsVisible") ~= false or method(right, "IsVisible") ~= false
end
local function styleList(list, color)
    local total, n = 0, 0
    local child = method(list, "getFirstChild")
    while child ~= nil and n < 40 do
        n = n + 1
        child = makePausePair(child, method(child, "getNextSibling")) or child
        local pair = get(child, "vegaPausePair")
        local visible
        if pair then
            visible = paintPausePair(pair, color)
        elseif isButton(child) then
            paint(child, color, LIST_W)
        elseif get(child, "setText") ~= nil and not get(child, "vegaCentered") then
            child.vegaCentered = true
            method(child, "SetAlignment", get(get(rawget(_G, "LUI"), "Alignment"), "Center"))
        end
        local counts = pair ~= nil or isButton(child)
        local ok, l, t, r, b = pcall(function() return child:getLocalRect() end)
        if visible == nil then visible = method(child, "IsVisible") end
        if counts and ok and type(t) == "number" and type(b) == "number" and visible ~= false then total = total + (b - t) + 10 end
        child = method(child, "getNextSibling")
    end
    return math.max(0, total - 10)
end
local TILE_EXTRAS = { "TileButtonBorder", "FocusBackground", "GlowDistressedAnimatedBorder", "BACKER", "focus" }
local function findPageBases(page)
    local out = {}
    local function walk(e, depth)
        if depth > 10 or #out >= 40 then return end
        local c, n = method(e, "getFirstChild"), 0
        while c ~= nil and n < 80 do
            n = n + 1
            if get(c, "backerColor") ~= nil then
                local tiles, s = {}, method(e, "getFirstChild")
                while s ~= nil and #tiles < 8 do
                    if get(s, "backerColor") ~= nil then tiles[#tiles + 1] = s end
                    s = method(s, "getNextSibling")
                end
                out[#out + 1] = { holder = e, tile = tiles[1] or c, tiles = tiles }
                return
            end
            walk(c, depth + 1)
            c = method(c, "getNextSibling")
        end
    end
    walk(page, 1)
    return out
end
local function buttonOf(holder)
    local e = holder
    for _ = 1, 5 do
        if e == nil then return nil end
        if type(get(e, "SetButtonDisabled")) == "function" then return e end
        e = method(e, "getParent")
    end
end
local function paintPageButton(item, m)
    local holder = item.holder
    local pb = get(holder, "vegaPageBtn")
    if not pb then
        local w, h = 500, 50
        local okR, l, t, r, bt = pcall(function() return holder:getLocalRect() end)
        if okR and type(l) == "number" and type(bt) == "number" and r - l > 10 and bt - t > 10 then w, h = r - l, bt - t end
        local ok, rec = pcall(m.styledButton, nil, "", 0, 0, "center", false, w, h)
        if not ok or type(rec) ~= "table" or not rec.element then return end
        method(rec.element, "SetHandleMouse", false)
        method(rec.element, "SetFocusable", false)
        if not pcall(function() rec.element:addElementBefore(item.tile) end) then method(holder, "addElement", rec.element) end
        pb = { rec = rec, parts = {}, button = buttonOf(holder) }
        for _, tile in ipairs(item.tiles) do pb.parts[#pb.parts + 1] = tile end
        for _, n in ipairs(TILE_EXTRAS) do local p = get(holder, n); if p ~= nil then pb.parts[#pb.parts + 1] = p end end
        holder.vegaPageBtn = pb
    end
    for _, p in ipairs(pb.parts) do hide(p) end
    pcall(m.paintButton, pb.rec, method(pb.button, "isInFocus") == true, false, nil, true)
end
local function stylePage(st, page)
    local m = menuApi()
    if not m or page == nil then return end
    st.pageScan = (st.pageScan or 0) - 1
    if not get(page, "vegaPageSeen") or st.pageScan <= 0 or not st.pageButtons then
        page.vegaPageSeen = true
        st.pageButtons, st.pageScan = findPageBases(page), 15
        st.pageBlocks = {}
        local c, n = method(page, "getFirstChild"), 0
        while c ~= nil and n < 60 do
            n = n + 1
            if string.find(string.lower(tostring(get(c, "id"))), "28b355279f5726e9", 1, true) then st.pageBlocks[#st.pageBlocks + 1] = c end
            c = method(c, "getNextSibling")
        end
    end
    for _, b in ipairs(st.pageButtons) do if alive(b.holder) then paintPageButton(b, m) end end
    for _, block in ipairs(st.pageBlocks or {}) do hide(block) end
end

local BASE_HIDE = { "background", "kbmarrow", "challengescontainer", "helperbar", "MouseButtonArea" }
local NAV_HIDE = { "Label", "line", "glitch", "subheaderbacker", "subheaderbackerdividerline", "playerdetailsavailability",
    "globalpaneleventbutton", "LobbyTokensButton" }
local PAGE_SHIFT = -595
local function styleTabs(st, color, top)
    local tabs = get(st.base, "Tabs")
    if not tabs then return end
    method(tabs, "SetAnchorsAndPosition", 0.5, 0.5, 0, 1, -272, 272, top, top + 63)
    st.tabScan = (st.tabScan or 0) - 1
    if not st.tabList or st.tabScan <= 0 then st.tabList, st.tabScan = findTabs(tabs), 60 end
    for _, tab in ipairs(st.tabList) do paintTab(tab, color) end
end
local function apply(st, onPause)
    local color = accent()
    for _, n in ipairs(BASE_HIDE) do hide(get(st.base, n)) end
    method(get(st.base, "MouseButtonArea"), "SetHandleMouse", false)
    if onPause then
        for _, n in ipairs(NAV_HIDE) do hide(get(st.nav, n)) end
        local height = styleList(st.list, color)
        if height < 51 then height = 488 end
        local top = math.floor(540 - height / 2)
        method(st.list, "SetAnchorsAndPosition", 0.5, 0.5, 0, 1, -LIST_W / 2, LIST_W / 2, top, top + height)
        styleTabs(st, color, math.max(20, top - 110))
    else
        local page = get(st.base, "activeTabWidget")
        method(page, "SetAnchorsAndPosition", 0, 0, 0, 0, PAGE_SHIFT, PAGE_SHIFT, 0, 0)
        stylePage(st, page)
        styleTabs(st, color, 50)
    end
end
local function parentOf(e) return method(e, "getParent") end
local function findBase(list)
    local e, nav, withBackground = list, nil, nil
    for _ = 1, 14 do
        local up = parentOf(e)
        if up == nil then break end
        e = up
        local id = get(e, "id")
        if nav == nil and (get(e, "zmpausemenubuttons") == list or isName(id, "globalpanelnavigation")) then nav = e end
        if isName(id, "globalpanelbase") or (get(e, "Tabs") ~= nil and get(e, "helperbar") ~= nil) then return e, nav, true end
        if withBackground == nil and get(e, "background") ~= nil then withBackground = e end
    end
    return nil, nav, e ~= list, withBackground
end
local function findById(root, name, depth)
    if root == nil or depth > 14 then return nil end
    local c, n = method(root, "getFirstChild"), 0
    while c ~= nil and n < 400 do
        if isName(get(c, "id"), name) then return c end
        local hit = findById(c, name, depth + 1)
        if hit then return hit end
        c, n = method(c, "getNextSibling"), n + 1
    end
end
local function later(ms, f, owner)
    if owner == nil then
        local getRoot = get(rawget(_G, "LUI"), "GetRoot")
        local ok, root = false, nil
        if type(getRoot) == "function" then ok, root = pcall(getRoot) end
        owner = ok and root or nil
    end
    local timer = owner and method(owner, "Wait", ms)
    if timer then
        timer.onComplete = function() pcall(f) end
    end
end

local function pauseInStack()
    local flow, cod = get(rawget(_G, "LUI"), "FlowManager"), rawget(_G, "CoD")
    local inStack, pauseName = get(flow, "IsInStack"), get(cod, "GetPauseMenuFromCurrentContext")
    if type(inStack) ~= "function" or type(pauseName) ~= "function" then return true end
    local ok, open = pcall(function() return inStack(pauseName()) end)
    return not ok or open == true
end

local function stopPanel(st)
    if S.pauseHolder == st.holder then S.pauseHolder = nil end
    pcall(function() st.holder.vegaPauseState = nil end)
end
local function run(st)
    S.pauseHolder = st.holder
    local function step()
        if not S.enabled or method(st.holder, "IsClosed") == true then return stopPanel(st) end

        if pauseInStack() then st.away = 0 else st.away = (st.away or 0) + 1 end
        if st.away > 60 then return stopPanel(st) end
        if method(st.holder, "getParent") == nil then later(100, step); return end
        local page = get(st.base, "activeTabWidget")
        local pageList = page and get(page, "zmpausemenubuttons")
        if pageList and not get(pageList, "vegaPauseWatched") then
            pageList.vegaPauseWatched = true
            for _, attach in ipairs({ S.onList, rawget(_G, "BO7PauseFrameAttach") }) do
                if type(attach) == "function" then pcall(attach, pageList) end
            end
        end
        local onPause
        if page then
            onPause = pageList ~= nil
            if onPause then st.list, st.nav = pageList, page end
        else
            onPause = alive(st.list)
            if onPause and st.navTab ~= nil then onPause = method(get(st.base, "Tabs"), "GetCurrentTabIndex") == st.navTab end
        end
        apply(st, onPause)
        later(16, step, st.holder)
    end
    later(16, step, st.holder)
end
local function pauseEnabled()
    local m = rawget(_G, "BO7ZMMenuBackground")
    local read = m and get(m, "storeGet")
    if type(read) ~= "function" then return true end
    local ok, v = pcall(read, "pausemenu")
    return not ok or v ~= "0"
end
local function watch(list)
    if not pauseEnabled() or get(list, "vegaPauseWatched") then return end
    list.vegaPauseWatched = true
    local waited = 0
    local function find()
        if not S.enabled then return end
        local base, nav, inTree, fallback = findBase(list)
        waited = waited + 1
        if not base and waited < 120 then later(16, find, list); return end
        if not base and not inTree then
            if waited < 600 then later(16, find, list) end
            return
        end
        local holder = base or fallback or list
        local st = get(holder, "vegaPauseState")
        local fresh = type(st) ~= "table"
        if fresh then st = { holder = holder, base = base or fallback }; holder.vegaPauseState = st end
        st.list, st.nav = list, nav or parentOf(list)
        st.navTab = base and method(get(base, "Tabs"), "GetCurrentTabIndex") or nil
        if fresh then run(st) end
    end
    later(16, find, list)
end
S.watch = function(list)
    if not S.enabled then return end
    if list == nil or frontend() then return end
    pcall(watch, list)
end
local function search(tries, owner)
    if not S.enabled or frontend() then return end
    local getRoot = get(rawget(_G, "LUI"), "GetRoot")
    local ok, root = false, nil
    if type(getRoot) == "function" then ok, root = pcall(getRoot) end
    local list = ok and root and findById(root, "zmpausemenubuttons", 0)
    if list then pcall(watch, list); return end
    local base = ok and root and findById(root, "globalpanelbase", 0)
    if base and pauseEnabled() and type(get(base, "vegaPauseState")) ~= "table" then
        local st = { holder = base, base = base }
        base.vegaPauseState = st
        run(st)
        return
    end
    if tries < 10 then later(200, function() search(tries + 1, owner) end, owner) end
end
local function setField(t, key, value)
    return pcall(function()
        if t[key] ~= nil or type(H) ~= "function" then t[key] = value else t[H(key)] = value end
    end)
end
local function pauseOpen()
    local h = S.pauseHolder
    return h ~= nil and method(h, "IsClosed") ~= true and pauseInStack()
end

local function styleSubMenu(menu)
    if not pauseEnabled() or get(menu, "vegaSubStyled") then return end
    menu.vegaSubStyled = true
    local st = {}
    local function step()
        if not S.enabled or method(menu, "IsClosed") == true or not pauseOpen() then return end
        if method(menu, "getParent") ~= nil then stylePage(st, menu) end
        later(16, step, menu)
    end
    step()
end
local function hook()
    local builder = rawget(_G, "MenuBuilder")
    if builder == nil then return false end
    local original = get(builder, "BuildRegisteredType")
    if type(original) == "function" and not S.typeHooked then
        local wrapper = function(name, ...)
            local w = original(name, ...)
            if S.enabled and w ~= nil and isName(name, "zmpausemenubuttons") and not frontend() then pcall(watch, w) end
            return w
        end
        S.typeHooked = setField(builder, "BuildRegisteredType", wrapper)
        if S.typeHooked then S.typeOriginal, S.typeWrapper = original, wrapper end
    end
    local originalMenu = get(builder, "buildMenu")
    if type(originalMenu) == "function" and not S.menuHooked then
        local wrapper = function(name, ...)
            local menu = originalMenu(name, ...)
            if S.enabled and menu ~= nil and not frontend() and (isName(name, "mppausemenu") or isName(name, "zmpausemenu")) then
                later(100, function() search(0, menu) end, menu)
            elseif S.enabled and menu ~= nil and not frontend() and pauseOpen() then
                later(100, function() styleSubMenu(menu) end, menu)
            end
            return menu
        end
        S.menuHooked = setField(builder, "buildMenu", wrapper)
        if S.menuHooked then S.menuOriginal, S.menuWrapper = originalMenu, wrapper end
    end
    return S.typeHooked and S.menuHooked
end
local function install()
    if not S.enabled then return end
    if not hook() then later(1000, install) end
end
install()
end
local okLoad, errLoad = pcall(vegaPauseMenuModule)
if not okLoad then rawset(_G, "VegaPauseMenuLoadError", tostring(errLoad)) end
end
