local _, W = ...
local L = W.L
local WheelDraft = W.WheelDraft

local place = W.Widgets.Place
local text = W.Widgets.CreateLabel
local button = W.Widgets.CreateButton
local tooltip = W.Widgets.AttachTooltip
local checkTip = W.Widgets.AttachCheckboxTooltip
local check = W.Widgets.CreateCheckbox
local group = W.Widgets.CreateGroup
local edit = W.Widgets.CreateInput

---Keep unsaved wheels alive while the settings window is hidden or another tab is selected.
---@param window Frame
---@param body Frame
---@param db table
---@return table editor
function W.CreateWheelEditor(window, body, db)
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
                d.inputs[k]=WheelDraft.FormatPercent(n/100)
            else
                d.chances[k],d.inputs[k]=nil,nil
            end
            changed()
            render()
        end)
        tooltip(r.manual,L.manual,L.tipManual)
        r.value=edit(right,462,y,72,function(s)
            d.inputs[r.key]=s
            d.chances[r.key]=WheelDraft.ParsePercent(s)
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
                r.auto:SetText(weights and (WheelDraft.FormatPercent(100*weights[r.key]/total)) or "–")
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
        drafts[j]=drafts[j] or WheelDraft.Copy(db.wheels[j])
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
        drafts[j]=WheelDraft.Copy(W.prepare({name=title,entries={""},flags={}}))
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
    local overlay=CreateFrame("Frame",nil,window)
    overlay:SetAllPoints(window)
    overlay:SetFrameLevel(window:GetFrameLevel()+20)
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
    local target, isClosing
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
                row[3]:SetText(WheelDraft.FormatPercent(100*(a.ends[i]-(a.ends[i-1] or 0))/a.total).." %")
            end
        end
        menu:Hide() confirm:Hide() discard:Hide()
        chart:Show() overlay:Show()
    end)
    discard:SetPoint("CENTER")
    text(discard,23,17,444,L.changes,"GameFontNormalLarge")
    text(discard,23,53,608,L.closePrompt,"GameFontHighlight")
    button(discard,22,93,180,L.keepEditing,function()
        isClosing=false
        overlay:Hide()
    end)
    button(discard,416,93,214,L.discardClose,function()
        drafts,dirty={},{}
        first=1
        selectWheel(db.active)
        isClosing=false
        window:Hide()
    end)
    button(discard,212,93,194,L.saveClose,function()
        -- Validate every pending wheel before committing any of them.
        local pending={}
        for j=1,count() do
            if dirty[j] then
                local w,reason=validatedWheel(drafts[j])
                if not w then
                    isClosing=false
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
        isClosing=false
        refreshList()
        window:Hide()
    end)
    local function requestClose()
        if not next(dirty) then window:Hide() return end
        isClosing=true
        menu:Hide()
        confirm:Hide()
        discard:Show()
        overlay:Show()
    end
    overlay:SetScript("OnMouseDown",function()
        isClosing=false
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
    startButton=button(window,630,21,172,L.start,function() start(pos) end)
    local startItem=button(menu,12,105,166,L.start,function() start(target) end)
    local duplicate=button(menu,12,136,166,L.duplicate,function()
        overlay:Hide()
        if not target then return end
        local source=drafts[target] or db.wheels[target]
        local j=count()+1
        local clone=WheelDraft.Copy(source)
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
    local solo=check(window,478,20,L.solo,function(c)
        db.solo=not not c:GetChecked()
    end)
    checkTip(solo,L.solo,L.tipSolo)
    local enabled=check(window,238,20,L.enabled,function(c)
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
        local scale=window:GetEffectiveScale()
        menu:ClearAllPoints()
        menu:SetPoint("TOPLEFT",window,"TOPLEFT",x/scale-window:GetLeft(),y/scale-window:GetTop())
        confirm:Hide()
        menu:Show()
        overlay:Show()
    end
    overlay:Hide()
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

    local function onHide(isMinimized)
        overlay:Hide()
        if isMinimized or not next(dirty) then
            isClosing = false
            return
        end

        window:Show()
        if isClosing then
            isClosing = false
        else
            requestClose()
        end
    end

    return {
        RequestClose = requestClose,
        OnHide = onHide,
        SelectWheel = selectWheel,
    }
end
