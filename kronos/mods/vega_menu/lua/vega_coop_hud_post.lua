local function get(o,k)
    local ok,v=pcall(function() return o[k] end)
    if ok and v~=nil then return v end
    local hash=rawget(_G,"xhash")
    if type(hash)=="function" then
        ok,v=pcall(function() return o[hash(k)] end)
        if ok then return v end
    end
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
local ticks=0
local function tick()
    ticks=ticks+1
    if ticks%30~=0 then return true end
    local frontend=get(rawget(_G,"Engine"),"InFrontend")
    local okF,front=pcall(frontend)
    if type(frontend)~="function" or not okF or front then return true end
    pcall(function()
        local provider=rawget(_G,"__kronosTeam")
        if type(provider)~="function" then return end
        local others=provider()
        if not others or #others==0 then return end
        local list=DataSources.inGame.player.teamList
        local widget=find(LUI.GetRoot(),0)
        if not list or not widget then return end
        local grid=get(widget,"BRTeamHealthBarList")
        if not grid then
            local c=widget:getFirstChild()
            while c do
                if type(get(c,"SetNumChildren"))=="function" and type(get(c,"GetBuiltChildren"))=="function" then grid=c;break end
                c=c:getNextSibling()
            end
        end
        for i=1,3 do
            local item=list:GetDataSourceAtIndex(i-1,0)
            local o=others[i]
            item.gamerTag:SetValue(0,o and o.name or "")
            item.squadIndex:SetValue(0,o and o.slot or -1)
            if item.clientNum then item.clientNum:SetValue(0,o and o.client or -1) end
        end
        if grid and widget._maxNumGridWidgets~=3 then
            widget._maxNumGridWidgets=3
            grid:SetNumChildren(3,{shouldRemoveExcessChildren=true})
            grid:RefreshContent()
            widget._gridChildren=grid:GetBuiltChildren()
        end
        widget._applicableDataSource=list
        widget._maxValidDataSourcePaths=math.max(3,widget._maxValidDataSourcePaths or 0)
        widget:RebuildSquadWidgetData()
        if grid then
            local rows=grid:GetBuiltChildren()
            for _,row in pairs(rows or {}) do
                row:SetVisible(true)
                row:SetAlpha(1,0)
            end
            grid:SetVisible(true)
            grid:SetAlpha(1,0)
        end
    end)
    return true
end
if Frame and Frame.DoWork and Frame.DoWork.Queue then Frame.DoWork:Queue(tick) end
