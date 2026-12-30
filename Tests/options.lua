local W,run=...
local w=W.prepare({name="Chancen",entries={"A","B","C"},flags={true},chances={[1]=3750,[19]=1250}})
w.wait=false
local weights,total=W.distribution(w)
assert(weights[2]==total/4 and weights[3]==total/4)
local code=W.encode(w)
local clone=W.decode(code)
assert(clone.wait==false and W.encode(clone)==code)
local counts={0,0,0,0}
for i=1,total do
    local _,index=W.draw(clone,"A",{},false,function() return i end)
    counts[index]=counts[index]+1
end
assert(counts[1]==7500 and counts[2]==5000 and counts[3]==5000 and counts[4]==2500)
local follow=W.fields(w,true)
assert(follow.total==17500 and #follow==3)
assert(not W.decode("WOP2;0001111;5001,5000;Rad;A;B"))
assert(not W.decode("WOP2;0001111;5000,4999;Rad;A;B"))
assert(not W.decode("WOP2;0001111;15000,-;Rad;A;B"))
assert(not W.decode("WOP2;1001111;0,10000;Rad;A"))
assert(W.decode("WOP2;0001111;10000,0;Rad;A;B"))
assert(W.decode("WOP1;000;Alt;A;B"))
local legacy=W.prepare(W.defaults().wheels[1],{none=false,wait=false})
assert(not legacy.none and not legacy.wait and legacy.party)

-- Exercise real UI callbacks with lightweight frame stand-ins.
local old=CreateFrame
local widgets={}
local methods={}
local function noop() end
local function widget(kind)
    local o={kind=kind,scripts={},value="",visible=true}
    widgets[#widgets+1]=o
    if kind=="CheckButton" then o.Text=widget("Label") end
    return setmetatable(o,{__index=methods})
end
for _,m in ipairs({"SetSize","SetWordWrap","SetJustifyH","SetAutoFocus","SetTexture",
    "SetScale","EnableMouseWheel","SetAllPoints","SetColorTexture","SetHighlightTexture",
    "ClearFocus","SetFocus","HighlightText","SetFrameStrata","SetBackdrop","SetBackdropColor",
    "SetMovable","SetClampedToScreen","EnableMouse","RegisterForDrag","StartMoving",
    "StopMovingOrSizing","ClearAllPoints","SetWidth","SetStartPoint","SetEndPoint","SetThickness"}) do methods[m]=noop end
function methods:SetPoint(_,x,y) self.x=x self.y=y end
function methods:GetFrameLevel() return 1 end
function methods:GetEffectiveScale() return 1 end
function methods:GetLeft() return 0 end
function methods:GetTop() return 700 end
function methods:SetEnabled(v) self.enabled=v end
function methods:SetHitRectInsets(_,right) self.extendRight=-right end
methods.SetFrameLevel=noop
function methods:SetBackdrop(style) self.backdrop=style end
methods.RegisterForClicks=noop
for _,m in ipairs({"SetBackdropBorderColor","SetMultiLine","SetFontObject","SetTextInsets","SetMaxBytes","SetScrollChild","SetShadowOffset","SetRotation"}) do methods[m]=noop end
function methods:SetShadowColor() self.isSector=true end
function methods:GetStringWidth()
    local width=0
    for line in self.value:gmatch("[^\n]+") do width=math.max(width,#line*6) end
    return width
end
function methods:GetStringHeight() return self.value:find("\n") and 28 or 14 end
methods.RegisterEvent=noop
methods.SetJustifyV=noop
function methods:SetSize(w,h) self.width=w self.height=h end
function UnitAffectingCombat() return false end
function methods:IsShown() return self.visible end
function GetCursorPosition() return 100,500 end
function methods:SetText(s) self.value=s end
function methods:GetText() return self.value end
function methods:SetScript(key,fn) self.scripts[key]=fn end
function methods:SetChecked(b) self.checked=b end
function methods:GetChecked() return self.checked end
function methods:CreateTexture() return widget("Texture") end
function methods:CreateFontString() return widget("Label") end
function methods:CreateLine() return widget("Line") end
function methods:SetShown(v) self.visible=v end
function methods:Hide()
    if not self.visible then return end
    self.visible=false
    if self.scripts.OnHide then self.scripts.OnHide(self) end
end
function methods:Show() self.visible=true if self.scripts.OnShow then self.scripts.OnShow() end end
function methods:click()
    if self.kind=="CheckButton" then self.checked=not self.checked end
    self.scripts.OnClick(self)
end
function methods:type(s) self.value=s self.scripts.OnTextChanged(self,true) end
function CreateFrame(kind,name,parent)
    local o=widget(kind)
    o.parent=parent
    if name then _G[name]=o end
    return o
end
UIParent={GetWidth=function() return 1400 end,GetHeight=function() return 800 end}
UISpecialFrames={}
local function find(kind,x,y)
    for _,v in ipairs(widgets) do
        if v.kind==kind and v.x==x and v.y==-y then return v end
    end
    error(kind.." missing at "..x..","..y)
end
run("Sounds",W)
run("Display",W)
run("Help",W)
run("WheelDraft", W)
local draft = W.WheelDraft.Copy(w)
assert(W.WheelDraft.ParsePercent("0,09") == 9)
assert(W.WheelDraft.ParsePercent("12.5") == 1250)
assert(W.WheelDraft.ParsePercent("12.555") == false)
assert(W.WheelDraft.ParsePercent(draft.inputs[1]) == 3750)
draft.inputs[1] = "12,"
assert(W.WheelDraft.Copy(draft).inputs[1] == "12,")
draft.chances[1] = 100
draft.entries[1] = "Changed"
assert(w.chances[1] == 3750 and w.entries[1] == "A")
run("Widgets", W)
do
    local edits = {}
    local input = W.Widgets.CreateInput(UIParent, 999, 999, 90, function(value)
        edits[#edits + 1] = value
    end)
    input:SetText("saved")
    input.scripts.OnTextChanged(input, false)
    assert(#edits == 0)
    input:type("edited")
    assert(#edits == 1 and edits[1] == "edited")
    local focusCleared = 0
    function input:ClearFocus()
        focusCleared = focusCleared + 1
    end
    input.scripts.OnEnterPressed(input)
    input.scripts.OnEscapePressed(input)
    assert(focusCleared == 2)
end
run("SoundPage", W)
run("ParticipantPage", W)
run("WheelEditor", W)
run("Options", W)
local db=W.defaults()
-- Existing installations with one custom wheel must keep the original editor behavior.
db.wheels={db.wheels[1]}
W.prepare(db.wheels[1])
W.version="0.9.17"
function W.statusDetails() return W.L.active,"77ff88",W.L.master,"Test",db.wheels[db.active].name end
function W.queueInfo() return {},true end
function W.participantInfo()
    return {{name="Test",status="active",role="master",version="0.9.17",actions={"pauseMe"}}},"Test"
end
W.settings(db)
find("Button",585,60):click()
assert(find("Button",585,60).bar.visible)
local about
for _,item in ipairs(widgets) do
    if item.title and type(item.title)=="table" and item.title.value:find(W.L.about,1,true) then about=item end
end
assert(about)
about:click()
local hasThanks=false
for _,item in ipairs(widgets) do
    if type(item.value)=="string" and item.value:find("1,50 breit",1,true) and item.value:find("Saeppel",1,true) then hasThanks=true end
end
assert(hasThanks)
find("Button",270,60):click()
local volumeList=find("Frame",343,39)
for i,level in ipairs({25,50,75,100}) do
    local before=db.sounds.volume
    find("Button",343,9):click()
    assert(volumeList.visible and db.sounds.volume==before)
    for _,item in ipairs(widgets) do
        if item.kind=="Button" and item.parent==volumeList and item.y==-(7+(i-1)*28) then item:click() end
    end
    assert(db.sounds.volume==level)
end
find("Button",551,9):click()
assert(db.sounds.enabled and db.sounds.tick and not db.sounds.leave and not db.sounds.master)
find("Button",429,106):click()
for _,key in ipairs(W.soundEvents) do assert(not db.sounds[key]) end
assert(db.sounds.enabled)
find("Button",10,106):click()
for _,key in ipairs(W.soundEvents) do assert(db.sounds[key]) end
find("Button",551,9):click()
find("CheckButton",424,154):click()
assert(not db.sounds.tick)
find("Button",147,57):click()
assert(db.sounds.pack=="Forge" and find("Frame",147,87).visible)
find("Button",6,35):click()
find("Button",566,57):click()
assert(db.sounds.channel=="SFX" and find("Frame",566,87).visible)
for _,item in ipairs(widgets) do
    if item.kind=="Button" and item.x==6 and item.y==-35 and item~=find("Button",6,35) then item:click() break end
end
assert(db.sounds.pack=="Arcane" and db.sounds.channel=="Master")
local savedTime=GetTime
local played={}
GetTime=function() return 10 end
PlaySoundFile=function(path,channel)
    assert(channel=="Master")
    played[#played+1]=path:match("Arcane\\(%w+)%.ogg$")
    return true,#played
end
W.sound("tick")
assert(#played==0)
find("Button",694,154):click()
assert(played[1]=="tick")
W.resultSound("Glück gehabt!",1,true)
W.resultSound("Test",20,false)
W.resultSound("Test",1,true)
W.resultSound("Test",1,false)
assert(table.concat(played,",")=="tick,lucky,pass,own,result")
find("CheckButton",10,9):click()
W.sound("start")
assert(#played==5)
PlaySoundFile,GetTime=nil,savedTime
assert(not db.sounds.enabled and not find("Button",280,154).enabled)
find("CheckButton",10,9):click()
assert(db.sounds.enabled and not db.sounds.tick)
find("CheckButton",10,9):click()
find("Button",10,106):click()
assert(not db.sounds.enabled and db.sounds.tick)
find("Button",429,106):click()
assert(not db.sounds.enabled and not db.sounds.tick)
find("Button",551,9):click()
assert(db.sounds.tick and db.sounds.pack=="Forge")
find("Button",150,60):click()
assert(find("Frame",24,101).visible)
find("Button",0,36):click()
assert(find("Button",13,32).value==W.L.pauseMe)
find("Button",24,60):click()
assert(not find("Frame",24,101).visible)
local enabled=find("CheckButton",238,20)
local solo=find("CheckButton",478,20)
assert(not solo.checked)
solo:click()
assert(db.solo)
solo:click()
assert(not db.solo)
function W.setEnabled(value)
    db.paused=not value
    W.refreshEnabled()
end
assert(enabled.checked)
enabled:click()
assert(db.paused and not find("Button",630,21).enabled)
W.settings(db)
W.settings(db)
assert(WheelOfPainOptions.visible and not enabled.checked)
W.setEnabled(true)
assert(enabled.checked and find("Button",630,21).enabled)
local chatBox=find("Frame",24,518)
local zonesBox=find("Frame",248,518)
local transferBox=find("Frame",248,615)
assert(chatBox.y==zonesBox.y and chatBox.y-chatBox.height==transferBox.y-transferBox.height)
local randomPass=find("CheckButton",199,52)
local manualPass=find("CheckButton",293,52)
local oldTooltip=GameTooltip
GameTooltip={}
function GameTooltip:SetOwner(owner) self.owner=owner self.lines={} end
function GameTooltip:SetText(title) self.title=title end
function GameTooltip:AddLine(line) table.insert(self.lines,line) end
function GameTooltip:IsOwned(owner) return self.owner==owner end
function GameTooltip:Show() self.visible=true end
function GameTooltip:Hide() self.visible=false end
local function hover(c,expected,hint)
    c.scripts.OnEnter(c)
    assert(GameTooltip.visible and GameTooltip.lines[1]==expected and expected)
    assert(GameTooltip.lines[2]==hint)
    c.scripts.OnLeave(c)
    assert(not GameTooltip.visible)
end
for i,tip in ipairs({W.L.tipReroll,W.L.tipPass,W.L.tipAll}) do
    local c=find("CheckButton",7+192*(i-1),24)
    assert(c.extendRight>=c.Text:GetStringWidth())
    hover(c,tip)
end
assert(randomPass.disabledHover.visible and manualPass.disabledHover.visible)
hover(manualPass.disabledHover,W.L.tipChoose,W.L.tipEnablePass)
hover(randomPass.disabledHover,W.L.tipRandom,W.L.tipEnablePass)
assert(randomPass.checked and not manualPass.enabled)
find("CheckButton",199,24):click()
assert(not manualPass.disabledHover.visible and not randomPass.disabledHover.visible)
hover(randomPass,W.L.tipRandom)
hover(manualPass,W.L.tipChoose)
hover(find("Frame",604,101),W.L.tipManual)
hover(find("Frame",711,101),W.L.tipChance)
hover(find("CheckButton",388,24),W.L.tipWait)

hover(find("CheckButton",8,144),W.L.tipResult)
hover(find("CheckButton",8,173),W.L.tipDeath)
GameTooltip=oldTooltip
manualPass:click()
assert(manualPass.checked and not randomPass.checked)
find("Button",248,582):click()
assert(db.wheels[1].manualPass and W.decode(W.encode(db.wheels[1])).manualPass)
assert(not W.decode(W.encode(db.wheels[1],true)).manualPass)
randomPass:click()
find("CheckButton",199,24):click()
find("Button",248,582):click()
assert(not db.wheels[1].manualPass)
assert(WheelOfPainOptions.scripts.OnDragStart)
find("CheckButton",369,6):click()
find("EditBox",462,6):type("40,00")
assert(find("Label",462,38).value=="20")
find("CheckButton",130,24):click()
find("Button",248,582):click()
assert(db.wheels[1].chances[1]==4000 and not db.wheels[1].party)
find("Button",24,405):click()
find("EditBox",39,6):type("Test")
find("Button",431,582):click()
assert(db.active==2 and #db.wheels==2 and db.wheels[2].party)
find("Button",4,35):click()
assert(not find("CheckButton",130,24).checked and db.active==2)
find("EditBox",462,6):type("101")
find("Button",431,582):click()
assert(db.active==2 and db.wheels[1].chances[1]==4000)
find("Button",662,582):click()
find("CheckButton",7,24):click()
find("Button",431,582):click()
assert(db.active==1 and db.wheels[1].flags[1])
local function right(i)
    local b=find("Button",4,4+31*(i-1))
    b.scripts.OnClick(b,"RightButton")
end
local activate=find("Button",12,12)
local remove=find("Button",12,74)
local delete=find("Button",220,109)
db.history[1]={result="Test"}
right(2)
assert(activate.enabled and remove.enabled)
local started,preview
function W.startWheel(wheel,test) started,preview=wheel,test return "OK" end
find("Button",12,105):click()
assert(started==db.wheels[2] and db.active==1)
right(2)
activate:click()
assert(db.active==2)
find("Button",4,4):click()
find("Button",630,21):click()
assert(started==db.wheels[2])
right(1)
remove:click()
find("Button",22,109):click()
assert(#db.wheels==2 and db.active==2)
right(2)
find("Button",12,43):click()
find("EditBox",39,6):type("Draft")
right(2)
remove:click()
delete:click()
assert(#db.wheels==1 and db.active==1 and db.wheels[1].entries[1]=="Test")
assert(find("EditBox",39,6).value=="Draft")
find("Button",431,582):click()
assert(db.active==2)
find("Button",130,405):click()
delete:click()
assert(#db.wheels==1 and db.active==1 and db.history[1].result=="Test")
right(1)
assert(not remove.enabled)
find("Button",130,405):click()
assert(#db.wheels==1)
find("Frame",24,103).scripts.OnMouseUp(nil,"RightButton")
assert(not activate.enabled and not remove.enabled)
assert(not find("Button",12,105).enabled)
local panel=WheelOfPainOptions
local entry=find("EditBox",39,6)
entry:type("Unsaved")
do
    local widgetCount = #widgets
    W.settings(db, 3)
    assert(panel.visible and find("Button", 270, 60).bar.visible)
    panel.scripts.OnEvent(panel, "PLAYER_REGEN_DISABLED")
    local previousCombat = UnitAffectingCombat
    UnitAffectingCombat = function() return true end
    W.settings(db, 1)
    assert(not panel.visible)
    UnitAffectingCombat = previousCombat
    panel.scripts.OnEvent(panel, "PLAYER_REGEN_ENABLED")
    assert(panel.visible and find("Button", 270, 60).bar.visible)
    W.settings(db, 1)
    assert(#widgets == widgetCount and entry.value == "Unsaved")
    assert(db.wheels[1].entries[1] == "Test")
end
assert(find("Button",630,21).value==W.L.testDraft)
find("Button",630,21):click()
assert(preview and started.entries[1]=="Unsaved" and db.wheels[1].entries[1]=="Test")
right(1)
preview=false
find("Button",12,105):click()
assert(preview and started.entries[1]=="Unsaved")
panel.scripts.OnEvent(panel,"PLAYER_REGEN_DISABLED")
assert(not panel.visible)
panel.scripts.OnEvent(panel,"PLAYER_REGEN_ENABLED")
assert(panel.visible and entry.value=="Unsaved")
find("Button",823,13):click()
assert(panel.visible)
find("Button",22,93):click()
assert(entry.value=="Unsaved")
panel:Hide()
assert(panel.visible)
assert(find("Button",22,93).value==W.L.keepEditing)
assert(find("Button",416,93).value==W.L.discardClose)
find("Button",416,93):click()
assert(not panel.visible and db.wheels[1].entries[1]=="Test")
panel.scripts.OnEvent(panel,"PLAYER_REGEN_DISABLED")
panel.scripts.OnEvent(panel,"PLAYER_REGEN_ENABLED")
assert(not panel.visible)
W.settings(db)
assert(entry.value=="Test")
entry:type("Valid")
find("Button",24,405):click()
find("Button",823,13):click()
local saveClose=find("Button",212,93)
assert(saveClose.value==W.L.saveClose)
saveClose:click()
assert(panel.visible and #db.wheels==1 and db.wheels[1].entries[1]=="Test")
entry:type("New")
find("Button",823,13):click()
saveClose:click()
assert(not panel.visible and db.wheels[1].entries[1]=="Valid" and db.wheels[2].entries[1]=="New")
assert(db.active==1)
W.settings(db)
local add=find("Button",24,405)
local wheelName=find("EditBox",335,65)
local function row(i) return find("Button",4,4+31*(i-1)) end
add:click()
find("Button",130,405):click()
assert(not row(3).visible and #db.wheels==2)
add:click()
add:click()
wheelName:type("Edited")
right(3)
remove:click()
assert(not row(4).visible and row(3).visible and wheelName.value=="Edited")
find("Button",130,405):click()
assert(row(3).visible)
delete:click()
assert(not row(3).visible)
for i=1,5 do
    add:click()
    assert(wheelName.value==W.L.new.." "..(i+2),wheelName.value)
    entry:type("Draft "..i)
end
assert(#db.wheels==2)
row(5):click()
find("Button",248,582):click()
assert(#db.wheels==3 and db.wheels[3].entries[1]=="Draft 3")
local importBox
for _,obj in ipairs(widgets) do
    if obj.kind=="EditBox" and obj.scripts.OnCursorChanged then importBox=obj end
end
importBox:SetText("WOP1;000;Imported;Sample")
find("Button",14,107):click()
assert(#db.wheels==4 and db.wheels[4].name=="Imported")
row(8):click()
assert(entry.value=="Draft 5")
right(6)
remove:click()
delete:click()
assert(entry.value=="Draft 5")
row(6):click()
assert(entry.value=="Draft 4")
find("Button",662,582):click()
find("Button",823,13):click()
saveClose:click()
assert(#db.wheels==6 and db.wheels[5].entries[1]=="Draft 1" and db.wheels[6].entries[1]=="Draft 5")
assert(db.active==1 and not panel.visible)
W.settings(db)
for i=2,14 do db.wheels[i]=W.prepare(W.defaults().wheels[1]) end
db.active=11
local left=find("Frame",24,103)
left.scripts.OnMouseWheel(left,-10)
find("Button",4,4):click()
find("Button",630,21):click()
assert(started==db.wheels[11])
right(9)
find("Button",12,105):click()
assert(started==db.wheels[14])
local code
for _,obj in ipairs(widgets) do
    if obj.kind=="EditBox" and obj.scripts.OnCursorChanged then code=obj end
end
assert(code)
code:SetText("WOP1;000;Import;Erste;\r\nZweite")
find("Button",14,107):click()
assert(db.wheels[15].entries[2]=="Zweite")
find("Button",302,107):click()
assert(W.decode(code.value).name=="Import")
function methods:SetTexture(path) self.texture=path end
function methods:SetRotation(angle) self.angle=angle end
local clock=0
GetTime=function() return clock end
local a=W.fields(w)
W.animate("A",a,1,3,true,1,false,true)
for i=0,2 do
    clock=i
    WheelOfPainSpin.scripts.OnUpdate(WheelOfPainSpin)
    assert(find("Label",0,440).value==string.format(W.L.startsIn,3-i))
end
clock=0
W.animate("A",a,1,0)
assert(WheelOfPainSpin.width==552 and WheelOfPainSpin.height==534)
local inset=WheelOfPainSpin.backdrop.insets
assert(inset.top==5 and inset.bottom==5 and inset.left==5 and inset.right==5)
local hub=find("Texture",0,-26)
local dismiss=find("Button",0,-20)
assert(dismiss.value==W.L.close)
assert(hub.texture=="Interface\\AddOns\\WheelOfPain\\Icon")
local function mark(value)
    for _,obj in ipairs(widgets) do
        if obj.isSector and (obj.value==value or obj.value:gsub("\n"," ")==value) then return obj end
    end
    error("Missing label "..value)
end
for step=0,180 do
    clock=step/30
    WheelOfPainSpin.scripts.OnUpdate(WheelOfPainSpin)
    assert(hub.x==0 and hub.y==26 and hub.angle==nil)
    local m=mark(a[1])
    assert(math.abs(m.x*math.sin(m.angle)-(m.y-26)*math.cos(m.angle))<.001)
end
for i=1,#a do
    W.animate("A",a,i,0)
    WheelOfPainSpin.scripts.OnUpdate(WheelOfPainSpin)
    assert(find("Label",0,440).value==a[i])
    local winner=mark(a[i])
    assert(winner.x<0 and math.abs(winner.y-26)<.001)
    assert(math.cos(winner.angle)>.99999)
end
assert(dismiss.value==string.format(W.L.countdown,10))
clock=15.9
WheelOfPainSpin.scripts.OnUpdate(WheelOfPainSpin)
assert(dismiss.value==string.format(W.L.countdown,1))
assert(WheelOfPainSpin.visible)
clock=16
WheelOfPainSpin.scripts.OnUpdate(WheelOfPainSpin)
assert(not WheelOfPainSpin.visible)
local ten={entries={"Strafe weitergeben","Eine Minute rückwärts laufen","Glück gehabt",
    "Vier","Fünf","Sechs","Sieben","Acht","Neun","Zehn"},flags={}}
W.animate("A",W.fields(ten),2,10)
for step=0,120 do
    clock=10+step/20
    WheelOfPainSpin.scripts.OnUpdate(WheelOfPainSpin)
    local labels={}
    for _,m in ipairs(widgets) do
        if m.isSector and m.visible then
            local r=math.sqrt(m.x^2+(m.y-26)^2)
            local inner=r-m:GetStringWidth()/2
            assert(inner>=39.99 and r+m:GetStringWidth()/2<=183.01)
            assert(inner*math.tan(math.pi/10)>m:GetStringHeight()/2)
            assert(math.abs(m.x*math.sin(m.angle)-(m.y-26)*math.cos(m.angle))<.001)
            if step==120 then assert(math.cos(m.angle)>=-.001) end
            labels[#labels+1]=m
        end
    end
    assert(#labels==10)
end
assert(mark("Strafe weitergeben"))
assert(mark("Eine Minute rückwärts laufen"))
assert(find("Label",0,440).value==ten.entries[2])
W.animate("A",a,1,16,true)
clock=90
WheelOfPainSpin.scripts.OnUpdate(WheelOfPainSpin)
assert(WheelOfPainSpin.visible and dismiss.value==W.L.close and not WheelOfPainSpin.scripts.OnUpdate)
W.dismissWheel=W.stop
dismiss:click()
assert(not WheelOfPainSpin.visible)
function methods:GetParent() return Minimap end
Minimap=widget("Frame")
function Minimap:GetWidth() return 140 end
function Minimap:GetHeight() return 140 end
W.minimap(db)
local mini=WheelOfPainMinimapButton
assert(mini.width==32 and mini.height==32)
assert(mini.icon.width==22 and mini.icon.height==22)
assert(mini.icon.x==-0.5 and mini.icon.y==0.5)
Minimap=nil
methods.Raise=noop
methods.SetHeight=noop
local selectedPlayer
W.showPass({"one","two","three","four","five","six","seven","eight"},clock+15,
    function(p) selectedPlayer=p end)
find("Button",103,308):click()
find("Button",0,77):click()
assert(selectedPlayer=="eight")
W.hidePass()
assert(not WheelOfPainPass.visible)
methods.SetNumeric=noop
methods.SetMaxLetters=noop
methods.SetNumber=methods.SetText
function W.myName() return "A-Realm" end
W.initHistory(db)
entry:type("Entwurf vor Historie")
find("Button",361,60):click()
assert(panel.visible and not WheelOfPainHistory)
assert(find("CheckButton",12,32).Text.value==W.L.record)
local leftPane=find("Frame",0,43)
local rightPane=find("Frame",540,43)
assert(leftPane.width==525 and rightPane.width==280)
local function child(parent,kind,x,y)
    for _,v in ipairs(widgets) do
        if v.parent==parent and v.kind==kind and v.x==x and v.y==-y then return v end
    end
    error("missing child")
end
W.logSpin(db,w,"A-Realm","First",true,{},1)
W.logSpin(db,w,"B-Realm","Second",true,{},1)
local topSpin=child(leftPane,"Button",0,30)
local topRank=child(rightPane,"Button",0,30)
assert(topSpin.second.value=="Second")
topRank:click()
assert(topSpin.second.value=="First")
topRank:click()
assert(topSpin.second.value=="Second")
for i=1,14 do W.logSpin(db,w,"P"..i,"Spin "..i,true,{},1) end
leftPane.scripts.OnMouseWheel(leftPane,-1)
assert(topSpin.second.value=="Spin 13" and topRank.player=="A-Realm")
rightPane.scripts.OnMouseWheel(rightPane,-1)
assert(topRank.player=="B-Realm" and topSpin.second.value=="Spin 13")
find("Button",459,60):click()
local resetStats=find("Button",628,622)
local selector=find("Button",232,281)
assert(selector.value:find("A-Realm",1,true))
local playerMenu=find("Frame",232,311)
selector:click()
local chooseB=child(playerMenu,"Button",6,36)
chooseB:click()
assert(selector.value:find("B-Realm",1,true))
local totals,winners=W.awardData(db,3)
assert(#winners[1]==16 and totals["B-Realm"][1]==1)
assert(find("Button",235,35).caption.value:find("+15",1,true))
assert(db.allStats["B-Realm"])
resetStats:click()
assert(db.allStats["B-Realm"])
find("Button",361,60):click()
find("Button",459,60):click()
resetStats:click()
assert(db.allStats["B-Realm"])
resetStats:click()
assert(not next(db.allStats) and db.currentStats.totals["B-Realm"])
find("Button",361,60):click()
assert(find("Button",10,5).value==W.L.bothDays)
find("Button",24,60):click()
assert(panel.visible and entry.value=="Entwurf vor Historie")
W.openHistory(db)
assert(panel.visible and find("Button",361,60).bar.visible)
find("Button",24,60):click()
assert(panel.visible and entry.value=="Entwurf vor Historie")
find("Button",702,395):click()
assert(find("Button",88,512).value==W.L.close)
find("Button",88,512):click()
right(1)
find("Button",12,136):click()
assert(wheelName.value:find(W.L.copyName,1,true))
local shield=find("CheckButton",610,62)
local duration=find("Button",610,94)
assert(not duration.enabled)
shield:click()
assert(db.protection==30 and duration.enabled)
duration:click()
find("Button",7,64):click()
assert(db.protection==120 and duration.value=="120 s")
shield:click()
assert(db.protection==0 and not duration.enabled)
shield:click()
assert(db.protection==120)
CreateFrame=old

