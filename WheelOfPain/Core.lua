local _, W = ...
local L=W.L
local frame=CreateFrame("Frame")
local db, leader, incoming, busy, elapsed
local pendingResult,localTest
local pass,offer
local function resetPass()
    if offer and offer.open then W.hidePass() end
    pass,offer=nil,nil
end
-- Version the wire protocol independently of the wheel export format.
local prefix="WoPain1"
local rates, recent, nextReply = {},{},{}
local function allowed(sender,now)
    local bucket=rates[sender]
    if not bucket or now>=bucket.untilTime then
        bucket={untilTime=now+2,count=0}
        rates[sender]=bucket
    end
    bucket.count=bucket.count+1
    return bucket.count<=24
end
local state={alive={},queue={}}
local serial=0
local seen, nextHello = {},0
local groupLeader,groupChannel,participants
local version="0.9.15"
W.version = version
local remoteWheel, lastWheel
local lobby,previousMaster
local roles,paused,versions,active={},{},{},{}
local delegated,automatic,localPause
local bootstrap
local shields,legacy,confirmed={},{},{}
local remoteQueue,lastQueue,pulse,nextPulse={},nil,nil,0
local function protected(p)
    return (shields[p] or 0)>GetTime()
end
local requestDelay=120
local requests,requestAfter,noticeAfter={},0,0
local function resetSession()
    remoteWheel, lastWheel = nil, nil
    shields,legacy,confirmed={},{},{}
    remoteQueue,lastQueue,pulse,nextPulse={},nil,nil,0
    requests,requestAfter,noticeAfter={},0,0
    lobby,previousMaster=nil,nil
    bootstrap=nil
    roles,paused,versions,active={},{},{},{}
    delegated,automatic,localPause=nil,nil,false
end
local readyAt,readyMaster
local function resetReady()
    readyAt,readyMaster=nil,nil
end
local function reportReady(now)
    if participants<2 then resetReady() return end
    if readyMaster==leader then return end
    -- Let the group answer the initial JOIN before listing the participants.
    if not readyAt then readyAt=now+1 return end
    if now<readyAt then return end
    local names={}
    for p in pairs(active) do
        if p~=leader then names[#names+1]=p end
    end
    table.sort(names)
    readyAt,readyMaster=nil,leader
    print(string.format(L.groupReady,participants,leader))
    for i=1,#names,6 do
        print(table.concat(names,", ",i,math.min(i+5,#names)))
    end
end
local function channelForGroup()
    return IsInGroup(LE_PARTY_CATEGORY_INSTANCE) and "INSTANCE_CHAT" or (IsInRaid() and "RAID" or "PARTY")
end
local function announce(join)
    if join then bootstrap={untilTime=GetTime()+1,replies={}} end
    local msg=join and (UnitIsGroupLeader("player") and "QUERY6" or "JOIN6") or "HELLO6"
    C_ChatInfo.SendAddonMessage(prefix,msg..":"..version..":"..(localPause and "P" or "A"),groupChannel)
    if join or nextHello~=0 then nextHello=GetTime()+20 end
end
local function name(unit)
    local n,r=UnitFullName(unit)
    if n then return n.."-"..((r and r~="") and r or GetNormalizedRealmName()) end
end
function W.myName() return name("player") end
local function roster()
    local units={}
    if IsInRaid() then
        for i=1,GetNumGroupMembers() do table.insert(units,"raid"..i) end
    else
        units={"player"}
        for i=1,GetNumSubgroupMembers() do table.insert(units,"party"..i) end
    end
    local channel=IsInGroup() and channelForGroup() or nil
    if channel~=groupChannel then
        resetReady()
        if not channel or not groupChannel then resetSession() end
        groupChannel=channel
        if not channel then seen={} end
        nextHello,nextReply=0,{}
    end
    local me=name("player")
    local online,present={},{}
    groupLeader=nil
    for _,u in ipairs(units) do
        local p=name(u)
        if p then present[p]=true end
        if p and UnitIsConnected(u) then online[p]=true end
        if UnitIsGroupLeader(u) then groupLeader=p end
    end
    for p in pairs(roles) do if not present[p] then roles[p]=nil end end
    participants,active=0,{}
    for p,expiry in pairs(seen) do
        if not channel or p==me or not online[p] or expiry<=GetTime() then
            seen[p],paused[p],versions[p]=nil,nil,nil
        end
    end
    if me then paused[me]=localPause end
    automatic=nil
    for p in pairs(online) do
        if (p==me and not db.paused or seen[p]) and not paused[p] and not roles[p] then
            active[p]=true
            participants=participants+1
            if not automatic or p<automatic then automatic=p end
        end
    end
    if active[groupLeader] then automatic=groupLeader end
    if not active[delegated] then delegated=nil end
    local master=delegated or automatic
    if master~=leader then
        remoteWheel, lastWheel = nil, nil
        remoteQueue,lastQueue,pulse,nextPulse,confirmed={},nil,nil,0,{}
        requests={}
        resetReady()
        resetPass()
        pendingResult=nil
        leader=master
        state={alive={},queue={}}
        incoming=nil
    end
    return units,online
end
local function applyRole(action,p)
    if action~="M" then
        if requests[p] then requests[p].pending=false end
        if p==name("player") and action~="X" then requestAfter=0 end
    end
    if action=="M" then
        if not active[p] then return end
        delegated=p
    else
        roles[p]=action~="A" and action or nil
        if roles[p] then
            for i=#state.queue,1,-1 do
                if state.queue[i].target==p then table.remove(state.queue,i) end
            end
            if pendingResult and pendingResult.target==p then pendingResult=nil end
            if pass and pass.owner==p then resetPass() end
        end
        if p==name("player") and (action=="X" or action=="S") then
            resetPass()
        end
        if p==name("player") and action=="X" then
            W.stop()
            busy,incoming=nil,nil
        end
    end
    roster()
end
-- Index a snapshot against the same sorted WoW roster on both clients.
local function snapshotKeys(online,joining)
    local keys,relay={},nil
    for p in pairs(online) do
        keys[#keys+1]=p
        if p~=joining and (seen[p] or p==name("player")) and
            (not relay or p==groupLeader or (relay~=groupLeader and p<relay)) then relay=p end
    end
    table.sort(keys)
    local hash=0
    for c in table.concat(keys,";"):gmatch(".") do hash=(hash*31+c:byte())%2147483647 end
    return keys,relay,tostring(hash)
end
local function syncRoster(joining,online)
    if not delegated and not next(roles) then return end
    local keys,relay,hash=snapshotKeys(online,joining)
    if relay~=name("player") then return end
    local flags,index,to={},0,0
    for i,p in ipairs(keys) do
        if p==joining then to=i end
        if p==delegated then index=i end
        flags[i]=roles[p] or "A"
    end
    C_ChatInfo.SendAddonMessage(prefix,table.concat({"SYNC6",hash,to,index,table.concat(flags)},":"),groupChannel)
end
local function restoreRoster(online)
    local keys,relay,hash=snapshotKeys(online,name("player"))
    local msg=bootstrap.replies[relay]
    bootstrap=nil
    if not msg then return end
    local id,to,index,flags=msg:match("^SYNC6:(%d+):(%d+):(%d+):([ASX]+)$")
    if id~=hash or keys[tonumber(to)]~=name("player") or #flags~=#keys then return end
    for i,p in ipairs(keys) do
        local flag=flags:sub(i,i)
        roles[p]=flag~="A" and flag or nil
    end
    delegated=keys[tonumber(index)]
    roster()
end
local function announceChat(channel,message)
    if db.paused or not IsInGroup() or participants<2 or leader~=name("player")
        or channel~=channelForGroup() then return end
    if IsInRaid() then
        if not db.chatRaid then return end
    elseif not db.chatParty then return end
    local send=C_ChatInfo.SendChatMessage or SendChatMessage
    if send then send("[WheelOfPain] "..message,channel) end
end
local function show(target,a,index,start,test,w,players,preview,countdown,grace)
    busy=start+W.spinSeconds+W.resultSeconds
    localTest=test
    local key=W.keys(w)[index]
    local me=name("player")
    local own=target==me
    if target=="Alle" then
        for _,p in ipairs(players or {}) do if p==me then own=true end end
    end
    W.animate(target,a,index,start,preview,key,own,countdown)
    if not test and index<=#w.entries and grace and grace>0 and not W.isLucky(a[index]) then
        for _,p in ipairs(target=="Alle" and players or {target}) do
            shields[p]=start+W.spinSeconds+grace
        end
    end
    if not test and db.recordHistory then
        W.logSpin(db,w,target,a[index],index<=#w.entries,players,key)
    end
end
function W.dismissWheel()
    W.stop()
    -- Closing a participant's window must not change the group's schedule.
    if localTest then busy=nil end
end
local function validRecipient(p,owner,online)
    return p~=owner and online[p] and active[p] and not protected(p)
end
local function askPlayer(id,deadline,online)
    local me=name("player")
    local choices={}
    for p in pairs(online) do
        if validRecipient(p,me,online) then choices[#choices+1]=p end
    end
    if #choices==0 then return end
    table.sort(choices)
    offer={id=id,open=true,expires=deadline}
    W.showPass(choices,deadline,function(p)
        if not offer or offer.id~=id or GetTime()>=deadline then return end
        local _,present=roster()
        if not offer or not validRecipient(p,me,present) then return end
        if me==leader then
            if pass and pass.id==id then pass.selected=p end
        else
            C_ChatInfo.SendAddonMessage(prefix,"PICK6:"..id..":"..p,channelForGroup())
        end
        W.hidePass()
        offer=nil
    end)
end
local function processPass(now,online,eligible,players)
    if now<pass.at then return end
    if not pass.deadline then
        pass.deadline=now+15
        if eligible[pass.owner] and #players>1 then
            if pass.owner==leader then
                askPlayer(pass.id,pass.deadline,online)
            else
                C_ChatInfo.SendAddonMessage(prefix,"ASK6:"..pass.id,channelForGroup())
            end
        end
    end
    local target=pass.selected
    if target and not eligible[target] then target=nil end
    if not target and now<pass.deadline and eligible[pass.owner] and #players>1 then return end
    if not target then
        local others={}
        for _,p in ipairs(players) do
            if p~=pass.owner then others[#others+1]=p end
        end
        target=#others>0 and others[math.random(#others)] or pass.owner
    end
    if eligible[target] then
        table.insert(state.queue,1,{target=target,follow=true,wheel=pass.wheel})
    end
    resetPass()
end
-- Forever returns first name and surname separately. Keep the existing
-- First-Surname keys for saved stats and all protocol messages.
local function rosterSender(sender)
    local full = sender:gsub("%-Forever$", "")
    local first, last = full:match("^([^%s%-]+)[%s%-]([^%s%-]+)$")
    if first then
        return first.."-"..last
    elseif not sender:find("[%s%-]") then
        return sender.."-"..GetNormalizedRealmName()
    end
    return sender
end
local function receive(channel,sender,msg)
    if db.paused or channel~=channelForGroup() or type(msg)~="string" or #msg>240
        or type(sender)~="string" or #sender>100 then return end
    sender=rosterSender(sender)
    local now,me=GetTime(),name("player")
    if sender==me or not allowed(sender,now) then return end
    local _,online=roster()
    if not groupChannel or not online[sender] then return end
    if msg=="BYE6" then
        seen[sender],paused[sender],versions[sender]=nil,nil,nil
        if not next(seen) then resetReady() end
        if sender==leader then incoming=nil resetPass() end
        return
    end
    local kind,protocol,ver,mode=msg:match("^(%u+)(%d+):(%d+%.%d+%.%d+):([AP])$")
    if kind and protocol~="6" and (kind=="HELLO" or kind=="JOIN" or kind=="QUERY") and #msg<40 then
        if not seen[sender] then
            if not legacy[sender] then print(string.format(L.oldVersion,sender,ver)) end
            legacy[sender]={version=ver,untilTime=now+60}
        end
        return
    end
    if msg=="JOIN4" or msg=="HELLO4" or msg=="QUERY4" then
        if not seen[sender] then
            if not legacy[sender] then print(string.format(L.oldVersion,sender,"< 0.9.8")) end
            legacy[sender]={version="< 0.9.8",untilTime=now+60}
        end
        return
    end
    if #msg<40 and ((kind=="QUERY" and sender==groupLeader) or kind=="HELLO" or kind=="JOIN") then
        if not seen[sender] and not readyMaster then readyAt=nil end
        seen[sender]=now+60
        legacy[sender]=nil
        versions[sender],paused[sender]=ver,mode=="P"
        roster()
        if kind~="HELLO" and now>=(nextReply[sender] or 0) then
            nextReply[sender]=now+5
            if leader==me then lastQueue=nil end
            announce(false)
            syncRoster(sender,online)
        end
        return
    end
    if msg:sub(1,6)=="SYNC6:" then
        if bootstrap and now<=bootstrap.untilTime and seen[sender] then
            local keys=snapshotKeys(online,me)
            local to=msg:match("^SYNC6:%d+:(%d+):")
            if to and keys[tonumber(to)]==me then bootstrap.replies[sender]=msg end
        end
        return
    end
    if pulse and msg=="ACK6:"..pulse and active[sender] then
        confirmed[sender]=now+35
        return
    end
    if msg=="REJOIN6" then
        if me~=leader or roles[sender]~="X" or not seen[sender] or paused[sender] then return end
        if requests[sender] and now<requests[sender].expires then return end
        requests[sender]={pending=true,expires=now+requestDelay}
        if now>=noticeAfter then
            print(string.format(L.requestNotice,sender))
            noticeAfter=now+10
        end
        return
    end
    if sender==leader then
        local action,p=msg:match("^ROLE6:([ASXM]):(.+)$")
        if action and online[p] and (p==me or seen[p]) and p~=sender then
            bootstrap=nil
            applyRole(action,p)
            return
        end
    end
    if paused[me] or roles[me]=="X" then return end
    if pass and pass.deadline and sender==pass.owner and me==leader and active[sender]
        and not pass.selected and now<pass.deadline then
        local id,p=msg:match("^PICK6:(%d+):(.+)$")
        if id==pass.id and validRecipient(p,sender,online) then pass.selected=p end
    end
    if sender~=leader then return end
    local enabledZones, wheelName = msg:match("^WHEEL6:([01][01][01]):(.+)$")
    if enabledZones then
        if W.validWheelName(wheelName) then
            remoteWheel = {
                name = wheelName, expires = now + 40,
                none = enabledZones:sub(1,1) == "1",
                party = enabledZones:sub(2,2) == "1",
                raid = enabledZones:sub(3,3) == "1"
            }
        end
        return
    end
    local token,hash,indices=msg:match("^QUEUE6:(%d+):(%d+):([%d,]*)$")
    if token and #token<=12 then
        local keys,_,signature=snapshotKeys(online)
        if signature~=hash then return end
        local list={}
        for n in indices:gmatch("%d+") do
            local p=tonumber(n)==0 and "Alle" or keys[tonumber(n)]
            if not p or #list>=40 then return end
            list[#list+1]=p
        end
        remoteQueue=list
        if pulse~=token and now>=nextPulse then
            pulse,nextPulse=token,now+5
            confirmed[leader]=now+35
            C_ChatInfo.SendAddonMessage(prefix,"ACK6:"..token,groupChannel)
        end
        return
    end
    if msg=="DIED6" and participants>=2 then W.sound("death") return end
    if offer and not offer.open and now<offer.expires and msg=="ASK6:"..offer.id then
        askPlayer(offer.id,now+15,online)
        return
    end
    if not localTest and now<(busy or 0)-1 then return end
    local id,num,total,part=msg:match("^SPIN6:(%d+):(%d+):(%d+):(.+)$")
    if not id or #id>24 or #part>190 or #num>2 or #total>2 then return end
    local key=sender..":"..id
    if recent[key] then return end
    num,total=tonumber(num),tonumber(total)
    if total>12 or num<1 or num>total then return end
    if incoming and now>=incoming.expires then incoming=nil end
    if not incoming then incoming={id=id,total=total,expires=now+5,parts={}} end
    if incoming.id~=id or incoming.total~=total or incoming.parts[num] then return end
    incoming.parts[num]=part
    for i=1,total do if not incoming.parts[i] then return end end
    local data=table.concat(incoming.parts,"",1,total)
    incoming=nil
    local t,target,pick,follow,code=data:match("^(%d+);([^;]+);(%d+);([01]);(.+)$")
    if not t or target:find("[|%c]") or #target>100 or #pick>2 then return end
    if target=="Alle" then
        if follow~="1" then return end
    elseif not active[target] then
        return
    end
    local countdown,grace,recipients,payload=code:match("^G([01]),(%d+),([%d:]*);(.+)$")
    grace=tonumber(grace) or 0
    if grace>300 then return end
    local w=W.decode(payload or code)
    local offset=tonumber(t)-GetServerTime()
    if not w or offset>4 or offset< -5 or (not localTest and now+offset<(busy or 0)) then return end
    local a=W.fields(w,follow=="1")
    if not a[tonumber(pick)] or a.ends[tonumber(pick)]==(a.ends[tonumber(pick)-1] or 0) then return end
    recent[key]=now+30
    local players={}
    if target=="Alle" then
        if recipients and recipients~="" then
            local keys,_,signature=snapshotKeys(online)
            local id,bits=recipients:match("^(%d+):([01]+)$")
            if id~=signature or #bits~=#keys then return end
            for i,p in ipairs(keys) do if bits:sub(i,i)=="1" and active[p] then players[#players+1]=p end end
        else
            for p in pairs(online) do if active[p] then table.insert(players,p) end end
        end
    end
    resetPass()
    if target==me and follow=="0" and W.keys(w)[tonumber(pick)]==20 then
        offer={id=id,expires=now+offset+W.spinSeconds+5}
    end
    show(target,a,tonumber(pick),now+offset,false,w,players,nil,countdown=="1",grace)
end
local function spin(job,players,test)
    local w=job.wheel or db.wheels[db.active]
    local a,index,nextTarget,action=W.draw(w,job.target,players,job.follow,math.random)
    local delay=db.countdown and 3 or 0
    local grace=db.protection or 0
    if test then return show(job.target,a,index,GetTime()+delay,true,w,nil,job.preview,db.countdown) end
    if job.solo then
        if nextTarget then
            table.insert(state.queue,1,{target=job.target,follow=true,wheel=w,solo=true})
        end
        return show(job.target,a,index,GetTime()+delay,false,w,players,nil,db.countdown,grace)
    end
    local manual=w.manualPass and action==2
    if nextTarget and not manual then
        table.insert(state.queue,1,{target=nextTarget,follow=true,wheel=w})
    end
    delay=math.max(2,delay)
    local t=GetServerTime()+delay
    local recipients=""
    if job.target=="Alle" then
        local _,online=roster()
        local keys,_,hash=snapshotKeys(online)
        local bits={}
        for i,p in ipairs(keys) do bits[i]=active[p] and not protected(p) and "1" or "0" end
        recipients=hash..":"..table.concat(bits)
    end
    local data=table.concat({t,job.target,index,job.follow and 1 or 0,
        "G"..(db.countdown and 1 or 0)..","..grace..","..recipients,W.encode(w,true)},";")
    serial=serial+1
    local id=tostring(t)..serial
    local channel=channelForGroup()
    local count=math.ceil(#data/190)
    for i=1,count do
        C_ChatInfo.SendAddonMessage(prefix,"SPIN6:"..id..":"..i..":"..count..":"..data:sub((i-1)*190+1,i*190),channel)
    end
    local start=GetTime()+delay
    if manual then
        pass={id=id,owner=job.target,at=start+W.spinSeconds,wheel=w}
    end
    if db.chatResult then
        pendingResult={at=start+W.spinSeconds,channel=channel,target=job.target,
            message=W.targetLabel(job.target).." – "..a[index]}
    end
    show(job.target,a,index,start,false,w,players,nil,db.countdown,grace)
end
function W.startWheel(w,preview,target)
    if db.paused then return L.disabled end
    roster()
    local me=name("player")
    if not preview and IsInGroup() and leader~=me then return L.leaderOnly end
    if not preview and participants>=2 and protected(target or me) then return L.shielded end
    if pass or offer or GetTime()<(busy or 0) or #state.queue>0 then return L.busy end
    if target and (not active[target] or participants<2) then return L.unavailable end
    local job={target=target or me,wheel=w}
    if preview or participants<2 then
        job.preview=preview
        spin(job,{},true)
        return L.preview,true
    end
    table.insert(state.queue,job)
    return string.format(L.queued,job.target),true
end
function W.participantInfo()
    local units,online=roster()
    local rows,me={},name("player")
    for _,u in ipairs(units) do
        local p=name(u)
        if p then
            local connected=online[p] and (p==me or seen[p])
            local pending=leader==me and roles[p]=="X" and requests[p] and requests[p].pending
                and GetTime()<requests[p].expires
            local status=db.paused and "inactive" or legacy[p] and "incompatible" or not connected and "noLink" or pending and "requested"
                or roles[p]=="X" and "excluded" or paused[p] and "resting"
                or roles[p]=="S" and "watcher" or "active"
            local color=UnitClass and RAID_CLASS_COLORS and RAID_CLASS_COLORS[select(2,UnitClass(u))]
            local actions={}
            if connected and groupChannel and not db.paused then
                if p==me then actions[1]=localPause and "resumeMe" or "pauseMe" end
                if p==me and roles[p]=="X" and leader and not localPause and GetTime()>=requestAfter then
                    actions[#actions+1]="rejoin"
                end
                if leader==me then
                    if active[p] and not protected(p) and participants>=2 then actions[#actions+1]="spinFor" end
                    if p~=me then
                        if active[p] then actions[#actions+1]="M" end
                        if roles[p] then actions[#actions+1]="A" end
                        if pending then actions[#actions+1]="decline" end
                        if not roles[p] then actions[#actions+1]="S" end
                        if roles[p]~="X" then actions[#actions+1]="X" end
                    end
                end
            end
            rows[#rows+1]={name=p,color=color and color.colorStr,actions=actions,status=status,
                synced=active[p] and (p==me and (me==leader or (confirmed[leader] or 0)>GetTime()) or (confirmed[p] or 0)>GetTime()),
                remaining=math.max(0,math.ceil((shields[p] or 0)-GetTime())),
                role=p==leader and "master" or roles[p]=="S" and "watcher"
                    or connected and roles[p]~="X" and "member" or nil,
                version=p==me and version or versions[p] or legacy[p] and legacy[p].version or "-"}
        end
    end
    table.sort(rows,function(a,b)
        if a.name==leader or b.name==leader then return a.name==leader and b.name~=leader end
        return a.name<b.name
    end)
    local summary=db.paused and L.inactive or roles[me]=="X" and L.excluded or localPause and L.resting
        or participants>=2 and string.format(L.readyCount,participants,#rows)
        or db.solo and leader==me and L.solo or L.waitingGroup
    if groupChannel and leader and roles[me]=="X" and not localPause and not db.paused then
        return rows,summary,me,math.max(0,math.ceil(requestAfter-GetTime()))
    end
    return rows,summary
end
function W.manage(action,p)
    local allowedAction=false
    for _,row in ipairs(W.participantInfo()) do
        if row.name==p then
            for _,a in ipairs(row.actions) do if action==a then allowedAction=true end end
        end
    end
    if not allowedAction then return L.unavailable end
    if action=="rejoin" then
        requestAfter=GetTime()+requestDelay
        C_ChatInfo.SendAddonMessage(prefix,"REJOIN6",groupChannel)
        return nil,true
    elseif action=="decline" then
        requests[p].pending=false
        return nil,true
    end
    if action=="spinFor" then return W.startWheel(db.wheels[db.active],false,p) end
    if action=="pauseMe" or action=="resumeMe" then
        localPause=action=="pauseMe"
        if localPause then W.stop() busy,incoming=nil,nil resetPass() end
        resetReady()
        roster()
        announce(false)
    else
        if action=="M" and (pass or pendingResult or #state.queue>0 or GetTime()<(busy or 0)) then return L.busy end
        bootstrap=nil
        applyRole(action,p)
        C_ChatInfo.SendAddonMessage(prefix,"ROLE6:"..action..":"..p,groupChannel)
    end
    return nil,true
end
function W.queueInfo()
    local mine=leader==name("player")
    local list={}
    if mine then
        for i,job in ipairs(state.queue) do list[i]=job.target end
    elseif leader and not localPause and roles[name("player")]~="X" then list=remoteQueue end
    return list,mine,state.queue[1]
end
-- The editor always shows local wheels. Only the leader knows the group wheel.
function W.statusDetails()
    local me = name("player")
    local mine = leader == me
    local _, zone = IsInInstance()
    local wheel = mine and db.wheels[db.active] or remoteWheel
    if not mine and wheel and wheel.expires < GetTime() then wheel = nil end
    local role = mine and L.master or L.member
    local state, color = L.active, "77ff88"
    if db.paused or roles[me] == "X" or localPause then
        state = db.paused and L.inactive or roles[me] == "X" and L.excluded or L.resting
        return state, "ff9977", nil, nil, nil
    elseif roles[me] == "S" then
        role = L.watcher
        state, color = L.spectatorStatus, "80cfff"
    elseif participants < 2 and not (db.solo and mine) then
        state, color = L.waitingGroup, "ffcc44"
    elseif wheel and not wheel[zone] then
        state, color = L.zoneOff, "ffcc44"
    elseif participants < 2 then
        state, color = L.solo, "80cfff"
    elseif not mine and (confirmed[leader] or 0) <= GetTime() then
        state, color = L.syncWait, "ffcc44"
    end
    local queue = W.queueInfo()
    if #queue > 0 then
        state = state.." · "..string.format(L.pendingCount, #queue)
    end
    return state, color, role, leader, wheel and wheel.name
end

function W.skip(expected)
    roster()
    if db.paused or leader~=name("player") then return L.leaderOnly end
    if not expected or expected~=state.queue[1] then return L.unavailable end
    table.remove(state.queue,1)
    return string.format(L.skipped,W.targetLabel(expected.target))
end
local function broadcastQueue(now,online)
    if participants<2 or not groupChannel then lastQueue=nil return end
    -- Optional protocol 6 extension. Older clients ignore this display-only message.
    local wheel = db.wheels[db.active]
    local info = (wheel.none and "1" or "0")..(wheel.party and "1" or "0")..(wheel.raid and "1" or "0")..":"..wheel.name
    if info ~= lastWheel or now >= nextPulse or not lastQueue then
        C_ChatInfo.SendAddonMessage(prefix, "WHEEL6:"..info, groupChannel)
        lastWheel = info
    end
    if lastQueue and #state.queue==0 and lastQueue:sub(-1)==":" and now<nextPulse then return end
    local keys,_,hash=snapshotKeys(online)
    local byName,ids={Alle=0},{}
    for i,p in ipairs(keys) do byName[p]=i end
    for i=1,math.min(40,#state.queue) do ids[i]=byName[state.queue[i].target] or 0 end
    local data=hash..":"..table.concat(ids,",")
    if now>=nextPulse or not pulse then
        pulse,nextPulse=tostring(GetServerTime()),now+15
    elseif data==lastQueue then return end
    lastQueue=data
    C_ChatInfo.SendAddonMessage(prefix,"QUEUE6:"..pulse..":"..data,groupChannel)
end
local function lobbySounds()
    local me=name("player")
    if not groupChannel or localPause or roles[me]=="X" then
        lobby,previousMaster=nil,nil
        return
    end
    if bootstrap then return end
    local count=0
    for p in pairs(active) do if p~=me then count=count+1 end end
    if not lobby then
        if count>0 then W.sound("join") end
    elseif participants>=2 and lobby.total<2 and W.sound("ready") then
        -- One cue is enough when a new participant also activates the lobby.
    elseif previousMaster and leader and leader~=previousMaster and W.sound("master") then
        -- Prefer the handoff cue when a master leaves.
    elseif count>lobby.count then W.sound("enter")
    elseif count<lobby.count then W.sound("leave") end
    lobby,previousMaster={count=count,total=participants},leader
end
local function scan()
    local now=GetTime()
    if incoming and now>=incoming.expires then incoming=nil end
    for k,b in pairs(rates) do if b.untilTime<=now then rates[k]=nil end end
    for k,t in pairs(recent) do if t<=now then recent[k]=nil end end
    for k,t in pairs(nextReply) do if t<=now then nextReply[k]=nil end end
    for k,r in pairs(requests) do if r.expires<=now then requests[k]=nil end end
    if db.paused then return end
    local units,online=roster()
    for p,v in pairs(legacy) do if not online[p] or v.untilTime<=now then legacy[p]=nil end end
    if groupChannel and now>=nextHello then announce(nextHello==0) end
    if bootstrap and now>=bootstrap.untilTime then restoreRoster(online) end
    local dead={}
    if not bootstrap and participants>=2 and active[name("player")] then
        for _,u in ipairs(units) do
            local p=name(u)
            if active[p] and not UnitIsFeignDeath(u) and UnitIsDeadOrGhost(u) then dead[p]=true end
        end
        W.trackSession(db,active,dead)
    elseif not bootstrap and db.solo and participants==1 and active[name("player")] then
        W.trackSession(db,active,dead,true)
    elseif not bootstrap then W.trackSession(db) end
    if db.recordHistory and db.currentStats and UnitClass then
        for _,unit in ipairs(units) do
            local p=name(unit)
            local t=db.currentStats.totals[p]
            local all=db.allStats[p]
            if active[p] and (t and not t.class or all and not all.class) then
                local _,class=UnitClass(unit)
                if t then t.class=class end
                if all then all.class=class end
            end
        end
    end
    lobbySounds()
    if not leader then return end
    if not localPause and roles[name("player")]~="X" then reportReady(now) end
    if offer and now>=offer.expires then
        if offer.open then W.hidePass() end
        offer=nil
    end
    if leader~=name("player") then return end
    local solo=participants<2
    if pass and not active[pass.owner] then resetPass() end
    if pendingResult and pendingResult.target~="Alle" and not active[pendingResult.target] then pendingResult=nil end
    if solo then
        pendingResult=nil
        if pass then resetPass() end
    end
    if pendingResult and now>=pendingResult.at then
        local result=pendingResult
        pendingResult=nil
        if db.chatResult then announceChat(result.channel,result.message) end
    end
    local eligible={}
    local _,zone=IsInInstance()
    local wheel=db.wheels[db.active]
    local combat,players=false,{}
    for _,u in ipairs(units) do
        local id,p=UnitGUID(u),name(u)
        if id and active[p] and not protected(p) then
            eligible[p]=true
            table.insert(players,p)
            if UnitAffectingCombat(u) then combat=true end
            if not UnitIsFeignDeath(u) then
                local previous=#state.queue
                W.observe(state,id,UnitIsDeadOrGhost(u),wheel[zone] and (not solo or db.solo),p)
                if #state.queue>previous then
                    state.queue[#state.queue].solo=solo
                    W.sound("death")
                    if not solo then C_ChatInfo.SendAddonMessage(prefix,"DIED6",groupChannel) end
                    if db.chatDeath and not solo then
                        announceChat(channelForGroup(),string.format(L.died,p))
                    end
                end
            end
        elseif id then state.alive[id]=nil end
    end
    for i=#state.queue,1,-1 do
        local job=state.queue[i]
        if (job.target~="Alle" and not eligible[job.target]) or (job.target=="Alle" and #players==0)
            or (job.solo and (not solo or not db.solo)) or (solo and not job.solo) then
            table.remove(state.queue,i)
        end
    end
    if pass then
        processPass(now,online,eligible,players)
        if pass then broadcastQueue(now,online) return end
    end
    if not localTest and GetTime()<(busy or 0) then broadcastQueue(now,online) return end
    local queued=state.queue[1]
    local job=W.take(state,((queued and queued.wheel) or wheel).wait,combat)
    if job then spin(job,players) end
    broadcastQueue(now,online)
end

function W.setEnabled(enabled)
    local pause=not enabled
    if pause~=(db.paused==true) then
        if pause then
            W.trackSession(db)
            W.silence()
            roster()
            if groupChannel then C_ChatInfo.SendAddonMessage(prefix,"BYE6",groupChannel) end
            W.stop()
            resetPass()
            pendingResult,busy,localTest=nil,nil,nil
        end
        db.paused=pause
        resetSession()
        leader,incoming,groupChannel=nil,nil,nil
        resetReady()
        seen,state={},{alive={},queue={}}
    end
    if W.refreshEnabled then W.refreshEnabled() end
    print(pause and L.off or L.on)
end

frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent",function()
    WheelOfPainDB=WheelOfPainDB or W.defaults()
    db=WheelOfPainDB
    db.history = db.history or {}
    W.ensureWheels(db)
    if db.protection~=30 and db.protection~=60 and db.protection~=120 and db.protection~=300 then db.protection=0 end
    W.initSounds(db)
    if db.recordHistory==nil then db.recordHistory=true end
    for _,key in ipairs({"chatParty","chatRaid","chatResult"}) do
        if db[key]==nil then db[key]=true end
    end
    for _,w in ipairs(db.wheels) do W.prepare(w,db) end
    W.initHistory(db)
    W.minimap(db)
    C_ChatInfo.RegisterAddonMessagePrefix(prefix)
    frame:RegisterEvent("CHAT_MSG_ADDON")
    frame:RegisterEvent("PLAYER_LOGOUT")
    frame:SetScript("OnEvent",function(_,event,key,msg,channel,sender)
        if event=="PLAYER_LOGOUT" then
            W.trackSession(db)
            if db.sessionOnly then db.history={} end
            return
        end
        if key==prefix then receive(channel,sender,msg) end
    end)
    elapsed=0
    local nextDayCheck=0
    frame:SetScript("OnUpdate",function(_,dt)
        if GetTime()>=nextDayCheck then
            nextDayCheck=GetTime()+15
            W.checkDay(db)
        end
        elapsed=elapsed+dt
        if elapsed>=0.2 then elapsed=0 scan() end
    end)
    SLASH_WHEELOFPAIN1="/wop"
    SlashCmdList.WHEELOFPAIN=function(cmd)
        if cmd=="help" or cmd=="?" then
            print("|cffffd100Wheel of Pain – "..L.commands.."|r")
            for line in L.guideCommands:gmatch("[^\n]+") do
                print(line)
            end
        elseif cmd=="enable" or cmd=="disable" or cmd=="toggle" then
            W.setEnabled(cmd=="enable" or (cmd=="toggle" and db.paused))
        elseif cmd=="test" and not db.paused then
            if not pass and not offer and GetTime()>=(busy or 0) then spin({target=name("player")},{},true) end
        elseif cmd=="spin" and not db.paused then
            local message,started=W.startWheel(db.wheels[db.active])
            if not started then print(message) end
        elseif cmd=="skip" then print(W.skip(state.queue[1]))
        elseif cmd=="history" then W.openHistory(db)
        elseif cmd=="history clear" then W.clearHistory(db)
        elseif cmd=="history off" then db.recordHistory=false
        elseif cmd=="history on" then db.recordHistory=true
        elseif db.paused and (cmd=="spin" or cmd=="test") then print(L.off)
        else W.settings(db) end
    end
end)
