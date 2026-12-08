do
local G=_G
local old=rawget(G,"ONE_WINDOW_MENU")
if type(old)=="table" and old.installed then return end
local C=rawget(G,"CLUA")
local hash=type(C)=="table" and C.PushXHash or rawget(G,"xhash")
if type(hash)~="function" then return end
local A={installed=false,publishing=false}
rawset(G,"ONE_WINDOW_MENU",A)

local SPECS={
    {row=1000000321,source=1000000006,menu=1000000008,label="solo"},
    {row=1000000322,source=1000000007,menu=1000000009,label="squad"},
}
local SPEC_OF={};for _,s in ipairs(SPECS) do SPEC_OF[s.row]=s end
A.cards={}
local OWNER="one_window_mod"
local TITLE="One Window Challenge"
local DESC="Survive the One Window Challenge in Rex Infernus."
local MAP="zm_sat_scarab"
local POI_KEY,POI="0xdddf7dca1a52e591","one_window_challenge"

local CARD_REF="one_window_mod_card"
local BASE="frontEnd.playlists.category"
local FIELDS={"name","desc","mapName","subCategoryName","image","index","minPlayerSize","maxPlayerSize","minPartySize","maxPartySize","timeLimit","scoreLimit","numRounds","isNew","isFeatured","gamemodekey","xpScale","weaponXpScale","battlePassXpScale","isLimitedTime","ID","playMenuRef","tags","missionName","startTime","endTime","isTimerHidden","isOneParty","isRestrictF2P","isCasualQuickplay","isZMSurvivalPlaylist","ZMCursedTierMin","ZMCursedTierMax","isOpen","isPersistentLobby","isExternal","attestationPolicy"}
local function slot(t,s)
    if type(t)~="table" then return end
    local v=rawget(t,s);if v~=nil then return v,s end
    local k=hash(s);v=rawget(t,k);if v~=nil then return v,k end
end
local function member(t,s)
    local v=slot(t,s);if v~=nil then return v end
    if type(t)~="table" and type(t)~="userdata" then return end
    local ok;ok,v=pcall(function() return t[s] end);if ok and v~=nil then return v end
    ok,v=pcall(function() return t[hash(s)] end);if ok then return v end
end
local function copy(t) local r={};for k,v in pairs(t) do r[k]=v end;return r end

local function pack(...) return {n=select("#",...),...} end
local function put(t,s,v) local _,k=slot(t,s);rawset(t,k or hash(s),v) end
local function pair(c,p) return tostring(c)..":"..tostring(p) end
local function hook(t,s,make)
    local f,k=slot(t,s);if type(f)~="function" then error("missing hook "..s) end
    local r=make(f);rawset(t,k,r);if rawget(t,k)~=r then error("hook rejected "..s) end
end
local function mine(e) return type(e)=="table" and e.category_ref==OWNER end
local function install()
    if A.installed then return true end
    local state=rawget(G,"LUMEN_ZM_LOCAL_START")
    local cat=type(state)=="table" and rawget(state,"catalogue")
    if type(cat)~="table" or type(cat.by_id)~="table" or type(cat.by_pair)~="table" or type(cat.publish)~="function" then return false end
    local engine,lobby,playlist=rawget(G,"Engine"),rawget(G,"Lobby"),rawget(G,"Playlist")
    local frontend=slot(engine,"InFrontend")
    local ctor=member(member(rawget(G,"LUI"),"DataSourceInGlobalModel"),"new")
    if type(frontend)~="function" or type(ctor)~="function" or type(slot(playlist,"DoPlaylistId"))~="function" then return false end
    local function read(p) local d=ctor(p);local f=member(d,"GetValue");if type(f)~="function" then error("model reader unavailable") end;return f(d,0) end
    local function write(p,v) if v~=nil then local d=ctor(p);local f=member(d,"SetValue");if type(f)~="function" then error("model writer unavailable") end;f(d,0,v) end end
    local function publish(base)
        if base~=BASE or A.publishing or frontend()~=true then return end
        A.publishing=true
        pcall(function()
          local by_id,by_pair=cat.by_id,cat.by_pair
          for _,spec in ipairs(SPECS) do
            local ROW,card=spec.row,CARD_REF.."_"..spec.label
            local source,start,current=by_id[spec.menu],by_id[spec.source],by_id[ROW]
            if type(source)~="table" or mine(source) or type(source.row)~="table" or type(source.metadata)~="table" or type(start)~="table" or type(start.row)~="table" then
            elseif current~=nil and not mine(current) then 
            else
            local prefix=source.prefix;local n=read(prefix..".count")
            if type(n)~="number" or n<0 or n>512 or n%1~=0 then error("invalid launcher row count") end
            local at
            for p=0,n-1 do if read(prefix..".ID."..p)==ROW then at=p end end
            if start.row.playMenuRef==nil or start.row.playMenuRef==card then error("source card unavailable") end
            A.cards[card]=start.row.playMenuRef
            local fresh=at~=nil and current~=nil and current.prefix==prefix and current.playlist_index==at and read(prefix..".name."..at)==TITLE and read(prefix..".playMenuRef."..at)==card
            if not fresh then
                local pos=at or n;local row={}
                for _,field in ipairs(FIELDS) do row[field]=source.row[field] end
                row.ID=ROW;row.index=pos;row.name=TITLE;row.desc=DESC;row.mapName=start.row.mapName or MAP;row.image=start.row.image or source.row.image;row.playMenuRef=card
                local md=copy(source.metadata);put(md,"ID",ROW);put(md,"name",TITLE);put(md,"desc",DESC)
                for _,field in ipairs(FIELDS) do if field~="ID" then write(prefix.."."..field.."."..pos,row[field]) end end
                write(prefix..".lumenLocalOwner."..pos,OWNER);write(prefix..".ID."..pos,ROW);if pos>=n then write(prefix..".count",pos+1) end
                if mine(current) then local k=pair(current.category,current.playlist_index);if by_pair[k]==current then by_pair[k]=nil end end
                local e={id=ROW,source_id=spec.source,template_id=source.template_id,category=source.category,playlist_index=pos,template_index=source.template_index,source_category=source.source_category,prefix=prefix,row=row,metadata=md,maps=start.maps or source.maps,category_ref=OWNER}
                by_id[ROW]=e;by_pair[pair(source.category,pos)]=e
                if type(cat.unavailable_pairs)=="table" then cat.unavailable_pairs[pair(source.category,pos)]=nil end
            end
            end
          end
        end)
        A.publishing=false
    end
    A.publish=publish
    local function record(r)
        if type(r)~="table" or r.map~=MAP or r.asset~="sat_zm_rb" or type(r.configuration)~="table" then error("unexpected Rex record") end
        local q=copy(r);local conf={};for i,e in ipairs(r.configuration) do if type(e)=="table" and e.key==POI_KEY then error("POI already present") end;conf[i]=e end
        conf[#conf+1]={key=POI_KEY,console_key="#x3dddf7dca1a52e591",value=POI,kind="string",consumer_default="null",required=true};q.configuration=conf;q.poi=POI;return q
    end
    local function steps(req)
        if type(req.steps)~="table" then error("launcher steps unavailable") end
        local out=copy(req.steps);local found=0
        for i,s in ipairs(req.steps) do if type(s)=="table" and s.command=="ui_mapname "..MAP then local x=copy(s);x.command=nil;x.kind="party_map";out[i]=x;found=found+1 elseif type(s)=="table" and s.kind=="party_map" then found=found+1 end end
        if found~=1 then error("expected one map step") end;return out
    end

    local function path(t,...) for i=1,select("#",...) do t=member(t,select(i,...));if t==nil then return end end;return t end
    local party_id=member(member(lobby,"PartyUIData"),"PLAYLIST_ID")
    local function select_playlist(controller,id)
        local ds=path(rawget(G,"_DataSources"),"0xf71428806887f67d","0x1ccae3b6ef72f533","0xe14ec899fcdc838f")
        local set=member(ds,"SetValue")
        if type(set)~="function" then error("playlist selection source unavailable") end
        local party_set=slot(lobby,"0xbe6e03a0292da533")
        if type(party_set)~="function" or party_id==nil then error("party playlist setter unavailable") end
        party_set(party_id,id)
        set(ds,controller,id)
    end

    hook(playlist,"DoPlaylistId",function(original) return function(id,...)
        local spec=SPEC_OF[id]
        if not spec or not mine(cat.by_id[id]) then return original(id,...) end
        local SOURCE=spec.source
        local controller=state.scope or state.controller or 0
        local sok,swhy=pcall(select_playlist,controller,SOURCE)
        if not sok then return end
        local before=state.request;local result=pack(original(SOURCE,...))
        local request=state.request
        if type(request)=="table" and request~=before and request.id==SOURCE then
            local ok,r=pcall(record,request.record);local sk,s=pcall(steps,request)
            if ok and sk then request.record=r;request.steps=s;request.one_window=true end
        else
            pcall(select_playlist,controller,id)
        end
        return unpack(result,1,result.n)
    end end)

    local function current(controller)
        local ds=path(rawget(G,"_DataSources"),"0xf71428806887f67d","0x1ccae3b6ef72f533","0xe14ec899fcdc838f")
        local get=member(ds,"GetValue");if type(get)=="function" then return get(ds,controller) end
    end
    for _,input in ipairs({{rawget(G,"ZM"),"0x4e33201f7d71283a"},{lobby,"0x315b13c5fed7234e"}}) do
        if type((slot(input[1],input[2])))=="function" then pcall(hook,input[1],input[2],function(original) return function(controller,...)
            local okc,id=pcall(current,controller);local spec=okc and SPEC_OF[id]
            if not spec or not mine(cat.by_id[spec.row]) then return original(controller,...) end
            local before=state.request
            if not pcall(select_playlist,controller,spec.source) then return original(controller,...) end
            local result=pack(pcall(original,controller,...))
            local request=state.request
            if request~=before and type(request)=="table" then
                if request.id==spec.source and not request.one_window then
                    local ok,r=pcall(record,request.record);local sk,s=pcall(steps,request)
                    if ok and sk then request.record=r;request.steps=s;request.one_window=true end
                end
            else pcall(select_playlist,controller,spec.row) end
            if not result[1] then error(result[2],0) end
            return unpack(result,2,result.n)
        end end) end
    end

    local function rb_mode(value)
        if type(value)~="table" then return value end
        local push=type(C)=="table" and C.PushXHashAsset
        if type(push)~="function" then return value end
        local asset=push("sat_zm_rb");if asset==nil then return value end
        local result=copy(value)
        for i,row in ipairs(value) do if type(row)=="table" then result[i]=copy(row);put(result[i],"gametypeAssetName",asset) end end
        return result
    end
    local function shielded_pair(original) return function(category,index,...)
        local key=pair(category,index);local entry=cat.by_pair[key]
        if not mine(entry) then return original(category,index,...) end
        local proxy=copy(entry);proxy.id=entry.source_id;cat.by_pair[key]=proxy
        local result=pack(pcall(original,category,index,...))
        if cat.by_pair[key]==proxy then cat.by_pair[key]=entry end
        if not result[1] then error(result[2],0) end
        result[2]=rb_mode(result[2]);return unpack(result,2,result.n)
    end end
    local function shielded_id(original,project) return function(id,...)
        local entry=cat.by_id[id]
        if not mine(entry) then return original(id,...) end
        local proxy=copy(entry);proxy.id=entry.source_id;cat.by_id[id]=proxy
        local result=pack(pcall(original,id,...))
        if cat.by_id[id]==proxy then cat.by_id[id]=entry end
        if not result[1] then error(result[2],0) end
        if project then result[2]=rb_mode(result[2]) end
        return unpack(result,2,result.n)
    end end
    if type((slot(playlist,"0x2d93afc74cfe7ce0")))=="function" then hook(playlist,"0x2d93afc74cfe7ce0",shielded_pair) end
    if type((slot(playlist,"0x3ea93feae1aa4d9e")))=="function" then hook(playlist,"0x3ea93feae1aa4d9e",function(o) return shielded_id(o,false) end) end
    if type((slot(playlist,"0xda449b9851cf679e")))=="function" then hook(playlist,"0xda449b9851cf679e",function(o) return shielded_id(o,true) end) end

    local play_menu=rawget(G,"PLAY_MENU")
    if type((slot(play_menu,"0x15b97d8cf426b333")))=="function" then
        hook(play_menu,"0x15b97d8cf426b333",function(original) return function(ref,...)
            local source_ref=A.cards[ref]
            if source_ref==nil then return original(ref,...) end
            local card=original(source_ref,...)
            if type(card)~="table" and type(card)~="userdata" then return card end
            return setmetatable({one_window_card=true},{__index=function(_,key) return card[key] end})
        end end)
    end
    if type((slot(play_menu,"0x9ae1e225e2dd2df4")))=="function" then
        hook(play_menu,"0x9ae1e225e2dd2df4",function(original) return function(card,...)
            if type(card)=="table" and rawget(card,"one_window_card")==true then return TITLE end
            return original(card,...)
        end end)
    end
    if type((slot(play_menu,"0x2792b7f52ad7cc62")))=="function" then
        hook(play_menu,"0x2792b7f52ad7cc62",function(original) return function(card,...)
            if type(card)=="table" and rawget(card,"one_window_card")==true then return DESC end
            return original(card,...)
        end end)
    end

    local function after(t,s,usebase)
        if type((slot(t,s)))~="function" then return end
        hook(t,s,function(original) return function(base,...)
            local result=pack(original(base,...))
            pcall(publish,usebase and base or BASE)
            return unpack(result,1,result.n)
        end end)
    end
    A.installed=true
    pcall(after,lobby,"0x10ee58fa8f81e28a",true)
    pcall(after,rawget(G,"PlaylistUtils"),"0xeda10385e76d30fe",false)
    pcall(after,lobby,"0x0abec982187838da",false)
    pcall(publish,BASE)
    return true
end

local ok,done=pcall(install)
if not ok or not done then
    local K=rawget(G,"KRONOS")
    if type(K)=="table" and type(K.onRequire)=="function" then
        K.onRequire(function() if not A.installed then pcall(install) end end)
    end
end
end
