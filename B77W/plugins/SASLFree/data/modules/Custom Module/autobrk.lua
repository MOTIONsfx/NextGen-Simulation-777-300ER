--[[
*****************************************************************************************
* Script Name: auto_thr
* Author Name: discord/bruh4096#4512(Tim G.)
* Script Description: Code for autobrake
*****************************************************************************************
--]]

include("misc_tools.lua")
include("constants.lua")
include("controls.lua")

brk_kp = createGlobalPropertyf("Strato/777/autobrk_dbg/kp", -0.0012)
brk_ki = createGlobalPropertyf("Strato/777/autobrk_dbg/ki", 0.000)
brk_kd = createGlobalPropertyf("Strato/777/autobrk_dbg/kd", 0.0002)
brk_act = createGlobalPropertyf("Strato/777/autobrk_dbg/out", 0)
brk_err = createGlobalPropertyf("Strato/777/autobrk_dbg/err", 0)
brk_wt = createGlobalPropertyf("Strato/777/autobrk_dbg/brk_wt", 0)
abrk_tgt_decel = createGlobalPropertyf("Strato/777/autobrk_dbg/tgt", 0)
autobrk_mode = globalPropertyi("Strato/777/gear/autobrake_mode")
autobrk_act = globalPropertyf("Strato/777/gear/autobrk_cmd")
autobrk_apply = globalPropertyi("Strato/777/gear/autobrk_apply")
autobrk_inop = globalPropertyi("Strato/777/gear/autobrk_inop")
autobrk_fail = globalPropertyi("Strato/777/failures/gear/autobrake")
man_brakes_L = globalPropertyf("Strato/777/gear/manual_braking_L")
man_brakes_R = globalPropertyf("Strato/777/gear/manual_braking_R")
gear_lever = globalPropertyi("Strato/777/cockpit/switches/gear_tgt")
spoiler_handle = globalPropertyf("Strato/777/cockpit/switches/sb_handle")
sys_C_press = globalPropertyiae("Strato/777/hydraulics/press", 2)
c_time = globalPropertyf("Strato/777/time/current")

--Sim datarefs
throttle_pos = globalPropertyf("sim/cockpit2/engine/actuators/throttle_jet_rev_ratio_all")
rmw_onground = globalPropertyiae("sim/flightmodel2/gear/on_ground", 2)
lmw_onground = globalPropertyiae("sim/flightmodel2/gear/on_ground", 3)
t_theta = globalPropertyf("sim/flightmodel/position/true_theta") --pitch
ground_speed_mps = globalPropertyf("sim/flightmodel/position/groundspeed")
f_time = globalPropertyf("sim/operation/misc/frame_rate_period")

abrk_err_last = 0
abrk_tgt_cr = 0
abrk_decel_kt_sec = {-2, -2.9, -3.6, -4.4, -5, -6}

local pressure=globalPropertyiae("Strato/777/hydraulics/press",3)
local levers=globalPropertyfa("sim/cockpit2/engine/actuators/throttle_jet_rev_ratio")
local wheels=globalPropertyfa("sim/flightmodel2/gear/tire_rotation_speed_rad_sec")
local skidFailure=createGlobalPropertyi("Strato/777/failures/gear/normal_antiskid",0)
local inertialFailure=createGlobalPropertyi("Strato/777/failures/gear/inertial_speed",0)
local wasAirborne,armed,rtoLock=false,false,false
local acceleration,previousSpeed,wasActive,lastHandle=0,nil,false,0
local lastMode=ABRK_MD_OFF
function update()
    local dt=get(f_time)
    if dt<=0 then return end
    local gs=get(ground_speed_mps)*MPS_TO_KTS
    local a=(gs-(previousSpeed or gs))/dt
    previousSpeed=gs
    acceleration=acceleration+(math.max(-20,math.min(20,a))-acceleration)*dt/(dt+.2)
    local both=get(lmw_onground)==1 and get(rmw_onground)==1
    local flying=get(lmw_onground)==0 and get(rmw_onground)==0
    local mode=get(autobrk_mode)
    local rto=mode==ABRK_MD_RTO
    local idle=math.max(get(levers,1),get(levers,2))<=ABRK_THR_DISARM_MIN
    local spun=math.min(get(wheels,2),get(wheels,3))>15
    local lever=get(spoiler_handle)
    local faulty=get(autobrk_fail)==1 or get(skidFailure)==1 or get(inertialFailure)==1 or get(pressure)<1000
    if flying then
        wasAirborne=true
        if rto then mode=ABRK_MD_OFF; rto=false end
    end
    if not rto then rtoLock=false end
    if mode<=0 and not rto then armed=false
    elseif rto then armed=not rtoLock
    elseif wasAirborne and (flying or lastMode>0) then armed=true end
    local override=math.max(get(man_brakes_L),get(man_brakes_R))>.05 or
        (wasActive and not idle) or (lastHandle>SB_THRESH and lever<=0 and both)
    local disarm=(rto or mode>0) and (faulty or (override and (wasActive or both and not rto)))
    local key=controlBit(both)+2*controlBit(idle)+4*controlBit(rto)+8*controlBit(gs>85)
        +16*controlBit(spun)+32*controlBit(wasActive)+64*controlBit(armed)+128*controlBit(disarm)
    local cmd=controlResult(3,key,disarm and 2 or both and idle and armed and
        (wasActive or rto and gs>85 or not rto and spun) and 1 or 0)
    if cmd==2 then
        if rto then rtoLock=true else mode=ABRK_MD_DISARM end
        armed=false
    end
    local target=0
    if cmd==1 and rto then
        abrk_tgt_cr=1
    elseif cmd==1 and mode>0 then
        target=abrk_decel_kt_sec[mode==ABRK_MD_MAX and get(t_theta)>=1 and ABRK_MD_4 or mode]
        local err=target-acceleration
        -- Nominal 60 Hz controller gain, integrated in seconds at every frame rate.
        abrk_tgt_cr=math.min(.98,math.max(0,abrk_tgt_cr+err*get(brk_kp)*60*dt))
        set(brk_err,err)
    else
        abrk_tgt_cr=0
        set(brk_err,0)
    end
    if both and (cmd==1 or gs<35) then wasAirborne=false end
    set(autobrk_mode,mode)
    set(autobrk_inop,controlBit(faulty or rtoLock))
    set(autobrk_apply,controlBit(cmd==1))
    set(autobrk_act,abrk_tgt_cr)
    set(brk_act,abrk_tgt_cr)
    set(abrk_tgt_decel,target)
    set(brk_wt,controlBit(armed and cmd==0))
    wasActive,lastMode,lastHandle=cmd==1,mode,lever
end
