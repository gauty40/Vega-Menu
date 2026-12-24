local C = rawget(_G, "VegaCursor") or {}
rawset(_G, "VegaCursor", C)

C.THEMES = {
    { name = "DEFAULT" },
    { name = "PURPLE", image = "sat_ui_cursor_arrow_active_purple" },
    { name = "CHRISTMAS", image = "xmas_ui_cursor_arrow_active" },
}

local GET_LUI_ROOT, TRY_ENABLE_HW_CURSOR = "3ee6f69fea944b13", "5bafb5e38e418f61"
local XH = rawget(_G, "xhash")
local function index(t, k) return t[k] end
local function get(t, key)
    if t == nil then return nil end
    local ok, v = pcall(index, t, key)
    if ok and v ~= nil then return v end
    if type(XH) ~= "function" then return nil end
    local okH, h = pcall(XH, key)
    if not okH then return nil end
    ok, v = pcall(index, t, h)
    return ok and v or nil
end
local function call(t, key, ...)
    local f = get(t, key)
    if type(f) == "function" then return f(t, ...) end
end
local function luiRoot()
    local f = rawget(_G, "Engine")[KRONOS.H(GET_LUI_ROOT)]
    return f and f()
end

function C.index()
    local bg = rawget(_G, "BO7ZMMenuBackground")
    local ok, v = pcall(function() return bg.storeGet("cursor") end)
    local n = ok and tonumber(v) or 2
    return C.THEMES[n] and n or 1
end
local function image() return C.THEMES[C.index()].image end

local function material(name)
    local hash = rawget(_G, "xhashasset") or (rawget(_G, "CLUA") and CLUA.PushXHashAsset)
    return RegisterMaterial(type(hash) == "function" and hash(name) or name)
end

local MO = rawget(_G, "Mouse")
local HW_KEY = KRONOS.H(TRY_ENABLE_HW_CURSOR)
if MO and MO[HW_KEY] ~= C.hwWrap then C.hw = MO[HW_KEY] end
local function hardware(on) if C.hw then pcall(C.hw, on) end end

local function overlay(root)
    if C.el and C.elRoot == root then return C.el end
    if C.el then
        pcall(call, C.el, "closeTree")
        pcall(call, C.el, "RemoveFromParent")
    end
    local el = LUI.UIImage.new()
    el.id = "VegaCursorOverlay"
    call(el, "SetAnchorsAndPosition", 0, 1, 0, 1, -64, 64, -64, 64)
    call(el, "setPriority", (LUI.UIMouseCursor.priority or 1000) + 1)
    pcall(call, el, "setHandleMouse", false)
    call(el, "SetAlpha", 0)
    call(root, "addElement", el)
    C.el, C.elRoot, C.shown, C.elImg = el, root, nil, nil
    return el
end

local function follow()
    local root = luiRoot()
    if not root then return end
    local img = image()
    if not img and not C.el then return end
    local el = overlay(root)
    local cursor = root.cursor
    local show = img ~= nil and cursor ~= nil and cursor.showCursor == 1 and not cursor.hiddenInCinematic and C.x ~= nil
    if show then
        if C.elImg ~= img then
            C.elImg = img
            call(el, "setImage", material(img), 0)
        end
        local ux, uy = call(root, "PixelsToUnits", C.x, C.y)
        if ux and uy then call(el, "SetAnchorsAndPosition", 0, 1, 0, 1, ux - 64, ux + 64, uy - 64, uy + 64) end
    end
    if C.shown ~= show then
        C.shown = show
        call(el, "SetAlpha", show and 1 or 0)
    end
end
function C.follow() pcall(follow) end

function C.apply(repaint)
    if repaint then C.elImg = nil end
    local ok, root = pcall(luiRoot)
    local cursor = ok and root and root.cursor
    if image() then hardware(false)
    elseif cursor then hardware(cursor.showCursor == 1 and not cursor.hiddenInCinematic) end
    C.follow()
end

function C.cycle(step)
    local bg = rawget(_G, "BO7ZMMenuBackground")
    local n = (C.index() - 1 + (step or 1)) % #C.THEMES + 1
    pcall(function() bg.storeSet("cursor", tostring(n)) end)
    pcall(C.apply)
    return C.THEMES[n].name
end

if MO and C.hw and MO[HW_KEY] == C.hw then
    local wrap = function(on, ...)
        if image() then on = false end
        local r = C.hw(on, ...)
        C.follow()
        return r
    end
    if pcall(function() MO[HW_KEY] = wrap end) then C.hwWrap = wrap end
end

local R = rawget(_G, "LUI") and LUI.UIRoot
if R and type(R.ProcessMouseMove) == "function" and not R._vegaCursor then
    R._vegaCursor = true
    local move = R.ProcessMouseMove
    R.ProcessMouseMove = function(root, x, y, ...)
        C.x, C.y = x, y
        C.follow()
        return move(root, x, y, ...)
    end
end
pcall(C.apply)
