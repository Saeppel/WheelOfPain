local _,W=...
local L=W.L
function W.movable(f)
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function(self) self:StartMoving() end)
    f:SetScript("OnDragStop",function(self) self:StopMovingOrSizing() end)
end
function W.panel(name,width,height)
    local f=CreateFrame("Frame",name,UIParent,"BackdropTemplate")
    f:SetSize(width,height)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetBackdrop({bgFile="Interface/Buttons/WHITE8X8",edgeFile="Interface/DialogFrame/UI-DialogBox-Gold-Border",
        edgeSize=28,insets={left=5,right=5,top=5,bottom=5}})
    f:SetBackdropColor(.045,.035,.055,.97)
    W.movable(f)
    f:Hide()
    return f
end
local function label(f,s,y)
    local l=f:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
    l:SetPoint("TOP",0,-y)
    l:SetText(s)
    return l
end
local wheel=W.panel("WheelOfPainSpin",552,534)
local picker,buttons,choices,choose,page,expires
local pageSize=7
local function showPage(n)
    local pages=math.ceil(#choices/pageSize)
    page=math.max(1,math.min(pages,n))
    for i,b in ipairs(buttons) do
        local p=choices[(page-1)*pageSize+i]
        b:SetShown(p~=nil)
        if p then b:SetText(p) end
    end
    picker.prev:SetShown(pages>1)
    picker.nextPage:SetShown(pages>1)
    picker.prev:SetEnabled(page>1)
    picker.nextPage:SetEnabled(page<pages)
    picker.counter:SetText(pages>1 and string.format(L.passPage,page,pages) or "")
end
function W.hidePass()
    if picker then picker:Hide() end
    choices,choose=nil,nil
end
function W.showPass(players,deadline,callback)
    if not picker then
        picker=W.panel("WheelOfPainPass",366,365)
        picker:SetFrameStrata("FULLSCREEN_DIALOG")
        picker:SetClampedToScreen(true)
        label(picker,L.choosePass,22)
        picker.timer=label(picker,"",49)
        local function button(x,y,width,s,fn)
            local b=CreateFrame("Button",nil,picker,"UIPanelButtonTemplate")
            b:SetSize(width,28)
            b:SetPoint("TOP",x,-y)
            b:SetText(s)
            b:SetScript("OnClick",fn)
            return b
        end
        buttons={}
        for i=1,pageSize do
            buttons[i]=button(0,77+(i-1)*32,318,"",function()
                local p=choices[(page-1)*pageSize+i]
                if p then choose(p) end
            end)
        end
        picker.prev=button(-103,308,110,L.back,function() showPage(page-1) end)
        picker.nextPage=button(103,308,110,L.next,function() showPage(page+1) end)
        picker.counter=label(picker,"",313)
        picker:SetScript("OnUpdate",function()
            local remaining=math.ceil(expires-GetTime())
            if remaining<=0 then W.hidePass() return end
            picker.timer:SetText(string.format(L.passTimeout,remaining))
        end)
    end
    choices,choose,expires=players,callback,deadline
    picker:SetHeight(99+32*math.min(#players,pageSize)+(#players>pageSize and 42 or 0))
    showPage(1)
    picker:Show()
    picker:Raise()
end
local radius,cy,samples=192,26,720
-- Angles run clockwise from twelve o'clock.
local pointer=.75
wheel:SetFrameStrata("FULLSCREEN_DIALOG")
function W.stop()
    wheel:SetScript("OnUpdate",nil)
    wheel:Hide()
end
local title=label(wheel,"",24)
title:SetWidth(426)
title:SetWordWrap(false)
local close=CreateFrame("Button",nil,wheel,"UIPanelCloseButton")
close:SetPoint("TOPRIGHT",-12,-12)
close:SetScript("OnClick",function() W.dismissWheel() end)
local dismiss=CreateFrame("Button",nil,wheel,"UIPanelButtonTemplate")
dismiss:SetSize(200,28)
dismiss:SetPoint("BOTTOM",0,20)
dismiss:SetScript("OnClick",function() W.dismissWheel() end)
local result=label(wheel,"",440)
result:SetWidth(504)
local rays,marks={},{}
local colors={{.49,.09,.07},{.07,.26,.30},{.30,.13,.43},{.11,.29,.16},{.48,.26,.04}}
W.wheelColors=colors
local tau=2*math.pi
-- Fit a radial label between the hub and rim. Narrow sectors need extra
-- clearance at the inner end, particularly for two lines.
local function layout(mark,s,share)
    if share<=0 then mark:Hide() return 0 end
    local slope=math.tan(math.pi*math.min(.49,share))
    local distance
    local function fits(value)
        mark:SetText(value)
        local w,h=mark:GetStringWidth(),mark:GetStringHeight()
        local inner=math.max(40,(h/2+3)/slope)
        local outer=radius-9
        distance=(inner+outer)/2
        return w<=outer-inner,w
    end
    mark:Show()
    mark:SetRotation(0)
    if fits(s) then return distance end
    local best,width,first=nil,math.huge,""
    for split in s:gmatch("()%s+") do
        local part=s:sub(1,split-1)
        local value=part.."\n"..s:sub(split+1)
        local ok,w=fits(value)
        if ok and w<width then best,width=value,w end
        if fits(part.."\n…") then first=part end
    end
    if best then fits(best) return distance end
    local rest=s:sub(#first+1):gsub("^%s+","")
    local prefix=first~="" and first.."\n" or ""
    while #rest>0 do
        if fits(prefix..rest.."…") then return distance end
        rest=rest:gsub("[^\128-\191][\128-\191]*$","")
    end
    while #first>0 do
        if fits(first.."…") then return distance end
        first=first:gsub("[^\128-\191][\128-\191]*$","")
    end
    mark:Hide()
    return distance
end
local function build()
    for i=1,samples do
        local angle=tau*i/samples
        local l=wheel:CreateLine(nil,"ARTWORK")
        l:SetThickness(2.6)
        l:SetStartPoint("CENTER",0,cy)
        l:SetEndPoint("CENTER",radius*math.sin(angle),cy+radius*math.cos(angle))
        rays[i]=l
    end
    for i=1,21 do
        marks[i]=wheel:CreateFontString(nil,"OVERLAY","GameFontHighlight")
        marks[i]:SetShadowColor(0,0,0,1)
        marks[i]:SetShadowOffset(1,-1)
        marks[i]:SetJustifyH("CENTER")
        marks[i]:SetJustifyV("MIDDLE")
        marks[i]:SetWordWrap(false)
    end
    -- Fixed gold arrowhead pointing into the left edge of the disc.
    for y=-11,11 do
        local line=wheel:CreateLine(nil,"OVERLAY")
        line:SetThickness(1.6)
        line:SetStartPoint("CENTER",-radius-21,cy+y)
        line:SetEndPoint("CENTER",-radius+4-2*math.abs(y),cy+y)
        local light=1-math.abs(y)/22
        line:SetColorTexture(1,.82*light,.34*light,1)
    end
    local hub=wheel:CreateTexture(nil,"OVERLAY")
    hub:SetTexture("Interface\\AddOns\\WheelOfPain\\Icon")
    hub:SetSize(68,68)
    hub:SetPoint("CENTER",0,cy)
end
function W.animate(target,a,index,start,preview,key,own,countdown)
    if not rays[1] then build() end
    dismiss:SetText(L.close)
    title:SetText("Wheel of Pain  ·  "..W.targetLabel(target))
    local centers,distances={},{}
    for i,m in ipairs(marks) do
        local left=a.ends[i-1] or 0
        local right=a.ends[i] or 0
        centers[i]=(left+right)/(2*a.total)
        if i<=#a then distances[i]=layout(m,a[i],(right-left)/a.total)
        else m:Hide() end
    end
    local finish=5+pointer-centers[index]
    -- Decide which end points outwards once, keeping the labels upright
    -- at rest without flipping them during the spin.
    local rotations={}
    for i=1,#a do
        local finalAngle=tau*((finish+centers[i])%1)
        rotations[i]=(math.pi-finalAngle)%math.pi-math.pi/2
    end
    local prev,lastSecond,started,previousField
    wheel:SetScript("OnUpdate",function(f)
        local t=GetTime()-start
        if not started and t>=0 and t<W.spinSeconds then
            started=true
            W.sound("start")
        end
        if not preview and t>=W.spinSeconds then
            local remaining=math.ceil(W.spinSeconds+W.resultSeconds-t)
            if remaining<=0 then W.stop() return end
            if remaining~=lastSecond then
                dismiss:SetText(string.format(L.countdown,remaining))
                lastSecond=remaining
            end
        end
        local p=math.min(1,math.max(0,t/W.spinSeconds))
        local turn=finish*(1-(1-p)^3)
        local step=math.floor(turn*samples+.5)
        if countdown and t<0 then result:SetText(string.format(L.startsIn,math.ceil(-t))) end
        if countdown and started and prev==0 and step==0 then prev=nil end
        if prev==step and p<1 then return end
        if prev=="done" then return end
        prev=p==1 and "done" or step
        local function field(x)
            local ticket=((x-turn)%1)*a.total
            for i,edge in ipairs(a.ends) do if ticket<edge then return i end end
            return index
        end
        for i,l in ipairs(rays) do
            local k=field(i/samples)
            if k~=field((i-1)/samples) then l:SetColorTexture(.9,.68,.3,1)
            else
                local c=colors[(k-1)%5+1]
                l:SetColorTexture(c[1],c[2],c[3],1)
            end
        end
        for i=1,#a do
            local angle=tau*(turn+centers[i])
            marks[i]:ClearAllPoints()
            local distance=distances[i]
            marks[i]:SetPoint("CENTER",distance*math.sin(angle),cy+distance*math.cos(angle))
            marks[i]:SetRotation((rotations[i]+tau*(finish-turn))%tau)
        end
        local k=field(pointer)
        if p==1 then W.resultSound(a[index],key,own)
        elseif p>0 and previousField and previousField~=k then W.sound("tick") end
        previousField=k
        if not countdown or t>=0 then result:SetText(a[k]) end
        if preview and p==1 then f:SetScript("OnUpdate",nil) end
    end)
    wheel:Show()
end

