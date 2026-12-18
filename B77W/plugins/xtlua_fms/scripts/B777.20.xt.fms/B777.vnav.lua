-- FMC VNAV: the FMC owns the active/MOD transaction and the AFDS mode
-- latches. Native code computes speed, vertical path and capture targets.
-- Distances are nautical miles, altitudes are feet and rates are ft/min.
B777VN={}
local V=B777VN
local R=B777Route
local function ref(k) return find_dataref("Strato/777/afds/vnav/"..k) end
vnInput=find_dataref("Strato/777/native/v1/vnav_in")
vnOutput=find_dataref("Strato/777/native/v1/vnav_out")
vnRequest=ref("request")
vnCancel=ref("cancel")
vnIntervene=ref("intervene")
vnOpen=ref("open")
vnState=ref("state")
vnPhase=ref("phase")
vnLight=ref("light")
vnBox=ref("box")
vnSpeed=ref("speed")
vnGoal=ref("altitude")
vnCommand=ref("fpm")
vnThrust=ref("thrust")
vnMach=ref("mach")
vnWindow=ref("blank")
vnDistance=ref("td_nm")
vnPath=ref("path")
vnDeviation=ref("deviation")
vnPointer=ref("marker")
vnTrack=ref("track")
vnAlert=ref("alert")
vnStamp=ref("stamp")
vnDisplay=ref("display_speed")
vnDisplayMach=ref("display_mach")
vnSelected=find_dataref("sim/cockpit2/autopilot/airspeed_dial_kts_mach")
vnSelectedMach=find_dataref("sim/cockpit/autopilot/airspeed_is_mach")
local function tape()
    if vnWindow==1 and vnSpeed>0 then
        vnDisplayMach=vnMach>0 and 1 or 0
        vnDisplay=vnMach>0 and vnMach or vnSpeed
    else
        vnDisplayMach,vnDisplay=vnSelectedMach,vnSelected
    end
end
vnAlt=find_dataref("sim/cockpit2/gauges/indicators/altitude_ft_pilot")
vnVsi=find_dataref("sim/cockpit2/gauges/indicators/vvi_fpm_pilot")
vnCas=find_dataref("sim/cockpit2/gauges/indicators/airspeed_kts_pilot")
vnPressure=find_dataref("sim/weather/aircraft/barometer_current_pas")
vnMcp=find_dataref("sim/cockpit/autopilot/altitude")
vnDial=find_dataref("sim/cockpit2/autopilot/airspeed_dial_kts")
vnMin=find_dataref("Strato/777/fctl/vmanuever")
vnMax=find_dataref("Strato/777/fctl/vmax")
vnV2=find_dataref("Strato/B777/airspeed/V2")
vnGS=find_dataref("Strato/777/afds/gs")
vnLanding=find_dataref("Strato/777/afds/land/phase")
vnGa=find_dataref("Strato/777/autothr/go_around")
vnAt=find_dataref("Strato/777/afds/fma/at_mode")
vnFlap=find_dataref("sim/cockpit2/controls/flap_handle_request_ratio")

local function bit(v) return v and 1 or 0 end
local function notify(msg)
    for _,id in ipairs({"fmsL","fmsR"}) do
        local c=fmsModules[id]
        if c and (not c.dispMSG or not c.dispMSG[1] or c.dispMSG[1].msg~=msg) then c:notify("advs",msg) end
    end
end
local function altitude(v)
    if not v then return end
    if v:match("^FL%d%d%d$") then v=v:sub(3) end
    if not v:match("^%d%d%d%d?%d?$") then return end
    local h=tonumber(v)*(#v==3 and 100 or 1)
    if h>=10 and h<=43100 then return h end
end
local function speed(v)
    if not v then return end
    local m=v:match("^M?%.(%d%d%d?)$")
    if m then
        local n=tonumber("."..m)
        if n>=.4 and n<=.89 then return n end
    elseif v:match("^%d%d%d$") then
        local n=tonumber(v)
        if n>=100 and n<=330 then return n end
    end
end
function V.parse(s,old)
    local a,h=s:match("^([^/]*)/([^/]*)$")
    if not h then h=s end
    local v=speed(a)
    if a and a~="" and not v then return end
    if h=="" and v and old then
        return {lo=old.lo,hi=old.hi,spd=v,phase=old.phase}
    end
    local left,right=h:match("^(.-A)(.-B)$")
    if not left then right,left=h:match("^(.-B)(.-A)$") end
    local lo,hi
    if left then
        lo,hi=altitude(left:sub(1,-2)),altitude(right:sub(1,-2))
        if not lo or not hi or lo>=hi then return end
    else
        local n,suffix=h:match("^(.-)([AB]?)$")
        local at=altitude(n)
        if not at then return end
        lo,hi=suffix=="B" and 0 or at,suffix=="A" and 50000 or at
    end
    return {lo=lo,hi=hi,spd=v or 0}
end
local function height(h)
    if h>=18000 and h%100==0 then return string.format("FL%03d",h/100) end
    return string.format("%04d",h)
end
local function fmt(v)
    if v<1 then return string.format(".%03d",math.floor(v*1000+.5)) end
    return string.format("%03d",math.floor(v+.5))
end
local function show(lim)
    if not lim then return "" end
    local lo,hi=lim.lo,lim.hi
    local function compact(n)
        return n%100==0 and string.format("%03d",n/100) or string.format("%04d",n)
    end
    local h=lo==0 and hi==50000 and "-----" or lo==hi and height(lo) or lo==0 and height(hi).."B" or hi==50000 and height(lo).."A"
        or compact(lo).."A"..compact(hi).."B"
    return (lim.spd>0 and fmt(lim.spd) or "---").."/"..h
end
local function value(r,w) return r and r.limits and r.limits[w] end
local focused,speedFix
function V.label(r,active,draft,w)
    local lim=value(r,w)
    local s=show(lim)
    if s=="" then return s end
    local color=(draft and lim~=value(active,w)) and "h" or
        (vnState>=2 and (w==focused or w==speedFix)) and "m" or nil
    return s,color
end
local function reject(c,msg) c:notify("entry",msg or "INVALID ENTRY");return true end
function V.entry(c,i)
    local r=R.view()
    local w=r.legs[i]
    if not w or w.gap or w.ray then return reject(c) end
    local old=value(r,w)
    local s=c.scratchpad
    if s=="" then
        if not old then return reject(c) end
        c.scratchpad=show(old):gsub("^%-%-%-/","/")
        return true
    end
    local lim
    if s=="DELETE" then
        if not old then return reject(c) end
    else
        lim=V.parse(s,old)
        if not lim then return reject(c) end
        if not lim.phase then
            local inbound=r.origin and R.distance(r.origin,w) or 0
            local outbound=r.dest and R.distance(w,r.dest) or 99999
            lim.phase=(vnPhase>=2 or inbound>outbound) and 2 or 1
        end
    end
    local d=R.amend()
    d.limits=d.limits or {}
    d.limits[w]=lim
    c.scratchpad=""
    return true
end
local lastPress,lastCancel,lastAlt,lastSpeed,opened,early,hold,ceiling
local epoch,lastPlan,lastLeg,lastPhase,lastReply,boxEnd,lastWarn,wasAirborne
local config,requestEarly,priorMcp,priorCruise
local gaId,gaInitial,gaSelected=0,0,0
local function invalidate()
    epoch=(epoch or 0)%15000000+1
    vnInput[0]=0
end
local function disengage()
    vnState,vnThrust,vnLight,vnBox,vnWindow,vnCommand,vnTrack=0,0,0,0,0,0,0
    hold,opened,early,requestEarly=nil,false,false,false
    boxEnd,lastWarn=0,0
    vnAlert=0
    invalidate()
end
function V.reset()
    gaInitial,gaSelected=0,0
    lastPress,lastCancel,lastAlt,lastSpeed=vnRequest,vnCancel,vnIntervene,vnOpen
    config={climb=300,climbM=.84,cruise=.84,descent=280,descentM=.84}
    vnPhase,vnGoal,vnSpeed,vnMach,vnPath,vnDistance,vnDeviation=1,0,0,0,0,99999,0
    vnPointer[0]=0
    lastPlan,lastLeg,ceiling,lastReply,lastPhase,wasAirborne=nil,nil,nil,-10,nil,false
    focused,speedFix=nil,nil
    disengage()
end
function V.committed(r)
    if r.performance then
        config=r.performance
        if config.alt then fmsModules.data.crzalt=tostring(config.alt);config.alt=nil end
        r.performance=nil
    end
    if r.startDescent then requestEarly=true;r.startDescent=nil end
    invalidate()
end
local function changePhase(p)
    if p==vnPhase then return end
    for _,id in ipairs({"fmsL","fmsR"}) do
        local c=fmsModules[id]
        if c and c.currentPage=="VNAV" and c.targetPage=="VNAV" and c.pgNo==vnPhase then
            c.targetpgNo=p
        end
    end
    vnPhase=p
end
function V.enterMissed(highest)
    disengage()
    gaId=gaId%15000000+1
    gaInitial,gaSelected=vnCas,vnSelectedMach==0 and vnSelected or 0
    ceiling,lastPlan,lastLeg=nil,nil,nil
    changePhase(1)
    local altitude=highest>=1000 and highest or vnMcp
    if altitude>=1000 and altitude<=43100 then fmsModules.data.crzalt=tostring(altitude) end
    vnPointer[0],vnDistance=0,99999
end
local function selector(r,cruise)
    if hold then
        if (vnPhase==1 and vnMcp>hold+5) or (vnPhase==3 and vnMcp<hold-5) then hold=nil;invalidate() end
        return
    end
    if vnPhase==2 then
        if vnMcp<cruise-50 and vnDistance<=50 then early=true;invalidate()
        elseif math.abs(vnMcp-cruise)>50 and vnMcp>=1000 and vnMcp<=43100 then
            fmsModules.data.crzalt=tostring(vnMcp)
            if vnMcp>cruise then changePhase(1) end
            invalidate()
        end
        return
    end
    for _,w in ipairs(r.legs) do
        if w.gap or w.ray then break end
        local l=value(r,w)
        if l and ((vnPhase==1 and l.phase==1) or (vnPhase==3 and l.phase==2)) then
            local h=vnPhase==1 and l.hi or l.lo
            if (vnPhase==1 and h>=vnAlt-100 and h<vnMcp) or (vnPhase==3 and h<=vnAlt+100 and h>vnMcp) then
                r.limits[w]=nil
                local _,_,d=R.view()
                if d and d.limits and d.limits[w]==l then d.limits[w]=nil end
                invalidate()
                return
            end
        end
    end
    if vnPhase==1 and vnMcp>cruise and vnMcp<=43100 then fmsModules.data.crzalt=tostring(vnMcp);invalidate() end
end
local function publishMarker(r,dist)
    vnPointer[0]=0
    if dist<0 or dist>2000 then return end
    local a=R.plane()
    for _,w in ipairs(r.legs) do
        if w.gap or w.ray then return end
        local nm=R.distance(a,w)
        if dist<=nm then
            local pos=R.forward(a,R.bearing(a,w),dist)
            vnPointer[1],vnPointer[2],vnPointer[0]=pos.lat,pos.lon,1
            return
        end
        dist=dist-nm
        a=w
    end
end
local function send(r,cruise)
    vnInput[0]=0
    local a,distance,count=R.plane(),0,0
    for _,w in ipairs(r.legs) do
        if w.gap or w.ray or count>=120 then break end
        distance=distance+R.distance(a,w)
        local i=32+count*5
        local l=value(r,w)
        vnInput[i]=distance
        vnInput[i+1],vnInput[i+2]=l and l.lo or 0,l and l.hi or 50000
        vnInput[i+3],vnInput[i+4]=l and l.spd or 0,l and l.phase or 0
        a,count=w,count+1
    end
    local t=vnPhase==1 and config.clbRestr or vnPhase==3 and config.desRestr
    vnInput[26],vnInput[27],vnInput[28]=r.missed and gaId or 0,lnAGL,vnFlap
    vnInput[29],vnInput[30],vnInput[31]=gaSelected,gaInitial,vnV2
    vnInput[1],vnInput[2],vnInput[3],vnInput[4]=routeTime,vnAlt,vnVsi,vnCas
    vnInput[5],vnInput[6],vnInput[7],vnInput[8]=routeGS*1.943844,vnPressure,cruise,vnMcp
    vnInput[9],vnInput[10],vnInput[11],vnInput[12]=vnPhase,vnMin,vnMax,opened and vnDial or 0
    vnInput[13],vnInput[14],vnInput[15]=config.climb,config.climbM,config.cruise
    vnInput[16],vnInput[17],vnInput[18]=config.descent,config.descentM,0
    vnInput[19],vnInput[20],vnInput[21],vnInput[22]=bit(early),count,hold or -1,ceiling or 0
    vnInput[23],vnInput[24],vnInput[25]=t and t.spd or 0,t and t.lo or 0,bit(vnAt~=0)
    vnInput[0]=epoch
end
local function messages(mask)
    if mask~=lastWarn and mask>0 then
        for k,msg in ipairs({"RESET MCP ALT","UNABLE NEXT ALT","DRAG REQUIRED","THRUST REQUIRED"}) do
            local key=2^(k-1)
            if mask%(2*key)>=key and lastWarn%(2*key)<key then notify(msg) end
        end
    end
    lastWarn=mask
    vnAlert=mask
end
function V.update()
    if not config then V.reset() end
    local _,r=R.view()
    tape()
    local w=r and r.legs[1]
    local press,cancel,intervene,window=vnRequest~=lastPress,vnCancel~=lastCancel,vnIntervene~=lastAlt,vnOpen~=lastSpeed
    lastPress,lastCancel,lastAlt,lastSpeed=vnRequest,vnCancel,vnIntervene,vnOpen
    local air=simDR_onGround==0
    local cruise=tonumber(fmsModules.data.crzalt)
    local ready=w and not w.gap and not w.ray and cruise and cruise>=1000 and cruise<=43100
    local enabled=lnAlign==2 and (lnFD1==1 or lnFD2==1 or lnAP==1)
    if not air and wasAirborne then
        disengage()
        changePhase(1)
        ceiling=nil
    end
    wasAirborne=air
    if not ready then
        if press or vnState>0 then notify(w and w.gap and "DISCONTINUITY" or not w and "NO ACTIVE ROUTE" or "PERF/VNAV UNAVAILABLE") end
        if vnState>0 then disengage() end
        vnInput[0],vnPointer[0],vnDistance=0,0,99999
        focused,speedFix=nil,nil
        tape()
        lastPlan,lastLeg=nil,nil
        return
    end
    if r~=lastPlan or w~=lastLeg or lastPhase~=vnPhase then
        if r==lastPlan and w~=lastLeg and vnPhase==3 then
            local passed=value(r,lastLeg)
            if passed and passed.hi<50000 then ceiling=math.min(ceiling or 50000,passed.hi) end
        end
        if r~=lastPlan and vnPhase~=3 then ceiling=nil end
        lastPlan,lastLeg,lastPhase=r,w,vnPhase
        invalidate()
    end
    local canSelect
    if R.terminal then canSelect=R.terminal.nativeGate(3) else canSelect=air and lnAGL>400 end
    if cancel or not enabled or vnGS==2 or vnLanding>=2 or (vnGa==1 and not r.missed)
        or (r.missed and not canSelect) then
        if vnState>0 then disengage() end
    elseif press then
        if vnState==1 then disengage()
        elseif vnState==0 then
            vnState,vnLight,lastReply=1,1,routeTime
            if air and math.abs(vnAlt-cruise)<100 then changePhase(2) end
            invalidate()
        end
    end
    if intervene and vnState>=2 then selector(r,cruise);cruise=tonumber(fmsModules.data.crzalt) end
    if requestEarly then
        early=vnMcp<cruise-50 and vnDistance<90000
        if not early then notify("RESET MCP ALT") end
        requestEarly=false
        invalidate()
    end
    if window and vnState>=2 then opened=not opened;invalidate() end
    if priorMcp~=vnMcp or priorCruise~=cruise then
        priorMcp,priorCruise=vnMcp,cruise
        invalidate()
    end
    local age=routeTime-vnOutput[1]
    if vnOutput[0]==epoch and age>=-.05 and age<.6 and vnOutput[3]>=2 and vnOutput[3]<=4 then
        lastReply=routeTime
        vnDistance,vnPath,vnDeviation=vnOutput[8],vnOutput[9],vnOutput[17]
        focused,speedFix=r.legs[vnOutput[10]],r.legs[vnOutput[11]]
        publishMarker(r,vnDistance)
        if air and (vnState>=2 or (vnState==1 and canSelect)) then
            local new=vnOutput[3]
            if new~=vnState then boxEnd=routeTime+10 end
            vnState=new
            changePhase(vnOutput[2])
            vnSpeed,vnGoal,vnCommand,vnThrust=vnOutput[4],vnOutput[5],vnOutput[6],vnOutput[7]
            vnMach=vnOutput[13]
            early=vnOutput[14]==1
            if vnState==4 then hold=vnGoal end
            vnTrack=bit(vnPhase==3 and vnOutput[15]==1)
            messages(vnOutput[12])
        end
    elseif vnState>0 and (routeTime-lastReply>.8 or routeTime<lastReply-.1) then
        disengage()
        vnPointer[0]=0
        notify("VNAV UNAVAILABLE")
    end
    vnStamp=routeTime
    vnWindow=bit(vnState>=2 and not opened)
    vnBox=bit(vnState>=2 and routeTime<boxEnd)
    tape()
    send(r,cruise)
end

-- FCOM 11.41/11.43 and AMM 34-61. The three VNAV pages share the RTE
-- execute light, so a single EXEC or ERASE resolves the complete amendment.
local function option(r)
    return r and r.performance or config
end
local function amend()
    local d=R.amend()
    if not d.performance then
        local p={}
        for k,v in pairs(config) do p[k]=v end
        p.alt=tonumber(fmsModules.data.crzalt)
        d.performance=p
    end
    return d.performance
end
local function schedule(p,i)
    if i==2 then return fmt(p.cruise) end
    local a,m=i==1 and p.climb or p.descent,i==1 and p.climbM or p.descentM
    return fmt(a)..(m>0 and "/"..fmt(m) or "")
end
function V.key(c,k)
    if c.currentPage~="VNAV" then return false end
    local r,act,draft=R.view()
    local page=c.pgNo
    local s=c.scratchpad
    if k=="del" and s=="" then c.scratchpad="DELETE";return true end
    if k=="L6" and draft and act then return R.erase() end
    if k=="R6" and page==3 then
        if vnPhase~=2 or not act or vnDistance>=90000 or vnMcp>=vnAlt-50 then return reject(c,"RESET MCP ALT") end
        R.amend().startDescent=true
        return true
    end
    if k~="L1" and k~="L2" and k~="L4" then return false end
    if not act then return reject(c,"NO ACTIVE ROUTE") end
    if k=="L1" then
        local h=altitude(s)
        if not h or h<1000 or vnPhase==3 or (vnPhase==1 and h<vnAlt-100) then return reject(c) end
        amend().alt=h
    elseif k=="L2" then
        local left,right=s:match("^([^/]+)/([^/]+)$")
        local a,m=speed(left or s),speed(right)
        if not a or (left and (not m or m>=1 or a<1 or page==2)) then return reject(c) end
        local p=amend()
        if page==2 then p.cruise=a
        else
            local name=page==1 and "climb" or "descent"
            p[name],p[name.."M"]=a<1 and 330 or a,m or (a<1 and a or 0)
        end
    elseif page~=2 then
        local key=page==1 and "clbRestr" or "desRestr"
        if s=="DELETE" then amend()[key]=nil
        else
            local v=V.parse(s)
            if not v or v.spd<100 or v.lo~=v.hi or v.lo>=(option(r).alt or tonumber(fmsModules.data.crzalt) or 0) then return reject(c) end
            amend()[key]=v
        end
    else return reject(c) end
    c.scratchpad=""
    return true
end
local function row(a,b)
    if #a+#b>24 then a=a:sub(1,24-#b) end
    return a..string.rep(" ",24-#a-#b)..b
end
local function pageLines(page,small)
    local r,active,draft,exec=R.view()
    local p=option(r)
    local heading=({"CLB","CRZ","DES"})[page]
    local limit=page==1 and p.clbRestr or page==3 and p.desRestr
    local f=focused and value(active,focused)
    local t=vnDistance<90000 and string.format("%.1fNM",math.max(0,vnDistance)) or "----"
    local title=(exec and "MOD " or active and "ACT " or "").."SEL "..heading
    local phase=vnPhase==page
    local goal=p.alt or tonumber(fmsModules.data.crzalt)
    local speedText=schedule(p,page)
    if small then
        return {"",row(" CRZ ALT","TO T/D"),"",row(" SEL SPD","TGT SPD"),"",row(" SPD TRANS","NEXT ALT"),"",row(" SPD RESTR","AT FIX"),"",row("","VERT DEV"),"","------------------------",""}
    end
    local right=page==3 and vnPhase==2 and vnDistance<90000 and "DES NOW>" or ""
    local left=active and draft and "<ERASE" or ""
    local target=phase and vnState>=2 and fmt(vnMach>0 and vnMach or vnSpeed) or "---"
    local tagged=row(speedText,target)
    if phase and vnState>=2 then tagged=tagged..";m"..string.format("%02d",#target) end
    return {row("     "..title,page.."/3"),"",row(goal and height(goal) or "*****",t),"",tagged,"",
        row(page==2 and "" or "250/10000",f and show(f) or "-----"),"",
        row(limit and show(limit) or page==2 and "" or "---/-----",f and focused.id or "-----"),"",
        row("",vnTrack==1 and string.format("%+.0fFT",vnDeviation) or "----"),"",row(left,right)}
end
fmsPages.VNAV=createPage("VNAV")
fmsFunctionsDefs.VNAV={}
function fmsPages.VNAV:getNumPages() return 3 end
function fmsPages.VNAV:getPage(pg) return pageLines(pg,false) end
function fmsPages.VNAV:getSmallPage(pg) return pageLines(pg,true) end
V.reset()
