local previous = rawget(_G, "VegaEnhancements")
if previous then
    previous.enabled = false
    if previous.panel then pcall(function() previous.panel:closeTree() end) end
    if previous.hud then pcall(function() previous.hud:closeTree() end) end
end
local S = { enabled = true }
rawset(_G, "VegaEnhancements", S)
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
local function make(kind) return get(get(rawget(_G, "LUI"), kind), "new")() end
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
local function skin(button, w, h)
    local s = { glow = rect(button, -5, -5, w + 10, h + 10, SKIN.glow, 0) }
    s.fill = rect(button, 0, 0, w, h, SKIN.fill, SKIN.fillAlpha)
    s.bar = rect(button, 0, 0, 3, h, SKIN.bar, 0)
    s.edges = { rect(button, 0, 0, w, 1, SKIN.frame), rect(button, 0, h - 1, w, 1, SKIN.frame),
                rect(button, 0, 0, 1, h, SKIN.frame), rect(button, w - 1, 0, 1, h, SKIN.frame) }
    s.accent = rect(button, 0, 0, math.min(40, w), 3, SKIN.accent)
    return s
end
local function paintSkin(s, focused, on, label)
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
    return value and value >= 0 and value <= 31 and value or 0
end
local function saveMask(mask)
    local parts = {}
    for entry in read("kronos_bo6_var"):gmatch("[^;]+") do
        if not entry:match("^vegaenh=") then parts[#parts + 1] = entry end
    end
    parts[#parts + 1] = "vegaenh=" .. tostring(mask)
    return write("kronos_bo6_var", table.concat(parts, ";") .. ";")
end
local function log(message)
    local logger = get(rawget(_G, "KRONOS"), "log") or rawget(_G, "DebugPrint")
    if type(logger) == "function" then pcall(logger, "[Vega Enhancements] " .. tostring(message)) end
end
local function on(mask, bit) return math.floor(mask / bit) % 2 == 1 end
local OPTIONS = {
    { "ZOMBIE COUNTER", 1, "Show living enemies that count toward the current round. Saved for each player." },
    { "DROP POINTS", 2, "D-pad Down drops 100 Essence, or 500 while aiming down sights. Two-second cooldown. Host setting." },
    { "GAMBLER", 4, "A machine near the host's starting position. Use it for 1,000 Essence, once per round. Host setting." },
    { "BANK", 8, "Persistent bank near spawn. Interact deposits 1,000; aim + Interact withdraws 1,000. Host setting." },
    { "WEAPON LOCKER", 16, "Store one weapon between matches. Interact stores; aim + Interact retrieves. Host setting." }
}

function S.open(parent, controller)
    if S.ensureScheduler then S.ensureScheduler() end
    if S.panel then call(S.panel, "closeTree") end
    local panel = make("UIVerticalNavigator")
    S.panel = panel
    position(panel, 0, 0, 1920, 1080)
    call(panel, "SetPriority", 1100)
    rect(panel, 0, 0, 1920, 1080, 0x101118, 0.98)
    call(bold(text(panel, "ENHANCEMENTS", 160, 120, 1400, 60)), "SetFontSize", PT(38))
    text(panel, "Selections save automatically. Gameplay options use the host's settings.", 160, 200, 1600, 36)
    local status = text(panel, "", 160, 960, 1600, 40)
    local buttons, labels, skins = {}, {}, {}
    local selected = 1
    local function close()
        call(panel, "closeTree")
        S.panel = nil
        call(parent, "processEvent", { name = "gain_focus", controller = controller })
    end
    local function paint()
        local mask = loadMask()
        for i, option in ipairs(OPTIONS) do
            call(labels[i], "setText", option[1] .. ": " .. (on(mask, option[2]) and "ON" or "OFF"))
            paintSkin(skins[i], selected == i, on(mask, option[2]), labels[i])
        end
        paintSkin(skins[#OPTIONS + 1], selected == #OPTIONS + 1, false, labels[#OPTIONS + 1])
    end
    for i = 1, #OPTIONS + 1 do
        local index = i
        local button = make("UIButton")
        position(button, 160, 260 + (i - 1) * 110, 1400, 88)
        buttons[i] = button
        skins[i] = skin(button, 1400, 88)
        labels[i] = bold(text(button, i == #OPTIONS + 1 and "BACK" or "", 24, 12, 1300, 36))
        if OPTIONS[i] then text(button, OPTIONS[i][3], 24, 50, 1320, 26) end
        call(button, "setHandleMouse", true)
        call(button, "setFocusable", true)
        call(button, "registerEventHandler", "button_over", function() selected = index; paint() end)
        call(button, "registerEventHandler", "button_action", function()
            if index == #OPTIONS + 1 then close(); return true end
            local mask, bit = loadMask(), OPTIONS[index][2]
            local nextMask = mask + (on(mask, bit) and -bit or bit)
            if saveMask(nextMask) then
                call(status, "setText", "Saved.")
                S.sendIn = 0
                paint()
            else call(status, "setText", "Could not save the setting.") end
            return true
        end)
        call(panel, "addElement", button)
    end
    call(panel, "registerEventHandler", "button_secondary", function() close(); return true end)
    call(panel, "registerEventHandler", "gamepad_button", function(_, event)
        if not event or event.down == false then return end
        if event.button == "secondary" then close(); return true end
        if event.button == "up" then selected = (selected - 2) % (#OPTIONS + 1) + 1
        elseif event.button == "down" then selected = selected % (#OPTIONS + 1) + 1
        else return end
        call(buttons[selected], "processEvent", { name = "gain_focus", controller = controller })
        paint()
        return true
    end)
    call(parent, "addElement", panel)
    call(buttons[1], "processEvent", { name = "gain_focus", controller = controller })
    paint()
end

local function menuOpen()
    local check = get(get(rawget(_G, "LUI"), "FlowManager"), "IsInStack")
    if type(check) ~= "function" then return false end
    for _, name in ipairs({ "ZMArsenalMenu", "zmarsenalmenu", "ZMCraftingMenu" }) do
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
local function step()
    local engine = rawget(_G, "Engine")
    local frontend = get(engine, "InFrontend")
    local ok, front = false, true
    if type(frontend) == "function" then ok, front = pcall(frontend) end
    local isZm = get(rawget(_G, "GameModesUtils"), "isactivegamemodezm")
    local modeOk, zombies = false, false
    if type(isZm) == "function" then modeOk, zombies = pcall(isZm) end
    if not ok or front == true or front == 1 or (modeOk and (zombies == false or zombies == 0)) then
        if S.hud then call(S.hud, "SetAlpha", 0) end
        S.sendIn = 0
        return
    end
    S.sendIn = (S.sendIn or 0) - 1
    if S.sendIn <= 0 then
        local notify = get(engine, "NotifyServer")
        if type(notify) == "function" then pcall(notify, "perk_choice_purchase", 28000 + loadMask()) end
        S.sendIn = 20
    end
    local root = rootForHud()
    if not root then return end
    if root ~= S.root then
        if S.hud then pcall(function() S.hud:closeTree() end) end
        S.root = root
        S.hud = make("UIElement")
        position(S.hud, 0, 0, 1920, 1080)
        call(S.hud, "setHandleMouse", false)
        call(S.hud, "SetPriority", 100)
        S.counter = text(S.hud, "", 24, 12, 500, 34)
        S.gambler = text(S.hud, "", 460, 750, 1100, 64)
        S.storage = text(S.hud, "", 360, 690, 1300, 50)
        S.refund = text(S.hud, "", 460, 830, 1100, 40)
        call(root, "addElement", S.hud)
    end
    local hidden = menuOpen() or rawget(_G, "ChaosHideHud") == true
    call(S.hud, "SetAlpha", hidden and 0 or 1)
    local count = read("vega_enh_count")
    call(S.counter, "setText", on(loadMask(), 1) and count:match("^%d+$") and ("ZOMBIES: " .. count) or "")
    local storageHint = read("vega_storage_hint")
    call(S.storage, "setText", storageHint)
    local refund = read("bo7_cp_refund_status")
    if refund ~= S.lastRefund then
        if refund:match("^refunded:") then S.refundText = "PERK REFUNDED: 60% OF PRICE"; S.refundTicks = 40
        elseif refund:match("^failed:") then S.refundText = "PERK COULD NOT BE REMOVED - NO REFUND GIVEN"; S.refundTicks = 40
        elseif refund:match("^eternal:") then S.refundText = "ETERNAL PERKS CANNOT BE REFUNDED"; S.refundTicks = 40 end
        S.lastRefund = refund
    end
    S.refundTicks = (S.refundTicks or 0) - 1
    call(S.refund, "setText", S.refundTicks > 0 and S.refundText or read("bo7_cp_refund_hint"))
    local result = read("vega_enh_gambler_result")
    if result ~= S.lastResult then
        local outcome = tonumber(result:match("^(%d):") or "")
        if S.lastResult ~= nil and outcome then
            S.resultText = ({ "+3000 ESSENCE", "+5000 ESSENCE", "AMMO REFILLED", "RANDOM PERK", "LOST HALF YOUR ESSENCE", "NOTHING THIS TIME", "NOT ENOUGH ESSENCE (1000 REQUIRED)" })[outcome + 1]
            S.resultTicks = 60
        end
        S.lastResult = result
    end
    S.resultTicks = (S.resultTicks or 0) - 1
    call(S.gambler, "setText", S.resultTicks > 0 and S.resultText and ("GAMBLER: " .. S.resultText) or read("vega_enh_gambler_hint"))
end
local function tick()
    if not S.enabled then return false end
    local ok, err = pcall(step)
    if not ok and err ~= S.lastError then
        S.lastError = err
        log("update failed: " .. tostring(err))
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
        log("waiting for a UI root")
    end
end
ensureScheduler = function()
    if not S.enabled or S.scheduled then return end
    local dw = get(rawget(_G, "Frame"), "DoWork")
    local queue = get(dw, "Queue") or get(dw, "queue")
    if type(queue) == "function" then
        local frames = 0
        local ok, err = pcall(queue, dw, function()
            if not S.enabled then S.scheduled = false; return false end
            frames = frames + 1
            if frames % 6 == 0 then tick() end
            return true
        end)
        if ok then
            S.scheduled = true
            log("frame scheduler ready")
            return
        end
        log("frame scheduler unavailable: " .. tostring(err))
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
    pcall(onRequire, function() ensureScheduler() end)
end
ensureScheduler()
log("module loaded")

local lui = rawget(_G, "LUI")
local builder = get(lui, "MenuBuilder") or rawget(_G, "MenuBuilder")
local originalBuild = get(builder, "BuildRegisteredType")
if type(originalBuild) == "function" then
    local wrapper = function(...)
        local result = originalBuild(...)
        if S.enabled then ensureScheduler() end
        return result
    end
    pcall(function() builder.BuildRegisteredType = wrapper end)
    H = rawget(_G, "xhash") or rawget(_G, "PushXHash") or H
    if type(H) == "function" then
        pcall(function() builder[H("BuildRegisteredType")] = wrapper end)
    end
end
