local prev = rawget(_G, "VegaThunderwall")
local V = { toggle = "vegatw", pickEntry = "vegatwa", said = {},
  mine = prev and prev.mine or {}, wraps = prev and prev.wraps or {} }
rawset(_G, "VegaThunderwall", V)

local function uleb(n) local t = {} repeat local b = n % 128; n = math.floor(n / 128); if n > 0 then b = b + 128 end; t[#t + 1] = string.char(b) until n == 0; return table.concat(t) end
local HC = {}
local function H(hex, kind)
  kind = kind or 0
  local hk = HC[kind]
  if hk == nil then hk = {}; HC[kind] = hk end
  local hit = hk[hex]
  if hit ~= nil then return hit end
  local h = hex:gsub("^0*", ""); h = string.rep("0", 16 - #h) .. h
  local b8 = {}
  for i = 8, 1, -1 do b8[#b8 + 1] = string.char(tonumber(h:sub(i * 2 - 1, i * 2), 16)) end
  local kgc = string.char(4, kind) .. table.concat(b8)
  local bc = string.char(0x28, 0, 0, 0) .. string.char(0x4d, 0, 2, 0)
  local body = string.char(0, 0, 2, 0) .. uleb(1) .. uleb(0) .. uleb(2) .. bc .. kgc
  local chunk = string.char(27) .. "LJ" .. string.char(0x84) .. uleb(0x1a) .. uleb(#body) .. body .. string.char(0)
  hit = assert(load(chunk))()
  hk[hex] = hit
  return hit
end
local function g(name) return rawget(_G, name) end
local unpack = unpack or table.unpack
V.H = H
local K_GETDV, K_SETDV, K_INFRONT, K_BO6VAR = "254084d7ca2317bb", "1e3cb005036e0c0f", "112586a3f4fb490e", "9501b5803b01ae76"

function V.say(s)
  s = tostring(s)
  if V.said[s] then return end
  V.said[s] = true
  pcall(function()
    local D = g("Dvar")
    local h = H("67730584afc6ee3d", 1)
    local cur = tostring(D[H(K_GETDV)](h) or "")
    local top, lines = 0, {}
    for line in cur:gmatch("[^\n]+") do
      local q = tonumber(line:match("^(%d+)\t"))
      if q and q > top then top = q end
      lines[#lines + 1] = line
    end
    local text = ("Vega thunderwall: " .. s):gsub("[\t\n\r]", " ")
    table.insert(lines, 1, (top + 1) .. "\t" .. text:sub(1, 180))
    while #lines > 10 do lines[#lines] = nil end
    D[H(K_SETDV)](h, table.concat(lines, "\n"))
  end)
end
function V.inFrontend()
  local ok, v = pcall(function() return g("Engine")[H(K_INFRONT)]() end)
  return ok and v == true
end

function V.handles()
  if V.hs then return V.hs end
  local hs = {}
  local HD = g("xhashdvar")
  if type(HD) == "function" then local ok, h = pcall(HD, "kronos_bo6_var"); if ok and h ~= nil then hs[#hs + 1] = h end end
  local ok, h = pcall(H, K_BO6VAR, 1)
  if ok and h ~= nil then hs[#hs + 1] = h end
  if #hs > 0 then V.hs = hs end
  return hs
end
function V.read()
  local D = g("Dvar")
  local get = D and D[H(K_GETDV)]
  if type(get) ~= "function" then return nil end
  local read = false
  for _, h in ipairs(V.handles()) do
    local ok, v = pcall(get, h)
    if ok then
      read = true
      local s = tostring(v or "")
      if s ~= "" then V.lastGood = true; return s end
    end
  end
  return read and "" or nil
end
function V.entry(key)
  local cur = V.read()
  return cur and (";" .. cur):match(";" .. key .. "=([^;]*)") or nil
end
function V.setEntry(key, value)
  local cur = V.read()
  if cur == nil or (cur == "" and V.lastGood) then return false end
  local out = {}
  for e in cur:gmatch("[^;]+") do if e:sub(1, #key + 1) ~= key .. "=" then out[#out + 1] = e end end
  out[#out + 1] = key .. "=" .. value
  local text = table.concat(out, ";") .. ";"
  local D = g("Dvar")
  for _, h in ipairs(V.handles()) do pcall(function() D[H(K_SETDV)](h, text) end) end
  return V.read() == text
end
function V.on()
  local ok, v = pcall(V.entry, V.toggle)
  return not (ok and v == "0")
end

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
function V.wrap(t, hex, make, label, name)
  label = label or hex
  local kk = H(hex)
  local f = t[kk]
  if type(f) ~= "function" or V.mine[f] or PH.has(f, V.mine) or (V.wraps[label] or 0) >= 4 then return end
  V.wraps[label] = (V.wraps[label] or 0) + 1
  local w = PH.wrap(t, name or label, f, make(f))
  V.mine[w] = true
  if not pcall(function() t[kk] = w end) or t[kk] ~= w then pcall(rawset, t, kk, w) end
  if t[kk] == w then V.say("wrapped " .. label) end
end

V.MOD_ID = 9000001
V.AUGS = {
  [9000002] = { "Backdraft", maj = 1, desc = "Each thrown body blasts the zombies where it lands. Specials and elites take one blast per wave." },
  [9000003] = { "Second Gust", maj = 2, desc = "A second later, another wave fires wherever you're aiming, at half range." },
  [9000004] = { "Pressure Front", maj = 3, desc = "The wave rolls 50% further over one second and hits zombies that walk into it." },
  [9000005] = { "Wide Front", min = 1, desc = "The wave's cone is 15 degrees wider." },
  [9000006] = { "Heavy Air", min = 2, desc = "Special and elite zombies take double damage from the wave." },
  [9000007] = { "Steady Gale", min = 3, desc = "Thunderwall recharges 30% faster." } }

V.TW = { code = 7700, id = 9, key = "thunderwall", name = "Thunderwall", rowIcon = "vega_ammo_thunderwall_256",
  hudIcon = "vega_ammo_thunderwall_128", channel = "craft_purchase", ammoTab = "arsenal_ammomod_purchase",
  desc = "Shots can send out a wall of air that kills and throws the zombies in front of you. Special and elite zombies take heavy damage.",
  assets = {},
  k = { tabs = "249daa49174b1bec", items = "3e7884bf4f412c6f", notify = "8ff238f7dff1082f", itemref = "5d3bf36cd0208187",
    displayname = "455f116bf695c8f6", altname = "9a661bb517690f26", description = "0cc44970c8397929",
    image = "2ab612888528489a", pindex = "30ba635b40657d07", tabitemindex = "b7f04639fd95bc39",
    lockcheck = "c7679b40127480c8", lootref = "b7790affd384da77",
    bundle = "f0529fe228798c42", nameOf = "189b2d5c15a22035", idOf = "d25058bcee30a5c9",
    hudicon = "6c2af16c46114bd3", modname = "a7ed97e80a63be3e" } }
function V.TW.asset(name)
  local T = V.TW
  if T.assets[name] == nil then
    local ok, v = pcall(function() return g("CLUA").PushXHashAsset(name) end)
    T.assets[name] = (ok and v ~= nil) and v or false
  end
  return T.assets[name] or nil
end
function V.TW.add(list)
  local T, k = V.TW, V.TW.k
  if type(list) ~= "table" or not V.on() then return end
  for _, tab in ipairs(list) do
    if type(tab) == "table" and tostring(tab[H(k.notify)]) == T.ammoTab then
      local items = tab[H(k.items)]
      if type(items) ~= "table" then return end
      local tpl
      for _, it in ipairs(items) do
        if type(it) == "table" then
          if it[H(k.itemref)] == T.key then return end
          if it[H(k.itemref)] == "shatterblast" then tpl = it end
        end
      end
      tpl = tpl or items[#items]
      if type(tpl) ~= "table" then return end
      local row = {}
      for kk, v in pairs(tpl) do row[kk] = v end
      row[H(k.displayname)] = T.name
      row[H(k.description)] = T.desc
      row[H(k.itemref)] = T.key
      row[H(k.notify)] = T.channel
      local maj, mn, mn2 = T.picks()
      row[H(k.pindex)] = T.code + mn2 * 16 + maj * 4 + mn
      row[H(k.altname)], row[H(k.lockcheck)], row[H(k.lootref)], row.loottype = nil, nil, nil, nil
      local img = T.asset(T.rowIcon)
      if img ~= nil then row[H(k.image)] = img end
      items[#items + 1] = row
      row[H(k.tabitemindex)] = #items
      V.say("row added to the Arsenal's ammo mod tab")
      return
    end
  end
end
function V.TW.augOf(kind, n)
  if n == 0 then return nil end
  for id, a in pairs(V.AUGS) do if a[kind] == n then return id, a end end
  return nil
end
function V.TW.picks()
  local v = V.entry(V.pickEntry) or ""
  local function digit(i)
    local n = tonumber(v:sub(i, i)) or 0
    return n <= 3 and n or 0
  end
  local maj, mn, mn2 = digit(1), digit(2), digit(3)
  if mn2 == mn then mn2 = 0 end
  return maj, mn, mn2
end
function V.TW.setPick(kind, n)
  n = math.floor(tonumber(n) or 0)
  if n < 0 or n > 3 then return false end
  local maj, mn, mn2 = V.TW.picks()
  if kind == "maj" then maj = n elseif kind == "min" then mn = n elseif kind == "min2" then mn2 = n else return false end
  return V.setEntry(V.pickEntry, maj .. mn .. mn2) and true or false
end
function V.TW.fitGrid(el)
  if not V.on() then return end
  local grid
  pcall(function() grid = el[H("fe32d2cd0b0bdc83")] end)
  if grid == nil then V.say("no grid in the ammo mod widget"); return end
  local cols = pcall(function() grid:SetMaxVisibleColumns(9) end)
  local gap = pcall(function() grid._spacingX = 7 end)
  V.say("ammo mod grid " .. (cols and "set to 9 columns" or "kept 8 columns (no SetMaxVisibleColumns)") .. (gap and ", spacing 7" or ""))
end
function V.TW.hudIcon(el, c)
  local T = V.TW
  local src = g("_DataSources")[H("08f73707b5922e00")][H("95ee2f82995715a1")][H("4580fab03b7eb9c0")][H("a0b610205f2c6e01")]
  local mod, image = src[H("45963cd627ebe312")], src[H("20314bccb6b5cf4c")]
  for _, key in ipairs({ "4126cc0e7b8196fd", "d3dd17d8dd50d547" }) do
    local icon, shown = el[H(key)], false
    if icon then
      local function paint()
        local asset = V.on() and tonumber(mod:GetValue(c)) == T.id and T.asset(T.hudIcon)
        if asset then
          icon:setImage(g("RegisterMaterial")(asset), 0)
          shown = true
        elseif shown then
          shown = false
          icon[H("9808f8371f5a5c56")](icon, image:GetValue(c))
        end
      end
      local function update() pcall(paint) end
      mod:AddSubscriber(el, c, update)
      image:AddSubscriber(el, c, update)
      update()
    end
  end
end
function V.built(t, el, data)
  local s = tostring(t):lower()
  if s == tostring(H("ddb4172a367ec31e")):lower() or s == "zmammomodwidget" then V.TW.fitGrid(el)
  elseif s == tostring(H("979c695fd683d45c")):lower() or s == "zmammocounterpanel" or s == tostring(H("db3311462efd5c1c")):lower() or s == "zmammocounterpanelclassic" then
    V.TW.hudIcon(el, type(data) == "table" and data.controllerIndex or 0)
  elseif s == tostring(H("1cf0ccf77f04440e")):lower() or s == "augmentlistitemdetail" then V.TA.fitCard(el, type(data) == "table" and data.controllerIndex or 0) end
end
local function newest()
  local C = g("VegaThunderwall")
  return type(C) == "table" and C.TA and C or V
end
function V.TW.hookBuild()
  local MB = g("MenuBuilder")
  local cur = type(MB) == "table" and MB.BuildRegisteredType
  if type(cur) ~= "function" or V.mine[cur] or (V.wraps.build or 0) >= 4 then return end
  V.wraps.build = (V.wraps.build or 0) + 1
  local w = function(t, ...)
    local a, b, c = cur(t, ...)
    if a then pcall(newest().built, t, a, (...)) end
    return a, b, c
  end
  V.mine[w] = true
  MB.BuildRegisteredType = w
end
local function after(f, fn)
  return function(...)
    local r = { n = 0 }
    local function keep(...) r.n = select("#", ...); for i = 1, r.n do r[i] = select(i, ...) end end
    keep(f(...))
    local ok, e = pcall(fn, r[1], ...)
    if not ok then V.say("error: " .. tostring(e)) end
    return unpack(r, 1, r.n)
  end
end
function V.TW.hook()
  local T, k = V.TW, V.TW.k
  pcall(T.hookBuild)
  local P = g("PurchaseMenuUtils")
  if type(P) == "table" then V.wrap(P, k.tabs, function(f) return after(f, function(list) T.add(list) end) end, "tabs", "setupmenutabinfo") end
  local W = g("WEAPON")
  if type(W) ~= "table" then return end
  local function ours(id) return tonumber(id) == T.id end
  V.wrap(W, k.bundle, function(f)
    return function(id, ...)
      if ours(id) then
        if not T.bundleT then
          T.bundleT = { [H(k.modname)] = T.key }
          local img = T.asset(T.hudIcon)
          if img ~= nil then T.bundleT[H(k.hudicon)] = img end
        end
        return T.bundleT
      end
      return f(id, ...)
    end
  end, "bundle")
  V.wrap(W, k.nameOf, function(f) return function(id, ...) if ours(id) then return T.key end return f(id, ...) end end, "nameOf")
  V.wrap(W, k.idOf, function(f) return function(name, ...) if name == T.key then return T.id end return f(name, ...) end end, "idOf")
end

V.TA = { ref = "thunderwall",
  k = { cache = "d847872560dcd8e4", majors = "8434963d477db8ea", minors = "f0c4027e837ad8e6", types = "a79439ef7bfa9c2d",
    build = "52e47d640bf4ca01", split = "5475b1994744c0ee", list = "236a81b14f8791e4", acc = "968cbcdc493fcbd5",
    modlist = "55c6f2c9419484c3", data = "855b556730a34a05", ref = "89e9c01960f4c582", displayname = "455f116bf695c8f6",
    description = "0cc44970c8397929", icon = "dbff4cc56c2092f0", hudicon = "6c2af16c46114bd3",
    lootid = "8028887f70bf5eba", isunlocked = "13d8bd2b211db6cc", type = "a79439ef7bfa9c2d",
    augmentlist = "acf1181130b407c0", bonusflag = "ec3cc683adba54e8", major = "d52e23a5083356c2",
    minor = "81a1af62b7d5740e", ammo = "cf352102512cc494", etypes = "f8e9bcb276da4950",
    owned = "33568d3533d63f69", count = "50a99e04e868c330",
    show = "fbd0a0a6189d7e1a", selectInit = "7bfcdbb61ea41c57", modelsel = "68753451b32877ef", model = "9de543933e6e703a" },
  crate = { "vega_crate_thunderwall", "vega_crate_thunderwall_small", left = -16, top = 216, width = 1376, height = 784 },
  bench = { "vega_crate_thunderwall_bench", left = 256, top = 536, width = 692, height = 364, wait = 850, fade = 200 },
  label = { "vega_flask_thunderwall", left = 1393.9, top = 425.1, width = 110.4, height = 111.8, wait = 850, fade = 200 },
  landing = "71159a6814a9ba25" }
function V.TA.isAmmo(t)
  local Z = g("ZMAUGMENT")
  local et = type(Z) == "table" and Z[H(V.TA.k.etypes)]
  local ammo = type(et) == "table" and et[H(V.TA.k.ammo)] or 1
  return t == ammo
end
function V.TA.on() return V.inFrontend() and V.on() end
function V.TA.research(c)
  local v
  pcall(function()
    v = g("_DataSources")[H("08f73707b5922e00")][H("f71428806887f67d")][H("4c6b47851c61594d")][H("91ee54aa345981e3")]:GetValue(c or 0)
  end)
  return v == true or v == 1
end
function V.TA.refOf(it)
  if type(it) ~= "table" then return nil end
  local r = it[H(V.TA.k.ref)]
  if r == nil then r = rawget(it, "ref") end
  return r
end
function V.TA.fakeItem(list)
  local A, k, T = V.TA, V.TA.k, V.TW
  local base
  for _, it in ipairs(list) do if A.refOf(it) == "shatterblast" then base = it[H(k.data)] end end
  if base == nil then return nil end
  local over = { [H(k.displayname)] = T.name, [H(k.description)] = T.desc, [H(k.lootid)] = V.MOD_ID }
  local img = T.asset(T.hudIcon)
  if img ~= nil then over[H(k.hudicon)] = img end
  local blocked = { [H(k.augmentlist)] = true }
  local data = setmetatable({}, { __index = function(_, key)
    local v = over[key]
    if v ~= nil then return v end
    if blocked[key] then return nil end
    return base[key]
  end })
  return { [H(k.data)] = data, [H(k.ref)] = A.ref }
end
function V.TA.entries(Z)
  local k, T = V.TA.k, V.TW
  local cache = Z[H(k.cache)]
  local sb = type(cache) == "table" and cache["shatterblast"]
  if type(sb) ~= "table" then return nil end
  local types = Z[H(k.types)]
  local tMaj = type(types) == "table" and types[H(k.major)]
  local tMin = type(types) == "table" and types[H(k.minor)]
  if tMaj == nil then tMaj = true end
  if tMin == nil then tMin = false end
  local tpl = {}
  for _, e in ipairs(sb) do
    if type(e) == "table" and not e[H(k.bonusflag)] then
      local t = e[H(k.type)]
      if t == tMaj and not tpl.maj then tpl.maj = e end
      if t == tMin and not tpl.min then tpl.min = e end
    end
  end
  if not (tpl.maj and tpl.min) then return nil end
  local out = { isUnlocked = true, isResearchComplete = true, totalProgress = 0, amountNeededToUnlock = 0,
    currentTier = 0, isSorted = true }
  local img = T.asset(T.hudIcon)
  for _, kind in ipairs({ "maj", "min" }) do
    for n = 1, 3 do
      local id, a = T.augOf(kind, n)
      if id then
        local e = {}
        for kk, v in pairs(tpl[kind]) do e[kk] = v end
        e[H(k.displayname)] = a[1]
        e[H(k.description)] = a.desc
        if img ~= nil then e[H(k.icon)] = img end
        e[H(k.lootid)] = id
        e[H(k.type)] = kind == "maj" and tMaj or tMin
        e[H(k.isunlocked)] = true
        e[H(k.bonusflag)] = nil
        out[#out + 1] = e
      end
    end
  end
  return out, tMaj
end
function V.TA.fill(Z, splitToo)
  local A, k = V.TA, V.TA.k
  local cache = Z[H(k.cache)]
  if type(cache) ~= "table" then return end
  local list, tMaj = A.entries(Z)
  if not list then V.say("no Shatter Blast entries to copy yet"); return end
  cache[A.ref] = list
  if not splitToo then return end
  local maj, mn = {}, {}
  for _, e in ipairs(list) do if e[H(k.type)] == tMaj then maj[#maj + 1] = e else mn[#mn + 1] = e end end
  local M, N = Z[H(k.majors)], Z[H(k.minors)]
  if type(M) == "table" then M[A.ref] = maj end
  if type(N) == "table" then N[A.ref] = mn end
  V.say("card ready: " .. #maj .. " majors, " .. #mn .. " minors")
end
function V.TA.slot(slot)
  local kind = slot == 1 and "maj" or "min"
  local pick = slot == 3 and "min2" or kind
  return {
    get = function() return V.TW.augOf(kind, (select(slot, V.TW.picks()))) or 0 end,
    set = function(_, v)
      local a = V.AUGS[tonumber(v) or -1]
      local n = a and a[kind] or 0
      if not V.TW.setPick(pick, n) then V.say("pick not saved (" .. pick .. " " .. n .. ")") end
    end }
end
V.TA.acc = { majorAugment = V.TA.slot(1), minorAugment = V.TA.slot(2), bonusMinorAugment = V.TA.slot(3) }
function V.TA.ours(id)
  local n = tonumber(id)
  return n ~= nil and (n == V.MOD_ID or V.AUGS[n] ~= nil)
end
function V.TA.focused()
  local src = g("_DataSources")[H("08f73707b5922e00")][H("f71428806887f67d")][H("245fe50101913181")][H("d5fe8eb2e4108e89")]
  return src, src[H("5beca02b7d3b7030")]
end
function V.TA.isCard(item, c)
  return item ~= nil and tostring(item[H(V.TA.k.ref)]:GetValue(c)) == V.TA.ref
end
local function showPicture(menu, key, C)
  local img = menu[key]
  if img == nil then
    local asset = V.TW.asset(C[1]) or C[2] and V.TW.asset(C[2])
    if asset == nil then V.say("no picture " .. C[1] .. ": the game's own stays"); return false end
    img = g("LUI").UIImage.new()
    img:SetAnchorsAndPosition(0, 1, 0, 1, C.left, C.left + C.width, C.top, C.top + C.height)
    img:setImage(g("RegisterMaterial")(asset), 0)
    img:setPriority(-50)
    local first = menu:getFirstChild()
    if first then img:addElementBefore(first) else menu:addElement(img) end
    menu[key] = img
    if C.wait then
      img:SetAlpha(0, 0)
      if not pcall(function() img:Wait(C.wait).onComplete = function() img:SetAlpha(1, C.fade) end end) then img:SetAlpha(1, 0) end
    end
    V.say("picture added: " .. C[1])
  end
  img:SetVisible(true)
  return true
end
function V.TA.showCrate(menu)
  local A = V.TA
  if tostring(menu.id) ~= tostring(H(A.landing)) then return showPicture(menu, "vegaTwCrate", A.crate) end
  showPicture(menu, "vegaTwLabel", A.label)
  return showPicture(menu, "vegaTwCrate", A.bench)
end
function V.TA.hideCrate(menu)
  for _, key in ipairs({ "vegaTwCrate", "vegaTwLabel" }) do
    if menu[key] ~= nil then menu[key]:SetVisible(false) end
  end
end
local function standIn(t, over) return setmetatable(over, { __index = function(_, key) return t[key] end }) end
function V.TA.crateItem(menu, c, src, research)
  local A, k = V.TA, V.TA.k
  if not research and A.on() then
    local item = src:GetValue(c)
    if A.isCard(item, c) then
      local noModel = standIn(item[H(k.modelsel)], { [H(k.model)] = { GetValue = function() return "" end } })
      local ours = standIn(item, { [H(k.modelsel)] = noModel })
      if A.showCrate(menu) then return { GetValue = function() return ours end } end
      return src
    end
  end
  A.hideCrate(menu)
  return src
end

function V.TA.isDesc(text)
  for _, a in pairs(V.AUGS) do if a.desc == text then return true end end
  return false
end
function V.TA.fitText(el, fit, now)
  if el == nil or el.vegaTwFit then return end
  local set, was = el.setText, false
  if type(set) ~= "function" then V.say("no setText on a description"); return end
  el.vegaTwFit = true
  el.setText = function(self, text, ...)
    local ok, ours = pcall(function() return V.on() and V.TA.isDesc(text) end)
    ours = ok and ours or false
    if ours ~= was then was = ours; pcall(fit, self, ours) end
    return set(self, text, ...)
  end
  if V.TA.isDesc(now) then el:setText(now) end
end
function V.TA.fitCard(card, c)
  if not V.TA.on() then return end
  local A, k = V.TA, V.TA.k
  local tile = card[H("2a084e4d41f1cee5")]
  local now
  pcall(function() now = A.focused()[H("9ffbb43d0bae02ea")]:GetValue(c)[H(k.description)]:GetValue(c) end)
  A.fitText(tile and tile[H(k.description)], function(el, ours) el:SetMaxVisibleLines(ours and 3 or 2) end, now)
  A.fitText(card[H("da54c6273f43d368")], function(el, ours)
    el:SetWordWrap(ours)
    el:SetAutoScroll(ours and 0 or 2)
    if not ours then el:SetAutoScrollStyle(1) end
    el:SetAnchorsAndPosition(0, 1, 1, 0, 0, 468, 20, ours and 98 or 44)
  end)
end
function V.TA.hook()
  local A, k = V.TA, V.TA.k
  pcall(V.TW.hookBuild)
  local Z = g("ZMAUGMENT")
  if type(Z) == "table" then
    local function onlyOn(fn) return function(...) if A.on() then fn(...) end end end
    V.wrap(Z, k.build, function(f) return after(f, onlyOn(function() A.fill(Z, true) end)) end, "build cache")
    V.wrap(Z, k.split, function(f) return after(f, onlyOn(function(_, _, t) if A.isAmmo(t) then A.fill(Z, true) end end)) end, "split")
    V.wrap(Z, k.acc, function(f)
      return function(c, ref, ...)
        if ref == A.ref then return A.acc end
        return f(c, ref, ...)
      end
    end, "accessor")
    V.wrap(Z, k.list, function(f)
      return function(c, t, ...)
        local W = g("WEAPON")
        local okOn, on = pcall(function() return A.on() and not A.research(c) end)
        local orig = type(W) == "table" and W[H(k.modlist)]
        if not (okOn and on and type(orig) == "function") then return f(c, t, ...) end
        local tmp = function(...)
          local list = orig(...)
          local okA = pcall(function()
            if type(list) ~= "table" then return end
            for _, it in ipairs(list) do if A.refOf(it) == A.ref then return end end
            local it = A.fakeItem(list)
            if it then list[#list + 1] = it; V.say("card added to the ammo mod list") end
          end)
          if not okA then V.say("card not added") end
          return list
        end
        W[H(k.modlist)] = tmp
        local res = { n = 0 }
        local function keep(...) res.n = select("#", ...); for i = 1, res.n do res[i] = select(i, ...) end end
        keep(pcall(f, c, t, ...))
        if W[H(k.modlist)] == tmp then W[H(k.modlist)] = orig end
        if not res[1] then error(res[2], 0) end
        return unpack(res, 2, res.n)
      end
    end, "list")
    V.wrap(Z, k.show, function(f)
      return function(menu, c, src, research, ...)
        local N = newest()
        local ok, s = pcall(N.TA.crateItem, menu, c, src, research)
        if not ok then
          V.say("error: crate " .. tostring(s))
          pcall(N.TA.hideCrate, menu)
        end
        return f(menu, c, ok and s or src, research, ...)
      end
    end, "crate")
    V.wrap(Z, k.selectInit, function(f)
      return after(f, function(_, menu, c)
        local N = newest()
        if not N.TA.on() then return end
        local _, src = N.TA.focused()
        if N.TA.isCard(src:GetValue(c), c) then N.TA.showCrate(menu) end
      end)
    end, "select screen")
    if A.on() then
      local cache, M = Z[H(k.cache)], Z[H(k.majors)]
      if type(cache) == "table" and (cache[A.ref] == nil or (type(M) == "table" and M[A.ref] == nil)) then pcall(A.fill, Z, true) end
    end
  end
  for _, x in ipairs({ { "LOOT", k.owned, true }, { "LOOT", k.count, 1 }, { "PROGRESSION", k.owned, true } }) do
    local T = g(x[1])
    if type(T) == "table" then
      V.wrap(T, x[2], function(f)
        return function(c, id, ...)
          if A.ours(id) and V.on() then return x[3] end
          return f(c, id, ...)
        end
      end, x[1] .. " " .. x[2])
    end
  end
end

V.nextAt, V.calls = 0, 29
pcall(V.TW.hookBuild)
function V.step()
  if not V.on() then return end
  if V.inFrontend() then V.TA.hook() else V.TW.hook() end
end
function V.tick()
  if rawget(_G, "VegaThunderwall") ~= V then return false end
  local okE, now = pcall(function() return g("Engine").GetMilliseconds() end)
  now = okE and tonumber(now) or nil
  if now then
    if now < V.nextAt then return true end
    V.nextAt = now + 500
  else
    V.calls = V.calls + 1
    if V.calls % 30 ~= 0 then return true end
  end
  local ok, e = pcall(V.step)
  if not ok then V.say("error: " .. tostring(e)) end
  return true
end
pcall(function() Frame.DoWork:Queue(V.tick) end)
