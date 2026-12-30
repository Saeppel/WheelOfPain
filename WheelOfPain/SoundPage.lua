local _, W = ...
local L = W.L
local place = W.Widgets.Place
local text = W.Widgets.CreateLabel
local button = W.Widgets.CreateButton
local check = W.Widgets.CreateCheckbox
local group = W.Widgets.CreateGroup

---@param content Frame
---@param db table
---@return Frame
function W.CreateSoundPage(content, db)
    local page=place(CreateFrame("Frame",nil,content),24,101,820,684)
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
