local _, W = ...
local L = W.L
local place = W.Widgets.Place
local text = W.Widgets.CreateLabel

local WINDOW_NAME = "WheelOfPainOptions"
local REFRESH_INTERVAL = 0.5
local SETTINGS, PARTICIPANTS, SOUNDS, HISTORY, AWARDS, HELP = 1, 2, 3, 4, 5, 6
local TAB_WIDTHS = { 118, 112, 83, 90, 118, 82 }
local window, selectTab, editor

local function createTab(parent, x, width, title, onClick)
    local tab = place(CreateFrame("Button", nil, parent), x, 60, width, 32)
    tab.title = title
    tab.fill = place(tab:CreateTexture(nil, "BACKGROUND"), 0, 0, width, 31)
    tab.bar = place(tab:CreateTexture(nil, "OVERLAY"), 0, 29, width, 3)
    tab.bar:SetColorTexture(1, 0.79, 0.24, 1)
    tab.caption = place(tab:CreateFontString(nil, "OVERLAY", "GameFontHighlight"), 0, 0, width, 29)
    tab:SetHighlightTexture("Interface/QuestFrame/UI-QuestTitleHighlight")
    tab:SetScript("OnClick", onClick)
    return tab
end

local function highlightTab(tabs, selectedIndex)
    for index, tab in ipairs(tabs) do
        local isSelected = index == selectedIndex
        tab.bar:SetShown(isSelected)
        tab.fill:SetColorTexture(0.52, 0.34, 0.11, isSelected and 0.55 or 0.12)
        tab.caption:SetText(isSelected and "|cffffd100" .. tab.title .. "|r" or tab.title)
    end
end

---History and achievements share one frame. Build it and Help only on first use.
local function createNavigation(content, settings, db)
    local participants, refresh, closeMenu = W.CreateParticipantPage(window, content, db)
    local sounds = W.CreateSoundPage(content, db)
    local records, help
    local tabs = {}
    local line = place(window:CreateTexture(nil, "ARTWORK"), 24, 91, 820, 1)
    line:SetColorTexture(0.65, 0.48, 0.26, 0.9)

    local function switch(index)
        closeMenu()
        settings:SetShown(index == SETTINGS)
        participants:SetShown(index == PARTICIPANTS)
        sounds:SetShown(index == SOUNDS)
        if index == HISTORY or index == AWARDS then
            local widgets = W.Widgets
            records = records or W.historyPage(content, db, place, text, widgets.CreateButton,
                widgets.CreateCheckbox, widgets.AttachCheckboxTooltip, widgets.CreateGroup)
            records.selectView(index == AWARDS)
        elseif records then
            records:Hide()
        end
        if index == HELP then
            help = help or W.helpPage(content, place, text)
            help:Show()
        elseif help then
            help:Hide()
        end
        highlightTab(tabs, index)
        refresh()
    end

    local x = 24
    local titles = { L.configTab, L.peopleTab, L.sounds, L.history, L.awards, L.help }
    for index, title in ipairs(titles) do
        local width = TAB_WIDTHS[index]
        tabs[index] = createTab(window, x, width, title, function()
            switch(index)
        end)
        x = x + width + 8
    end

    local elapsed = 0
    window:SetScript("OnUpdate", function(_, delta)
        elapsed = elapsed + delta
        if elapsed >= REFRESH_INTERVAL then
            elapsed = 0
            refresh()
        end
    end)
    window:SetScript("OnShow", function()
        closeMenu()
        refresh()
        W.refreshEnabled()
    end)
    return switch
end

local function registerWindowEvents()
    local isMinimized = false
    window:SetScript("OnHide", function()
        -- Escape bypasses the close button. Combat must never prompt for unsaved edits.
        editor.OnHide(isMinimized)
    end)
    window:RegisterEvent("PLAYER_REGEN_DISABLED")
    window:RegisterEvent("PLAYER_REGEN_ENABLED")
    window:SetScript("OnEvent", function(_, event)
        if event == "PLAYER_REGEN_DISABLED" and window:IsShown() then
            isMinimized = true
            window:StopMovingOrSizing()
            window:Hide()
        elseif event == "PLAYER_REGEN_ENABLED" and isMinimized then
            isMinimized = false
            window:Show()
        end
    end)
end

local function createWindow(db)
    window = W.panel(WINDOW_NAME, 870, 850)
    window:SetScale(math.min(1, UIParent:GetWidth() / 890, UIParent:GetHeight() / 870))
    table.insert(UISpecialFrames, WINDOW_NAME)
    local icon = place(window:CreateTexture(nil, "ARTWORK"), 23, 17, 36, 36)
    icon:SetTexture("Interface\\AddOns\\WheelOfPain\\Icon")
    text(window, 70, 23, 160, "Wheel of Pain", "GameFontNormalLarge")
    local close = CreateFrame("Button", nil, window, "UIPanelCloseButton")
    place(close, 823, 13, 34, 34)
    close:SetScript("OnClick", function()
        editor.RequestClose()
    end)

    local content = place(CreateFrame("Frame", nil, window), 0, 32, 870, 818)
    local settings = place(CreateFrame("Frame", nil, content), 0, 38, 870, 780)
    editor = W.CreateWheelEditor(window, settings, db)
    registerWindowEvents()
    selectTab = createNavigation(content, settings, db)
    editor.SelectWheel(db.active)
end

---An explicit tab opens the window. Without a tab the same command toggles it.
---@param db table
---@param tab? integer
function W.settings(db, tab)
    if UnitAffectingCombat("player") then
        return
    end
    if not window then
        createWindow(db)
        selectTab(tab or SETTINGS)
    elseif tab then
        selectTab(tab)
    elseif window:IsShown() then
        editor.RequestClose()
        return
    end
    window:Show()
end
