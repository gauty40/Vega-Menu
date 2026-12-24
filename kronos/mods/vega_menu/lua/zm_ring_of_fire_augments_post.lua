local old = rawget(_G, "ZMRingOfFireAugments")
if old and old.version == 13 then return end
if old then old.enabled = false end
local rofCheckAt, rofOn = nil, true
local function vegaRofOn()
 local VT=rawget(_G,"VegaThunderwall")
 if not VT or type(VT.entry)~="function" then return true end
 local okT,now=pcall(function() return Engine.GetMilliseconds() end)
 now=okT and tonumber(now) or nil
 if now and rofCheckAt and now>=rofCheckAt and now-rofCheckAt<500 then return rofOn end
 local ok,v=pcall(VT.entry,"vegarof")
 rofCheckAt,rofOn=now,not (ok and v=="0")
 return rofOn
end
local S = setmetatable({version=13, hooks={}, options={}, selection={major=0,minor=0,bonus=0}, attempts=0, wait=0},{__index=function(_,k) if k=="enabled" then return vegaRofOn() end end})
rawset(_G, "ZMRingOfFireAugments", S)
local REF, PICK, BASE, LOOT_BASE = "super_boba", "bo7_rof_pick", 21000, 2147483200
local H = rawget(_G,"xhash") or rawget(_G,"PushXHash")
local function hx(k) if type(H)=="function" then local ok,v=pcall(H,k); if ok then return v end end end
local function get(t,k)
    if t==nil then return nil end
    local ok,v=pcall(function() return t[k] end)
    if ok and v~=nil then return v end
    if type(k)=="string" then local h=hx(k); if h then local okh,vh=pcall(function() return t[h] end); if okh then return vh end end end
end
local function put(t,k,v) t[k]=v; local h=hx(k); if h then t[h]=v end end
local function isRing(ref)
    if ref==REF then return true end
    local hash=hx(REF)
    return ref~=nil and hash~=nil and (ref==hash or tostring(ref)==tostring(hash))
end
local function dvarHash(name)
    local f=rawget(_G,"xhashdvar") or rawget(_G,"PushXHashDvar") or get(rawget(_G,"CLUA"),"PushXHashDvar")
    if type(f)=="function" then local ok,v=pcall(f,name); if ok then return v end end
end
local function read(name)
    local f=get(rawget(_G,"Dvar"),"GetDvarString"); local h=dvarHash(name)
    if type(f)=="function" and h~=nil then local ok,v=pcall(f,h); if ok and v~=nil then return tostring(v) end end
    return nil
end
local function normalise(major,minor,bonus)
    major=math.floor(math.max(0,math.min(2,tonumber(major) or 0)))
    minor=math.floor(math.max(0,math.min(4,tonumber(minor) or 0)))
    bonus=math.floor(math.max(0,math.min(4,tonumber(bonus) or 0)))
    if minor==bonus then bonus=0 end
    return major,minor,bonus
end
local function loadSelection()
    if S.loaded then return end
    local saved=read(PICK)
    local n=tonumber(saved)
    if n and n>=0 and n<=999 then
        n=math.floor(n)
        local major,minor,bonus=normalise(math.floor(n/10)%10,n%10,math.floor(n/100))
        S.selection={major=major,minor=minor,bonus=bonus}; S.loaded=true
    end
end
local function persist(pick)
    local exec=get(rawget(_G,"Engine"),"ExecNow")
    if type(exec)~="function" then return false end
    local h=dvarHash(PICK); local tokens={}; local seen={}
    local function add(t) if t and t~="" and not seen[t] then seen[t]=true; tokens[#tokens+1]=t end end
    if h~=nil then
        local text=tostring(h); add(text:match("#x%x+"))
        if type(h)=="string" then
            if h:sub(1,2)=="#x" then add(h) else add("#x3"..h); add("#x"..h); add(h) end
        else
            local ok,hex=pcall(string.format,"%x",h)
            if not ok and math.tointeger then
                local converted,i=pcall(math.tointeger,h)
                if converted and i then ok,hex=pcall(string.format,"%x",i) end
            end
            if ok then add("#x3"..hex); add("#x"..hex) end
            add(text)
        end
    end
    add(PICK)
    for _,command in ipairs({"seta ","set "}) do
        for _,token in ipairs(tokens) do
            pcall(exec,command..token.." "..tostring(pick).."\n",0)
            if read(PICK)==tostring(pick) then
                return true
            end
        end
    end
    return false
end
local definitions={
    major={
        {name="Killing Flame",description="Normal zombies have a 5% instant-kill chance per 10 seconds continuously inside. Specials and elites inside take 2x extra player damage."},
        {name="Sword of Inviktor",description="Damage inside the ring climbs from 2x to 2.5x over 10 seconds while a player stays in it."},
    },
    minor={
        {name="Encompassing Flame",description="Increases this ring's radius by 15%."},
        {name="Fast Flame",description="While inside, fire at half the Nexus rapid-fire rate, with faster reloads."},
        {name="Extra Hot",description="Carry up to two Ring of Fire charges. Both charges must be earned normally."},
        {name="Bursting Flame",description="On activation, knock back normal zombies inside the ring's radius."},
    },
}
S.definitions=definitions
local compatibility={
    createfullaugmentcache="augmentFullCache", initfullaugmentlist="vitalityFullAugmentRows", inittypeaugmentlist="vitalityTypedAugmentRows",
    refreshaugmentlistdata="customAugmentListRefresh", getequippedaugmentbyref="vitalityAugmentRead",
    modifyselectedaugment="vitalityAugmentWrite", isunlockedwithid="vitalityAugmentUnlock",
}
local function hook(object,name,tag,handler)
    if type(object)~="table" then return end
    local cp=rawget(_G,"BO7CustomPerks")
    local compat=cp and cp.hooks and cp.hooks[compatibility[name]]
    local st=S.hooks[tag]
    if compat and type(compat.original)=="function" then
        if not st then
            st={original=compat.original}; st.wrapper=function(...) return handler(st.original,...) end; S.hooks[tag]=st
        end
        if compat.original~=st.wrapper then
            if st.bridge~=compat then
                st.original=compat.original; compat.original=st.wrapper; st.bridge=compat
            end
        end
        return
    end
    local keys={}
    for _,key in ipairs({name,hx(name)}) do if key~=nil and type(object[key])=="function" then keys[#keys+1]=key end end
    if #keys==0 then return end
    if not st then st={original=object[keys[1]]}; st.wrapper=function(...) return handler(st.original,...) end; S.hooks[tag]=st end
    st.placed=st.placed or setmetatable({},{__mode="k"})
    local placed=st.placed[object]
    if not placed then placed={}; st.placed[object]=placed end
    for _,key in ipairs(keys) do
        if not placed[key] or object[key]==st.original then object[key]=st.wrapper; placed[key]=true end
    end
end
local function makeRows()
    local aug=rawget(_G,"ZMAUGMENT"); local full=get(aug,"augmentlist_full")
    if type(full)~="table" then return nil end
    local majorType=get(get(aug,"type"),"major"); local minorType=get(get(aug,"type"),"minor")
    local equipment=get(get(aug,"equipment_type"),"field_upgrade")
    if majorType==nil or minorType==nil or equipment==nil then return nil end
    local templates={major=nil,minor=nil}
    local function scan(list)
        if type(list)~="table" then return end
        for _,row in ipairs(list) do
            local typ=get(row,"type")
            if typ==majorType and not templates.major then templates.major=row end
            if typ==minorType and not templates.minor then templates.minor=row end
        end
    end
    scan(get(full,"super_tesla_storm")); scan(get(full,"super_aether_shroud"))
    if not templates.major or not templates.minor then for _,list in pairs(full) do scan(list) end end
    local empty=get(aug,"emptyaugmentsetting")
    templates.major=templates.major or {icon=get(empty,"majoricon") or ""}
    templates.minor=templates.minor or {icon=get(empty,"minoricon") or ""}
    local rows={major={},minor={}}; local combined={}
    for _,slot in ipairs({"major","minor"}) do
        for i,definition in ipairs(definitions[slot]) do
            local row={}; for k,v in pairs(templates[slot]) do row[k]=v end
            local id=LOOT_BASE+(slot=="major" and i or i+5)
            put(row,"displayname",definition.name); put(row,"description",definition.description)
            put(row,"type",slot=="major" and majorType or minorType); put(row,"equipmenttype",equipment)
            put(row,"lootid",id); put(row,"IsUnlocked",true); put(row,"isUnlocked",true)
            put(row,"hideinequipui",false); put(row,"isResearchComplete",false); put(row,"amountNeededToUnlock",0)
            rows[slot][i]=row; combined[#combined+1]=row; S.options[id]={slot=slot,index=i}
        end
    end
    put(combined,"isSorted",true); put(combined,"isUnlocked",true); put(combined,"isResearchComplete",true)
    put(combined,"amountNeededToUnlock",0); put(combined,"totalProgress",0)
    put(full,REF,combined)
    local majors=get(aug,"augmentlist_major"); local minors=get(aug,"augmentlist_minor")
    if type(majors)=="table" then put(majors,REF,rows.major) end
    if type(minors)=="table" then put(minors,REF,rows.minor) end
    S.rows=rows
    return rows
end
local function install()
    local aug=rawget(_G,"ZMAUGMENT")
    local equipment=get(get(aug,"equipment_type"),"field_upgrade")
    if equipment==nil then return end
    hook(aug,"sortequipmentlist","equipmentRows",function(original,controller,list,typ,...)
        if typ~=equipment or type(list)~="table" then return original(controller,list,typ,...) end
        local safe={}
        local donor
        for _,entry in ipairs(list) do
            if not isRing(get(entry,"ref")) and get(entry,"superBundle") then donor=get(entry,"superBundle"); break end
        end
        for _,entry in ipairs(list) do
            if isRing(get(entry,"ref")) then
                local copy={}; for k,v in pairs(entry) do copy[k]=v end
                local source=get(entry,"superBundle")
                local bundle=setmetatable({},{__index=function(_,k)
                    local value=get(source,k)
                    if value~=nil then return value end
                    return get(donor,k)
                end})
                put(bundle,"ref",REF)
                local id=get(source,"lootid") or get(entry,"lootID") or get(donor,"lootid") or 0
                put(bundle,"lootid",id)
                copy.superBundle=bundle; safe[#safe+1]=copy
            else safe[#safe+1]=entry end
        end
        return original(controller,safe,typ,...)
    end)
    local super=rawget(_G,"SUPER")
    for _,name in ipairs({"getzmaugmentmodel","getzmresearchmodel"}) do
        hook(super,name,name,function(original,ref,...)
            if isRing(ref) then return original("super_tesla_storm",...) end
            return original(ref,...)
        end)
    end
    hook(aug,"refreshequipmentlistdata","equipmentRefresh",function(original,...)
        local ok,result=pcall(original,...)
        if not ok then return end
        return result
    end)
    hook(aug,"createfullaugmentcache","cache",function(original,controller,list,typ,...)
        if typ==equipment and type(list)=="table" then
            local filtered={}; for _,entry in ipairs(list) do if not isRing(get(entry,"ref")) then filtered[#filtered+1]=entry end end
            return original(controller,filtered,typ,...)
        end
        return original(controller,list,typ,...)
    end)
    hook(aug,"initfullaugmentlist","full",function(original,...)
        local result=original(...); makeRows(); return result
    end)
    hook(aug,"inittypeaugmentlist","typed",function(original,controller,typ,...)
        if typ==equipment then
            local listFn=get(rawget(_G,"SUPER"),"getallfieldupgrades")
            local cacheFn=get(aug,"createfullaugmentcache")
            local full=get(aug,"augmentlist_full")
            if type(listFn)=="function" and type(cacheFn)=="function" and type(full)=="table" then
                local missing={}
                for _,entry in ipairs(listFn(controller,nil,true) or {}) do
                    local ref=get(entry,"ref")
                    local rows=get(full,ref)
                    if not isRing(ref) and (type(rows)~="table" or #rows==0) then missing[#missing+1]=entry end
                end
                if #missing>0 then
                    cacheFn(controller,missing,equipment)
                end
            end
        end
        local result=original(controller,typ,...); if typ==equipment then makeRows() end; return result
    end)
    hook(aug,"refreshaugmentlistdata","refresh",function(original,controller,ref,...)
        if not isRing(ref) then return original(controller,ref,...) end
        local rows=makeRows()
        if not rows then return end
        local ok,result=pcall(original,controller,ref,...)
        local select=get(get(get(rawget(_G,"_DataSources"),"zm"),"frontend"),"augment_select")
        local function set(field,value) local f=get(field,"SetValue"); if type(f)=="function" then pcall(f,field,controller,value) end end
        for _,slot in ipairs({"major","minor"}) do
            local list=get(select,slot.."_augment_list")
            if list then
                for i,row in ipairs(rows[slot]) do
                    local item=get(list[i],"item")
                    if item then
                        set(get(item,"name"),get(row,"displayname")); set(get(item,"description"),get(row,"description"))
                        set(get(item,"icon"),get(row,"icon")); set(get(item,"type"),get(row,"type"))
                        set(get(item,"is_unlocked"),true); set(get(item,"loot_id"),get(row,"lootid"))
                    end
                end
                if type(list)=="table" then for i=#rows[slot]+1,math.max(#list,#rows[slot]+12) do rawset(list,i,nil) end end
                set(get(list,"count"),#rows[slot])
            end
        end
        return result
    end)
    hook(aug,"getequippedaugmentbyref","read",function(original,controller,ref,slot,typ,...)
        if isRing(ref) then
            loadSelection(); local ids=get(aug,"slot")
            if slot==get(ids,"major") then return S.selection.major end
            if slot==get(ids,"minor") then return S.selection.minor end
            if slot==get(ids,"bonus_minor") then return S.selection.bonus end
            return 0
        end
        return original(controller,ref,slot,typ,...)
    end)
    hook(aug,"modifyselectedaugment","write",function(original,controller,selected,id,ref,typ,...)
        local option=S.options[tonumber(id)]
        if not option and not isRing(ref) then
            return original(controller,selected,id,ref,typ,...)
        end
        makeRows(); loadSelection(); option=S.options[tonumber(id)]
        if not option then return end
        local major,minor,bonus=S.selection.major,S.selection.minor,S.selection.bonus
        if option.slot=="major" then major=major==option.index and 0 or option.index
        elseif minor==option.index then minor,bonus=bonus,0
        elseif bonus==option.index then bonus=0
        elseif minor==0 then minor=option.index
        else bonus=option.index end
        major,minor,bonus=normalise(major,minor,bonus)
        local pick=bonus*100+major*10+minor
        if not persist(pick) then return end
        S.selection={major=major,minor=minor,bonus=bonus}; S.loaded=true; S.sent=nil; S.attempts=0; S.wait=0
        local refresh=get(aug,"refreshequippedaugmentdata"); local ids=get(aug,"slot")
        if type(refresh)=="function" then
            pcall(refresh,controller,get(ids,"major"),major)
            pcall(refresh,controller,get(ids,"minor"),minor)
            pcall(refresh,controller,get(ids,"bonus_minor"),bonus)
        end
    end)
    hook(rawget(_G,"LOOT"),"isunlockedwithid","unlock",function(original,controller,id,...)
        if S.options[tonumber(id)] then return true end
        return original(controller,id,...)
    end)
end
local function sync()
    local engine=rawget(_G,"Engine"); local front=get(engine,"InFrontend")
    if type(front)~="function" then return end
    local okFront,inFront=pcall(front)
    if not okFront or inFront~=false then S.sent=nil; S.attempts=0; S.nextSendAt=nil; return end
    local connected=get(engine,"IsConnectedToGameServer")
    if type(connected)=="function" then local ok,v=pcall(connected); if not ok or not v then return end end
    if read("bo7_rof_server_ready")~="1" then
        return
    end
    local client=get(rawget(_G,"Game"),"getplayerclientnum")
    if type(client)~="function" then return end
    local clientOk,slot=pcall(client,0)
    slot=clientOk and tonumber(slot) or nil
    if not slot or slot<0 or slot>3 or slot~=math.floor(slot) then return end
    local clock=get(engine,"GetMilliseconds")
    if type(clock)~="function" then return end
    local clockOk,now=pcall(clock)
    if not clockOk or type(now)~="number" then return end
    local node=get(get(get(get(get(rawget(_G,"_DataSources"),"zm"),"in_game"),"player"),"perks"),"active_perks")
    local count=get(node,"count"); local countGetter=get(count,"GetValue")
    if type(countGetter)~="function" then return end
    local okCount,n=pcall(countGetter,count,0); if not okCount or tonumber(n)==nil then return end
    loadSelection()
    local pick=S.selection.bonus*100+S.selection.major*10+S.selection.minor
    if S.sent~=pick then S.attempts=0; S.sent=pick; S.nextSendAt=nil end
    if S.attempts>=60 or (S.nextSendAt and now<S.nextSendAt) then return end
    if S.attempts>0 and read("bo7_rof_pick_ack")=="accepted:"..tostring(pick) then return end
    local notify=get(engine,"NotifyServer"); if type(notify)~="function" then return end
    S.attempts=S.attempts+1; S.nextSendAt=now+2000
    pcall(notify,"perk_choice_purchase",BASE+pick)
end
local function poll()
    if not S.enabled then return end
    loadSelection()
    pcall(install)
    pcall(sync)
end
local frame=rawget(_G,"Frame"); local work=get(frame,"DoWork"); local queue=get(work,"Queue")
if type(queue)=="function" then
    local ticks,nextAt=0,0
    local clock=get(rawget(_G,"Engine"),"GetMilliseconds")
    queue(work,function()
        if rawget(S,"enabled")==false then return false end
        local ok,now=false,nil
        if type(clock)=="function" then ok,now=pcall(clock) end
        if ok and tonumber(now) then
            if now>=nextAt then nextAt=now+250; poll() end
            return true
        end
        ticks=ticks+1
        if ticks>=5 then ticks=0; poll() end
        return true
    end)
end
poll()
