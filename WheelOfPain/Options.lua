local _,W=...
local L=W.L
local window,requestClose,selectTab
local function place(o,x,y,width,height)
    o:SetPoint("TOPLEFT",x,-y)
    o:SetSize(width,height)
    return o
end
local function text(f,x,y,width,s,font)
    local l=place(f:CreateFontString(nil,"OVERLAY",font or "GameFontNormal"),x,y,width,22)
    l:SetJustifyH("LEFT")
    l:SetWordWrap(false)
    l:SetText(s)
    return l
end
local function button(f,x,y,width,s,fn)
    local b=place(CreateFrame("Button",nil,f,"UIPanelButtonTemplate"),x,y,width,26)
    b:SetText(s)
    b:SetScript("OnClick",fn)
    return b
end
local function tooltip(owner,title,body,hint)
    owner:SetScript("OnEnter",function(self)
        GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
        GameTooltip:SetText(title)
        GameTooltip:AddLine(body,1,1,1,true)
        if hint then GameTooltip:AddLine(hint,1,.82,.35,true) end
        GameTooltip:Show()
    end)
    local function hide(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end
    owner:SetScript("OnLeave",hide)
    owner:SetScript("OnHide",hide)
end
local function checkTip(c,title,body,disabledHint)
    local extra=math.ceil(c.Text:GetStringWidth())
    c:SetHitRectInsets(0,-extra,0,0)
    tooltip(c,title,body)
    if disabledHint then
        -- Disabled buttons may not receive mouse events on every client.
        local hover=place(CreateFrame("Frame",nil,c),0,0,28+extra,28)
        hover:EnableMouse(true)
        tooltip(hover,title,body,disabledHint)
        c.disabledHover=hover
    end
end
local function check(f,x,y,s,fn)
    local c=place(CreateFrame("CheckButton",nil,f,"UICheckButtonTemplate"),x,y,28,28)
    c.Text:SetText(s)
    c:SetScript("OnClick",fn)
    return c
end
local function group(f,x,y,width,height,caption)
    local g=place(CreateFrame("Frame",nil,f,"BackdropTemplate"),x,y,width,height)
    g:SetBackdrop({bgFile="Interface/Buttons/WHITE8X8",edgeFile="Interface/Tooltips/UI-Tooltip-Border",edgeSize=12})
    g:SetBackdropColor(.085,.065,.09,.96)
    g:SetBackdropBorderColor(.65,.48,.26,.95)
    text(g,12,4,width-24,caption)
    return g
end
local function edit(f,x,y,width,fn)
    local e=place(CreateFrame("EditBox",nil,f,"InputBoxTemplate"),x,y,width,25)
    e:SetAutoFocus(false)
    e:SetScript("OnEscapePressed",function() e:ClearFocus() end)
    e:SetScript("OnEnterPressed",function() e:ClearFocus() end)
    if fn then e:SetScript("OnTextChanged",function(self,user)
        if user then fn(self:GetText()) end
    end) end
    return e
end
local function percent(n)
    local s=string.format("%.2f",n):gsub("[.,]00$","")
    return (s:gsub("[.,]",L.decimal))
end
local function parse(s)
    local whole,frac=s:match("^(%d+)[.,](%d%d?)$")
    if not whole then whole=s:match("^(%d+)$") end
    if not whole or #whole>3 then return false end
    return tonumber(whole)*100+tonumber(((frac or "").."00"):sub(1,2))
end
local function copy(w)
    local d={}
    for k,v in pairs(w) do
        if type(v)=="table" then
            d[k]={}
            for i,n in pairs(v) do d[k][i]=n end
        else d[k]=v end
    end
    d.inputs={}
    for k,n in pairs(d.chances) do d.inputs[k]=w.inputs and w.inputs[k] or percent(n/100) end
    return d
end

local function soundPage(f,db)
    local page=place(CreateFrame("Frame",nil,f),24,101,820,684)
    local cfg=W.initSounds(db)
    local update
    local main=check(page,10,9,L.soundEnable,function(b)
        cfg.enabled=not not b:GetChecked()
        if not cfg.enabled then W.silence() end
        update()
    end)
    button(page,551,9,260,L.soundDefaults,function()
        W.silence()
        db.sounds=nil
        cfg=W.initSounds(db)
        update()
    end)
    local selectors={}
    local curtain=CreateFrame("Button",nil,page)
    curtain:SetAllPoints(page)
    curtain:SetFrameLevel(page:GetFrameLevel()+10)
    curtain:SetScript("OnClick",function() curtain:Hide() end)
    curtain:Hide()
    page:SetScript("OnHide",function() curtain:Hide() end)
    local function selector(x,label,key,values,y,gap,width)
        y,gap,width=y or 57,gap or 137,width or 245
        text(page,x,y+2,gap-2,label)
        local b=place(CreateFrame("Button",nil,page,"BackdropTemplate"),x+gap,y,width,30)
        b:SetBackdrop({bgFile="Interface/Buttons/WHITE8X8",edgeFile="Interface/Tooltips/UI-Tooltip-Border",edgeSize=12})
        b:SetBackdropColor(.04,.035,.05,1)
        b:SetBackdropBorderColor(.65,.48,.26,1)
        local caption=text(b,11,4,width-43,"","GameFontHighlight")
        local arrow=place(b:CreateTexture(nil,"ARTWORK"),width-29,2,26,26)
        arrow:SetTexture("Interface/ChatFrame/UI-ChatIcon-ScrollDown-Up")
        b:SetHighlightTexture("Interface/QuestFrame/UI-QuestTitleHighlight")
        local list=group(curtain,x+gap,y+30,width,#values*28+14,"")
        local choices={}
        selectors[key]={caption=caption,values=values,list=list,choices=choices}
        for i,v in ipairs(values) do
            local id=v.id
            local item=place(CreateFrame("Button",nil,list),6,7+(i-1)*28,width-12,28)
            item:SetHighlightTexture("Interface/QuestFrame/UI-QuestTitleHighlight")
            choices[i]=text(item,8,3,width-30,"","GameFontHighlight")
            item:SetScript("OnClick",function()
                curtain:Hide()
                W.silence()
                cfg[key]=id
                update()
                if key=="volume" then W.sound("enter",true) end
            end)
        end
        b:SetScript("OnClick",function()
            for _,s in pairs(selectors) do s.list:SetShown(s.list==list) end
            curtain:Show()
        end)
    end
    selector(10,L.soundPack,"pack",W.packs)
    local channels={}
    for _,id in ipairs(W.channels) do channels[#channels+1]={id=id,label=L["channel"..id]} end
    selector(429,L.audioChannel,"channel",channels)
    local levels={}
    for _,n in ipairs({25,50,75,100}) do levels[#levels+1]={id=n,label=n.." %"} end
    selector(238,L.volume,"volume",levels,9,105,145)
    local boxes,previews={},{}
    local function setAll(value)
        for _,key in ipairs(W.soundEvents) do cfg[key]=value end
        if not value then W.silence() end
        update()
    end
    button(page,10,106,382,L.enableAll,function() setAll(true) end)
    button(page,429,106,382,L.disableAll,function() setAll(false) end)
    for i,k in ipairs(W.soundEvents) do
        local key=k
        local x,y=10+414*math.floor((i-1)/7),154+62*((i-1)%7)
        local label=L["sound"..key:sub(1,1):upper()..key:sub(2)]
        boxes[key]=check(page,x,y,label,function(b)
            cfg[key]=not not b:GetChecked()
            if not cfg[key] then W.silence(key) end
        end)
        previews[key]=button(page,x+270,y,110,L.listen,function() W.sound(key,true) end)
    end
    text(page,10,582,800,L.soundHint,"GameFontHighlight")
    text(page,10,613,800,L.soundLuckHint,"GameFontHighlight")
    update=function()
        main:SetChecked(cfg.enabled)
        for key,s in pairs(selectors) do
            for i,v in ipairs(s.values) do
                local selected=v.id==cfg[key]
                if selected then s.caption:SetText(v.label) end
                s.choices[i]:SetText(selected and "|cffffd100> "..v.label.."|r" or "   "..v.label)
            end
        end
        for key,b in pairs(boxes) do
            b:SetChecked(cfg[key])
            b:SetEnabled(cfg.enabled)
            previews[key]:SetEnabled(cfg.enabled)
        end
    end
    update()
    return page
end
local function participantPage(f,body,db,content)
    local page=place(CreateFrame("Frame",nil,content),24,101,820,684)
    local summary=text(f,681,63,164,"","GameFontHighlightSmall")
    local state=text(f,27,98,289,"","GameFontHighlight")
    local leaderName=text(f,321,98,248,"","GameFontHighlight")
    local wheelName=text(f,574,98,268,"","GameFontHighlight")
    local info=place(CreateFrame("Frame",nil,f),24,96,820,27)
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
    local sounds=soundPage(content,db)
    local help
    local tabs={}
    local line=place(f:CreateTexture(nil,"ARTWORK"),24,91,820,1)
    line:SetColorTexture(.65,.48,.26,.9)
    local records
    local function switch(index)
        popup:Hide()
        body:SetShown(index==1)
        page:SetShown(index==2)
        sounds:SetShown(index==3)
        if index==4 or index==5 then
            records=records or W.historyPage(content,db,place,text,button,check,checkTip,group)
            records.selectView(index==5)
        elseif records then records:Hide() end
        if index==6 then
            help=help or W.helpPage(content,place,text)
            help:Show()
        elseif help then help:Hide() end
        for i,tab in ipairs(tabs) do
            tab.bar:SetShown(i==index)
            tab.fill:SetColorTexture(.52,.34,.11,i==index and .55 or .12)
            tab.caption:SetText(i==index and "|cffffd100"..tab.title.."|r" or tab.title)
        end
        refresh()
    end
    local x,widths=24,{118,112,83,90,118,82}
    for i,title in ipairs({L.configTab,L.peopleTab,L.sounds,L.history,L.awards,L.help}) do
        local width=widths[i]
        local tab=place(CreateFrame("Button",nil,f),x,60,width,32)
        x=x+width+8
        tabs[i]=tab
        tab.title=title
        tab.fill=place(tab:CreateTexture(nil,"BACKGROUND"),0,0,width,31)
        tab.bar=place(tab:CreateTexture(nil,"OVERLAY"),0,29,width,3)
        tab.bar:SetColorTexture(1,.79,.24,1)
        tab.caption=place(tab:CreateFontString(nil,"OVERLAY","GameFontHighlight"),0,0,width,29)
        tab:SetHighlightTexture("Interface/QuestFrame/UI-QuestTitleHighlight")
        local index=i
        tab:SetScript("OnClick",function() switch(index) end)
    end
    selectTab=switch
    local elapsed=0
    f:SetScript("OnUpdate",function(_,dt)
        elapsed=elapsed+dt
        if elapsed>=.5 then elapsed=0 refresh() end
    end)
    return function() popup:Hide() refresh() end
end
function W.settings(db,tab)
    if UnitAffectingCombat("player") then return end
    if window then
        if tab then selectTab(tab) window:Show() return end
        if window:IsShown() then requestClose() else window:Show() end
        return
    end
    local f=W.panel("WheelOfPainOptions",870,850)
    window=f
    f:SetScale(math.min(1,UIParent:GetWidth()/890,UIParent:GetHeight()/870))
    table.insert(UISpecialFrames,"WheelOfPainOptions")
    local icon=place(f:CreateTexture(nil,"ARTWORK"),23,17,36,36)
    icon:SetTexture("Interface\\AddOns\\WheelOfPain\\Icon")
    text(f,70,23,160,"Wheel of Pain","GameFontNormalLarge")
    local close=CreateFrame("Button",nil,f,"UIPanelCloseButton")
    place(close,823,13,34,34)
    close:SetScript("OnClick",function() requestClose() end)
    local content=place(CreateFrame("Frame",nil,f),0,32,870,818)
    local body=place(CreateFrame('Frame',nil,content),0,38,870,780)
    local drafts,dirty={},{}
    local pos,d,first,top=db.active,nil,1,1
    local list,rows,flags,opts={},{},{},{}
    local randomPass,manualPass
    local render,selectWheel,refreshList,update,openMenu,startButton
    local status=text(body,255,398,443,"","GameFontHighlight")
    local function warn(message)
        status:SetText("|cffff8977"..message.."|r")
    end
    local function changed()
        d.untouched=nil
        dirty[pos]=true
        refreshList()
    end
    local function region(x,y,width,height,scroll)
        local r=place(CreateFrame("Frame",nil,body),x,y,width,height)
        local bg=r:CreateTexture(nil,"BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(.15,.12,.17,.55)
        r:EnableMouseWheel(true)
        r:SetScript("OnMouseWheel",function(_,delta) scroll(delta) end)
        return r
    end
    -- Saved wheels form a dense prefix; new drafts occupy consecutive slots after it.
    local function count()
        local n=#db.wheels
        while drafts[n+1] do n=n+1 end
        return n
    end
    local function removeDraft(j)
        local last=count()
        for i=j,last do drafts[i],dirty[i]=drafts[i+1],dirty[i+1] end
    end
    local function insertSaved(w)
        local j=#db.wheels+1
        for i=count(),j,-1 do drafts[i+1],dirty[i+1]=drafts[i],dirty[i] end
        drafts[j],dirty[j]=nil,nil
        db.wheels[j]=w
        return j
    end
    local function clamp(i,n) return math.max(1,math.min(i,n)) end
    -- Row 1 stays pinned. Only the eight other rows scroll.
    local function rowIndex(row)
        if row==1 then return db.active end
        local j=first+row-2
        return j>=db.active and j+1 or j
    end
    text(body,28,67,190,L.wheels,"GameFontNormalLarge")
    local left=region(24,103,209,290,function(delta)
        first=clamp(first-delta,count()-8)
        refreshList()
    end)
    left:EnableMouse(true)
    left:SetScript("OnMouseUp",function(_,key)
        if key=="RightButton" then openMenu(nil) end
    end)
    for i=1,9 do
        local b=place(CreateFrame("Button",nil,left),4,4+(i-1)*31,201,30)
        b.bg=b:CreateTexture(nil,"BACKGROUND")
        b.bg:SetAllPoints()
        b.bg:SetColorTexture(.46,.29,.12,.75)
        b:SetHighlightTexture("Interface/QuestFrame/UI-QuestTitleHighlight")
        b.caption=text(b,6,4,190,"","GameFontHighlight")
        b:RegisterForClicks("LeftButtonUp","RightButtonUp")
        b:SetScript("OnClick",function(_,key)
            local j=rowIndex(i)
            if key=="RightButton" then openMenu(j) else selectWheel(j) end
        end)
        list[i]=b
    end
    refreshList=function()
        startButton:SetText(dirty[pos] and L.testDraft or L.start)
        for i,b in ipairs(list) do
            local j=rowIndex(i)
            local w=drafts[j] or db.wheels[j]
            b:SetShown(w~=nil)
            if w then
                b.bg:SetShown(j==pos)
                b.caption:SetText((j==db.active and "|cff78e98b"..L.active.."|r  " or "")..
                    (dirty[j] and "* " or "")..w.name)
            end
        end
    end
    text(body,255,66,85,L.wheelName)
    local name=edit(body,335,65,330,function(s) d.name=s changed() end)
    text(body,255,101,300,L.entry)
    local function column(x,width,title,description)
        local header=place(CreateFrame("Frame",nil,body),x,101,width,22)
        text(header,0,0,width,title)
        header:EnableMouse(true)
        tooltip(header,title,description)
    end
    column(604,104,L.manual,L.tipManual)
    column(711,100,L.chance,L.tipChance)
    local right=region(249,125,595,267,function(delta)
        top=clamp(top-delta,#W.keys(d)-7)
        render()
    end)
    for i=1,8 do
        local r={}
        local y=6+(i-1)*32
        r.num=text(right,7,y,26,"")
        r.entry=edit(right,39,y,300,function(s) d.entries[r.key]=s changed() end)
        r.special=text(right,39,y,300,"")
        r.manual=check(right,369,y,"",function(c)
            local k=r.key
            if c:GetChecked() then
                local weights,total=W.distribution(d)
                local n=weights and math.floor(weights[k]*10000/total+.5) or 0
                d.chances[k]=n
                d.inputs[k]=percent(n/100)
            else
                d.chances[k],d.inputs[k]=nil,nil
            end
            changed()
            render()
        end)
        tooltip(r.manual,L.manual,L.tipManual)
        r.value=edit(right,462,y,72,function(s)
            d.inputs[r.key]=s
            d.chances[r.key]=parse(s)
            changed()
            update()
        end)
        r.auto=text(right,462,y,80,"","GameFontHighlight")
        r.remove=button(right,553,y,30,"–",function()
            local k=r.key
            if k>18 then
                d.flags[k-18]=false
            else
                for j=k,#d.entries do
                    if j<#d.entries then
                        d.chances[j],d.inputs[j]=d.chances[j+1],d.inputs[j+1]
                    else
                        d.chances[j],d.inputs[j]=nil,nil
                    end
                end
                table.remove(d.entries,k)
            end
            changed()
            render()
        end)
        rows[i]=r
    end
    update=function()
        local weights,total,auto=W.distribution(d)
        for _,r in ipairs(rows) do
            if r.key then
                r.auto:SetText(weights and (percent(100*weights[r.key]/total)) or "–")
            end
        end
        if not weights then status:SetText("|cffff8977"..total.."|r")
        else status:SetText(string.format(L.summary,#W.keys(d),auto)) end
    end
    render=function()
        local keys=W.keys(d)
        top=clamp(top,#keys-7)
        for i,r in ipairs(rows) do
            local k=keys[top+i-1]
            r.entry:ClearFocus()
            r.value:ClearFocus()
            r.key=k
            local manual=k and d.chances[k]~=nil
            r.num:SetShown(k~=nil)
            r.manual:SetShown(k~=nil)
            r.remove:SetShown(k~=nil)
            r.entry:SetShown(k~=nil and k<=18)
            r.special:SetShown(k~=nil and k>18)
            r.value:SetShown(manual==true)
            r.auto:SetShown(k~=nil and not manual)
            if k then
                r.num:SetText(top+i-1)
                r.manual:SetChecked(manual)
                if manual then r.value:SetText(d.inputs[k]) end
                if k<=18 then r.entry:SetText(d.entries[k]) else r.special:SetText(W.special[k-18]) end
            end
        end
        for i,c in ipairs(flags) do c:SetChecked(d.flags[i]) end
        randomPass:SetEnabled(not not d.flags[2])
        manualPass:SetEnabled(not not d.flags[2])
        randomPass.disabledHover:SetShown(not d.flags[2])
        manualPass.disabledHover:SetShown(not d.flags[2])
        randomPass:SetChecked(not d.manualPass)
        manualPass:SetChecked(not not d.manualPass)
        for k,c in pairs(opts) do c:SetChecked(d[k]) end
        update()
    end
    selectWheel=function(j)
        pos=j
        drafts[j]=drafts[j] or copy(db.wheels[j])
        d=drafts[j]
        top=1
        if j~=db.active then
            local rank=j>db.active and j-1 or j
            first=math.max(rank-7,math.min(first,rank))
        end
        name:ClearFocus()
        name:SetText(d.name)
        refreshList()
        render()
    end
    local function newWheel()
        local j=count()+1
        local used={}
        for i=1,j-1 do used[(drafts[i] or db.wheels[i]).name]=true end
        local title,n=L.new,1
        while used[title] do n=n+1 title=L.new.." "..n end
        drafts[j]=copy(W.prepare({name=title,entries={""},flags={}}))
        drafts[j].untouched=true
        dirty[j]=true
        selectWheel(j)
    end
    button(body,24,405,103,L.addWheel,newWheel)
    button(body,686,65,158,L.addEntry,function()
        if #d.entries>=18 then warn(L.maxEntries) return end
        table.insert(d.entries,"")
        top=math.max(1,#d.entries-7)
        changed()
        render()
        rows[#d.entries-top+1].entry:SetFocus()
    end)
    local special=group(body,248,425,596,88,L.special)
    local specialTips={L.tipReroll,L.tipPass,L.tipAll}
    for i,s in ipairs(W.special) do
        flags[i]=check(special,7+(i-1)*192,24,s,function(c)
            d.flags[i]=c:GetChecked()
            if d.flags[i] then top=math.max(1,#W.keys(d)-7) end
            changed()
            render()
        end)
        checkTip(flags[i],s,specialTips[i])
    end
    local function setPass(manual)
        if d.flags[2] and (not not d.manualPass)~=manual then
            d.manualPass=manual
            changed()
        end
        render()
    end
    randomPass=check(special,199,52,L.randomPass,function() setPass(false) end)
    manualPass=check(special,293,52,L.manualPass,function() setPass(true) end)
    checkTip(randomPass,L.randomPass,L.tipRandom,L.tipEnablePass)
    checkTip(manualPass,L.manualPass,L.tipChoose,L.tipEnablePass)
    local zones=group(body,248,518,596,58,L.zones)
    local names={L.world,L.dungeon,L.raid,L.wait}
    for i,key in ipairs(W.options) do
        opts[key]=check(zones,({7,130,243,388})[i],24,names[i],function(c)
            d[key]=not not c:GetChecked()
            changed()
        end)
    end
    checkTip(opts.wait,L.wait,L.tipWait)
    local function validatedWheel(draft)
        local weights,reason=W.distribution(draft)
        if not weights then return nil,reason end
        for _,v in ipairs(draft.entries) do
            if v:find(";",1,true) then return nil,L.semicolon end
        end
        local w=not draft.name:find(";",1,true) and W.decode(W.encode(draft))
        if not w then
            return nil,L.invalid
        end
        return w
    end
    local function save(activate)
        local w,reason=validatedWheel(d)
        if not w then warn(reason) return end
        if db.wheels[pos] then
            db.wheels[pos]=w
        else
            removeDraft(pos)
            pos=insertSaved(w)
            drafts[pos]=d
        end
        if activate then db.active=pos end
        dirty[pos]=nil
        selectWheel(pos)
        return w
    end
    button(body,248,582,178,L.save,function() save(false) end)
    button(body,431,582,226,L.saveActivate,function() save(true) end)
    -- Keep the clicked row independent of the current editor selection.
    local overlay=CreateFrame("Frame",nil,f)
    overlay:SetAllPoints(f)
    overlay:SetFrameLevel(f:GetFrameLevel()+20)
    overlay:EnableMouse(true)
    overlay:EnableMouseWheel(true)
    local function popup(width,height)
        local p=CreateFrame("Frame",nil,overlay,"BackdropTemplate")
        p:SetSize(width,height)
        p:EnableMouse(true)
        p:SetBackdrop({bgFile="Interface/Buttons/WHITE8X8",edgeFile="Interface/DialogFrame/UI-DialogBox-Gold-Border",edgeSize=18})
        p:SetBackdropColor(.055,.04,.06,1)
        return p
    end
    local menu=popup(190,174)
    local confirm=popup(420,156)
    confirm:SetPoint("CENTER")
    local question=text(confirm,22,17,376,"","GameFontNormalLarge")
    local detail=text(confirm,22,48,376,"","GameFontHighlight")
    local consequence=text(confirm,22,75,376,"")
    local target,closing,minimized
    local discard=popup(652,146)
    local chart,legend
    button(body,702,395,142,L.chart,function()
        local weights,reason=W.distribution(d)
        if not weights then warn(reason) return end
        local a=W.fields(d)
        if not chart then
            chart=popup(792,582)
            chart:SetPoint("CENTER")
            legend={}
            for i=1,21 do
                local y=24+(i-1)*25
                local color=W.wheelColors[(i-1)%5+1]
                local swatch=place(chart:CreateTexture(nil,"ARTWORK"),394,y+3,17,17)
                swatch:SetColorTexture(color[1],color[2],color[3],1)
                legend[i]={swatch,text(chart,419,y,259,"","GameFontHighlight"),text(chart,688,y,90,"")}
                legend[i].number=chart:CreateFontString(nil,"OVERLAY","GameFontHighlight")
            end
            chart.name=text(chart,33,36,345,"","GameFontNormalLarge")
            chart.rays={}
            for i=1,540 do
                local line=chart:CreateLine(nil,"ARTWORK")
                local angle=math.pi*2*i/540
                line:SetThickness(2.5)
                line:SetStartPoint("CENTER",-194,0)
                line:SetEndPoint("CENTER",-194+171*math.sin(angle),171*math.cos(angle))
                chart.rays[i]=line
            end
            button(chart,88,512,225,L.close,function() overlay:Hide() end)
            overlay:SetScript("OnHide",function() chart:Hide() end)
        end
        chart.name:SetText(d.name)
        local index=1
        for i,line in ipairs(chart.rays) do
            local ticket=(i-.5)*a.total/#chart.rays
            while ticket>=a.ends[index] do index=index+1 end
            local c=W.wheelColors[(index-1)%5+1]
            if ticket-a.ends[index]+a.total/#chart.rays>=0 then line:SetColorTexture(.94,.73,.32,1)
            else line:SetColorTexture(c[1],c[2],c[3],1) end
        end
        for i,row in ipairs(legend) do
            for _,item in ipairs(row) do item:SetShown(a[i]~=nil) end
            row.number:Hide()
            if a[i] then
                local left=a.ends[i-1] or 0
                if (a.ends[i]-left)/a.total>.032 then
                    local angle=math.pi*(a.ends[i]+left)/a.total
                    row.number:ClearAllPoints()
                    row.number:SetPoint("CENTER",-194+137*math.sin(angle),137*math.cos(angle))
                    row.number:SetText(tostring(i))
                    row.number:Show()
                end
                row[2]:SetText(i..". "..a[i])
                row[3]:SetText(percent(100*(a.ends[i]-(a.ends[i-1] or 0))/a.total).." %")
            end
        end
        menu:Hide() confirm:Hide() discard:Hide()
        chart:Show() overlay:Show()
    end)
    discard:SetPoint("CENTER")
    text(discard,23,17,444,L.changes,"GameFontNormalLarge")
    text(discard,23,53,608,L.closePrompt,"GameFontHighlight")
    button(discard,22,93,180,L.keepEditing,function()
        closing=false
        overlay:Hide()
    end)
    button(discard,416,93,214,L.discardClose,function()
        drafts,dirty={},{}
        first=1
        selectWheel(db.active)
        closing=false
        f:Hide()
    end)
    button(discard,212,93,194,L.saveClose,function()
        -- Validate every pending wheel before committing any of them.
        local pending={}
        for j=1,count() do
            if dirty[j] then
                local w,reason=validatedWheel(drafts[j])
                if not w then
                    closing=false
                    overlay:Hide()
                    selectWheel(j)
                    warn(reason)
                    return
                end
                pending[j]=w
            end
        end
        for j=1,count() do
            if pending[j] then db.wheels[j]=pending[j] end
        end
        dirty={}
        closing=false
        refreshList()
        f:Hide()
    end)
    requestClose=function()
        if not next(dirty) then f:Hide() return end
        closing=true
        menu:Hide()
        confirm:Hide()
        discard:Show()
        overlay:Show()
    end
    overlay:SetScript("OnMouseDown",function()
        closing=false
        overlay:Hide()
    end)
    local function canDelete(j)
        return j and (db.wheels[j]~=nil and #db.wheels>1 or not db.wheels[j] and drafts[j]~=nil)
    end
    local function deleteWheel(j)
        overlay:Hide()
        if not canDelete(j) then return end
        removeDraft(j)
        if db.wheels[j] then
            table.remove(db.wheels,j)
            if db.active==j then db.active=1
            elseif db.active>j then db.active=db.active-1 end
        end
        first=clamp(first,count()-8)
        selectWheel(pos==j and db.active or (pos>j and pos-1 or pos))
    end
    local function requestDelete(j)
        if not canDelete(j) then
            warn(L.lastWheel)
            return
        end
        if not db.wheels[j] and drafts[j].untouched then
            deleteWheel(j)
            return
        end
        target=j
        discard:Hide()
        menu:Hide()
        question:SetText(db.wheels[j] and L.deletePrompt or L.deleteDraft)
        detail:SetText((db.wheels[j] or drafts[j]).name)
        consequence:SetText(j==db.active and L.replacement
            or L.keepHistory)
        confirm:Show()
        overlay:Show()
    end
    button(body,130,405,103,L.deleteWheel,function() requestDelete(pos) end)
    button(confirm,22,109,178,L.cancel,function() overlay:Hide() end)
    button(confirm,220,109,178,L.delete,function() deleteWheel(target) end)
    local activate=button(menu,12,12,166,L.activate,function()
        local j=target
        overlay:Hide()
        if not j then return end
        selectWheel(j)
        save(true)
    end)
    button(menu,12,43,166,L.new,function() overlay:Hide() newWheel() end)
    local remove=button(menu,12,74,166,L.deleteWheel,function() requestDelete(target) end)
    local function start(j)
        overlay:Hide()
        if not j then return end
        local preview=dirty[j] or not db.wheels[j]
        local w,reason=db.wheels[j]
        if preview then
            w,reason=validatedWheel(drafts[j])
            if not w then selectWheel(j) warn(reason) return end
        end
        local message,started=W.startWheel(w,preview)
        if not started then warn(message) end
    end
    startButton=button(f,630,21,172,L.start,function() start(pos) end)
    local startItem=button(menu,12,105,166,L.start,function() start(target) end)
    local duplicate=button(menu,12,136,166,L.duplicate,function()
        overlay:Hide()
        if not target then return end
        local source=drafts[target] or db.wheels[target]
        local j=count()+1
        local clone=copy(source)
        local used={}
        for i=1,j-1 do used[(drafts[i] or db.wheels[i]).name]=true end
        local n=1
        repeat
            local suffix=" ("..L.copyName..(n>1 and " "..n or "")..")"
            local base=source.name
            while #base+#suffix>48 do base=base:gsub("[\1-\127\194-\244][\128-\191]*$","") end
            clone.name=base..suffix
            n=n+1
        until not used[clone.name]
        clone.untouched=nil
        drafts[j],dirty[j]=clone,true
        selectWheel(j)
    end)
    local solo=check(f,478,20,L.solo,function(c)
        db.solo=not not c:GetChecked()
    end)
    checkTip(solo,L.solo,L.tipSolo)
    local enabled=check(f,238,20,L.enabled,function(c)
        W.setEnabled(c:GetChecked())
    end)
    checkTip(enabled,L.enabled,L.tipEnabled)
    function W.refreshEnabled()
        solo:SetChecked(not not db.solo)
        enabled:SetChecked(not db.paused)
        startButton:SetEnabled(not db.paused)
        startItem:SetEnabled(not db.paused and target~=nil)
    end
    openMenu=function(j)
        duplicate:SetEnabled(j~=nil)
        target=j
        discard:Hide()
        startItem:SetEnabled(not db.paused and j~=nil)
        startItem:SetText(j and dirty[j] and L.testDraft or L.start)
        activate:SetEnabled(j~=nil)
        activate:SetText(j and dirty[j] and L.saveActivate or L.activate)
        remove:SetEnabled(not not canDelete(j))
        local x,y=GetCursorPosition()
        local scale=f:GetEffectiveScale()
        menu:ClearAllPoints()
        menu:SetPoint("TOPLEFT",f,"TOPLEFT",x/scale-f:GetLeft(),y/scale-f:GetTop())
        confirm:Hide()
        menu:Show()
        overlay:Show()
    end
    overlay:Hide()
    f:SetScript("OnHide",function()
        overlay:Hide()
        -- Escape uses UISpecialFrames and hides the panel directly.
        if not minimized and next(dirty) then
            f:Show()
            if not closing then requestClose() else closing=false end
        else
            closing=false
        end
    end)
    f:RegisterEvent("PLAYER_REGEN_DISABLED")
    f:RegisterEvent("PLAYER_REGEN_ENABLED")
    f:SetScript("OnEvent",function(_,event)
        if event=="PLAYER_REGEN_DISABLED" and f:IsShown() then
            minimized=true
            f:StopMovingOrSizing()
            f:Hide()
        elseif event=="PLAYER_REGEN_ENABLED" and minimized then
            minimized=false
            f:Show()
        end
    end)
    button(body,662,582,182,L.discard,function()
        if db.wheels[pos] then drafts[pos],dirty[pos]=nil,nil else removeDraft(pos) end
        first=1
        selectWheel(db.wheels[pos] and pos or db.active)
    end)
    local transfer=group(body,248,615,596,145,L.transfer)
    local scroll=place(CreateFrame("ScrollFrame",nil,transfer,"UIPanelScrollFrameTemplate"),15,29,546,70)
    local bg=scroll:CreateTexture(nil,"BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(.02,.015,.025,1)
    local code=CreateFrame("EditBox",nil,scroll)
    code:SetMultiLine(true)
    code:SetAutoFocus(false)
    code:SetFontObject("GameFontHighlight")
    code:SetSize(544,70)
    code:SetTextInsets(5,5,4,4)
    code:SetMaxBytes(4096)
    code:SetScript("OnEscapePressed",function() code:ClearFocus() end)
    scroll:SetScrollChild(code)
    scroll:EnableMouse(true)
    scroll:SetScript("OnMouseDown",function() code:SetFocus() end)
    code:SetScript("OnCursorChanged",function(_,_,y,_,height)
        local top=scroll:GetVerticalScroll()
        if -y<top then scroll:SetVerticalScroll(math.max(0,-y))
        elseif -y+height>top+70 then scroll:SetVerticalScroll(-y+height-70) end
    end)
    button(transfer,14,107,279,L.import,function()
        local w=W.decode((code:GetText():gsub("[\r\n]","")))
        if not w then warn(L.badCode) return end
        selectWheel(insertSaved(W.prepare(w,db)))
    end)
    button(transfer,302,107,279,L.export,function()
        local w=save(false)
        if w then code:SetText(W.encode(w)) code:SetFocus() code:HighlightText() end
    end)
    local chat=group(body,24,518,209,242,L.chat)
    local function chatOption(key,s,y,description)
        local c=check(chat,8,y,s,function(b) db[key]=not not b:GetChecked() end)
        c:SetChecked(db[key])
        if description then checkTip(c,s,description) end
    end
    text(chat,14,33,178,L.channels,"GameFontHighlight")
    chatOption("chatParty",L.party,56)
    chatOption("chatRaid",L.raid,84)
    text(chat,14,120,178,L.messages,"GameFontHighlight")
    chatOption("chatResult",L.result,144,L.tipResult)
    chatOption("chatDeath",L.death,173,L.tipDeath)
    local refreshPeople=participantPage(f,body,db,content)
    f:SetScript("OnShow",function()
        refreshPeople()
        W.refreshEnabled()
    end)
    selectWheel(db.active)
    selectTab(tab or 1)
    f:Show()
end
