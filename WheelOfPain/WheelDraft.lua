local _, W = ...

local WheelDraft = {}
W.WheelDraft = WheelDraft

local HUNDREDTHS_PER_PERCENT = 100

---@param percentage number
---@return string
function WheelDraft.FormatPercent(percentage)
    local formatted = string.format("%.2f", percentage):gsub("[.,]00$", "")
    return (formatted:gsub("[.,]", W.L.decimal))
end

---Keep invalid input distinct from an automatic chance (nil).
---Range and total checks belong to the wheel rules.
---@param input string
---@return number|false hundredths
function WheelDraft.ParsePercent(input)
    local whole, fraction = input:match("^(%d+)[.,](%d%d?)$")
    if not whole then
        whole = input:match("^(%d+)$")
    end
    if not whole or #whole > 3 then
        return false
    end

    local hundredths = tonumber(((fraction or "") .. "00"):sub(1, 2))
    return tonumber(whole) * HUNDREDTHS_PER_PERCENT + hundredths
end

---Wheel fields are scalars or flat tables. Copy each table so edits stay local.
---@param wheel table Prepared wheel or existing draft
---@return table draft
function WheelDraft.Copy(wheel)
    local draft = {}
    for field, value in pairs(wheel) do
        if type(value) == "table" then
            draft[field] = {}
            for key, item in pairs(value) do
                draft[field][key] = item
            end
        else
            draft[field] = value
        end
    end

    -- Preserve unfinished input when switching between unsaved wheels.
    draft.inputs = {}
    for key, chance in pairs(draft.chances) do
        local input = wheel.inputs and wheel.inputs[key]
        draft.inputs[key] = input or WheelDraft.FormatPercent(chance / HUNDREDTHS_PER_PERCENT)
    end
    return draft
end
