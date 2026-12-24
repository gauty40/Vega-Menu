local prev = rawget(_G, "VegaEquipment")
local E = { mine = prev and prev.mine or {}, wraps = prev and prev.wraps or {}, nextAt = 0, calls = 29 }
rawset(_G, "VegaEquipment", E)
local function g(name) return rawget(_G, name) end
local function newest() return g("VegaEquipment") or E end

E.code, E.index = 29601, 202
E.items = {
  { ref = "equip_thermite", name = "Thermite", cost = 300, icon = "ui_cer_br_loot_icon_equipment_thermite",
    desc = "Sticks to zombies and surfaces, then burns everything around it for several seconds." },
  { ref = "equip_claymore", name = "Claymore", cost = 300, icon = "hud_icon_equipment_claymore",
    desc = "Planted mine that blasts the area in front of it when a zombie walks into its laser." },
  { ref = "equip_at_mine", name = "Anti-Tank Mine", cost = 350, icon = "hud_icon_equipment_at_mine",
    desc = "Planted mine that jumps up and explodes in a wide radius when a zombie gets close." },
  { ref = "equip_dart_mark_zero", name = "Guided Dart", cost = 400, icon = "sat_ui_icon_lethal_drone_dart",
    desc = "Explosive dart that flies straight ahead. Press melee while holding it to steer it yourself." },
  { ref = "equip_bunkerbuster", name = "Drill Charge", cost = 350, icon = "saw_ui_icon_lethal_drill_charge",
    desc = "Drills into walls, floors and zombies, then explodes on the other side." } }
E.tac = {
  { ref = "equip_smoke", name = "Smoke Grenade", cost = 250, icon = "sat_ui_icon_tactical_grenade_smoke",
    desc = "Thick smoke cloud. Zombies lose track of anyone standing inside it until it clears." } }
E.groups = { { tab = "lethal", list = E.items, code = 29601 }, { tab = "tactical", list = E.tac, code = 29606 } }
E.k = { items = "3e7884bf4f412c6f", category = "5bd2e7ffb1224e91", itemref = "5d3bf36cd0208187", ref = "89e9c01960f4c582",
  name = "c4bcadba8e631b86", displayname = "455f116bf695c8f6", shortname = "9a661bb517690f26", description = "0cc44970c8397929",
  image = "2ab612888528489a", hudicon = "6c2af16c46114bd3", emptyhudicon = "08efecdf72b19a32", cost = "0bef0691197c9f78",
  dynamiccost = "c89a43c726284aaf", maxstack = "8b4fb25579c73f53", loottype = "de604bfe9c3ff46f", unlockref = "b7790affd384da77",
  gating = "c7679b40127480c8", omnvar = "bad3f6f2a679497d", notify = "8ff238f7dff1082f", menuindex = "30ba635b40657d07",
  tabindex = "b7f04639fd95bc39", showtail = "aafcc2d7201b71ae", sale = "ad7984ddeb5643a7", limit = "0bf57e3302012727" }

function E.on()
  local ok, v = pcall(g("VegaThunderwall").entry, "vegaeq")
  return not (ok and v == "0")
end
function E.addRows(tabs)
  local T, k = g("VegaThunderwall"), E.k
  local H = T.H
  if type(tabs) ~= "table" or not E.on() then return end
  for _, tab in ipairs(tabs) do
    for _, group in ipairs(E.groups) do
    local items = type(tab) == "table" and tab[H(k.category)] == group.tab and tab[H(k.items)]
    local donor = type(items) == "table" and items[1]
    local fresh = type(donor) == "table" and tab[H(k.notify)] == "craft_purchase"
    if fresh then for _, it in ipairs(items) do if it[H(k.itemref)] == group.list[1].ref then fresh = false end end end
    if fresh then
      for i, item in ipairs(group.list) do
        local row = {}
        for key, v in pairs(donor) do row[key] = v end
        for _, key in ipairs({ "loottype", "unlockref", "gating", "omnvar", "sale", "limit" }) do row[H(k[key])] = nil end
        row[H(k.itemref)], row[H(k.displayname)], row[H(k.shortname)] = item.ref, item.name, item.name
        row[H(k.description)], row[H(k.image)] = item.desc, T.TW.asset(item.icon) or item.icon
        row[H(k.cost)], row[H(k.dynamiccost)], row[H(k.maxstack)] = item.cost, item.cost, 2
        row[H(k.notify)], row[H(k.menuindex)] = "perk_choice_purchase", group.code + i - 1
        row[H(k.tabindex)], row[H(k.showtail)] = #items + 1, true
        items[#items + 1] = row
      end
    end
    end
  end
end
function E.bundle(index)
  local item = E.items[(tonumber(index) or 0) - E.index + 1]
  if not item then return nil end
  if not item.bundle then
    local T, k = g("VegaThunderwall"), E.k
    local icon = T.TW.asset(item.icon) or item.icon
    item.bundle = { [T.H(k.ref)] = item.ref, [T.H(k.name)] = item.name, [T.H(k.image)] = icon,
      [T.H(k.hudicon)] = icon, [T.H(k.emptyhudicon)] = icon }
  end
  return item.bundle
end

local function wrap(t, name, hex, make)
  local PH, T = g("PMUHook"), g("VegaThunderwall")
  if type(t) ~= "table" then return end
  local key = T.H(hex)
  local f = t[key]
  if type(f) ~= "function" or PH.has(f, E.mine) or (E.wraps[name] or 0) >= 4 then return end
  E.wraps[name] = (E.wraps[name] or 0) + 1
  local w = PH.wrap(t, name, f, make(f))
  E.mine[w] = true
  t[key] = w
end
function E.step()
  local T = g("VegaThunderwall")
  if not T or not g("PMUHook") or T.inFrontend() then return end
  wrap(g("PurchaseMenuUtils"), "setupmenutabinfo", "249daa49174b1bec", function(f)
    return function(...)
      local tabs = f(...)
      pcall(newest().addRows, tabs)
      return tabs
    end
  end)
  wrap(g("EQUIPMENT"), "getbundlebyindex", "e077fcce02805ace", function(f)
    return function(index, ...)
      local ok, bundle = pcall(newest().bundle, index)
      if ok and bundle then return bundle end
      return f(index, ...)
    end
  end)
  wrap(g("EQUIPMENT"), "getbundlerefforindex", "939de9175800f4c5", function(f)
    return function(index, ...)
      local item = newest().items[(tonumber(index) or 0) - newest().index + 1]
      if item then return item.ref end
      return f(index, ...)
    end
  end)
end
function E.tick()
  if g("VegaEquipment") ~= E then return false end
  local ok, now = pcall(function() return g("Engine").GetMilliseconds() end)
  now = ok and tonumber(now) or nil
  if now then
    if now < E.nextAt then return true end
    E.nextAt = now + 500
  else
    E.calls = E.calls + 1
    if E.calls % 30 ~= 0 then return true end
  end
  pcall(E.step)
  return true
end
pcall(function() Frame.DoWork:Queue(E.tick) end)
