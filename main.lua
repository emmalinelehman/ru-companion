local addon = ...
local frame = CreateFrame("Frame", nil, UIParent)
frame:EnableMouse(false)
frame:SetFrameStrata("LOW")
frame:Hide()
local sprite = frame:CreateTexture(nil, "ARTWORK")
sprite:SetAllPoints()
local path = "Interface\\AddOns\\"..addon.."\\art.tga"
local db, homeX, homeY, offset
local function move(x)
    if offset == x then return end
    offset=x
    frame:ClearAllPoints()
    frame:SetPoint("CENTER",UIParent,"CENTER",homeX+x*db.size/48,homeY)
end
local function bound(n,limit)
    return math.min(math.max(0,limit),math.max(-math.max(0,limit),n))
end
local refreshArt
local function layout()
    -- Keep the whole walk on screen, even after a UI scale change.
    homeX=bound(db.x, UIParent:GetWidth()/2-db.size*56/48-2)
    homeY=bound(db.y, UIParent:GetHeight()/2-db.size*32/48-2)
    frame:SetSize(db.size,db.size)
    local old=offset or 0
    offset=nil
    move(old)
    frame:SetShown(db.visible)
    if refreshArt then refreshArt() end
end
local function settings(saved)
    local defaults={size=48,x=470,y=-240,visible=true,walks=true,naps=true,fetches=true,soups=true,bowls=1,playful=true,rotation=""}
    if type(saved)=="table" then
        for k,v in pairs(defaults) do
            local value=saved[k]
            if type(value)==type(v) and value==value then defaults[k]=value end
        end
    end
    defaults.size=math.floor(math.min(192,math.max(24,defaults.size)))
    defaults.bowls=math.max(1, math.floor(math.min(defaults.bowls, 999999999)))
    db=defaults
    RuCompanionDB=db
end
local function say(msg) print("|cff86ceffRu|r "..msg) end
local function restricted(value)
    return issecretvalue and issecretvalue(value)
end
-- Each pair is a zero-based tile number and its hold in seconds.
local clips = {
    idle={0,.65,1,.20,2,.16,3,.22,4,.64,5,.06,6,.10,7,.45},
    settle={8,.48,9,.23,10,.36,11,.38},
    nap={12,.65,13,.56,14,.60,15,.68},
    wake={16,.20,17,.14,18,.24},
    alert={18,.45,19,.55,18,.45,19,.55},
    combat={18,.45,19,.55},
    cheer={20,.16,21,.11,22,.16,23,.16,20,.12,21,.11,22,.16,23,.44},
    sad={24,.42,25,.36,26,.40,27,.90},
    wait={27,1.4,26,.42,27,2.2},
}
-- Each planted paw travels one pixel per frame, opposite the frame motion.
local offsets = {}
local function route(name, direction)
    local clip, positions = {}, {}
    local function step(tile, hold, x)
        positions[#clip+1]=x
        clip[#clip+1]=tile
        clip[#clip+1]=hold
    end
    local out = direction==1 and 44 or 28
    local back = direction==1 and 28 or 44
    step(19,.16,0)
    step(out==44 and 61 or 60,.14,0)
    for n=0,31 do step(out+(n+2)%16,.06,direction*n) end
    step(out==44 and 61 or 60,.18,direction*32)
    step(0,.30,direction*32)
    step(back==44 and 61 or 60,.18,direction*32)
    for n=0,31 do step(back+(n+2)%16,.06,direction*(32-n)) end
    step(back==44 and 61 or 60,.14,0)
    clips[name],offsets[name]=clip,positions
end
route("left",-1)
route("right",1)
-- A single pass over all 62 tiles. Game events always take priority.
clips.test={}
offsets.test={}
local function preview(name)
    local start=#clips.test
    for i,v in ipairs(clips[name]) do
        clips.test[start+i]=v
        if offsets[name] then offsets.test[start+i]=offsets[name][i] end
    end
end
preview("idle")
preview("left")
preview("settle")
preview("nap")
preview("wake")
preview("alert")
preview("cheer")
preview("sad")
preview("wake")

local mode,index,remaining,quiet,nextWalk,napTime
local unlocked=false
local dead,fighting=false,false
-- Coordinates in sprite pixels. Soup uses a wider canvas for the bowl.
local soup=frame:CreateTexture(nil,"ARTWORK")
soup:SetTexture("Interface\\AddOns\\"..addon.."\\Soup.tga","CLAMP","CLAMP","NEAREST")
local border=frame:CreateTexture(nil,"OVERLAY",nil,1)
local icon=frame:CreateTexture(nil,"OVERLAY",nil,2)
local colors={[3]={.16,.54,1},[4]={.72,.32,1},[5]={1,.55,.08}}
local queue,active={},nil
local generation=0
local function place(texture,x,y,size)
    local scale=db.size/48
    texture:ClearAllPoints()
    texture:SetPoint("CENTER",frame,"CENTER",x*scale,y*scale)
    texture:SetSize(size*scale,size*scale)
end
clips.soup={}
for i=0,44 do
    table.insert(clips.soup,i)
    table.insert(clips.soup,i==0 and .65 or i==44 and .70 or i>34 and .12 or .09)
end
clips.fetch={}
offsets.fetch={}
local carry={}
local function fetchStep(tile,time,x,dx,dy)
    local index=#clips.fetch+1
    offsets.fetch[index]=x
    carry[index]={dx,dy}
    table.insert(clips.fetch,tile)
    table.insert(clips.fetch,time)
end
fetchStep(18,.25,0,43,-15)
fetchStep(61,.13,0,43,-15)
for n=0,31 do fetchStep(44+(n+2)%16,.045,n,43-n,-15) end
fetchStep(17,.13,32,9,-14)
fetchStep(16,.19,32,1,-13)
fetchStep(60,.15,32,-4,-5)
for n=0,31 do
    local phase=(n+2)%16
    local lift=phase%8>=3 and phase%8<=6 and 1 or 0
    fetchStep(28+phase,.045,32-n,-9,-6+lift)
end
fetchStep(60,.13,0,-6,-5)
fetchStep(0,.22,0,-3,-2)
for n=1,7 do fetchStep(0,.05,0,-3+3*n,-2-2*n+4*math.sin(n*math.pi/7)) end
fetchStep(0,.65,0,18,-16)
local tricks={
    paw={45,.12,46,.11,47,.18,48,.23,47,.2,48,.23,47,.40,46,.12,45,.12},
    sneeze={49,.38,50,.27,51,.09,52,.11,53,.22,49,.22},
    love={54,.17,55,.19,56,.19,57,.19,58,.21,59,.21,60,.22,61,.24}
}
for name,sequence in pairs(tricks) do clips[name]=sequence end
local extra=frame:CreateTexture(nil,"ARTWORK")
local trickPath="Interface\\AddOns\\"..addon.."\\Tricks.tga"
extra:SetTexture(trickPath,"CLAMP","CLAMP","NEAREST")
local poses={
    dream={0,.23,1,.23,2,.22,3,.22,4,.25,5,.32,0,.25,1,.2,2,.2,3,.2,4,.22,5,.35},
    tilt={8,.1,7,.10,6,.65,7,.1,8,.16,9,.1,10,.55,9,.1,8,.13},
    bow={11,.12,12,.09,13,.09,14,.09,15,.11,16,.16,17,.17,16,.16,17,.17,14,.1,12,.11,11,.12},
    stretch={14,.18,15,.2,16,.25,18,.85,16,.24,15,.17,14,.16,13,.16,12,.15,11,.14},
    belly={26,.16,27,.15,28,.20,29,.28,30,.14,31,.12,32,.12,33,.12,34,.2,35,.19,36,.19,37,.19,38,.26,35,.19,36,.19,37,.19,38,.36,33,.12,32,.12,31,.12,30,.14,29,.24,28,.16,27,.15,26,.16}
}
for name,sequence in pairs(poses) do clips[name]=sequence end
clips.zoomies={}
offsets.zoomies={}
local function dash(tile,x,hold)
    local sequence=clips.zoomies
    offsets.zoomies[#sequence+1]=x
    sequence[#sequence+1]=tile
    sequence[#sequence+1]=hold
end
dash(20,0,.13)
for _,leg in ipairs({{0,32},{32,-32},{-32,32},{32,0}}) do
    local direction=leg[2]>leg[1] and 1 or -1
    local first=direction==1 and 44 or 28
    dash(direction==1 and 61 or 60,leg[1],.065)
    for n=0,math.abs(leg[2]-leg[1])-2,2 do
        dash(first+(n+2)%16,leg[1]+direction*n,.033)
    end
end
dash(20,0,.12)
dash(21,0,.1)
dash(23,0,.18)
local tour,afterNap,inDream
local function sampleIcon()
    if C_Item and C_Item.GetItemIconByID then
        local iconID=C_Item.GetItemIconByID(6948)
        if not restricted(iconID) and iconID then return iconID end
    end
    return 134400
end
local function renderExtras(name,index,tile)
    local wide=name=="soup" or tricks[name]~=nil
    local special=poses[name]~=nil
    sprite:SetShown(not wide and not special)
    extra:SetShown(special)
    if special then
        place(extra,0,0,64)
        local x,y=tile%8,math.floor(tile/8)
        extra:SetTexCoord(x/8,(x+1)/8,y/8,(y+1)/8)
    end
    soup:SetShown(wide)
    icon:SetShown(name=="fetch")
    border:SetShown(name=="fetch" and not active.stick)
    if wide then
        place(soup,0,0,64)
        local x,y=tile%8,math.floor(tile/8)
        soup:SetTexCoord(x/8,(x+1)/8,y/8,(y+1)/8)
    elseif name=="fetch" then
        local p=carry[index]
        place(border,p[1],p[2],12)
        place(icon,p[1],p[2],active.stick and 64 or 10)
    end
end

local function display()
    local routeOffsets=offsets[mode]
    local tile=clips[mode][index]
    renderExtras(mode,index,tile)
    local x,y=tile%8*64+8,math.floor(tile/8)*64+8
    move(routeOffsets and routeOffsets[index] or 0)
    sprite:SetTexCoord(x/512,(x+48)/512,y/512,(y+48)/512)
    remaining=clips[mode][index+1]
end
refreshArt=function() if mode then renderExtras(mode,index,clips[mode][index]) end end
local function play(name,job)
    if active then
        if #queue<40 and not active.manual and not active.cameo and db.visible and (name=="combat" or name=="sad" or name=="cheer") then
            table.insert(queue,1,active)
        end
        active=nil
    end
    active=job
    mode,index=name,1
    display()
end
local function startExtra(job)

    if job.icon then
        if job.stick then
            icon:SetTexture(trickPath,"CLAMP","CLAMP","NEAREST")
            icon:SetTexCoord(0,.125,.375,.5)
        else
            icon:SetTexture(job.icon)
            icon:SetTexCoord(0,1,0,1)
        end
        local color=colors[job.quality]
        border:SetColorTexture(color[1],color[2],color[3],1)
        play("fetch",job)
    else
        play("soup",job)
    end
end
local function enqueue(job)
    if db.visible and #queue<40 then table.insert(queue,job) end
end
-- Match localized personal loot messages, including stacks.
local patterns={}
for _,key in ipairs({"LOOT_ITEM_SELF","LOOT_ITEM_SELF_MULTIPLE","LOOT_ITEM_PUSHED_SELF","LOOT_ITEM_PUSHED_SELF_MULTIPLE","LOOT_ITEM_BONUS_ROLL_SELF","LOOT_ITEM_BONUS_ROLL_SELF_MULTIPLE"}) do
    local pattern=_G[key]
    if pattern then
        pattern=pattern:gsub("%%%d+%$","%%"):gsub("([%.%+%-%*%?%[%]%(%)%^%$])","%%%1")
        patterns[#patterns+1]="^"..pattern:gsub("%%s",".+"):gsub("%%d","%%d+").."$"
    end
end
local soups={3663,13931,16166}
local counts,casts,losses={},{},{}
local function matchSoup(id)
    if casts[id] and losses[id] and math.abs(casts[id]-losses[id])<1.5 then
        casts[id],losses[id]=nil,nil
        if db.soups then enqueue({}) end
    end
end
local function checkBags(initial)
    if not (C_Item and C_Item.GetItemCount) then return end
    for _,id in ipairs(soups) do
        local count=C_Item.GetItemCount(id)
        if not restricted(count) and count then
            if initial then
                casts[id],losses[id]=nil,nil
            elseif counts[id] and count<counts[id] then
                losses[id]=GetTime()
                matchSoup(id)
            end
            counts[id]=count
        end
    end
end
local function foodCast(unit,_,spell)
    if not (C_Item and C_Item.GetItemSpell) then return end
    if restricted(unit) or unit~="player" or restricted(spell) or not spell or fighting then return end
    for _,id in ipairs(soups) do
        if losses[id] and GetTime()-losses[id]>1.5 then losses[id]=nil end
        if (counts[id] or 0)>0 or losses[id] then
            local _,foodSpell=C_Item.GetItemSpell(id)
            if not restricted(foodSpell) and foodSpell==spell then
                casts[id]=GetTime()
                matchSoup(id)
            end
        end
    end
end
local function loot(text)
    if restricted(text) or type(text)~="string" then return end
    local id=tonumber(text:match("|Hitem:(%d+)"))
    if not id then return end
    local own=false
    for _,pattern in ipairs(patterns) do
        if text:match(pattern) then own=true break end
    end
    if not own then return end
    for _,food in ipairs(soups) do
        if food==id then
            if db.soups then enqueue({}) end
            return
        end
    end
    if not db.visible or not db.fetches or not (C_Item and C_Item.GetItemInfo) then return end
    local token=generation
    local function resolve(attempt)
        if token~=generation or not db.visible or not db.fetches then return end
        local _,_,quality,_,_,_,_,_,_,texture=C_Item.GetItemInfo(id)
        if restricted(quality) or restricted(texture) then return end
        if (not quality or not texture) and attempt<5 and C_Timer and C_Timer.After then
            C_Timer.After(.4,function() resolve(attempt+1) end)
        elseif colors[quality] and texture and db.fetches then
            enqueue({icon=texture,quality=quality})
        end
    end
    resolve(0)
end

local nextPlay=math.random(22,44)
local bagTimer,bagWasOpen,bagCooldown=0,nil,0
local names={"bow","stretch","tilt","belly","zoomies","dream","paw","sneeze","love","stick","soup"}
local function activity(name)
    inDream=false
    afterNap=false
    if name=="stick" then startExtra({cameo=true,icon=trickPath,stick=true,quality=3})
    elseif name=="soup" then startExtra({cameo=true})
    elseif name=="fetch" then startExtra({manual=true,icon=sampleIcon(),quality=4})
    else play(name) end
end
local function spontaneous()
    nextPlay=math.random(45,85)
    local choices={}
    for _,name in ipairs(names) do
        if (name~="stick" or db.fetches) and (name~="soup" or db.soups)
            and (name~="zoomies" or db.walks) and (name~="dream" or db.naps) then
            choices[#choices+1]=name
        end
    end
    local unused={}
    for _,name in ipairs(choices) do
        if not db.rotation:find(","..name..",",1,true) then unused[#unused+1]=name end
    end
    if #unused==0 then db.rotation="" unused=choices end
    local name=unused[math.random(#unused)]
    db.rotation=db.rotation..","..name..","
    if name=="dream" then
        inDream=true
        play("settle")
    else activity(name) end
end
local function bagOpened(dt)
    bagTimer=bagTimer-dt
    if bagTimer>0 or type(IsBagOpen)~="function" then return false end
    bagTimer=.4
    local ok,open=pcall(IsBagOpen,0)
    if not ok then bagTimer=60 return false end
    if restricted(open) then return false end
    local changed=bagWasOpen==false and open
    bagWasOpen=not not open
    if changed and GetTime()>=bagCooldown and math.random(3)==1 then
        bagCooldown=GetTime()+45
        return true
    end
    return false
end
local function normal()
    tour=nil
    inDream=false
    afterNap=false
    nextWalk=math.random(45,85)
    quiet=math.random(90,180)
    play(dead and "wait" or fighting and "combat" or "idle")
end
local function walk()
    nextWalk=math.random(45,85)
    play(math.random(2)==1 and "left" or "right")
end
local function sleep() return mode=="nap" or mode=="settle" or mode=="dream" end
local function finish()
    if tour then
        local name=table.remove(tour,1)
        if name then activity(name) else normal() say("Tour complete.") end
    elseif mode=="dream" and inDream then
        inDream=false
        play("nap")
    elseif mode=="wake" and afterNap and db.playful and not fighting and not dead then
        quiet=math.random(90,180)
        afterNap=false
        play("stretch")
    elseif poses[mode] or mode=="zoomies" or tricks[mode] then
        play("idle")
    elseif mode=="soup" then
        if not active.cameo then db.bowls=db.bowls+1 end
        normal()
    elseif mode=="fetch" then
        local quality=active.quality
        active=nil
        if quality==5 then play("cheer") else play("idle") end
    elseif mode=="test" then
        nextPlay=math.random(22,44)
        say("Preview finished. If you saw all the poses, the artwork is loading.")
        normal()
    elseif offsets[mode] then play("idle")
    elseif mode=="settle" then
        napTime=math.random(12,25)
        inDream=inDream or (db.playful and math.random(2)==1)
        play(inDream and "dream" or "nap")
    elseif mode=="wake" or mode=="alert" or mode=="cheer" or mode=="sad" then
        normal()
    else play(mode) end
end
frame:SetScript("OnUpdate",function(_,dt)
    if not mode then return end
    if not tour and #queue>0 and not unlocked and not dead and not fighting and (mode=="idle" or sleep()) then
        startExtra(table.remove(queue,1))
        return
    end
    if not tour and mode=="idle" and not unlocked and not dead and not fighting then
        if db.playful then
            nextPlay=nextPlay-dt
            if nextPlay<=0 then spontaneous() return end
            if bagOpened(dt) then play("tilt") return end
        end
        if db.naps then
            quiet=quiet-dt
            if quiet<=0 then play("settle") return end
        end
        if db.walks then
            nextWalk=nextWalk-dt
            if nextWalk<=0 then walk() return end
        end
    elseif not tour and mode=="nap" then
        napTime=napTime-dt
        if napTime<=0 then afterNap=true play("wake") return end
    end
    remaining=remaining-math.min(dt,.25)
    while remaining<=0 do
        local extra=remaining
        index=index+2
        if index>#clips[mode] then finish() else display() end
        remaining=remaining+extra
    end
end)

frame:SetMovable(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart",function(self) if unlocked then self:StartMoving() end end)
frame:SetScript("OnDragStop",function(self)
    self:StopMovingOrSizing()
    local x,y=self:GetCenter()
    local ux,uy=UIParent:GetCenter()
    if x and ux then
        db.x,db.y=math.floor(x-ux+.5),math.floor(y-uy+.5)
    end
    offset=nil
    layout()
end)
local function setLock(open)
    tour=nil
    unlocked=open
    frame:EnableMouse(open)
    if open then
        play("idle")
        say("Drag Ru where you want him, then type /ru lock.")
    else
        say("Ru is locked in place. Clicks pass through him again.")
        normal()
    end
end

local function sync()
    local life=UnitIsDeadOrGhost("player")
    if not restricted(life) then dead=not not life end
    fighting=not not InCombatLockdown()
    normal()
end
local events={"CHAT_MSG_LOOT","BAG_UPDATE_DELAYED","PLAYER_ENTERING_WORLD","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED",
    "PLAYER_DEAD","PLAYER_ALIVE","PLAYER_UNGHOST","ENCOUNTER_END","UI_SCALE_CHANGED","DISPLAY_SIZE_CHANGED"}
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent",function(_,event,...)
    if event=="ADDON_LOADED" then
        if (...)~=addon then return end
        frame:UnregisterEvent(event)
        settings(RuCompanionDB)
        sprite:SetTexture(path,"CLAMP","CLAMP","NEAREST")
        layout()
        normal()
        frame:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED","player")
        for _,name in ipairs(events) do frame:RegisterEvent(name) end
    elseif event=="CHAT_MSG_LOOT" then loot(...)
    elseif event=="BAG_UPDATE_DELAYED" then checkBags(false)
    elseif event=="UNIT_SPELLCAST_SUCCEEDED" then foodCast(...)
    elseif event=="PLAYER_ENTERING_WORLD" then
        checkBags(true)
        sync()
        layout()
    elseif event=="UI_SCALE_CHANGED" or event=="DISPLAY_SIZE_CHANGED" then
        layout()
    elseif event=="PLAYER_DEAD" then
        tour=nil
        if unlocked then setLock(false) end
        dead=true
        play("sad")
    elseif event=="PLAYER_ALIVE" or event=="PLAYER_UNGHOST" then
        -- Releasing spirit can fire PLAYER_ALIVE while still a ghost.
        local life=UnitIsDeadOrGhost("player")
        if not restricted(life) then
            if life then
                if not dead then dead=true play("wait") end
            elseif dead then
                dead=false
                play("wake")
            end
        end
    elseif event=="PLAYER_REGEN_DISABLED" then
        tour=nil
        afterNap=false
        if unlocked then unlocked=false frame:StopMovingOrSizing() frame:EnableMouse(false) layout() end
        fighting=true
        if not dead then play(sleep() and "wake" or "combat") end
    elseif event=="PLAYER_REGEN_ENABLED" then
        fighting=false
        if not dead and mode~="cheer" then normal() end
    elseif event=="ENCOUNTER_END" and not dead then
        local success=select(5,...)
        if not restricted(success) and success==1 then tour=nil play("cheer") end
    end
end)

SLASH_RUCOMPANION1="/ru"
SLASH_RUCOMPANION2="/rucompanion"
SlashCmdList.RUCOMPANION=function(msg)
    if not db then return end
    local cmd,args=msg:lower():match("^%s*(%S*)%s*(.-)%s*$")
    if cmd=="" then
        tour=nil
        if not db.visible then
            db.visible=true
            sync()
            layout()
        elseif dead or fighting then
            say("Ru is busy right now. Type /ru help for commands.")
        else
            play("cheer")
        end
    elseif cmd=="unlock" or cmd=="lock" then
        if cmd=="unlock" and (dead or fighting) then say("Unlock when alive and out of combat.") return end
        if not db.visible then say("Type /ru show first.") return end
        setLock(cmd=="unlock")
    elseif cmd=="soupboy" then
        say("Bowls of soup stolen: "..db.bowls.."   Remorse shown: 0%")
    elseif cmd=="fetches" or cmd=="soups" then
        if cmd=="fetches" then generation=generation+1 end
        db[cmd]=not db[cmd]
        for i=#queue,1,-1 do
            if (cmd=="fetches")== (queue[i].icon~=nil) then table.remove(queue,i) end
        end
        say("Automatic "..cmd..(db[cmd] and " on" or " off"))
    elseif cmd=="tricks" then
        db.playful=not db.playful
        say("Spontaneous tricks "..(db.playful and "on" or "off"))
    elseif cmd=="tour" or cmd=="stick" or cmd=="zoomies" or poses[cmd] or tricks[cmd] or cmd=="fetch" or cmd=="soup" then
        if dead or fighting or unlocked or not db.visible then
            say("Show and lock Ru, then try again while alive and out of combat.")
            return
        end
        tour=nil
        if cmd=="tour" then
            tour={"right","bow","tilt","paw","sneeze","belly","zoomies","stick","fetch","soup","settle","nap","dream","wake","stretch","love","alert","cheer","sad","wake"}
            play("idle")
        elseif cmd=="soup" then startExtra({manual=true})
        else activity(cmd) end
    elseif cmd=="status" then
        local _,_,_,build=GetBuildInfo()
        say(("Ru Companion 2.0.1, Forever interface %s, %s, size %d, position %.0f %.0f"):format(
            tostring(build),db.visible and mode or "hidden",db.size,homeX,homeY))
        say("Walks "..(db.walks and "on" or "off")..", naps "..(db.naps and "on" or "off")..", tricks "..(db.playful and "on" or "off")..", loot "..(db.fetches and "on" or "off")..", soup "..(db.soups and "on" or "off"))
    elseif cmd=="show" or cmd=="hide" then
        db.visible=cmd=="show"
        if not db.visible then
            generation=generation+1
            queue={}
            tour=nil
            if unlocked then setLock(false) end
        end
        if db.visible then sync() end
        layout()
    elseif cmd=="move" then
        local x,y=args:match("^([+-]?%d+)%s+([+-]?%d+)$")
        if not x or #x>6 or #y>6 then say("Use /ru move 470 -240, or /ru unlock to drag him.") return end
        db.x,db.y=tonumber(x),tonumber(y)
        layout()
    elseif cmd=="size" then
        local size=tonumber(args)
        if not size or size<24 or size>192 or size~=math.floor(size) then
            say("Use /ru size 48 or a whole number from 24 to 192.") return
        end
        db.size=size
        layout()
    elseif cmd=="defaults" then
        generation=generation+1
        queue={}
        local bowls=db.bowls
        settings()
        db.bowls=bowls
        sync()
        layout()
    elseif cmd=="reset" then generation=generation+1 queue={} sync()
    elseif cmd=="walks" then
        db.walks=not db.walks
        nextWalk=math.random(45,85)
        if not db.walks and not tour and (mode=="left" or mode=="right" or mode=="zoomies") then play("idle") end
        say("Automatic walks "..(db.walks and "on" or "off"))
    elseif cmd=="auto" or cmd=="naps" then
        db.naps=not db.naps
        quiet=math.random(90,180)
        say("Automatic naps "..(db.naps and "on" or "off"))
    elseif cmd=="test" or cmd=="sleep" or cmd=="walk" or cmd=="wake" or cmd=="combat" or cmd=="cheer" or cmd=="sad" then
        if dead or fighting then say("Try previews when alive and out of combat.") return end
        if not db.visible then say("Type /ru show first.") return end
        if unlocked then say("Type /ru lock first.") return end
        tour=nil
        if cmd=="test" then
            say("Previewing idle, walk, nap, wake, combat, cheer and sad. Use /ru reset to stop.")
            play("test")
        elseif cmd=="walk" then
            quiet=math.random(90,180)
            walk()
        elseif cmd=="sleep" then play("settle")
        elseif cmd=="combat" then play("alert")
        else play(cmd) end
    else
        say("Ru Companion 2.0.1   /ru help   /rucompanion also works")
        say("/ru calls Ru over. /ru show or /ru hide changes visibility.")
        say("/ru tour plays everything. /ru test plays the original poses.")
        say("/ru reset stops playback and clears pending reactions.")
        say("Type /ru followed by one of these words")
        say("  paw, sneeze, love, bow, stretch, tilt, belly, zoomies")
        say("  walk, sleep, wake, dream, combat, cheer, sad")
        say("  stick fetches a stick. fetch previews loot. soup serves a bowl.")
        say("/ru soupboy shows the saved bowl count and remorse.")
        say("Toggle automatic behavior with /ru tricks, /ru walks, /ru naps (or /ru auto), /ru fetches and /ru soups.")
        say("/ru unlock to drag, then /ru lock. /ru move 470 -240 sets the position.")
        say("/ru size 48 changes the size (24 to 192).")
        say("/ru status shows settings. /ru defaults restores them and keeps the soup count.")
    end
end
