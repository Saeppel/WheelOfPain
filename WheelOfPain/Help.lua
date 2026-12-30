local _, W = ...
local L = W.L

-- This acknowledgement deliberately stays in German in every client locale.
local thanks = table.concat({
    "|cffffd100Wer ist eigentlich schuld?|r",
    "Danke an Bonjwa und Matteo („Chef“) für die Inspiration durch Judge Mental. Meine Dungeon-Gruppe wird dir das vermutlich niemals verzeihen.",
    "www.twitch.tv/bonjwa",
    "Fun Fact: Das Rad ist vollständig konfigurierbar. Leider ist es nicht 1,50 breit."
}, "\n\n")

function W.helpPage(parent, place, text)
    local page = place(CreateFrame("Frame", nil, parent), 24, 101, 820, 684)
    local sections = {
        {L.firstSteps, L.guideStart},
        {L.wheelHelp, L.guideWheels},
        {L.special, L.guideSpecial},
        {L.roleHelp, L.guideRoles},
        {L.questions, L.guideFAQ},
        {L.commands, L.guideCommands},
        {L.about, string.format(L.credits, W.version) .. "\n\n" .. thanks}
    }

    local buttons = {}
    local expanded
    local description = page:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    description:SetWidth(766)
    description:SetJustifyH("LEFT")
    description:SetWordWrap(true)

    -- One open section keeps all seven headings within reach.
    local function toggleSection(index)
        if expanded == index then
            expanded = nil
        else
            expanded = index
        end
        local y = 8
        description:Hide()
        for i, button in ipairs(buttons) do
            local open = i == expanded
            button:ClearAllPoints()
            button:SetPoint("TOPLEFT", 0, -y)
            button.title:SetText((open and "–   " or "+   ") .. sections[i][1])
            button.highlight:SetShown(open)
            y = y + 44
            if open then
                description:ClearAllPoints()
                description:SetPoint("TOPLEFT", 27, -y - 10)
                description:SetText(sections[i][2])
                description:Show()
                y = y + description:GetStringHeight() + 28
            end
        end
    end

    for i = 1, #sections do
        local index = i
        local button = CreateFrame("Button", nil, page)
        button:SetSize(820, 39)
        button.title = text(button, 14, 8, 780, "")
        local background = place(button:CreateTexture(nil, "BACKGROUND"), 0, 0, 820, 39)
        background:SetColorTexture(.28, .23, .32, .35)
        button.highlight = place(button:CreateTexture(nil, "ARTWORK"), 0, 0, 3, 39)
        button.highlight:SetColorTexture(1, .79, .24, 1)
        button:SetHighlightTexture("Interface/QuestFrame/UI-QuestTitleHighlight")
        button:SetScript("OnClick", function() toggleSection(index) end)
        buttons[i] = button
    end
    toggleSection(1)
    return page
end
