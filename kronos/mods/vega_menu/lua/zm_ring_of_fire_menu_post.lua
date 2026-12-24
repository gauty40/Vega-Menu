local RF_STANDIN="super_boba"
local RF_NAME="Ring of Fire"
local RF_DESC="creates a ring of fire around the player that lasts 15 seconds, all players inside the circle deal extra damage and zombies who enter are set ablaze"
local RF_ICON_FROM="super_dark_flare"
local RF_CUSTOM_ICON="ui_icon_field_upgrade_ring_of_fire"
local RF_MODEL=""
local STAND=RF_STANDIN
local NAME_KEY="zm_rof_fu_name"
local DESC_KEY="zm_rof_fu_desc"
local C=rawget(_G,"CLUA")
local H=rawget(_G,"xhash") or rawget(_G,"PushXHash") or (type(C)=="table" and C.PushXHash)
if type(H)~="function" then H=function(s) return s end end
local hcache={}
local function hx(name)
 local v=hcache[name]
 if v==nil then
  local ok,r=pcall(H,name)
  v=(ok and r~=nil) and r or false
  hcache[name]=v
 end
 return v or nil
end
local old=rawget(_G,"ZMRingOfFireMenu")
if old then old.enabled=false end
local function vegaRofOn()
 local VT=rawget(_G,"VegaThunderwall")
 if not VT or type(VT.entry)~="function" then return true end
 local ok,v=pcall(VT.entry,"vegarof")
 return not (ok and v=="0")
end
local S=setmetatable({},{__index=function(_,k) if k=="enabled" then return vegaRofOn() end end})
rawset(_G,"ZMRingOfFireMenu",S)
local function get(tbl,name)
 if tbl==nil then return nil end
 local ok,v=pcall(function() return tbl[name] end)
 if ok and v~=nil then return v end
 local h=hx(name)
 if h~=nil then
  ok,v=pcall(function() return tbl[h] end)
  if ok then return v end
 end
end
local wrapped=rawget(_G,"ZMRingOfFireMenuWrapped") or setmetatable({},{__mode="k"})
rawset(_G,"ZMRingOfFireMenuWrapped",wrapped)
local function hook(tbl,name,make)
 if type(tbl)~="table" then return end
 for _,key in ipairs({name,hx(name)}) do
  if key~=nil then
   local ok,f=pcall(function() return tbl[key] end)
   if ok and type(f)=="function" then
    local d=wrapped[tbl]
    if not d then d={}; wrapped[tbl]=d end
    if not d[key] then
     d[key]=true
     local w=make(f)
     pcall(function() tbl[key]=w end)
    end
   end
  end
 end
end
local function live() local Z=rawget(_G,"ZMRingOfFireMenu"); return Z and Z.enabled end
local function isStand(v)
 if v==STAND then return true end
 if v==nil then return false end
 local h=hx(STAND)
 return h~=nil and v==h
end
local origGetBundleByRef
local function iconSource()
 if RF_ICON_FROM=="" or type(origGetBundleByRef)~="function" then return nil end
 local ok,b=pcall(origGetBundleByRef,RF_ICON_FROM)
 if ok and b then return b end
end
local PICTURE_KEYS={"image","imagelarge","hudicon","emptyhudicon","progressionimage","imagecodcaster"}
local isPicture={}
for _,k in ipairs(PICTURE_KEYS) do isPicture[k]=true; local h=hx(k); if h~=nil then isPicture[h]=true end end
local OVERRIDES={
 ref=STAND,
 name=NAME_KEY, desc=DESC_KEY, description=DESC_KEY,
 frontendmodel=RF_MODEL, frontendmodelxcomposite="",
 showninmenu=true, iszombiefieldupgrade=true, hideinbr=false,
}
local overrideByKey
local function overrideFor(k)
 if not overrideByKey then
  overrideByKey={}
  for name,v in pairs(OVERRIDES) do
   overrideByKey[name]={v}
   local h=hx(name)
   if h~=nil then overrideByKey[h]={v} end
  end
 end
 local o=overrideByKey[k]
 if o==nil and k~=nil then o=overrideByKey[tostring(k)] end
 return o
end
local function baseBundle()
 if S.base then return S.base end
 if type(origGetBundleByRef)=="function" then
  for _,r in ipairs({STAND,"super_aether_shroud","super_healing_aura"}) do
   local ok,b=pcall(origGetBundleByRef,r)
   if ok and b then S.base=b; return b end
  end
 end
end
local function rfBundle()
 if S.proxy then return S.proxy end
 local base=baseBundle()
 S.proxy=setmetatable({},{__index=function(_,k)
  local o=overrideFor(k)
  if o then return o[1] end
  if isPicture[k] then
   if RF_CUSTOM_ICON and RF_CUSTOM_ICON~="" then return RF_CUSTOM_ICON end
   local src=iconSource()
   if src then
    local ok,v=pcall(function() return src[k] end)
    if ok and v~=nil then return v end
   end
  end
  if base then
   local ok,v=pcall(function() return base[k] end)
   if ok then return v end
  end
 end})
 return S.proxy
end
local function getBundleByRefWrap(orig)
 origGetBundleByRef=orig
 return function(ref,...)
  if live() and isStand(ref) then return rfBundle() end
  return orig(ref,...)
 end
end
local function indexForRefWrap(orig)
 return orig
end
local origIndexForRef
local function standIndex()
 if S.standIdx~=nil then return S.standIdx or nil end
 local SU=rawget(_G,"SUPER")
 local f=get(SU,"getindexforref")
 if type(f)=="function" then
  local ok,i=pcall(f,STAND)
  if ok and i then S.standIdx=i; return i end
 end
 S.standIdx=false
end
local function bundleByIndexWrap(orig)
 return function(i,...)
  if live() and i~=nil then
   local si=standIndex()
   if si~=nil and i==si then return rfBundle() end
  end
  return orig(i,...)
 end
end
local function addRow(list)
 if type(list)~="table" or #list==0 then return end
 local zm=false
 for _,e in ipairs(list) do
  if type(e)=="table" then
   if isStand(e.ref) then return end
   if e.ref=="super_aether_shroud" or e.ref=="super_healing_aura" then zm=true end
  end
 end
 if not zm then return end
 local last=list[#list]
 local e={}
 for k,v in pairs(last) do e[k]=v end
 e.ref=STAND
 e.superBundle=rfBundle()
 local LO=rawget(_G,"LOOT")
 local gid=get(LO,"getitemid")
 if type(gid)=="function" then
  local ok,id=pcall(gid,STAND)
  if ok and id then e.lootID=id end
 end
 e.priority=9998
 e.isUnlocked=true
 e.unlockRank=0
 e.isRestrictedFieldUpgradeEquipped=false
 list[#list+1]=e
end
local function allFieldUpgradesWrap(orig)
 return function(...)
  local list=orig(...)
  if live() then pcall(addRow,list) end
  return list
 end
end
local function isRF(v)
 if isStand(v) then return true end
 if S.lootID==nil then
  local gid=get(rawget(_G,"LOOT"),"getitemid")
  local ok,id=false,nil
  if type(gid)=="function" then ok,id=pcall(gid,STAND) end
  S.lootID=(ok and id) or false
 end
 return S.lootID and (v==S.lootID or v==tostring(S.lootID))
end
local function trueForRF(orig)
 return function(...)
  if live() then
   for i=1,select("#",...) do if isRF((select(i,...))) then return true end end
  end
  return orig(...)
 end
end
local function falseForRF(orig)
 return function(...)
  if live() then
   for i=1,select("#",...) do if isRF((select(i,...))) then return false end end
  end
  return orig(...)
 end
end
local function localizeWrap(orig)
 return function(s,...)
  if live() and type(s)=="string" then
   local l=s:lower()
   if l==NAME_KEY then return RF_NAME end
   if l==DESC_KEY then return RF_DESC end
  end
  return orig(s,...)
 end
end
local function fixText(t)
 if type(t)~="string" then return t end
 local l=t:lower()
 if l==NAME_KEY then return RF_NAME end
 if l==DESC_KEY then return RF_DESC end
 return t
end
local function setTextWrap(orig)
 return function(self,text,...)
  if live() then text=fixText(text) end
  return orig(self,text,...)
 end
end
local function install()
 local SU=rawget(_G,"SUPER")
 local L=rawget(_G,"LUI")
 if type(L)=="table" then
  for _,c in ipairs({"UIText","UIElement","UIStyledText"}) do
   local cls=get(L,c)
   if type(cls)=="table" then
    hook(cls,"setText",setTextWrap)
    hook(cls,"SetText",setTextWrap)
   end
  end
 end
 if type(SU)=="table" then
  hook(SU,"GetBundleByRef",getBundleByRefWrap)
  hook(SU,"getindexforref",indexForRefWrap)
  hook(SU,"getbundlebyindex",bundleByIndexWrap)
  hook(SU,"getallfieldupgrades",allFieldUpgradesWrap)
 end
 local LO=rawget(_G,"LOOT")
 if type(LO)=="table" then
  hook(LO,"getscriptbundleforref",function(orig)
   return function(t,ref,...)
    if live() and isStand(ref) then return rfBundle() end
    return orig(t,ref,...)
   end
  end)
  hook(LO,"isunlockedwithid",trueForRF)
  hook(LO,"IsUnlocked",trueForRF)
  hook(LO,"isitembanned",falseForRF)
  hook(LO,"isitembannedbyref",falseForRF)
 end
 local PR=rawget(_G,"PROGRESSION")
 if type(PR)=="table" then
  hook(PR,"IsUnlocked",trueForRF)
  hook(PR,"isunlockedwithid",trueForRF)
 end
 local R=rawget(_G,"Restrictions")
 if type(R)=="table" then hook(R,"IsSuperRestricted",falseForRF) end
 local E=rawget(_G,"Engine")
 if type(E)=="table" then
  hook(E,"Localize",localizeWrap)
  hook(E,"LocalizeToUpperString",localizeWrap)
  hook(E,"LocalizeToUpper",localizeWrap)
  hook(E,"LocalizeString",localizeWrap)
 end
end
local function root()
 local L=rawget(_G,"LUI")
 local ok,r=pcall(function() return L.GetRoot() end)
 if ok and r then return r end
 return get(L,"primaryRoot")
end
local function tick()
 if rawget(S,"enabled")==false then return end
 if live() then
  pcall(install)
 end
 local r=root()
 if r then pcall(function() r:Wait(2000).onComplete=tick end) end
end
tick()
local MB=rawget(_G,"MenuBuilder")
if type(MB)=="table" and not rawget(_G,"ZMRingOfFireMenuMB") then
 local orig=MB.BuildRegisteredType
 if type(orig)=="function" then
  rawset(_G,"ZMRingOfFireMenuMB",true)
  MB.BuildRegisteredType=function(name,opts)
   local Z=rawget(_G,"ZMRingOfFireMenu")
   if Z and Z.enabled and not Z.installedOnBuild then
    Z.installedOnBuild=true
    pcall(install)
   end
   return orig(name,opts)
  end
 end
end
