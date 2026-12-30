local _,W=...
local L=W.L
W.soundEvents={"join","enter","leave","ready","master","death","start","tick","result","own","lucky","pass","again","all"}
W.channels={"SFX","Master","Music","Ambience","Dialog"}
W.packs={}
-- Packs are registered locally by addon code, never by imported wheels or chat.
function W.addPack(id,label,folder)
    W.packs[#W.packs+1]={id=id,label=label,folder=folder}
end
W.addPack("Forge",L.forge,"Interface\\AddOns\\WheelOfPain\\Sounds\\Forge\\")
W.addPack("Arcane",L.arcane,"Interface\\AddOns\\WheelOfPain\\Sounds\\Arcane\\")
local settings,handles,last={}, {}, {}
function W.initSounds(db)
    if type(db.sounds)~="table" then db.sounds={} end
    settings=db.sounds
    if settings.volume~=25 and settings.volume~=50 and settings.volume~=75 then settings.volume=100 end
    if settings.enabled==nil then settings.enabled=true end
    for _,key in ipairs(W.soundEvents) do
        if settings[key]==nil then settings[key]=key~="leave" and key~="master" end
    end
    local pack,channel=W.packs[1],W.channels[1]
    for _,p in ipairs(W.packs) do if p.id==settings.pack then pack=p end end
    for _,c in ipairs(W.channels) do if c==settings.channel then channel=c end end
    settings.pack,settings.channel=pack.id,channel
    last={}
    return settings
end
function W.silence(key)
    for k,h in pairs(handles) do
        if not key or k==key then
            if StopSound then StopSound(h) end
            handles[k]=nil
        end
    end
end
function W.sound(key,preview)
    if not PlaySoundFile or not settings.enabled or (not preview and not settings[key]) then return end
    local now=GetTime()
    if not preview and now<(last[key] or 0) then return end
    if preview then W.silence() end
    for _,p in ipairs(W.packs) do
        if p.id==settings.pack then
            local folder=settings.volume==100 and "" or settings.volume.."\\"
            local ok,h=PlaySoundFile(p.folder..folder..key..".ogg",settings.channel)
            if ok then
                handles[key]=h
                last[key]=now+(key=="tick" and .045 or .35)
                return true
            end
            return
        end
    end
end
local specials={[19]="again",[20]="pass",[21]="all"}
function W.isLucky(label)
    local normalized=label:lower():gsub("[%s%p]","")
    return normalized=="glückgehabt" or normalized=="lucky" or normalized=="yougotlucky"
        or normalized=="luckyyou" or normalized=="gotlucky"
end
function W.resultSound(label,key,own)
    local special=specials[key]
    if not special and W.isLucky(label) then special="lucky" end
    if special and W.sound(special) then return end
    if not special and own and W.sound("own") then return end
    W.sound("result")
end
