--[[
*****************************************************************************************
* Script Name: Fuel System
* Author Name: nathroxer
* Script Description: script for fuel system and pump logic with manipulators
*****************************************************************************************
--]]

dofile("../../../libs/utils.lua")
dofile("../../../libs/nextgen.lua")
NG_bind("fuel")

--*************************************************************************************--
--**                             FIND X-PLANE DATAREFS                               **--
--*************************************************************************************--

simDR_startup_running                          = find_dataref("sim/operation/prefs/startup_running")
simDR_apu_N1_percent                           = find_dataref("sim/cockpit2/electrical/APU_N1_percent")
simDR_fuel_cutoff                              = find_dataref("sim/cockpit2/engine/actuators/mixture_ratio")
simDR_eng_fuel_flow_kg_sec                     = find_dataref("sim/flightmodel/engine/ENGN_FF_")
simDR_fuel_tank_weight_kg                      = find_dataref("sim/flightmodel/weight/m_fuel")
simDR_override_fuel_system                     = find_dataref("sim/operation/override/override_fuel_system")
simDR_before_mix                               = find_dataref("sim/flightmodel2/engines/has_fuel_flow_before_mixture")
simDR_N2_percent_indicators                    = find_dataref("sim/cockpit2/engine/indicators/N2_percent")
simDR_apu_gen_on                               = find_dataref("sim/cockpit2/electrical/APU_generator_on")
simDR_apu_bleed_on                             = find_dataref("sim/cockpit2/bleedair/actuators/apu_bleed")
simDR_fuel_temp                                = find_dataref("sim/cockpit2/fuel/fuel_temp_at_fuel_tank")

B777DR_left_main_bus_volts                     = find_dataref("Strato/777/cockpit/elec/left_main_bus_volts")
B777DR_left_xfr_bus_volts                      = find_dataref("Strato/777/cockpit/elec/left_xfr_bus_volts")
B777DR_right_main_bus_volts                    = find_dataref("Strato/777/cockpit/elec/right_main_bus_volts")
B777DR_right_xfr_bus_volts                     = find_dataref("Strato/777/cockpit/elec/right_xfr_bus_volts")
B777DR_annun_mode                              = find_dataref("Strato/777/cockpit/annunciator/test_mode")
B777DR_ovhd_apu_switch_pos                     = find_dataref("Strato/777/cockpit/ovhd/elec/apu/position")

--*************************************************************************************--
--**                          FUEL SYSTEM LOGIC AND FUNCTIONS                        **--
--*************************************************************************************--

--*************************************************************************************--
--**                           FLIGHT LOOP CALLBACK                                  **--
--*************************************************************************************--



--*************************************************************************************--
--**                            REGISTER FLIGHT LOOP                                 **--
--*************************************************************************************--



--*************************************************************************************--
--**                            ADD DEFERRED COMMANDS                                 **--
--*************************************************************************************--

---CODE IN THIS FILE IS IN KILOGRAMS

--create datarefs


B777DR_spar_valve                               = deferred_dataref("Strato/777/cockpit/fuel/spar_valve_open", "array[2]") --0 = L, 1 = R

B777DR_ovhd_fuel_button_pos                     = deferred_dataref("Strato/777/cockpit/ovhd/fuel/position", "array[11]")
B777DR_ovhd_fuel_button_target                  = deferred_dataref("Strato/777/cockpit/ovhd/fuel/target", "array[11]")
B777DR_fuel_cutoff_switch_target                = deferred_dataref("Strato/777/cockpit/ovhd/fuel/cutoff_switch_target", "array[2]") --0 = L, 1 = R
B777DR_fuel_cutoff_switch_pos                   = deferred_dataref("Strato/777/cockpit/ovhd/fuel/cutoff_switch_position", "array[2]") --0 = L, 1 = R
B777DR_fuel_pump_powered                        = deferred_dataref("Strato/777/cockpit/fuel/pump/powered", "array[6]") --0 = L fwd, 1 = L aft, 2 = CTR L, 3 = CTR R, 4 = R aft, 5 = R fwd

--fuel pump pressure
B777DR_fuel_pump_pressure                       = deferred_dataref("Strato/777/cockpit/fuel/pump/pressure", "array[6]")

B777DR_ovhd_fuel_jett_select                    = deferred_dataref("Strato/777/cockpit/ovhd/fuel/jettison/selector/position", "number")

--annunciators
B777DR_annun_fuel_low_press                     = deferred_dataref("Strato/777/cockpit/annunciator/fuel/low_press", "array[6]")

B777DR_pump_test                                = deferred_dataref("Strato/777/cockpit/fuel/pump_test", "array[6]")

B777DR_eng_flag_test                            = deferred_dataref("Strato/777/cockpit/fuel/eng_flag", "array[12]")

--synoptic

B777DR_pump_avail                              = deferred_dataref("Strato/777/cockpit/fuel/pump/avail", "array[6]") --0 = L fwd, 1 = L aft, 2 = CTR L, 3 = CTR R, 4 = R aft, 5 = R fwd
B777DR_pump_supply                             = deferred_dataref("Strato/777/cockpit/fuel/pump/supply", "array[6]") --0 = L fwd, 1 = L aft, 2 = CTR L, 3 = CTR R, 4 = R aft, 5 = R fwd
B777DR_pump_failure                            = deferred_dataref("Strato/777/cockpit/fuel/pump/failure", "array[6]") --0 = L fwd, 1 = L aft, 2 = CTR L, 3 = CTR R, 4 = R aft, 5 = R fwd
B777DR_crossfeed_dir                           = deferred_dataref("Strato/777/cockpit/fuel/crossfeed/dir", "array[2]") --0 = no crossfeed, 1 = norm, 2 = T, 3 = down, 4 = up
B777DR_crossfeed_active                        = deferred_dataref("Strato/777/cockpit/fuel/crossfeed/active", "number") --0 = no crossfeed, 1 = fwd, 2 = aft
B777DR_crossfeed_open                          = deferred_dataref("Strato/777/cockpit/fuel/crossfeed/open", "array[2]") --0 = no crossfeed, 1 = fwd, 2 = aft
B777DR_apu_active                              = deferred_dataref("Strato/777/cockpit/fuel/apu/active", "number") --0 = APU on, 1 = APU off APU SYNOPTIC EXTENSION
B777DR_apu_synoptic                            = deferred_dataref("Strato/777/cockpit/fuel/apu/synoptic", "number") --0 = APU off, 1 = APU on FUEL FLOW TO APU
B777DR_min_fuel_temp                           = deferred_dataref("Strato/777/cockpit/fuel/min_temp", "number") --minimum fuel temperature for APU operation
B777DR_fuel_temp                               = deferred_dataref("Strato/777/cockpit/fuel/temp", "number") --fuel temperature
--*************************************************************************************--



F_ready=find_dataref("Strato/777/fuel/ready")
F_quantity=find_dataref("Strato/777/fuel/quantity")
F_invalid_qty=find_dataref("Strato/777/fuel/invalid_qty")
F_invalid_temp=find_dataref("Strato/777/fuel/invalid_temp")
F_freeze_c=find_dataref("Strato/777/fuel/freeze_c")
F_fmc_min_c=find_dataref("Strato/777/fuel/fmc_min_c")
F_invalid_freeze=find_dataref("Strato/777/fuel/invalid_freeze")
F_demand=find_dataref("Strato/777/fuel/demand")
F_motor=find_dataref("Strato/777/fuel/motor")
F_psi=find_dataref("Strato/777/fuel/psi")
F_low=find_dataref("Strato/777/fuel/low")
F_indication=find_dataref("Strato/777/fuel/indication")
F_pump_fault=find_dataref("Strato/777/fuel/pump_fault")
F_sensor=find_dataref("Strato/777/fuel/sensor")
F_auto_stop=find_dataref("Strato/777/fuel/auto_stop")
F_inhibit=find_dataref("Strato/777/fuel/inhibit")
F_valve_cmd=find_dataref("Strato/777/fuel/valve_cmd")
F_valve_pos=find_dataref("Strato/777/fuel/valve_pos")
F_valve_state=find_dataref("Strato/777/fuel/valve_state")
F_valve_jam=find_dataref("Strato/777/fuel/valve_jam")
F_valve_invalid=find_dataref("Strato/777/fuel/valve_invalid")
F_valve_light=find_dataref("Strato/777/fuel/valve_light")
F_fire_handle=find_dataref("Strato/777/fuel/fire_handle")
F_source=find_dataref("Strato/777/fuel/source")
F_suction=find_dataref("Strato/777/fuel/suction")
F_apu_source=find_dataref("Strato/777/fuel/apu_source")
F_scavenge=find_dataref("Strato/777/fuel/scavenge")
F_scavenge_fault=find_dataref("Strato/777/fuel/scavenge_fault")
F_scavenge_alert=find_dataref("Strato/777/fuel/scavenge_alert")
F_imbalance=find_dataref("Strato/777/fuel/imbalance")
F_pointer=find_dataref("Strato/777/fuel/pointer")
F_balanced=find_dataref("Strato/777/fuel/balanced")
F_low_main=find_dataref("Strato/777/fuel/low_main")
F_in_center=find_dataref("Strato/777/fuel/in_center")
F_low_center=find_dataref("Strato/777/fuel/low_center")
F_armed=find_dataref("Strato/777/fuel/armed")
F_manual=find_dataref("Strato/777/fuel/manual")
F_remain=find_dataref("Strato/777/fuel/remain")
F_minutes=find_dataref("Strato/777/fuel/minutes")
F_rate=find_dataref("Strato/777/fuel/rate")
F_dump_rate=find_dataref("Strato/777/fuel/dump_rate")
F_nozzle_rate=find_dataref("Strato/777/fuel/nozzle_rate")
F_hold_seconds=find_dataref("Strato/777/fuel/hold_seconds")
F_completed=find_dataref("Strato/777/fuel/completed")
F_auto_fault=find_dataref("Strato/777/fuel/auto_fault")
F_sys_fault=find_dataref("Strato/777/fuel/sys_fault")
F_main_fault=find_dataref("Strato/777/fuel/main_fault")
F_arm_light=find_dataref("Strato/777/fuel/arm_light")
F_control_fail=find_dataref("Strato/777/fuel/control_fail")
F_stop_fail=find_dataref("Strato/777/fuel/stop_fail")
F_refuel_door=find_dataref("Strato/777/fuel/refuel_door")
F_burn_kg=find_dataref("Strato/777/fuel/burn_kg")
F_dumped_kg=find_dataref("Strato/777/fuel/dumped_kg")
feed_gross=find_dataref("sim/flightmodel/weight/m_total")
feed_cg=find_dataref("sim/flightmodel/misc/cgz_ref_to_default")
feed_apu_start=find_dataref("sim/cockpit/engine/APU_switch")
feed_lbs=find_dataref("Strato/777/lbs_kgs")
feed_dc=find_dataref("Strato/777/electrical/main_dc")
feed_batt=find_dataref("Strato/777/electrical/battery_bus")
feed_apu_bus=find_dataref("Strato/777/electrical/apu_bus")
feed_hot=find_dataref("Strato/777/electrical/hot_bus")
feed_instr=find_dataref("Strato/777/electrical/instruments")
feed_service=find_dataref("Strato/777/electrical/service")
feed_ac_source=find_dataref("Strato/777/electrical/main_source")
feed_autoapu=find_dataref("Strato/777/electrical/autostart")
feed_apu_shutdown=find_dataref("Strato/777/electrical/apu_shutdown")

-- Passenger 777-300ER without auxiliary tanks. All mass computations in kg.
-- XTLua arrays start at zero. Pump indices retain the original P5 mappings.
-- AMM 28-22, 28-25, 28-31. Pressure is modeled at each outlet, not per tank.
fuelGround=find_dataref("sim/flightmodel/failures/onground_any")
local MLW,RESERVE=251290,5200
local function bit(b) return b and 1 or 0 end
local function clamp(x,a,b) return math.max(a,math.min(b,x)) end
local function on(i) return B777DR_ovhd_fuel_button_pos[i]>.5 end
-- Carry the sub-gram remainder across host float writes. A new external
-- tank value (refuel/load) replaces both the sampled and precise quantity.
local precise,lastWritten={},{}
local function q(i) return precise[i] or simDR_fuel_tank_weight_kg[i] end
local function readTanks()
    for i=0,2 do
        local mass=simDR_fuel_tank_weight_kg[i]
        if mass~=lastWritten[i] then precise[i]=math.max(0,mass) end
    end
end
local function writeTanks()
    for i=0,2 do
        simDR_fuel_tank_weight_kg[i]=precise[i]
        lastWritten[i]=simDR_fuel_tank_weight_kg[i]
    end
end
local function total() return q(0)+q(1)+q(2) end
local function main(i) return (i==0 and B777DR_left_main_bus_volts or B777DR_right_main_bus_volts)>100 end
local function transfer(i) return (i==0 and B777DR_left_xfr_bus_volts or B777DR_right_xfr_bus_volts)>100 end
local function full(i) return F_valve_pos[i]>=.999 end
local function energized() return feed_batt>18 or feed_dc[0]>18 or feed_dc[1]>18 end
local function lamp(b) return bit(energized() and (B777DR_annun_mode==1 or b)) end
local timers,previousArm,detent,manual,chosen,delay,considerCG
local lastDiff,wasApart,balancedFor,wrongFor,flash
local function elapsed(k,b,dt)
    timers[k]=b and ((timers[k] or 0)+dt) or 0
    return timers[k]
end
-- Actual stop positions are retained across a DC interruption. State 2 is
-- travel, -1 failed closed, -2 failed open/in transit, 3 invalid feedback.
local function valve(i,want,power,dt)
    local p=F_valve_pos[i]
    local target=bit(want)
    if F_valve_cmd[i]~=target then timers[i]=0 end
    F_valve_cmd[i]=target
    if power and F_valve_jam[i]==0 then
        local travel=i<2 and 2 or 1.5
        p=p+clamp(target-p,-dt/travel,dt/travel)
        if p<.0001 then p=0 elseif p>.9999 then p=1 end
    end
    F_valve_pos[i]=p
    local mismatch=p~=target
    local fail=elapsed(i,mismatch,dt)>10
    F_valve_state[i]=F_valve_invalid[i]==1 and 3 or fail and (p==0 and -1 or -2)
        or p==0 and 0 or p==1 and 1 or 2
    if i<6 then F_valve_light[i]=lamp(mismatch) end
end

-- FCOM 12.20.2. A low-pressure switch can disagree with actual delivery.
-- Sensor injections 1 low, 2 normal, 3 invalid. A failed motor produces no flow.
local function pump(i,request,power,wet,dt,jettison)
    local center=i==2 or i==3
    local selected=bit(request)
    local sensor=F_sensor[i]
    local stopped=center and request and F_auto_stop[i-2]==1
    local failed=F_pump_fault[i]~=0
    local code=(sensor==1 or sensor==2 or sensor==3) and sensor or 0
    local result=NG_result(i,selected+2*bit(power)+4*bit(wet)+8*bit(failed)+16*code+64*bit(stopped))
    local motor,delivery,low,pressure,indication
    if result then
        motor,delivery,low=NG_flag(result,1),NG_flag(result,2),NG_flag(result,4)
        pressure=math.floor(result/64)
        indication=math.floor(result/8)%8-1
    else
        motor=request and power and not failed and not stopped
        delivery=motor and wet
        low=stopped or sensor==1 or (sensor~=2 and not delivery)
        pressure=delivery and ((center or i>6) and 36 or i==6 and 24 or 12) or 0
        indication=sensor==3 and 3 or request and low and -1 or motor and 1 or 0
    end
    if center then
        local side=i-2
        if not request then F_auto_stop[side]=0 end
        local time=elapsed(20+i,request and power and low and sensor~=3 and not jettison,dt)
        -- Shut off on this tick even when C++ saw the unlatched input.
        if time>=15-1e-7 then
            F_auto_stop[side]=1
            motor,delivery,low,pressure,indication=false,false,true,0,-1
        end
    end
    F_demand[i],F_motor[i],F_low[i]=selected,bit(motor),bit(low)
    F_psi[i],F_indication[i]=pressure,indication
    if i<6 then
        B777DR_fuel_pump_powered[i]=bit(motor)
        B777DR_fuel_pump_pressure[i]=pressure
        B777DR_pump_avail[i]=bit(delivery)
        B777DR_pump_failure[i]=bit(F_indication[i]==-1)
        B777DR_annun_fuel_low_press[i]=lamp(low and sensor~=3 and (not center or request))
        B777DR_pump_supply[i]=0
    end
    return delivery
end

local function manifold(dt,armed)
    local ground=fuelGround==1
    local apu=(feed_apu_start>0 or feed_autoapu==1 or simDR_apu_N1_percent>5 or B777DR_ovhd_apu_switch_pos>.5)
        and feed_apu_shutdown==0
    local wing,ctr={},{}
    for i=0,1 do
        -- AMM 28-22-00. Aft on transfer, forward alternate interlocked
        -- with aft. Normal forward source is service on L, main AC on R.
        local f,a=i==0 and 0 or 5,i==0 and 1 or 4
        local ac=(i==0 and feed_service>100) or (i==1 and main(1))
        local fw=pump(f,on(f) or (i==0 and apu and ground),ac or (transfer(i) and not on(a)),q(2*i)>0,dt)
        local aft=pump(a,on(a),transfer(i),q(2*i)>0,dt)
        wing[i]=fw or aft
        local source=feed_ac_source[i]
        local inhibit=ground and fuelSources==1 and not armed and F_refuel_door==0
            and (source>=4 or (source==3 and i==1) or (source<=2 and source~=i+1))
        F_inhibit[i]=bit(inhibit)
        ctr[i]=pump(i+2,on(i+2),main(i) and feed_dc[i]>18 and not inhibit,q(1)>0,dt,
            armed and not ground and (full(2) or full(3)) and F_completed==0)
        valve(i,on(i+6),feed_dc[i]>18,dt)
        B777DR_crossfeed_open[i]=bit(full(i))
        local run=B777DR_fuel_cutoff_switch_pos[i]>.5 and F_fire_handle[i]==0
        valve(6+i,run,feed_hot>18 or feed_dc[i]>18,dt)
        B777DR_spar_valve[i]=bit(full(6+i))
    end
    local cross=full(0) or full(1)
    B777DR_crossfeed_active=bit(full(0))+2*bit(full(1))
    local route=NG_result(9,bit(wing[0])+2*bit(wing[1])+4*bit(ctr[0])+8*bit(ctr[1])+16*bit(cross))
    local via={}
    for i=0,1 do
        local other=1-i
        local from
        if route then
            from=math.floor(route/4^i)%4
            via[i]=NG_flag(route,16*2^i)
        else
            local center=ctr[i] or (cross and ctr[other])
            local localFeed=ctr[i] or (not center and wing[i])
            from=center and 2 or wing[i] and (1+2*i) or cross and wing[other] and (1+2*other) or 0
            via[i]=not localFeed and from~=0
        end
        F_source[i]=from
        if from==2 then
            B777DR_pump_supply[ctr[i] and 2+i or 2+other]=1
        elseif from>0 then
            local start=from==1 and 0 or 4
            for j=start,start+1 do B777DR_pump_supply[j]=B777DR_pump_avail[j] end
        end
    end
    for i=0,1 do B777DR_crossfeed_dir[i]=full(i) and (via[1] and 1 or via[0] and 2 or 0) or 0 end
    -- DC pump takes over only if left manifold pressure is absent.
    local relight=not ground and F_source[0]==0 and B777DR_fuel_cutoff_switch_pos[0]>.5
        and simDR_N2_percent_indicators[0]<50 and F_fire_handle[0]==0
    local dc=pump(6,(apu or relight) and F_source[0]==0,feed_apu_bus>18,q(0)>0,dt)
    valve(8,apu,feed_batt>18 or feed_apu_bus>18,dt)
    valve(9,relight,feed_instr[0]>18,dt)
    F_apu_source=full(8) and apu and (dc and 1 or F_source[0]) or 0
    B777DR_apu_active=bit(not apu)
    B777DR_apu_synoptic=bit(F_apu_source>0)
    if dc and full(9) then F_source[0]=1 end
    for i=0,1 do
        local localFuel=q(2*i)>0
        local draw=F_source[i]==0 and localFuel
        if draw then F_source[i]=1+2*i end
        F_suction[i]=bit(draw and full(6+i) and simDR_fuel_cutoff[i]>.01)
        simDR_before_mix[i]=bit(F_source[i]>0 and full(6+i))
    end
end

-- Feed consumers first. Read the simulator's current mass every frame to
-- accept refueling. Only this module writes the three tank masses.
local function remove(i,kg)
    local taken=clamp(kg,0,q(i))
    precise[i]=q(i)-taken
    return taken
end
local function consume(dt)
    local used=0
    for i=0,1 do
        if simDR_before_mix[i]==1 and simDR_fuel_cutoff[i]>.01 then
            used=used+remove(F_source[i]-1,simDR_eng_fuel_flow_kg_sec[i]*dt)
        end
    end
    if F_apu_source>0 and simDR_apu_N1_percent>5 then
        local flow=.025+.015*simDR_apu_gen_on+.05*simDR_apu_bleed_on
        used=used+remove(F_apu_source-1,flow*dt)
    end
    F_burn_kg=F_burn_kg+used
end
local function scavenge(dt)
    -- 300ER float limits, FCOM 12.20.4. Retain the existing transfer rate.
    local request={}
    for i=0,1 do
        local f=i*4
        local active=(F_psi[f]>0 or F_psi[f+1]>0) and q(i*2)<23900
            and q(1)<15900 and q(1)>0 and F_psi[i+2]==0 and F_scavenge_fault[i]==0
            and F_armed==0
        request[i]=active and math.min(.4*dt,23900-q(2*i)) or 0
    end
    local sum=request[0]+request[1]
    local moved=sum>0 and remove(1,sum) or 0
    for i=0,1 do
        local mass=sum>0 and moved*request[i]/sum or 0
        F_scavenge[i]=dt>0 and mass/dt or 0
        if mass>0 then precise[i*2]=q(i*2)+mass end
    end
    F_scavenge_alert=bit(elapsed(55,math.min(q(0),q(2))<8200 and q(1)>200,dt)>=900)
end

-- AMM 28-31-00, rates in kg/min. Interpolate the contribution when
-- individual inlets are unavailable. One open nozzle can serve both wings.
local function rates(nozzles,l,c,r)
    if nozzles==0 then return 0,0,0 end
    -- Actual and predicted flows can have different inlets open. Only
    -- nozzle configuration changes the per-inlet coefficients.
    local two=bit(nozzles==2)
    local wingRate=NG_result(11,two)
    local ctrRate=NG_result(12,two)
    if wingRate and ctrRate then return l*wingRate/2,c*ctrRate/2,r*wingRate/2 end
    local base=nozzles==2 and 1406 or 1224
    local both=nozzles==2 and 2449 or 1587
    local side=base/2
    local center=(both-base)/2
    return l*side,c*center,r*side
end
local function estimate(need,n,l,c,r,wait)
    local mass={math.max(0,q(0)-RESERVE),q(1),math.max(0,q(2)-RESERVE)}
    local t=0
    -- Integrate to the next tank limit or end of the forward-CG hold.
    for step=1,6 do
        if need<.001 then return math.ceil(t) end
        local a,b,d=rates(n,wait>0 and 0 or l,c,wait>0 and 0 or r)
        local rate={a,b,d}
        local sum=0
        local duration=wait>0 and wait or math.huge
        for j=1,3 do
            if mass[j]<.001 then rate[j]=0 end
            sum=sum+rate[j]
            if rate[j]>0 then duration=math.min(duration,mass[j]/rate[j]) end
        end
        if sum>0 then duration=math.min(duration,need/sum) end
        if duration==math.huge then return -1 end
        for j=1,3 do mass[j]=mass[j]-rate[j]*duration end
        t=t+duration
        wait=math.max(0,wait-duration)
        need=need-sum*duration
    end
    return -1
end
local function knob(name,phase)
    if phase==2 then detent=0 return end
    if phase~=0 or F_armed~=1 then return end
    if name=="pull" or name=="push" or name=="toggle" then
        manual=name=="pull" or (name=="toggle" and not manual)
        detent=0
    elseif manual then
        detent=(name:find("decr") and -1 or 1)*(name:find("fast") and 2 or 1)
        chosen=chosen+detent*(feed_lbs==1 and 45.359237 or 100)
    end
end
for _,cmd in ipairs({"pull","push","toggle","decr","incr","fast_decr","fast_incr"}) do
    deferred_command("Strato/777/fuel/"..cmd,"Fuel to remain "..cmd,function(phase)knob(cmd,phase)end)
end
local function jettison(dt,armed)
    local air=fuelGround==0
    local mass=total()
    if not armed or not previousArm then
        manual,detent,delay,considerCG=false,0,0,true
        F_completed=0
    end
    if not manual then
        chosen=MLW-(feed_gross-mass)
    else
        chosen=chosen+detent*(math.abs(detent)==2 and 2500 or 500)*dt*(feed_lbs==1 and .45359237 or 1)
    end
    chosen=clamp(chosen,2*RESERVE,145500)
    F_armed,F_manual,F_remain=bit(armed),bit(manual),armed and chosen or 0
    B777DR_ovhd_fuel_jett_select=detent
    previousArm=armed
    local count=0
    for i=0,1 do
        valve(i+2,air and on(9+i),feed_dc[i]>18,dt)
        if full(i+2) then count=count+1 end
    end
    local invalid=F_invalid_qty[0]+F_invalid_qty[1]+F_invalid_qty[2]>0
    -- Guard band represents residual manifold flow. Never open a ground outlet.
    local headroom=mass-chosen-25
    if headroom>1 then F_completed=0 end
    if armed and air and count>0 and headroom<=.001 and F_stop_fail==0 then F_completed=1 end
    local healthy=F_control_fail==0 and not invalid
    local discharge=NG_result(10,bit(armed)+2*bit(healthy)+4*bit(air)+8*bit(count>0)
        +16*bit(F_completed~=0)+32*bit(headroom>0)+64*bit(F_stop_fail==1))
    local enabled,live
    if discharge then
        enabled,live=NG_flag(discharge,1),NG_flag(discharge,2)
    else
        enabled=armed and healthy and (not air or (count>0 and F_completed==0 and (headroom>0 or F_stop_fail==1)))
        live=enabled and air
    end
    -- ACF longitudinal stations in feet. Approximate the forward limit test
    -- by projecting simultaneous removal for the first 7.5 minutes.
    if live and considerCG then
        considerCG=false
        local cg=99.5+feed_cg/.3048
        local wing=math.min(math.max(0,headroom)*1406/2449,7.5*1406)
        local ctr=math.min(q(1),wing*1043/1406)
        local projected=(cg*feed_gross-wing*105.97112-ctr*102.39501)/math.max(1,feed_gross-wing-ctr)
        if feed_gross>MLW and projected<99.14698 and q(1)>0 and (F_psi[2]>0 or F_psi[3]>0) then delay=450 end
    end
    if not air or count==0 then delay,considerCG=0,true end
    local hold=delay>0 and live
    local wing,possible={},{}
    local ctr,ctrPossible,fail=0,0,false
    for i=0,1 do
        local p=7+i
        local power=main(i) and feed_dc[i]>18
        local wet=q(2*i)>RESERVE
        local run=enabled and not hold and (not air or wet)
        local actual=pump(p,run,power,q(2*i)>0,dt)
        wing[i]=bit(actual and wet)
        possible[i]=bit(power and wet and F_pump_fault[p]==0)
        valve(4+i,enabled,feed_dc[i]>18,dt)
        if F_psi[2+i]>0 and q(1)>0 then
            if full(4+i) then ctr=ctr+1 end
            if full(4+i) or (F_valve_jam[4+i]==0 and feed_dc[i]>18) then ctrPossible=ctrPossible+1 end
        end
        if elapsed(30+i,run and F_low[p]==1,dt)>=30-1e-7 then fail=true end
    end
    local disag=F_valve_state[2]<0 or F_valve_state[3]<0
    F_main_fault=bit(armed and fail)
    F_sys_fault=bit(armed and (not healthy or (fail and possible[0]+possible[1]+ctrPossible==0)
        or (disag and count==0 and air)))
    F_auto_fault=bit(armed and air and (F_stop_fail==1 or (count>0 and mass<chosen)))
    F_arm_light=lamp(armed and (fail or disag or F_sys_fault==1 or F_auto_fault==1 or F_valve_state[4]<0 or F_valve_state[5]<0))
    local a,b,c=rates(count,wing[0],ctr,wing[1])
    local ratio=live and 1 or 0
    local projected=(a+b+c)*dt/60
    if projected>0 and F_stop_fail==0 then ratio=ratio*clamp(headroom/projected,0,1) end
    local sum=0
    for i,rate in ipairs({a,b,c}) do
        local floor=i==2 and 0 or RESERVE
        local amount=remove(i-1,math.min(math.max(0,q(i-1)-floor),rate*ratio*dt/60))
        F_dump_rate[i-1]=dt>0 and amount*60/dt or 0
        sum=sum+amount
    end
    F_dumped_kg=F_dumped_kg+sum
    F_rate=dt>0 and sum*60/dt or 0
    for i=0,1 do F_nozzle_rate[i]=full(2+i) and F_rate/math.max(1,count) or 0 end
    if live and F_stop_fail==0 and headroom-sum<=.001 then F_completed=1 end
    if hold then delay=math.max(0,delay-dt) end
    F_hold_seconds=delay
    F_minutes=armed and air and healthy and estimate(math.max(0,headroom-sum),count==0 and 2 or count,
        possible[0],ctrPossible,possible[1],delay/60) or -1
end

local function indications(dt)
    for i=0,2 do F_quantity[i]=q(i) end
    local valid=F_invalid_qty[0]+F_invalid_qty[2]==0
    local diff=q(0)-q(2)
    local delta=math.abs(diff)
    local cross=full(0) or full(1)
    local small=feed_lbs==1 and 200*.45359237 or 100
    local large=feed_lbs==1 and 1000*.45359237 or 500
    -- AMM 28-40. Vary the imbalance limit with total wing fuel.
    local limit=1814-907*clamp((q(0)+q(2)-40823)/(55792-40823),0,1)
    if elapsed(40,valid and delta>limit,dt)>30 then F_imbalance=1 end
    if elapsed(41,valid and delta<limit-91,dt)>15 or not valid then F_imbalance=0 end
    if valid and delta>small and (cross or delta>large) then wasApart=true end
    if not valid then wasApart,balancedFor=false,0 end
    if wasApart and delta<=small then balancedFor,wasApart=5,false end
    if cross and valid and delta>small and delta>lastDiff+.00001 then wrongFor=1 end
    if delta>small then balancedFor=0 end
    local visible=math.floor(flash*2)%2==0
    F_pointer=valid and (F_imbalance==1 or delta>(cross and small or large)) and delta>0
        and (wrongFor<=0 or visible) and (diff<0 and -1 or 1) or 0
    F_balanced=bit(balancedFor>0 and math.floor((5-balancedFor)*2)%2==0)
    balancedFor=math.max(0,balancedFor-dt)
    wrongFor=math.max(0,wrongFor-dt)
    flash,lastDiff=flash+dt,delta
    -- Keep the project's low-quantity alert setpoints. The pump selection
    -- guidance in 12.20.3 is separate from the alert thresholds.
    for i=0,1 do F_low_main[i]=bit(q(2*i)<4500 and F_invalid_qty[2*i]==0) end
    F_in_center=bit(F_invalid_qty[1]==0 and q(1)>1500 and not on(2) and not on(3))
    F_low_center=bit(F_invalid_qty[1]==0 and q(1)<=1500 and (on(2) or on(3)))
    -- PERF INIT is already an operating limit. Only add 3 C to a raw freeze point.
    B777DR_min_fuel_temp=(F_fmc_min_c<0 and F_fmc_min_c>=-99) and F_fmc_min_c or F_freeze_c+3
    B777DR_fuel_temp=simDR_fuel_temp[0]
end

function aircraft_load()
    simDR_override_fuel_system=1
end
function aircraft_unload()
    simDR_override_fuel_system=0
end
function flight_start()
    precise,lastWritten={},{}
    readTanks()
    local running=simDR_startup_running==1
    timers,previousArm,detent,manual,chosen,delay,considerCG={},false,0,false,0,0,true
    lastDiff,wasApart,balancedFor,wrongFor,flash=math.abs(q(0)-q(2)),false,0,0,0
    F_ready,F_dumped_kg,F_burn_kg,F_completed,F_imbalance=0,0,0,0,0
    F_armed,F_manual,F_remain=0,0,0
    if F_freeze_c==0 then F_freeze_c=-40 end
    for i=0,10 do
        local v=bit(running and i<6 and ((i~=2 and i~=3) or q(1)>4800))
        B777DR_ovhd_fuel_button_target[i],B777DR_ovhd_fuel_button_pos[i]=v,v
    end
    for i=0,9 do
        local v=bit(running and (i==6 or i==7))
        F_valve_pos[i],F_valve_cmd[i]=v,v
    end
    for i=0,1 do
        F_auto_stop[i]=0
        B777DR_fuel_cutoff_switch_target[i]=bit(running)
        B777DR_fuel_cutoff_switch_pos[i]=bit(running)
    end
end
function after_physics()
    local dt=math.max(0,SIM_PERIOD)
    local speed=math.min(15,1/math.max(.001,dt))
    for i=0,10 do B777DR_ovhd_fuel_button_pos[i]=utils.animate(B777DR_ovhd_fuel_button_target[i],B777DR_ovhd_fuel_button_pos[i],speed) end
    for i=0,1 do B777DR_fuel_cutoff_switch_pos[i]=utils.animate(B777DR_fuel_cutoff_switch_target[i],B777DR_fuel_cutoff_switch_pos[i],speed) end
    readTanks()
    local armed=on(8)
    manifold(dt,armed)
    jettison(dt,armed)
    consume(dt)
    scavenge(dt)
    writeTanks()
    indications(dt)
    F_ready=1
end
