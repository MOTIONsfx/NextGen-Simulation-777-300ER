AL_status=find_dataref("Strato/777/afds/land/status")
AL_available=find_dataref("Strato/777/afds/land/available")
AL_phase=find_dataref("Strato/777/afds/land/phase")
AL_no_three=find_dataref("Strato/777/afds/land/no_three")
AL_idle=find_dataref("Strato/777/afds/land/idle")
AL_trip=find_dataref("Strato/777/afds/land/trip")
AL_flare_height=find_dataref("Strato/777/afds/land/flare_height")
AL_decrab=find_dataref("Strato/777/afds/land/decrab")
AL_yaw=find_dataref("Strato/777/afds/land/yaw")
AL_steer=find_dataref("Strato/777/afds/land/steer")
AL_align_bank=find_dataref("Strato/777/afds/land/align_bank")
AL_lost=find_dataref("Strato/777/afds/land/lost")
AL_flare_box=find_dataref("Strato/777/afds/land/flare_box")
AL_roll_box=find_dataref("Strato/777/afds/land/roll_box")
AL_pitch_cmd=find_dataref("Strato/777/afds/land/pitch_cmd")
AL_touch=find_dataref("Strato/777/afds/land/touch")
AL_committed=find_dataref("Strato/777/afds/land/committed")
AL_inertial_fail=find_dataref("Strato/777/afds/land/inertial_fail")
AL_inertial_status=find_dataref("Strato/777/afds/land/inertial_status")
AL_afdc_fail=find_dataref("Strato/777/afds/land/afdc_fail")
AL_ra_fail=find_dataref("Strato/777/afds/land/ra_fail")
AL_mmr_fail=find_dataref("Strato/777/afds/land/mmr_fail")
AL_backdrive_fail=find_dataref("Strato/777/afds/land/backdrive_fail")
AL_input=find_dataref("Strato/777/native/v1/autoland_in")
AL_output=find_dataref("Strato/777/native/v1/autoland_out")
AL_isolated=find_dataref("Strato/777/electrical/autoland_isolated")
AL_adiru=find_dataref("Strato/777/fltInst/adiru/status")
AL_tac=find_dataref("Strato/777/fctl/ace/rud_trim_auto")
AL_engines=find_dataref("sim/flightmodel/engine/ENGN_running")
AL_height_r=find_dataref("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_copilot")
AL_vvi=find_dataref("sim/cockpit2/gauges/indicators/vvi_fpm_pilot")
AL_beam2=find_dataref("sim/cockpit2/radios/actuators/nav2_course_deg_mag_copilot")
AL_nav1=find_dataref("sim/operation/failures/rel_nav1")
AL_nav2=find_dataref("sim/operation/failures/rel_nav2")
AL_ra1=find_dataref("sim/operation/failures/rel_pil_radalt")
AL_ra2=find_dataref("sim/operation/failures/rel_cop_radalt")
AL_servo_fail=find_dataref("sim/operation/failures/rel_auto_servos")
AL_x2=find_dataref("sim/cockpit2/radios/indicators/nav2_hdef_dots_copilot")
AL_y2=find_dataref("sim/cockpit2/radios/indicators/nav2_vdef_dots_copilot")
AL_hasLoc2=find_dataref("sim/cockpit2/radios/indicators/nav2_display_horizontal")
AL_hasGs2=find_dataref("sim/cockpit2/radios/indicators/nav2_display_vertical")

-- ATA 22 automatic landing. XTLua owns elapsed time and edge order.
-- AFDC, radio, receiver and backdrive fault arrays use L, C, R.
local function bit(v)return v and 1 or 0 end
local function limit(v,a,b)return math.min(b,math.max(a,v))end
local function finite(v)return v==v and math.abs(v)<1000000 end
local function diff(a,b)return (a-b+180)%360-180 end
local function sign(x)return x<0 and -1 or 1 end
local function count(a)return bit(a[0]>0)+bit(a[1]>0)+bit(a[2]>0)end
function AL_result(i,key)
    if type(AL_input)~="table" or type(AL_output)~="table" then return nil end
    local request=key+1
    if AL_input[i]~=request then AL_input[i]=request end
    local code=AL_output[i]-4096*request-1
    if code>=0 and code<4095 and code%1==0 then return code end
end

local shown,phase,hadLand,hadTriple,lockedOut
local lastHeight,sink,startSink,entryHeight,initialCrab,crabCommand
local statusTimer,flareTimer,rollTimer,armedTime,loss,retard
function AL_reset()
    shown,phase,hadLand,hadTriple,lockedOut=0,0,false,false,false
    lastHeight,sink,startSink,entryHeight,initialCrab,crabCommand=nil,0,0,0,nil,0
    statusTimer,flareTimer,rollTimer,armedTime,loss,retard=0,0,0,0,0,false
    AL_status,AL_available,AL_phase,AL_no_three,AL_idle,AL_trip=0,0,0,0,0,0
    AL_flare_height,AL_decrab,AL_yaw,AL_steer,AL_align_bank,AL_lost=0,0,0,0,0,0
    AL_flare_box,AL_roll_box,AL_pitch_cmd,AL_touch,AL_committed=0,0,0,0,0
    AF_no_land,AF_land_box=0,0
end
local function leftBad()return AL_ra_fail[0]>0 or AL_ra1==6 or not finite(AF_height) or AF_height< -20 end
local function rightBad()return AL_ra_fail[2]>0 or AL_ra2==6 or not finite(AL_height_r) or AL_height_r< -20 end
function AL_height()
    local h=not leftBad() and AF_height or not rightBad() and AL_height_r or (lastHeight or 0)
    return math.max(h,0)
end
local function leftRadioBad()return AL_mmr_fail[0]>0 or AL_nav1==6 end
local function rightRadioBad()return AL_mmr_fail[2]>0 or AL_nav2==6 end
function AL_radio()
    -- A declared receiver failure selects the other independent receiver.
    -- Keep transient interference on the selected channel visible to AFDS.
    if leftRadioBad() then
        return not rightRadioBad() and AF_manual_r==1,AL_beam2,AL_hasLoc2,AL_hasGs2,AL_x2,AL_y2
    end
    return AF_manual_l==1,AF_beam,AF_hasLoc,AF_hasGs,AF_x,AF_y
end
local function availability(onPath)
    local a=count(AL_afdc_fail)
    local h=bit(leftBad())+bit(rightBad())+bit(AL_ra_fail[1]>0)
    local r=bit(leftRadioBad() or AF_manual_l==0)+bit(rightRadioBad() or AF_manual_r==0)+bit(AL_mmr_fail[1]>0)
    local b=count(AL_backdrive_fail)
    local isolation=AL_isolated~=1
    local invalid=AL_adiru~=2 or AL_inertial_fail>0 or not onPath or AL_servo_fail==6 or AF_pfc~=1
    local degraded=AL_inertial_status>0 or simDR_bus_volts[1]<=0
    local native=AL_result(0,a+h*4+r*16+b*64+bit(isolation)*256+bit(invalid)*512+bit(degraded)*1024)
    if native then return native end
    if invalid or math.max(a,h,r,b)>=2 then return 1 end
    return (a+h+r+b>0 or isolation or degraded) and 2 or 3
end
local function status(raw,active,qualified,low)
    local n=AL_result(1,raw+4*shown+16*bit(active)+32*bit(qualified)+64*bit(low))
    if n then return n end
    if not active then return 0 end
    if not qualified or raw<=1 then return 1 end
    if low then return shown>=2 and shown or 1 end
    return raw
end
local function progress(armed,flare,roll,wow)
    local n=AL_result(2,phase+8*bit(armed)+16*bit(flare)+32*bit(roll)+64*bit(wow))
    if n then return n end
    if not armed then return 0 end
    if phase==4 or phase>=2 and wow then return 4 end
    if phase>=2 and (phase==3 or roll) then return 3 end
    if phase==2 or phase==1 and flare then return 2 end
    return 1
end
local function threshold(fpm)
    local k=limit(math.floor(fpm+.5),0,2000)
    local n=AL_result(3,k)
    if n then return n/10 end
    if k<=240 then return 40 end
    if k<=744 then return 40+math.floor(((k-240)*100+252)/504)/10 end
    if k<1320 then return 50+math.floor(((k-744)*100+288)/576)/10 end
    return 60
end
local function align(crab,h)
    local k=math.min(255,math.floor(math.abs(crab)*10+.5))
    local n=AL_result(5,k+256*bit(h<=500)+512*bit(h<=200))
    if not n then
        n=h>500 and 0 or k>100 and 50 or h<=200 and math.min(k,50) or math.max(0,k-50)
    end
    return sign(crab)*n/10
end
local function messages(incomplete,low)
    local n=AL_result(6,shown+4*bit(hadLand)+8*bit(hadTriple)+16*bit(incomplete)+32*bit(low))
    if not n then
        n=shown==1 and ((hadLand or incomplete) and 2 or 1)
            or shown==2 and not low and (hadTriple and 8 or 4) or 0
    end
    AF_no_land=n%4
    AL_no_three=math.floor(n/4)
end
function AL_update(dt,mode,ap,h,wow,speed,badL,badG,x,rate)
    if not ap or mode<3 then AL_reset() return end
    local before,prev=shown,phase
    local path=mode==6 and not badL and (not badG or phase>=2)
    local valid=finite(AF_heading) and finite(AF_track) and finite(AF_attitude)
    local invalid=not valid or not path
    loss=invalid and loss+dt or 0
    local ready=mode==6 and valid and (path or phase>0 and loss<1)
    local active=h<1500 or phase>=2
    local fpm=finite(AL_vvi) and limit(-AL_vvi,0,2000) or 0
    if lastHeight==nil or phase==0 then sink=fpm else sink=sink+(fpm-sink)*(1-math.exp(-dt/.6)) end
    local raw=availability(valid and (phase==0 or loss<1))
    local centered=phase>0 or (math.abs(x)<.5 and math.abs(diff(AF_course,AF_track))<10)
    if h<=600 and (not ready or not centered) then lockedOut=true end
    if h>=1500 and phase<2 then lockedOut=false end
    if prev>=2 and (raw==1 or not ready) then lockedOut=true end
    local qualified=ready and centered and not lockedOut
    shown=status(raw,active,qualified,h<200)
    if not active then hadLand,hadTriple=false,false end
    if shown>=2 then hadLand=true end
    if shown==3 then hadTriple=true end
    messages(lockedOut or h<=600 and shown==1,h<200)
    statusTimer=shown==0 and 0 or shown~=before and 10 or math.max(0,statusTimer-dt)
    AF_land_box=bit(statusTimer>1e-6)
    AL_available,AL_status=raw,shown
    AL_lost=bit(raw==2 and shown==3)
    armedTime=shown>=2 and armedTime+dt or 0
    local trigger=threshold(sink)
    local crossing=h<=trigger and lastHeight and lastHeight>=h and fpm>60
    phase=progress(shown>=2,crossing and armedTime>=.25,h<2,wow)
    lastHeight=h
    if phase==2 and prev<2 then
        entryHeight,startSink=trigger,limit(sink,90,2000)
        AL_pitch_cmd=limit(AF_attitude,-4,10)
    end
    AL_trip=bit(prev>=2 and phase==0)
    AL_phase,AL_committed=phase,bit(phase>=2)
    AL_flare_height=phase>=2 and entryHeight or trigger
    AL_touch=bit(phase==4)
    flareTimer=phase==2 and prev<2 and 10 or math.max(0,flareTimer-dt)
    rollTimer=phase>=3 and prev<3 and 10 or math.max(0,rollTimer-dt)
    AL_flare_box=bit(phase>=2 and phase<4 and flareTimer>1e-6)
    AL_roll_box=bit(phase>=3 and rollTimer>1e-6)
    if phase==0 then
        AL_yaw,AL_steer,AL_decrab,AL_align_bank,AL_idle,AL_pitch_cmd=0,0,0,0,0,0
        initialCrab,retard,crabCommand=nil,false,0
        return
    end
    if phase>=2 then
        AF_freeze=0
        if h<=25 or wow then retard=true end
        -- Use the measured sink at entry. Blend towards the AMM target of
        -- 1.5 ft/s at the wheels. Pitch feedback is bounded independently.
        local t=limit(math.floor(1000*h/entryHeight+.5),0,1000)
        local blend=AL_result(4,t) or math.floor((t*(1600-math.floor(6*t/10))+500)/1000)
        local demand=90+(startSink-90)*blend/1000
        AF_target_vs=phase==4 and 0 or -demand
        if phase<4 then
            -- Anticipate the changing flight-path angle using the local
            -- slope of the blend and current runway speed. Retain feedback
            -- for pitch response, gusts and changes in descent rate.
            local gradient=(startSink-90)*(1.6-.0012*t)/entryHeight
            local lead=gradient*fpm/60/(math.max(80,speed)*101.2686*math.rad(1))
            local rateCmd=limit(.76*lead+(fpm-demand)*.006,-1,2.5)
            AL_pitch_cmd=limit(AL_pitch_cmd+rateCmd*dt,-3,9)
        else
            AL_pitch_cmd=math.max(0,AL_pitch_cmd-2*dt)
        end
    end
    AL_idle=bit(retard)
    local crab=valid and diff(AF_heading,AF_course) or 0
    if h>500 and phase==1 then initialCrab=nil end
    if not initialCrab and h<=500 then initialCrab=limit(crab,-25,25) end
    local reduce=align(initialCrab or 0,h)
    crabCommand=crabCommand+limit(reduce-crabCommand,-1.2*dt,1.2*dt)
    AL_decrab=crabCommand
    -- First-order runway alignment with bounded bank and TAC assistance.
    local oneOut=AL_engines[0]~=AL_engines[1] and h<=1300
    local engineBias=oneOut and limit(AL_tac,-3,3) or 0
    local steer=initialCrab and diff(initialCrab-crabCommand,crab) or 0
    local yaw=limit(steer*.045+engineBias*.018,-.32,.32)
    AL_align_bank=limit(.45*crabCommand-engineBias,-4,4)
    if phase<3 then
        AF_bank=limit(AF_bank+AL_align_bank,-(phase==2 and 5 or 15),phase==2 and 5 or 15)
        AL_steer=0
    else
        -- The nosewheel controller also checks weight on the nose and
        -- hydraulic supply. Center the controls on loss of the reference.
        local k=math.min(350,math.floor(speed+.5))
        local lim=(AL_result(7,k) or limit(60-math.floor((k-20)/2),10,60))/10
        local error=badL and 0 or limit(x*7+rate*2-crab,-10,10)
        yaw=limit(error*.07,-.55,.55)*limit(speed/55,0,1)
        AL_steer=limit(error*.57,-lim,lim)*limit(speed/4,0,1)
        AF_bank=0
        AF_tune_lock=1
    end
    AL_yaw=AL_yaw+limit(yaw-AL_yaw,-.55*dt,.55*dt)
end
