local W={}
local function run(file,w) assert(loadfile("WheelOfPain/"..file..".lua"))("WheelOfPain",w) end
local locale="deDE"
function GetLocale() return locale end
run("Locale",W)
run("Rules",W)
local function checkStarterWheels(api)
    local fresh=api.defaults()
    assert(#fresh.wheels==3 and fresh.active==1 and fresh.wheels[1].name==api.L.adventure)
    for _,example in ipairs(fresh.wheels) do
        api.prepare(example,fresh)
        assert(api.decode(api.encode(example)) and not next(example.flags))
    end
    assert(fresh.wheels[3].party and not fresh.wheels[3].none and not fresh.wheels[3].raid)
    local old={active=2,wheels={{name="Custom"},{name="Custom 2"}}}
    api.ensureWheels(old)
    assert(old.active==2 and #old.wheels==2 and old.wheels[2].name=="Custom 2")
    old.wheels={}
    api.ensureWheels(old)
    assert(old.active==1 and #old.wheels==3)
end
checkStarterWheels(W)
assert(W.L.saveClose=="Speichern und schließen")
for _,id in ipairs({"enUS","enGB","frFR"}) do
    locale=id
    local other={}
    run("Locale",other)
    run("Rules",other)
    checkStarterWheels(other)
    assert(other.L.saveClose=="Save and close" and other.targetLabel("Alle")=="Everyone")
    assert(other.dateLabel("2027","02","01")=="2027-02-01")
    assert(other.defaults().wheels[1].name=="Adventure")
    local original=W.defaults().wheels[1]
    original.flags[1]=true
    local imported=other.decode(W.encode(original))
    assert(imported.name=="Abenteuer" and other.fields(imported)[5]=="Spin again")
    assert(other.encode(imported)==W.encode(original))
    for k in pairs(W.L) do assert(other.L[k],k) end
end
locale="deDE"
run("History",W)
run("Minimap",W)
local calendar={year=2026,month=12,monthDay=28,hour=23,minute=59}
C_DateAndTime={GetCurrentCalendarTime=function() return calendar end}
local log=W.defaults()
log.history={"Old - Legacy"}
W.initHistory(log)
assert(#log.history==0)
local wheel=log.wheels[1]
W.logSpin(log,wheel,"B","Reroll",false)
W.logSpin(log,wheel,"B","One",true)
assert(log.history[1].clock=="23:59" and log.history[1].wheel==wheel.name)
calendar={year=2027,month=1,monthDay=4,hour=0,minute=1}
W.initHistory(log)
W.logSpin(log,wheel,"Alle","Two",true,{"A","B"})
assert(#W.historyRows(log,log.previous,false)==2)
assert(#W.historyRows(log,nil,false,"A")==1 and #W.historyRows(log,nil,false,"B")==3)
local ranks=W.historyRows(log,nil,true)
assert(#ranks==2 and ranks[1][1]=="1.   B" and ranks[1][2]=="Strafen: 2")
calendar.monthDay=5
W.checkDay(log)
assert(#log.history==1 and log.history[1].result=="Two")
log.limit=1
W.logSpin(log,wheel,"C","Three",true)
assert(#log.history==1 and log.history[1].target=="C")
assert(loadfile("WheelOfPain/Display.lua"))
assert(loadfile("WheelOfPain/Options.lua"))
assert(loadfile("Tests/options.lua"))(W,run)
locale="enUS"
local english={}
for _,module in ipairs({"Locale","Rules","History","Minimap"}) do run(module,english) end
assert(loadfile("Tests/options.lua"))(english,run)
locale="deDE"
local db=W.defaults()
local w=db.wheels[1]
assert(db.wait and db.none and db.party and db.raid and #W.fields(w)==4)
assert(not W.decode("WOP1;000;Rad;a;;b"))
assert(W.decode("WOP1;000;Glück;Grüße;🎲"))
assert(not W.decode("WOP1;000;Rad;"..string.char(195)))
assert(not W.decode("WOP1;000;Rad;"..string.char(237,160,128)))
for mask=0,7 do
    for i=1,3 do w.flags[i]=math.floor(mask/2^(i-1))%2==1 end
    local code=W.encode(w)
    assert(W.encode(W.decode(code))==code)
    local fields=W.fields(w)
    for k,v in ipairs(fields) do
        local _,idx,target=W.draw(w,"A",{"A","B"},false,function(n) return n==1 and 1 or math.floor((k-.5)*n/#fields)+1 end)
        assert(idx==k)
        local expected={["Noch einmal drehen"]="A",["Strafe weitergeben"]="B",["Alle werden bestraft"]="Alle"}
        assert(target==expected[v])
        assert(#W.fields(w,true)==4)
    end
end
local now,combat,zone=100,false,"party"
local dead={}
local names={player="A",party1="B",party2="C"}
local current,frames,messages={}, {},{}
SlashCmdList={}
function CreateFrame()
    local f={RegisterEvent=function() end,SetScript=function(self,key,fn) self[key]=fn end}
    table.insert(frames,f)
    return f
end
function GetTime() return now end
GetServerTime=GetTime
function IsInRaid() return false end
LE_PARTY_CATEGORY_INSTANCE=2
local grouped=true
function IsInGroup(category) return grouped and category==nil end
function GetNumSubgroupMembers() return 2 end
function UnitFullName(u) return names[u],"Realm" end
function UnitIsGroupLeader(u) return names[u]=="A" end
function UnitGUID(u) return names[u] end
function UnitIsConnected() return true end
function UnitIsFeignDeath() return false end
function UnitIsDeadOrGhost(u) return dead[names[u]] end
function UnitAffectingCombat() return combat end
function IsInInstance() return true,zone end
C_ChatInfo={RegisterAddonMessagePrefix=function() end,SendAddonMessage=function(k,m,c) table.insert(messages,{k,m,c}) end}
local function client()
    local api={stop=function() current.stopped=true end,animate=function(t,a,i,start) table.insert(current,t..a[i]..start) end}
    run("Locale",api)
    run("Rules",api)
    run("Sounds",api)
    run("History",api)
    run("Minimap",api)
    run("Group", api)
    run("Core",api)
    WheelOfPainDB=W.defaults()
    local f=frames[#frames]
    f:OnEvent()
    return f,WheelOfPainDB,SlashCmdList.WHEELOFPAIN,api
end
local master,d,command,masterAPI=client()
local guest,g,control,guestAPI=client()
for i=1,12 do table.insert(d.wheels[1].entries,string.rep("x",50)) end
local function tick() master:OnUpdate(.25) end
tick()
assert(messages[1][2]=="QUERY6:0.9.17:A")
dead.C=true tick()
assert(#current==0,"Kein Addon, keine Drehung")
dead.C=false
names.player,names.party1="B","A"
guest:OnEvent("CHAT_MSG_ADDON","WoPain1","QUERY6:0.9.17:A","PARTY","A-Realm")
assert(messages[2][2]=="HELLO6:0.9.17:A")
names.player,names.party1="A","B"
local function hello(p) master:OnEvent("CHAT_MSG_ADDON","WoPain1","HELLO6:0.9.17:A","PARTY",p.."-Realm") end
hello("B") hello("C")
messages={}
tick()
combat=true
dead.B,dead.C=true,true
tick() tick()
assert(#current==0)
combat=false
tick()
assert(#current==1 and #messages>1)
names.player,names.party1="B","A"
local function deliver(sender)
    for i=#messages,1,-1 do
        local m=messages[i]
        guest:OnEvent("CHAT_MSG_ADDON",m[1],m[2],m[3],sender)
    end
end
deliver("C-Realm")
assert(#current==1)
deliver("A-Realm")
deliver("A-Realm")
assert(#current==2 and current[1]==current[2])
names.player,names.party1="A","B"
now=119 tick()
assert(#current==3 and current[3]:match("^C"))
now=138 tick()
assert(#current==3)
for _,z in ipairs({"none","party","raid"}) do
    zone=z
    d.wheels[1][z]=false
    dead.B=false tick()
    dead.B=true tick()
    assert(#current==3)
end
d.wheels[1].raid=true
d.wheels[1].wait=false
combat=true
dead.B=false tick()
dead.B=true tick()
assert(#current==4)
now=161
dead.B=false tick()
dead.B=true tick()
assert(#current==4,"Anmeldung abgelaufen")
hello("B")
tick()
assert(#current==4,"Keine rückwirkende Strafe")
dead.B=false tick()
dead.B=true tick()
assert(#current==5,"Wieder angemeldet")

-- A new guest knows only the leader and itself until peers announce.
names.player,names.party1="B","A"
local function send(msg,sender,key)
    guest:OnEvent("CHAT_MSG_ADDON",key or "WoPain1",msg,"PARTY",sender or "A-Realm")
end
local function packet(id,target,follow)
    return "SPIN6:"..id..":1:1:"..now..";"..target..";1;"..(follow or 0)..";WOP1;000;Test;OK"
end
now=200
send('HELLO6:0.9.17:A')
send(packet(1,"C-Realm"))
send(packet(2,"Unknown-Realm"))
send(packet(3,"Alle"))
send(packet(4,"A-Realm"),nil,"WoPain2")
send((packet(4,"A-Realm"):gsub("^SPIN6:","")))
assert(SLASH_WHEELOFPAIN1=="/wop" and messages[1][1]=="WoPain1")
assert(#current==5)
send("HELLO6:0.9.17:A","C-Realm")
send(packet(5,"C-Realm"))
send(packet(6,"B-Realm"))
assert(#current==6 and #g.history==2)
now=217
send(packet(7,"Alle",1))
assert(#current==7)
now=234
send(packet(5,"C-Realm"))
assert(#current==7,"Replayed ID")
send("BYE6","C-Realm")
send(packet(8,"C-Realm"))
assert(#current==7)
send("SPIN6:9:1:2:239;B-Realm;1;0;")
now=240
guest:OnUpdate(.25)
send("SPIN6:9:2:2:WOP1;000;Test;OK")
assert(#current==7,"Expired fragment")
now=246
local n=#messages
for i=1,60 do send("QUERY6:0.9.17:A") end
assert(#messages==n+1)
send(packet(10,"B-Realm"))
assert(#current==7,"Rate limit")
now=249
control("history off")
send(packet(11,"B-Realm"))
assert(#current==8 and #g.history==3)
control("history clear")
assert(#g.history==0)
control("disable")
assert(messages[#messages][2]=="BYE6" and current.stopped)
n=#messages
now=300
guest:OnUpdate(.25)
send("QUERY6:0.9.17:A")
send(packet(12,"B-Realm"))
assert(#current==8 and #messages==n)
control("enable")
control("history on")
guest:OnUpdate(.25)
assert(messages[#messages][2]=="JOIN6:0.9.17:A")
send("HELLO6:0.9.17:A")
send(packet(13,"B-Realm"))
assert(#current==9 and #g.history==1)
names.player,names.party1="A","B"
now=320
combat=true d.wheels[1].wait=true dead.B=false
hello("B") tick()
dead.B=true tick()
master:OnEvent("CHAT_MSG_ADDON","WoPain1","BYE6","PARTY","B-Realm")
combat=false tick()
assert(#current==9,"Removed queued participant")
command("disable")
command("spin")
command("test")
tick()
assert(#current==9)
guest:OnEvent("PLAYER_LOGOUT")
assert(#g.history==1)
g.sessionOnly=true
guest:OnEvent("PLAYER_LOGOUT")
assert(#g.history==0)
command("enable")
now=400
grouped=false
local chat={}
LE_PARTY_CATEGORY_INSTANCE=2
function C_ChatInfo.SendChatMessage(message,channel)
    table.insert(chat,{message,channel})
end
local selected=W.prepare({name="Selected",entries={"Result"},flags={},wait=false})
local before=#d.history
masterAPI.startWheel(selected)
assert(#current==10 and #d.history==before and current[10]:find("Result"))
function IsInGroup(category) return category==nil end
now=420
names.player,names.party1="B","A"
send("HELLO6:0.9.17:A")
assert(guestAPI.startWheel(selected):find("Nur"))
local sent=#messages
assert(guestAPI.startWheel(selected,true):find("Testdrehung"))
assert(#messages==sent and #chat==0 and #g.history==0)
assert(table.remove(current):find("Result"))
names.player,names.party1="A","B"
combat=true
hello('B')
masterAPI.startWheel(selected)
assert(masterAPI.startWheel(selected):find("wartet"))
tick()
assert(#current==11 and d.history[1].wheel=="Selected" and d.active==1)
assert(#chat==0)
masterAPI.dismissWheel()
now=427 tick()
assert(#chat==0)
now=428 tick() tick()
assert(#chat==1 and chat[1][2]=="PARTY" and chat[1][1]:find("Result"))
now=440
d.chatParty=false
masterAPI.startWheel(selected)
tick()
now=448 tick()
assert(#chat==1)
function IsInRaid() return true end
function GetNumGroupMembers() return 2 end
names.raid2="B"
names.raid1="A"
local function raidHello() master:OnEvent("CHAT_MSG_ADDON","WoPain1","HELLO6:0.9.17:A","RAID","B-Realm") end
raidHello()
now=460
masterAPI.startWheel(selected)
tick()
now=468 tick() tick()
assert(#chat==2 and chat[2][2]=="RAID")
now=480
command("test")
now=500 raidHello() tick()
assert(#chat==2)
d.chatDeath=true
d.chatResult=false
dead.A=true tick() tick()
assert(#chat==3 and chat[3][1]:find("gestorben"))
now=510 tick()
assert(#chat==3)
function IsInRaid() return false end
combat=false
now=600
command("disable")
command("enable")
dead={}
local passWheel=W.prepare({name="Transfer",entries={"Penalty"},flags={[2]=true},
    manualPass=true,chances={[1]=1,[20]=9999}})
d.wheels[1]=passWheel
d.chatDeath=false
local oldRandom=math.random
math.random=function(n) return n end
local prompt
function guestAPI.showPass(names,expires,fn) prompt={names=names,expires=expires,pick=fn} end
function guestAPI.hidePass() prompt=nil end
masterAPI.showPass=guestAPI.showPass
masterAPI.hidePass=guestAPI.hidePass
hello("B") hello("C") tick()
messages={}
dead.B=true tick()
names.player,names.party1="B","A"
send("HELLO6:0.9.17:A")
send("HELLO6:0.9.17:A","C-Realm")
deliver("A-Realm")
names.player,names.party1="A","B"
now=608 tick()
local question=messages[#messages][2]
local request=assert(question:match("^ASK6:(%d+)$"))
names.player,names.party1="B","A"
send(question)
assert(prompt and prompt.expires==623 and table.concat(prompt.names,",")=="A-Realm,C-Realm")
prompt.pick("C-Realm")
assert(not prompt)
local answer=messages[#messages][2]
assert(answer=="PICK6:"..request..":C-Realm")
names.player,names.party1="A","B"
local function reply(sender,target)
    master:OnEvent("CHAT_MSG_ADDON","WoPain1","PICK6:"..request..":"..target,"PARTY",sender)
end
reply("C-Realm","A-Realm")
reply("B-Realm","B-Realm")
reply("B-Realm","C-Realm")
reply("B-Realm","A-Realm")
now=618 tick()
assert(current[#current]:find("C-RealmPenalty",1,true))
now=640
hello("B") hello("C")
masterAPI.startWheel(passWheel)
tick()
now=648 tick()
assert(prompt and prompt.expires==663)
local nSpins=#current
now=659 tick()
assert(#current==nSpins)
master:OnEvent("CHAT_MSG_ADDON","WoPain1","BYE6","PARTY","C-Realm")
now=663 tick()
assert(not prompt and #current==nSpins+1 and current[#current]:find("B-RealmPenalty",1,true))
now=690
d.solo=true
master:OnEvent("CHAT_MSG_ADDON","WoPain1","BYE6","PARTY","B-Realm")
dead.A=true
tick()
now=698 tick()
assert(not prompt)
now=708 tick()
assert(current[#current]:find("A-RealmPenalty",1,true))
math.random=oldRandom
now=750
local spins,posts=#current,#chat
local refreshed
masterAPI.refreshEnabled=function() refreshed=not d.paused end
dead.A=false tick()
command("toggle")
assert(d.paused and refreshed==false)
dead.A=true tick()
assert(#current==spins and #chat==posts)
command("toggle")
tick()
assert(refreshed and not d.paused and #current==spins)
dead.A=false tick()
dead.A=true tick()
assert(#current==spins+1)
masterAPI.setEnabled(false)
assert(d.paused and masterAPI.startWheel(selected)==masterAPI.L.disabled)
now=800 tick()
assert(#current==spins+1)
local realPrint,notices=print,{}
print=function(s) notices[#notices+1]=s end
local inGroup=false
function IsInGroup(category) return inGroup and category==nil end
function GetNumSubgroupMembers() return inGroup and 2 or 0 end
names.player,names.party1,names.party2="B","A","C"
function UnitIsGroupLeader(u) return inGroup and names[u]=="A" end
local f,settings,_,api=client()
local function step(t) now=t f:OnUpdate(.25) end
local function event(sender,msg)
    f:OnEvent("CHAT_MSG_ADDON","WoPain1",msg or "HELLO6:0.9.17:A","PARTY",sender.."-Realm")
end
local entries,packets,posts=#current,#messages,#chat
dead={} step(900)
dead.B=true step(901)
assert(#current==entries and not settings.solo)
settings.solo=true
step(902)
assert(#current==entries)
dead.B=false step(903)
combat=true dead.B=true step(904)
assert(#current==entries)
combat=false step(905)
assert(#current==entries+1 and #settings.history==1 and #messages==packets and #chat==posts)
inGroup=true settings.solo=false dead.B=false step(930)
dead.B=true step(931)
assert(#current==entries+1 and #notices==0)
dead.B=false step(932)
event("C")
step(933) step(935)
assert(#notices==2 and notices[1]:find("Spielleiter: B%-Realm") and notices[2]=="C-Realm")
event("C") step(936)
assert(#notices==2)
dead.C=true step(937)
assert(#current==entries+2 and current[#current]:find("C%-Realm"))
step(945)
assert(#chat==posts+1 and chat[#chat][2]=="PARTY")
event("A","QUERY6:0.9.17:A")
step(960) step(962)
assert(notices[3]:find("Spielleiter: A%-Realm") and notices[4]=="B-Realm, C-Realm")
assert(api.startWheel(settings.wheels[1])==api.L.leaderOnly)
-- A fresh client joins a group with two active peers.
local joined=client()
joined:OnUpdate(.25)
for _,who in ipairs({"C-Realm","A-Realm"}) do
    joined:OnEvent("CHAT_MSG_ADDON","WoPain1","HELLO6:0.9.17:A","PARTY",who)
end
joined:OnUpdate(.25)
now=965 joined:OnUpdate(.25)
assert(#notices==6 and notices[5]:find("Spielleiter: A%-Realm") and notices[6]=="B-Realm, C-Realm")
event("A","BYE6") event("C","BYE6")
settings.solo=true
dead.B=false step(970)
combat=true dead.B=true step(971)
event("C")
combat=false step(972)
assert(#current==entries+2,"A queued solo death must stay private")
event("C","BYE6")
dead.B=false step(973)
dead.B=true step(974)
assert(#current==entries+3 and #chat==posts+1)
-- Session roles and a late join after a master handoff.
names.player,names.party1="A","B"
dead={} now=1000
f,settings,_,api=client()
step(1000) event("B") event("C") step(1002)
local function statusOf(p)
    for _,row in ipairs(api.participantInfo()) do
        if row.name==p.."-Realm" then return row.status,row.role end
    end
end
event("B","ROLE6:X:C-Realm")
assert(statusOf("C")=="active")
assert(select(2,api.manage("S","B-Realm")))
assert(statusOf("B")=="watcher")
assert(api.manage("spinFor","B-Realm")==api.L.unavailable)
assert(select(2,api.manage("X","C-Realm")))
local noticeCount=#notices
event("B","REJOIN6")
assert(statusOf("B")=="watcher" and #notices==noticeCount)
event("C","REJOIN6")
assert(statusOf("C")=="requested" and #notices==noticeCount+1)
assert(select(2,api.manage("decline","C-Realm")))
event("C","REJOIN6")
assert(statusOf("C")=="excluded" and #notices==noticeCount+1)
assert(select(2,api.participantInfo())==api.L.waitingGroup)
local before=#current
dead.B=true dead.C=true step(1003)
assert(#current==before)
assert(select(2,api.manage("A","B-Realm")))
assert(select(2,api.manage("M","B-Realm")))
assert(api.participantInfo()[1].name=="B-Realm")
assert(api.manage("A","C-Realm")==api.L.unavailable)
event("C","JOIN6:0.9.17:A")
local snapshot=messages[#messages][2]
assert(snapshot:match("^SYNC6:"))
names.player,names.party2="C","A"
f,settings,_,api=client()
step(1004) event("B") event("A") event("A",snapshot) step(1006)
assert(statusOf("C")=="excluded" and api.participantInfo()[1].name=="B-Realm")
assert(select(2,api.manage("rejoin","C-Realm")))
assert(messages[#messages][2]=="REJOIN6" and select(4,api.participantInfo())==120)
assert(api.manage("rejoin","C-Realm")==api.L.unavailable)
event("A","ROLE6:A:C-Realm")
assert(statusOf("C")=="excluded")
event("B","ROLE6:A:C-Realm")
assert(statusOf("C")=="active")
assert(select(2,api.manage("pauseMe","C-Realm")))
assert(statusOf("C")=="resting" and messages[#messages][2]=="HELLO6:0.9.17:P")
assert(select(2,api.manage("resumeMe","C-Realm")))
event("B","ROLE6:M:C-Realm")
assert(select(2,api.manage("spinFor","A-Realm")))
assert(api.manage("M","A-Realm")==api.L.busy)
step(1007)
assert(current[#current]:find("A%-Realm"))
event("A","HELLO6:0.9.17:P")
assert(statusOf("A")=="resting")
event("B","BYE6")
assert(select(2,api.participantInfo())==api.L.waitingGroup)
inGroup=false step(1008)
assert(#api.participantInfo()==1)
-- Group queue, protocol mismatch, round-trip confirmation and personal immunity.
inGroup=true dead={} combat=false
names.player,names.party1,names.party2="A","B","C"
f,settings,_,api=client()
step(1100) event("B") event("C","HELLO5:0.9.10:A")
assert(statusOf("C")=="incompatible")
step(1102)
local token=messages[#messages][2]:match("^QUEUE6:(%d+):")
assert(token)
event("B","ACK6:"..token)
assert(api.participantInfo()[2].synced)
combat=true dead.B=true step(1103)
local list,mine,first=api.queueInfo()
assert(mine and list[1]=="B-Realm")
local queuePacket=messages[#messages][2]
assert(queuePacket:match("^QUEUE6:"))
names.player,names.party1="B","A"
local second,_,_,viewer=client()
local function relay(who,msg)
    second:OnEvent("CHAT_MSG_ADDON","WoPain1",msg,"PARTY",who.."-Realm")
end
relay("A","HELLO6:0.9.17:A")
relay("C","WHEEL6:111:Fake")
assert(select(5,viewer.statusDetails())==nil)
relay("A","WHEEL6:111:Group wheel")
assert(select(5,viewer.statusDetails())=="Group wheel")
relay("A","WHEEL6:111:|Hinvalid")
assert(select(5,viewer.statusDetails())=="Group wheel")
relay("C",queuePacket)
assert(#viewer.queueInfo()==0)
relay("A",queuePacket)
assert(viewer.queueInfo()[1]=="B-Realm" and messages[#messages][2]=="ACK6:"..token)
assert(viewer.skip(first)==viewer.L.leaderOnly)
names.player,names.party1="A","B"
assert(api.skip(first)~=api.L.unavailable and #api.queueInfo()==0)
assert(api.skip(first)==api.L.unavailable)
settings.protection=60 settings.countdown=true
combat=false dead.B=false step(1104)
dead.B=true step(1105)
local after=#current
assert(current[after]:match("1108$"))
assert(api.startWheel(settings.wheels[1],false,"B-Realm")==api.L.shielded)
dead.B=false step(1126) dead.B=true step(1127)
assert(#current==after)
event("B") dead.B=false step(1150) step(1175)
dead.B=true step(1176)
assert(#current==after+1)
inGroup=false step(1177)
assert(settings.lastStats["A-Realm"][6]==1 and settings.lastStats["B-Realm"][6]==0)
api.clearHistory(settings)
for i=1,3 do api.logSpin(settings,settings.wheels[1],"B","Penalty",true,{},1) end
api.logSpin(settings,settings.wheels[1],"A","Lucky!",true,{},1)
api.logSpin(settings,settings.wheels[1],"B","Pass",false,{},20)
api.logSpin(settings,settings.wheels[1],"A","All",false,{},21)
local totals,awards=api.awardData(settings,1)
assert(awards[1][1]=="B" and awards[2][1]=="A" and awards[3][1]=="B")
assert(awards[4][1]=="B" and awards[5][1]=="A")
assert(totals.B[1]==3 and totals.B[3]==3 and totals.B[4]==1)
-- Migrate once, then retain independent scopes beyond history limits.
local stats={recordHistory=true,history={{target="A",result="OK",players={"A"}}},limit=1}
api.initHistory(stats)
api.initHistory(stats)
assert(stats.allStats.A[1]==1 and not next(stats.lastStats))
api.trackSession(stats,{A=true,B=true},{B=true})
api.logSpin(stats,wheel,"B","Lucky!",true,{},1)
api.logSpin(stats,wheel,"A","One",true,{},1)
assert(stats.currentStats.totals.A[1]==1 and stats.allStats.A[1]==2 and #stats.history==1)
api.trackSession(stats)
api.clearHistory(stats)
api.initHistory(stats)
assert(stats.lastStats.B[2]==1 and stats.allStats.A[6]==1 and stats.lastStats.B[6]==0)
api.trackSession(stats,{A=true,C=true},{})
api.logSpin(stats,wheel,"C","Two",true,{},1)
api.resetStats(stats,2)
assert(not next(stats.lastStats) and stats.allStats.B[2]==1 and stats.currentStats.totals.C[1]==1)
api.resetStats(stats,3)
api.initHistory(stats)
assert(not next(stats.allStats) and stats.currentStats.totals.C[1]==1 and #stats.history==1)
api.logSpin(stats,wheel,"C","Three",true,{},1)
assert(stats.allStats.C[3]==1 and stats.currentStats.totals.C[3]==2)
api.resetStats(stats,1)
assert(not next(stats.currentStats.totals) and stats.allStats.C[1]==1)
for _,language in ipairs({"deDE","enUS"}) do
    locale=language
    local _,db,runCommand,addon=client()
    local sent,posts=#messages,#chat
    for _,alias in ipairs({"help","?"}) do
        db.paused=alias=="?"
        notices={}
        runCommand(alias)
        assert(notices[1]:find(addon.L.commands,1,true))
        assert(table.concat(notices,"\n",2)==addon.L.guideCommands)
        assert(addon.L.guideCommands:find("/wop "..alias,1,true))
        assert(#messages==sent and #chat==posts)
    end
end
do
    local members={player={"Anna","Mond"},party1={"Ben","Bär"},party2={"Ben","Eis"}}
    function UnitFullName(unit) return unpack(members[unit]) end
    function GetNormalizedRealmName() return "Forever" end
    function UnitIsGroupLeader(unit) return unit=="player" end
    function IsInGroup(category) return category==nil end
    function GetNumSubgroupMembers() return 2 end
    local host,_,_,addon=client()
    local group = addon.Group
    assert(group.GetUnitKey("party1") == "Ben-Bär")
    for _, sender in ipairs({"Ben Bär", "Ben-Bär", "Ben Bär-Forever", "Ben-Bär-Forever"}) do
        assert(group.GetSenderKey(sender) == group.GetUnitKey("party1"))
    end
    assert(group.GetSenderKey("Ben") ~= group.GetUnitKey("party1"))
    local function join(sender)
        host:OnEvent("CHAT_MSG_ADDON","WoPain1","JOIN6:0.9.14:A","PARTY",sender)
    end
    join("Ben")
    join("Ben Fremd-Forever")
    for _,row in ipairs(addon.participantInfo()) do
        if row.role~="master" then assert(row.status=="noLink") end
    end
    join("Ben Bär-Forever")
    join("Ben Eis")
    local rows=addon.participantInfo()
    assert(#rows==3)
    for _,row in ipairs(rows) do
        assert(row.status=="active")
        if row.role~="master" then assert(row.version=="0.9.14") end
    end
end
print=realPrint
return "OK - master election, solo mode, ready notice, late join, options, weights, animation, sync, membership, history, opt-out"
