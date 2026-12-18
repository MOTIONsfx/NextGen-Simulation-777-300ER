-- Shared FMC RTE 1. Only EXEC publishes a lateral amendment to navigation.
-- Stations use decimal degrees. All distances are nautical miles.
B777Route = {}
local R = B777Route
routeIn = find_dataref("Strato/777/native/v1/route_in")
routeOut = find_dataref("Strato/777/native/v1/route_out")
routeState = find_dataref("Strato/777/fmc/route/state")
routeExec = find_dataref("Strato/777/fmc/route/exec")
routePower = find_dataref("sim/cockpit2/electrical/bus_volts")
routeBrightness = find_dataref("Strato/777/cdu_brt")
routeTo = find_dataref("Strato/777/fmc/route/to")
routeNext = find_dataref("Strato/777/fmc/route/next")
routeTime = find_dataref("sim/time/total_running_time_sec")
routeGS = find_dataref("sim/flightmodel/position/groundspeed")
routeVar = find_dataref("sim/flightmodel/position/magnetic_variation")
local active, draft, armed, pending, anchor, seq
local serial, revision, legToken = 0, 0, 0
local function token()
    serial=serial%15000000+1
    return serial
end
local function plane() return {lat=simDR_latitude,lon=simDR_longitude} end
local function openRoute() return draft or active end
local function reject(c,msg)
    if not c.dispMSG[1] or c.dispMSG[1].msg~=msg then c:notify("advs",msg) end
    return true
end
local function cancel()
    pending=nil
    routeIn[7]=0
end
local function resetLeg()
    routeIn[0]=0
    legToken,seq=0,nil
end
function R.reset()
    if R.terminal then R.terminal.reset() end
    if R.resetFixes then R.resetFixes() end
    active,draft,armed,anchor=nil,{legs={}},false,nil
    cancel()
    resetLeg()
    revision=revision+1
    for i=0,11 do routeState[i]=0 end
    routeExec[0],routeExec[1]=0,0
    routeTo,routeNext="",""
    R.resetGuidance()
    if B777VN then B777VN.reset() end
end
local function edit()
    if not draft then
        draft={origin=active.origin,dest=active.dest,legs={},limits={},dep=active.dep,arr=active.arr,
            hold=active.hold,company=active.company,number=active.number,missed=active.missed,top=active.top}
        -- Keep leg identity for the lateral worker. A draft has its own limits.
        for w,l in pairs(active.limits or {}) do draft.limits[w]=l end
        for i,w in ipairs(active.legs) do draft.legs[i]=w end
    end
    revision=revision+1
    return draft
end
local function status()
    return armed or (active and draft) or false
end
local function complete(r)
    return r.origin and r.dest and r.legs[1] and not r.legs[1].gap
end
local function execute(c)
    if pending or not status() or not complete(draft) then return reject(c,"INVALID ENTRY") end
    if #draft.legs>120 or (draft.hold and not draft.hold.exit and draft.hold.ppos and #draft.legs>111) then
        return reject(c,"ROUTE FULL")
    end
    if draft.hold and draft.hold.ppos and not draft.hold.exit and not R.terminal.holdPeriod(draft.hold) then
        return reject(c,"FMC BUSY")
    end
    if R.terminal then R.terminal.beforeCommit(draft,active) end
    if draft.direct or not active or draft.legs[1]~=active.legs[1] then
        anchor=R.commitAnchor(draft)
        R.newPath()
    elseif active.legs[2]~=draft.legs[2] then
        resetLeg()
    end
    local index=c.id=="fmsL" and 1 or 2
    if not active or active.dest~=draft.dest then B777DR_backend_arrIcao_in[index]=draft.dest.id end
    draft.direct=nil
    active,draft,armed=draft,nil,false
    if B777VN then B777VN.committed(active) end
    fmsModules.data.fltdep=active.origin.id
    fmsModules.data.fltdst=active.dest.id
    revision=revision+1
    return true
end

local function bearing(a,b)
    local p,q,d=math.rad(a.lat),math.rad(b.lat),math.rad(b.lon-a.lon)
    return math.deg(math.atan2(math.sin(d)*math.cos(q),
        math.cos(p)*math.sin(q)-math.sin(p)*math.cos(q)*math.cos(d)))%360
end
local function distance(a,b)
    local h=math.sin(math.rad(a.lat-b.lat)/2)^2+
        math.cos(math.rad(a.lat))*math.cos(math.rad(b.lat))*math.sin(math.rad(a.lon-b.lon)/2)^2
    return 6880.13*math.asin(math.sqrt(math.max(0,math.min(1,h))))
end
local function station(w) return w and not w.gap and w.id or "" end
-- The chord endpoints are solver inputs. CDU rows target real fixes.
function R.firstVisible(r)
    local i=1
    while r.legs[i] and r.legs[i].virtual do i=i+1 end
    return i
end
-- LNAV interface. The manipulator module posts switch events. Only this FMC
-- consumes the events and advances the committed route. Never fly the MOD list.
lnSwitch=find_dataref("Strato/777/afds/lnav/request")
lnCancel=find_dataref("Strato/777/afds/lnav/cancel")
lnTogaEvent=find_dataref("Strato/777/afds/lnav/toga_event")
lnState=find_dataref("Strato/777/afds/lnav/state")
lnBank=find_dataref("Strato/777/afds/lnav/bank")
lnLight=find_dataref("Strato/777/afds/lnav/light")
lnBox=find_dataref("Strato/777/afds/lnav/box")
lnHeading=find_dataref("sim/flightmodel/position/true_psi")
lnTrack=find_dataref("sim/flightmodel/position/hpath")
lnAGL=find_dataref("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot")
lnLoc=find_dataref("Strato/777/afds/loc")
lnAlign=find_dataref("Strato/777/fltInst/adiru/status")
lnFD1=find_dataref("Strato/777/mcp/flt_dir_pilot")
lnFD2=find_dataref("Strato/777/mcp/flt_dir_copilot")
lnAP=find_dataref("Strato/777/afds/engaged")
lnMap=find_dataref("Strato/777/fmc/route/map")
local lastPush,lastCancel,holding,boxUntil,lastGood,lastMap,prevSample
local lastToga,autoArm,goRequest
local lastPreview,mapSerial="",0
local function alertBoth(msg)
    for _,name in ipairs({"fmsL","fmsR"}) do
        local c=fmsModules[name]
        if c then reject(c,msg) end
    end
end
local function resetMode()
    lnState,lnBank,lnBox,lnLight=0,0,0,0
    if holding then resetLeg() end
    holding,boxUntil=nil,0
end
function R.resetGuidance()
    resetMode()
    lastToga,autoArm,goRequest=lnTogaEvent,nil,nil
    lastPush,lastCancel,lastGood,lastMap,prevSample=lnSwitch,lnCancel,routeTime,-1,nil
end
local function displace(p,deg,nm)
    local a,t,d=math.rad(p.lat),math.rad(deg),nm/3440.065
    local b=math.asin(math.sin(a)*math.cos(d)+math.cos(a)*math.sin(d)*math.cos(t))
    local dl=math.atan2(math.sin(t)*math.sin(d)*math.cos(a),math.cos(d)-math.sin(a)*math.sin(b))
    return {lat=math.deg(b),lon=(p.lon+math.deg(dl)+540)%360-180}
end
local function startPoint(r)
    if r.direct then
        if r.from then return r.from end
        if r.course then
            local w=r.legs[1]
            return displace(w,r.course-routeVar+180,math.min(5000,math.max(100,distance(plane(),w)+50)))
        end
        return plane()
    end
    return active and anchor or r.origin
end
function R.commitAnchor(r)
    if r.direct then return startPoint(r) end
    if simDR_onGround==1 then return (r.dep and r.dep.threshold) or r.origin end
    return plane()
end
function R.intercept(r,mag)
    if r.from then
        local b=displace(r.from,mag-routeVar,1500)
        b.id,b.ray=string.format("(%03d)",mag),true
        r.legs[1]=b
    end
    r.course=mag
    revision=revision+1
end
-- Publish two independently bounded paths as float arrays. A marker of -1
-- splits the polyline. Identifier bytes are packed in exact 24-bit integers.
local function writePath(offset,r,base)
    local count=0
    local function stationPoint(w,kind)
        if not w or count>=122 then return end
        local i=offset+1+5*count
        lnMap[i],lnMap[i+1]=w.lat or 0,w.lon or 0
        local id=w.id or ""
        local function pack(k)
            return (id:byte(k) or 0)*65536+(id:byte(k+1) or 0)*256+(id:byte(k+2) or 0)
        end
        lnMap[i+2],lnMap[i+3],lnMap[i+4]=kind,pack(1),pack(4)
        count=count+1
    end
    if r and r.legs[1] then
        stationPoint(base,0)
        for i,w in ipairs(r.legs) do
            stationPoint(w,w.gap and -1 or (w.ray or w.virtual or w.ca) and 3 or i==1 and 1 or 2)
            if r.hold and w==r.hold.fix and not r.hold.entered and not r.hold.exit and R.terminal then
                for _,p in ipairs(R.terminal.circuit(r.hold)) do stationPoint(p,3) end
                stationPoint(w,3)
            end
        end
    end
    lnMap[offset]=count
end
local function publish()
    local preview=R.terminal and R.terminal.holdPreview(active).."|"..R.terminal.holdPreview(draft) or ""
    if lastMap==revision and lastPreview==preview then return end
    lastPreview=preview
    writePath(2,active,anchor)
    writePath(614,draft,draft and startPoint(draft))
    lnMap[1]=active and 1 or armed and 2 or 0
    mapSerial=mapSerial%15000000+1
    lnMap[0]=mapSerial
    lastMap=revision
end
local function modes(w,valid)
    local press,cancel=lnSwitch~=lastPush,lnCancel~=lastCancel
    lastPush,lastCancel=lnSwitch,lnCancel
    local air=simDR_onGround==0
    local ready=lnAlign==2 and (lnFD1==1 or lnFD2==1 or lnAP==1)
    if autoArm then
        if cancel or press or not air or not ready or routeTime-autoArm>5 then
            autoArm=nil
        elseif lnLoc~=2 and w then
            lnState,autoArm=1,nil
        end
    end
    if cancel or lnLoc==2 or not ready then
        if press and not w then alertBoth("NO ACTIVE ROUTE") end
        resetMode()
        return
    end
    if press then
        if lnState==1 then resetMode(); return end
        if lnState==0 then
            if not w then alertBoth("NO ACTIVE ROUTE");return end
            if air and (not valid or (routeOut[37]==0 and routeOut[36]==0)) then
                alertBoth("NOT ON INTERCEPT HEADING")
                return
            end
            lnState=1
        end
    end
    if valid then lastGood=routeTime end
    if lnState==1 then
        if not w then resetMode();return end
        local eligible
        if R.terminal then eligible=R.terminal.nativeGate(2,active and active.missed) else eligible=lnAGL>50 end
        if air and eligible and valid and routeOut[37]==1 then
            lnState,boxUntil=2,routeTime+10
        end
    end
    if lnState==2 then
        if not air then resetMode();return end
        if holding then
            if legToken==0 then legToken=-token() end
            routeIn[1],routeIn[2]=holding,routeVar
            routeIn[18],routeIn[23]=lnHeading,routeTime
            routeIn[0]=legToken
            local age=routeTime-routeOut[40]
            if routeOut[0]==legToken and age>=-.05 and age<.6 then
                lnBank,lastGood=routeOut[34],routeTime
            elseif routeTime-lastGood>.7 then resetMode();return
            else lnBank=0 end
        elseif valid then
            lnBank=routeOut[34]
        elseif routeTime-lastGood>.7 then
            resetMode()
            return
        end
    else lnBank=0 end
    lnBox=routeTime<boxUntil and 1 or 0
    lnLight=lnState>0 and 1 or 0
end
local function navigation()
    local legs=active and active.legs or {}
    local w=legs[1]
    if not w or w.gap or not anchor then modes(nil,false);return end
    local here=plane()
    if w.ca and simDR_onGround==0 then
        if R.terminal.nativeGate(4,w.ca) then
            if draft and draft.legs[1]==w then table.remove(draft.legs,1) end
            table.remove(legs,1)
            anchor=here;revision=revision+1;resetLeg()
            return
        elseif distance(here,w)<.75 or (seq and seq.remaining<0) then
            R.terminal.extendCA(w,here)
            anchor=here;revision=revision+1;resetLeg()
        end
    end
    if legToken==0 then
        prevSample=nil
        legToken=token()
        routeIn[1],routeIn[2]=anchor.lat,anchor.lon
        routeIn[3],routeIn[4]=w.lat,w.lon
    end
    local nextFix=legs[2]
    if nextFix and nextFix.gap then nextFix=nil end
    if w.ca or (active.hold and active.hold.fix==w) then nextFix=nil end
    routeIn[5],routeIn[6]=here.lat,here.lon
    routeIn[17],routeIn[18],routeIn[19]=lnTrack,lnHeading,routeGS
    routeIn[20]=nextFix and 1 or 0
    routeIn[21],routeIn[22]=nextFix and nextFix.lat or 0,nextFix and nextFix.lon or 0
    routeIn[23]=routeTime
    routeIn[24],routeIn[25]=prevSample and prevSample.remaining or 0,prevSample and prevSample.range or 0
    routeIn[0]=legToken
    local age=routeTime-routeOut[40]
    local good=routeOut[0]==legToken and age>=-.05 and age<.6 and
        distance(here,{lat=routeOut[42],lon=routeOut[43]})<.15
    modes(w,good)
    if not good then
        if seq then seq.native=false end
        return
    end
    local old=prevSample
    seq={range=routeOut[1],track=routeOut[2],across=routeOut[3],remaining=routeOut[4],
        native=true,course=routeOut[32],lat=routeOut[42],lon=routeOut[43],time=routeOut[40]}
    if simDR_onGround~=0 or routeGS<15 or lnAlign~=2 or w.ray or w.ca then prevSample=nil;return end
    if old and old.time==seq.time then return end
    prevSample=seq
    if not old or seq.time<=old.time or seq.time-old.time>.7 or
       distance(old,seq)>.03+(seq.time-old.time)*routeGS/1300 or routeOut[44]~=1 then return end
    if active.hold and active.hold.fix==w and R.terminal then
        local h=active.hold
        local entry=R.terminal.holdEntry(h)
        local path=R.terminal.circuit(h)
        if #path==0 then
            resetMode();alertBoth("HOLD UNAVAILABLE");return
        end
        if #path+#legs>120 then
            resetMode();alertBoth("ROUTE FULL");return
        end
        h.lastEntry,h.entered=entry,true
        if draft and draft.hold and draft.hold.fix==w then draft.hold.entered=true end
        for i=#path,1,-1 do
            if draft and draft.legs[1]==legs[1] and not draft.direct then table.insert(draft.legs,1,path[i]) end
            table.insert(legs,1,path[i])
        end
        anchor=w;revision=revision+1;resetLeg();return
    end
    if draft and draft.legs[1]==w and not draft.direct then table.remove(draft.legs,1) end
    anchor=table.remove(legs,1)
    active.course,active.from=nil,nil
    if not nextFix and lnState==2 then
        holding=(lnHeading+routeVar)%360
        alertBoth(legs[1] and "DISCONTINUITY" or "END OF ROUTE")
    end
    revision=revision+1
    resetLeg()
end
function R.newPath()
    holding=nil
    lastGood=routeTime
    resetLeg()
end

function R.progress()
    if not active then return end
    local visible=R.firstVisible(active)
    local first,nextID=station(active.legs[visible]),station(active.legs[visible+1])
    if (active.hold and not active.hold.efc) or active.missed or (active.legs[1] and active.legs[1].ray) then
        return first,"-----",active.dest.id,nil
    end
    local p,total=plane(),0
    for _,w in ipairs(active.legs) do
        -- FCOM 11.42.3. PROGRESS assumes direct across gaps. LNAV never does.
        if not w.gap then total=total+distance(p,w); p=w end
    end
    if active.dest then total=total+distance(p,active.dest) end
    local wait=0
    if active.hold and R.terminal then
        local _,seconds=R.terminal.fixTime(active)
        wait=seconds or 0
    end
    return first~="" and first or "-----",nextID~="" and nextID or "-----",active.dest.id,total,wait
end

local function change(q,w)
    local c=q.c
    if q.rev~=revision then return reject(c,"REENTER") end
    if q.action then return q.action(c,w) end
    if q.field then
        if q.field=="origin" and active then return reject(c,"INVALID ENTRY") end
        if q.field=="origin" and openRoute().origin and openRoute().origin.id~=w.id then
            draft={legs={}}
            armed=false
        end
        local d=edit()
        if q.field=="dest" and d.dest and d.dest.id~=w.id then
            for i=#d.legs,1,-1 do
                if d.legs[i].side=="arr" or d.legs[i]==d.dest then table.remove(d.legs,i) end
            end
            d.arr=nil
        end
        d[q.field]=w
        -- The original runway entry handler expects an origin before activation.
        if q.field=="origin" then B777DR_backend_depIcao_in[c.id=="fmsL" and 1 or 2]=w.id end
    else
        local i=q.index
        local legs=openRoute().legs
        if not i or i>#legs+1 or (legs[i-1] and legs[i-1].gap) then return reject(c,"INVALID ENTRY") end
        if station(legs[i-1])==w.id then return reject(c,"INVALID ENTRY") end
        local found
        for j=i,#legs do
            if station(legs[j])==w.id and distance(w,legs[j])<0.05 then found=j;break end
        end
        local growth=(legs[i] and not legs[i].gap) and 2 or 1
        if (not found or q.outbound) and #legs+growth>120 then return reject(c,"ROUTE FULL") end
        if active and i==1 then
            local d=edit()
            d.direct,d.course,d.suggest,d.from=true,nil,nil,nil
            if q.outbound then
                d.from=w
                if not (d.legs[1] and d.legs[1].ray) then
                    if not d.legs[1] or not d.legs[1].gap then table.insert(d.legs,1,{gap=true}) end
                    table.insert(d.legs,1,{})
                end
                R.intercept(d,q.outbound)
                c.scratchpad=""
                return true
            end
            if found then
                local p=found==1 and anchor or legs[found-1]
                if p and not p.gap then d.suggest=math.floor((bearing(p,w)+routeVar)%360+.5) end
            end
        end
        if found==i then c.scratchpad="";return true end
        legs=edit().legs
        if found then
            for j=i,found-1 do table.remove(legs,i) end
        elseif legs[i] and legs[i].gap then
            legs[i]=w
        else
            if legs[i] then table.insert(legs,i,{gap=true}) end
            table.insert(legs,i,w)
        end
    end
    c.scratchpad=""
    return true
end
local function lookup(q,offset)
    pending=q
    q.token=token()
    q.start=routeTime
    q.offset=offset or 0
    q.choices=nil
    for i=1,5 do routeIn[7+i]=q.id:byte(i) or 0 end
    routeIn[13],routeIn[14]=q.ref.lat,q.ref.lon
    routeIn[15]=q.field and 1 or 0
    routeIn[16]=q.offset
    routeIn[7]=q.token
    return true
end
local function receive()
    local q=pending
    if not q then return end
    if q.c.currentPage~=q.page or q.c.pgNo~=q.pg or q.c.scratchpad~=q.full or q.rev~=revision then
        cancel()
        return
    end
    if q.choices then return end
    if routeOut[6]~=q.token then
        if routeTime-q.start>12 then
            cancel()
            reject(q.c,"NAV DATA UNAVAILABLE")
        end
        return
    end
    q.total=routeOut[7]
    q.choices={}
    for i=1,math.min(6,q.total-q.offset) do
        local j=8+4*(i-1)
        q.choices[i]={id=q.id,lat=routeOut[j],lon=routeOut[j+1],kind=routeOut[j+2],freq=routeOut[j+3]}
    end
    if q.total<2 then
        cancel()
        if q.total==0 then reject(q.c,"NOT IN DATABASE") else change(q,q.choices[1]) end
    end
end
function R.update()
    if not openRoute() then R.reset() end
    if lnTogaEvent~=lastToga then
        lastToga=lnTogaEvent
        if simDR_onGround==0 and active and R.terminal then
            goRequest={id=lnTogaEvent+1,time=routeTime,plan=active,cancel=lnCancel}
        end
    end
    if goRequest and (simDR_onGround~=0 or active~=goRequest.plan or lnCancel~=goRequest.cancel or
        routeTime-goRequest.time>.6 or routeTime<goRequest.time) then goRequest=nil end
    if goRequest and R.terminal.togaReady(goRequest.id) then
        goRequest=nil
        if R.terminal.nativeGate(6) then
            local nextPlan,continuous=R.terminal.goAround(active,anchor)
            if nextPlan then
                cancel()
                active,draft,armed=nextPlan,nil,false
                revision=revision+1
                R.newPath();resetMode()
                lastCancel,lastPush=lnCancel,lnSwitch
                if B777VN then B777VN.enterMissed(active.top) end
                if continuous then autoArm=routeTime else autoArm=nil;alertBoth("DISCONTINUITY") end
            elseif nextPlan==false then
                alertBoth("NO MISSED APPROACH")
            end
        end
    end
    if R.terminal then R.terminal.update() end
    receive()
    navigation()
    if B777VN then B777VN.update() end
    publish()
    if R.terminal then R.terminal.submitGuidance(active,draft,goRequest and goRequest.id) end
    local legs=active and active.legs or {}
    local visible=active and R.firstVisible(active) or 1
    routeTo,routeNext=station(legs[visible]),station(legs[visible+1])
    routeState[0]=active and 1 or 0
    routeState[1]=status() and 1 or 0
    routeState[2]=#legs
    routeState[3]=legs[1] and legs[1].gap and 1 or 0
    -- Keep real fix range through a mailbox handoff. The end of a conditional
    -- outbound ray is only a geometry aid, never an ETA or a distance to fly.
    local target=legs[1] and not legs[1].gap and not legs[1].ray and legs[1]
    routeState[4]=target and (seq and seq.native and seq.range or distance(plane(),target)) or 0
    routeState[5]=target and (seq and seq.native and seq.track or bearing(plane(),target)) or 0
    routeState[6]=seq and seq.across or 0
    routeState[7]=seq and seq.remaining or 0
    routeState[8]=seq and seq.native and 1 or 0
    routeState[9]=pending and 1 or 0
    routeState[10]=target and 1 or 0
    routeState[11]=revision
    -- Use the same dimmer range as the two aircraft CDU glass instruments.
    for i=0,1 do
        local powered=(routePower[i] or 0)>18
        routeExec[i]=status() and powered and (0.5+(routeBrightness[i] or 0)/46) or 0
    end
end

local function entry(c,index,field)
    local r=openRoute()
    local w=field and r[field] or r.legs[index]
    local s=c.scratchpad
    if s=="" then
        if not w or w.gap then return reject(c,"INVALID ENTRY") end
        c.scratchpad=w.id
        return true
    end
    if s=="DELETE" then
        c.scratchpad=""
        if index and r.hold and w==r.hold.fix and index==R.firstVisible(r) and active then
            if not r.legs[index+1] or r.legs[index+1].gap then return reject(c,"INVALID DELETE") end
            local d=edit()
            for j=1,index do table.remove(d.legs,1) end
            d.hold,d.direct=nil,true
            return true
        end
        if field or not w or w.gap or (index==1 and active) then return reject(c,"INVALID DELETE") end
        local legs=edit().legs
        table.remove(legs,index)
        if legs[index] and not legs[index].gap and not (legs[index-1] and legs[index-1].gap) then
            table.insert(legs,index,{gap=true})
        end
        return true
    end
    local full,outbound=s,nil
    if not field and R.offsetFix then
        local point=R.offsetFix(s,r)
        if point then return change({index=index,c=c,rev=revision},point) end
    end
    if active and index==1 and c.currentPage=="LEGS" then
        local ident,deg=s:match("^([A-Z0-9/]+)(%d%d%d)$")
        if ident and (ident=="P/P" or #s>5 or (not s:match("%d%d%d%d$") and #s>=4)) then
            outbound=tonumber(deg)
            if outbound>360 then return reject(c,"INVALID ENTRY") end
            s=ident
            if ident=="P/P" then
                return change({index=1,c=c,rev=revision,outbound=outbound},plane())
            end
        end
    end
    if not s:match("^[A-Z0-9]+$") or #s>5 or (field and #s~=4) then return reject(c,"INVALID ENTRY") end
    local ref=index and r.legs[index-1] or r.origin
    local q={c=c,page=c.currentPage,pg=c.pgNo,rev=revision,field=field,index=index,
        id=s,full=full,outbound=outbound,ref=ref and not ref.gap and ref or plane()}
    if not field then
        if index>#r.legs+1 then return reject(c,"INVALID ENTRY") end
        -- Copying a downstream identifier to an earlier row removes the intervening legs.
        for i=index,#r.legs do
            if station(r.legs[i])==s then return change(q,r.legs[i]) end
        end
        if r.dest and s==r.dest.id then return change(q,r.dest) end
    end
    return lookup(q)
end
function R.key(c,key)
    local page=c.currentPage
    local r=openRoute()
    if not r or c.id=="fmsC" then return false end
    local q=pending
    local row=tonumber(key:match("^[LR]([1-6])$"))
    if q and q.c==c then
        if key=="clear" then cancel(); c.scratchpad=""; return true end
        if not q.choices then return true end
        if key=="next" or key=="prev" then
            local pages=math.ceil(q.total/6)
            return lookup(q,6*((q.offset/6+(key=="next" and 1 or -1))%pages))
        end
        if row and q.choices[row] then
            cancel()
            return change(q,q.choices[row])
        end
        return true
    end
    if R.terminal and not pending and R.terminal.key(c,key,row) then return true end
    if page=="FIX" and R.fixKey and R.fixKey(c,key,row) then return true end
    if key=="exec" and status() then return execute(c) end
    if B777VN and B777VN.key(c,key) then return true end
    if page~="LEGS" and page~="RTE1" then return false end
    if key=="exec" then return reject(c,"INVALID ENTRY") end
    if key=="del" then
        if c.scratchpad=="" then c.scratchpad="DELETE" end
        return true
    end
    if key=="clear" and c.scratchpad=="DELETE" then c.scratchpad="";return true end
    if not row then return false end
    if pending then return reject(c,"FMC BUSY") end
    if key=="L6" and active and not draft then return reject(c,"KEY/FUNCTION INOP") end
    if key=="L6" and status() then
        if active then draft=nil end
        armed=false
        revision=revision+1
        return true
    end
    if key=="R6" and not active and not armed then
        if not complete(r) then return reject(c,"INVALID ENTRY") end
        armed=true
        revision=revision+1
        return true
    end
    if key=="R6" and page=="LEGS" and c.pgNo==1 and draft and draft.direct then
        local s=c.scratchpad
        local v=s=="" and (draft.course or draft.suggest) or (#s<=3 and s:match("^%d+$") and tonumber(s))
        if not v or v>360 then return reject(c,"INVALID ENTRY") end
        R.intercept(draft,v)
        c.scratchpad=""
        return true
    end
    if row==6 then
        fmsFunctions.setpage(c,page=="RTE1" and "LEGS" or "RTE1")
        return true
    end
    if page=="RTE1" and c.pgNo==1 then
        if key=="L1" or key=="R1" then return entry(c,nil,key=="L1" and "origin" or "dest") end
        return false
    end
    local pg=math.min(c.pgNo,fmsPages[page]:getNumPages(c.id))
    local index=(pg-(page=="LEGS" and 1 or 2))*5+row
    if page=="RTE1" and R.terminal then index=R.terminal.index(r,index) end
    if page=="LEGS" then
        local first=R.firstVisible(r)
        -- A direct-to at the top must also remove the hidden chord prefix.
        if not (first>1 and index==1 and key=="L1" and c.scratchpad~="" and c.scratchpad~="DELETE") then
            index=index+first-1
        end
    end
    if page=="LEGS" and key:sub(1,1)=="R" and B777VN then return B777VN.entry(c,index) end
    if (page=="LEGS" and key:sub(1,1)=="L") or (page=="RTE1" and key:sub(1,1)=="R") then
        return entry(c,index)
    end
    if page=="RTE1" and c.scratchpad=="DIRECT" and station(r.legs[index])~="" then
        c.scratchpad=""
        return true
    end
    return reject(c,"KEY/FUNCTION INOP")
end
function R.leave(c)
    if R.terminal and R.terminal.via and R.terminal.via.id==c.id then R.terminal.via=nil end
    if pending and pending.c==c then cancel();c.scratchpad="" end
end
function R.view()
    local r=openRoute() or {legs={}}
    return r,active,draft,status(),anchor,seq
end
function R.selection(id)
    if pending and pending.c.id==id and pending.choices then return pending end
end
R.distance=distance
R.bearing=bearing
R.plane=plane

R.amend=edit
R.forward=displace
function R.revision() return revision end
function R.replace(d)
    draft=d
    armed=active~=nil
    revision=revision+1
end
function R.resolve(c,airport,action)
    local id=c.scratchpad
    if pending or not id:match("^[A-Z0-9]+$") or #id>5 or (airport and #id~=4) then return reject(c,"INVALID ENTRY") end
    return lookup({c=c,id=id,full=id,ref=plane(),rev=revision,field=airport,page=c.currentPage,pg=c.pgNo,action=action})
end
function R.erase()
    if active then draft=nil end
    armed=false
    revision=revision+1
    return true
end
