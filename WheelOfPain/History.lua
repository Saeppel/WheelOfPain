local _,W=...
local L=W.L
local window,refresh
local function day(c)
    return string.format("%04d-%02d-%02d",c.year,c.month,c.monthDay)
end

local function prune(db)
    local keep={}
    for _,h in ipairs(db.history) do
        if type(h)=="table" and h.day and (h.day==db.today or h.day==db.previous) then
            keep[#keep+1]=h
            if #keep>=db.limit then break end
        end
    end
    db.history=keep
end

function W.checkDay(db)
    local today=day(C_DateAndTime.GetCurrentCalendarTime())
    if today~=db.today then
        db.previous,db.today=db.today,today
        prune(db)
        if refresh then refresh() end
    end
end

-- Store counters per full character name, never the entire lifetime spin log.
local function player(totals,p)
    if not totals[p] then totals[p]={0,0,0,0,0,0} end
    return totals[p]
end

local function accumulate(totals,h,streak)
    if h.key==20 or h.key==21 then
        local k=h.key==20 and 4 or 5
        local t=player(totals,h.target)
        t[k]=t[k]+1
    end
    for _,p in ipairs(h.recipients or h.players or {}) do
        local t=player(totals,p)
        local lucky=h.lucky or h.lucky==nil and W.isLucky and W.isLucky(h.result or "")
        local k=lucky and 2 or 1
        t[k]=t[k]+1
        streak[p]=lucky and 0 or (streak[p] or 0)+1
        t[3]=math.max(t[3],streak[p])
    end
end

local function initStats(db)
    if db.allStats then return end
    db.allStats,db.lastStats={},{}
    local streak={}
    for i=#db.history,1,-1 do
        local h=db.history[i]
        if type(h)=="table" and h.target then accumulate(db.allStats,h,streak) end
    end
    for p in pairs(db.lastSession and db.lastSession.players or {}) do
        player(db.lastStats,p)[6]=1
        player(db.allStats,p)[6]=1
    end
    db.lastSession=nil
end

local function beginSession(db)
    db.currentStats={totals={},streak={},allStreak={},survivors={},members={}}
    return db.currentStats
end

function W.trackSession(db,active,dead,solo)
    local s=db.currentStats
    if s and active and s.solo~=solo then
        W.trackSession(db)
        s=nil
    end
    if not active or not db.recordHistory then
        if not s then return end
        for p in pairs(s.survivors) do
            player(s.totals,p)[6]=1
            local t=player(db.allStats,p)
            t[6]=t[6]+1
        end
        db.lastStats=s.totals
        db.currentStats=nil
        if refresh then refresh() end
        return
    end
    local changed=not s
    if not s then
        s=beginSession(db)
        s.solo=solo
        if not solo then for p in pairs(active) do s.survivors[p]=true end end
    end
    for p in pairs(active) do
        if not s.members[p] then
            s.members[p]=true
            player(s.totals,p)
            player(db.allStats,p)
            changed=true
        end
    end
    for p in pairs(s.survivors) do
        if not active[p] or dead[p] then s.survivors[p]=nil changed=true end
    end
    if changed and refresh and window:IsShown() then refresh() end
end

function W.resetStats(db,scope)
    if scope==1 and db.currentStats then
        db.currentStats.totals,db.currentStats.streak={},{}
    elseif scope==2 then db.lastStats={}
    elseif scope==3 then
        db.allStats={}
        if db.currentStats then db.currentStats.allStreak={} end
    end
    if refresh then refresh() end
end

function W.initHistory(db)
    initStats(db)
    db.limit=math.min(1000,math.max(1,math.floor(tonumber(db.limit) or 250)))
    W.checkDay(db)
    prune(db)
end

function W.clearHistory(db)
    db.history={}
    if refresh then refresh() end
end

function W.logSpin(db,w,target,result,final,players,key)
    W.checkDay(db)
    local c=C_DateAndTime.GetCurrentCalendarTime()
    local h={day=day(c),clock=string.format("%02d:%02d",c.hour,c.minute),
        wheel=w.name,target=target,result=result}
    h.key=key
    if final then
        h.lucky=W.isLucky and W.isLucky(result) or false
        h.recipients=target=="Alle" and players or {target}
        if not h.lucky then h.players=h.recipients end
    end
    local s=db.currentStats or beginSession(db)
    accumulate(s.totals,h,s.streak)
    accumulate(db.allStats,h,s.allStreak)
    table.insert(db.history,1,h)
    db.history[db.limit+1]=nil
    if refresh then refresh() end
end

function W.awardData(db,scope)
    local totals=scope==2 and db.lastStats or scope==3 and db.allStats or db.currentStats and db.currentStats.totals or {}
    local winners={}
    for k=1,6 do
        local names,best={},0
        if k~=3 and k~=6 then
            for _,t in pairs(totals) do best=math.max(best,t[k]) end
        end
        for p,t in pairs(totals) do
            local survivor=k==6 and (t[6]>0 or scope==1 and db.currentStats.survivors[p])
            if survivor or k==3 and t[3]>=3 or best>0 and t[k]==best then names[#names+1]=p end
        end
        table.sort(names,function(a,b)
            if totals[a][k]~=totals[b][k] then return totals[a][k]>totals[b][k] end
            return a<b
        end)
        winners[k]=names
    end
    return totals,winners
end

local function involves(h,p)
    if not p or h.target==p then return true end
    for _,name in ipairs(h.recipients or h.players or {}) do if name==p then return true end end
    return false
end

function W.historyRows(db,filter,rank,selected)
    local rows,counts={},{}
    for _,h in ipairs(db.history) do
        if not filter or filter==h.day then
            if rank then
                for _,p in ipairs(h.players or {}) do counts[p]=(counts[p] or 0)+1 end
            elseif involves(h,selected) then
                local y,m,d=h.day:match("^(%d+)%-(%d+)%-(%d+)$")
                local dateLabel=W.dateLabel(y,m,d)
                rows[#rows+1]={dateLabel.."  "..h.clock.."   •   "..W.targetLabel(h.target).."   •   "..h.wheel,h.result}
            end
        end
    end
    if rank then
        for p,n in pairs(counts) do rows[#rows+1]={p,n,player=p} end
        table.sort(rows,function(a,b)
            if a[2]==b[2] then return a[1]<b[1] end
            return a[2]>b[2]
        end)
        for i,r in ipairs(rows) do r[1]=i..".   "..r[1] r[2]=string.format(L.penalties,r[2]) end
    end
    return rows
end

function W.openHistory(db)
    W.settings(db,4)
end

function W.historyPage(parent,db,place,text,button,check,checkTip,group)
    local f=place(CreateFrame("Frame",nil,parent),24,101,820,684)
    window=f
    local history=place(CreateFrame("Frame",nil,f),0,0,820,684)
    local awards=place(CreateFrame("Frame",nil,f),0,0,820,684)
    local showingAwards=false
    local function fill(owner,x,y,w,h,gold)
        local bg=place(owner:CreateTexture(nil,"BACKGROUND"),x,y,w,h)
        if gold then bg:SetColorTexture(.83,.64,.27,.68)
        else bg:SetColorTexture(.34,.28,.39,.2) end
        return bg
    end
    local function tip(frame)
        frame:SetScript("OnEnter",function(b)
            if not b.tip then return end
            GameTooltip:SetOwner(b,"ANCHOR_RIGHT")
            GameTooltip:SetText(b.tip)
            for _,line in ipairs(b.details or {}) do GameTooltip:AddLine(line,1,1,1,true) end
            GameTooltip:Show()
        end)
        local function hide(b) if GameTooltip:IsOwned(b) then GameTooltip:Hide() end end
        frame:SetScript("OnLeave",hide)
        frame:SetScript("OnHide",hide)
    end
    local function colorName(p,short)
        local current=db.currentStats and db.currentStats.totals[p]
        local class=current and current.class or db.allStats[p] and db.allStats[p].class
            or db.lastStats[p] and db.lastStats[p].class
        if not class and p==W.myName() and UnitClass then class=select(2,UnitClass("player")) end
        local color=class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
        return "|c"..(color and color.colorStr or "ffffffff")..(short and p:match("^[^-]+") or p).."|r"
    end

    local mode,selected=1,nil
    local filters={}
    for i,s in ipairs({L.bothDays,L.today,L.previous}) do
        filters[i]=button(history,10+(i-1)*174,5,168,s,function()
            mode,selected=i,nil
            refresh(true)
        end)
    end
    fill(history,532,46,1,463,true)
    local function column(x,width,count,height,rank)
        local frame=place(CreateFrame("Frame",nil,history),x,43,width,472)
        local heading=text(frame,8,2,width-118,"","GameFontNormalLarge")
        local range=text(frame,width-106,2,104,"","GameFontHighlightSmall")
        local offset,data,rows=0,{},{}
        local function draw()
            offset=math.max(0,math.min(offset,#data-count))
            range:SetText(#data==0 and "" or string.format("%d–%d / %d",offset+1,math.min(offset+count,#data),#data))
            for i,r in ipairs(rows) do
                local item=data[offset+i]
                r:SetShown(item~=nil or i==1)
                r.player=item and item.player
                r.tip=item and item[1]
                r.details=item and {item[2],rank and L.filterPlayer or nil}
                r.first:SetText(item and item[1] or L.empty)
                r.second:SetText(item and item[2] or "")
                r.mark:SetShown(selected~=nil and r.player==selected)
            end
        end
        for i=1,count do
            local row=place(CreateFrame("Button",nil,frame),0,30+(i-1)*height,width,height)
            rows[i]=row
            if i%2==1 then fill(row,0,0,width,height) end
            row.mark=fill(row,0,0,3,height,true)
            row.first=text(row,8,rank and 4 or 0,rank and width-103 or width-16,"")
            row.second=text(row,rank and width-93 or 8,rank and 4 or 19,rank and 90 or width-16,"","GameFontHighlight")
            tip(row)
            if rank then
                row:SetHighlightTexture("Interface/QuestFrame/UI-QuestTitleHighlight")
                row:SetScript("OnClick",function(b)
                    if selected==b.player then selected=nil else selected=b.player end
                    refresh("filter")
                end)
            end
        end
        frame:EnableMouseWheel(true)
        frame:SetScript("OnMouseWheel",function(_,d) offset=offset-d draw() end)
        return function(items,reset)
            data=items
            if reset then offset=0 end
            heading:SetText(rank and L.ranking or selected and L.spins.." · "..selected or L.spins)
            draw()
        end
    end
    local spins=column(0,525,10,44,false)
    local ranking=column(540,280,14,31,true)
    local prefs=group(history,0,525,820,146,L.historyPrefs)
    local record=check(prefs,12,32,L.record,function(b) db.recordHistory=not not b:GetChecked() end)
    checkTip(record,L.record,L.tipHistory)
    local logout=check(prefs,323,32,L.clearLogout,function(b) db.sessionOnly=not not b:GetChecked() end)
    text(prefs,17,88,182,L.limit)
    local limit=place(CreateFrame("EditBox",nil,prefs,"InputBoxTemplate"),208,87,64,24)
    limit:SetAutoFocus(false)
    limit:SetNumeric(true)
    limit:SetMaxLetters(4)
    limit:SetNumber(db.limit)
    button(prefs,285,86,129,L.apply,function()
        db.limit=math.max(1,math.min(1000,limit:GetNumber()))
        limit:SetNumber(db.limit)
        limit:ClearFocus()
        prune(db)
        selected=nil
        refresh(true)
    end)
    local clear=button(prefs,575,86,220,L.clear,function(b)
        if b.confirm and b.confirm>GetTime() then
            selected=nil
            W.clearHistory(db)
            b.confirm=nil
            b:SetText(L.clear)
        else
            b.confirm=GetTime()+4
            b:SetText(L.confirmClear)
        end
    end)
    clear:SetScript("OnUpdate",function(b)
        if b.confirm and GetTime()>=b.confirm then b.confirm=nil b:SetText(L.clear) end
    end)

    local scopes={L.currentSession,L.previousSession,L.allTime}
    local titles={L.favorite,L.luckyTitle,L.badDay,L.traitor,L.destroyer,L.immortal}
    local icons={"INV_Misc_Coin_01","INV_Misc_Herb_11","Spell_Nature_Lightning","Ability_Rogue_Ambush","Spell_Shadow_DeathCoil","Spell_Holy_DivineIntervention"}
    local viewport=place(CreateFrame("ScrollFrame",nil,awards),0,0,820,615)
    local content=CreateFrame("Frame",nil,viewport)
    local heading=text(content,9,5,220,L.awards,"GameFontNormalLarge")
    local rowHeight=math.max(39,heading:GetStringHeight()+16)
    local middle=35+6*rowHeight
    local contentHeight=middle+112+6*rowHeight
    content:SetSize(820,contentHeight)
    viewport:SetScrollChild(content)
    local scroll=0
    viewport:EnableMouseWheel(true)
    viewport:SetScript("OnMouseWheel",function(_,d)
        scroll=math.max(0,math.min(contentHeight-615,scroll-d*rowHeight))
        viewport:SetVerticalScroll(scroll)
    end)
    local cells,values,resets={},{},{}
    local function scopeX(i) return 232+(i-1)*196 end
    for i,label in ipairs(scopes) do
        local x=scopeX(i)
        text(content,x+9,6,181,label)
        text(content,x+9,middle+52,181,label)
        fill(content,x,5,1,middle-5,true)
        fill(content,x,middle+50,1,6*rowHeight+31,true)
    end
    for k,title in ipairs(titles) do
        local y=35+(k-1)*rowHeight
        local lower=middle+81+(k-1)*rowHeight
        if k%2==1 then
            fill(content,0,y,820,rowHeight)
            fill(content,0,lower,820,rowHeight)
        end
        local name,condition=title:match("^(.-) · (.+)$")
        local badge=place(CreateFrame("Button",nil,content),0,y,231,rowHeight)
        local icon=place(badge:CreateTexture(nil,"ARTWORK"),9,6,26,26)
        icon:SetTexture("Interface\\Icons\\"..icons[k])
        text(badge,44,8,183,name or title)
        badge.tip=name or title
        badge.details={condition,k==6 and L.liveHint or nil}
        tip(badge)
        text(content,10,lower+8,218,L["stat"..k],"GameFontHighlight")
        cells[k],values[k]={},{}
        for i=1,3 do
            local x=scopeX(i)+3
            local cell=place(CreateFrame("Button",nil,content),x,y,188,rowHeight)
            cell.caption=text(cell,6,8,180,"","GameFontHighlight")
            tip(cell)
            cells[k][i]=cell
            values[k][i]=text(content,x+6,lower+8,178,"","GameFontHighlight")
        end
    end
    text(content,9,middle+14,220,L.personalStats,"GameFontNormalLarge")
    text(content,10,contentHeight-23,798,L.liveHint,"GameFontHighlightSmall")
    local chosen=W.myName()
    local players,first,choices={},1,{}
    local curtain=CreateFrame("Button",nil,awards)
    curtain:SetAllPoints(awards)
    curtain:SetFrameLevel(awards:GetFrameLevel()+12)
    curtain:SetScript("OnClick",function() curtain:Hide() end)
    curtain:Hide()
    local menu=group(curtain,232,middle+42,386,240,"")
    local function drawList()
        first=math.max(1,math.min(first,#players-7))
        for i,b in ipairs(choices) do
            b.player=players[first+i-1]
            b:SetShown(b.player~=nil)
            if b.player then b.caption:SetText(colorName(b.player)) end
        end
        menu:SetSize(386,16+28*math.min(8,#players))
    end
    local selector=button(content,232,middle+12,386,"",function()
        first=1
        for i,p in ipairs(players) do if p==chosen then first=i break end end
        drawList()
        menu:ClearAllPoints()
        menu:SetPoint("TOPLEFT",curtain,"TOPLEFT",232,-math.min(368,middle+42-scroll))
        curtain:Show()
    end)
    local arrow=place(selector:CreateTexture(nil,"OVERLAY"),358,1,24,24)
    arrow:SetTexture("Interface/ChatFrame/UI-ChatIcon-ScrollDown-Up")
    for i=1,8 do
        local b=place(CreateFrame("Button",nil,menu),6,8+28*(i-1),374,28)
        choices[i]=b
        b.caption=text(b,6,3,356,"","GameFontHighlight")
        b:SetHighlightTexture("Interface/QuestFrame/UI-QuestTitleHighlight")
        b:SetScript("OnClick",function(self)
            chosen=self.player
            curtain:Hide()
            refresh()
        end)
    end
    menu:EnableMouseWheel(true)
    menu:SetScript("OnMouseWheel",function(_,d) first=first-d drawList() end)
    local warning=text(awards,8,655,804,"")
    local pending,expires
    local function cancel()
        warning:SetText("")
        pending,expires=nil,nil
        for _,b in ipairs(resets) do b:SetText(L.resetShort) end
    end
    for i,label in ipairs(scopes) do
        local scope=i
        resets[i]=button(awards,scopeX(i)+4,622,184,L.resetShort,function(b)
            if pending==scope and expires>GetTime() then
                cancel()
                W.resetStats(db,scope)
            else
                cancel()
                pending,expires=scope,GetTime()+5
                warning:SetText(string.format(L.confirmScope,scopes[scope]))
                b:SetText(L.confirmClear)
            end
        end)
    end
    awards:SetScript("OnUpdate",function() if pending and GetTime()>=expires then cancel() end end)
    local function renderAwards()
        local known={[W.myName()]=true}
        local data={}
        for i=1,3 do
            local totals,winners=W.awardData(db,i)
            data[i]=totals
            for p in pairs(totals) do known[p]=true end
            for k,names in ipairs(winners) do
                local cell=cells[k][i]
                local p=names[1]
                local details={}
                for j,name in ipairs(names) do
                    local score=k==6 and i~=3 and "" or " ("..totals[name][k]..")"
                    details[j]=colorName(name)..score
                end
                cell.tip=titles[k]
                cell.details=details
                local score=p and (k~=6 or i==3) and " ("..totals[p][k]..")" or ""
                local extra=#names>1 and " +"..(#names-1) or ""
                cell.caption:SetText(p and colorName(p,true)..score..extra or "–")
            end
        end
        players={}
        for p in pairs(known) do players[#players+1]=p end
        table.sort(players)
        if not known[chosen] then chosen=W.myName() end
        selector:SetText(colorName(chosen))
        if curtain:IsShown() then drawList() end
        for k,row in ipairs(values) do
            for i,v in ipairs(row) do
                local t=data[i][chosen]
                v:SetText(t and not (k==6 and i==1) and tostring(t[k]) or "–")
            end
        end
    end
    refresh=function(reset)
        if showingAwards then renderAwards() return end
        local filter=mode==2 and db.today or mode==3 and (db.previous or "") or nil
        local ranks=W.historyRows(db,filter,true)
        if selected then
            local found=false
            for _,r in ipairs(ranks) do if selected==r.player then found=true break end end
            if not found then selected=nil end
        end
        for i,b in ipairs(filters) do b:SetEnabled(i~=mode) end
        record:SetChecked(db.recordHistory)
        logout:SetChecked(db.sessionOnly)
        spins(W.historyRows(db,filter,false,selected),reset)
        ranking(ranks,reset==true)
    end
    local function closeMenus()
        cancel()
        curtain:Hide()
        clear.confirm=nil
        clear:SetText(L.clear)
        limit:ClearFocus()
    end
    f:SetScript("OnHide",closeMenus)
    f:SetScript("OnShow",function() refresh() end)
    function f.selectView(show)
        closeMenus()
        showingAwards=show
        history:SetShown(not show)
        awards:SetShown(show)
        W.checkDay(db)
        refresh()
        f:Show()
    end
    return f
end
