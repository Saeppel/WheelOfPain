local _,W=...
local L=W.L
function W.minimap(db)
    if not Minimap then return end
    local b=CreateFrame("Button","WheelOfPainMinimapButton",Minimap)
    b:SetSize(32,32)
    b:SetFrameLevel(Minimap:GetFrameLevel()+5)
    -- Keep the standard click area. The tracking ring artwork occupies
    -- the upper-left portion of its texture, not the entire rectangle.
    local background=b:CreateTexture(nil,"BACKGROUND")
    background:SetTexture(136467) -- UI-Minimap-Background
    background:SetSize(20,20)
    background:SetPoint("CENTER",-0.5,0.5)
    b.icon=b:CreateTexture(nil,"ARTWORK")
    b.icon:SetTexture("Interface\\AddOns\\WheelOfPain\\Icon")
    -- Let the outer edge of the artwork sit beneath the gold rim.
    b.icon:SetSize(22,22)
    b.icon:SetPoint("CENTER",-0.5,0.5)
    local ring=b:CreateTexture(nil,"OVERLAY")
    ring:SetTexture(136430) -- MiniMap-TrackingBorder
    ring:SetSize(51,51)
    ring:SetPoint("TOPLEFT",-0.5,-0.5)
    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    b:SetScript("OnClick",function(_,key)
        if key=="RightButton" then W.openHistory(db) else W.settings(db) end
    end)
    b:SetScript("OnEnter",function(self)
        GameTooltip:SetOwner(self,"ANCHOR_LEFT")
        GameTooltip:SetText("Wheel of Pain")
        GameTooltip:AddLine(L.leftClick,1,1,1)
        GameTooltip:AddLine(L.rightClick,1,1,1)
        GameTooltip:AddLine(L.drag,1,1,1)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave",function() GameTooltip:Hide() end)
    local function position()
        if b:GetParent()~=Minimap then return end
        local a=db.mapAngle or 3.8
        b:ClearAllPoints()
        b:SetPoint("CENTER",Minimap,"CENTER",math.cos(a)*Minimap:GetWidth()/2,math.sin(a)*Minimap:GetHeight()/2)
    end
    b:RegisterForDrag("LeftButton")
    b:SetScript("OnDragStart",function()
        if b:GetParent()~=Minimap then return end
        b:SetScript("OnUpdate",function()
            local x,y=GetCursorPosition()
            local cx,cy=Minimap:GetCenter()
            local scale=Minimap:GetEffectiveScale()
            db.mapAngle=math.atan2(y/scale-cy,x/scale-cx)
            position()
        end)
    end)
    b:SetScript("OnDragStop",function() b:SetScript("OnUpdate",nil) end)
    position()
end
