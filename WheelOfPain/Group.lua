local _, W = ...

local Group = {}
W.Group = Group

---Choose the active group channel, giving instance groups priority.
---@return string
function Group.GetChannel()
    if IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then
        return "INSTANCE_CHAT"
    end
    return IsInRaid() and "RAID" or "PARTY"
end

---Raid tokens already include the player. Party tokens do not.
---@return string[] units
function Group.GetUnits()
    local units = {}
    if IsInRaid() then
        for index = 1, GetNumGroupMembers() do
            units[index] = "raid" .. index
        end
    else
        units[1] = "player"
        for index = 1, GetNumSubgroupMembers() do
            units[index + 1] = "party" .. index
        end
    end
    return units
end

---Keep First-Surname keys stable for saved statistics and protocol 6.
---@param unit string
---@return string? key
function Group.GetUnitKey(unit)
    local firstName, surname = UnitFullName(unit)
    if not firstName then
        return nil
    end
    if not surname or surname == "" then
        surname = GetNormalizedRealmName()
    end
    return firstName .. "-" .. surname
end

---Normalize chat spelling only. The caller must still check group membership.
---@param sender string
---@return string key
function Group.GetSenderKey(sender)
    local fullName = sender:gsub("%-Forever$", "")
    local firstName, surname = fullName:match("^([^%s%-]+)[%s%-]([^%s%-]+)$")
    if firstName then
        return firstName .. "-" .. surname
    end
    if not sender:find("[%s%-]") then
        return sender .. "-" .. GetNormalizedRealmName()
    end
    return sender
end
