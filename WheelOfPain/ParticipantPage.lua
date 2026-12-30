local _, W = ...
local L = W.L
local place = W.Widgets.Place
local text = W.Widgets.CreateLabel
local button = W.Widgets.CreateButton
local tooltip = W.Widgets.AttachTooltip
local checkTip = W.Widgets.AttachCheckboxTooltip
local check = W.Widgets.CreateCheckbox
local group = W.Widgets.CreateGroup

---The header stays visible while other tabs are selected.
---@param window Frame
---@param content Frame
---@param db table
---@return Frame page
---@return function refresh
---@return function closeMenu
function W.CreateParticipantPage(window, content, db)
    local page=place(CreateFrame("Frame",nil,content),24,101,820,684)
    local summary=text(window,681,63,164,"","GameFontHighlightSmall")
    local state=text(window,27,98,289,"","GameFontHighlight")
    local leaderName=text(window,321,98,248,"","GameFontHighlight")
    local wheelName=text(window,574,98,268,"","GameFontHighlight")
    local info=place(CreateFrame("Frame",nil,window),24,96,820,27)
    info:EnableMouse(true)
    local columns={14,333,510,693}
    local widths={310,170,175,110}
    for i,k in ipairs({"playerName","role","status","version"}) do
        text(page,columns[i],6,widths[i],L[k])
    end
    text(page,14,623,797,L.peopleHint,"GameFontHighlight")
    text(page,14,650,797,L.sessionHint,"GameFontHighlight")
    local popup=CreateFrame("Button",nil,page)
    popup:SetAllPoints(page)
    popup:SetFrameLevel(page:GetFrameLevel()+8)
    popup:SetScript("OnClick",function() popup:Hide() end)
    popup:Hide()
    local menu=group(popup,0,0,285,160,"")
    local title=text(menu,13,6,257,"")
    local items,rows={},{}
    local refresh
    local offset,limit=0,10
    for i=1,4 do
        items[i]=button(menu,13,32+(i-1)*30,259,"",function(self)
            popup:Hide()
            local msg,ok=W.manage(self.action,self.target)
            if not ok then print(msg) end
            refresh()
        end)
    end
    local function open(row)
        local data=row.data
        if not data or #data.actions==0 then return end
        menu:ClearAllPoints()
        menu:SetPoint("TOPLEFT",page,"TOPLEFT",290,-math.min(row.yPos+20,490))
        title:SetText(data.name)
        for i,b in ipairs(items) do
            b.action,b.target=data.actions[i],data.name
            b:SetShown(b.action~=nil)
            if b.action then b:SetText(L[b.action]) end
        end
        popup:Show()
    end
    for i=1,limit do
        local y=36+(i-1)*36
        local row=place(CreateFrame("Button",nil,page),0,y,820,35)
        rows[i]=row
        row.yPos=y
        row:SetHighlightTexture("Interface/QuestFrame/UI-QuestTitleHighlight")
        row:RegisterForClicks("RightButtonUp")
        row:SetScript("OnClick",open)
        if i%2==1 then
            local stripe=place(row:CreateTexture(nil,"BACKGROUND"),0,0,820,35)
            stripe:SetColorTexture(.3,.25,.35,.22)
        end
        for j,x in ipairs(columns) do row[j]=text(row,x,6,widths[j],"","GameFontHighlight") end
    end
    local function scroll(delta)
        popup:Hide()
        offset=offset+delta
        refresh()
    end
    local prev=button(page,270,582,65,"<",function() scroll(-limit) end)
    local range=text(page,365,584,120,"")
    local more=button(page,475,582,65,">",function() scroll(limit) end)
    page:EnableMouseWheel(true)
    page:SetScript("OnMouseWheel",function(_,d) scroll(-d) end)
    local ask=button(page,550,582,259,L.rejoin,function(self)
        local msg,ok=W.manage("rejoin",self.target)
        if not ok then print(msg) end
        refresh()
    end)
    local queue=group(page,0,410,820,160,L.queue)
    local queueText=text(queue,14,30,596,"","GameFontHighlight")
    local skip=button(queue,610,26,197,L.skip,function(self)
        print(W.skip(self.job))
        refresh()
    end)
    local countdown=check(queue,12,65,L.countdownOption,function(b) db.countdown=not not b:GetChecked() end)
    countdown:SetChecked(not not db.countdown)
    checkTip(countdown,L.countdownOption,L.countdownHint)
    local durations={30,60,120,300}
    local seconds=30
    for _,v in ipairs(durations) do
        if v==(db.protection or 0) or (db.protection or 0)==0 and v==db.protectionDuration then seconds=v end
    end
    local curtain=CreateFrame("Button",nil,page)
    curtain:SetAllPoints(page)
    curtain:SetFrameLevel(page:GetFrameLevel()+12)
    curtain:SetScript("OnClick",function() curtain:Hide() end)
    curtain:Hide()
    local choices=group(curtain,610,375,197,128,"")
    local duration=button(queue,610,94,197,seconds.." s",function() curtain:Show() end)
    local arrow=place(duration:CreateTexture(nil,"OVERLAY"),169,1,24,24)
    arrow:SetTexture("Interface/ChatFrame/UI-ChatIcon-ScrollDown-Up")
    local protection=check(queue,610,62,L.protection,function(b)
        db.protection=b:GetChecked() and seconds or 0
        duration:SetEnabled(db.protection>0)
    end)
    protection:SetChecked((db.protection or 0)>0)
    duration:SetEnabled(protection:GetChecked())
    checkTip(protection,L.protection,L.protectionHint)
    for i,v in ipairs(durations) do
        local value=v
        local item=place(CreateFrame("Button",nil,choices),7,8+(i-1)*28,183,28)
        item:SetHighlightTexture("Interface/QuestFrame/UI-QuestTitleHighlight")
        text(item,12,3,155,value.." s","GameFontHighlight")
        item:SetScript("OnClick",function()
            curtain:Hide()
            seconds=value
            db.protectionDuration,db.protection=value,value
            duration:SetText(value.." s")
        end)
    end
    db.protectionDuration=seconds
    page:SetScript("OnHide",function() curtain:Hide() end)
    local sync=text(queue,14,127,790,"","GameFontHighlightSmall")
    local colors={active="77ff88",watcher="73cfff",resting="ffcc44",excluded="ff7777",requested="ffcc44",incompatible="ff7777"}
    refresh=function()
        local list,label,target,seconds=W.participantInfo()
        local status, color, role, leader, wheel = W.statusDetails()
        local count = 0
        for _, participant in ipairs(list) do
            if participant.status == "active" then count = count + 1 end
        end
        summary:SetText(role and string.format(L.roleCount,role,count) or "")
        state:SetText("|cff"..color..status.."|r")
        local leaderLabel = leader and L.master..": "..leader or ""
        local wheelLabel = leader and L.currentWheel..": "..(wheel or L.unknownWheel) or ""
        leaderName:SetText(leaderLabel)
        wheelName:SetText(wheelLabel)
        local details = leaderLabel.."\n"..wheelLabel
        if info.status ~= status or info.details ~= details then
            info.status, info.details = status, details
            tooltip(info,status,leader and details or label,L.statusHint)
        end
        if not page:IsShown() then return end
        local waiting,master,job=W.queueInfo()
        local names={}
        for i=1,math.min(3,#waiting) do names[i]=W.targetLabel(waiting[i]) end
        queueText:SetText(#waiting==0 and L.noQueue or "("..#waiting..")  "..table.concat(names,"  >  "))
        skip.job=job
        skip:SetEnabled(master and job~=nil)
        local total,ready=0,0
        for _,r in ipairs(list) do
            if r.status=="active" then
                total=total+1
                if r.synced then ready=ready+1 end
            end
        end
        sync:SetText(string.format(L.syncInfo,ready,total))
        ask:SetShown(target~=nil)
        if target then
            ask.target=target
            ask:SetEnabled(seconds==0)
            ask:SetText(seconds==0 and L.rejoin or string.format(L.requestWait,seconds))
        end
        offset=math.max(0,math.min(offset,#list-limit))
        prev:SetEnabled(offset>0)
        more:SetEnabled(offset+limit<#list)
        range:SetText((offset+1).."–"..math.min(#list,offset+limit).." / "..#list)
        for i,row in ipairs(rows) do
            local data=list[offset+i]
            row.data=data
            row:SetShown(data~=nil)
            if data then
                row[1]:SetText("|c"..(data.color or "ffffffff")..data.name.."|r")
                row[2]:SetText(L[data.role] or "–")
                local label=L[data.status]
                if data.status=="active" then
                    label=data.synced and L.synced or L.syncWait
                    if (data.remaining or 0)>0 then label=string.format(L.safeFor,data.remaining) end
                end
                row[3]:SetText("|cff"..(colors[data.status] or "aaaaaa")..label.."|r")
                row[4]:SetText(data.version)
            end
        end
    end

    local function closeMenu()
        popup:Hide()
    end
    return page, refresh, closeMenu
end
