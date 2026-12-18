AF_state=find_dataref("Strato/777/afds/state")
AF_frequency=find_dataref("Strato/777/afds/frequency")
AF_course=find_dataref("Strato/777/afds/course")
AF_tune_lock=find_dataref("Strato/777/afds/tune_lock")
AF_loc_light=find_dataref("Strato/777/afds/loc_light")
AF_app_light=find_dataref("Strato/777/afds/app_light")
AF_loc=find_dataref("Strato/777/afds/loc")
AF_gs=find_dataref("Strato/777/afds/gs")
AF_loc_valid=find_dataref("Strato/777/afds/loc_valid")
AF_gs_valid=find_dataref("Strato/777/afds/gs_valid")
AF_no_land=find_dataref("Strato/777/afds/no_land")
AF_caution=find_dataref("Strato/777/afds/caution")
AF_bus_request=find_dataref("Strato/777/afds/bus_request")
AF_ga_release=find_dataref("Strato/777/afds/ga_release")
AF_land_box=find_dataref("Strato/777/afds/land_box")
AF_early_gs=find_dataref("Strato/777/afds/early_gs")
AF_bank=find_dataref("Strato/777/afds/bank")
AF_target_vs=find_dataref("Strato/777/afds/target_vs")
AF_freeze=find_dataref("Strato/777/afds/freeze")
AF_hold_pitch=find_dataref("Strato/777/afds/hold_pitch")
AF_manual_l=find_dataref("Strato/777/afds/manual_l")
AF_manual_r=find_dataref("Strato/777/afds/manual_r")
AF_strike=find_dataref("Strato/777/afds/strike")
AF_hidden=find_dataref("Strato/777/afds/hidden")
AF_box=find_dataref("Strato/777/afds/box")
AF_input=find_dataref("Strato/777/native/v1/approach_in")
AF_output=find_dataref("Strato/777/native/v1/approach_out")
AF_ap=find_dataref("Strato/777/afds/engaged")
AF_pfc=find_dataref("Strato/777/fctl/pfc/mode")
AF_ground=find_dataref("sim/flightmodel/failures/onground_any")
AF_speed=find_dataref("sim/flightmodel/position/groundspeed")
AF_slope=find_dataref("sim/cockpit/radios/nav1_slope_degt")
AF_beam=find_dataref("sim/cockpit2/radios/actuators/nav1_course_deg_mag_pilot")
AF_radio=find_dataref("sim/cockpit2/radios/actuators/nav1_frequency_hz")
AF_height=find_dataref("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot")
AF_track=find_dataref("sim/cockpit2/gauges/indicators/ground_track_mag_pilot")
AF_heading=find_dataref("sim/cockpit2/gauges/indicators/heading_AHARS_deg_mag_pilot")
AF_roll=find_dataref("sim/cockpit2/gauges/indicators/roll_AHARS_deg_pilot")
AF_attitude=find_dataref("sim/cockpit2/gauges/indicators/pitch_AHARS_deg_pilot")
AF_hasLoc=find_dataref("sim/cockpit2/radios/indicators/nav1_display_horizontal")
AF_hasGs=find_dataref("sim/cockpit2/radios/indicators/nav1_display_vertical")
AF_x=find_dataref("sim/cockpit2/radios/indicators/nav1_hdef_dots_pilot")
AF_y=find_dataref("sim/cockpit2/radios/indicators/nav1_vdef_dots_pilot")
AF_dme=find_dataref("sim/cockpit2/radios/indicators/nav1_dme_distance_nm")
AF_hasDme=find_dataref("sim/cockpit2/radios/indicators/nav1_has_dme")
AF_radio2=find_dataref("sim/cockpit2/radios/actuators/nav2_frequency_hz")

-- B77W AFDS. Discrete transitions are pure functions of their mailbox
-- keys. XTLua owns switch events, beam history and all elapsed time.
local function bit(v)return v and 1 or 0 end
local function has(v,m)return math.floor(v/m)%2==1 end
local function clamp(x,a,b)return math.max(a,math.min(x,b)) end
local function angle(a,b)return (a-b+180)%360-180 end
local function loc(s)return s==2 or s==4 or s==6 end
local function gs(s)return s==5 or s==6 end
local function valid(x)return x==x and math.abs(x)<1e6 end

function AF_result(i,k)
    local request=k+1
    if AF_input[i]~=request then AF_input[i]=request end
    local result=AF_output[i]-request*4096-1
    if result>=0 and result<4095 and result%1==0 then return result end
end

local function selectMode(s,event,high,tuned,enabled)
    local r=AF_result(0,s+8*event+64*bit(high)+128*bit(tuned)+256*bit(enabled))
    if r then return r end
    if not enabled or event>=5 then return 0 end
    if event==1 then
        if s==0 then return tuned and 1 or 0 end
        if s==1 or s==3 or (s==2 and high) then return 0 end
    elseif event==2 then
        if s<3 then return tuned and (loc(s) and 4 or 3) or s end
        if s==3 or high then return 0 end
    elseif event==3 and loc(s) and not gs(s) then return 0
    elseif event==4 and gs(s) and not loc(s) then return 0 end
    return s
end

local function capture(s,lSignal,lAngle,lNear,gSignal,gAngle,gNear,early)
    local r=AF_result(1,s+8*bit(lSignal)+16*bit(lAngle)+32*bit(lNear)
        +64*bit(gSignal)+128*bit(gAngle)+256*bit(gNear)+512*bit(early))
    if r then return r end
    if s==0 then return 0 end
    local lateral=loc(s) or (lSignal and lAngle and lNear)
    if s<3 then return lateral and 2 or 1 end
    local vertical=gs(s) or (gSignal and gAngle and gNear and (loc(s) or early))
    return 3+bit(lateral)+2*bit(vertical)
end

local function indications(s,ap,fd,ra,roll)
    local r=AF_result(2,s+8*bit(ap)+16*bit(fd)+32*bit(ra<500)
        +64*bit(roll)+128*bit(ra<1500)+256*bit(ra<=600))
    if not r then
        local lock=roll or ((loc(s) or gs(s)) and (ap or fd and ra<500))
        local noLand=s>=3 and ap and ra<1500
        r=bit(lock)+2*bit(s==1 or s==2)+4*bit(s>=3)
            +8*bit(noLand)+16*bit(noLand and ra<=600 and s~=6)
    end
    AF_tune_lock=bit(has(r,1))
    AF_loc_light,AF_app_light=bit(has(r,2)),bit(has(r,4))
    AF_no_land=has(r,16) and 2 or bit(has(r,8))
end

local function demand(i,x,tight)
    local scale=i==3 and 10 or 100
    local v=clamp(math.floor(x*scale+.5),-512,511)
    local r=AF_result(i,v+512+1024*bit(tight))
    if r then return (r-512)/scale end
    local limit=i==3 and (tight and 150 or 250) or (tight and 60 or 120)
    return clamp(v,-limit,limit)/scale
end

local function axis()
    return {ready=0,loss=0,box=0,rate=0,tracked=false,marked=false}
end
local mode,events,L,G,oldTune,oldCourse,bank,refPitch,gaHold,isolate
-- XTLua can supply a numeric placeholder until the post-load relink.
-- Reset local history immediately, then initialize the array slots on
-- the first frame in which all three display arrays exist.
local linked=false
local function clearAxes()
    if type(AF_box)~="table" or type(AF_strike)~="table" or type(AF_hidden)~="table" then return false end
    for j=0,1 do AF_hidden[j],AF_strike[j],AF_box[j]=0,0,0 end
    return true
end
dofile("autoland.lua")
AF_lnav=find_dataref("Strato/777/afds/lnav/state")
local priorLnav=0
function AF_start()
    priorLnav=AF_lnav
    AL_reset()
    isolate=false
    AF_manual_l,AF_manual_r=0,0
    AF_loc_valid,AF_gs_valid,AF_bank,AF_target_vs,AF_hold_pitch,AF_freeze,AF_land_box=0,0,0,0,0,0,0
    linked=clearAxes()
    mode,events,L,G,oldTune,oldCourse,bank,refPitch,gaHold=0,{},axis(),axis(),0,0,0,0,0
    AF_state,AF_loc,AF_gs,AF_tune_lock,AF_loc_light,AF_app_light=0,0,0,0,0,0
    AF_no_land,AF_caution,AF_bus_request,AF_ga_release=0,0,0,0
end
AF_start()

function AF_press(event)
    -- Retain edge order even when two presses occur between flight loops.
    events[#events+1]=event
end

local function sample(a,ok,d,dt)
    if not ok then a.ready,a.rate,a.last=0,0,nil return end
    local jump=a.last and math.abs(d-a.last) or 0
    if jump>math.max(.6,dt*4) then a.ready,a.rate=0,0 end
    if a.ready>0 then
        a.rate=a.rate+(clamp((d-a.last)/dt,-2,2)-a.rate)*(1-math.exp(-dt/.5))
    end
    a.last=d
    a.ready=math.min(1,a.ready+dt)
end

local function supervise(j,a,active,live,ap,dt)
    a.loss=active and not live and a.loss+dt or 0
    -- Persistence estimates, not AFDC certification thresholds.
    local bar=a.loss>=1-1e-6
    local warn=a.loss>=3-1e-6
    local r=AF_result(5+j,bit(active)+2*bit(live)+4*bit(bar)+8*bit(ap)+16*bit(warn))
    if not r then
        r=active and not live and (1+2*bit(bar)+4*bit(bar and ap)+8*bit(bar and ap and warn)) or 0
    end
    if not active then a.box=0
    elseif not a.tracked or (a.marked and live) then a.box=10
    else a.box=math.max(0,a.box-dt) end
    a.tracked,a.marked=active,has(r,2)
    AF_hidden[j],AF_strike[j]=bit(has(r,2)),bit(has(r,4))
    AF_box[j]=bit(a.box>1e-6 and not a.marked)
    return has(r,1),has(r,8)
end

function AF_update(dt)
    if not linked then
        linked=clearAxes()
        if not linked then return end
    end
    if dt<=0 or type(AF_input)~="table" or type(AF_output)~="table" then return end
    if type(AL_afdc_fail)~="table" or type(AL_engines)~="table" or type(AL_ra_fail)~="table"
        or type(AL_mmr_fail)~="table" or type(AL_backdrive_fail)~="table" then return end
    dt=math.min(dt,.25)
    local ap=AF_ap==1
    local fd=B777DR_ap_fltDir_sw_capt==1 or B777DR_ap_fltDir_sw_fo==1
    local ground=AF_ground==1
    local ra=AL_height()
    local speed=valid(AF_speed) and math.max(0,AF_speed*1.94384449) or 0
    local f,course=AF_frequency,AF_course
    local tuned=f>=10810 and f<=11195 and f%20>=10 and f%5==0 and course>=0 and course<=360
    local changed=oldTune~=f or oldCourse~=course
    if changed then L.ready,G.ready,L.last,G.last=0,0,nil,nil end
    oldTune,oldCourse=f,course
    local healthy=valid(AF_track) and valid(AF_heading)
    local diff=healthy and angle(course,AF_track) or 180
    -- Use the selected receiver front course and live flags, never a parked zero CDI.
    AF_manual_l,AF_manual_r=bit(tuned and AF_radio==f),bit(tuned and AF_radio2==f)
    local selected,beam,horiz,vert,dx,dy=AL_radio()
    local receiver=selected and healthy and valid(beam) and math.abs(angle(beam,course))<5
    local localizer=receiver and horiz==1 and valid(dx) and math.abs(dx)<=2.55
    local vertical=receiver and vert==1 and valid(dy) and math.abs(dy)<=2.55
    sample(L,localizer,dx,dt)
    sample(G,vertical,dy,dt)
    local lOk=L.ready>=.25-1e-6
    local gOk=G.ready>=.25-1e-6
    local x,y=L.last or 0,G.last or 0
    local range=AF_hasDme==1 and valid(AF_dme) and AF_dme>.1 and AF_dme or nil
    local effective=clamp(range or ra/318,1,25)
    -- Lead a closing beam by a bounded part of the estimated turn radius.
    -- Guidance gains, dwell and range scaling are simulator approximations.
    local theta=math.rad(math.min(math.abs(diff),90))
    local radius=(speed*.514444)^2/(9.80665*math.tan(math.rad(20)))
    local lead=clamp(radius*(1-math.cos(theta))/(effective*1852*.01745),.22,1.65)
    local lNear=math.abs(x)<=lead and (x*L.rate<=.012 or math.abs(x)<.08)
    local gNear=math.abs(y)<=clamp(.18+math.abs(G.rate)*2,.18,.52)
        and (y*G.rate<=.008 or math.abs(y)<.06)
    local enabled=(ap or fd) and (not ground or (AL_committed==1 and ap)) and AF_pfc==1 and simDR_bus_volts[0]>0
    if AF_lnav>0 and priorLnav==0 and mode==3 then AF_press(2) end
    priorLnav=AF_lnav
    local previous=mode
    gaHold=math.max(0,gaHold-dt)
    if changed and (loc(mode) or gs(mode)) then AF_press(6) end
    if #events==0 then mode=selectMode(mode,0,ra>1500,tuned,enabled) end
    for _,e in ipairs(events) do
        if e==5 and ground and AL_committed==1 then e=0 end
        if e==5 and gs(mode) then gaHold=.5 end
        if e==5 and mode>=3 and ap and ra<=400 then isolate=true end
        mode=selectMode(mode,e,ra>1500,tuned,enabled)
    end
    if #events>0 then events={} end
    AF_ga_release=bit(gaHold>0)
    mode=capture(mode,lOk and speed>30,math.abs(diff)<120,lNear,
        gOk and speed>30,math.abs(diff)<80,gNear,AF_early_gs==1)
    local lateral,pitch=loc(mode),gs(mode)
    if lateral and not loc(previous) then
        simDR_ap_heading=course%360
        bank=valid(AF_roll) and clamp(AF_roll,-25,25) or 0
    end
    if pitch and not gs(previous) then refPitch=valid(AF_attitude) and AF_attitude or 0 end
    local badL,warnL=supervise(0,L,lateral,lOk,ap,dt)
    local badG,warnG=supervise(1,G,pitch,gOk or AL_committed==1,ap,dt)
    AF_caution=bit(warnL or warnG)
    indications(mode,ap,fd,ra,ground and localizer and math.abs(angle(course,AF_heading))<=45 and speed>40)
    if not ap or ra>400 or ground or not enabled then isolate=false end
    AF_bus_request=bit((mode>=3 and ap) or isolate)
    AF_state=mode
    AF_loc=lateral and 2 or bit(mode>0)
    AF_gs=pitch and 2 or bit(mode>=3)
    AF_loc_valid,AF_gs_valid=bit(lOk),bit(gOk)
    -- Positive deflection is fly right / fly up, matching the PFD pointers.
    local desired=demand(3,1.4*(diff+clamp(x*9+L.rate*3,-22,22)),ra<1000)
    if lateral and badL and valid(AF_roll) then bank=clamp(AF_roll,-25,25)
    elseif lateral and not badL then bank=bank+clamp(desired-bank,-5*dt,5*dt) end
    if not lateral then bank=0 end
    AF_bank=bank
    local slope=math.abs(AF_slope)
    if not valid(slope) or slope<1 or slope>6 then slope=3 end
    local correction=demand(4,y*2.4+G.rate*1.2,ra<1000)
    AF_target_vs=pitch and clamp(-speed*101.2686*math.tan(math.rad(slope-correction)),-2400,0) or 0
    if pitch and not badG and valid(AF_attitude) then refPitch=AF_attitude end
    AF_freeze=bit(badG)
    AF_hold_pitch=refPitch
    AL_update(dt,mode,ap,ra,ground,speed,badL,badG,x,L.rate)
end
