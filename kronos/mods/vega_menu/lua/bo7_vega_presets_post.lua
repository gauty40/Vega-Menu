local previous=rawget(_G,"VegaPresets")
if previous then previous.enabled=false end
local P={enabled=true,apiVersion=1}
rawset(_G,"VegaPresets",P)
local catalog=rawget(_G,"VegaPresetCatalog")or {}
rawset(_G,"VegaPresetCatalog",catalog)
local function state()return rawget(_G,"BO7ZMMenuBackground")end
local function get(t,k)
    if not t then return nil end
    local ok,v=pcall(function()return t[k]end)
    if ok and v~=nil then return v end
    local h=rawget(_G,"xhash")
    if type(h)=="function" then ok,v=pcall(function()return t[h(k)]end);if ok then return v end end
end
local function active()
    local engine=rawget(_G,"Engine")
    local frontendValue=get(engine,"InFrontend")
    if type(frontendValue)~="function" then return false end
    local ok,result=pcall(frontendValue)
    if not ok or result~=true then return false end
    local loading=get(get(rawget(_G,"LUI"),"LoadingScreenManager"),"IsGameLoading")
    if type(loading)=="function" then
        local okState,isLoading=pcall(loading)
        if okState and isLoading==true then return false end
    end
    return true
end
catalog["remember_us_music"]=catalog["remember_us_music"]or{label="Remember Us",background="remember_us_menu_music",order=1}
catalog["remember_us_video"]=catalog["remember_us_video"]or{label="Remember Us (Video Audio)",background="rex_boss_rush",order=2}
local function backgroundInstalled(name)
    local s=state()
    if s and type(s.backgroundInstalled)=="function"then
        local ok,result=pcall(s.backgroundInstalled,name)
        if ok then return result==true end
    end
    return (rawget(_G,"BO7MenuFlipbooks")or {})[name]~=nil
end
function P.register(id,definition)
    assert(type(id)=="string"and id~="custom","preset needs a unique id")
    assert(type(definition)=="table"and type(definition.label)=="string","preset needs a label")
    catalog[id]=definition
end
function P.available(id)
    if id=="custom"then return true end
    local definition=catalog[id]
    if not definition then return false end
    if definition.available then
        local ok,result=pcall(definition.available)
        if not ok or not result then return false end
    end
    return backgroundInstalled(definition.background)
end
function P.current()
    local s=state();local id=s and s.storeGet("vegapreset")or "remember_us_music"
    if P.available(id)then return id end
    return P.available("remember_us_music")and "remember_us_music"or "custom"
end
function P.definition()return catalog[P.current()]end
function P.label()
    local definition=P.definition();return definition and definition.label or "Custom"
end
function P.list()
    local result={}
    for id in pairs(catalog)do if P.available(id)then result[#result+1]=id end end
    table.sort(result,function(a,b)
        local x,y=catalog[a],catalog[b]
        if (x.order or 100)==(y.order or 100)then return a<b end
        return (x.order or 100)<(y.order or 100)
    end)
    result[#result+1]="custom"
    return result
end
function P.select(id)
    if not active() then return false end
    local s=state();if not s or not P.available(id)then return false end
    local old=P.definition()
    if old and old.deactivate then old.deactivate()end
    if P.current()=="custom" and id~="custom"then
        s.storeSet("vega_custom_background",s.currentBackground())
    end
    s.storeSet("vegapreset",id)
    local definition=P.definition()
    local background=definition and definition.background or s.storeGet("vega_custom_background")
    if background then
        s.storeSet("zmbg",background);s.bgSaved=background;s.setBackground(background)
    end
    if definition and definition.activate then definition.activate()end
    return true
end
function P.cycle()
    local choices=P.list();local index=#choices
    for i,id in ipairs(choices)do if id==P.current()then index=i;break end end
    return P.select(choices[index%#choices+1])
end
function P.background(fallback)
    local definition=P.definition()
    return definition and definition.background or fallback
end
function P.decorateMap(menu,controller,data)
    if not active() then return end
    local definition=P.definition()
    if definition and definition.decorateMap then definition.decorateMap(menu,controller,data)end
end
