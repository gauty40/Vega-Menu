local function get(o,k)
    local ok,v=pcall(function() return o[k] end)
    if ok and v~=nil then return v end
    local hash=rawget(_G,"xhash")
    if type(hash)=="function" then
        ok,v=pcall(function() return o[hash(k)] end)
        if ok then return v end
    end
    return nil
end
local function find(e,depth)
    if not e or depth>16 then return end
    if type(get(e,"RebuildSquadWidgetData"))=="function" then return e end
    local first=get(e,"getFirstChild")
    local c=first and first(e)
    while c do
        local hit=find(c,depth+1)
        if hit then return hit end
        local nextChild=get(c,"getNextSibling")
        c=nextChild and nextChild(c)
    end
end
local token={}
rawset(_G,"VegaCoopHudToken",token)
local ticks=0
local lastRoot, lastWidget, lastGrid, lastList, searched
local lastValues={}
local hadTeammates=false
local coopMs=(function()
    local okE,f=pcall(function() return rawget(_G,"Engine").GetMilliseconds end)
    if okE and type(f)=="function" then return function() local okT,v=pcall(f); return okT and tonumber(v) or nil end end
    return function() return nil end
end)()
local coopNext, coopCalls=0, 0
local function tick()
    if rawget(_G,"VegaCoopHudToken")~=token then return false end
    local now=coopMs()
    if now then
        if now<coopNext then return true end
        coopNext=now+500
        ticks=ticks+30
    else
        coopCalls=coopCalls+1
        if coopCalls%30~=0 then return true end
        ticks=coopCalls
    end
    local frontend=get(rawget(_G,"Engine"),"InFrontend")
    local okF,front=pcall(frontend)
    if type(frontend)~="function" or not okF or front then return true end
    pcall(function()
        local provider=rawget(_G,"__kronosTeam")
        if type(provider)~="function" then return end
        local others=provider()
        if not others or (#others==0 and not hadTeammates) then return end
        local list=DataSources.inGame.player.teamList
        local root=LUI.GetRoot()
        if root~=lastRoot then lastRoot, lastWidget, lastGrid, lastList, lastValues, searched=root,nil,nil,nil,{},false end
        local widget=lastWidget
        local repair=ticks%120==0
        local alive=false
        if widget and type(get(widget,"RebuildSquadWidgetData"))=="function" then
            local okP,parent=pcall(function() return widget:getParent() end)
            alive=okP and parent~=nil
        end
        if not alive then widget=nil end
        if not alive and (repair or not searched) then
            searched=true
            local found=find(root,0)
            if found~=lastWidget then lastGrid, lastValues=nil,{} end
            widget=found
        end
        lastWidget=widget
        if not list or not widget then return end
        local grid=get(widget,"BRTeamHealthBarList") or (not repair and lastGrid)
        if not grid then
            local c=widget:getFirstChild()
            while c do
                if type(get(c,"SetNumChildren"))=="function" and type(get(c,"GetBuiltChildren"))=="function" then grid=c;break end
                c=c:getNextSibling()
            end
        end
        local changed=grid~=lastGrid or list~=lastList
        if changed then lastValues={} end
        for i=1,3 do
            local item=list:GetDataSourceAtIndex(i-1,0)
            local o=others[i]
            local name,slot,client=o and o.name or "",o and o.slot or -1,o and o.client or -1
            if lastValues[i*3-2]~=name then item.gamerTag:SetValue(0,name); lastValues[i*3-2]=name; changed=true end
            if lastValues[i*3-1]~=slot then item.squadIndex:SetValue(0,slot); lastValues[i*3-1]=slot; changed=true end
            if item.clientNum and lastValues[i*3]~=client then item.clientNum:SetValue(0,client); lastValues[i*3]=client; changed=true end
        end
        if not changed and not repair then return end
        if grid and #others>0 and (grid~=lastGrid or widget._maxNumGridWidgets~=3) then
            widget._maxNumGridWidgets=3
            grid:SetNumChildren(3,{shouldRemoveExcessChildren=true})
            grid:RefreshContent()
            widget._gridChildren=grid:GetBuiltChildren()
        end
        widget._applicableDataSource=list
        widget._maxValidDataSourcePaths=math.max(3,widget._maxValidDataSourcePaths or 0)
        widget:RebuildSquadWidgetData()
        lastGrid, lastList, hadTeammates=grid,list,#others>0
        if grid and hadTeammates then
            local rows=grid:GetBuiltChildren()
            local seen=0
            for i,row in ipairs(rows or {}) do
                seen=i
                if i<=#others then
                    row:SetVisible(true)
                    row:SetAlpha(1,0)
                end
            end
            if seen==0 then
                for _,row in pairs(rows or {}) do
                    row:SetVisible(true)
                    row:SetAlpha(1,0)
                end
            end
            grid:SetVisible(true)
            grid:SetAlpha(1,0)
        end
    end)
    return true
end
if Frame and Frame.DoWork and Frame.DoWork.Queue then Frame.DoWork:Queue(tick) end
