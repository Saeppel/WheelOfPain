local _, W = ...
local L=W.L
W.spinSeconds=6
W.resultSeconds=10
W.special = {L.reroll, L.pass, L.all}
function W.ensureWheels(db)
    if db.wheels and next(db.wheels) then return end
    db.active = 1
    db.wheels = {
        {name=L.adventure, entries={L.pushups, L.joke, L.whisper, L.song}, flags={}},
        {name=L.shameWheel, entries={L.shameIntro, L.shameSpeech, L.shameVoice, L.shameBoast, L.shameDance}, flags={}},
        {name=L.dungeonWheel, entries={L.dungeonGuide, L.dungeonPraise, L.dungeonNews, L.dungeonMotto, L.dungeonBoss},
            flags={}, none=false, party=true, raid=false}
    }
end

function W.defaults()
    local db = {wait=true, none=true, party=true, raid=true, history={}}
    W.ensureWheels(db)
    return db
end

W.options={"none","party","raid","wait"}
function W.prepare(w,db)
    w.chances=w.chances or {}
    for _,key in ipairs(W.options) do
        if w[key]==nil then w[key]=not db or db[key]~=false end
    end
    return w
end

-- Normal entries use keys 1..18. Special keys stay fixed when toggled.
function W.keys(w)
    local keys={}
    for i=1,#w.entries do keys[i]=i end
    for i=1,3 do if w.flags[i] then keys[#keys+1]=18+i end end
    return keys
end

-- Store hundredths of a percent. Multiply by the number of automatic
-- fields so even repeating fractions have identical integer ticket counts.
function W.distribution(w)
    local keys=W.keys(w)
    local fixed,auto=0,0
    local chances=w.chances or {}
    for _,key in ipairs(keys) do
        local n=chances[key]
        if n==nil then auto=auto+1
        elseif type(n)~="number" or n<0 or n>10000 or n%1~=0 then
            return nil,L.invalidChance
        else fixed=fixed+n end
    end
    if fixed>10000 then return nil,L.over end
    if auto==0 and fixed~=10000 then return nil,L.sum end
    local weights,regular={},0
    for _,key in ipairs(keys) do
        weights[key]=chances[key] and chances[key]*math.max(1,auto) or 10000-fixed
        if key<=18 then regular=regular+weights[key] end
    end
    if regular==0 then return nil,L.positive end
    return weights,10000*math.max(1,auto),auto
end

function W.encode(w,forSpin)
    local bits = ""
    for i=1,3 do bits = bits .. (w.flags[i] and "1" or "0") end
    for _,k in ipairs(W.options) do bits=bits..(w[k]==false and "0" or "1") end
    local values={}
    for i,key in ipairs(W.keys(w)) do values[i]=tostring((w.chances or {})[key] or "-") end
    -- Older clients can still display the spin. The leader requests a choice separately.
    local version=w.manualPass and not forSpin and "WOP3;" or "WOP2;"
    return version..bits..";"..table.concat(values,",")..";"..w.name..";"..table.concat(w.entries,";")
end

-- Lua 5.1 has no utf8 library. Validate after reassembling all fragments.
local function validText(s)
    local i=1
    while i<=#s do
        local b=s:byte(i)
        local size=1
        if b>=128 then
            if b<194 or b>244 then return false end
            size=b<224 and 2 or b<240 and 3 or 4
            for j=i+1,i+size-1 do
                local c=s:byte(j)
                if not c or c<128 or c>191 then return false end
            end
            local second=s:byte(i+1)
            if (b==224 and second<160) or (b==237 and second>=160)
                or (b==240 and second<144) or (b==244 and second>=144)
                or (b==194 and second<160) then return false end
        end
        i=i+size
    end
    return true
end

function W.validWheelName(name)
    return type(name)=="string" and #name<=48 and name:find("%S") and not name:find("[;|%c]") and validText(name)
end

function W.decode(s)
    if type(s)~="string" or #s>1800 or s:find("[|%c]") or not validText(s) then return end
    local bits,values,name,body=s:match("^WOP[23];([01]+);([%d,%-]+);([^;]+);(.+)$")
    if bits then
        if #bits~=7 then return end
    else
        bits,name,body=s:match("^WOP1;([01][01][01]);([^;]+);(.+)$")
    end
    if not bits or not W.validWheelName(name) then return end
    local w = {name=name,entries={},flags={},chances={},manualPass=s:sub(1,5)=="WOP3;"}
    for i=1,3 do w.flags[i]=bits:sub(i,i)=="1" end
    for v in (body..";"):gmatch("(.-);") do
        if #v>80 or not v:find("%S") or #w.entries>=18 then return end
        table.insert(w.entries,v)
    end
    if values then
        for i,k in ipairs(W.options) do w[k]=bits:sub(i+3,i+3)=="1" end
        local keys=W.keys(w)
        local count=0
        for v in (values..","):gmatch("(.-),") do
            count=count+1
            if not keys[count] then return end
            if v~="-" then
                if #v>5 or not v:match("^%d+$") then return end
                w.chances[keys[count]]=tonumber(v)
            end
        end
        if count~=#keys or not W.distribution(w) then return end
    end
    return w
end

function W.fields(w,follow)
    local a = {}
    for _,v in ipairs(w.entries) do table.insert(a,v) end
    if not follow then
        for i,v in ipairs(W.special) do
            if w.flags[i] then table.insert(a,v) end
        end
    end
    local weights=W.distribution(w)
    local keys=W.keys(w)
    a.ends={}
    a.total=0
    for i=1,#a do
        a.total=a.total+weights[keys[i]]
        a.ends[i]=a.total
    end
    return a
end

function W.draw(w,target,players,follow,random)
    local a = W.fields(w,follow)
    local ticket=random(a.total)
    local index=1
    while ticket>a.ends[index] do index=index+1 end
    local action = 0
    local n = #w.entries
    if index>n then
        for i=1,3 do
            if w.flags[i] then
                n=n+1
                if n==index then action=i end
            end
        end
    end
    local nextTarget
    if action>0 then
        nextTarget=target
        if action==2 then
            local others={}
            for _,p in ipairs(players) do
                if p~=target then table.insert(others,p) end
            end
            if #others>0 and not w.manualPass then nextTarget=others[random(#others)] end
        elseif action==3 then nextTarget="Alle" end
    end
    return a,index,nextTarget,action
end

function W.observe(state,id,dead,enabled,target)
    if dead and state.alive[id] and enabled then
        table.insert(state.queue,{target=target})
    end
    state.alive[id]=not dead
end

function W.take(state,wait,combat)
    if #state.queue>0 and not (wait and combat) then return table.remove(state.queue,1) end
end
