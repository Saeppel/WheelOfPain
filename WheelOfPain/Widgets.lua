local _, W = ...

local Widgets = {}
W.Widgets = Widgets

local LABEL_HEIGHT = 22
local BUTTON_HEIGHT = 26
local CHECKBOX_SIZE = 28
local INPUT_HEIGHT = 25
local CAPTION_INSET = 12

---Options pages measure positive offsets down from the top left.
---@generic T
---@param region T
---@param x number
---@param y number
---@param width number
---@param height number
---@return T
function Widgets.Place(region, x, y, width, height)
    region:SetPoint("TOPLEFT", x, -y)
    region:SetSize(width, height)
    return region
end

---@param font? string
---@return FontString
function Widgets.CreateLabel(parent, x, y, width, caption, font)
    local label = parent:CreateFontString(nil, "OVERLAY", font or "GameFontNormal")
    Widgets.Place(label, x, y, width, LABEL_HEIGHT)
    label:SetJustifyH("LEFT")
    label:SetWordWrap(false)
    label:SetText(caption)
    return label
end

---@param onClick function
---@return Button
function Widgets.CreateButton(parent, x, y, width, caption, onClick)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    Widgets.Place(button, x, y, width, BUTTON_HEIGHT)
    button:SetText(caption)
    button:SetScript("OnClick", onClick)
    return button
end

local function hideOwnedTooltip(owner)
    if GameTooltip:IsOwned(owner) then
        GameTooltip:Hide()
    end
end

---@param owner Frame
---@param title string
---@param body string
---@param hint? string
function Widgets.AttachTooltip(owner, title, body, hint)
    owner:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(title)
        GameTooltip:AddLine(body, 1, 1, 1, true)
        if hint then
            GameTooltip:AddLine(hint, 1, 0.82, 0.35, true)
        end
        GameTooltip:Show()
    end)
    owner:SetScript("OnLeave", hideOwnedTooltip)
    owner:SetScript("OnHide", hideOwnedTooltip)
end

---@param checkbox CheckButton
---@param disabledHint? string
function Widgets.AttachCheckboxTooltip(checkbox, title, body, disabledHint)
    local labelWidth = math.ceil(checkbox.Text:GetStringWidth())
    checkbox:SetHitRectInsets(0, -labelWidth, 0, 0)
    Widgets.AttachTooltip(checkbox, title, body)
    if not disabledHint then
        return
    end

    -- Disabled buttons may miss mouse events. The page toggles this overlay with the checkbox state.
    local hover = CreateFrame("Frame", nil, checkbox)
    Widgets.Place(hover, 0, 0, CHECKBOX_SIZE + labelWidth, CHECKBOX_SIZE)
    hover:EnableMouse(true)
    Widgets.AttachTooltip(hover, title, body, disabledHint)
    checkbox.disabledHover = hover
end

---@param onClick function
---@return CheckButton
function Widgets.CreateCheckbox(parent, x, y, caption, onClick)
    local checkbox = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    Widgets.Place(checkbox, x, y, CHECKBOX_SIZE, CHECKBOX_SIZE)
    checkbox.Text:SetText(caption)
    checkbox:SetScript("OnClick", onClick)
    return checkbox
end

---@return Frame
function Widgets.CreateGroup(parent, x, y, width, height, caption)
    local group = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    Widgets.Place(group, x, y, width, height)
    group:SetBackdrop({
        bgFile = "Interface/Buttons/WHITE8X8",
        edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
        edgeSize = 12,
    })
    group:SetBackdropColor(0.085, 0.065, 0.09, 0.96)
    group:SetBackdropBorderColor(0.65, 0.48, 0.26, 0.95)
    Widgets.CreateLabel(group, CAPTION_INSET, 4, width - 2 * CAPTION_INSET, caption)
    return group
end

local function clearFocus(input)
    input:ClearFocus()
end

---Refreshing an input from saved data must not mark the draft as edited.
---@param onUserEdit? fun(value: string)
---@return EditBox
function Widgets.CreateInput(parent, x, y, width, onUserEdit)
    local input = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
    Widgets.Place(input, x, y, width, INPUT_HEIGHT)
    input:SetAutoFocus(false)
    input:SetScript("OnEscapePressed", clearFocus)
    input:SetScript("OnEnterPressed", clearFocus)
    if onUserEdit then
        input:SetScript("OnTextChanged", function(self, isUserInput)
            if isUserInput then
                onUserEdit(self:GetText())
            end
        end)
    end
    return input
end
